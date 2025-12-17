import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../viewmodels/client_view_model.dart';

class ClientsScreen extends StatefulWidget {
  const ClientsScreen({super.key});

  @override
  State<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch clients on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClientViewModel>().fetchClients();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent, // Inherits from MainShell
      appBar: AppBar(
        title: const Text('Clientes', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              context.read<ClientViewModel>().fetchClients();
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/clients/add'),
        backgroundColor: const Color(0xFF8B5CF6),
        child: const Icon(Icons.add),
      ),
      body: Consumer<ClientViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF8B5CF6)));
          }

          if (viewModel.clients.isEmpty) {
            return const Center(child: Text('No hay clientes', style: TextStyle(color: Colors.grey)));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: viewModel.clients.length,
            itemBuilder: (context, index) {
              final client = viewModel.clients[index];
              return Card(
                color: const Color(0xFF1F2937),
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFF374151),
                    child: Text(
                      client.name.isNotEmpty ? client.name[0].toUpperCase() : '?',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  title: Text(client.name, style: const TextStyle(color: Colors.white)),
                  subtitle: Text(client.email, style: const TextStyle(color: Colors.grey)),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () async {
                      // Confirm delete
                      if (client.id != null) {
                         await viewModel.deleteClient(client.id!);
                      }
                    },
                  ),
                  onTap: () {
                    context.go('/clients/add', extra: client);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
