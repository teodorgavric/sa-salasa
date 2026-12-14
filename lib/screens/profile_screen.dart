import 'package:flutter/material.dart';
import 'package:sa_salasa/widgets/empty_state_widget.dart';
import 'package:sa_salasa/widgets/title_text.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const routeName = '/profile';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const TitlesTextWidget(label: 'Profil')),
      body: const EmptyStateWidget(
        icon: Icons.person_outline,
        title: 'U izradi',
        subtitle: 'Ovaj ekran uskoro stiže.',
      ),
    );
  }
}
