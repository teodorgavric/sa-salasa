import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sa_salasa/consts/app_colors.dart';
import 'package:sa_salasa/models/user_model.dart';
import 'package:sa_salasa/providers/cart_provider.dart';
import 'package:sa_salasa/providers/user_provider.dart';
import 'package:sa_salasa/screens/auth/login_screen.dart';
import 'package:sa_salasa/screens/auth/register_screen.dart';
import 'package:sa_salasa/services/app_functions.dart';
import 'package:sa_salasa/widgets/empty_state_widget.dart';
import 'package:sa_salasa/widgets/subtitle_text.dart';
import 'package:sa_salasa/widgets/title_text.dart';

// Privremeni profil; puna verzija dolazi u koraku 5.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const routeName = '/profile';

  static String _roleLabel(UserRole role) => switch (role) {
    UserRole.buyer => 'Kupac',
    UserRole.seller => 'Prodavac',
    UserRole.admin => 'Administrator',
  };

  Future<void> _logout(BuildContext context) async {
    final confirmed = await AppFunctions.showConfirmDialog(
      context: context,
      title: 'Odjava',
      message: 'Da li ste sigurni da želite da se odjavite?',
    );
    if (!confirmed || !context.mounted) return;

    // Korpa se prazni da je ne bi video sledeći korisnik na uređaju.
    await context.read<CartProvider>().clearCart();
    if (!context.mounted) return;
    await context.read<UserProvider>().logout();
    if (!context.mounted) return;
    Navigator.of(context)
        .pushNamedAndRemoveUntil(LoginScreen.routeName, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().currentUser;

    return Scaffold(
      appBar: AppBar(title: const TitlesTextWidget(label: 'Profil')),
      body: user == null
          ? EmptyStateWidget(
              icon: Icons.person_outline,
              title: 'Niste prijavljeni',
              subtitle:
                  'Prijavite se da biste poručivali proizvode '
                  'i pratili svoje porudžbine.',
              buttonLabel: 'Prijavi se',
              onButtonPressed: () =>
                  Navigator.of(context).pushNamed(LoginScreen.routeName),
              secondaryButtonLabel: 'Registruj se',
              onSecondaryButtonPressed: () =>
                  Navigator.of(context).pushNamed(RegisterScreen.routeName),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: AppColors.creamCard,
                    child: Text(
                      user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppColors.lightPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TitlesTextWidget(label: user.name, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                Card(
                  child: Column(
                    children: [
                      _InfoTile(
                        icon: Icons.email_outlined,
                        label: 'Email',
                        value: user.email,
                      ),
                      _InfoTile(
                        icon: Icons.location_city_outlined,
                        label: 'Grad',
                        value: user.city.isEmpty ? '—' : user.city,
                      ),
                      _InfoTile(
                        icon: Icons.badge_outlined,
                        label: 'Uloga',
                        value: _roleLabel(user.role),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: () => _logout(context),
                  icon: const Icon(Icons.logout),
                  label: const Text('Odjavi se'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                  ),
                ),
              ],
            ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.lightPrimary),
      title: SubtitleTextWidget(label: label, fontSize: 13),
      subtitle: SubtitleTextWidget(
        label: value,
        color: AppColors.darkText,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
