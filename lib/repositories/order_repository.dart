import '../api/dio_client.dart';
import '../models/order_model.dart';

class OrderRepository {
  Future<List<Order>> getOrders() async {
    try {
      final responseOrders = await DioClient().dio.get('/pedidos');
      final responseClients = await DioClient().dio.get('/clientes');

      final ordersData = responseOrders.data['data'] as List;
      final clientsData = responseClients.data['data'] as List;

      final clientsMap = {for (var c in clientsData) c['id']: c};

      return ordersData.map((json) {
        var order = Order.fromJson(json);
        // Enrich if client missing
        if (order.cliente == null && order.clienteId != null) {
          final clientData = clientsMap[order.clienteId];
          if (clientData != null) {
            return Order(
              id: order.id,
              clienteId: order.clienteId,
              estado: order.estado,
              fecha: order.fecha,
              total: order.total,
              cliente: clientData,
            );
          }
        }
        return order;
      }).toList();
    } catch (e) {
      print('Error fetching orders: $e');
      return [];
    }
  }

  Future<bool> createOrder(Map<String, dynamic> orderData) async {
    try {
      await DioClient().dio.post('/pedidos', data: orderData);
      return true;
    } catch (e) {
      print('Error creating order: $e');
      return false;
    }
  }

  Future<bool> deleteOrder(int id) async {
    try {
      await DioClient().dio.delete('/pedidos/$id');
      return true;
    } catch (e) {
      print('Error deleting order: $e');
      return false;
    }
  }
}
