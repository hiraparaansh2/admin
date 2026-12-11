import 'dart:typed_data';

import 'package:admin/services/api_service.dart';
import 'package:admin/widgets/common.dart';
import 'package:flutter/material.dart';

/// MANAGE DOCTORS: check a doctor's details and documents, then verify or reject.
/// Patients can find and book only VERIFIED doctors.
///
/// GET /api/admin/doctors?status=PENDING|VERIFIED|REJECTED
/// GET /api/doctors/{id}/documents
/// PUT /api/admin/doctors/{id}/verification   {status: VERIFIED | REJECTED}
class managedoctors extends StatefulWidget {
  const managedoctors({super.key});

  @override
  State<managedoctors> createState() => managedoctorsstate();
}

class managedoctorsstate extends State<managedoctors> {
  final GlobalKey<AsyncViewState<List>> _view = GlobalKey();
  String _status = 'PENDING'; // new doctors first

  Future<List> _load() async =>
      await ApiService.get('admin/doctors${_status.isEmpty ? '' : '?status=$_status'}') as List;

  Future<void> _setStatus(Map<String, dynamic> doctor, String status) async {
    final verify = status == 'VERIFIED';
    final ok = await confirm(
      context,
      verify ? 'Verify doctor?' : 'Reject doctor?',
      verify
          ? 'Dr. ${doctor['name']} will become visible to patients and can receive bookings.'
          : 'Dr. ${doctor['name']} will not be visible to patients.',
    );
    if (!ok) return;
    try {
      await ApiService.put('admin/doctors/${doctor['publicId']}/verification', {'status': status});
      if (mounted) showMessage(context, verify ? 'Doctor verified' : 'Doctor rejected');
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message, error: true);
    }
    _view.currentState?.reload();
  }

  Future<void> _openDetails(Map<String, dynamic> doctor) async {
    final decision = await showDialog<String>(
      context: context,
      builder: (context) => _DoctorDialog(doctor: doctor),
    );
    if (decision != null) _setStatus(doctor, decision);
  }

  @override
  Widget build(BuildContext context) {
    return AdminPage(
      title: 'Manage Doctors',
      subtitle: 'Verify doctors before patients can book them',
      actions: [
        FilterDropdown(
          value: _status,
          options: const {'': 'All', 'PENDING': 'Pending', 'VERIFIED': 'Verified', 'REJECTED': 'Rejected'},
          onChanged: (v) {
            setState(() => _status = v);
            _view.currentState?.reload();
          },
        ),
      ],
      child: AsyncView<List>(
        key: _view,
        load: _load,
        builder: (context, list) => TableCard(
          emptyText: 'No doctors in this list.',
          columns: const ['Doctor', 'Specialization', 'Reg. number', 'Experience', 'Fee', 'Rating', 'Status', 'Actions'],
          rows: [
            for (final d in list)
              [
                cellText('Dr. ${d['name']}', width: 180),
                cellText(d['specialization'], width: 160),
                cellText(d['registrationNumber'], width: 130),
                Text('${d['experienceYears']} yrs'),
                Text(money(d['consultationFee'])),
                Text('★ ${((d['averageRating'] ?? 0) as num).toStringAsFixed(1)} (${d['totalFeedback']})'),
                StatusChip(d['verificationStatus'] ?? ''),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  TextButton(
                    onPressed: () => _openDetails(Map<String, dynamic>.from(d)),
                    child: const Text('View & documents'),
                  ),
                  if (d['verificationStatus'] != 'VERIFIED')
                    IconButton(
                      tooltip: 'Verify',
                      icon: const Icon(Icons.verified, color: Colors.green),
                      onPressed: () => _setStatus(Map<String, dynamic>.from(d), 'VERIFIED'),
                    ),
                  if (d['verificationStatus'] != 'REJECTED')
                    IconButton(
                      tooltip: 'Reject',
                      icon: const Icon(Icons.block, color: Colors.red),
                      onPressed: () => _setStatus(Map<String, dynamic>.from(d), 'REJECTED'),
                    ),
                ]),
              ],
          ],
        ),
      ),
    );
  }
}

/// Profile + uploaded documents of one doctor. Closes with 'VERIFIED' / 'REJECTED' or nothing.
class _DoctorDialog extends StatelessWidget {
  final Map<String, dynamic> doctor;

  const _DoctorDialog({required this.doctor});

  @override
  Widget build(BuildContext context) {
    final d = doctor;
    final List cats = d['categories'] ?? [];
    return AlertDialog(
      title: Row(children: [
        Expanded(child: Text('Dr. ${d['name']}')),
        StatusChip(d['verificationStatus'] ?? ''),
      ]),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _line('Specialization', d['specialization']),
              _line('Qualification', d['qualification']),
              _line('Registration number', d['registrationNumber']),
              _line('Experience', '${d['experienceYears']} years'),
              _line('Consultation fee', money(d['consultationFee'])),
              _line('Categories', cats.map((c) => c['name']).join(', ')),
              if ((d['bio'] ?? '').toString().isNotEmpty) _line('About', d['bio']),
              const Divider(height: 28),
              const Text('Documents', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              AsyncView<List>(
                load: () async => await ApiService.get('doctors/${d['publicId']}/documents') as List,
                builder: (context, docs) {
                  if (docs.isEmpty) {
                    return const Text('The doctor has not uploaded any document yet.',
                        style: TextStyle(color: Colors.black54));
                  }
                  return Column(children: [
                    for (final doc in docs)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.insert_drive_file_outlined),
                        title: Text((doc['documentType'] ?? '').toString().replaceAll('_', ' ')),
                        subtitle: Text('Uploaded ${formatDateTime(doc['uploadedAt'])}'),
                        trailing: OutlinedButton(
                          onPressed: () => showDialog(
                            context: context,
                            builder: (_) => _FileDialog(path: doc['fileUrl'], title: doc['documentType'] ?? ''),
                          ),
                          child: const Text('Open'),
                        ),
                      ),
                  ]);
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        if (d['verificationStatus'] != 'REJECTED')
          TextButton(
            onPressed: () => Navigator.pop(context, 'REJECTED'),
            child: const Text('Reject', style: TextStyle(color: Colors.red)),
          ),
        if (d['verificationStatus'] != 'VERIFIED')
          FilledButton(onPressed: () => Navigator.pop(context, 'VERIFIED'), child: const Text('Verify')),
      ],
    );
  }

  Widget _line(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 170, child: Text(label, style: const TextStyle(color: Colors.black54))),
        Expanded(child: Text('${value ?? ''}')),
      ]),
    );
  }
}

/// Shows one uploaded image. The file is downloaded with the admin's login token.
class _FileDialog extends StatelessWidget {
  final String path;
  final String title;

  const _FileDialog({required this.path, required this.title});

  @override
  Widget build(BuildContext context) {
    final bool isPdf = path.toLowerCase().endsWith('.pdf');
    return AlertDialog(
      title: Text(title.replaceAll('_', ' ')),
      content: SizedBox(
        width: 640,
        height: 520,
        child: isPdf
            ? const Center(child: Text('This document is a PDF and cannot be previewed here.'))
            : AsyncView<Uint8List>(
                load: () => ApiService.fileBytes(path),
                builder: (context, bytes) => InteractiveViewer(child: Image.memory(bytes, fit: BoxFit.contain)),
              ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
    );
  }
}
