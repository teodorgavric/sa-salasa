import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sa_salasa/consts/app_colors.dart';
import 'package:sa_salasa/consts/validator.dart';
import 'package:sa_salasa/models/salas_model.dart';
import 'package:sa_salasa/providers/salas_provider.dart';
import 'package:sa_salasa/providers/user_provider.dart';
import 'package:sa_salasa/screens/salas_panel/salas_dashboard_screen.dart';
import 'package:sa_salasa/services/app_functions.dart';
import 'package:sa_salasa/widgets/empty_state_widget.dart';
import 'package:sa_salasa/widgets/map_placeholder.dart';
import 'package:sa_salasa/widgets/primary_button.dart';
import 'package:sa_salasa/widgets/section_header.dart';
import 'package:sa_salasa/widgets/title_text.dart';

// Otvaranje novog salaša (argument null) ili izmena postojećeg (salasId).
class SalasFormScreen extends StatefulWidget {
  const SalasFormScreen({super.key});

  static const routeName = '/salas-form';

  @override
  State<SalasFormScreen> createState() => _SalasFormScreenState();
}

class _SalasFormScreenState extends State<SalasFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _cityController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _offersPickup = true;
  bool _offersDelivery = false;
  bool _showServiceError = false;
  bool _isLoading = false;
  bool _initialized = false;
  SalasModel? _salas;
  // Računa se jednom, da ekran ne bi nestao kad korisnik dobije salaš.
  bool _canEdit = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Argument rute je dostupan tek ovde, pa se polja popunjavaju jednom.
    if (_initialized) return;
    _initialized = true;
    final salasId = ModalRoute.of(context)?.settings.arguments as String?;
    _salas = salasId == null
        ? null
        : context.read<SalasProvider>().findById(salasId);
    final user = context.read<UserProvider>().currentUser;
    // Novi salaš može da otvori samo korisnik koji ga još nema.
    _canEdit =
        user != null &&
        (_salas == null ? user.salasId == null : _salas!.ownerId == user.id);
    final salas = _salas;
    if (salas != null) {
      _nameController.text = salas.name;
      _descriptionController.text = salas.description;
      _cityController.text = salas.city;
      _addressController.text = salas.address;
      _phoneController.text = salas.phone;
      _offersPickup = salas.offersPickup;
      _offersDelivery = salas.offersDelivery;
    } else {
      _cityController.text =
          context.read<UserProvider>().currentUser?.city ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  bool get _isEdit => _salas != null;

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final servicesOk = _offersPickup || _offersDelivery;
    setState(() => _showServiceError = !servicesOk);
    final formOk = _formKey.currentState!.validate();
    if (!formOk || !servicesOk) return;

    setState(() => _isLoading = true);
    if (_isEdit) {
      await _update(_salas!);
    } else {
      await _open();
    }
  }

  Future<void> _update(SalasModel salas) async {
    await context.read<SalasProvider>().updateSalas(
      salas.copyWith(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        city: _cityController.text.trim(),
        address: _addressController.text.trim(),
        phone: _phoneController.text.trim(),
        offersPickup: _offersPickup,
        offersDelivery: _offersDelivery,
      ),
    );
    if (!mounted) return;
    setState(() => _isLoading = false);
    AppFunctions.showSnackBar(context, 'Salaš je sačuvan');
    Navigator.of(context).pop();
  }

  Future<void> _open() async {
    final userProvider = context.read<UserProvider>();
    final user = userProvider.currentUser;
    if (user == null) return;

    final salas = await context.read<SalasProvider>().openSalas(
      ownerId: user.id,
      name: _nameController.text,
      description: _descriptionController.text,
      city: _cityController.text,
      address: _addressController.text,
      phone: _phoneController.text,
      offersPickup: _offersPickup,
      offersDelivery: _offersDelivery,
    );
    await userProvider.setSalasForUser(user.id, salas.id);
    if (!mounted) return;
    setState(() => _isLoading = false);

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        icon: const Icon(
          Icons.hourglass_top,
          color: AppColors.statusNew,
          size: 40,
        ),
        title: const Text('Zahtev je poslat'),
        content: const Text(
          'Salaš će biti vidljiv kupcima kada ga administrator odobri.',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('U redu'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(SalasDashboardScreen.routeName);
  }

  @override
  Widget build(BuildContext context) {
    if (!_canEdit) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyStateWidget(
          icon: Icons.lock_outline,
          title: 'Nemate pristup',
        ),
      );
    }

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: TitlesTextWidget(
            label: _isEdit ? 'Izmeni salaš' : 'Otvori svoj salaš',
          ),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                maxLength: 50,
                decoration: const InputDecoration(
                  labelText: 'Naziv salaša',
                  prefixIcon: Icon(Icons.agriculture_outlined),
                ),
                validator: (value) =>
                    MyValidators.requiredValidator(value, 'Naziv salaša'),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                textCapitalization: TextCapitalization.sentences,
                minLines: 3,
                maxLines: 6,
                maxLength: 500,
                decoration: const InputDecoration(
                  labelText: 'Opis',
                  hintText: 'Šta proizvodite i kako',
                  alignLabelWithHint: true,
                ),
                validator: (value) =>
                    MyValidators.requiredValidator(value, 'Opis'),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _cityController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Grad',
                  prefixIcon: Icon(Icons.location_city_outlined),
                ),
                validator: (value) =>
                    MyValidators.requiredValidator(value, 'Grad'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _addressController,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Adresa',
                  prefixIcon: Icon(Icons.place_outlined),
                ),
                validator: (value) =>
                    MyValidators.requiredValidator(value, 'Adresa'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Telefon',
                  hintText: '064 123 4567',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                validator: MyValidators.phoneValidator,
              ),
              const SizedBox(height: 24),
              const SectionHeader(title: 'Način preuzimanja'),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(
                  Icons.storefront_outlined,
                  color: AppColors.lightPrimary,
                ),
                title: const Text('Preuzimanje na salašu'),
                value: _offersPickup,
                onChanged: (value) => setState(() {
                  _offersPickup = value;
                  if (value) _showServiceError = false;
                }),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(
                  Icons.local_shipping_outlined,
                  color: AppColors.lightPrimary,
                ),
                title: const Text('Dostava'),
                value: _offersDelivery,
                onChanged: (value) => setState(() {
                  _offersDelivery = value;
                  if (value) _showServiceError = false;
                }),
              ),
              if (_showServiceError)
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text(
                    'Izaberite bar jedan način preuzimanja.',
                    style: TextStyle(color: AppColors.error, fontSize: 13),
                  ),
                ),
              const SizedBox(height: 20),
              const SectionHeader(title: 'Lokacija'),
              const SizedBox(height: 8),
              const MapPlaceholder(
                height: 150,
                label: 'Lokacija na mapi',
                subtitle: 'Izbor lokacije na mapi stiže u sledećoj verziji.',
              ),
              const SizedBox(height: 28),
              PrimaryButton(
                label: _isEdit ? 'Sačuvaj' : 'Pošalji zahtev',
                icon: _isEdit ? Icons.save_outlined : Icons.send_outlined,
                isLoading: _isLoading,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
