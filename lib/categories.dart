import 'package:admin/services/api_service.dart';
import 'package:admin/widgets/common.dart';
import 'package:flutter/material.dart';

/// CATEGORIES (medical specialities such as "Gynecology").
/// Doctors choose their categories in their profile; patients filter doctors by category.
///
/// GET  /api/admin/categories                       all, also the switched-off ones
/// POST /api/admin/categories                       {name, description}
/// PUT  /api/admin/categories/{id}                  {name, description}
/// PUT  /api/admin/categories/{id}/status?active=   switch on / off (nothing is deleted)
class categories extends StatefulWidget {
  const categories({super.key});

  @override
  State<categories> createState() => categoriesstate();
}

class categoriesstate extends State<categories> {
  final GlobalKey<AsyncViewState<List>> _view = GlobalKey();

  /// Add (category == null) or edit dialog.
  Future<void> _edit([Map<String, dynamic>? category]) async {
    final name = TextEditingController(text: category?['name'] ?? '');
    final description = TextEditingController(text: category?['description'] ?? '');
    final formKey = GlobalKey<FormState>();

    final save = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(category == null ? 'Add category' : 'Edit category'),
        content: SizedBox(
          width: 420,
          child: Form(
            key: formKey,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextFormField(
                controller: name,
                maxLength: 100,
                decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder()),
                validator: (v) => (v ?? '').trim().length < 2 ? 'At least 2 characters' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: description,
                maxLines: 3,
                maxLength: 1000,
                decoration: const InputDecoration(labelText: 'Description (optional)', border: OutlineInputBorder()),
              ),
            ]),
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

    final body = {'name': name.text.trim(), 'description': description.text.trim()};
    await _run(
      () => category == null
          ? ApiService.post('admin/categories', body)
          : ApiService.put('admin/categories/${category['publicId']}', body),
      category == null ? 'Category added' : 'Category updated',
    );
  }

  /// Runs one change, shows the result, reloads the table.
  Future<void> _run(Future<dynamic> Function() call, String done) async {
    try {
      await call();
      if (mounted) showMessage(context, done);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message, error: true);
    }
    _view.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) {
    return AdminPage(
      title: 'Categories',
      subtitle: 'Specialities that doctors belong to',
      actions: [
        FilledButton.icon(onPressed: () => _edit(), icon: const Icon(Icons.add), label: const Text('Add category')),
      ],
      child: AsyncView<List>(
        key: _view,
        load: () async => await ApiService.get('admin/categories') as List,
        builder: (context, list) => TableCard(
          emptyText: 'No categories yet. Add the first one.',
          columns: const ['Name', 'Description', 'Status', 'Active', 'Edit'],
          rows: [
            for (final c in list)
              [
                cellText(c['name'], width: 200),
                cellText(c['description'], width: 360),
                StatusChip(c['status'] ?? ''),
                Switch(
                  value: c['status'] == 'ACTIVE',
                  onChanged: (on) => _run(
                    () => ApiService.put('admin/categories/${c['publicId']}/status?active=$on'),
                    on ? 'Category switched on' : 'Category switched off',
                  ),
                ),
                IconButton(
                  tooltip: 'Edit',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _edit(Map<String, dynamic>.from(c)),
                ),
              ],
          ],
        ),
      ),
    );
  }
}
