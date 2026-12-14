import 'package:flutter/material.dart';
import 'package:sa_salasa/widgets/empty_state_widget.dart';
import 'package:sa_salasa/widgets/title_text.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  static const routeName = '/search';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const TitlesTextWidget(label: 'Pretraga')),
      body: const EmptyStateWidget(
        icon: Icons.search,
        title: 'U izradi',
        subtitle: 'Ovaj ekran uskoro stiže.',
      ),
    );
  }
}
