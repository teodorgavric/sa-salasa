import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sa_salasa/consts/app_constants.dart';
import 'package:sa_salasa/consts/validator.dart';
import 'package:sa_salasa/providers/user_provider.dart';
import 'package:sa_salasa/screens/root_screen.dart';
import 'package:sa_salasa/services/app_functions.dart';
import 'package:sa_salasa/widgets/password_text_field.dart';
import 'package:sa_salasa/widgets/primary_button.dart';
import 'package:sa_salasa/widgets/subtitle_text.dart';
import 'package:sa_salasa/widgets/title_text.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  static const routeName = '/register';

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _cityController = TextEditingController();
  final _passwordController = TextEditingController();
  final _repeatPasswordController = TextEditingController();
  final _repeatPasswordFocus = FocusNode();

  // Greške se prikazuju dok korisnik kuca tek posle prvog pokušaja slanja.
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _cityController.dispose();
    _passwordController.dispose();
    _repeatPasswordController.dispose();
    _repeatPasswordFocus.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      return;
    }

    setState(() => _isLoading = true);
    final name = _nameController.text.trim();
    final error = await context.read<UserProvider>().register(
      name: name,
      email: _emailController.text.trim(),
      password: _passwordController.text,
      city: _cityController.text.trim(),
    );
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error != null) {
      await AppFunctions.showErrorDialog(context: context, message: error);
      return;
    }
    // SnackBar ostaje vidljiv i posle prelaska na RootScreen.
    AppFunctions.showSnackBar(
      context,
      'Dobro došli, ${name.split(' ').first}!',
    );
    Navigator.of(context)
        .pushNamedAndRemoveUntil(RootScreen.routeName, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            child: Form(
              key: _formKey,
              autovalidateMode: _autovalidateMode,
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Image.asset(
                      AppConstants.appIconPath,
                      height: 80,
                      cacheWidth: 240,
                    ),
                    const SizedBox(height: 16),
                    const TitlesTextWidget(
                      label: 'Napravite nalog',
                      fontSize: 26,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    const SubtitleTextWidget(
                      label:
                          'Kupujte od lokalnih proizvođača ili otvorite '
                          'svoj salaš.',
                      fontSize: 15,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 28),
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.name],
                      decoration: const InputDecoration(
                        labelText: 'Ime i prezime',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: MyValidators.nameValidator,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autocorrect: false,
                      autofillHints: const [AutofillHints.email],
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: MyValidators.emailValidator,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _cityController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.addressCity],
                      decoration: const InputDecoration(
                        labelText: 'Grad',
                        prefixIcon: Icon(Icons.location_city_outlined),
                      ),
                      validator: (value) =>
                          MyValidators.requiredValidator(value, 'Grad'),
                    ),
                    const SizedBox(height: 16),
                    PasswordTextField(
                      controller: _passwordController,
                      label: 'Lozinka',
                      autofillHints: const [AutofillHints.newPassword],
                      validator: MyValidators.passwordValidator,
                      onFieldSubmitted: (_) =>
                          _repeatPasswordFocus.requestFocus(),
                    ),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(12, 6, 12, 0),
                      child: SubtitleTextWidget(
                        label:
                            'Najmanje 8 znakova, veliko i malo slovo, '
                            'broj i specijalni znak.',
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 16),
                    PasswordTextField(
                      controller: _repeatPasswordController,
                      focusNode: _repeatPasswordFocus,
                      label: 'Ponovite lozinku',
                      textInputAction: TextInputAction.done,
                      validator: (value) =>
                          MyValidators.repeatPasswordValidator(
                            value: value,
                            password: _passwordController.text,
                          ),
                      onFieldSubmitted: (_) => _register(),
                    ),
                    const SizedBox(height: 28),
                    PrimaryButton(
                      label: 'Registruj se',
                      icon: Icons.person_add_alt_1_outlined,
                      isLoading: _isLoading,
                      onPressed: _register,
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const SubtitleTextWidget(
                          label: 'Već imate nalog?',
                          fontSize: 15,
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Prijavite se'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
