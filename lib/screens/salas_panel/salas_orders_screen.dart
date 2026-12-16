import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sa_salasa/models/order_model.dart';
import 'package:sa_salasa/providers/order_provider.dart';
import 'package:sa_salasa/providers/salas_provider.dart';
import 'package:sa_salasa/providers/user_provider.dart';
import 'package:sa_salasa/screens/inner_screen/orders/order_card.dart';
import 'package:sa_salasa/screens/inner_screen/orders/order_details_screen.dart';
import 'package:sa_salasa/widgets/empty_state_widget.dart';
import 'package:sa_salasa/widgets/title_text.dart';

class SalasOrdersScreen extends StatelessWidget {
  const SalasOrdersScreen({super.key});

  static const routeName = '/salas-orders';

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final salasId = userProvider.currentUser?.salasId;
    final salas = salasId == null
        ? null
        : context.watch<SalasProvider>().findById(salasId);

    if (salas == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyStateWidget(
          icon: Icons.agriculture_outlined,
          title: 'Nemate salaš',
        ),
      );
    }

    final orders = context.watch<OrderProvider>().ordersForSalas(salas.id);
    List<OrderModel> withStatus(Set<OrderStatus> statuses) =>
        orders.where((o) => statuses.contains(o.status)).toList();

    final tabs = [
      (
        label: 'Nove',
        orders: withStatus({OrderStatus.newOrder}),
        empty: 'Nema novih porudžbina',
      ),
      (
        label: 'U toku',
        orders: withStatus({OrderStatus.accepted, OrderStatus.ready}),
        empty: 'Nema porudžbina u toku',
      ),
      (
        label: 'Završene',
        orders: withStatus({OrderStatus.completed, OrderStatus.rejected}),
        empty: 'Nema završenih porudžbina',
      ),
    ];

    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: const TitlesTextWidget(label: 'Porudžbine salaša'),
          bottom: TabBar(
            tabs: [
              for (final tab in tabs)
                Tab(text: '${tab.label} (${tab.orders.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            for (final tab in tabs)
              tab.orders.isEmpty
                  ? EmptyStateWidget(
                      icon: Icons.receipt_long_outlined,
                      title: tab.empty,
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: tab.orders.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final order = tab.orders[index];
                        return OrderCard(
                          order: order,
                          salasName: salas.name,
                          buyerName:
                              userProvider.findById(order.buyerId)?.name ??
                              'Nepoznat kupac',
                          onTap: () => Navigator.of(context).pushNamed(
                            OrderDetailsScreen.routeName,
                            arguments: OrderDetailsArgs(
                              orderId: order.id,
                              isSellerView: true,
                            ),
                          ),
                        );
                      },
                    ),
          ],
        ),
      ),
    );
  }
}
