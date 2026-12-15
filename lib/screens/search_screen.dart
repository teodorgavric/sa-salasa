import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sa_salasa/consts/app_colors.dart';
import 'package:sa_salasa/models/category_model.dart';
import 'package:sa_salasa/providers/products_provider.dart';
import 'package:sa_salasa/providers/salas_provider.dart';
import 'package:sa_salasa/screens/inner_screen/salas_details_screen.dart';
import 'package:sa_salasa/widgets/empty_state_widget.dart';
import 'package:sa_salasa/widgets/products/category_chip.dart';
import 'package:sa_salasa/widgets/products/sliver_products_grid.dart';
import 'package:sa_salasa/widgets/salas/salas_card.dart';
import 'package:sa_salasa/widgets/subtitle_text.dart';
import 'package:sa_salasa/widgets/title_text.dart';

enum _SearchMode { products, salasi }

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    this.initialCategory,
    this.openedAsRoute = false,
  });

  static const routeName = '/search';

  // Id kategorije koja je izabrana pri otvaranju (npr. sa Početne).
  final String? initialCategory;
  final bool openedAsRoute;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  late String? _selectedCategory = widget.initialCategory;
  _SearchMode _mode = _SearchMode.products;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final productsProvider = context.watch<ProductsProvider>();
    final salasProvider = context.watch<SalasProvider>();
    final query = _searchController.text;

    final products = productsProvider.search(
      query,
      category: _selectedCategory,
      onlySalasIds: salasProvider.approvedSalasIds,
    );
    final salasi = salasProvider.searchApproved(query);
    final resultCount = _mode == _SearchMode.products
        ? products.length
        : salasi.length;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(title: const TitlesTextWidget(label: 'Pretraga')),
        body: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              sliver: SliverList.list(
                children: [
                  TextField(
                    controller: _searchController,
                    // Kad se otvori iz polja na Početnoj, odmah se kuca.
                    autofocus:
                        widget.openedAsRoute && widget.initialCategory == null,
                    textInputAction: TextInputAction.search,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: _mode == _SearchMode.products
                          ? 'Naziv ili opis proizvoda'
                          : 'Naziv salaša ili grad',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Obriši',
                              icon: const Icon(Icons.close),
                              onPressed: _clearSearch,
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<_SearchMode>(
                    segments: const [
                      ButtonSegment(
                        value: _SearchMode.products,
                        label: Text('Proizvodi'),
                        icon: Icon(Icons.shopping_basket_outlined),
                      ),
                      ButtonSegment(
                        value: _SearchMode.salasi,
                        label: Text('Salaši'),
                        icon: Icon(Icons.agriculture_outlined),
                      ),
                    ],
                    selected: {_mode},
                    onSelectionChanged: (selection) =>
                        setState(() => _mode = selection.first),
                  ),
                ],
              ),
            ),
            // Kategorije filtriraju samo proizvode.
            if (_mode == _SearchMode.products)
              SliverToBoxAdapter(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: CategoryChip(
                          category: const CategoryModel(
                            id: 'all',
                            name: 'Sve',
                            icon: Icons.apps,
                          ),
                          isSelected: _selectedCategory == null,
                          onTap: () => setState(() => _selectedCategory = null),
                        ),
                      ),
                      for (final category in productsProvider.categories)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: CategoryChip(
                            category: category,
                            isSelected: _selectedCategory == category.id,
                            onTap: () =>
                                setState(() => _selectedCategory = category.id),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              sliver: SliverToBoxAdapter(
                child: SubtitleTextWidget(
                  label: 'Pronađeno rezultata: $resultCount',
                  fontSize: 14,
                  color: AppColors.darkText,
                ),
              ),
            ),
            if (resultCount == 0)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyStateWidget(
                  icon: Icons.search_off,
                  title: 'Nema rezultata',
                  subtitle: 'Pokušajte sa drugim pojmom ili kategorijom.',
                ),
              )
            else if (_mode == _SearchMode.products)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverProductsGrid(products: products),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverList.separated(
                  itemCount: salasi.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final salas = salasi[index];
                    return SalasCard(
                      salas: salas,
                      productCount: productsProvider
                          .findBySalas(salas.id)
                          .length,
                      onTap: () => Navigator.of(context).pushNamed(
                        SalasDetailsScreen.routeName,
                        arguments: salas.id,
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
