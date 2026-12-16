import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sa_salasa/consts/validator.dart';
import 'package:sa_salasa/providers/user_provider.dart';
import 'package:sa_salasa/services/app_functions.dart';
import 'package:sa_salasa/widgets/empty_state_widget.dart';
import 'package:sa_salasa/widgets/primary_button.dart';
import 'package:sa_salasa/widgets/title_text.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  static const routeName = '/edit-profile';

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _cityController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<UserProvider>().currentUser;
    _nameController.text = user?.name ?? '';
    _cityController.text = user?.city ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    await context.read<UserProvider>().updateProfile(
      name: _nameController.text,
      city: _cityController.text,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);
    AppFunctions.showSnackBar(context, 'Profil je sačuvan');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().currentUser;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(title: const TitlesTextWidget(label: 'Izmeni profil')),
        body: user == null
            ? const EmptyStateWidget(
                icon: Icons.lock_outline,
                title: 'Niste prijavljeni',
              )
            : Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Ime i prezime',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: MyValidators.nameValidator,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _cityController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: 'Grad',
                        prefixIcon: Icon(Icons.location_city_outlined),
                      ),
                      validator: (value) =>
                          MyValidators.requiredValidator(value, 'Grad'),
                      onFieldSubmitted: (_) => _save(),
                    ),
                    const SizedBox(height: 16),
                    // Email se ne menja (biće vezan za nalog u bazi).
                    TextFormField(
                      initialValue: user.email,
                      readOnly: true,
                      enabled: false,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        helperText: 'Email adresa ne može da se menja.',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),
                    const SizedBox(height: 28),
                    PrimaryButton(
                      label: 'Sačuvaj',
                      icon: Icons.save_outlined,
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
