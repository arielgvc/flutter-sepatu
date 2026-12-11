import 'package:flutter/material.dart';

class Product {
  final int id;
  final String name;
  final String brand;
  final String category;
  final int price;
  final String description;
  final List<int> sizes;
  final Color color;
  final double rating;
  final int sold;
  final bool isFavorite;
  final String? imageUrl; // path foto dari API, null = belum ada foto

  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.price,
    required this.description,
    required this.sizes,
    required this.color,
    this.rating = 4.5,
    this.sold = 100,
    this.isFavorite = false,
    this.imageUrl,
  });

  /// Dari JSON API `/api/products`. Warna dikirim sebagai hex "#RRGGBB".
  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] as int,
        name: json['name'] as String,
        brand: json['brand'] as String,
        category: json['category'] as String,
        price: json['price'] as int,
        description: json['description'] as String,
        sizes: (json['sizes'] as List).map((e) => e as int).toList(),
        color: _parseColor(json['color'] as String),
        rating: (json['rating'] as num).toDouble(),
        sold: json['sold'] as int,
        isFavorite: (json['is_favorite'] as bool?) ?? false,
        imageUrl: json['image_url'] as String?,
      );

  Product copyWith({bool? isFavorite}) => Product(
        id: id,
        name: name,
        brand: brand,
        category: category,
        price: price,
        description: description,
        sizes: sizes,
        color: color,
        rating: rating,
        sold: sold,
        isFavorite: isFavorite ?? this.isFavorite,
        imageUrl: imageUrl,
      );

  static Color _parseColor(String hex) {
    final value = int.tryParse(hex.replaceFirst('#', ''), radix: 16);
    return Color(0xFF000000 | (value ?? 0x888888));
  }
}
