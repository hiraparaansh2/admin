import 'package:admin/dashboard.dart';
import 'package:admin/services/admin_api.dart';
import 'package:admin/services/api_error.dart';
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

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.red));
  }

  /// 1. Firebase checks email + password.  2. The backend confirms the account has role ADMIN.
  /// Admin accounts are normal HerHealth accounts promoted with make-admin.ps1 (see HOW_TO_RUN.md).
  Future<void> handlelogin() async {
    final enteredEmail = emailcontroller.text.trim();
    final enteredPassword = passwordcontroller.text;
    if (enteredEmail.isEmpty || enteredPassword.isEmpty) {
      showMessage('Enter your email and password.');
      return;
    }

    setState(() => loading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(email: enteredEmail, password: enteredPassword);
      // Creates the backend account on first login (as a normal user) and returns the current role.
      final me = await AdminApi.syncLogin();
      if (!me.isAdmin) {
        await FirebaseAuth.instance.signOut();
        showMessage(me.status != 'ACTIVE'
            ? 'This account is suspended.'
            : 'This account is not an admin yet. Ask the server owner to run make-admin for ${me.email ?? enteredEmail}, then log in again.');
        return;
      }
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const dashboard()));
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'invalid-email':
          showMessage('Please enter a valid email address.');
        case 'invalid-credential':
        case 'user-not-found':
        case 'wrong-password':
          showMessage('Invalid email or password.');
        case 'too-many-requests':
          showMessage('Too many attempts. Please try again later.');
        case 'network-request-failed':
          showMessage('Please check your internet connection.');
        default:
          showMessage('Login failed. Please try again.');
      }
    } catch (e) {
      await FirebaseAuth.instance.signOut();
      final status = apiErrorStatus(e);
      showMessage(status == 403 ? 'This account is suspended.' : apiErrorMessage(e));
    } finally {
      if (mounted) setState(() => loading = false);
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
                              onSubmitted: (_) => loading ? null : handlelogin(),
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
                                child: loading
                                    ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                      )
                                    : const Text(
                                        "login",
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                              ),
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