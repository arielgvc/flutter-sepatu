import 'package:flutter/material.dart';

import '../main.dart';
import '../models/product.dart';
import '../services/api_client.dart';
import '../services/cart_service.dart';
import '../utils/format.dart';
import '../widgets/product_image.dart';

/// Detail produk. Saat ditekan "Tambah ke Keranjang", item disimpan ke
/// database lewat API, lalu halaman ini kembali (pop) membawa pesan
/// konfirmasi ke Home.
class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late int _size;
  bool _adding = false;

  @override
  void initState() {
    super.initState();
    final s = widget.product.sizes;
    _size = s.length > 1 ? s[1] : s.first;
  }

  Future<void> _addToCart() async {
    final p = widget.product;
    setState(() => _adding = true);
    try {
      await CartService.instance.addItem(p.id, _size);
      if (!mounted) return;
      Navigator.pop(context, '${p.name} (ukuran $_size) masuk keranjang');
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _adding = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _RoundBtn(
                          icon: Icons.arrow_back_ios_new_rounded,
                          onTap: () => Navigator.pop(context),
                        ),
                        const Spacer(),
                        const Text('Detail Produk',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700)),
                        const Spacer(),
                        const SizedBox(width: 44),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 270,
                      width: double.infinity,
                      child: Hero(
                        tag: 'shoe_${p.id}',
                        child: ProductImage(product: p, radius: 30),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.name,
                                  style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800)),
                              const SizedBox(height: 4),
                              Text('${p.brand} • ${p.category}',
                                  style:
                                      TextStyle(color: Colors.grey.shade600)),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.star_rounded,
                                  size: 18, color: Color(0xFFF59E0B)),
                              const SizedBox(width: 4),
                              Text('${p.rating}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text('${p.sold} terjual',
                        style: TextStyle(color: Colors.grey.shade600)),
                    const SizedBox(height: 20),
                    const Text('Pilih Ukuran',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final s in p.sizes)
                          GestureDetector(
                            onTap: () => setState(() => _size = s),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              width: 52,
                              height: 46,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _size == s
                                    ? MyApp.primary
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: _size == s
                                      ? MyApp.primary
                                      : Colors.grey.shade300,
                                ),
                              ),
                              child: Text(
                                '$s',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color:
                                      _size == s ? Colors.white : MyApp.dark,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text('Deskripsi',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text(p.description,
                        style: TextStyle(
                            height: 1.5, color: Colors.grey.shade700)),
                    const SizedBox(height: 18),
                    const Row(
                      children: [
                        Expanded(
                            child: _Perk(
                                icon: Icons.local_shipping_outlined,
                                label: 'Gratis Ongkir')),
                        SizedBox(width: 10),
                        Expanded(
                            child: _Perk(
                                icon: Icons.verified_outlined,
                                label: '100% Original')),
                        SizedBox(width: 10),
                        Expanded(
                            child: _Perk(
                                icon: Icons.autorenew_rounded,
                                label: 'Retur 7 Hari')),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 14,
                      offset: Offset(0, -4)),
                ],
              ),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Harga',
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey.shade600)),
                      Text(formatRupiah(p.price),
                          style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: MyApp.primary)),
                    ],
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: FilledButton.icon(
                      icon: const Icon(Icons.shopping_bag_outlined),
                      label: Text(_adding
                          ? 'Menambahkan...'
                          : 'Tambah ke Keranjang'),
                      onPressed: _adding ? null : _addToCart,
                    ),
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

class _RoundBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _RoundBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
                color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 3)),
          ],
        ),
        child: Icon(icon, size: 18),
      ),
    );
  }
}

class _Perk extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Perk({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: MyApp.primary),
          const SizedBox(height: 6),
          Text(label,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
