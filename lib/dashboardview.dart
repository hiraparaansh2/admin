import 'package:admin/colors.dart';
import 'package:admin/services/admin_api.dart';
import 'package:admin/services/api_error.dart';
import 'package:admin/services/models.dart';
import 'package:admin/widgets/common.dart';
import 'package:flutter/material.dart';

/// Live overview of the whole platform, from GET /api/admin/stats.
class dashboardview extends StatefulWidget {
  /// Opens another menu section (3 doctors, 4 patients, 5 appointments, 6 payments).
  final ValueChanged<int> onOpen;
  const dashboardview({super.key, required this.onOpen});

  @override
  State<dashboardview> createState() => dashboardviewstate();
}

class dashboardviewstate extends State<dashboardview> {
  late Future<AdminStats> future = AdminApi.stats();

  void reload() => setState(() => future = AdminApi.stats());

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        reload();
        try {
          await future;
        } catch (_) {}
      },
      child: FutureBuilder<AdminStats>(
        future: future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) return const Loading();
          if (snap.hasError) return ErrorState(message: apiErrorMessage(snap.error!), onRetry: reload);
          final s = snap.data!;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text('Welcome to Admin Dashboard', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('Live numbers from the HerHealth platform.', style: TextStyle(fontSize: 16, color: Colors.grey)),
              const SizedBox(height: 24),
              Wrap(
                spacing: 15,
                runSpacing: 15,
                children: [
                  card('Doctors', '${s.doctors}', Icons.medical_services_outlined, Colors.blue, 3,
                      sub: '${s.availableDoctors} bookable'),
                  card('Patients', '${s.patients}', Icons.people_outline, Colors.green, 4),
                  card('Appointments', '${s.totalAppointments}', Icons.calendar_month, Colors.orange, 5,
                      sub: '${s.appointmentsToday} today'),
                  card('Revenue', formatMoney(s.revenuePaid), Icons.payment, colors.purple, 6, sub: 'paid'),
                  card('Suspended', '${s.suspendedUsers}', Icons.block, Colors.red, 4, sub: 'accounts'),
                  card('Admins', '${s.admins}', Icons.admin_panel_settings, colors.purple800, null),
                ],
              ),
              const SizedBox(height: 28),
              const Text('Appointments by status', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: s.appointmentsByStatus.entries.map((e) {
                      final total = s.totalAppointments == 0 ? 1 : s.totalAppointments;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(children: [
                          SizedBox(width: 110, child: StatusChip(e.key)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: e.value / total,
                                minHeight: 12,
                                color: statusColor(e.key),
                                backgroundColor: colors.purple50,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(width: 36, child: Text('${e.value}', textAlign: TextAlign.end)),
                        ]),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget card(String title, String value, IconData icon, Color color, int? menu, {String? sub}) {
    return SizedBox(
      width: 200,
      child: Card(
        elevation: 3,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: InkWell(
          onTap: menu == null ? null : () => widget.onOpen(menu),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 36, color: color),
                const SizedBox(height: 12),
                Text(value, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                if (sub != null) Text(sub, style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
