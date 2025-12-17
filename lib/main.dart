import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'viewmodels/auth_view_model.dart';
import 'viewmodels/client_view_model.dart';
import 'viewmodels/product_view_model.dart';
import 'viewmodels/order_view_model.dart';
import 'viewmodels/invoice_view_model.dart';

import 'models/client_model.dart';
import 'models/product_model.dart';

import 'views/login_screen.dart';
import 'views/register_screen.dart';
import 'views/main_shell.dart';
import 'views/dashboard_screen.dart';
import 'views/clients/clients_screen.dart';
import 'views/clients/client_form_screen.dart';
import 'views/products/products_screen.dart';
import 'views/products/product_form_screen.dart';
import 'views/orders/orders_screen.dart';
import 'views/orders/order_form_screen.dart';
import 'views/invoices/invoices_screen.dart';
import 'views/invoices/invoice_form_screen.dart';

void main() {
  runApp(const MyApp());
}

final _router = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    ShellRoute(
      builder: (context, state, child) {
        return MainShell(child: child);
      },
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const DashboardScreen(),
        ),
        GoRoute(
          path: '/clients',
          builder: (context, state) => const ClientsScreen(),
          routes: [
            GoRoute(
              path: 'add',
              builder: (context, state) {
                final client = state.extra as Client?;
                return ClientFormScreen(client: client);
              },
            ),
          ],
        ),
        GoRoute(
          path: '/products',
          builder: (context, state) => const ProductsScreen(),
          routes: [
            GoRoute(
              path: 'add',
              builder: (context, state) {
                final product = state.extra as Product?;
                return ProductFormScreen(product: product);
              },
            ),
          ],
        ),
        GoRoute(
          path: '/orders',
          builder: (context, state) => const OrdersScreen(),
          routes: [
            GoRoute(
              path: 'add',
              builder: (context, state) => const OrderFormScreen(),
            ),
          ],
        ),
        GoRoute(
          path: '/invoices',
          builder: (context, state) => const InvoicesScreen(),
          routes: [
            GoRoute(
              path: 'add',
              builder: (context, state) => const InvoiceFormScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
  redirect: (context, state) async {
    final authViewModel = context.read<AuthViewModel>();
    final loggedIn = authViewModel.isAuthenticated;
    final location = state.uri.toString();
    final isAuthRoute = location == '/login' || location == '/register';

    if (!loggedIn && !isAuthRoute) return '/login';
    if (loggedIn && isAuthRoute) return '/';

    return null;
  },
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()..checkLoginStatus()),
        ChangeNotifierProvider(create: (_) => ClientViewModel()),
        ChangeNotifierProvider(create: (_) => ProductViewModel()),
        ChangeNotifierProvider(create: (_) => OrderViewModel()),
        ChangeNotifierProvider(create: (_) => InvoiceViewModel()),
      ],
      child: MaterialApp.router(
        title: 'EMSX Flutter',
        debugShowCheckedModeBanner: true, // REMOVED DEBUG BANNER
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF8B5CF6),
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
          textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
        ),
        routerConfig: _router,
      ),
    );
  }
}

