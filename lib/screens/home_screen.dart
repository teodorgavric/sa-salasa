import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sa_salasa/consts/app_colors.dart';
import 'package:sa_salasa/consts/app_constants.dart';
import 'package:sa_salasa/providers/products_provider.dart';
import 'package:sa_salasa/providers/salas_provider.dart';
import 'package:sa_salasa/providers/user_provider.dart';
import 'package:sa_salasa/screens/inner_screen/map_screen.dart';
import 'package:sa_salasa/screens/inner_screen/salas_details_screen.dart';
import 'package:sa_salasa/screens/search_screen.dart';
import 'package:sa_salasa/widgets/products/category_chip.dart';
import 'package:sa_salasa/widgets/products/sliver_products_grid.dart';
import 'package:sa_salasa/widgets/salas/salas_card.dart';
import 'package:sa_salasa/widgets/section_header.dart';
import 'package:sa_salasa/widgets/subtitle_text.dart';
import 'package:sa_salasa/widgets/title_text.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const routeName = '/home';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _latestLimit = 6;

  // Podaci su lokalni, pa osvežavanje samo ponovo iscrtava ekran (baza u KT3).
  Future<void> _refresh() async {
    setState(() {});
  }

  void _openSearch({String? categoryId}) {
    Navigator.of(context)
        .pushNamed(SearchScreen.routeName, arguments: categoryId);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().currentUser;
    final salasProvider = context.watch<SalasProvider>();
    final productsProvider = context.watch<ProductsProvider>();

    final approvedIds = salasProvider.approvedSalasIds;
    final salasi = salasProvider.approvedSalasiSorted(
      preferredCity: user?.city,
    );
    final latest = productsProvider.latestProducts(
      _latestLimit,
      onlySalasIds: approvedIds,
    );
    final greeting = user == null
        ? 'Dobro došli'
        : 'Dobar dan, ${user.name.split(' ').first}';

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Image.asset(AppConstants.appIconPath, height: 36, cacheWidth: 108),
            const SizedBox(width: 10),
            Expanded(child: TitlesTextWidget(label: greeting, maxLines: 1)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Mapa salaša',
            icon: const Icon(Icons.map_outlined),
            onPressed: () =>
                Navigator.of(context).pushNamed(MapScreen.routeName),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              sliver: SliverList.list(
                children: [
                  _SearchBarButton(onTap: _openSearch),
                  const SizedBox(height: 20),
                  const SectionHeader(title: 'Kategorije'),
                  const SizedBox(height: 4),
                ],
              ),
            ),
            SliverToBoxAdapter(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    for (final category in productsProvider.categories)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: CategoryChip(
                          category: category,
                          isSelected: false,
                          onTap: () => _openSearch(categoryId: category.id),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
              sliver: SliverToBoxAdapter(
                child: SectionHeader(
                  title: 'Salaši',
                  onSeeAll: () =>
                      Navigator.of(context).pushNamed(MapScreen.routeName),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: salasi.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: SubtitleTextWidget(
                        label: 'Trenutno nema salaša u ponudi.',
                      ),
                    )
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final salas in salasi)
                              Padding(
                                padding: const EdgeInsets.only(right: 12),
                                child: SizedBox(
                                  width: 290,
                                  child: SalasCard(
                                    salas: salas,
                                    productCount: productsProvider
                                        .findBySalas(salas.id)
                                        .length,
                                    onTap: () => Navigator.of(context)
                                        .pushNamed(
                                          SalasDetailsScreen.routeName,
                                          arguments: salas.id,
                                        ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
            ),
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
              sliver: SliverToBoxAdapter(
                child: SectionHeader(title: 'Novo u ponudi'),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: latest.isEmpty
                  ? const SliverToBoxAdapter(
                      child: SubtitleTextWidget(
                        label: 'Još nema proizvoda u ponudi.',
                      ),
                    )
                  : SliverProductsGrid(products: latest),
            ),
          ],
        ),
      ),
    );
  }
}

// Izgleda kao polje za pretragu, a dodir otvara SearchScreen.
class _SearchBarButton extends StatelessWidget {
  const _SearchBarButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.creamCard,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(Icons.search, color: AppColors.lightText),
              SizedBox(width: 12),
              Expanded(
                child: SubtitleTextWidget(
                  label: 'Pretražite med, sir, povrće…',
                  maxLines: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
