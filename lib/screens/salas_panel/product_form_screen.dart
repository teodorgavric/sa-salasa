import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:sa_salasa/consts/app_colors.dart';
import 'package:sa_salasa/consts/validator.dart';
import 'package:sa_salasa/models/product_model.dart';
import 'package:sa_salasa/providers/products_provider.dart';
import 'package:sa_salasa/providers/user_provider.dart';
import 'package:sa_salasa/services/app_functions.dart';
import 'package:sa_salasa/widgets/empty_state_widget.dart';
import 'package:sa_salasa/widgets/primary_button.dart';
import 'package:sa_salasa/widgets/products/product_image.dart';
import 'package:sa_salasa/widgets/title_text.dart';

enum _ImageAction { camera, gallery, remove }

// Dodavanje (argument null) ili izmena proizvoda (productId).
class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key});

  static const routeName = '/product-form';

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _unitController = TextEditingController();
  final _quantityController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _picker = ImagePicker();

  ProductModel? _product;
  String? _category;
  // Putanja izabrane slike (u KT3 ovde dolazi adresa sa servera).
  String _imageUrl = '';
  bool _isLoading = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final productId = ModalRoute.of(context)?.settings.arguments as String?;
    final product = productId == null
        ? null
        : context.read<ProductsProvider>().findById(productId);
    _product = product;
    if (product != null) {
      _nameController.text = product.name;
      _category = product.category;
      _priceController.text = _priceText(product.price);
      _unitController.text = product.unit;
      _quantityController.text = '${product.quantity}';
      _descriptionController.text = product.description;
      _imageUrl = product.imageUrl;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _unitController.dispose();
    _quantityController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  bool get _isEdit => _product != null;

  // 1200.0 -> "1200", 99.5 -> "99.5"
  static String _priceText(double price) => price == price.roundToDouble()
      ? price.toStringAsFixed(0)
      : price.toString();

  Future<void> _chooseImage() async {
    FocusScope.of(context).unfocus();
    final action = await showModalBottomSheet<_ImageAction>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Kamera'),
              onTap: () => Navigator.of(ctx).pop(_ImageAction.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Galerija'),
              onTap: () => Navigator.of(ctx).pop(_ImageAction.gallery),
            ),
            if (_imageUrl.isNotEmpty)
              ListTile(
                leading: const Icon(
                  Icons.delete_outline,
                  color: AppColors.error,
                ),
                title: const Text(
                  'Ukloni sliku',
                  style: TextStyle(color: AppColors.error),
                ),
                onTap: () => Navigator.of(ctx).pop(_ImageAction.remove),
              ),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;

    if (action == _ImageAction.remove) {
      setState(() => _imageUrl = '');
      return;
    }
    try {
      final file = await _picker.pickImage(
        source: action == _ImageAction.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        maxWidth: 1200,
        imageQuality: 80,
      );
      if (file == null || !mounted) return;
      setState(() => _imageUrl = file.path);
    } catch (_) {
      if (!mounted) return;
      AppFunctions.showSnackBar(
        context,
        'Slika nije mogla da se učita. Proverite dozvole aplikacije.',
        isError: true,
      );
    }
  }

  Future<void> _save(String salasId) async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final provider = context.read<ProductsProvider>();
    final name = _nameController.text.trim();
    final price = double.parse(
      _priceController.text.trim().replaceAll(',', '.'),
    );
    final quantity = int.parse(_quantityController.text.trim());

    if (_isEdit) {
      await provider.updateProduct(
        _product!.copyWith(
          name: name,
          category: _category,
          description: _descriptionController.text.trim(),
          price: price,
          quantity: quantity,
          unit: _unitController.text.trim(),
          imageUrl: _imageUrl,
        ),
      );
    } else {
      await provider.addProduct(
        salasId: salasId,
        name: name,
        category: _category!,
        description: _descriptionController.text,
        price: price,
        quantity: quantity,
        unit: _unitController.text,
        imageUrl: _imageUrl,
      );
    }
    if (!mounted) return;
    setState(() => _isLoading = false);
    AppFunctions.showSnackBar(
      context,
      _isEdit ? 'Proizvod je sačuvan' : 'Proizvod je dodat',
    );
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final product = _product!;
    final confirmed = await AppFunctions.showConfirmDialog(
      context: context,
      title: 'Brisanje proizvoda',
      message: 'Da li želite da obrišete ${product.name}?',
    );
    if (!confirmed || !mounted) return;
    await context.read<ProductsProvider>().deleteProduct(product.id);
    if (!mounted) return;
    AppFunctions.showSnackBar(context, 'Proizvod je obrisan');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final salasId = context.watch<UserProvider>().currentUser?.salasId;
    final categories = context.read<ProductsProvider>().categories;
    // Proizvod može da menja samo vlasnik salaša kome pripada.
    if (salasId == null || (_product != null && _product!.salasId != salasId)) {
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
            label: _isEdit ? 'Izmeni proizvod' : 'Novi proizvod',
          ),
          actions: [
            if (_isEdit)
              IconButton(
                tooltip: 'Obriši proizvod',
                icon: const Icon(Icons.delete_outline, color: AppColors.error),
                onPressed: _isLoading ? null : _delete,
              ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              _ImagePickerBox(imageUrl: _imageUrl, onTap: _chooseImage),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                maxLength: 50,
                decoration: const InputDecoration(
                  labelText: 'Naziv proizvoda',
                  prefixIcon: Icon(Icons.label_outline),
                ),
                validator: (value) =>
                    MyValidators.requiredValidator(value, 'Naziv proizvoda'),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Kategorija',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: [
                  for (final category in categories)
                    DropdownMenuItem(
                      value: category.id,
                      child: Row(
                        children: [
                          Icon(
                            category.icon,
                            size: 20,
                            color: AppColors.lightPrimary,
                          ),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              category.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
                onChanged: (value) => setState(() => _category = value),
                validator: (value) =>
                    value == null ? 'Izaberite kategoriju.' : null,
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Cena',
                        suffixText: 'din',
                      ),
                      validator: MyValidators.priceValidator,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _unitController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Jedinica',
                        hintText: 'kg, tegla 900 g…',
                      ),
                      validator: (value) =>
                          MyValidators.requiredValidator(value, 'Jedinica'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Količina na lageru',
                  helperText: '0 znači da je proizvod rasprodat.',
                  prefixIcon: Icon(Icons.inventory_2_outlined),
                ),
                validator: MyValidators.quantityValidator,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                textCapitalization: TextCapitalization.sentences,
                minLines: 3,
                maxLines: 6,
                maxLength: 500,
                decoration: const InputDecoration(
                  labelText: 'Opis',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Sačuvaj',
                icon: Icons.save_outlined,
                isLoading: _isLoading,
                onPressed: () => _save(salasId),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImagePickerBox extends StatelessWidget {
  const _ImagePickerBox({required this.imageUrl, required this.onTap});

  final String imageUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 10,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          color: AppColors.creamCard,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ImageFromSource(
                  source: imageUrl,
                  placeholder: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_a_photo_outlined,
                        size: 44,
                        color: AppColors.lightPrimary.withValues(alpha: 0.8),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Dodaj fotografiju',
                        style: TextStyle(
                          color: AppColors.lightPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                if (imageUrl.isNotEmpty)
                  Positioned(
                    right: 10,
                    bottom: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.edit, size: 16, color: Colors.white),
                          SizedBox(width: 4),
                          Text(
                            'Promeni',
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
