import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sa_salasa/consts/app_colors.dart';
import 'package:sa_salasa/providers/user_provider.dart';
import 'package:sa_salasa/screens/auth/login_screen.dart';

class AppFunctions {
  static Future<void> showErrorDialog({
    required BuildContext context,
    required String message,
    String title = 'Greška',
  }) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.error_outline, color: AppColors.error, size: 40),
        title: Text(title),
        content: Text(message, textAlign: TextAlign.center),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('U redu'),
          ),
        ],
      ),
    );
  }

  // Vraća true samo ako korisnik izabere "Da".
  static Future<bool> showConfirmDialog({
    required BuildContext context,
    required String title,
    required String message,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Ne'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Da'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  static void showSnackBar(
    BuildContext context,
    String text, {
    bool isError = false,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          backgroundColor: isError ? AppColors.error : null,
        ),
      );
  }

  // Vraća true ako je korisnik prijavljen; gostu nudi prijavu i vraća false.
  static Future<bool> requireLogin(BuildContext context) async {
    if (!context.read<UserProvider>().isGuest) return true;

    final goToLogin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(
          Icons.lock_outline,
          color: AppColors.lightPrimary,
          size: 40,
        ),
        title: const Text('Potrebna je prijava'),
        content: const Text(
          'Za ovu radnju morate biti prijavljeni.',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Odustani'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Prijavi se'),
          ),
        ],
      ),
    );
    if (goToLogin == true && context.mounted) {
      Navigator.of(context).pushNamed(LoginScreen.routeName);
    }
    return false;
  }
}
