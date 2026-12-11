import 'package:admin/services/api_service.dart';
import 'package:admin/services/session.dart';
import 'package:admin/widgets/common.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// SETTINGS: the admin's account, the backend address and how admin accounts are made.
class setting extends StatefulWidget {
  const setting({super.key});

  @override
  State<setting> createState() => _settingState();
}

class _settingState extends State<setting> {
  late final TextEditingController _server = TextEditingController(text: ApiService.serverUrl);

  @override
  void dispose() {
    _server.dispose();
    super.dispose();
  }

  Future<void> _sendPasswordReset() async {
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: Session.email);
      if (mounted) showMessage(context, 'Password reset link sent to ${Session.email}.');
    } on FirebaseAuthException {
      if (mounted) showMessage(context, 'Could not send the reset link.', error: true);
    }
  }

  Future<void> _saveServer() async {
    await ApiService.setServerUrl(_server.text);
    _server.text = ApiService.serverUrl;
    if (mounted) showMessage(context, 'Server address saved: ${ApiService.serverUrl}');
  }

  @override
  Widget build(BuildContext context) {
    return AdminPage(
      title: 'Settings',
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _section('My account', [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(child: Icon(Icons.admin_panel_settings)),
                  title: Text(Session.name),
                  subtitle: Text('${Session.email} • ADMIN'),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: _sendPasswordReset,
                    icon: const Icon(Icons.lock_reset),
                    label: const Text('Send password reset email'),
                  ),
                ),
              ]),
              _section('Backend server', [
                const Text('Address of the Spring Boot backend this panel talks to.'),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                    child: TextField(
                      controller: _server,
                      decoration: const InputDecoration(
                          hintText: 'http://localhost:8080', isDense: true, border: OutlineInputBorder()),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(onPressed: _saveServer, child: const Text('Save')),
                ]),
              ]),
              _section('Adding another admin', const [
                Text('Admins cannot register from the app or from this panel. To add one:\n'
                    '1. Firebase console > Authentication > Users > Add user (email + password).\n'
                    '2. Copy the new user\'s UID.\n'
                    '3. Add the UID to ADMIN_FIREBASE_UIDS in the backend .env file (comma separated) '
                    'and restart the backend.'),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ...children,
          ],
        ),
      ),
    );
  }
}
