import 'package:flutter/material.dart';

import '../main.dart';
import '../models/cart.dart';
import '../services/api_client.dart';
import '../services/cart_service.dart';
import '../utils/format.dart';
import '../widgets/product_image.dart';

/// Keranjang belanja: lihat isi, ubah jumlah, hapus item (bisa diurungkan).
/// Semua perubahan langsung disimpan ke database lewat API.
class CartScreen extends StatefulWidget {
  static const routeName = '/cart';
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  Cart? _cart;
  bool _loading = true;
  bool _working = false; // true saat ada perubahan yang sedang disimpan
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    try {
      final cart = await CartService.instance.fetch();
      if (!mounted) return;
      setState(() {
        _cart = cart;
        _loading = false;
        _error = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.message;
      });
    }
  }

  void _retry() {
    setState(() {
      _loading = true;
      _error = null;
    });
    _fetch();
  }

  void _snack(String text, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), action: action));
  }

  /// Menjalankan satu perubahan keranjang; tombol dikunci selama berjalan
  /// supaya tidak terjadi ketukan ganda. Mengembalikan true jika berhasil.
  Future<bool> _run(Future<Cart> Function() action) async {
    if (_working) return false;
    setState(() => _working = true);
    try {
      final cart = await action();
      if (!mounted) return false;
      setState(() {
        _cart = cart;
        _working = false;
      });
      return true;
    } on ApiException catch (e) {
      if (!mounted) return false;
      setState(() => _working = false);
      _snack(e.message);
      return false;
    }
  }

  Future<void> _changeQty(CartItem item, int delta) =>
      _run(() => CartService.instance.updateQty(item.id, item.qty + delta));

  Future<void> _remove(CartItem item) async {
    final ok = await _run(() => CartService.instance.remove(item.id));
    if (!ok || !mounted) return;
    _snack(
      '${item.name} dihapus dari keranjang',
      action: SnackBarAction(
        label: 'URUNGKAN',
        onPressed: () => _run(() => CartService.instance
            .add(item.productId, item.size, qty: item.qty)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = _cart;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                              color: Color(0x14000000),
                              blurRadius: 8,
                              offset: Offset(0, 3)),
                        ],
                      ),
                      child:
                          const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                    ),
                  ),
                  const Spacer(),
                  const Text('Keranjang Saya',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  const SizedBox(width: 44),
                ],
              ),
            ),
            Expanded(child: _buildBody(cart)),
            if (cart != null && cart.items.isNotEmpty) _buildCheckoutBar(cart),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(Cart? cart) {
    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(color: MyApp.primary));
    }
    if (_error != null) {
      return _Message(
        icon: Icons.cloud_off_rounded,
        text: _error!,
        buttonLabel: 'Coba lagi',
        onPressed: _retry,
      );
    }
    if (cart == null || cart.items.isEmpty) {
      return _Message(
        icon: Icons.shopping_bag_outlined,
        text: 'Keranjang masih kosong',
        buttonLabel: 'Mulai Belanja',
        onPressed: () => Navigator.pop(context),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      itemCount: cart.items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final item = cart.items[i];
        return _CartRow(
          item: item,
          enabled: !_working,
          onMinus: () => _changeQty(item, -1),
          onPlus: () => _changeQty(item, 1),
          onDelete: () => _remove(item),
        );
      },
    );
  }

  Widget _buildCheckoutBar(Cart cart) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              color: Color(0x14000000), blurRadius: 14, offset: Offset(0, -4)),
        ],
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Total (${cart.totalQty} item)',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
              Text(formatRupiah(cart.totalPrice),
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: MyApp.primary)),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: FilledButton(
              onPressed: () => _snack('Checkout segera hadir'),
              child: const Text('Checkout'),
            ),
          ),
        ],
      ),
    );
  }
}

class _CartRow extends StatelessWidget {
  final CartItem item;
  final bool enabled;
  final VoidCallback onMinus;
  final VoidCallback onPlus;
  final VoidCallback onDelete;

  const _CartRow({
    required this.item,
    required this.enabled,
    required this.onMinus,
    required this.onPlus,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
              color: Color(0x14000000), blurRadius: 12, offset: Offset(0, 5)),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 88,
            height: 88,
            child: ShoeImage(
              imageUrl: item.imageUrl,
              color: item.color,
              category: item.category,
              radius: 14,
              artPadding: 6,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 15)),
                    ),
                    InkWell(
                      onTap: enabled ? onDelete : null,
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Icon(Icons.delete_outline_rounded,
                            size: 22,
                            color: enabled
                                ? Colors.red.shade400
                                : Colors.grey.shade400),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text('Ukuran ${item.size} • ${item.category}',
                    style:
                        TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(formatRupiah(item.subtotal),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: MyApp.primary,
                              fontWeight: FontWeight.w800)),
                    ),
                    _QtyStepper(
                      qty: item.qty,
                      enabled: enabled,
                      onMinus: onMinus,
                      onPlus: onPlus,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QtyStepper extends StatelessWidget {
  final int qty;
  final bool enabled;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  const _QtyStepper({
    required this.qty,
    required this.enabled,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    Widget btn(IconData icon, VoidCallback? onTap) => InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.all(5),
            child: Icon(icon,
                size: 18,
                color: onTap == null ? Colors.grey.shade400 : MyApp.dark),
          ),
        );

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // qty 1 tidak bisa dikurangi lagi; untuk membuang pakai ikon sampah
          btn(Icons.remove_rounded, enabled && qty > 1 ? onMinus : null),
          SizedBox(
            width: 24,
            child: Text('$qty',
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
          btn(Icons.add_rounded, enabled && qty < 99 ? onPlus : null),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  final IconData icon;
  final String text;
  final String buttonLabel;
  final VoidCallback onPressed;

  const _Message({
    required this.icon,
    required this.text,
    required this.buttonLabel,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 10),
            Text(text,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 15)),
            const SizedBox(height: 18),
            SizedBox(
              width: 220,
              child: FilledButton(onPressed: onPressed, child: Text(buttonLabel)),
            ),
          ],
        ),
      ),
    );
  }
}
