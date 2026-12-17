import 'package:admin/dashboard.dart';
import 'package:admin/loginpage.dart';
import 'package:admin/services/api_service.dart';
import 'package:admin/services/session.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Firebase must be started exactly once. On Android the native side may already have
  // started it (from google-services.json), and a hot restart runs main() again. A second
  // start is the "[core/duplicate-app]" error, so an existing app is simply reused.
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    }
  } on FirebaseException catch (e) {
    if (e.code != 'duplicate-app') rethrow;
  }
  await ApiService.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HerHealth Admin',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.purple),
      ),
      home: const StartGate(),
    );
  }
}

/// Decides the first screen: the dashboard when an admin is still logged in
/// (the backend confirms the ADMIN role), otherwise the login page.
class StartGate extends StatefulWidget {
  const StartGate({super.key});

  @override
  State<StartGate> createState() => _StartGateState();
}

class _StartGateState extends State<StartGate> {
  late final Future<bool> _loggedIn = Session.restore();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _loggedIn,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        return snapshot.data == true ? const dashboard() : const loginpage();
      },
    );
  }
}
