import 'package:admin/services/api_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// THE LOGGED-IN ADMIN.
///
/// There is no admin registration anywhere. An admin account is made like this:
///   1. Create the user in the Firebase console (Authentication > Users > Add user).
///   2. Put that user's UID into ADMIN_FIREBASE_UIDS in the backend's .env file.
/// At login the backend sees the UID in that list and answers with role ADMIN.
/// Any other account that tries to log in here is signed out again.
class Session {
  static Map<String, dynamic>? user;

  static String get name => user?['name'] ?? 'Admin';
  static String get email => user?['email'] ?? '';
  static bool get isAdmin => user?['role'] == 'ADMIN';

  /// Email + password login. Throws [ApiException] with a message for the login screen.
  static Future<void> login(String email, String password) async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw ApiException(switch (e.code) {
        'invalid-email' => 'Please enter a valid email address.',
        'user-disabled' => 'This account is disabled.',
        'too-many-requests' => 'Too many attempts. Please wait a little and try again.',
        'network-request-failed' => 'No internet connection.',
        _ => 'Wrong email or password.',
      });
    }
    await _loadFromBackend();
  }

  /// Called when the page opens: is an admin still logged in?
  static Future<bool> restore() async {
    if (FirebaseAuth.instance.currentUser == null) return false;
    try {
      await _loadFromBackend();
      return true;
    } on ApiException {
      return false;
    }
  }

  /// Sends the Firebase token to the backend and keeps the profile only if the role is ADMIN.
  static Future<void> _loadFromBackend() async {
    final token = await FirebaseAuth.instance.currentUser!.getIdToken();
    try {
      final data = await ApiService.post('auth/firebase', {'idToken': token});
      user = Map<String, dynamic>.from(data['user']);
    } catch (_) {
      await logout();
      rethrow;
    }
    if (!isAdmin) {
      await logout();
      throw ApiException('This account is not an admin account.');
    }
  }

  static Future<void> logout() async {
    user = null;
    await FirebaseAuth.instance.signOut();
  }
}
