import 'package:admin/appointments.dart';
import 'package:admin/colors.dart';
import 'package:admin/services/admin_api.dart';
import 'package:admin/services/models.dart';
import 'package:admin/widgets/common.dart';
import 'package:flutter/material.dart';

/// Consultation fees and their payment status, taken from appointments.
/// (No online payment gateway is connected yet; statuses are recorded per appointment.)
class payments extends StatefulWidget {
  const payments({super.key});

  @override
  State<payments> createState() => _paymentsState();
}

class _paymentsState extends State<payments> {
  static const paymentStatuses = ['PENDING', 'PAID', 'REFUNDED'];

  String? paymentStatus;
  int page = 0;
  late Future<PageResult<Appointment>> future = load();
  late Future<AdminStats> stats = AdminApi.stats();

  Future<PageResult<Appointment>> load() => loadPageWithFallback<PageResult<Appointment>>(
        page,
        (p) => AdminApi.appointments(paymentStatus: paymentStatus, page: p),
        (r) => r.items.isEmpty,
        (p) => page = p,
      );

  void reload({bool resetPage = false}) => setState(() {
        if (resetPage) page = 0;
        future = load();
        stats = AdminApi.stats();
      });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SectionHeader(
          title: 'Payments',
          subtitle: 'Consultation fees per appointment.',
          actions: [
            FutureBuilder<AdminStats>(
              future: stats,
              builder: (context, snap) => snap.hasData
                  ? Chip(
                      avatar: const Icon(Icons.account_balance_wallet, color: colors.purple),
                      label: Text('Total received: ${formatMoney(snap.data!.revenuePaid)}'),
                    )
                  : const SizedBox.shrink(),
            ),
            IconButton(onPressed: reload, icon: const Icon(Icons.refresh, color: colors.purple)),
          ],
        ),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              chip('All', paymentStatus == null, () {
                paymentStatus = null;
                reload(resetPage: true);
              }),
              for (final s in paymentStatuses)
                chip(prettyEnum(s), paymentStatus == s, () {
                  paymentStatus = s;
                  reload(resetPage: true);
                }),
            ],
          ),
        ),
        Expanded(
          child: AppointmentList(
            future: future,
            paymentFocus: true,
            onRetry: reload,
            onPage: (p) {
              page = p;
              reload();
            },
          ),
        ),
      ],
    );
  }

  Widget chip(String label, bool selected, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(label: Text(label), selected: selected, selectedColor: colors.purple100, onSelected: (_) => onTap()),
      );
}
