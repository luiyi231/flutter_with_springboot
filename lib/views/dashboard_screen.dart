import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/client_view_model.dart';
import '../viewmodels/order_view_model.dart';
import '../viewmodels/product_view_model.dart';
import '../viewmodels/invoice_view_model.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClientViewModel>().fetchClients();
      context.read<ProductViewModel>().fetchProducts();
      context.read<OrderViewModel>().fetchOrders(); 
      context.read<InvoiceViewModel>().fetchInvoices();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Dashboard',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 24),
            
            // Grid of Stats
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final crossAxisCount = width > 1000 ? 4 : (width > 600 ? 2 : 1);
                
                return GridView.count(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  shrinkWrap: true,
                  childAspectRatio: 1.5,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildStatCard(
                      context,
                      'Clientes',
                      context.watch<ClientViewModel>().clients.length.toString(),
                      Icons.people_outline,
                      Colors.blue,
                    ),
                    _buildStatCard(
                      context,
                      'Productos',
                      context.watch<ProductViewModel>().products.length.toString(),
                      Icons.inventory_2_outlined,
                      Colors.purple,
                    ),
                    _buildStatCard(
                      context,
                      'Órdenes',
                      context.watch<OrderViewModel>().orders.length.toString(),
                      Icons.shopping_bag_outlined,
                      Colors.orange,
                    ),
                     _buildStatCard(
                      context,
                      'Comprobantes',
                      context.watch<InvoiceViewModel>().invoices.length.toString(),
                      Icons.receipt_long_outlined,
                      Colors.green,
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 32),
            const Text('Accesos Rápidos', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            // Could add Quick Action Buttons here if requested, essentially same as Sidebar
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1F2937),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 8,
            offset: Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(color: Colors.grey, fontSize: 16)),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
            ],
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
