import 'package:flutter/material.dart';
import 'package:sa_salasa/widgets/empty_state_widget.dart';
import 'package:sa_salasa/widgets/title_text.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  static const routeName = '/cart';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const TitlesTextWidget(label: 'Korpa')),
      body: const EmptyStateWidget(
        icon: Icons.shopping_basket_outlined,
        title: 'U izradi',
        subtitle: 'Ovaj ekran uskoro stiže.',
      ),
    );
  }
}
