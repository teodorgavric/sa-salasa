import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sa_salasa/consts/app_colors.dart';
import 'package:sa_salasa/consts/app_constants.dart';
import 'package:sa_salasa/consts/validator.dart';
import 'package:sa_salasa/models/order_model.dart';
import 'package:sa_salasa/models/salas_model.dart';
import 'package:sa_salasa/providers/cart_provider.dart';
import 'package:sa_salasa/providers/order_provider.dart';
import 'package:sa_salasa/providers/products_provider.dart';
import 'package:sa_salasa/providers/salas_provider.dart';
import 'package:sa_salasa/providers/user_provider.dart';
import 'package:sa_salasa/screens/inner_screen/orders/orders_screen.dart';
import 'package:sa_salasa/services/app_functions.dart';
import 'package:sa_salasa/widgets/empty_state_widget.dart';
import 'package:sa_salasa/widgets/primary_button.dart';
import 'package:sa_salasa/widgets/section_header.dart';
import 'package:sa_salasa/widgets/subtitle_text.dart';
import 'package:sa_salasa/widgets/title_text.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  static const routeName = '/checkout';

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const _noteMaxLength = 200;

  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _noteController = TextEditingController();
  DeliveryType? _deliveryType;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Adresa dostave je unapred popunjena gradom korisnika.
    _addressController.text =
        context.read<UserProvider>().currentUser?.city ?? '';
  }

  @override
  void dispose() {
    _addressController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  // Podrazumevano je prva opcija koju salaš nudi.
  DeliveryType? _effectiveType(SalasModel salas) {
    final selected = _deliveryType;
    if (selected == DeliveryType.pickup && salas.offersPickup) return selected;
    if (selected == DeliveryType.delivery && salas.offersDelivery) {
      return selected;
    }
    if (salas.offersPickup) return DeliveryType.pickup;
    if (salas.offersDelivery) return DeliveryType.delivery;
    return null;
  }

  Future<void> _placeOrder(SalasModel salas, DeliveryType deliveryType) async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final user = context.read<UserProvider>().currentUser;
    final cart = context.read<CartProvider>();
    final productsProvider = context.read<ProductsProvider>();
    if (user == null) return;

    // Stanje je moglo da se promeni dok je korisnik bio na ovom ekranu.
    if (cart.hasWarnings(productsProvider)) {
      await AppFunctions.showErrorDialog(
        context: context,
        message:
            'Neki proizvodi u korpi više nisu dostupni u traženoj '
            'količini. Vratite se u korpu i ispravite ih.',
      );
      return;
    }

    setState(() => _isLoading = true);
    await context.read<OrderProvider>().placeOrder(
      buyerId: user.id,
      salasId: salas.id,
      items: cart.toOrderItems(productsProvider),
      deliveryType: deliveryType,
      deliveryAddress: _addressController.text,
      note: _noteController.text,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);
    await _showSuccessDialog();
  }

  Future<void> _showSuccessDialog() {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: AlertDialog(
          icon: const Icon(
            Icons.check_circle_outline,
            color: AppColors.statusCompleted,
            size: 48,
          ),
          title: const Text('Porudžbina je poslata'),
          content: const Text(
            'Proizvođač će uskoro pregledati vašu porudžbinu. '
            'Status možete pratiti u delu "Moje porudžbine".',
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () {
                // Korpa se prazni tek posle prelaska, da ekran iza dijaloga
                // ne bi prikazao praznu korpu.
                final cart = context.read<CartProvider>();
                Navigator.of(ctx).pushNamedAndRemoveUntil(
                  OrdersScreen.routeName,
                  (route) => route.isFirst,
                );
                cart.clearCart();
              },
              child: const Text('Moje porudžbine'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final productsProvider = context.watch<ProductsProvider>();
    final salasId = cart.cartSalasId;
    final salas = salasId == null
        ? null
        : context.watch<SalasProvider>().findById(salasId);

    if (salas == null || cart.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyStateWidget(
          icon: Icons.shopping_basket_outlined,
          title: 'Korpa je prazna',
          subtitle: 'Nema proizvoda za poručivanje.',
        ),
      );
    }

    final deliveryType = _effectiveType(salas);
    final orderItems = cart.toOrderItems(productsProvider);
    final total = cart.getTotal(productsProvider);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(title: const TitlesTextWidget(label: 'Poručivanje')),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              const SectionHeader(title: 'Pregled porudžbine'),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.agriculture,
                            color: AppColors.lightPrimary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TitlesTextWidget(
                              label: '${salas.name}, ${salas.city}',
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      for (final item in orderItems)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: SubtitleTextWidget(
                                  label:
                                      '${item.productName} × ${item.quantity}',
                                  color: AppColors.darkText,
                                ),
                              ),
                              const SizedBox(width: 8),
                              SubtitleTextWidget(
                                label: AppConstants.formatPrice(item.total),
                                color: AppColors.darkText,
                              ),
                            ],
                          ),
                        ),
                      const Divider(height: 16),
                      Row(
                        children: [
                          const Expanded(
                            child: TitlesTextWidget(
                              label: 'Ukupno',
                              fontSize: 17,
                            ),
                          ),
                          TitlesTextWidget(
                            label: AppConstants.formatPrice(total),
                            fontSize: 18,
                            color: AppColors.lightPrimary,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const SectionHeader(title: 'Način preuzimanja'),
              const SizedBox(height: 8),
              if (deliveryType == null)
                const SubtitleTextWidget(
                  label: 'Salaš trenutno ne nudi preuzimanje ni dostavu.',
                  color: AppColors.error,
                )
              else
                RadioGroup<DeliveryType>(
                  groupValue: deliveryType,
                  onChanged: (value) => setState(() => _deliveryType = value),
                  child: Column(
                    children: [
                      if (salas.offersPickup)
                        _DeliveryOption(
                          value: DeliveryType.pickup,
                          icon: Icons.storefront_outlined,
                          title: 'Preuzimanje na salašu',
                          subtitle: '${salas.address}, ${salas.city}',
                          isSelected: deliveryType == DeliveryType.pickup,
                        ),
                      if (salas.offersPickup && salas.offersDelivery)
                        const SizedBox(height: 8),
                      if (salas.offersDelivery)
                        _DeliveryOption(
                          value: DeliveryType.delivery,
                          icon: Icons.local_shipping_outlined,
                          title: 'Dostava',
                          subtitle: 'Proizvođač dostavlja na vašu adresu',
                          isSelected: deliveryType == DeliveryType.delivery,
                        ),
                    ],
                  ),
                ),
              if (deliveryType == DeliveryType.delivery) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _addressController,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.fullStreetAddress],
                  decoration: const InputDecoration(
                    labelText: 'Adresa za dostavu',
                    hintText: 'Ulica i broj, grad',
                    prefixIcon: Icon(Icons.home_outlined),
                  ),
                  validator: (value) => MyValidators.requiredValidator(
                    value,
                    'Adresa za dostavu',
                  ),
                ),
              ],
              const SizedBox(height: 16),
              TextFormField(
                controller: _noteController,
                maxLength: _noteMaxLength,
                maxLines: 3,
                minLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Napomena za proizvođača (opciono)',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.edit_note),
                ),
              ),
              const SizedBox(height: 8),
              const Row(
                children: [
                  Icon(Icons.payments_outlined, color: AppColors.lightText),
                  SizedBox(width: 8),
                  Expanded(
                    child: SubtitleTextWidget(
                      label: 'Plaćanje pri preuzimanju ili pouzećem.',
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: PrimaryButton(
              label: 'Potvrdi porudžbinu',
              icon: Icons.check,
              isLoading: _isLoading,
              onPressed: deliveryType == null
                  ? null
                  : () => _placeOrder(salas, deliveryType),
            ),
          ),
        ),
      ),
    );
  }
}

class _DeliveryOption extends StatelessWidget {
  const _DeliveryOption({
    required this.value,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isSelected,
  });

  final DeliveryType value;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    // Material (a ne Container) da bi se video efekat dodira na stavci.
    return Material(
      color: AppColors.creamCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? AppColors.lightPrimary : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: RadioListTile<DeliveryType>(
        value: value,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        secondary: Icon(icon, color: AppColors.lightPrimary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
      ),
    );
  }
}
