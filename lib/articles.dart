import 'package:admin/services/api_service.dart';
import 'package:admin/widgets/common.dart';
import 'package:flutter/material.dart';

/// Health articles shown under "Health Tips" in the mobile app.
///
/// GET    /api/admin/articles          all, also the drafts
/// POST   /api/admin/articles          {title, topic, summary, content, published}
/// PUT    /api/admin/articles/{id}
/// DELETE /api/admin/articles/{id}
class articles extends StatefulWidget {
  const articles({super.key});

  @override
  State<articles> createState() => _articlesState();
}

class _articlesState extends State<articles> {
  final GlobalKey<AsyncViewState<List>> _view = GlobalKey();

  Future<void> _run(Future<dynamic> Function() call, String done) async {
    try {
      await call();
      if (mounted) showMessage(context, done);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message, error: true);
    }
    _view.currentState?.reload();
  }

  Future<void> _edit([Map<String, dynamic>? article]) async {
    final title = TextEditingController(text: article?['title'] ?? '');
    final topic = TextEditingController(text: article?['topic'] ?? '');
    final summary = TextEditingController(text: article?['summary'] ?? '');
    final content = TextEditingController(text: article?['content'] ?? '');
    final formKey = GlobalKey<FormState>();

    InputDecoration box(String label) =>
        InputDecoration(labelText: label, alignLabelWithHint: true, border: const OutlineInputBorder());

    final save = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(article == null ? 'Add article' : 'Edit article'),
        content: SizedBox(
          width: 640,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextFormField(
                  controller: title,
                  maxLength: 150,
                  decoration: box('Title'),
                  validator: (v) => (v ?? '').trim().length < 3 ? 'At least 3 characters' : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: topic,
                  maxLength: 60,
                  decoration: box('Topic (for example Nutrition, Pregnancy, Mental health)'),
                  validator: (v) => (v ?? '').trim().length < 2 ? 'At least 2 characters' : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: summary,
                  maxLines: 2,
                  maxLength: 400,
                  decoration: box('Short summary'),
                  validator: (v) => (v ?? '').trim().length < 10 ? 'At least 10 characters' : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: content,
                  maxLines: 10,
                  maxLength: 20000,
                  decoration: box('Full article'),
                  validator: (v) => (v ?? '').trim().length < 20 ? 'At least 20 characters' : null,
                ),
              ]),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) Navigator.pop(context, true);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (save != true) return;

    final body = {
      'title': title.text.trim(),
      'topic': topic.text.trim(),
      'summary': summary.text.trim(),
      'content': content.text.trim(),
      'published': article?['published'] ?? true,
    };
    await _run(
      () => article == null
          ? ApiService.post('admin/articles', body)
          : ApiService.put('admin/articles/${article['publicId']}', body),
      article == null ? 'Article added' : 'Article updated',
    );
  }

  Future<void> _delete(Map article) async {
    if (!await confirm(context, 'Delete article?', '"${article['title']}" will be removed from the app.')) return;
    await _run(() => ApiService.delete('admin/articles/${article['publicId']}'), 'Article deleted');
  }

  @override
  Widget build(BuildContext context) {
    return AdminPage(
      title: 'Health Articles',
      subtitle: 'Shown under Health Tips in the mobile app',
      actions: [
        FilledButton.icon(onPressed: () => _edit(), icon: const Icon(Icons.add), label: const Text('Add article')),
      ],
      child: AsyncView<List>(
        key: _view,
        load: () async => await ApiService.get('admin/articles') as List,
        builder: (context, list) => TableCard(
          emptyText: 'No articles yet.',
          columns: const ['Title', 'Topic', 'Summary', 'Added', 'Published', 'Actions'],
          rows: [
            for (final a in list)
              [
                cellText(a['title'], width: 260),
                cellText(a['topic'], width: 130),
                cellText(a['summary'], width: 360),
                Text(formatDateTime(a['createdAt'])),
                Switch(
                  value: a['published'] == true,
                  onChanged: (on) => _run(
                    () => ApiService.put('admin/articles/${a['publicId']}', {
                      'title': a['title'],
                      'topic': a['topic'],
                      'summary': a['summary'],
                      'content': a['content'],
                      'published': on,
                    }),
                    on ? 'Article is published' : 'Article is now a draft',
                  ),
                ),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(
                    tooltip: 'Edit',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => _edit(Map<String, dynamic>.from(a)),
                  ),
                  IconButton(
                    tooltip: 'Delete',
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => _delete(a),
                  ),
                ]),
              ],
          ],
        ),
      ),
    );
  }
}
