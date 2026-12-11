import 'package:admin/services/api_service.dart';
import 'package:admin/widgets/common.dart';
import 'package:flutter/material.dart';

/// FAQs shown on the FAQ screen of the mobile app (patients and doctors).
///
/// GET    /api/admin/faqs          all, also the hidden ones
/// POST   /api/admin/faqs          {question, answer, displayOrder, active}
/// PUT    /api/admin/faqs/{id}
/// DELETE /api/admin/faqs/{id}
class faqs extends StatefulWidget {
  const faqs({super.key});

  @override
  State<faqs> createState() => _faqsState();
}

class _faqsState extends State<faqs> {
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

  Map<String, dynamic> _body(Map faq, {bool? active}) => {
        'question': faq['question'],
        'answer': faq['answer'],
        'displayOrder': faq['displayOrder'] ?? 0,
        'active': active ?? faq['active'] ?? true,
      };

  Future<void> _edit([Map<String, dynamic>? faq]) async {
    final question = TextEditingController(text: faq?['question'] ?? '');
    final answer = TextEditingController(text: faq?['answer'] ?? '');
    final order = TextEditingController(text: '${faq?['displayOrder'] ?? 0}');
    final formKey = GlobalKey<FormState>();

    final save = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(faq == null ? 'Add FAQ' : 'Edit FAQ'),
        content: SizedBox(
          width: 520,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextFormField(
                  controller: question,
                  maxLength: 300,
                  decoration: const InputDecoration(labelText: 'Question', border: OutlineInputBorder()),
                  validator: (v) => (v ?? '').trim().length < 5 ? 'At least 5 characters' : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: answer,
                  maxLines: 5,
                  maxLength: 3000,
                  decoration: const InputDecoration(
                      labelText: 'Answer', alignLabelWithHint: true, border: OutlineInputBorder()),
                  validator: (v) => (v ?? '').trim().length < 2 ? 'Write the answer' : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: order,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                      labelText: 'Position (0 = first)', border: OutlineInputBorder()),
                  validator: (v) {
                    final n = int.tryParse((v ?? '').trim());
                    return n == null || n < 0 || n > 1000 ? '0 to 1000' : null;
                  },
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
      'question': question.text.trim(),
      'answer': answer.text.trim(),
      'displayOrder': int.parse(order.text.trim()),
      'active': faq?['active'] ?? true,
    };
    await _run(
      () => faq == null ? ApiService.post('admin/faqs', body) : ApiService.put('admin/faqs/${faq['publicId']}', body),
      faq == null ? 'FAQ added' : 'FAQ updated',
    );
  }

  Future<void> _delete(Map faq) async {
    if (!await confirm(context, 'Delete FAQ?', '"${faq['question']}" will be removed from the app.')) return;
    await _run(() => ApiService.delete('admin/faqs/${faq['publicId']}'), 'FAQ deleted');
  }

  @override
  Widget build(BuildContext context) {
    return AdminPage(
      title: 'FAQs',
      subtitle: 'Questions and answers shown in the mobile app',
      actions: [
        FilledButton.icon(onPressed: () => _edit(), icon: const Icon(Icons.add), label: const Text('Add FAQ')),
      ],
      child: AsyncView<List>(
        key: _view,
        load: () async => await ApiService.get('admin/faqs') as List,
        builder: (context, list) => TableCard(
          emptyText: 'No FAQs yet. The app shows a few built-in questions until you add some.',
          columns: const ['#', 'Question', 'Answer', 'Visible', 'Actions'],
          rows: [
            for (final f in list)
              [
                Text('${f['displayOrder'] ?? 0}'),
                cellText(f['question'], width: 300),
                cellText(f['answer'], width: 420),
                Switch(
                  value: f['active'] == true,
                  onChanged: (on) => _run(
                    () => ApiService.put('admin/faqs/${f['publicId']}', _body(f, active: on)),
                    on ? 'FAQ is visible' : 'FAQ is hidden',
                  ),
                ),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(
                    tooltip: 'Edit',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => _edit(Map<String, dynamic>.from(f)),
                  ),
                  IconButton(
                    tooltip: 'Delete',
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => _delete(f),
                  ),
                ]),
              ],
          ],
        ),
      ),
    );
  }
}
