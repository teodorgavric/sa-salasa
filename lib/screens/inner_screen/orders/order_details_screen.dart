import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sa_salasa/consts/app_colors.dart';
import 'package:sa_salasa/consts/app_constants.dart';
import 'package:sa_salasa/models/order_model.dart';
import 'package:sa_salasa/models/user_model.dart';
import 'package:sa_salasa/providers/order_provider.dart';
import 'package:sa_salasa/providers/products_provider.dart';
import 'package:sa_salasa/providers/salas_provider.dart';
import 'package:sa_salasa/providers/user_provider.dart';
import 'package:sa_salasa/screens/inner_screen/salas_details_screen.dart';
import 'package:sa_salasa/services/app_functions.dart';
import 'package:sa_salasa/widgets/empty_state_widget.dart';
import 'package:sa_salasa/widgets/orders/status_badge.dart';
import 'package:sa_salasa/widgets/primary_button.dart';
import 'package:sa_salasa/widgets/section_header.dart';
import 'package:sa_salasa/widgets/subtitle_text.dart';
import 'package:sa_salasa/widgets/title_text.dart';

// Argumenti ekrana; može se poslati i samo orderId (String).
class OrderDetailsArgs {
  const OrderDetailsArgs({required this.orderId, this.isSellerView = false});

  final String orderId;
  // Prikaz za proizvođača: podaci o kupcu i dugmad za promenu statusa.
  final bool isSellerView;
}

class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({super.key});

  static const routeName = '/order-details';

  static OrderDetailsArgs? _readArgs(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is OrderDetailsArgs) return args;
    if (args is String) return OrderDetailsArgs(orderId: args);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final args = _readArgs(context);
    final user = context.watch<UserProvider>().currentUser;
    final order = args == null
        ? null
        : context.watch<OrderProvider>().findById(args.orderId);
    final salas = order == null
        ? null
        : context.watch<SalasProvider>().findById(order.salasId);

    // Porudžbinu vide kupac, vlasnik salaša i administrator.
    final canView =
        order != null &&
        user != null &&
        (user.id == order.buyerId ||
            user.id == salas?.ownerId ||
            user.role == UserRole.admin);

    if (!canView) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyStateWidget(
          icon: Icons.receipt_long_outlined,
          title: 'Porudžbina nije dostupna',
        ),
      );
    }

    // Dugmad vidi samo vlasnik salaša, i to u režimu proizvođača.
    final isSeller = args!.isSellerView && user.id == salas?.ownerId;
    final buyer = isSeller
        ? context.read<UserProvider>().findById(order.buyerId)
        : null;

    return Scaffold(
      appBar: AppBar(
        title: TitlesTextWidget(
          label: 'Porudžbina ${AppConstants.shortOrderNumber(order.id)}',
          maxLines: 1,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: SubtitleTextWidget(
                  label: AppConstants.formatDateTime(order.createdAt),
                  fontSize: 14,
                ),
              ),
              StatusBadge(status: order.status),
            ],
          ),
          const SizedBox(height: 16),
          _StatusProgress(status: order.status),
          const SizedBox(height: 24),
          if (isSeller) ...[
            const SectionHeader(title: 'Kupac'),
            const SizedBox(height: 4),
            _BuyerCard(buyer: buyer),
            const SizedBox(height: 20),
          ],
          const SectionHeader(title: 'Salaš'),
          const SizedBox(height: 4),
          Card(
            clipBehavior: Clip.antiAlias,
            child: salas == null
                ? const ListTile(
                    leading: Icon(Icons.agriculture_outlined),
                    title: Text('Salaš više nije dostupan'),
                  )
                : ListTile(
                    leading: const Icon(
                      Icons.agriculture,
                      color: AppColors.lightPrimary,
                    ),
                    title: Text(
                      salas.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text('${salas.city} · tel. ${salas.phone}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).pushNamed(
                      SalasDetailsScreen.routeName,
                      arguments: salas.id,
                    ),
                  ),
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Stavke'),
          const SizedBox(height: 4),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  for (final item in order.items) _OrderItemRow(item: item),
                  const Divider(height: 16),
                  Row(
                    children: [
                      const Expanded(
                        child: TitlesTextWidget(label: 'Ukupno', fontSize: 17),
                      ),
                      TitlesTextWidget(
                        label: AppConstants.formatPrice(order.totalPrice),
                        fontSize: 18,
                        color: AppColors.lightPrimary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Preuzimanje'),
          const SizedBox(height: 4),
          Card(
            child: ListTile(
              leading: Icon(
                order.deliveryType == DeliveryType.pickup
                    ? Icons.storefront_outlined
                    : Icons.local_shipping_outlined,
                color: AppColors.lightPrimary,
              ),
              title: Text(
                order.deliveryType == DeliveryType.pickup
                    ? 'Preuzimanje na salašu'
                    : 'Dostava',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                order.deliveryType == DeliveryType.pickup
                    ? (salas == null ? '—' : '${salas.address}, ${salas.city}')
                    : (order.deliveryAddress ?? '—'),
              ),
            ),
          ),
          if (order.note != null) ...[
            const SizedBox(height: 20),
            const SectionHeader(title: 'Napomena'),
            const SizedBox(height: 4),
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.edit_note,
                  color: AppColors.lightPrimary,
                ),
                title: Text(order.note!),
              ),
            ),
          ],
          const SizedBox(height: 16),
          const SubtitleTextWidget(
            label: 'Plaćanje pri preuzimanju ili pouzećem.',
            fontSize: 13,
          ),
        ],
      ),
      bottomNavigationBar: isSeller ? _SellerActions(order: order) : null,
    );
  }
}

class _BuyerCard extends StatelessWidget {
  const _BuyerCard({required this.buyer});

  final UserModel? buyer;

  @override
  Widget build(BuildContext context) {
    final buyer = this.buyer;
    if (buyer == null) {
      return const Card(
        child: ListTile(
          leading: Icon(Icons.person_off_outlined),
          title: Text('Kupac više nema nalog'),
        ),
      );
    }
    return Card(
      child: ListTile(
        leading: const Icon(
          Icons.person_outline,
          color: AppColors.lightPrimary,
        ),
        title: Text(
          buyer.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          [buyer.email, if (buyer.city.isNotEmpty) buyer.city].join(' · '),
        ),
      ),
    );
  }
}

// Dugmad proizvođača prema trenutnom statusu porudžbine.
class _SellerActions extends StatefulWidget {
  const _SellerActions({required this.order});

  final OrderModel order;

  @override
  State<_SellerActions> createState() => _SellerActionsState();
}

class _SellerActionsState extends State<_SellerActions> {
  bool _isLoading = false;

  Future<void> _setStatus(OrderStatus status, String message) async {
    setState(() => _isLoading = true);
    await context.read<OrderProvider>().updateStatus(widget.order.id, status);
    if (!mounted) return;
    setState(() => _isLoading = false);
    AppFunctions.showSnackBar(context, message);
  }

  // Lager se umanjuje tek kad proizvođač prihvati porudžbinu.
  Future<void> _accept() async {
    final products = context.read<ProductsProvider>();
    final problem = products.stockProblem(widget.order.items);
    if (problem != null) {
      await AppFunctions.showErrorDialog(
        context: context,
        title: 'Nema dovoljno na lageru',
        message: '$problem Porudžbina ostaje nova.',
      );
      return;
    }
    setState(() => _isLoading = true);
    for (final item in widget.order.items) {
      await products.decreaseQuantity(item.productId, item.quantity);
    }
    if (!mounted) return;
    await _setStatus(OrderStatus.accepted, 'Porudžbina je prihvaćena');
  }

  Future<void> _reject() async {
    final confirmed = await AppFunctions.showConfirmDialog(
      context: context,
      title: 'Odbij porudžbinu',
      message: 'Da li ste sigurni da želite da odbijete ovu porudžbinu?',
    );
    if (!confirmed || !mounted) return;
    await _setStatus(OrderStatus.rejected, 'Porudžbina je odbijena');
  }

  @override
  Widget build(BuildContext context) {
    final Widget? content = switch (widget.order.status) {
      OrderStatus.newOrder => Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _isLoading ? null : _reject,
              icon: const Icon(Icons.close),
              label: const Text('Odbij'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: PrimaryButton(
              label: 'Prihvati',
              icon: Icons.check,
              isLoading: _isLoading,
              onPressed: _accept,
            ),
          ),
        ],
      ),
      OrderStatus.accepted => PrimaryButton(
        label: 'Označi kao spremno',
        icon: Icons.inventory_outlined,
        isLoading: _isLoading,
        onPressed: () => _setStatus(OrderStatus.ready, 'Porudžbina je spremna'),
      ),
      OrderStatus.ready => PrimaryButton(
        label: 'Završi porudžbinu',
        icon: Icons.done_all,
        isLoading: _isLoading,
        onPressed: () =>
            _setStatus(OrderStatus.completed, 'Porudžbina je završena'),
      ),
      OrderStatus.completed || OrderStatus.rejected => null,
    };
    if (content == null) return const SizedBox.shrink();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: content,
      ),
    );
  }
}

class _OrderItemRow extends StatelessWidget {
  const _OrderItemRow({required this.item});

  final OrderItem item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SubtitleTextWidget(
                  label: item.productName,
                  color: AppColors.darkText,
                  fontWeight: FontWeight.w600,
                ),
                SubtitleTextWidget(
                  label:
                      '${item.quantity} × ${AppConstants.formatPrice(item.price)}',
                  fontSize: 13,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SubtitleTextWidget(
            label: AppConstants.formatPrice(item.total),
            color: AppColors.darkText,
          ),
        ],
      ),
    );
  }
}

// Tok statusa: Nova → Prihvaćena → Spremna → Završena; Odbijena posebno.
class _StatusProgress extends StatelessWidget {
  const _StatusProgress({required this.status});

  final OrderStatus status;

  static const _steps = [
    OrderStatus.newOrder,
    OrderStatus.accepted,
    OrderStatus.ready,
    OrderStatus.completed,
  ];

  @override
  Widget build(BuildContext context) {
    if (status == OrderStatus.rejected) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.statusRejected.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.statusRejected),
        ),
        child: const Row(
          children: [
            Icon(Icons.cancel_outlined, color: AppColors.statusRejected),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Proizvođač je odbio porudžbinu.',
                style: TextStyle(
                  color: AppColors.statusRejected,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final current = _steps.indexOf(status);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.creamCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < _steps.length; i++)
            Expanded(
              child: _StepItem(
                label: _steps[i].label,
                isDone: i <= current,
                isCurrent: i == current,
                showLineBefore: i > 0,
                showLineAfter: i < _steps.length - 1,
                lineBeforeDone: i <= current,
                lineAfterDone: i < current,
              ),
            ),
        ],
      ),
    );
  }
}

class _StepItem extends StatelessWidget {
  const _StepItem({
    required this.label,
    required this.isDone,
    required this.isCurrent,
    required this.showLineBefore,
    required this.showLineAfter,
    required this.lineBeforeDone,
    required this.lineAfterDone,
  });

  final String label;
  final bool isDone;
  final bool isCurrent;
  final bool showLineBefore;
  final bool showLineAfter;
  final bool lineBeforeDone;
  final bool lineAfterDone;

  @override
  Widget build(BuildContext context) {
    const doneColor = AppColors.lightPrimary;
    final todoColor = AppColors.lightText.withValues(alpha: 0.35);

    Widget line(bool visible, bool done) => Expanded(
      child: Container(
        height: 3,
        color: visible ? (done ? doneColor : todoColor) : Colors.transparent,
      ),
    );

    return Column(
      children: [
        Row(
          children: [
            line(showLineBefore, lineBeforeDone),
            // Isto polje za sve krugove, da linija bude na istoj visini.
            SizedBox(
              width: 28,
              height: 28,
              child: Center(
                child: Container(
                  width: isCurrent ? 28 : 22,
                  height: isCurrent ? 28 : 22,
                  decoration: BoxDecoration(
                    color: isDone ? doneColor : Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDone ? doneColor : todoColor,
                      width: 2,
                    ),
                  ),
                  child: isDone
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : null,
                ),
              ),
            ),
            line(showLineAfter, lineAfterDone),
          ],
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isDone ? AppColors.darkText : AppColors.lightText,
              fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }
}
