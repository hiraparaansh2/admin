import 'package:admin/services/api_service.dart';
import 'package:admin/widgets/common.dart';
import 'package:flutter/material.dart';

/// APPOINTMENTS and RESCHEDULE REQUESTS (read only).
///
/// The admin can see who booked whom, when, and the payment / status, but NOT the
/// consultation chat or the prescription: medical conversations stay private.
///
/// GET /api/admin/appointments?status=...        GET /api/admin/reschedule-requests?status=...
class appointments extends StatefulWidget {
  const appointments({super.key});

  @override
  State<appointments> createState() => appointmentsstate();
}

class appointmentsstate extends State<appointments> {
  final GlobalKey<AsyncViewState<List>> _appointmentsView = GlobalKey();
  final GlobalKey<AsyncViewState<List>> _reschedulesView = GlobalKey();
  bool _showReschedules = false;
  String _status = '';
  String _rescheduleStatus = '';

  @override
  Widget build(BuildContext context) {
    return AdminPage(
      title: _showReschedules ? 'Reschedule Requests' : 'Appointments',
      subtitle: 'Read only',
      actions: [
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('Appointments')),
            ButtonSegment(value: true, label: Text('Reschedule requests')),
          ],
          selected: {_showReschedules},
          onSelectionChanged: (s) => setState(() => _showReschedules = s.first),
        ),
        if (!_showReschedules)
          FilterDropdown(
            value: _status,
            options: const {
              '': 'All',
              'PENDING': 'Pending',
              'ACCEPTED': 'Accepted',
              'COMPLETED': 'Completed',
              'REJECTED': 'Rejected',
              'CANCELLED': 'Cancelled',
            },
            onChanged: (v) {
              setState(() => _status = v);
              _appointmentsView.currentState?.reload();
            },
          )
        else
          FilterDropdown(
            value: _rescheduleStatus,
            options: const {'': 'All', 'PENDING': 'Pending', 'APPROVED': 'Approved', 'REJECTED': 'Rejected'},
            onChanged: (v) {
              setState(() => _rescheduleStatus = v);
              _reschedulesView.currentState?.reload();
            },
          ),
      ],
      child: _showReschedules ? _reschedules() : _appointments(),
    );
  }

  Widget _appointments() {
    return AsyncView<List>(
      key: _appointmentsView,
      load: () async =>
          await ApiService.get('admin/appointments${_status.isEmpty ? '' : '?status=$_status'}') as List,
      builder: (context, list) => TableCard(
        emptyText: 'No appointments.',
        columns: const ['Date', 'Time', 'Patient', 'Doctor', 'Fee', 'Payment', 'Status', 'Reason'],
        rows: [
          for (final a in list)
            [
              Text(formatDate(a['date'])),
              Text('${formatTime(a['startTime'])} - ${formatTime(a['endTime'])}'),
              cellText(a['userName'], width: 150),
              cellText('Dr. ${a['doctorName']}', width: 160),
              Text(money(a['consultationFee'])),
              a['paymentStatus'] == null ? const Text('Not paid') : StatusChip(a['paymentStatus']),
              StatusChip(a['status'] ?? ''),
              cellText(a['reason'], width: 200),
            ],
        ],
      ),
    );
  }

  Widget _reschedules() {
    return AsyncView<List>(
      key: _reschedulesView,
      load: () async => await ApiService.get(
          'admin/reschedule-requests${_rescheduleStatus.isEmpty ? '' : '?status=$_rescheduleStatus'}') as List,
      builder: (context, list) => TableCard(
        emptyText: 'No reschedule requests.',
        columns: const ['Requested on', 'Patient', 'Doctor', 'Asked by', 'From', 'To', 'Reason', 'Status'],
        rows: [
          for (final r in list)
            [
              Text(formatDateTime(r['createdAt'])),
              cellText(r['userName'], width: 150),
              cellText('Dr. ${r['doctorName']}', width: 160),
              Text(r['requestedBy'] == 'USER' ? 'Patient' : 'Doctor'),
              Text('${formatDate(r['oldDate'])}, ${formatTime(r['oldStartTime'])}'),
              Text('${formatDate(r['newDate'])}, ${formatTime(r['newStartTime'])}'),
              cellText(r['reason'], width: 200),
              StatusChip(r['status'] ?? ''),
            ],
        ],
      ),
    );
  }
}
