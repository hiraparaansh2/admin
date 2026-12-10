import 'package:admin/colors.dart';
import 'package:admin/services/admin_api.dart';
import 'package:admin/services/api_error.dart';
import 'package:admin/services/models.dart';
import 'package:admin/widgets/common.dart';
import 'package:flutter/material.dart';

/// Doctors who registered in the HerHealth app and filled in their clinic profile.
/// Admins can hide a doctor from patients, or suspend the doctor's account.
class managedoctors extends StatefulWidget {
  const managedoctors({super.key});

  @override
  State<managedoctors> createState() => managedoctorsstate();
}

class managedoctorsstate extends State<managedoctors> {
  late Future<List<Doctor>> future = AdminApi.doctors();
  final Set<String> busy = {};
  String search = '';

  void reload() => setState(() => future = AdminApi.doctors());

  Future<void> run(Doctor d, Future<Object?> Function() action, String done) async {
    setState(() => busy.add(d.publicId));
    try {
      await action();
      if (!mounted) return;
      showSnack(context, done);
      reload();
    } catch (e) {
      if (mounted) showSnack(context, apiErrorMessage(e), error: true);
    } finally {
      if (mounted) setState(() => busy.remove(d.publicId));
    }
  }

  Future<void> toggleSuspend(Doctor d) async {
    final suspend = d.accountStatus == 'ACTIVE';
    final ok = await confirmDialog(
      context,
      suspend ? 'Suspend doctor account?' : 'Re-activate doctor account?',
      suspend
          ? '${d.name} will not be able to log in, and patients cannot book them.'
          : '${d.name} will be able to use the app again.',
      confirmLabel: suspend ? 'Suspend' : 'Re-activate',
    );
    if (!ok || !mounted) return;
    await run(d, () => AdminApi.updateUser(d.userPublicId, status: suspend ? 'INACTIVE' : 'ACTIVE'),
        suspend ? 'Account suspended.' : 'Account re-activated.');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SectionHeader(
          title: 'Manage Doctors',
          subtitle: 'Doctors register in the HerHealth app. Control who patients can see and book.',
          actions: [
            SizedBox(
              width: 280,
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search name, specialization, city',
                  prefixIcon: const Icon(Icons.search, color: colors.purple),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
                  isDense: true,
                ),
                onChanged: (v) => setState(() => search = v.trim().toLowerCase()),
              ),
            ),
            IconButton(onPressed: reload, icon: const Icon(Icons.refresh, color: colors.purple)),
          ],
        ),
        Expanded(
          child: FutureBuilder<List<Doctor>>(
            future: future,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) return const Loading();
              if (snap.hasError) return ErrorState(message: apiErrorMessage(snap.error!), onRetry: reload);
              final list = snap.data!
                  .where((d) =>
                      search.isEmpty ||
                      [d.name, d.specialization, d.city].whereType<String>().any((s) => s.toLowerCase().contains(search)))
                  .toList();
              if (list.isEmpty) {
                return const EmptyState(icon: Icons.medical_services_outlined, message: 'No doctors found.');
              }
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                itemCount: list.length,
                itemBuilder: (context, i) => doctorCard(list[i]),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget doctorCard(Doctor d) {
    final isBusy = busy.contains(d.publicId);
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 28,
              backgroundColor: colors.purple100,
              child: Icon(Icons.medical_services, color: colors.purple800),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(d.name ?? 'Doctor', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  Text(d.specialization, style: const TextStyle(color: colors.purple700)),
                  const SizedBox(height: 4),
                  Text(
                    [
                      if (d.qualification != null) d.qualification!,
                      if (d.experienceYears != null) '${d.experienceYears} yrs',
                      if (d.city != null) d.city!,
                      'Fee ${formatMoney(d.consultationFee)}',
                      if (d.rating != null) '★ ${d.rating!.toStringAsFixed(1)}',
                    ].join(' · '),
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 6),
                  StatusChip(d.visibility == 'Visible' ? 'Visible' : 'INACTIVE', label: d.visibility),
                ],
              ),
            ),
            if (isBusy)
              const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    const Text('Shown to patients'),
                    Switch(
                      value: !d.hiddenByAdmin,
                      activeTrackColor: colors.purple300,
                      onChanged: (show) => run(d, () => AdminApi.setDoctorHidden(d.publicId, !show),
                          show ? '${d.name} is shown to patients.' : '${d.name} is hidden from patients.'),
                    ),
                  ]),
                  TextButton.icon(
                    onPressed: () => toggleSuspend(d),
                    icon: Icon(d.accountStatus == 'ACTIVE' ? Icons.block : Icons.check_circle_outline,
                        color: d.accountStatus == 'ACTIVE' ? Colors.red : Colors.green),
                    label: Text(d.accountStatus == 'ACTIVE' ? 'Suspend account' : 'Re-activate account',
                        style: TextStyle(color: d.accountStatus == 'ACTIVE' ? Colors.red : Colors.green)),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
