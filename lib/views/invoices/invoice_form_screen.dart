import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../viewmodels/order_view_model.dart';
import '../../viewmodels/invoice_view_model.dart';
import '../../models/order_model.dart';

class InvoiceFormScreen extends StatefulWidget {
  const InvoiceFormScreen({super.key});

  @override
  State<InvoiceFormScreen> createState() => _InvoiceFormScreenState();
}

class _InvoiceFormScreenState extends State<InvoiceFormScreen> {
  Order? _selectedOrder;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderViewModel>().fetchOrders();
    });
  }

  Future<void> _submitInvoice() async {
    if (_selectedOrder == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Seleccione una orden')));
      return;
    }

    setState(() => _isLoading = true);
    
    final invoiceData = {
      'fecha': DateTime.now().toIso8601String(),
      'total': _selectedOrder!.total,
      'pedidoId': _selectedOrder!.id,
    };

    final success = await context.read<InvoiceViewModel>().createInvoice(invoiceData);
    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Comprobante creado exitosamente')));
      context.pop();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error al crear comprobante')));
    }
  }

  void _showOrderSelection() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1F2937),
      builder: (context) {
        return Consumer<OrderViewModel>(
          builder: (context, viewModel, _) {
            if (viewModel.orders.isEmpty) {
               return const Center(child: Text("No hay órdenes disponibles", style: TextStyle(color: Colors.white)));
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: viewModel.orders.length,
              itemBuilder: (context, index) {
                final order = viewModel.orders[index];
                final clientName = order.cliente?['name'] ?? order.cliente?['nombre'] ?? 'Usuario desconocido';
                return ListTile(
                  leading: const Icon(Icons.shopping_bag_outlined, color: Colors.orange),
                  title: Text('Orden #${order.id}', style: const TextStyle(color: Colors.white)),
                  subtitle: Text('$clientName - \$${order.total}', style: const TextStyle(color: Colors.grey)),
                  onTap: () {
                    setState(() => _selectedOrder = order);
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
        title: const Text('Nuevo Comprobante', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Seleccionar Orden *', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            InkWell(
              onTap: _showOrderSelection,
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
                      _selectedOrder != null ? 'Orden #${_selectedOrder!.id} - \$${_selectedOrder!.total}' : 'Seleccionar Orden',
                      style: TextStyle(
                        color: _selectedOrder != null ? Colors.white : Colors.grey,
                        fontSize: 16,
                      ),
                    ),
                    const Icon(Icons.arrow_drop_down, color: Colors.grey),
                  ],
                ),
              ),
            ),

            if (_selectedOrder != null) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1F2937),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Resumen de Comprobante', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Row(
                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
                       children: [
                         const Text('Usuario:', style: TextStyle(color: Colors.grey)),
                         Text(_selectedOrder!.cliente?['name'] ?? _selectedOrder!.cliente?['nombre'] ?? 'Desconocido', 
                           style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                       ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
                       children: [
                         const Text('Fecha:', style: TextStyle(color: Colors.grey)),
                         Text('${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}', style: const TextStyle(color: Colors.white)),
                       ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(color: Colors.grey),
                    const SizedBox(height: 8),
                    Row(
                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
                       children: [
                         const Text('Total a Comprobar:', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                         Text('\$${_selectedOrder!.total.toStringAsFixed(2)}', 
                           style: const TextStyle(color: Color(0xFF10B981), fontSize: 20, fontWeight: FontWeight.bold)),
                       ],
                    ),
                  ],
                ),
              ),
            ],

            const Spacer(),
            ElevatedButton(
              onPressed: _isLoading || _selectedOrder == null ? null : _submitInvoice,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF8B5CF6),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: _isLoading 
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('Generar Comprobante', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
