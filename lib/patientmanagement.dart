import 'package:admin/services/api_service.dart';
import 'package:admin/widgets/common.dart';
import 'package:flutter/material.dart';

/// USER MANAGEMENT: every account (patients, doctors, admins) with a block / unblock switch.
/// A blocked user cannot log in or call any API. The admin cannot block themself.
///
/// GET /api/admin/users?role=USER|DOCTOR|ADMIN
/// PUT /api/admin/users/{id}/enabled?value=true|false
class patientmanagement extends StatefulWidget {
  const patientmanagement({super.key});

  @override
  State<patientmanagement> createState() => patientmanagementstate();
}

class patientmanagementstate extends State<patientmanagement> {
  final GlobalKey<AsyncViewState<List>> _view = GlobalKey();
  final TextEditingController _search = TextEditingController();
  String _role = 'USER';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<List> _load() async =>
      await ApiService.get('admin/users${_role.isEmpty ? '' : '?role=$_role'}') as List;

  Future<void> _setEnabled(Map<String, dynamic> user, bool enabled) async {
    final ok = await confirm(
      context,
      enabled ? 'Unblock user?' : 'Block user?',
      enabled
          ? '${user['name']} will be able to log in again.'
          : '${user['name']} will not be able to log in or use the app.',
    );
    if (!ok) return;
    try {
      await ApiService.put('admin/users/${user['publicId']}/enabled?value=$enabled');
      if (mounted) showMessage(context, enabled ? 'User unblocked' : 'User blocked');
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message, error: true);
    }
    _view.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) {
    final String query = _search.text.trim().toLowerCase();
    return AdminPage(
      title: 'Users',
      subtitle: 'Patients, doctors and admins',
      actions: [
        FilterDropdown(
          value: _role,
          options: const {'': 'All roles', 'USER': 'Patients', 'DOCTOR': 'Doctors', 'ADMIN': 'Admins'},
          onChanged: (v) {
            setState(() => _role = v);
            _view.currentState?.reload();
          },
        ),
        SizedBox(
          width: 260,
          child: TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'Search name or email',
              prefixIcon: Icon(Icons.search),
              isDense: true,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(),
            ),
          ),
        ),
      ],
      child: AsyncView<List>(
        key: _view,
        load: _load,
        builder: (context, all) {
          final list = all
              .where((u) =>
                  query.isEmpty ||
                  '${u['name']}'.toLowerCase().contains(query) ||
                  '${u['email']}'.toLowerCase().contains(query))
              .toList();
          return TableCard(
            emptyText: 'No users found.',
            columns: const ['Name', 'Email', 'Phone', 'Role', 'Joined', 'Last login', 'Status', 'Allowed'],
            rows: [
              for (final u in list)
                [
                  cellText(u['name'], width: 170),
                  cellText(u['email'], width: 220),
                  Text(u['phone'] ?? '-'),
                  Text(u['role'] == 'USER' ? 'PATIENT' : '${u['role']}'),
                  Text(formatDate(u['createdAt'])),
                  Text(u['lastLoginAt'] == null ? '-' : formatDateTime(u['lastLoginAt'])),
                  StatusChip(u['status'] ?? ''),
                  Switch(
                    value: u['status'] == 'ACTIVE',
                    onChanged: (on) => _setEnabled(Map<String, dynamic>.from(u), on),
                  ),
                ],
            ],
          );
        },
      ),
    );
  }
}
