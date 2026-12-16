import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sa_salasa/consts/app_colors.dart';
import 'package:sa_salasa/providers/cart_provider.dart';
import 'package:sa_salasa/providers/salas_provider.dart';
import 'package:sa_salasa/screens/cart/cart_bottom_bar.dart';
import 'package:sa_salasa/screens/cart/cart_item_widget.dart';
import 'package:sa_salasa/screens/inner_screen/salas_details_screen.dart';
import 'package:sa_salasa/screens/root_screen.dart';
import 'package:sa_salasa/services/app_functions.dart';
import 'package:sa_salasa/widgets/empty_state_widget.dart';
import 'package:sa_salasa/widgets/subtitle_text.dart';
import 'package:sa_salasa/widgets/title_text.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  static const routeName = '/cart';

  Future<void> _clearCart(BuildContext context) async {
    final confirmed = await AppFunctions.showConfirmDialog(
      context: context,
      title: 'Isprazni korpu',
      message: 'Da li želite da uklonite sve proizvode iz korpe?',
    );
    if (!confirmed || !context.mounted) return;
    await context.read<CartProvider>().clearCart();
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final salasId = cart.cartSalasId;
    final salas = salasId == null
        ? null
        : context.watch<SalasProvider>().findById(salasId);
    final items = cart.items.values.toList();

    return Scaffold(
      appBar: AppBar(
        title: const TitlesTextWidget(label: 'Korpa'),
        actions: [
          if (items.isNotEmpty)
            IconButton(
              tooltip: 'Isprazni korpu',
              icon: const Icon(Icons.remove_shopping_cart_outlined),
              onPressed: () => _clearCart(context),
            ),
        ],
      ),
      body: items.isEmpty
          ? EmptyStateWidget(
              icon: Icons.shopping_basket_outlined,
              title: 'Korpa je prazna',
              subtitle: 'Dodajte domaće proizvode sa nekog od salaša.',
              buttonLabel: 'Pogledaj ponudu',
              onButtonPressed: () =>
                  RootScreen.goToTab(context, RootScreen.homeTab),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              itemCount: items.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _CartSalasCard(
                    name: salas?.name ?? 'Salaš nije dostupan',
                    city: salas?.city ?? '',
                    onTap: salas == null
                        ? null
                        : () => Navigator.of(context).pushNamed(
                            SalasDetailsScreen.routeName,
                            arguments: salas.id,
                          ),
                  );
                }
                final item = items[index - 1];
                return CartItemWidget(key: ValueKey(item.id), item: item);
              },
            ),
      bottomNavigationBar: items.isEmpty ? null : const CartBottomBar(),
    );
  }
}

// Korpa uvek sadrži proizvode samo jednog salaša.
class _CartSalasCard extends StatelessWidget {
  const _CartSalasCard({
    required this.name,
    required this.city,
    required this.onTap,
  });

  final String name;
  final String city;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.lightPrimary.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              const Icon(Icons.agriculture, color: AppColors.lightPrimary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SubtitleTextWidget(
                      label: 'Poručujete sa salaša',
                      fontSize: 12,
                    ),
                    TitlesTextWidget(label: name, fontSize: 16, maxLines: 1),
                    if (city.isNotEmpty)
                      SubtitleTextWidget(label: city, fontSize: 13),
                  ],
                ),
              ),
              if (onTap != null)
                const Icon(Icons.chevron_right, color: AppColors.lightText),
            ],
          ),
        ),
      ),
    );
  }
}
