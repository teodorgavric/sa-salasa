import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sa_salasa/consts/app_colors.dart';
import 'package:sa_salasa/models/salas_model.dart';
import 'package:sa_salasa/models/user_model.dart';
import 'package:sa_salasa/providers/cart_provider.dart';
import 'package:sa_salasa/providers/order_provider.dart';
import 'package:sa_salasa/providers/salas_provider.dart';
import 'package:sa_salasa/providers/user_provider.dart';
import 'package:sa_salasa/screens/auth/login_screen.dart';
import 'package:sa_salasa/screens/auth/register_screen.dart';
import 'package:sa_salasa/screens/inner_screen/edit_profile_screen.dart';
import 'package:sa_salasa/screens/inner_screen/orders/orders_screen.dart';
import 'package:sa_salasa/screens/salas_panel/salas_dashboard_screen.dart';
import 'package:sa_salasa/screens/salas_panel/salas_form_screen.dart';
import 'package:sa_salasa/services/app_functions.dart';
import 'package:sa_salasa/widgets/empty_state_widget.dart';
import 'package:sa_salasa/widgets/salas/salas_status_badge.dart';
import 'package:sa_salasa/widgets/subtitle_text.dart';
import 'package:sa_salasa/widgets/title_text.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const routeName = '/profile';

  static String _roleLabel(UserRole role) => switch (role) {
    UserRole.buyer => 'Kupac',
    UserRole.seller => 'Prodavac',
    UserRole.admin => 'Administrator',
  };

  // "Marko Petrović" -> "MP"
  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    final letters = parts
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();
    return letters.isEmpty ? '?' : letters;
  }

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

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const TitlesTextWidget(label: 'Profil')),
        body: EmptyStateWidget(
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
        ),
      );
    }

    final orderCount = context
        .watch<OrderProvider>()
        .ordersForBuyer(user.id)
        .length;
    final salasId = user.salasId;
    final salas = salasId == null
        ? null
        : context.watch<SalasProvider>().findById(salasId);

    return Scaffold(
      appBar: AppBar(title: const TitlesTextWidget(label: 'Profil')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _ProfileHeader(
            initials: _initials(user.name),
            name: user.name,
            email: user.email,
            city: user.city,
            role: _roleLabel(user.role),
          ),
          const SizedBox(height: 20),
          // Administrator nema salaš (njegov panel dolazi u koraku 7).
          if (user.role != UserRole.admin) ...[
            _SalasTile(salas: salas),
            const SizedBox(height: 12),
          ],
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.receipt_long_outlined,
                    color: AppColors.lightPrimary,
                  ),
                  title: const Text('Moje porudžbine'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (orderCount > 0)
                        Badge(
                          label: Text('$orderCount'),
                          backgroundColor: AppColors.lightPrimary,
                        ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                  onTap: () =>
                      Navigator.of(context).pushNamed(OrdersScreen.routeName),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(
                    Icons.edit_outlined,
                    color: AppColors.lightPrimary,
                  ),
                  title: const Text('Izmeni profil'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () =>
                      Navigator.of(context)
                          .pushNamed(EditProfileScreen.routeName),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: const Icon(Icons.logout, color: AppColors.error),
              title: const Text(
                'Odjavi se',
                style: TextStyle(color: AppColors.error),
              ),
              onTap: () => _logout(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.initials,
    required this.name,
    required this.email,
    required this.city,
    required this.role,
  });

  final String initials;
  final String name;
  final String email;
  final String city;
  final String role;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 34,
              backgroundColor: AppColors.lightPrimary,
              child: Text(
                initials,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TitlesTextWidget(label: name, fontSize: 18, maxLines: 2),
                  const SizedBox(height: 2),
                  SubtitleTextWidget(label: email, fontSize: 14, maxLines: 1),
                  if (city.isNotEmpty)
                    SubtitleTextWidget(label: city, fontSize: 14, maxLines: 1),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.lightPrimary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      role,
                      style: const TextStyle(
                        color: AppColors.lightPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// "Otvori svoj salaš" ili "Moj salaš" sa statusom.
class _SalasTile extends StatelessWidget {
  const _SalasTile({required this.salas});

  final SalasModel? salas;

  @override
  Widget build(BuildContext context) {
    final salas = this.salas;
    return Card(
      clipBehavior: Clip.antiAlias,
      color: AppColors.lightPrimary.withValues(alpha: 0.1),
      child: ListTile(
        leading: Icon(
          salas == null ? Icons.add_business_outlined : Icons.agriculture,
          color: AppColors.lightPrimary,
        ),
        title: Text(
          salas == null ? 'Otvori svoj salaš' : 'Moj salaš',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          salas == null ? 'Prodajte svoje domaće proizvode' : salas.name,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (salas != null) SalasStatusBadge(status: salas.status),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right),
          ],
        ),
        onTap: () => Navigator.of(context).pushNamed(
          salas == null
              ? SalasFormScreen.routeName
              : SalasDashboardScreen.routeName,
        ),
      ),
    );
  }
}
