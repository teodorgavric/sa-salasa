import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sa_salasa/consts/app_constants.dart';
import 'package:sa_salasa/consts/theme_data.dart';
import 'package:sa_salasa/providers/cart_provider.dart';
import 'package:sa_salasa/providers/order_provider.dart';
import 'package:sa_salasa/providers/products_provider.dart';
import 'package:sa_salasa/providers/salas_provider.dart';
import 'package:sa_salasa/providers/user_provider.dart';
import 'package:sa_salasa/screens/auth/forgot_password_screen.dart';
import 'package:sa_salasa/screens/auth/login_screen.dart';
import 'package:sa_salasa/screens/auth/register_screen.dart';
import 'package:sa_salasa/screens/cart/checkout_screen.dart';
import 'package:sa_salasa/screens/inner_screen/edit_profile_screen.dart';
import 'package:sa_salasa/screens/inner_screen/map_screen.dart';
import 'package:sa_salasa/screens/inner_screen/orders/order_details_screen.dart';
import 'package:sa_salasa/screens/inner_screen/orders/orders_screen.dart';
import 'package:sa_salasa/screens/inner_screen/product_details_screen.dart';
import 'package:sa_salasa/screens/inner_screen/salas_details_screen.dart';
import 'package:sa_salasa/screens/root_screen.dart';
import 'package:sa_salasa/screens/salas_panel/product_form_screen.dart';
import 'package:sa_salasa/screens/salas_panel/salas_dashboard_screen.dart';
import 'package:sa_salasa/screens/salas_panel/salas_form_screen.dart';
import 'package:sa_salasa/screens/salas_panel/salas_orders_screen.dart';
import 'package:sa_salasa/screens/search_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => SalasProvider()),
        ChangeNotifierProvider(create: (_) => ProductsProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: Styles.themeData(context: context),
        home: const LoginScreen(),
        routes: {
          RootScreen.routeName: (context) => const RootScreen(),
          LoginScreen.routeName: (context) => const LoginScreen(),
          RegisterScreen.routeName: (context) => const RegisterScreen(),
          ForgotPasswordScreen.routeName: (context) =>
              const ForgotPasswordScreen(),
          ProductDetailsScreen.routeName: (context) =>
              const ProductDetailsScreen(),
          SalasDetailsScreen.routeName: (context) => const SalasDetailsScreen(),
          MapScreen.routeName: (context) => const MapScreen(),
          CheckoutScreen.routeName: (context) => const CheckoutScreen(),
          OrdersScreen.routeName: (context) => const OrdersScreen(),
          OrderDetailsScreen.routeName: (context) => const OrderDetailsScreen(),
          EditProfileScreen.routeName: (context) => const EditProfileScreen(),
          SalasFormScreen.routeName: (context) => const SalasFormScreen(),
          SalasDashboardScreen.routeName: (context) =>
              const SalasDashboardScreen(),
          ProductFormScreen.routeName: (context) => const ProductFormScreen(),
          SalasOrdersScreen.routeName: (context) => const SalasOrdersScreen(),
          // Argument je id kategorije (ili null).
          SearchScreen.routeName: (context) => SearchScreen(
            initialCategory:
                ModalRoute.of(context)?.settings.arguments as String?,
            openedAsRoute: true,
          ),
        },
      ),
    );
  }
}
