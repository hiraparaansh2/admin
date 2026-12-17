import 'package:admin/services/api_service.dart';
import 'package:admin/widgets/common.dart';
import 'package:flutter/material.dart';

/// NOTIFICATIONS for the admin.
///
/// The backend writes a notification for every admin when
///   - a doctor registers (creates the doctor profile), and
///   - a doctor uploads a certificate / document for verification.
/// The admin reads it here and then opens "Manage Doctors" to check the documents.
///
/// GET /api/notifications
/// PUT /api/notifications/{id}/read
/// PUT /api/notifications/read-all
class notification extends StatefulWidget {
  /// Called with the menu number to open (3 = Manage Doctors).
  final void Function(int index)? onOpen;

  /// Called after something was marked as read, so the dashboard can update its counter.
  final VoidCallback? onChanged;

  const notification({super.key, this.onOpen, this.onChanged});

  @override
  State<notification> createState() => _notificationState();
}

class _notificationState extends State<notification> {
  final GlobalKey<AsyncViewState<List>> _view = GlobalKey();

  Future<void> _run(Future<dynamic> Function() call) async {
    try {
      await call();
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message, error: true);
    }
    _view.currentState?.reload();
    widget.onChanged?.call();
  }

  /// Is this one about a doctor waiting for verification?
  bool _aboutDoctor(Map n) => const ['Doctor documents submitted', 'New doctor registration'].contains(n['title']);

  @override
  Widget build(BuildContext context) {
    return AdminPage(
      title: 'Notifications',
      subtitle: 'New doctor registrations and documents waiting for verification',
      actions: [
        OutlinedButton.icon(
          onPressed: () => _view.currentState?.reload(),
          icon: const Icon(Icons.refresh, size: 18),
          label: const Text('Refresh'),
        ),
        OutlinedButton.icon(
          onPressed: () => _run(() => ApiService.put('notifications/read-all')),
          icon: const Icon(Icons.done_all, size: 18),
          label: const Text('Mark all as read'),
        ),
      ],
      child: AsyncView<List>(
        key: _view,
        load: () async => await ApiService.get('notifications') as List,
        builder: (context, list) {
          if (list.isEmpty) {
            return const Center(child: Text('No notifications yet.', style: TextStyle(color: Colors.black54)));
          }
          return ListView.separated(
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final Map n = list[index];
              final bool unread = n['read'] != true;
              return Card(
                margin: EdgeInsets.zero,
                color: unread ? const Color(0xFFF3E5F5) : Colors.white,
                child: ListTile(
                  leading: Icon(
                    _aboutDoctor(n) ? Icons.medical_services_outlined : Icons.notifications_outlined,
                    color: unread ? Colors.purple : Colors.black38,
                  ),
                  title: Text(n['title'] ?? '',
                      style: TextStyle(fontWeight: unread ? FontWeight.bold : FontWeight.normal)),
                  subtitle: Text('${n['message'] ?? ''}\n${formatDateTime(n['createdAt'])}'),
                  isThreeLine: true,
                  trailing: Wrap(spacing: 8, children: [
                    if (unread)
                      TextButton(
                        onPressed: () => _run(() => ApiService.put('notifications/${n['publicId']}/read')),
                        child: const Text('Mark as read'),
                      ),
                    if (_aboutDoctor(n) && widget.onOpen != null)
                      FilledButton(
                        onPressed: () async {
                          if (unread) await _run(() => ApiService.put('notifications/${n['publicId']}/read'));
                          widget.onOpen!(3); // Manage Doctors
                        },
                        child: const Text('Review doctors'),
                      ),
                  ]),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
