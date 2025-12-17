import 'package:flutter/material.dart';
import '../repositories/order_repository.dart';
import '../models/order_model.dart';

class OrderViewModel with ChangeNotifier {
  final OrderRepository _orderRepository = OrderRepository();
  List<Order> _orders = [];
  bool _isLoading = false;

  List<Order> get orders => _orders;
  bool get isLoading => _isLoading;

  Future<void> fetchOrders() async {
    _isLoading = true;
    notifyListeners();
    try {
      _orders = await _orderRepository.getOrders();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createOrder(Map<String, dynamic> orderData) async {
    final success = await _orderRepository.createOrder(orderData);
    if (success) {
      await fetchOrders();
    }
    return success;
  }

  Future<bool> deleteOrder(int id) async {
    final success = await _orderRepository.deleteOrder(id);
    if (success) {
      await fetchOrders();
    }
    return success;
  }
}
