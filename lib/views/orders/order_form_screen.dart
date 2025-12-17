import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../viewmodels/client_view_model.dart';
import '../../viewmodels/product_view_model.dart';
import '../../viewmodels/order_view_model.dart';
import '../../models/product_model.dart';
import '../../models/client_model.dart';

class OrderFormScreen extends StatefulWidget {
  const OrderFormScreen({super.key});

  @override
  State<OrderFormScreen> createState() => _OrderFormScreenState();
}

class _OrderFormScreenState extends State<OrderFormScreen> {
  Client? _selectedClient;
  final List<Map<String, dynamic>> _orderProducts = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClientViewModel>().fetchClients();
      context.read<ProductViewModel>().fetchProducts();
    });
  }

  double get _total => _orderProducts.fold(0, (sum, item) => sum + (item['price'] * item['quantity']));

  void _addProduct(Product product) {
    setState(() {
      final index = _orderProducts.indexWhere((p) => p['id'] == product.id);
      if (index >= 0) {
        _orderProducts[index]['quantity']++;
      } else {
        _orderProducts.add({
          'id': product.id,
          'name': product.name,
          'price': product.price,
          'quantity': 1,
        });
      }
    });
  }

  void _removeProduct(int id) {
    setState(() {
      _orderProducts.removeWhere((p) => p['id'] == id);
    });
  }

  void _updateQuantity(int id, int delta) {
    setState(() {
      final index = _orderProducts.indexWhere((p) => p['id'] == id);
      if (index >= 0) {
        _orderProducts[index]['quantity'] += delta;
        if (_orderProducts[index]['quantity'] <= 0) {
          _orderProducts.removeAt(index);
        }
      }
    });
  }

  Future<void> _submitOrder() async {
    if (_selectedClient == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Seleccione un cliente')));
      return;
    }
    if (_orderProducts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Agregue al menos un producto')));
      return;
    }

    setState(() => _isLoading = true);
    
    final orderData = {
      'fecha': DateTime.now().toIso8601String(),
      'total': _total,
      'clienteId': _selectedClient!.id,
      'productos': _orderProducts.map((p) => {
        'productoId': p['id'],
        'cantidad': p['quantity']
      }).toList(),
    };

    final success = await context.read<OrderViewModel>().createOrder(orderData);
    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Orden creada exitosamente')));
      context.pop();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error al crear orden')));
    }
  }

  void _showClientSelection() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1F2937),
      builder: (context) {
        return Consumer<ClientViewModel>(
          builder: (context, viewModel, _) {
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: viewModel.clients.length,
              itemBuilder: (context, index) {
                final client = viewModel.clients[index];
                return ListTile(
                  title: Text(client.name, style: const TextStyle(color: Colors.white)),
                  subtitle: Text(client.email, style: const TextStyle(color: Colors.grey)),
                  onTap: () {
                    setState(() => _selectedClient = client);
                    Navigator.pop(context);
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  void _showProductSelection() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1F2937),
      builder: (context) {
        return Consumer<ProductViewModel>(
          builder: (context, viewModel, _) {
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: viewModel.products.length,
              itemBuilder: (context, index) {
                final product = viewModel.products[index];
                return ListTile(
                  leading: const Icon(Icons.inventory_2_outlined, color: Color(0xFF8B5CF6)),
                  title: Text(product.name, style: const TextStyle(color: Colors.white)),
                  subtitle: Text('\$${product.price}', style: const TextStyle(color: Colors.green)),
                  onTap: () {
                    _addProduct(product);
                    Navigator.pop(context);
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111827),
      appBar: AppBar(
        title: const Text('Nueva Orden', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Client Selector
            const Text('Cliente *', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            InkWell(
              onTap: _showClientSelection,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1F2937),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.withOpacity(0.5)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _selectedClient?.name ?? 'Seleccionar Cliente',
                      style: TextStyle(
                        color: _selectedClient != null ? Colors.white : Colors.grey,
                        fontSize: 16,
                      ),
                    ),
                    const Icon(Icons.arrow_drop_down, color: Colors.grey),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Products Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Productos *', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                TextButton.icon(
                  onPressed: _showProductSelection,
                  icon: const Icon(Icons.add, color: Color(0xFF8B5CF6)),
                  label: const Text('Agregar', style: TextStyle(color: Color(0xFF8B5CF6))),
                ),
              ],
            ),
            
            if (_orderProducts.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: Text('No hay productos agregados', style: TextStyle(color: Colors.grey))),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _orderProducts.length,
                itemBuilder: (context, index) {
                  final item = _orderProducts[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1F2937),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item['name'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                              Text('\$${item['price']}', style: const TextStyle(color: Colors.grey)),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                              onPressed: () => _updateQuantity(item['id'], -1),
                            ),
                            Text('${item['quantity']}', style: const TextStyle(color: Colors.white, fontSize: 16)),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline, color: Colors.green),
                              onPressed: () => _updateQuantity(item['id'], 1),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.grey),
                          onPressed: () => _removeProduct(item['id']),
                        ),
                      ],
                    ),
                  );
                },
              ),

            const SizedBox(height: 24),
            const Divider(color: Colors.grey),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total:', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  Text('\$${_total.toStringAsFixed(2)}', style: const TextStyle(color: Color(0xFFF59E0B), fontSize: 24, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _isLoading ? null : _submitOrder,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF8B5CF6),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: _isLoading 
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('Crear Orden', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
