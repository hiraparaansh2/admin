import 'package:admin/services/api_service.dart';
import 'package:admin/widgets/common.dart';
import 'package:flutter/material.dart';

/// COMPLAINTS & SUPPORT.
///   "Complaints"       raised by patients and doctors in the app. The admin sets the status
///                      and writes a reply; the user sees both in the app and gets a notification.
///   "Contact messages" sent from the app's Contact Us form (read only; answer by email).
///
/// GET /api/admin/complaints?status=OPEN|IN_PROGRESS|RESOLVED
/// PUT /api/admin/complaints/{id}   {status, adminResponse}
/// GET /api/admin/contact-messages
class complains extends StatefulWidget {
  const complains({super.key});

  @override
  State<complains> createState() => complainsstate();
}

class complainsstate extends State<complains> {
  final GlobalKey<AsyncViewState<List>> _view = GlobalKey();
  bool _showContact = false;
  String _status = 'OPEN';

  Future<void> _reply(Map<String, dynamic> complaint) async {
    final response = TextEditingController(text: complaint['adminResponse'] ?? '');
    String status = complaint['status'] == 'OPEN' ? 'IN_PROGRESS' : complaint['status'];

    final save = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(complaint['subject'] ?? 'Complaint'),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('From ${complaint['userName']} • ${formatDateTime(complaint['createdAt'])}',
                      style: const TextStyle(color: Colors.black54)),
                  const SizedBox(height: 10),
                  Text(complaint['description'] ?? ''),
                  const Divider(height: 28),
                  DropdownButtonFormField<String>(
                    initialValue: status,
                    decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: 'OPEN', child: Text('Open')),
                      DropdownMenuItem(value: 'IN_PROGRESS', child: Text('In progress')),
                      DropdownMenuItem(value: 'RESOLVED', child: Text('Resolved')),
                    ],
                    onChanged: (v) => setDialogState(() => status = v ?? status),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: response,
                    maxLines: 4,
                    maxLength: 2000,
                    decoration: const InputDecoration(
                        labelText: 'Reply to the user', alignLabelWithHint: true, border: OutlineInputBorder()),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save')),
          ],
        ),
      ),
    );
    if (save != true) return;

    try {
      await ApiService.put('admin/complaints/${complaint['publicId']}', {
        'status': status,
        'adminResponse': response.text.trim(),
      });
      if (mounted) showMessage(context, 'Complaint updated');
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message, error: true);
    }
    _view.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) {
    return AdminPage(
      title: _showContact ? 'Contact Messages' : 'Complaints',
      actions: [
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('Complaints')),
            ButtonSegment(value: true, label: Text('Contact messages')),
          ],
          selected: {_showContact},
          onSelectionChanged: (s) => setState(() => _showContact = s.first),
        ),
        if (!_showContact)
          FilterDropdown(
            value: _status,
            options: const {'': 'All', 'OPEN': 'Open', 'IN_PROGRESS': 'In progress', 'RESOLVED': 'Resolved'},
            onChanged: (v) {
              setState(() => _status = v);
              _view.currentState?.reload();
            },
          ),
      ],
      child: _showContact ? _contactMessages() : _complaints(),
    );
  }

  Widget _complaints() {
    return AsyncView<List>(
      key: _view,
      load: () async =>
          await ApiService.get('admin/complaints${_status.isEmpty ? '' : '?status=$_status'}') as List,
      builder: (context, list) => TableCard(
        emptyText: 'No complaints in this list.',
        columns: const ['Date', 'From', 'Subject', 'Description', 'Status', 'Your reply', 'Action'],
        rows: [
          for (final c in list)
            [
              Text(formatDate(c['createdAt'])),
              cellText(c['userName'], width: 140),
              cellText(c['subject'], width: 160),
              cellText(c['description'], width: 260),
              StatusChip(c['status'] ?? ''),
              cellText(c['adminResponse'] ?? '-', width: 200),
              FilledButton.tonal(
                onPressed: () => _reply(Map<String, dynamic>.from(c)),
                child: const Text('Open / reply'),
              ),
            ],
        ],
      ),
    );
  }

  Widget _contactMessages() {
    return AsyncView<List>(
      load: () async => await ApiService.get('admin/contact-messages') as List,
      builder: (context, list) => TableCard(
        emptyText: 'No contact messages.',
        columns: const ['Date', 'Name', 'Email', 'Phone', 'Subject', 'Message'],
        rows: [
          for (final m in list)
            [
              Text(formatDateTime(m['createdAt'])),
              cellText(m['name'], width: 140),
              SelectableText('${m['email'] ?? ''}'),
              Text(m['phone'] ?? '-'),
              cellText(m['subject'], width: 160),
              cellText(m['message'], width: 320),
            ],
        ],
      ),
    );
  }
}
