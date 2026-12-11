import 'package:flutter/material.dart';

import '../config/api_config.dart';
import '../models/product.dart';
import 'blob.dart';
import 'shoe_art.dart';

/// Gambar produk untuk kartu & halaman detail.
class ProductImage extends StatelessWidget {
  final Product product;
  final double radius;

  const ProductImage({super.key, required this.product, this.radius = 18});

  @override
  Widget build(BuildContext context) {
    return ShoeImage(
      imageUrl: product.imageUrl,
      color: product.color,
      category: product.category,
      radius: radius,
    );
  }
}

/// Foto sepatu dari database (lewat API). Selama foto dimuat, atau jika produk
/// belum punya foto / gagal dimuat, yang tampil adalah ilustrasi vektor
/// berlatar warna produk -- jadi tampilan tidak pernah kosong.
class ShoeImage extends StatelessWidget {
  final String? imageUrl; // path dari API, mis. /api/products/1/image?v=123
  final Color color;
  final String category;
  final double radius;
  final double artPadding;

  const ShoeImage({
    super.key,
    required this.imageUrl,
    required this.color,
    required this.category,
    this.radius = 18,
    this.artPadding = 14,
  });

  @override
  Widget build(BuildContext context) {
    final c = color;
    final illustration = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c.withOpacity(0.30), c.withOpacity(0.08)],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
              right: -30,
              top: -30,
              child: Blob(size: 120, color: c.withOpacity(0.14))),
          Positioned(
              left: -20,
              bottom: -24,
              child: Blob(size: 84, color: c.withOpacity(0.12))),
          Center(
            child: Padding(
              padding: EdgeInsets.all(artPadding),
              child: Transform.rotate(
                angle: -0.12,
                child: ShoeArt(color: c, kind: shoeKindFor(category)),
              ),
            ),
          ),
        ],
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: imageUrl == null
          ? illustration
          : Stack(
              fit: StackFit.expand,
              children: [
                illustration,
                Image.network(
                  '${ApiConfig.baseUrl}$imageUrl',
                  fit: BoxFit.cover,
                  // gagal dimuat -> biarkan ilustrasi di belakangnya terlihat
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ],
            ),
    );
  }
}
