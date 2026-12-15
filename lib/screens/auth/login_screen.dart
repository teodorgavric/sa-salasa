import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sa_salasa/consts/app_constants.dart';
import 'package:sa_salasa/consts/validator.dart';
import 'package:sa_salasa/providers/user_provider.dart';
import 'package:sa_salasa/screens/auth/forgot_password_screen.dart';
import 'package:sa_salasa/screens/auth/register_screen.dart';
import 'package:sa_salasa/screens/root_screen.dart';
import 'package:sa_salasa/services/app_functions.dart';
import 'package:sa_salasa/widgets/password_text_field.dart';
import 'package:sa_salasa/widgets/primary_button.dart';
import 'package:sa_salasa/widgets/subtitle_text.dart';
import 'package:sa_salasa/widgets/title_text.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  static const routeName = '/login';

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocus = FocusNode();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final error = await context.read<UserProvider>().login(
      _emailController.text.trim(),
      _passwordController.text,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error != null) {
      await AppFunctions.showErrorDialog(context: context, message: error);
      return;
    }
    _goToRoot();
  }

  void _goToRoot() {
    Navigator.of(context)
        .pushNamedAndRemoveUntil(RootScreen.routeName, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Form(
              key: _formKey,
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Image.asset(
                      AppConstants.logoPath,
                      height: 110,
                      cacheWidth: 900,
                    ),
                    const SizedBox(height: 24),
                    const TitlesTextWidget(
                      label: 'Dobro došli',
                      fontSize: 26,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    const SubtitleTextWidget(
                      label:
                          'Prijavite se i kupujte domaće proizvode '
                          'direktno sa salaša.',
                      fontSize: 15,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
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
                      onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
                    ),
                    const SizedBox(height: 16),
                    PasswordTextField(
                      controller: _passwordController,
                      focusNode: _passwordFocus,
                      label: 'Lozinka',
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      // Pri prijavi se proverava samo da lozinka nije prazna.
                      validator: (value) =>
                          MyValidators.requiredValidator(value, 'Lozinka'),
                      onFieldSubmitted: (_) => _login(),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () =>
                            Navigator.of(context)
                                .pushNamed(ForgotPasswordScreen.routeName),
                        child: const Text('Zaboravili ste lozinku?'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    PrimaryButton(
                      label: 'Prijavi se',
                      icon: Icons.login,
                      isLoading: _isLoading,
                      onPressed: _login,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _isLoading ? null : _goToRoot,
                      icon: const Icon(Icons.person_outline),
                      label: const Text('Nastavi kao gost'),
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const SubtitleTextWidget(
                          label: 'Nemate nalog?',
                          fontSize: 15,
                        ),
                        TextButton(
                          onPressed: () =>
                              Navigator.of(context)
                                  .pushNamed(RegisterScreen.routeName),
                          child: const Text('Registrujte se'),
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
