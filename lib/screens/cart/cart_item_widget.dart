import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sa_salasa/consts/app_colors.dart';
import 'package:sa_salasa/consts/app_constants.dart';
import 'package:sa_salasa/models/cart_item_model.dart';
import 'package:sa_salasa/providers/cart_provider.dart';
import 'package:sa_salasa/providers/products_provider.dart';
import 'package:sa_salasa/screens/inner_screen/product_details_screen.dart';
import 'package:sa_salasa/services/app_functions.dart';
import 'package:sa_salasa/widgets/products/product_image.dart';
import 'package:sa_salasa/widgets/products/quantity_selector.dart';
import 'package:sa_salasa/widgets/subtitle_text.dart';
import 'package:sa_salasa/widgets/title_text.dart';

class CartItemWidget extends StatelessWidget {
  const CartItemWidget({super.key, required this.item});

  final CartItemModel item;

  Future<void> _remove(BuildContext context, String productName) async {
    final confirmed = await AppFunctions.showConfirmDialog(
      context: context,
      title: 'Ukloni proizvod',
      message: 'Da li želite da uklonite "$productName" iz korpe?',
    );
    if (!confirmed || !context.mounted) return;
    await context.read<CartProvider>().removeItem(item.productId);
  }

  @override
  Widget build(BuildContext context) {
    final productsProvider = context.watch<ProductsProvider>();
    final cart = context.read<CartProvider>();
    final product = productsProvider.findById(item.productId);
    final warning = cart.itemWarning(item, productsProvider);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: product == null
            ? null
            : () => Navigator.of(context).pushNamed(
                ProductDetailsScreen.routeName,
                arguments: product.id,
              ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 72,
                      height: 72,
                      child: product == null
                          ? const ColoredBox(
                              color: Colors.white,
                              child: Icon(
                                Icons.help_outline,
                                color: AppColors.lightText,
                              ),
                            )
                          : ProductImage(product: product, iconSize: 32),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: TitlesTextWidget(
                                  label: product?.name ?? 'Nepoznat proizvod',
                                  fontSize: 16,
                                  maxLines: 2,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Ukloni iz korpe',
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(
                                Icons.delete_outline,
                                color: AppColors.error,
                              ),
                              onPressed: () =>
                                  _remove(context, product?.name ?? 'proizvod'),
                            ),
                          ],
                        ),
                        if (product != null)
                          SubtitleTextWidget(
                            label:
                                '${AppConstants.formatPrice(product.price)} / '
                                '${product.unit}',
                            fontSize: 14,
                            maxLines: 1,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              if (product != null) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    QuantitySelector(
                      value: item.quantity,
                      min: 1,
                      max: product.quantity,
                      onChanged: (value) => value > item.quantity
                          ? cart.increaseQuantity(product)
                          : cart.decreaseQuantity(product.id),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: TitlesTextWidget(
                            label: AppConstants.formatPrice(
                              product.price * item.quantity,
                            ),
                            fontSize: 17,
                            color: AppColors.lightPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              if (warning != null) ...[
                const SizedBox(height: 10),
                _WarningBox(text: warning),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _WarningBox extends StatelessWidget {
  const _WarningBox({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: AppColors.error,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppColors.error,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
