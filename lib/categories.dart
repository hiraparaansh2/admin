import 'package:admin/colors.dart';
import 'package:admin/services/admin_api.dart';
import 'package:admin/services/api_error.dart';
import 'package:admin/services/models.dart';
import 'package:admin/widgets/common.dart';
import 'package:flutter/material.dart';

/// Doctor specializations. Active categories are what doctors pick in their clinic profile
/// and what patients filter by in "Find Doctor".
class categories extends StatefulWidget {
  const categories({super.key});

  @override
  State<categories> createState() => categoriesstate();
}

class categoriesstate extends State<categories> {
  late Future<List<Category>> future = AdminApi.categories();

  void reload() => setState(() => future = AdminApi.categories());

  Future<void> edit([Category? existing]) async {
    final name = TextEditingController(text: existing?.name ?? '');
    final description = TextEditingController(text: existing?.description ?? '');
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Add category' : 'Edit category'),
        content: Form(
          key: formKey,
          child: SizedBox(
            width: 420,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextFormField(
                controller: name,
                maxLength: 100,
                decoration: const InputDecoration(labelText: 'Name *', border: OutlineInputBorder()),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: description,
                maxLength: 500,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
              ),
            ]),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: colors.purple),
            onPressed: () {
              if (formKey.currentState!.validate()) Navigator.pop(ctx, true);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    final n = name.text.trim();
    final d = description.text.trim();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      name.dispose();
      description.dispose();
    });
    if (saved != true || !mounted) return;
    try {
      if (existing == null) {
        await AdminApi.createCategory(n, d.isEmpty ? null : d);
      } else {
        await AdminApi.updateCategory(existing.publicId, name: n, description: d);
      }
      if (!mounted) return;
      showSnack(context, 'Category saved.');
      reload();
    } catch (e) {
      if (mounted) showSnack(context, apiErrorMessage(e), error: true);
    }
  }

  Future<void> toggle(Category c) async {
    try {
      await AdminApi.updateCategory(c.publicId, active: !c.active);
      if (!mounted) return;
      showSnack(context, c.active ? '${c.name} hidden from doctors and patients.' : '${c.name} is active again.');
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
          title: 'Categories',
          subtitle: 'Specializations doctors choose from and patients search by.',
          actions: [
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: colors.purple),
              onPressed: () => edit(),
              icon: const Icon(Icons.add),
              label: const Text('Add category'),
            ),
          ],
        ),
        Expanded(
          child: FutureBuilder<List<Category>>(
            future: future,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) return const Loading();
              if (snap.hasError) return ErrorState(message: apiErrorMessage(snap.error!), onRetry: reload);
              final list = snap.data!;
              if (list.isEmpty) return const EmptyState(icon: Icons.category_outlined, message: 'No categories yet.');
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final c = list[i];
                  return Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: colors.purple100,
                        child: Icon(Icons.category, color: colors.purple800),
                      ),
                      title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text([
                        if (c.description != null && c.description!.isNotEmpty) c.description!,
                        '${c.doctorCount} doctor${c.doctorCount == 1 ? '' : 's'}',
                        if (c.createdAt != null) 'added ${formatDate(c.createdAt!)}',
                      ].join(' · ')),
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                        StatusChip(c.active ? 'ACTIVE' : 'INACTIVE', label: c.active ? 'Active' : 'Hidden'),
                        IconButton(tooltip: 'Edit', onPressed: () => edit(c), icon: const Icon(Icons.edit, color: colors.purple)),
                        Switch(value: c.active, activeTrackColor: colors.purple300, onChanged: (_) => toggle(c)),
                      ]),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
