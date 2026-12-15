import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sa_salasa/consts/app_colors.dart';
import 'package:sa_salasa/models/salas_model.dart';
import 'package:sa_salasa/providers/products_provider.dart';
import 'package:sa_salasa/providers/salas_provider.dart';
import 'package:sa_salasa/providers/user_provider.dart';
import 'package:sa_salasa/widgets/empty_state_widget.dart';
import 'package:sa_salasa/widgets/map_placeholder.dart';
import 'package:sa_salasa/widgets/products/sliver_products_grid.dart';
import 'package:sa_salasa/widgets/section_header.dart';
import 'package:sa_salasa/widgets/subtitle_text.dart';
import 'package:sa_salasa/widgets/title_text.dart';

class SalasDetailsScreen extends StatelessWidget {
  const SalasDetailsScreen({super.key});

  static const routeName = '/salas-details';

  @override
  Widget build(BuildContext context) {
    final salasId = ModalRoute.of(context)?.settings.arguments as String?;
    final salasProvider = context.watch<SalasProvider>();
    final user = context.watch<UserProvider>().currentUser;
    final salas = salasId == null ? null : salasProvider.findById(salasId);

    if (salas == null || !salasProvider.isVisibleTo(salas, user)) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyStateWidget(
          icon: Icons.agriculture_outlined,
          title: 'Salaš nije dostupan',
          subtitle: 'Salaš je uklonjen ili još nije odobren.',
        ),
      );
    }

    final products = context.watch<ProductsProvider>().findBySalas(salas.id);

    return Scaffold(
      appBar: AppBar(title: TitlesTextWidget(label: salas.name, maxLines: 1)),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _Header(salas: salas)),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
            sliver: SliverList.list(
              children: [
                if (salas.status != SalasStatus.approved) ...[
                  _PendingNotice(status: salas.status),
                  const SizedBox(height: 16),
                ],
                const SectionHeader(title: 'O salašu'),
                const SizedBox(height: 4),
                SubtitleTextWidget(
                  label: salas.description.isEmpty
                      ? 'Vlasnik nije dodao opis.'
                      : salas.description,
                  color: AppColors.darkText,
                ),
                const SizedBox(height: 16),
                _InfoRow(icon: Icons.phone_outlined, text: salas.phone),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (salas.offersPickup)
                      const _ServiceChip(
                        icon: Icons.storefront_outlined,
                        label: 'Preuzimanje na salašu',
                      ),
                    if (salas.offersDelivery)
                      const _ServiceChip(
                        icon: Icons.local_shipping_outlined,
                        label: 'Dostava',
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                MapPlaceholder(
                  height: 140,
                  label: 'Lokacija salaša',
                  subtitle: '${salas.address}, ${salas.city}',
                ),
                const SizedBox(height: 24),
                SectionHeader(title: 'Ponuda (${products.length})'),
                const SizedBox(height: 8),
              ],
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: products.isEmpty
                ? const SliverToBoxAdapter(
                    child: SubtitleTextWidget(
                      label: 'Salaš trenutno nema proizvoda u ponudi.',
                    ),
                  )
                : SliverProductsGrid(products: products),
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
    return Container(
      color: AppColors.creamCard,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.agriculture,
              size: 40,
              color: AppColors.lightPrimary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TitlesTextWidget(label: salas.name, fontSize: 22),
                const SizedBox(height: 6),
                _InfoRow(icon: Icons.location_city_outlined, text: salas.city),
                const SizedBox(height: 2),
                _InfoRow(icon: Icons.place_outlined, text: salas.address),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.lightText),
        const SizedBox(width: 6),
        Expanded(
          child: SubtitleTextWidget(
            label: text.isEmpty ? '—' : text,
            fontSize: 15,
            color: AppColors.darkText,
          ),
        ),
      ],
    );
  }
}

class _ServiceChip extends StatelessWidget {
  const _ServiceChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 18, color: AppColors.lightPrimary),
      label: Text(label),
    );
  }
}

// Vidi ga samo vlasnik ili administrator (ostali ne mogu da otvore salaš).
class _PendingNotice extends StatelessWidget {
  const _PendingNotice({required this.status});

  final SalasStatus status;

  @override
  Widget build(BuildContext context) {
    final rejected = status == SalasStatus.rejected;
    final color = rejected ? AppColors.error : AppColors.statusNew;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Row(
        children: [
          Icon(rejected ? Icons.block : Icons.hourglass_top, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              rejected
                  ? 'Salaš je odbijen i nije vidljiv kupcima.'
                  : 'Salaš čeka odobrenje i još nije vidljiv kupcima.',
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
