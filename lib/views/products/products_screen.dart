import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../viewmodels/product_view_model.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductViewModel>().fetchProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Productos', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              context.read<ProductViewModel>().fetchProducts();
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/products/add'),
        backgroundColor: const Color(0xFF8B5CF6),
        child: const Icon(Icons.add),
      ),
      body: Consumer<ProductViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF8B5CF6)));
          }

          if (viewModel.products.isEmpty) {
            return const Center(child: Text('No hay productos', style: TextStyle(color: Colors.grey)));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: viewModel.products.length,
            itemBuilder: (context, index) {
              final product = viewModel.products[index];
              return Card(
                color: const Color(0xFF1F2937),
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFF374151),
                    child: const Icon(Icons.inventory_2_outlined, color: Colors.white),
                  ),
                  title: Text(product.name, style: const TextStyle(color: Colors.white)),
                  subtitle: Text('\$${product.price.toStringAsFixed(2)}', style: const TextStyle(color: Color(0xFF34D399))),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () async {
                      if (product.id != null) {
                        await viewModel.deleteProduct(product.id!);
                      }
                    },
                  ),
                  onTap: () {
                    context.go('/products/add', extra: product);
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
