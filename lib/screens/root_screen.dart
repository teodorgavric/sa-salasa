import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sa_salasa/providers/cart_provider.dart';
import 'package:sa_salasa/screens/cart/cart_screen.dart';
import 'package:sa_salasa/screens/home_screen.dart';
import 'package:sa_salasa/screens/profile_screen.dart';
import 'package:sa_salasa/screens/search_screen.dart';

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  static const routeName = '/root';

  static const int homeTab = 0;

  // Prebacuje na tab iz ekrana unutar RootScreen-a (npr. iz prazne korpe).
  static void goToTab(BuildContext context, int index) {
    context.findAncestorStateOfType<_RootScreenState>()?._onTabSelected(index);
  }

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  static const List<Widget> _screens = [
    HomeScreen(),
    SearchScreen(),
    CartScreen(),
    ProfileScreen(),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabSelected(int index) {
    setState(() => _currentIndex = index);
    _pageController.jumpToPage(index);
  }

  @override
  Widget build(BuildContext context) {
    final cartCount = context.watch<CartProvider>().items.length;

    return Scaffold(
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onTabSelected,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Početna',
          ),
          const NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search),
            label: 'Pretraga',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_basket_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_basket),
            ),
            label: 'Korpa',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
