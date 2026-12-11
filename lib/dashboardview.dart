import 'package:admin/colors.dart';
import 'package:admin/services/api_service.dart';
import 'package:admin/services/session.dart';
import 'package:admin/widgets/common.dart';
import 'package:flutter/material.dart';

/// DASHBOARD: the numbers of the whole system and the latest appointments.
/// GET /api/admin/stats
///
/// [onOpen] lets a card jump to another menu of the panel (the number is the menu index).
class dashboardview extends StatefulWidget {
  final void Function(int menuIndex)? onOpen;

  const dashboardview({super.key, this.onOpen});

  @override
  State<dashboardview> createState() => dashboardviewstate();
}

class dashboardviewstate extends State<dashboardview> {
  final GlobalKey<AsyncViewState<Map<String, dynamic>>> _view = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return AdminPage(
      title: 'Welcome, ${Session.name}',
      subtitle: 'Overview of HerHealth',
      actions: [
        IconButton(
          tooltip: 'Refresh',
          icon: const Icon(Icons.refresh),
          onPressed: () => _view.currentState?.reload(),
        ),
      ],
      child: AsyncView<Map<String, dynamic>>(
        key: _view,
        load: () async => Map<String, dynamic>.from(await ApiService.get('admin/stats')),
        builder: (context, s) {
          final List recent = s['recentAppointments'] ?? [];
          final double rating = ((s['averageRating'] ?? 0) as num).toDouble();
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    _card('Patients', '${s['totalUsers']}', Icons.people_outline, Colors.green, 4),
                    _card('Doctors', '${s['totalDoctors']}', Icons.medical_services_outlined, Colors.blue, 3,
                        note: '${s['verifiedDoctors']} verified'),
                    _card('Waiting for verification', '${s['pendingDoctors']}', Icons.hourglass_top, Colors.orange, 3),
                    _card('Appointments', '${s['totalAppointments']}', Icons.calendar_month, Colors.indigo, 5,
                        note: '${s['pendingAppointments']} pending • ${s['acceptedAppointments']} accepted • '
                            '${s['completedAppointments']} completed'),
                    _card('Payments received', money(s['totalPaymentsAmount']), Icons.payments_outlined,
                        colors.purple, 6,
                        note: '${s['successfulPayments']} successful (demo)'),
                    _card('Open complaints', '${s['openComplaints']}', Icons.report_problem_outlined, Colors.red, 7),
                    _card('Average rating', '★ ${rating.toStringAsFixed(1)}', Icons.star_outline, Colors.amber.shade800, 8,
                        note: '${s['totalFeedback']} review(s)'),
                  ],
                ),
                const SizedBox(height: 24),
                const Text('Latest appointments', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                SizedBox(
                  height: 420,
                  child: TableCard(
                    emptyText: 'No appointments yet.',
                    columns: const ['Booked on', 'Patient', 'Doctor', 'Date', 'Time', 'Payment', 'Status'],
                    rows: [
                      for (final a in recent)
                        [
                          Text(formatDateTime(a['createdAt'])),
                          cellText(a['userName'], width: 150),
                          cellText('Dr. ${a['doctorName']}', width: 160),
                          Text(formatDate(a['date'])),
                          Text(formatTime(a['startTime'])),
                          a['paymentStatus'] == null ? const Text('Not paid') : StatusChip(a['paymentStatus']),
                          StatusChip(a['status'] ?? ''),
                        ],
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _card(String title, String value, IconData icon, Color color, int menuIndex, {String? note}) {
    return SizedBox(
      width: 250,
      child: Card(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: colors.purple100),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: widget.onOpen == null ? null : () => widget.onOpen!(menuIndex),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: color, size: 30),
                const SizedBox(height: 10),
                Text(value, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                Text(title, style: const TextStyle(color: Colors.black54)),
                Text(note ?? '', style: const TextStyle(fontSize: 12, color: Colors.black45)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
