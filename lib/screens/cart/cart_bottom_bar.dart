import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sa_salasa/consts/app_colors.dart';
import 'package:sa_salasa/consts/app_constants.dart';
import 'package:sa_salasa/providers/cart_provider.dart';
import 'package:sa_salasa/providers/products_provider.dart';
import 'package:sa_salasa/screens/cart/checkout_screen.dart';
import 'package:sa_salasa/services/app_functions.dart';
import 'package:sa_salasa/widgets/primary_button.dart';
import 'package:sa_salasa/widgets/subtitle_text.dart';
import 'package:sa_salasa/widgets/title_text.dart';

class CartBottomBar extends StatelessWidget {
  const CartBottomBar({super.key});

  Future<void> _continue(BuildContext context) async {
    // Gost se ovde upućuje na prijavu; korpa ostaje sačuvana.
    final loggedIn = await AppFunctions.requireLogin(context);
    if (!loggedIn || !context.mounted) return;
    Navigator.of(context).pushNamed(CheckoutScreen.routeName);
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final productsProvider = context.watch<ProductsProvider>();
    final hasWarnings = cart.hasWarnings(productsProvider);

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.creamCard, width: 2)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: SubtitleTextWidget(
                    label:
                        'Ukupno (${AppConstants.plural(cart.items.length, 'proizvod', 'proizvoda', 'proizvoda')})',
                    fontSize: 15,
                    maxLines: 1,
                  ),
                ),
                TitlesTextWidget(
                  label: AppConstants.formatPrice(
                    cart.getTotal(productsProvider),
                  ),
                  color: AppColors.lightPrimary,
                ),
              ],
            ),
            if (hasWarnings) ...[
              const SizedBox(height: 6),
              const SubtitleTextWidget(
                label: 'Ispravite stavke sa upozorenjem da biste nastavili.',
                fontSize: 13,
                color: AppColors.error,
              ),
            ],
            const SizedBox(height: 10),
            PrimaryButton(
              label: 'Nastavi na poručivanje',
              icon: Icons.arrow_forward,
              onPressed: hasWarnings ? null : () => _continue(context),
            ),
          ],
        ),
      ),
    );
  }
}
