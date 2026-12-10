import 'dart:async';

import 'package:admin/colors.dart';
import 'package:admin/services/admin_api.dart';
import 'package:admin/services/api_error.dart';
import 'package:admin/services/models.dart';
import 'package:admin/widgets/common.dart';
import 'package:flutter/material.dart';

/// Registered accounts (patients by default). Admins can search, suspend / re-activate and change roles.
class patientmanagement extends StatefulWidget {
  const patientmanagement({super.key});

  @override
  State<patientmanagement> createState() => patientmanagementstate();
}

class patientmanagementstate extends State<patientmanagement> {
  final searchcontroller = TextEditingController();
  Timer? debounce;
  String? role = 'PATIENT';
  String? status;
  int page = 0;
  late Future<PageResult<AdminUser>> future = load();

  @override
  void dispose() {
    debounce?.cancel();
    searchcontroller.dispose();
    super.dispose();
  }

  Future<PageResult<AdminUser>> load() => loadPageWithFallback<PageResult<AdminUser>>(
        page,
        (p) => AdminApi.users(role: role, status: status, query: searchcontroller.text, page: p),
        (r) => r.items.isEmpty,
        (p) => page = p,
      );

  void reload({bool resetPage = false}) => setState(() {
        if (resetPage) page = 0;
        future = load();
      });

  Future<void> apply(Future<Object?> Function() action, String done) async {
    try {
      await action();
      if (!mounted) return;
      showSnack(context, done);
      reload();
    } catch (e) {
      if (mounted) showSnack(context, apiErrorMessage(e), error: true);
    }
  }

  Future<void> toggleStatus(AdminUser u) async {
    final suspend = u.status == 'ACTIVE';
    final ok = await confirmDialog(
      context,
      suspend ? 'Suspend account?' : 'Re-activate account?',
      suspend
          ? '${u.name ?? u.email} will no longer be able to use HerHealth.'
          : '${u.name ?? u.email} will be able to use HerHealth again.',
      confirmLabel: suspend ? 'Suspend' : 'Re-activate',
    );
    if (!ok || !mounted) return;
    await apply(() => AdminApi.updateUser(u.publicId, status: suspend ? 'INACTIVE' : 'ACTIVE'),
        suspend ? 'Account suspended.' : 'Account re-activated.');
  }

  Future<void> changeRole(AdminUser u) async {
    final newRole = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text('Role for ${u.name ?? u.email ?? 'user'}'),
        children: [
          for (final r in const ['PATIENT', 'DOCTOR', 'ADMIN'])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, r),
              child: Row(children: [
                Icon(r == u.role ? Icons.radio_button_checked : Icons.radio_button_off, color: colors.purple),
                const SizedBox(width: 10),
                Text(prettyEnum(r)),
              ]),
            ),
        ],
      ),
    );
    if (newRole == null || newRole == u.role || !mounted) return;
    if (newRole == 'ADMIN') {
      final ok = await confirmDialog(context, 'Make admin?',
          '${u.name ?? u.email} will get full access to this admin panel.', confirmLabel: 'Make admin');
      if (!ok || !mounted) return;
    }
    await apply(() => AdminApi.updateUser(u.publicId, role: newRole), 'Role changed to ${prettyEnum(newRole)}.');
  }

  Widget dropdown(String hint, String? value, Map<String?, String> options, ValueChanged<String?> onChanged) {
    return DropdownButton<String?>(
      value: value,
      hint: Text(hint),
      items: options.entries.map((e) => DropdownMenuItem<String?>(value: e.key, child: Text(e.value))).toList(),
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SectionHeader(
          title: 'Patient Management',
          subtitle: 'Accounts are created when people register in the HerHealth app.',
          actions: [
            SizedBox(
              width: 280,
              child: TextField(
                controller: searchcontroller,
                decoration: InputDecoration(
                  hintText: 'Search name, email or phone',
                  prefixIcon: const Icon(Icons.search, color: colors.purple),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
                  isDense: true,
                ),
                onChanged: (_) {
                  debounce?.cancel();
                  debounce = Timer(const Duration(milliseconds: 400), () {
                    if (mounted) reload(resetPage: true);
                  });
                },
              ),
            ),
            dropdown('Role', role, const {'PATIENT': 'Patients', 'DOCTOR': 'Doctors', 'ADMIN': 'Admins', null: 'All roles'},
                (v) {
              role = v;
              reload(resetPage: true);
            }),
            dropdown('Status', status, const {null: 'All statuses', 'ACTIVE': 'Active', 'INACTIVE': 'Suspended'}, (v) {
              status = v;
              reload(resetPage: true);
            }),
          ],
        ),
        Expanded(
          child: FutureBuilder<PageResult<AdminUser>>(
            future: future,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) return const Loading();
              if (snap.hasError) return ErrorState(message: apiErrorMessage(snap.error!), onRetry: reload);
              final result = snap.data!;
              if (result.items.isEmpty) return const EmptyState(icon: Icons.person_off, message: 'No accounts match.');
              return Column(children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: result.items.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final u = result.items[i];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: colors.purple100,
                          child: Text(
                            (u.name?.isNotEmpty ?? false) ? u.name![0].toUpperCase() : '?',
                            style: const TextStyle(color: colors.purple800, fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(u.name ?? '(no name)'),
                        subtitle: Text([
                          if (u.email != null) u.email!,
                          if (u.phone != null) u.phone!,
                          prettyEnum(u.role),
                          if (u.createdAt != null) 'joined ${formatDate(u.createdAt!)}',
                          if (u.lastLoginAt != null) 'last login ${formatDateTime(u.lastLoginAt!)}',
                        ].join(' · ')),
                        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                          StatusChip(u.status, label: u.status == 'ACTIVE' ? 'Active' : 'Suspended'),
                          PopupMenuButton<String>(
                            onSelected: (v) => v == 'role' ? changeRole(u) : toggleStatus(u),
                            itemBuilder: (_) => [
                              const PopupMenuItem(value: 'role', child: Text('Change role')),
                              PopupMenuItem(value: 'status', child: Text(u.status == 'ACTIVE' ? 'Suspend' : 'Re-activate')),
                            ],
                          ),
                        ]),
                      );
                    },
                  ),
                ),
                Pager(
                  page: result.page,
                  totalPages: result.totalPages,
                  totalItems: result.totalItems,
                  onPage: (p) {
                    page = p;
                    reload();
                  },
                ),
              ]);
            },
          ),
        ),
      ],
    );
  }
}
