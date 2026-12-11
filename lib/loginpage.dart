import 'package:admin/dashboard.dart';
import 'package:admin/services/api_service.dart';
import 'package:admin/services/session.dart';
import 'package:admin/widgets/common.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

// ignore: camel_case_types
class loginpage extends StatefulWidget {
  const loginpage({super.key});

  @override
  State<loginpage> createState() => _loginpageState();
}

// ignore: camel_case_types
class _loginpageState extends State<loginpage> {
  final TextEditingController emailcontroller = TextEditingController();
  final TextEditingController passwordcontroller = TextEditingController();
  bool obscurePassword = true;
  bool loading = false;

  @override
  void dispose() {
    emailcontroller.dispose();
    passwordcontroller.dispose();
    super.dispose();
  }

  /// 1. Firebase checks the email and password.
  /// 2. The backend checks the Firebase token and answers with the role.
  ///    Only an account whose role is ADMIN gets in (see services/session.dart).
  Future<void> handlelogin() async {
    final enteredEmail = emailcontroller.text.trim();
    final enteredPassword = passwordcontroller.text;
    if (enteredEmail.isEmpty || enteredPassword.isEmpty) {
      showMessage(context, 'Enter your email and password.', error: true);
      return;
    }

    setState(() => loading = true);
    try {
      await Session.login(enteredEmail, enteredPassword);
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const dashboard()));
    } on ApiException catch (e) {
      if (!mounted) return;
      showMessage(context, e.message, error: true);
      setState(() => loading = false);
    }
  }

  Future<void> forgotPassword() async {
    final address = emailcontroller.text.trim();
    if (address.isEmpty) {
      showMessage(context, 'Type your email address first.', error: true);
      return;
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: address);
      if (mounted) showMessage(context, 'Password reset link sent to $address.');
    } on FirebaseAuthException {
      if (mounted) showMessage(context, 'Could not send the reset link.', error: true);
    }
  }

  /// The address of the Spring Boot backend, e.g. http://localhost:8080
  Future<void> editServerAddress() async {
    final controller = TextEditingController(text: ApiService.serverUrl);
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Backend server address'),
        content: TextField(controller: controller, decoration: const InputDecoration(hintText: 'http://localhost:8080')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save')),
        ],
      ),
    );
    if (saved == true) {
      await ApiService.setServerUrl(controller.text);
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.purple,
        foregroundColor: Colors.purple,
        elevation: 0,
      ),
      body: Center(
        child: Container(
          width: 700,
          height: 700,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Center(
              child: Container(
                width: 500,
                height: 500,
                child: Center(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 450),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.admin_panel_settings_rounded,
                                  size: 40,
                                  color: Color(0xFF4A148C),
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'ADMIN\nPANEL',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    height: 1.0,
                                    letterSpacing: 1.2,
                                    color: Color(0xFF4A148C),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 30),
                            Container(
                              width: 100,
                              height: 100,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [Color(0xFF8E24AA), Color(0xFFAB47BC)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Image.asset(
                                "assets/images/person.jpg",
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => const Icon(
                                  Icons.person,
                                  size: 50,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                            const SizedBox(height: 35),
                            TextField(
                              controller: emailcontroller,
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                hintText: "Email Address",
                                prefixIcon: const Icon(Icons.email_outlined, color: Colors.purple),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(30),
                                  borderSide: const BorderSide(color: Colors.purple),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(30),
                                  borderSide: BorderSide(color: Colors.purple.shade300, width: 1.5),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(30),
                                  borderSide: const BorderSide(color: Colors.purple, width: 2),
                                ),
                                contentPadding: const EdgeInsets.symmetric(vertical: 18),
                              ),
                            ),
                            const SizedBox(height: 18),
                            TextField(
                              controller: passwordcontroller,
                              obscureText: obscurePassword,
                              onSubmitted: (_) => handlelogin(),
                              decoration: InputDecoration(
                                hintText: "Password",
                                prefixIcon: const Icon(Icons.vpn_key_outlined, color: Colors.purple),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    obscurePassword ? Icons.visibility_off : Icons.visibility,
                                    color: Colors.purple,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      obscurePassword = !obscurePassword;
                                    });
                                  },
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(30),
                                  borderSide: const BorderSide(color: Colors.purple),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(30),
                                  borderSide: BorderSide(color: Colors.purple.shade300, width: 1.5),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(30),
                                  borderSide: const BorderSide(color: Colors.purple, width: 2),
                                ),
                                contentPadding: const EdgeInsets.symmetric(vertical: 18),
                              ),
                            ),
                            const SizedBox(height: 25),
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.purple,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  elevation: 3,
                                ),
                                onPressed: loading ? null : handlelogin,
                                child: Text(
                                  loading ? "please wait..." : "login",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextButton(onPressed: forgotPassword, child: const Text('Forgot password?')),
                            TextButton(
                              onPressed: editServerAddress,
                              child: Text('Server: ${ApiService.serverUrl}',
                                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}