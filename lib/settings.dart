import 'package:admin/colors.dart';
import 'package:admin/services/admin_api.dart';
import 'package:admin/services/api_error.dart';
import 'package:admin/services/models.dart';
import 'package:admin/widgets/common.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// App-wide settings stored on the backend (GET /api/settings is public, so the app can show them).
class setting extends StatefulWidget {
  const setting({super.key});

  @override
  State<setting> createState() => settingstate();
}

class _Field {
  final String key;
  final String label;
  final int lines;
  final int maxLength;
  const _Field(this.key, this.label, {this.lines = 1, this.maxLength = 200});
}

class _Section {
  final String title;
  final IconData icon;
  final List<_Field> fields;
  const _Section(this.title, this.icon, this.fields);
}

class settingstate extends State<setting> {
  static const sections = [
    _Section('General', Icons.tune, [
      _Field('app_name', 'Application name', maxLength: 100),
      _Field('support_email', 'Support email address', maxLength: 150),
      _Field('support_phone', 'Support contact number', maxLength: 30),
    ]),
    _Section('Privacy policy', Icons.privacy_tip_outlined, [
      _Field('privacy_policy', 'Privacy policy text', lines: 12, maxLength: 20000),
    ]),
    _Section('Terms & conditions', Icons.gavel, [
      _Field('terms', 'Terms & conditions text', lines: 12, maxLength: 20000),
    ]),
    _Section('Help & support', Icons.help_outline, [
      _Field('help_text', 'Help & support text', lines: 8, maxLength: 5000),
    ]),
  ];

  final controllers = <String, TextEditingController>{
    for (final s in sections)
      for (final f in s.fields) f.key: TextEditingController(),
  };

  int selected = 0;
  bool loading = true;
  bool saving = false;
  String? error;
  CurrentUser? me;

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    for (final c in controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final results = await Future.wait([AdminApi.settings(), AdminApi.me()]);
      final values = results[0] as Map<String, String>;
      if (!mounted) return;
      setState(() {
        for (final e in controllers.entries) {
          e.value.text = values[e.key] ?? '';
        }
        me = results[1] as CurrentUser;
        loading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          error = apiErrorMessage(e);
          loading = false;
        });
      }
    }
  }

  Future<void> save() async {
    setState(() => saving = true);
    try {
      await AdminApi.saveSettings({for (final e in controllers.entries) e.key: e.value.text.trim()});
      if (mounted) showSnack(context, 'Settings saved.');
    } catch (e) {
      if (mounted) showSnack(context, apiErrorMessage(e), error: true);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Loading();
    if (error != null) return ErrorState(message: error!, onRetry: load);

    final isWide = MediaQuery.of(context).size.width > 900;
    final menu = [
      for (var i = 0; i < sections.length; i++) menuItem(i, sections[i].title, sections[i].icon),
      menuItem(sections.length, 'Admin profile', Icons.person_outline),
    ];

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        SectionHeader(
          title: 'App Settings',
          subtitle: 'Shown to users in the HerHealth app.',
          actions: [
            OutlinedButton(onPressed: saving ? null : load, child: const Text('Discard changes')),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: colors.purple),
              onPressed: saving ? null : save,
              icon: saving
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.save),
              label: const Text('Save settings'),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: isWide
              ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(width: 220, child: Card(child: Column(children: menu))),
                  const SizedBox(width: 16),
                  Expanded(child: body()),
                ])
              : Column(children: [
                  SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [
                    for (var i = 0; i <= sections.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(i < sections.length ? sections[i].title : 'Admin profile'),
                          selected: selected == i,
                          selectedColor: colors.purple100,
                          onSelected: (_) => setState(() => selected = i),
                        ),
                      ),
                  ])),
                  const SizedBox(height: 12),
                  body(),
                ]),
        ),
      ],
    );
  }

  Widget menuItem(int index, String title, IconData icon) {
    final isSelected = selected == index;
    return ListTile(
      selected: isSelected,
      selectedTileColor: colors.purple,
      selectedColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      leading: Icon(icon),
      title: Text(title),
      onTap: () => setState(() => selected = index),
    );
  }

  Widget body() {
    if (selected >= sections.length) return profile();
    final section = sections[selected];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(section.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: colors.purple)),
          const SizedBox(height: 16),
          for (final f in section.fields) ...[
            TextField(
              controller: controllers[f.key],
              maxLines: f.lines,
              maxLength: f.maxLength,
              decoration: InputDecoration(labelText: f.label, alignLabelWithHint: true, border: const OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
          ],
        ]),
      ),
    );
  }

  Widget profile() {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Admin profile', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: colors.purple)),
          const SizedBox(height: 12),
          ListTile(leading: const Icon(Icons.person), title: const Text('Name'), subtitle: Text(me?.name ?? '-')),
          ListTile(
              leading: const Icon(Icons.email),
              title: const Text('Email'),
              subtitle: Text(me?.email ?? firebaseUser?.email ?? '-')),
          ListTile(leading: const Icon(Icons.verified_user), title: const Text('Role'), subtitle: Text(prettyEnum(me?.role ?? ''))),
          const SizedBox(height: 8),
          if (firebaseUser?.email != null)
            OutlinedButton.icon(
              onPressed: () async {
                try {
                  await FirebaseAuth.instance.sendPasswordResetEmail(email: firebaseUser!.email!);
                  if (mounted) showSnack(context, 'Password reset email sent to ${firebaseUser.email}.');
                } catch (e) {
                  if (mounted) showSnack(context, 'Could not send reset email: $e', error: true);
                }
              },
              icon: const Icon(Icons.lock_reset),
              label: const Text('Send password reset email'),
            ),
        ]),
      ),
    );
  }
}
