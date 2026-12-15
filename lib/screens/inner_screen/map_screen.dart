import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sa_salasa/consts/app_colors.dart';
import 'package:sa_salasa/models/salas_model.dart';
import 'package:sa_salasa/providers/products_provider.dart';
import 'package:sa_salasa/providers/salas_provider.dart';
import 'package:sa_salasa/providers/user_provider.dart';
import 'package:sa_salasa/screens/inner_screen/salas_details_screen.dart';
import 'package:sa_salasa/widgets/empty_state_widget.dart';
import 'package:sa_salasa/widgets/map_placeholder.dart';
import 'package:sa_salasa/widgets/primary_button.dart';
import 'package:sa_salasa/widgets/salas/salas_card.dart';
import 'package:sa_salasa/widgets/subtitle_text.dart';
import 'package:sa_salasa/widgets/title_text.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  static const routeName = '/map';

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  String? _selectedSalasId;

  void _openSalas(String salasId) {
    Navigator.of(context)
        .pushNamed(SalasDetailsScreen.routeName, arguments: salasId);
  }

  @override
  Widget build(BuildContext context) {
    final salasProvider = context.watch<SalasProvider>();
    final productsProvider = context.watch<ProductsProvider>();
    final user = context.watch<UserProvider>().currentUser;
    final salasi = salasProvider.approvedSalasiSorted(
      preferredCity: user?.city,
    );

    SalasModel? selected;
    for (final salas in salasi) {
      if (salas.id == _selectedSalasId) selected = salas;
    }

    return Scaffold(
      appBar: AppBar(title: const TitlesTextWidget(label: 'Salaši na mapi')),
      body: salasi.isEmpty
          ? const EmptyStateWidget(
              icon: Icons.agriculture_outlined,
              title: 'Nema salaša',
              subtitle: 'Trenutno nema odobrenih salaša.',
            )
          : CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  sliver: SliverList.list(
                    children: [
                      MapPlaceholder(
                        subtitle: 'Salaša u ponudi: ${salasi.length}',
                      ),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 200),
                        child: selected == null
                            ? const SizedBox(width: double.infinity)
                            : Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: _SelectedSalasCard(
                                  salas: selected,
                                  onOpen: () => _openSalas(selected!.id),
                                  onClose: () =>
                                      setState(() => _selectedSalasId = null),
                                ),
                              ),
                      ),
                      const SizedBox(height: 16),
                      const SubtitleTextWidget(
                        label: 'Izaberite salaš sa liste',
                        fontSize: 14,
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverList.separated(
                    itemCount: salasi.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final salas = salasi[index];
                      final isSelected = salas.id == _selectedSalasId;
                      // Izabrani salaš dobija zeleni okvir.
                      return DecoratedBox(
                        position: DecorationPosition.foreground,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.lightPrimary
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: SalasCard(
                          salas: salas,
                          productCount: productsProvider
                              .findBySalas(salas.id)
                              .length,
                          onTap: () =>
                              setState(() => _selectedSalasId = salas.id),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class _SelectedSalasCard extends StatelessWidget {
  const _SelectedSalasCard({
    required this.salas,
    required this.onOpen,
    required this.onClose,
  });

  final SalasModel salas;
  final VoidCallback onOpen;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightPrimary, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.place, color: AppColors.lightPrimary),
              const SizedBox(width: 8),
              Expanded(
                child: TitlesTextWidget(
                  label: salas.name,
                  fontSize: 17,
                  maxLines: 1,
                ),
              ),
              IconButton(
                tooltip: 'Zatvori',
                icon: const Icon(Icons.close),
                onPressed: onClose,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 32, right: 8),
            child: SubtitleTextWidget(
              label: '${salas.address}, ${salas.city}',
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: PrimaryButton(
              label: 'Otvori salaš',
              icon: Icons.storefront_outlined,
              onPressed: onOpen,
            ),
          ),
        ],
      ),
    );
  }
}
