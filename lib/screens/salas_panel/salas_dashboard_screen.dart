import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sa_salasa/consts/app_colors.dart';
import 'package:sa_salasa/consts/app_constants.dart';
import 'package:sa_salasa/models/order_model.dart';
import 'package:sa_salasa/models/product_model.dart';
import 'package:sa_salasa/models/salas_model.dart';
import 'package:sa_salasa/providers/order_provider.dart';
import 'package:sa_salasa/providers/products_provider.dart';
import 'package:sa_salasa/providers/salas_provider.dart';
import 'package:sa_salasa/providers/user_provider.dart';
import 'package:sa_salasa/screens/inner_screen/salas_details_screen.dart';
import 'package:sa_salasa/screens/salas_panel/product_form_screen.dart';
import 'package:sa_salasa/screens/salas_panel/salas_form_screen.dart';
import 'package:sa_salasa/screens/salas_panel/salas_orders_screen.dart';
import 'package:sa_salasa/widgets/empty_state_widget.dart';
import 'package:sa_salasa/widgets/products/product_image.dart';
import 'package:sa_salasa/widgets/salas/salas_status_badge.dart';
import 'package:sa_salasa/widgets/section_header.dart';
import 'package:sa_salasa/widgets/subtitle_text.dart';
import 'package:sa_salasa/widgets/title_text.dart';

class SalasDashboardScreen extends StatelessWidget {
  const SalasDashboardScreen({super.key});

  static const routeName = '/salas-dashboard';

  void _openProductForm(BuildContext context, [String? productId]) {
    Navigator.of(context)
        .pushNamed(ProductFormScreen.routeName, arguments: productId);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().currentUser;
    final salasId = user?.salasId;
    final salas = salasId == null
        ? null
        : context.watch<SalasProvider>().findById(salasId);

    if (salas == null) {
      return Scaffold(
        appBar: AppBar(title: const TitlesTextWidget(label: 'Moj salaš')),
        body: const EmptyStateWidget(
          icon: Icons.agriculture_outlined,
          title: 'Nemate salaš',
          subtitle: 'Salaš možete otvoriti iz profila.',
        ),
      );
    }

    final products = context.watch<ProductsProvider>().findBySalas(salas.id)
      ..sort((a, b) => a.name.compareTo(b.name));
    final newOrders = context
        .watch<OrderProvider>()
        .ordersForSalas(salas.id)
        .where((o) => o.status == OrderStatus.newOrder)
        .length;
    final soldOut = products.where((p) => p.isSoldOut).length;

    void openOrders() =>
        Navigator.of(context).pushNamed(SalasOrdersScreen.routeName);

    return Scaffold(
      appBar: AppBar(title: const TitlesTextWidget(label: 'Moj salaš')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openProductForm(context),
        backgroundColor: AppColors.lightPrimary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Dodaj proizvod'),
      ),
      body: ListView(
        // Dodatni prostor dole da FAB ne prekrije poslednji proizvod.
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          _Header(salas: salas),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.notifications_active_outlined,
                  value: newOrders,
                  label: 'Nove porudžbine',
                  color: AppColors.statusNew,
                  onTap: openOrders,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  icon: Icons.inventory_2_outlined,
                  value: products.length,
                  label: 'Proizvoda',
                  color: AppColors.lightPrimary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  icon: Icons.remove_shopping_cart_outlined,
                  value: soldOut,
                  label: 'Rasprodato',
                  color: AppColors.error,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: openOrders,
            icon: const Icon(Icons.receipt_long_outlined),
            label: const Text('Porudžbine'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () =>
                Navigator.of(context)
                    .pushNamed(SalasFormScreen.routeName, arguments: salas.id),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Izmeni salaš'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context)
                .pushNamed(SalasDetailsScreen.routeName, arguments: salas.id),
            icon: const Icon(Icons.visibility_outlined),
            label: const Text('Pogledaj kako kupci vide salaš'),
          ),
          const SizedBox(height: 24),
          SectionHeader(title: 'Moji proizvodi (${products.length})'),
          const SizedBox(height: 8),
          if (products.isEmpty)
            EmptyStateWidget(
              icon: Icons.inventory_2_outlined,
              title: 'Još nemate proizvoda',
              subtitle: 'Dodajte proizvode koje želite da prodajete.',
              buttonLabel: 'Dodaj prvi proizvod',
              onButtonPressed: () => _openProductForm(context),
            )
          else
            for (final product in products)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _ProductTile(
                  product: product,
                  onTap: () => _openProductForm(context, product.id),
                ),
              ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.salas});

  final SalasModel salas;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 26,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.agriculture,
                    color: AppColors.lightPrimary,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TitlesTextWidget(label: salas.name, fontSize: 18),
                      SubtitleTextWidget(label: salas.city, fontSize: 14),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SalasStatusBadge(status: salas.status),
              ],
            ),
            if (salas.status != SalasStatus.approved) ...[
              const SizedBox(height: 12),
              _StatusNotice(status: salas.status),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusNotice extends StatelessWidget {
  const _StatusNotice({required this.status});

  final SalasStatus status;

  @override
  Widget build(BuildContext context) {
    final rejected = status == SalasStatus.rejected;
    final color = SalasStatusBadge.colorFor(status);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(rejected ? Icons.block : Icons.hourglass_top, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              rejected
                  ? 'Salaš je odbijen. Obratite se administratoru '
                        '(admin@sasalasa.rs) za više informacija.'
                  : 'Salaš čeka odobrenje – kupci još ne vide vaše '
                        'proizvode.',
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    this.onTap,
  });

  final IconData icon;
  final int value;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 6),
              Text(
                '$value',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.darkText,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.product, required this.onTap});

  final ProductModel product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 60,
                  height: 60,
                  child: ProductImage(product: product, iconSize: 28),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TitlesTextWidget(
                      label: product.name,
                      fontSize: 15,
                      maxLines: 1,
                    ),
                    const SizedBox(height: 2),
                    SubtitleTextWidget(
                      label:
                          '${AppConstants.formatPrice(product.price)} / '
                          '${product.unit}',
                      fontSize: 13,
                      maxLines: 1,
                    ),
                    const SizedBox(height: 2),
                    product.isSoldOut
                        ? const Text(
                            'Rasprodato',
                            style: TextStyle(
                              color: AppColors.error,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          )
                        : SubtitleTextWidget(
                            label: 'Na stanju: ${product.quantity}',
                            fontSize: 13,
                            color: AppColors.darkText,
                          ),
                  ],
                ),
              ),
              const Icon(Icons.edit_outlined, color: AppColors.lightText),
            ],
          ),
        ),
      ),
    );
  }
}
