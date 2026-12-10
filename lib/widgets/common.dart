import 'package:admin/colors.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

String formatDate(DateTime d) => DateFormat('d MMM yyyy').format(d);

String formatDateTime(DateTime d) => DateFormat('d MMM yyyy, HH:mm').format(d);

String formatMoney(double? v) =>
    v == null ? '-' : NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: v == v.roundToDouble() ? 0 : 2).format(v);

String prettyEnum(String value) {
  final s = value.replaceAll('_', ' ').toLowerCase();
  return s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

Color statusColor(String status) {
  switch (status) {
    case 'REQUESTED':
    case 'OPEN':
    case 'PENDING':
      return Colors.orange;
    case 'CONFIRMED':
    case 'IN_PROGRESS':
      return Colors.blue;
    case 'COMPLETED':
    case 'RESOLVED':
    case 'ACTIVE':
    case 'PAID':
    case 'Visible':
      return Colors.green;
    case 'CANCELLED':
    case 'REJECTED':
    case 'INACTIVE':
    case 'REFUNDED':
      return Colors.red;
    default:
      return Colors.grey;
  }
}

class StatusChip extends StatelessWidget {
  final String status;
  final String? label;
  const StatusChip(this.status, {super.key, this.label});

  @override
  Widget build(BuildContext context) {
    final c = statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withValues(alpha: 0.5)),
      ),
      child: Text(label ?? prettyEnum(status), style: TextStyle(color: c, fontWeight: FontWeight.w600, fontSize: 12)),
    );
  }
}

/// Page title row used at the top of every admin section.
class SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Widget> actions;
  const SectionHeader({super.key, required this.title, required this.subtitle, this.actions = const []});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 8,
        spacing: 12,
        children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text(subtitle, style: const TextStyle(color: Colors.grey)),
          ]),
          Wrap(spacing: 8, runSpacing: 8, children: actions),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  const EmptyState({super.key, required this.icon, required this.message});

  @override
  Widget build(BuildContext context) => ListView(children: [
        const SizedBox(height: 100),
        Icon(icon, size: 64, color: colors.purple200),
        const SizedBox(height: 12),
        Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey, fontSize: 16)),
      ]);
}

class ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const ErrorState({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => ListView(children: [
        const SizedBox(height: 100),
        const Icon(Icons.cloud_off, size: 64, color: Colors.grey),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
        ),
        const SizedBox(height: 16),
        Center(
          child: FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Try again'),
            style: FilledButton.styleFrom(backgroundColor: colors.purple),
          ),
        ),
      ]);
}

class Loading extends StatelessWidget {
  const Loading({super.key});
  @override
  Widget build(BuildContext context) => const Center(child: CircularProgressIndicator(color: colors.purple));
}

void showSnack(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), backgroundColor: error ? Colors.red : Colors.green));
}

Future<bool> confirmDialog(BuildContext context, String title, String message, {String confirmLabel = 'Yes'}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('No')),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: FilledButton.styleFrom(backgroundColor: colors.purple),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// Prev / next page controls.
class Pager extends StatelessWidget {
  final int page;
  final int totalPages;
  final int totalItems;
  final ValueChanged<int> onPage;
  const Pager({super.key, required this.page, required this.totalPages, required this.totalItems, required this.onPage});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          IconButton(onPressed: page > 0 ? () => onPage(page - 1) : null, icon: const Icon(Icons.chevron_left)),
          Text('Page ${page + 1} of ${totalPages == 0 ? 1 : totalPages} · $totalItems total'),
          IconButton(onPressed: page + 1 < totalPages ? () => onPage(page + 1) : null, icon: const Icon(Icons.chevron_right)),
        ]),
      );
}

/// Loads a page; if it comes back empty while page > 0 (e.g. last item removed), steps back one page.
Future<T> loadPageWithFallback<T>(int page, Future<T> Function(int page) load, bool Function(T) isEmpty,
    void Function(int page) setPage) async {
  var result = await load(page);
  if (isEmpty(result) && page > 0) {
    setPage(page - 1);
    result = await load(page - 1);
  }
  return result;
}
