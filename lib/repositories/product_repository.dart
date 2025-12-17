import '../api/dio_client.dart';
import '../models/product_model.dart';

class ProductRepository {
  Future<List<Product>> getProducts() async {
    try {
      final response = await DioClient().dio.get('/productos');
      final data = response.data['data'] as List;
      return data.map((json) => Product.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching products: $e');
      return [];
    }
  }

  Future<bool> createProduct(Product product) async {
    try {
      await DioClient().dio.post('/productos', data: product.toJson());
      return true;
    } catch (e) {
      print('Error creating product: $e');
      return false;
    }
  }

  Future<bool> deleteProduct(int id) async {
    try {
      await DioClient().dio.delete('/productos/$id');
      return true;
    } catch (e) {
      print('Error deleting product: $e');
      return false;
    }
  }

  Future<bool> updateProduct(Product product) async {
    try {
      if (product.id == null) return false;
      await DioClient().dio.put('/productos/${product.id}', data: product.toJson());
      return true;
    } catch (e) {
      print('Error updating product: $e');
      return false;
    }
  }
}
