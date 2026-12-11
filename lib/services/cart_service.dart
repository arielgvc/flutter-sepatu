import '../models/cart.dart';
import 'api_client.dart';

/// Keranjang belanja milik pengguna, tersimpan di database.
class CartService {
  CartService._();
  static final CartService instance = CartService._();

  final ApiClient _api = ApiClient.instance;

  Future<Cart> fetch() async {
    final data = await _api.get('/api/cart') as Map<String, dynamic>;
    return Cart.fromJson(data);
  }

  /// Total jumlah item di keranjang (untuk badge ikon tas).
  Future<int> totalQty() async => (await fetch()).totalQty;

  /// Menambah sepatu ukuran [size]; produk+ukuran yang sama digabung (qty naik).
  Future<Cart> add(int productId, int size, {int qty = 1}) async {
    final data = await _api.post('/api/cart', {
      'product_id': productId,
      'size': size,
      'qty': qty,
    }) as Map<String, dynamic>;
    return Cart.fromJson(data);
  }

  /// Dipakai halaman detail; mengembalikan total item terbaru.
  Future<int> addItem(int productId, int size) async =>
      (await add(productId, size)).totalQty;

  Future<Cart> updateQty(int itemId, int qty) async {
    final data = await _api.put('/api/cart/$itemId', {'qty': qty})
        as Map<String, dynamic>;
    return Cart.fromJson(data);
  }

  Future<Cart> remove(int itemId) async {
    final data = await _api.delete('/api/cart/$itemId') as Map<String, dynamic>;
    return Cart.fromJson(data);
  }
}
