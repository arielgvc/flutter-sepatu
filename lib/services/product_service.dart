import '../models/product.dart';
import 'api_client.dart';

/// Produk & favorit, semuanya tersimpan di database.
class ProductService {
  ProductService._();
  static final ProductService instance = ProductService._();

  final ApiClient _api = ApiClient.instance;

  Future<List<Product>> fetchAll() async {
    final data = await _api.get('/api/products') as List;
    return data
        .map((e) => Product.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> setFavorite(int productId, bool favorite) async {
    if (favorite) {
      await _api.put('/api/favorites/$productId');
    } else {
      await _api.delete('/api/favorites/$productId');
    }
  }
}
