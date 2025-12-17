import 'package:flutter/material.dart';
import '../repositories/product_repository.dart';
import '../models/product_model.dart';

class ProductViewModel with ChangeNotifier {
  final ProductRepository _productRepository = ProductRepository();
  List<Product> _products = [];
  bool _isLoading = false;

  List<Product> get products => _products;
  bool get isLoading => _isLoading;

  Future<void> fetchProducts() async {
    _isLoading = true;
    notifyListeners();
    try {
      _products = await _productRepository.getProducts();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createProduct(Product product) async {
    final success = await _productRepository.createProduct(product);
    if (success) {
      await fetchProducts();
    }
    return success;
  }

  Future<bool> deleteProduct(int id) async {
    final success = await _productRepository.deleteProduct(id);
    if (success) {
      await fetchProducts();
    }
    return success;
  }

  Future<bool> updateProduct(Product product) async {
    final success = await _productRepository.updateProduct(product);
    if (success) {
      await fetchProducts();
    }
    return success;
  }
}
