import 'package:fancy_shimmer_image/fancy_shimmer_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sa_salasa/consts/app_colors.dart';
import 'package:sa_salasa/consts/app_constants.dart';
import 'package:sa_salasa/models/category_model.dart';
import 'package:sa_salasa/models/product_model.dart';
import 'package:sa_salasa/providers/cart_provider.dart';
import 'package:sa_salasa/providers/products_provider.dart';
import 'package:sa_salasa/providers/salas_provider.dart';
import 'package:sa_salasa/providers/user_provider.dart';
import 'package:sa_salasa/screens/inner_screen/salas_details_screen.dart';
import 'package:sa_salasa/services/app_functions.dart';
import 'package:sa_salasa/widgets/empty_state_widget.dart';
import 'package:sa_salasa/widgets/primary_button.dart';
import 'package:sa_salasa/widgets/products/quantity_selector.dart';
import 'package:sa_salasa/widgets/salas/salas_card.dart';
import 'package:sa_salasa/widgets/section_header.dart';
import 'package:sa_salasa/widgets/subtitle_text.dart';
import 'package:sa_salasa/widgets/title_text.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key});

  static const routeName = '/product-details';

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _quantity = 1;

  Future<void> _addToCart(ProductModel product) async {
    final cart = context.read<CartProvider>();
    final added = await cart.addToCart(product, quantity: _quantity);
    if (!mounted) return;

    if (!added) {
      final replace = await AppFunctions.showConfirmDialog(
        context: context,
        title: 'Korpa sa drugog salaša',
        message:
            'Korpa sadrži proizvode drugog salaša. Da li želite da '
            'ispraznite korpu i dodate ovaj proizvod?',
      );
      if (!replace || !mounted) return;
      await cart.replaceCartWith(product, quantity: _quantity);
      if (!mounted) return;
    }
    AppFunctions.showSnackBar(context, 'Dodato u korpu');
    setState(() => _quantity = 1);
  }

  @override
  Widget build(BuildContext context) {
    final productId = ModalRoute.of(context)?.settings.arguments as String?;
    final productsProvider = context.watch<ProductsProvider>();
    final salasProvider = context.watch<SalasProvider>();
    final user = context.watch<UserProvider>().currentUser;
    final inCart = context.watch<CartProvider>().quantityInCart(
      productId ?? '',
    );

    final product = productId == null
        ? null
        : productsProvider.findById(productId);
    final salas = product == null
        ? null
        : salasProvider.findById(product.salasId);

    if (product == null ||
        salas == null ||
        !salasProvider.isVisibleTo(salas, user)) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyStateWidget(
          icon: Icons.search_off,
          title: 'Proizvod nije dostupan',
          subtitle: 'Proizvod je uklonjen ili salaš još nije odobren.',
        ),
      );
    }

    final category = productsProvider.findCategoryById(product.category);
    // Koliko još može da se doda, s obzirom na ono što je već u korpi.
    final available = product.quantity - inCart;
    final quantity = _quantity.clamp(1, available < 1 ? 1 : available);

    return Scaffold(
      appBar: AppBar(title: TitlesTextWidget(label: product.name, maxLines: 1)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          _LargeImage(product: product),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (category != null) _CategoryLabel(category: category),
                const SizedBox(height: 8),
                TitlesTextWidget(label: product.name, fontSize: 24),
                const SizedBox(height: 6),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: AppConstants.formatPrice(product.price),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.lightPrimary,
                        ),
                      ),
                      TextSpan(
                        text: ' / ${product.unit}',
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppColors.lightText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                _StockInfo(product: product, inCart: inCart),
                const SizedBox(height: 20),
                const SectionHeader(title: 'Opis'),
                const SizedBox(height: 4),
                SubtitleTextWidget(
                  label: product.description.isEmpty
                      ? 'Prodavac nije dodao opis.'
                      : product.description,
                  color: AppColors.darkText,
                ),
                const SizedBox(height: 20),
                const SectionHeader(title: 'Salaš'),
                const SizedBox(height: 8),
                SalasCard(
                  salas: salas,
                  productCount: productsProvider.findBySalas(salas.id).length,
                  onTap: () => Navigator.of(context).pushNamed(
                    SalasDetailsScreen.routeName,
                    arguments: salas.id,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: _AddToCartBar(
            product: product,
            available: available,
            quantity: quantity,
            onQuantityChanged: (value) => setState(() => _quantity = value),
            onAdd: () => _addToCart(product),
          ),
        ),
      ),
    );
  }
}

class _AddToCartBar extends StatelessWidget {
  const _AddToCartBar({
    required this.product,
    required this.available,
    required this.quantity,
    required this.onQuantityChanged,
    required this.onAdd,
  });

  final ProductModel product;
  final int available;
  final int quantity;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    if (product.isSoldOut) {
      return const PrimaryButton(
        label: 'Rasprodato',
        icon: Icons.remove_shopping_cart_outlined,
        onPressed: null,
      );
    }
    if (available < 1) {
      return const PrimaryButton(
        label: 'Sva količina je već u korpi',
        icon: Icons.shopping_basket,
        onPressed: null,
      );
    }
    return Row(
      children: [
        QuantitySelector(
          value: quantity,
          min: 1,
          max: available,
          onChanged: onQuantityChanged,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: PrimaryButton(
            label: 'Dodaj u korpu',
            icon: Icons.add_shopping_cart,
            onPressed: onAdd,
          ),
        ),
      ],
    );
  }
}

class _LargeImage extends StatelessWidget {
  const _LargeImage({required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: AppColors.creamCard,
      child: Center(
        child: Icon(
          CategoryModel.iconFor(product.category),
          size: 96,
          color: AppColors.lightPrimary.withValues(alpha: 0.6),
        ),
      ),
    );
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: product.imageUrl.isEmpty
          ? placeholder
          : LayoutBuilder(
              builder: (context, constraints) => FancyShimmerImage(
                imageUrl: product.imageUrl,
                width: constraints.maxWidth,
                height: constraints.maxHeight,
                boxFit: BoxFit.cover,
                errorWidget: placeholder,
              ),
            ),
    );
  }
}

class _CategoryLabel extends StatelessWidget {
  const _CategoryLabel({required this.category});

  final CategoryModel category;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(category.icon, size: 18, color: AppColors.lightPrimary),
        const SizedBox(width: 6),
        SubtitleTextWidget(
          label: category.name,
          fontSize: 14,
          color: AppColors.lightPrimary,
          fontWeight: FontWeight.w600,
        ),
      ],
    );
  }
}

class _StockInfo extends StatelessWidget {
  const _StockInfo({required this.product, required this.inCart});

  final ProductModel product;
  final int inCart;

  @override
  Widget build(BuildContext context) {
    final soldOut = product.isSoldOut;
    final color = soldOut ? AppColors.error : AppColors.statusCompleted;
    return Wrap(
      spacing: 12,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              soldOut ? Icons.cancel_outlined : Icons.check_circle_outline,
              size: 18,
              color: color,
            ),
            const SizedBox(width: 6),
            Text(
              soldOut ? 'Rasprodato' : 'Na stanju: ${product.quantity}',
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        if (inCart > 0)
          SubtitleTextWidget(label: 'U korpi: $inCart', fontSize: 14),
      ],
    );
  }
}
