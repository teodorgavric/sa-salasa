import 'package:flutter/material.dart';
import 'package:sa_salasa/widgets/empty_state_widget.dart';
import 'package:sa_salasa/widgets/title_text.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const routeName = '/home';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const TitlesTextWidget(label: 'Sa salaša')),
      body: const EmptyStateWidget(
        icon: Icons.storefront_outlined,
        title: 'U izradi',
        subtitle: 'Ovaj ekran uskoro stiže.',
      ),
    );
  }
}
