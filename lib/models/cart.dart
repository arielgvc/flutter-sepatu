import 'package:flutter/material.dart';

/// Satu baris di keranjang (produk + ukuran + jumlah), dari tabel cart_items.
class CartItem {
  final int id;
  final int productId;
  final String name;
  final String brand;
  final String category;
  final int size;
  final int qty;
  final int price;
  final int subtotal;
  final Color color;
  final String? imageUrl;

  const CartItem({
    required this.id,
    required this.productId,
    required this.name,
    required this.brand,
    required this.category,
    required this.size,
    required this.qty,
    required this.price,
    required this.subtotal,
    required this.color,
    this.imageUrl,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final hex = (json['color'] as String).replaceFirst('#', '');
    final rgb = int.tryParse(hex, radix: 16) ?? 0x888888;
    return CartItem(
      id: json['id'] as int,
      productId: json['product_id'] as int,
      name: json['name'] as String,
      brand: json['brand'] as String,
      category: json['category'] as String,
      size: json['size'] as int,
      qty: json['qty'] as int,
      price: json['price'] as int,
      subtotal: (json['subtotal'] as num).toInt(),
      color: Color(0xFF000000 | rgb),
      imageUrl: json['image_url'] as String?,
    );
  }
}

class Cart {
  final List<CartItem> items;
  final int totalQty;
  final int totalPrice;

  const Cart({
    required this.items,
    required this.totalQty,
    required this.totalPrice,
  });

  factory Cart.fromJson(Map<String, dynamic> json) => Cart(
        items: (json['items'] as List)
            .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        totalQty: json['total_qty'] as int,
        totalPrice: (json['total_harga'] as num).toInt(),
      );
}
