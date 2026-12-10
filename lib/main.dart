import 'package:admin/colors.dart';
import 'package:admin/dashboard.dart';
import 'package:admin/loginpage.dart';
import 'package:admin/services/admin_api.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HerHealth Admin',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: colors.purple)),
      home: const AuthGate(),
    );
  }
}

/// Restores a previous login: goes to the dashboard only if the backend still says this account is an active ADMIN.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final Future<bool> _isAdmin = _check();

  Future<bool> _check() async {
    final user = await FirebaseAuth.instance.authStateChanges().first;
    if (user == null) return false;
    try {
      final me = await AdminApi.me();
      if (me.isAdmin) return true;
    } catch (_) {
      // not reachable or not allowed: show the login page
    }
    await FirebaseAuth.instance.signOut();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _isAdmin,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator(color: colors.purple)));
        }
        return snap.data == true ? const dashboard() : const loginpage();
      },
    );
  }
}
