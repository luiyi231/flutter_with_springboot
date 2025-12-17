import 'package:flutter/material.dart';
import '../repositories/client_repository.dart';
import '../models/client_model.dart';

class ClientViewModel with ChangeNotifier {
  final ClientRepository _clientRepository = ClientRepository();
  List<Client> _clients = [];
  bool _isLoading = false;

  List<Client> get clients => _clients;
  bool get isLoading => _isLoading;

  Future<void> fetchClients() async {
    _isLoading = true;
    notifyListeners();
    try {
      _clients = await _clientRepository.getClients();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createClient(Client client) async {
    final success = await _clientRepository.createClient(client);
    if (success) {
      await fetchClients();
    }
    return success;
  }

  Future<bool> deleteClient(int id) async {
    final success = await _clientRepository.deleteClient(id);
    if (success) {
      await fetchClients();
    }
    return success;
  }

  Future<bool> updateClient(Client client) async {
    final success = await _clientRepository.updateClient(client);
    if (success) {
      await fetchClients();
    }
    return success;
  }
}
