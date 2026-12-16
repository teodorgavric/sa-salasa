import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sa_salasa/providers/order_provider.dart';
import 'package:sa_salasa/providers/salas_provider.dart';
import 'package:sa_salasa/providers/user_provider.dart';
import 'package:sa_salasa/screens/inner_screen/orders/order_card.dart';
import 'package:sa_salasa/screens/inner_screen/orders/order_details_screen.dart';
import 'package:sa_salasa/widgets/empty_state_widget.dart';
import 'package:sa_salasa/widgets/title_text.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  static const routeName = '/orders';

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().currentUser;
    final salasProvider = context.watch<SalasProvider>();
    // ordersForBuyer vraća najnovije prve.
    final orders = user == null
        ? const []
        : context.watch<OrderProvider>().ordersForBuyer(user.id);

    return Scaffold(
      appBar: AppBar(title: const TitlesTextWidget(label: 'Moje porudžbine')),
      body: user == null
          ? const EmptyStateWidget(
              icon: Icons.lock_outline,
              title: 'Niste prijavljeni',
              subtitle: 'Prijavite se da biste videli svoje porudžbine.',
            )
          : orders.isEmpty
          ? const EmptyStateWidget(
              icon: Icons.receipt_long_outlined,
              title: 'Još nemate porudžbina',
              subtitle: 'Kada nešto poručite, porudžbina će se pojaviti ovde.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final order = orders[index];
                return OrderCard(
                  order: order,
                  salasName:
                      salasProvider.findById(order.salasId)?.name ??
                      'Salaš nije dostupan',
                  onTap: () => Navigator.of(context).pushNamed(
                    OrderDetailsScreen.routeName,
                    arguments: order.id,
                  ),
                );
              },
            ),
    );
  }
}
