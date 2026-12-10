import 'package:admin/services/models.dart';
import 'package:admin/widgets/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Complaint parses the backend JSON shape', () {
    final c = Complaint.fromJson({
      'publicId': 'CMP-1',
      'reason': 'payment_issue',
      'description': 'Refund not received',
      'status': 'IN_PROGRESS',
      'createdAt': '2026-12-11T10:00:00+05:30',
      'user': {'name': 'Riya', 'role': 'PATIENT'},
    });
    expect(c.userName, 'Riya');
    expect(c.isOpen, isTrue);
    expect(c.createdAt, isNotNull);
  });

  test('Doctor visibility reflects account state first', () {
    final d = Doctor.fromJson({
      'publicId': 'DOC-1',
      'specialization': 'Gynecologist',
      'available': true,
      'hiddenByAdmin': false,
      'accountStatus': 'INACTIVE',
    });
    expect(d.visibility, 'Account suspended');
  });

  test('prettyEnum and formatMoney', () {
    expect(prettyEnum('IN_PROGRESS'), 'In progress');
    expect(formatMoney(null), '-');
  });

  testWidgets('StatusChip shows a readable label', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: StatusChip('IN_PROGRESS'))));
    expect(find.text('In progress'), findsOneWidget);
  });
}
