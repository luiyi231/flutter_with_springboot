import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../viewmodels/auth_view_model.dart';

class MainShell extends StatelessWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width > 800;

    return Scaffold(
      backgroundColor: const Color(0xFF111827),
      body: Row(
        children: [
          if (isDesktop)
            NavigationSidebar(
              onLogout: () {
                context.read<AuthViewModel>().logout();
                context.go('/login');
              },
            ),
          Expanded(child: child),
        ],
      ),
      bottomNavigationBar: !isDesktop
          ? BottomNavigationBar(
              backgroundColor: const Color(0xFF1F2937),
              selectedItemColor: const Color(0xFF8B5CF6),
              unselectedItemColor: Colors.grey,
              type: BottomNavigationBarType.fixed, // Needed for >3 items
              currentIndex: _calculateSelectedIndex(context),
              onTap: (int idx) => _onItemTapped(idx, context),
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.dashboard),
                  label: 'Inicio',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.people),
                  label: 'Clientes',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.inventory),
                  label: 'Productos',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.shopping_bag),
                  label: 'Pedidos',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.receipt),
                  label: 'Facturas',
                ),
              ],
            )
          : null,
    );
  }

  static int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.toString();
    if (location.startsWith('/clients')) return 1;
    if (location.startsWith('/products')) return 2;
    if (location.startsWith('/orders')) return 3;
    if (location.startsWith('/invoices')) return 4;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/');
        break;
      case 1:
        context.go('/clients');
        break;
      case 2:
        context.go('/products');
        break;
      case 3:
        context.go('/orders');
        break;
      case 4:
        context.go('/invoices');
        break;
    }
  }
}

class NavigationSidebar extends StatelessWidget {
  final VoidCallback onLogout;

  const NavigationSidebar({super.key, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      color: const Color(0xFF1F2937),
      child: Column(
        children: [
          const SizedBox(height: 32),
          const Text(
            'EMSX',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 32),
          ListTile(
            leading: const Icon(Icons.dashboard, color: Colors.grey),
            title: const Text('Dashboard', style: TextStyle(color: Colors.white)),
            onTap: () => context.go('/'),
          ),
          ListTile(
            leading: const Icon(Icons.people, color: Colors.grey),
            title: const Text('Clientes', style: TextStyle(color: Colors.white)),
            onTap: () => context.go('/clients'),
          ),
          ListTile(
            leading: const Icon(Icons.inventory, color: Colors.grey),
            title: const Text('Productos', style: TextStyle(color: Colors.white)),
            onTap: () => context.go('/products'),
          ),
          ListTile(
            leading: const Icon(Icons.shopping_bag, color: Colors.grey),
            title: const Text('Pedidos', style: TextStyle(color: Colors.white)),
            onTap: () => context.go('/orders'),
          ),
          ListTile(
            leading: const Icon(Icons.receipt, color: Colors.grey),
            title: const Text('Facturas', style: TextStyle(color: Colors.white)),
            onTap: () => context.go('/invoices'),
          ),
          const Spacer(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Cerrar Sesión', style: TextStyle(color: Colors.red)),
            onTap: onLogout,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
