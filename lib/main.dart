import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sa_salasa/consts/app_constants.dart';
import 'package:sa_salasa/consts/theme_data.dart';
import 'package:sa_salasa/providers/cart_provider.dart';
import 'package:sa_salasa/providers/order_provider.dart';
import 'package:sa_salasa/providers/products_provider.dart';
import 'package:sa_salasa/providers/salas_provider.dart';
import 'package:sa_salasa/providers/user_provider.dart';
import 'package:sa_salasa/screens/root_screen.dart';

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
        home: const RootScreen(),
        routes: {RootScreen.routeName: (context) => const RootScreen()},
      ),
    );
  }
}
