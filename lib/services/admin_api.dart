import 'package:admin/services/api_client.dart';
import 'package:admin/services/models.dart';

Map<String, dynamic> _map(dynamic data) => (data as Map).cast<String, dynamic>();

/// All admin calls. The backend rejects them (403) unless the signed-in account has role ADMIN.
class AdminApi {
  AdminApi._();

  static Future<CurrentUser> me() async => CurrentUser.fromJson(_map((await ApiClient.dio.get('/api/users/me')).data));

  /// Called right after Firebase login: creates the account if new (the backend never grants ADMIN here)
  /// and records the login.
  static Future<CurrentUser> syncLogin() async =>
      CurrentUser.fromJson(_map((await ApiClient.dio.post('/api/users/sync', data: {'role': 'PATIENT'})).data));

  static Future<AdminStats> stats() async =>
      AdminStats.fromJson(_map((await ApiClient.dio.get('/api/admin/stats')).data));

  // ---------------------------------------------------------------- users

  static Future<PageResult<AdminUser>> users({String? role, String? status, String? query, int page = 0, int size = 20}) async {
    final res = await ApiClient.dio.get('/api/admin/users', queryParameters: {
      'role': ?role,
      'status': ?status,
      if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
      'page': page,
      'size': size,
    });
    return PageResult.fromJson(_map(res.data), AdminUser.fromJson);
  }

  static Future<AdminUser> updateUser(String publicId, {String? role, String? status}) async {
    final res = await ApiClient.dio.patch('/api/admin/users/$publicId', data: {'role': ?role, 'status': ?status});
    return AdminUser.fromJson(_map(res.data));
  }

  // -------------------------------------------------------------- doctors

  static Future<List<Doctor>> doctors() async {
    final res = await ApiClient.dio.get('/api/admin/doctors');
    return (res.data as List).map((e) => Doctor.fromJson(_map(e))).toList();
  }

  static Future<Doctor> setDoctorHidden(String publicId, bool hidden) async {
    final res = await ApiClient.dio.patch('/api/admin/doctors/$publicId', data: {'hiddenByAdmin': hidden});
    return Doctor.fromJson(_map(res.data));
  }

  // --------------------------------------------------------- appointments

  static Future<PageResult<Appointment>> appointments(
      {String? status, String? paymentStatus, int page = 0, int size = 20}) async {
    final res = await ApiClient.dio.get('/api/admin/appointments', queryParameters: {
      'status': ?status,
      'paymentStatus': ?paymentStatus,
      'page': page,
      'size': size,
    });
    return PageResult.fromJson(_map(res.data), Appointment.fromJson);
  }

  static Future<Appointment> cancelAppointment(String publicId) async =>
      Appointment.fromJson(_map((await ApiClient.dio.post('/api/admin/appointments/$publicId/cancel')).data));

  // ----------------------------------------------------------- categories

  static Future<List<Category>> categories() async {
    final res = await ApiClient.dio.get('/api/admin/categories');
    return (res.data as List).map((e) => Category.fromJson(_map(e))).toList();
  }

  static Future<Category> createCategory(String name, String? description) async {
    final res = await ApiClient.dio.post('/api/admin/categories', data: {'name': name, 'description': description});
    return Category.fromJson(_map(res.data));
  }

  static Future<Category> updateCategory(String publicId, {String? name, String? description, bool? active}) async {
    final res = await ApiClient.dio.put('/api/admin/categories/$publicId', data: {
      'name': ?name,
      'description': ?description,
      'active': ?active,
    });
    return Category.fromJson(_map(res.data));
  }

  // ----------------------------------------------------------- complaints

  static Future<PageResult<Complaint>> complaints({String? status, int page = 0, int size = 20}) async {
    final res = await ApiClient.dio.get('/api/admin/complaints', queryParameters: {
      'status': ?status,
      'page': page,
      'size': size,
    });
    return PageResult.fromJson(_map(res.data), Complaint.fromJson);
  }

  static Future<Complaint> updateComplaint(String publicId, {required String status, String? adminResponse}) async {
    final res = await ApiClient.dio.patch('/api/admin/complaints/$publicId', data: {
      'status': status,
      'adminResponse': ?adminResponse,
    });
    return Complaint.fromJson(_map(res.data));
  }

  // ------------------------------------------------------------- settings

  static Future<Map<String, String>> settings() async {
    final res = await ApiClient.dio.get('/api/settings');
    return (res.data as Map).map((k, v) => MapEntry(k as String, v?.toString() ?? ''));
  }

  static Future<Map<String, String>> saveSettings(Map<String, String> values) async {
    final res = await ApiClient.dio.put('/api/admin/settings', data: values);
    return (res.data as Map).map((k, v) => MapEntry(k as String, v?.toString() ?? ''));
  }
}
