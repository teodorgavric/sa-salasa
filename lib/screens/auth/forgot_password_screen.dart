import 'package:flutter/material.dart';
import 'package:sa_salasa/consts/app_colors.dart';
import 'package:sa_salasa/consts/validator.dart';
import 'package:sa_salasa/services/app_functions.dart';
import 'package:sa_salasa/widgets/primary_button.dart';
import 'package:sa_salasa/widgets/subtitle_text.dart';
import 'package:sa_salasa/widgets/title_text.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  static const routeName = '/forgot-password';

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  // Pravo slanje mejla dolazi uz bazu (KT3); sada samo potvrda.
  void _sendLink() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim();
    AppFunctions.showSnackBar(
      context,
      'Ako nalog postoji, poslali smo link za promenu lozinke na $email.',
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: const BoxDecoration(
                        color: AppColors.creamCard,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.lock_reset,
                        size: 48,
                        color: AppColors.lightPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const TitlesTextWidget(
                    label: 'Zaboravljena lozinka',
                    fontSize: 24,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const SubtitleTextWidget(
                    label:
                        'Unesite email adresu sa kojom ste se '
                        'registrovali. Poslaćemo vam link za postavljanje '
                        'nove lozinke.',
                    fontSize: 15,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 28),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    autocorrect: false,
                    autofillHints: const [AutofillHints.email],
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: MyValidators.emailValidator,
                    onFieldSubmitted: (_) => _sendLink(),
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: 'Pošalji link',
                    icon: Icons.send_outlined,
                    onPressed: _sendLink,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
