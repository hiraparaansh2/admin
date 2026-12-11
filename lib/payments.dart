import 'package:admin/services/api_service.dart';
import 'package:admin/widgets/common.dart';
import 'package:flutter/material.dart';

/// PAYMENTS (read only). These are DEMO payments: no real money moves.
/// The backend creates each payment as PENDING and only the backend marks it SUCCESS or FAILED.
///
/// GET /api/admin/payments?status=PENDING|SUCCESS|FAILED
class payments extends StatefulWidget {
  const payments({super.key});

  @override
  State<payments> createState() => _paymentsState();
}

class _paymentsState extends State<payments> {
  final GlobalKey<AsyncViewState<List>> _view = GlobalKey();
  String _status = '';

  @override
  Widget build(BuildContext context) {
    return AdminPage(
      title: 'Payments',
      subtitle: 'Demo payments made for appointments',
      actions: [
        FilterDropdown(
          value: _status,
          options: const {'': 'All', 'SUCCESS': 'Successful', 'PENDING': 'Pending', 'FAILED': 'Failed'},
          onChanged: (v) {
            setState(() => _status = v);
            _view.currentState?.reload();
          },
        ),
      ],
      child: AsyncView<List>(
        key: _view,
        load: () async => await ApiService.get('admin/payments${_status.isEmpty ? '' : '?status=$_status'}') as List,
        builder: (context, list) {
          // Total of the successful payments in the list that is shown
          num total = 0;
          for (final p in list) {
            if (p['paymentStatus'] == 'SUCCESS') total += num.tryParse('${p['amount']}') ?? 0;
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${list.length} payment(s) • successful total ${money(total)}',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              Expanded(
                child: TableCard(
                  emptyText: 'No payments.',
                  columns: const ['Created', 'Patient', 'Doctor', 'Appointment', 'Amount', 'Method', 'Transaction', 'Status', 'Paid at'],
                  rows: [
                    for (final p in list)
                      [
                        Text(formatDateTime(p['createdAt'])),
                        cellText(p['userName'], width: 150),
                        cellText('Dr. ${p['doctorName']}', width: 160),
                        Text(formatDate(p['appointmentDate'])),
                        Text(money(p['amount']), style: const TextStyle(fontWeight: FontWeight.w600)),
                        Text('${p['paymentMethod'] ?? ''}'.replaceAll('_', ' ')),
                        cellText(p['transactionId'] ?? '-', width: 170),
                        StatusChip(p['paymentStatus'] ?? ''),
                        Text(p['paidAt'] == null ? '-' : formatDateTime(p['paidAt'])),
                      ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
