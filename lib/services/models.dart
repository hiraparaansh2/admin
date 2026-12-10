/// Data models matching the HerHealth backend's JSON.
library;

double? _toDouble(dynamic v) => v == null ? null : (v as num).toDouble();

/// Backend timestamps carry an offset (e.g. 2026-12-11T10:00:00+05:30); shown in the device's local time.
DateTime? _toDateTime(dynamic v) => v == null ? null : DateTime.tryParse(v as String)?.toLocal();

class CurrentUser {
  final String publicId;
  final String? name;
  final String? email;
  final String role;
  final String status;

  CurrentUser({required this.publicId, required this.role, required this.status, this.name, this.email});

  bool get isAdmin => role == 'ADMIN' && status == 'ACTIVE';

  factory CurrentUser.fromJson(Map<String, dynamic> j) => CurrentUser(
        publicId: j['publicId'] as String,
        name: j['name'] as String?,
        email: j['email'] as String?,
        role: j['role'] as String,
        status: j['status'] as String,
      );
}

class AdminStats {
  final int totalUsers;
  final int patients;
  final int doctors;
  final int admins;
  final int suspendedUsers;
  final int doctorProfiles;
  final int availableDoctors;
  final int totalAppointments;
  final int appointmentsToday;
  final Map<String, int> appointmentsByStatus;
  final double revenuePaid;

  AdminStats({
    required this.totalUsers,
    required this.patients,
    required this.doctors,
    required this.admins,
    required this.suspendedUsers,
    required this.doctorProfiles,
    required this.availableDoctors,
    required this.totalAppointments,
    required this.appointmentsToday,
    required this.appointmentsByStatus,
    required this.revenuePaid,
  });

  factory AdminStats.fromJson(Map<String, dynamic> j) => AdminStats(
        totalUsers: (j['totalUsers'] as num).toInt(),
        patients: (j['patients'] as num).toInt(),
        doctors: (j['doctors'] as num).toInt(),
        admins: (j['admins'] as num).toInt(),
        suspendedUsers: (j['suspendedUsers'] as num).toInt(),
        doctorProfiles: (j['doctorProfiles'] as num).toInt(),
        availableDoctors: (j['availableDoctors'] as num).toInt(),
        totalAppointments: (j['totalAppointments'] as num).toInt(),
        appointmentsToday: (j['appointmentsToday'] as num).toInt(),
        appointmentsByStatus:
            (j['appointmentsByStatus'] as Map).map((k, v) => MapEntry(k as String, (v as num).toInt())),
        revenuePaid: _toDouble(j['revenuePaid']) ?? 0,
      );
}

class AdminUser {
  final String publicId;
  final String? name;
  final String? email;
  final String? phone;
  final String role;
  final String status;
  final DateTime? lastLoginAt;
  final DateTime? createdAt;

  AdminUser({
    required this.publicId,
    required this.role,
    required this.status,
    this.name,
    this.email,
    this.phone,
    this.lastLoginAt,
    this.createdAt,
  });

  factory AdminUser.fromJson(Map<String, dynamic> j) => AdminUser(
        publicId: j['publicId'] as String,
        name: j['name'] as String?,
        email: j['email'] as String?,
        phone: j['phone'] as String?,
        role: j['role'] as String,
        status: j['status'] as String,
        lastLoginAt: _toDateTime(j['lastLoginAt']),
        createdAt: _toDateTime(j['createdAt']),
      );
}

class Doctor {
  final String publicId;
  final String userPublicId;
  final String? name;
  final String specialization;
  final String? qualification;
  final int? experienceYears;
  final double? consultationFee;
  final String? clinicName;
  final String? city;
  final double? rating;
  final bool available;
  final bool hiddenByAdmin;
  final String? accountRole;
  final String? accountStatus;

  Doctor({
    required this.publicId,
    required this.userPublicId,
    required this.specialization,
    required this.available,
    required this.hiddenByAdmin,
    this.name,
    this.qualification,
    this.experienceYears,
    this.consultationFee,
    this.clinicName,
    this.city,
    this.rating,
    this.accountRole,
    this.accountStatus,
  });

  /// What patients currently experience for this doctor.
  String get visibility {
    if (accountStatus != null && accountStatus != 'ACTIVE') return 'Account suspended';
    if (accountRole != null && accountRole != 'DOCTOR') return 'No longer a doctor';
    if (hiddenByAdmin) return 'Hidden by admin';
    if (!available) return 'Not accepting';
    return 'Visible';
  }

  factory Doctor.fromJson(Map<String, dynamic> j) => Doctor(
        publicId: j['publicId'] as String,
        userPublicId: j['userPublicId'] as String? ?? '',
        name: j['name'] as String?,
        specialization: j['specialization'] as String,
        qualification: j['qualification'] as String?,
        experienceYears: (j['experienceYears'] as num?)?.toInt(),
        consultationFee: _toDouble(j['consultationFee']),
        clinicName: j['clinicName'] as String?,
        city: j['city'] as String?,
        rating: _toDouble(j['rating']),
        available: j['available'] as bool? ?? false,
        hiddenByAdmin: j['hiddenByAdmin'] as bool? ?? false,
        accountRole: j['accountRole'] as String?,
        accountStatus: j['accountStatus'] as String?,
      );
}

class Appointment {
  final String publicId;
  final DateTime date;
  final String startTime;
  final String type;
  final String status;
  final String? reason;
  final String? doctorNotes;
  final double? fee;
  final String paymentStatus;
  final String? doctorName;
  final String? doctorSpecialization;
  final String? patientName;
  final String? patientPhone;
  final DateTime? createdAt;

  Appointment({
    required this.publicId,
    required this.date,
    required this.startTime,
    required this.type,
    required this.status,
    required this.paymentStatus,
    this.reason,
    this.doctorNotes,
    this.fee,
    this.doctorName,
    this.doctorSpecialization,
    this.patientName,
    this.patientPhone,
    this.createdAt,
  });

  String get time => startTime.length >= 5 ? startTime.substring(0, 5) : startTime;

  bool get isActive => status == 'REQUESTED' || status == 'CONFIRMED';

  factory Appointment.fromJson(Map<String, dynamic> j) {
    final d = (j['doctor'] as Map?)?.cast<String, dynamic>() ?? const {};
    final p = (j['patient'] as Map?)?.cast<String, dynamic>() ?? const {};
    return Appointment(
      publicId: j['publicId'] as String,
      date: DateTime.parse(j['date'] as String),
      startTime: j['startTime'] as String,
      type: j['type'] as String? ?? 'IN_PERSON',
      status: j['status'] as String,
      reason: j['reason'] as String?,
      doctorNotes: j['doctorNotes'] as String?,
      fee: _toDouble(j['fee']),
      paymentStatus: j['paymentStatus'] as String? ?? 'PENDING',
      doctorName: d['name'] as String?,
      doctorSpecialization: d['specialization'] as String?,
      patientName: p['name'] as String?,
      patientPhone: p['phone'] as String?,
      createdAt: _toDateTime(j['createdAt']),
    );
  }
}

class Category {
  final String publicId;
  final String name;
  final String? description;
  final bool active;
  final int doctorCount;
  final DateTime? createdAt;

  Category({
    required this.publicId,
    required this.name,
    required this.active,
    required this.doctorCount,
    this.description,
    this.createdAt,
  });

  factory Category.fromJson(Map<String, dynamic> j) => Category(
        publicId: j['publicId'] as String,
        name: j['name'] as String,
        description: j['description'] as String?,
        active: j['active'] as bool? ?? true,
        doctorCount: (j['doctorCount'] as num?)?.toInt() ?? 0,
        createdAt: _toDateTime(j['createdAt']),
      );
}

class Complaint {
  final String publicId;
  final String reason;
  final String description;
  final String status;
  final String? adminResponse;
  final String? userName;
  final String? userEmail;
  final String? userPhone;
  final String? userRole;
  final DateTime? createdAt;
  final DateTime? resolvedAt;

  Complaint({
    required this.publicId,
    required this.reason,
    required this.description,
    required this.status,
    this.adminResponse,
    this.userName,
    this.userEmail,
    this.userPhone,
    this.userRole,
    this.createdAt,
    this.resolvedAt,
  });

  bool get isOpen => status == 'OPEN' || status == 'IN_PROGRESS';

  factory Complaint.fromJson(Map<String, dynamic> j) {
    final u = (j['user'] as Map?)?.cast<String, dynamic>() ?? const {};
    return Complaint(
      publicId: j['publicId'] as String,
      reason: j['reason'] as String,
      description: j['description'] as String? ?? '',
      status: j['status'] as String,
      adminResponse: j['adminResponse'] as String?,
      userName: u['name'] as String?,
      userEmail: u['email'] as String?,
      userPhone: u['phone'] as String?,
      userRole: u['role'] as String?,
      createdAt: _toDateTime(j['createdAt']),
      resolvedAt: _toDateTime(j['resolvedAt']),
    );
  }
}

class PageResult<T> {
  final List<T> items;
  final int page;
  final int totalItems;
  final int totalPages;

  PageResult({required this.items, required this.page, required this.totalItems, required this.totalPages});

  factory PageResult.fromJson(Map<String, dynamic> j, T Function(Map<String, dynamic>) parse) => PageResult(
        items: (j['items'] as List).map((e) => parse((e as Map).cast<String, dynamic>())).toList(),
        page: (j['page'] as num).toInt(),
        totalItems: (j['totalItems'] as num).toInt(),
        totalPages: (j['totalPages'] as num).toInt(),
      );
}
