import '../api/dio_client.dart';
import '../models/client_model.dart';

class ClientRepository {
  Future<List<Client>> getClients() async {
    try {
      final response = await DioClient().dio.get('/clientes');
      final data = response.data['data'] as List;
      return data.map((json) => Client.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching clients: $e');
      return [];
    }
  }

  Future<bool> createClient(Client client) async {
    try {
      await DioClient().dio.post('/clientes', data: client.toJson());
      return true;
    } catch (e) {
      print('Error creating client: $e');
      return false;
    }
  }

  Future<bool> deleteClient(int id) async {
    try {
      await DioClient().dio.delete('/clientes/$id');
      return true;
    } catch (e) {
      print('Error deleting client: $e');
      return false;
    }
  }

  Future<bool> updateClient(Client client) async {
    try {
      if (client.id == null) return false;
      await DioClient().dio.put('/clientes/${client.id}', data: client.toJson());
      return true;
    } catch (e) {
      print('Error updating client: $e');
      return false;
    }
  }
}
