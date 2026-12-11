import 'package:admin/services/api_service.dart';
import 'package:admin/widgets/common.dart';
import 'package:flutter/material.dart';

/// FEEDBACK & RATINGS given by patients after completed appointments (read only).
/// GET /api/admin/feedback
class feedback extends StatefulWidget {
  const feedback({super.key});

  @override
  State<feedback> createState() => _feedbackState();
}

class _feedbackState extends State<feedback> {
  @override
  Widget build(BuildContext context) {
    return AdminPage(
      title: 'Feedback & Ratings',
      child: AsyncView<List>(
        load: () async => await ApiService.get('admin/feedback') as List,
        builder: (context, list) {
          double average = 0;
          if (list.isNotEmpty) {
            average = list.fold<num>(0, (sum, f) => sum + (f['rating'] ?? 0)) / list.length;
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${list.length} review(s) • average ★ ${average.toStringAsFixed(1)}',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              Expanded(
                child: TableCard(
                  emptyText: 'No feedback yet.',
                  columns: const ['Date', 'Patient', 'Doctor', 'Rating', 'Comment'],
                  rows: [
                    for (final f in list)
                      [
                        Text(formatDate(f['createdAt'])),
                        cellText(f['userName'], width: 150),
                        cellText('Dr. ${f['doctorName']}', width: 170),
                        Row(mainAxisSize: MainAxisSize.min, children: [
                          for (int i = 0; i < 5; i++)
                            Icon(i < (f['rating'] ?? 0) ? Icons.star : Icons.star_border,
                                size: 18, color: Colors.amber),
                        ]),
                        cellText(f['comment'] ?? '', width: 380),
                      ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
