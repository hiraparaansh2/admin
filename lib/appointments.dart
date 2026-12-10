import 'package:admin/colors.dart';
import 'package:admin/services/admin_api.dart';
import 'package:admin/services/api_error.dart';
import 'package:admin/services/models.dart';
import 'package:admin/widgets/common.dart';
import 'package:flutter/material.dart';

/// Every appointment booked in the HerHealth app. Filter by status; cancel active ones.
class appointments extends StatefulWidget {
  const appointments({super.key});

  @override
  State<appointments> createState() => appointmentsstate();
}

class appointmentsstate extends State<appointments> {
  static const statuses = ['REQUESTED', 'CONFIRMED', 'COMPLETED', 'CANCELLED'];

  String? status;
  int page = 0;
  late Future<PageResult<Appointment>> future = load();

  Future<PageResult<Appointment>> load() => loadPageWithFallback<PageResult<Appointment>>(
        page,
        (p) => AdminApi.appointments(status: status, page: p),
        (r) => r.items.isEmpty,
        (p) => page = p,
      );

  void reload({bool resetPage = false}) => setState(() {
        if (resetPage) page = 0;
        future = load();
      });

  Future<void> cancel(Appointment a) async {
    final ok = await confirmDialog(context, 'Cancel appointment?',
        '${a.patientName} with ${a.doctorName} on ${formatDate(a.date)} at ${a.time}.', confirmLabel: 'Cancel it');
    if (!ok || !mounted) return;
    try {
      await AdminApi.cancelAppointment(a.publicId);
      if (!mounted) return;
      showSnack(context, 'Appointment cancelled.');
      reload();
    } catch (e) {
      if (mounted) showSnack(context, apiErrorMessage(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SectionHeader(
          title: 'Appointments',
          subtitle: 'Booked by patients in the HerHealth app.',
          actions: [IconButton(onPressed: reload, icon: const Icon(Icons.refresh, color: colors.purple))],
        ),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              chip('All', status == null, () {
                status = null;
                reload(resetPage: true);
              }),
              for (final s in statuses)
                chip(prettyEnum(s), status == s, () {
                  status = s;
                  reload(resetPage: true);
                }),
            ],
          ),
        ),
        Expanded(
          child: AppointmentList(
            future: future,
            onRetry: reload,
            onCancel: cancel,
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

/// Paged list of appointment cards, shared by Appointments and Payments.
class AppointmentList extends StatelessWidget {
  final Future<PageResult<Appointment>> future;
  final VoidCallback onRetry;
  final ValueChanged<int> onPage;
  final void Function(Appointment)? onCancel;
  final bool paymentFocus;

  const AppointmentList({
    super.key,
    required this.future,
    required this.onRetry,
    required this.onPage,
    this.onCancel,
    this.paymentFocus = false,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PageResult<Appointment>>(
      future: future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) return const Loading();
        if (snap.hasError) return ErrorState(message: apiErrorMessage(snap.error!), onRetry: onRetry);
        final result = snap.data!;
        if (result.items.isEmpty) return const EmptyState(icon: Icons.event_busy, message: 'Nothing here yet.');
        return Column(children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: result.items.length,
              itemBuilder: (context, i) => card(result.items[i]),
            ),
          ),
          Pager(page: result.page, totalPages: result.totalPages, totalItems: result.totalItems, onPage: onPage),
        ]);
      },
    );
  }

  Widget card(Appointment a) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              CircleAvatar(
                backgroundColor: colors.purple100,
                child: Icon(a.type == 'VIDEO' ? Icons.videocam : Icons.local_hospital, color: colors.purple800),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${a.patientName ?? 'Patient'}  →  ${a.doctorName ?? 'Doctor'}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  Text([a.doctorSpecialization, a.patientPhone].whereType<String>().join(' · '),
                      style: const TextStyle(color: Colors.grey)),
                ]),
              ),
              paymentFocus ? StatusChip(a.paymentStatus) : StatusChip(a.status),
            ]),
            const SizedBox(height: 10),
            Wrap(spacing: 18, runSpacing: 4, children: [
              info(Icons.calendar_today, formatDate(a.date)),
              info(Icons.access_time, a.time),
              info(Icons.category_outlined, prettyEnum(a.type)),
              info(Icons.currency_rupee, '${formatMoney(a.fee)} · ${prettyEnum(a.paymentStatus)}'),
              if (paymentFocus) info(Icons.flag_outlined, prettyEnum(a.status)),
            ]),
            if (!paymentFocus && a.reason != null && a.reason!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text('Reason: ${a.reason}'),
            ],
            if (!paymentFocus && a.doctorNotes != null && a.doctorNotes!.isNotEmpty)
              Text("Doctor's notes: ${a.doctorNotes}", style: const TextStyle(fontStyle: FontStyle.italic)),
            if (onCancel != null && a.isActive)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => onCancel!(a),
                  icon: const Icon(Icons.close, color: Colors.red),
                  label: const Text('Cancel', style: TextStyle(color: Colors.red)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget info(IconData icon, String text) => Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 16, color: colors.purple),
        const SizedBox(width: 4),
        Text(text),
      ]);
}
