import 'package:flutter/material.dart';

import '../data/categories.dart';
import '../main.dart';
import '../models/product.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/cart_service.dart';
import '../services/product_service.dart';
import '../utils/format.dart';
import '../widgets/blob.dart';
import '../widgets/product_image.dart';
import '../widgets/shoe_art.dart';
import 'cart_screen.dart';
import 'login_screen.dart';
import 'product_detail_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  static const routeName = '/home';
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _category = 'Semua';
  String _query = '';
  int _tab = 0; // 0 = Beranda, 1 = Favorit
  int _cart = 0;

  // Data produk datang dari database (Neon) lewat API.
  List<Product> _products = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    // _loading sudah true sejak awal, jadi tidak perlu setState di sini.
    _load(silent: true);
  }

  /// Mengambil produk (beserta status favorit) dan jumlah item keranjang.
  /// [silent] = true untuk pull-to-refresh agar tidak menampilkan spinner penuh.
  Future<void> _load({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final products = await ProductService.instance.fetchAll();
      final cart = await CartService.instance.totalQty();
      if (!mounted) return;
      setState(() {
        _products = products;
        _cart = cart;
        _loading = false;
        _error = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.isUnauthorized) {
        _backToLogin();
        return;
      }
      setState(() {
        _loading = false;
        _error = e.message;
      });
    }
  }

  void _backToLogin() {
    AuthService.instance.logout();
    Navigator.pushNamedAndRemoveUntil(
        context, LoginScreen.routeName, (route) => false);
  }

  /// Buka halaman keranjang; saat kembali, badge dihitung ulang karena isi
  /// keranjang mungkin berubah (tambah/kurang/hapus).
  Future<void> _openCart() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CartScreen()),
    );
    if (mounted) _refreshCart();
  }

  Future<void> _refreshCart() async {
    try {
      final n = await CartService.instance.totalQty();
      if (mounted) setState(() => _cart = n);
    } on ApiException {
      // badge dibiarkan seperti semula jika gagal
    }
  }

  /// Update tampilan dulu (terasa instan), lalu simpan ke database;
  /// dikembalikan seperti semula jika penyimpanan gagal.
  Future<void> _toggleFav(Product p) async {
    final i = _products.indexWhere((x) => x.id == p.id);
    if (i < 0) return;
    final next = !p.isFavorite;
    setState(() => _products[i] = p.copyWith(isFavorite: next));
    try {
      await ProductService.instance.setFavorite(p.id, next);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _products[i] = p);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  List<Product> get _filtered => _products.where((p) {
        if (_tab == 1 && !p.isFavorite) return false;
        final matchCat = _category == 'Semua' || p.category == _category;
        final matchQ = p.name.toLowerCase().contains(_query.toLowerCase());
        return matchCat && matchQ;
      }).toList();

  Future<void> _openDetail(Product p) async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p)),
    );
    if (result != null && mounted) {
      _refreshCart();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(result),
          action: SnackBarAction(label: 'LIHAT', onPressed: _openCart),
        ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;
    // Jika belum login, kembalikan ke halaman Login.
    if (user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.pushReplacementNamed(context, LoginScreen.routeName);
        }
      });
      return const Scaffold();
    }

    final products = _filtered;
    return Scaffold(
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) {
          if (i == 2) {
            Navigator.pushNamed(context, ProfileScreen.routeName);
          } else {
            setState(() => _tab = i);
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: MyApp.primary),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(Icons.favorite_rounded, color: MyApp.primary),
            label: 'Favorit',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded, color: MyApp.primary),
            label: 'Profil',
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: MyApp.primary,
          onRefresh: () => _load(silent: true),
          child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Header sapaan + keranjang
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () =>
                          Navigator.pushNamed(context, ProfileScreen.routeName),
                      child: CircleAvatar(
                        radius: 24,
                        backgroundColor: MyApp.primary,
                        child: Text(
                          user.name.isNotEmpty
                              ? user.name[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 20),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Halo, ${user.name.split(' ').first}',
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w800)),
                          Text('Mau cari sepatu apa hari ini?',
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey.shade600)),
                        ],
                      ),
                    ),
                    Container(
                      decoration: const BoxDecoration(
                          color: Colors.white, shape: BoxShape.circle),
                      child: IconButton(
                        onPressed: _openCart,
                        icon: Badge(
                          label: Text('$_cart'),
                          isLabelVisible: _cart > 0,
                          child: const Icon(Icons.shopping_bag_outlined),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Pencarian
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: 'Cari sepatu impianmu...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: Container(
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: MyApp.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.tune_rounded,
                          color: Colors.white, size: 20),
                    ),
                  ),
                ),
              ),
            ),
            // Banner promo
            if (_tab == 0)
              SliverToBoxAdapter(child: _buildBanner()),
            // Kategori
            SliverToBoxAdapter(
              child: SizedBox(
                height: 62,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
                  itemCount: productCategories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (_, i) {
                    final c = productCategories[i];
                    final selected = _category == c;
                    return GestureDetector(
                      onTap: () => setState(() => _category = c),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected ? MyApp.primary : Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: selected
                                ? MyApp.primary
                                : Colors.grey.shade300,
                          ),
                        ),
                        child: Text(
                          c,
                          style: TextStyle(
                            color: selected ? Colors.white : MyApp.dark,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            // Judul seksi
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _tab == 0 ? 'Sepatu Populer' : 'Favoritku',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                    if (!_loading && _error == null)
                      Text('${products.length} produk',
                          style: TextStyle(color: Colors.grey.shade600)),
                  ],
                ),
              ),
            ),
            if (_loading)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(48),
                  child: Center(
                    child: CircularProgressIndicator(color: MyApp.primary),
                  ),
                ),
              )
            else if (_error != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Icon(Icons.cloud_off_rounded,
                          size: 56, color: Colors.grey.shade400),
                      const SizedBox(height: 8),
                      Text(_error!,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey.shade600)),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: _load,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Coba lagi'),
                      ),
                    ],
                  ),
                ),
              )
            else if (products.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: Column(
                    children: [
                      Icon(Icons.search_off_rounded,
                          size: 56, color: Colors.grey.shade400),
                      const SizedBox(height: 8),
                      Text(
                        _tab == 1
                            ? 'Belum ada sepatu favorit'
                            : 'Sepatu tidak ditemukan',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.68,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (_, i) {
                      final p = products[i];
                      return _ProductCard(
                        product: p,
                        isFav: p.isFavorite,
                        onTap: () => _openDetail(p),
                        onFav: () => _toggleFav(p),
                      );
                    },
                    childCount: products.length,
                  ),
                ),
              ),
          ],
        ),
        ),
      ),
    );
  }

  Widget _buildBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      constraints: const BoxConstraints(minHeight: 160), // tumbuh mengikuti isi, tidak overflow
      decoration: BoxDecoration(
        gradient: MyApp.heroGradient,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: MyApp.primary.withOpacity(0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: [
            Positioned(
              right: -30,
              top: -40,
              child: Blob(size: 170, color: Colors.white.withOpacity(0.12)),
            ),
            Positioned(
              right: 6,
              bottom: 10,
              child: Transform.rotate(
                angle: -0.18,
                child: const ShoeArt(
                  color: Colors.white,
                  soleColor: MyApp.peach,
                  width: 165,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.22),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('PROMO AKHIR TAHUN',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Diskon\nhingga 30%',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: MyApp.primary,
                      minimumSize: const Size(0, 36),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      textStyle: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                    onPressed: () => setState(() {
                      _category = 'Semua';
                      _query = '';
                    }),
                    child: const Text('Belanja Sekarang'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final bool isFav;
  final VoidCallback onTap;
  final VoidCallback onFav;

  const _ProductCard({
    required this.product,
    required this.isFav,
    required this.onTap,
    required this.onFav,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
                color: Color(0x14000000), blurRadius: 12, offset: Offset(0, 5)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Hero(
                        tag: 'shoe_${product.id}',
                        child: ProductImage(product: product, radius: 16),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: onFav,
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: const BoxDecoration(
                              color: Colors.white, shape: BoxShape.circle),
                          child: Icon(
                            isFav
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 18,
                            color: isFav ? Colors.red : Colors.grey.shade600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 14)),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          size: 15, color: Color(0xFFFBBF24)),
                      const SizedBox(width: 2),
                      Text('${product.rating}',
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w700)),
                      Expanded(
                        child: Text(' • ${product.sold} terjual',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 11, color: Colors.grey.shade600)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(formatRupiah(product.price),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: MyApp.primary,
                                fontWeight: FontWeight.w800)),
                      ),
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: MyApp.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.add_rounded,
                            color: Colors.white, size: 20),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}