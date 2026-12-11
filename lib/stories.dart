import 'package:admin/services/api_service.dart';
import 'package:admin/widgets/common.dart';
import 'package:flutter/material.dart';

/// Community stories written by patients. A story is shown in the mobile app
/// only after the admin approves it.
///
/// GET /api/admin/stories?status=PENDING|APPROVED|REJECTED
/// PUT /api/admin/stories/{id}/status?value=APPROVED|REJECTED
class stories extends StatefulWidget {
  const stories({super.key});

  @override
  State<stories> createState() => _storiesState();
}

class _storiesState extends State<stories> {
  final GlobalKey<AsyncViewState<List>> _view = GlobalKey();
  String _status = 'PENDING';

  Future<void> _moderate(Map story, String value) async {
    final approve = value == 'APPROVED';
    final ok = await confirm(
      context,
      approve ? 'Approve story?' : 'Reject story?',
      approve
          ? '"${story['title']}" will be visible to all app users.'
          : '"${story['title']}" will not be shown in the app.',
    );
    if (!ok) return;
    try {
      await ApiService.put('admin/stories/${story['publicId']}/status?value=$value', {});
      if (mounted) showMessage(context, approve ? 'Story approved' : 'Story rejected');
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message, error: true);
    }
    _view.currentState?.reload();
  }

  void _read(Map story) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${story['title']}'),
        content: SizedBox(
          width: 560,
          child: SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(
                'By ${story['authorName']}'
                '${story['anonymous'] == true ? ' (shown as Anonymous in the app)' : ''}'
                ' - ${formatDateTime(story['createdAt'])}',
                style: const TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 12),
              SelectableText('${story['content']}'),
            ]),
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AdminPage(
      title: 'Community Stories',
      subtitle: 'Read each story and approve it before it appears in the app',
      actions: [
        FilterDropdown(
          value: _status,
          options: const {
            'PENDING': 'Waiting for review',
            'APPROVED': 'Approved',
            'REJECTED': 'Rejected',
            'ALL': 'All stories',
          },
          onChanged: (value) {
            setState(() => _status = value);
            _view.currentState?.reload();
          },
        ),
      ],
      child: AsyncView<List>(
        key: _view,
        load: () async =>
            await ApiService.get(_status == 'ALL' ? 'admin/stories' : 'admin/stories?status=$_status') as List,
        builder: (context, list) => TableCard(
          emptyText: 'No stories here.',
          columns: const ['Title', 'Story', 'Author', 'Sent', 'Status', 'Actions'],
          rows: [
            for (final s in list)
              [
                cellText(s['title'], width: 220),
                cellText(s['content'], width: 380),
                cellText('${s['authorName']}${s['anonymous'] == true ? ' (anonymous)' : ''}', width: 170),
                Text(formatDateTime(s['createdAt'])),
                StatusChip('${s['status']}'),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(
                    tooltip: 'Read full story',
                    icon: const Icon(Icons.visibility_outlined),
                    onPressed: () => _read(s),
                  ),
                  if (s['status'] != 'APPROVED')
                    IconButton(
                      tooltip: 'Approve',
                      icon: const Icon(Icons.check_circle_outline, color: Colors.green),
                      onPressed: () => _moderate(s, 'APPROVED'),
                    ),
                  if (s['status'] != 'REJECTED')
                    IconButton(
                      tooltip: 'Reject',
                      icon: const Icon(Icons.block, color: Colors.red),
                      onPressed: () => _moderate(s, 'REJECTED'),
                    ),
                ]),
              ],
          ],
        ),
      ),
    );
  }
}
