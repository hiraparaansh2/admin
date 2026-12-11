import 'package:admin/colors.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Small shared pieces used by every admin screen.

void showMessage(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: error ? Colors.red.shade700 : colors.purple700,
      behavior: SnackBarBehavior.floating,
      width: 420,
    ));
}

Future<bool> confirm(BuildContext context, String title, String message) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('No')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Yes')),
      ],
    ),
  );
  return result ?? false;
}

/// Loads data once and shows loading / error / the content.
/// `key.currentState?.reload()` loads again (after a change or when a filter changes).
class AsyncView<T> extends StatefulWidget {
  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data) builder;

  const AsyncView({super.key, required this.load, required this.builder});

  @override
  State<AsyncView<T>> createState() => AsyncViewState<T>();
}

class AsyncViewState<T> extends State<AsyncView<T>> {
  late Future<T> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.load();
  }

  void reload() => setState(() => _future = widget.load());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator(color: colors.purple));
        }
        if (snapshot.hasError) {
          return Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.cloud_off, size: 48, color: Colors.grey),
              const SizedBox(height: 12),
              Text(snapshot.error.toString(), textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton.icon(onPressed: reload, icon: const Icon(Icons.refresh), label: const Text('Try again')),
            ]),
          );
        }
        return widget.builder(context, snapshot.data as T);
      },
    );
  }
}

/// The frame of an admin page: title, optional filter / buttons on the right, then the content.
class AdminPage extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final Widget child;

  const AdminPage({super.key, required this.title, this.subtitle, this.actions = const [], required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF7F3F9),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                if (subtitle != null) Text(subtitle!, style: const TextStyle(color: Colors.black54)),
              ]),
              const SizedBox(width: 12),
              ...actions,
            ],
          ),
          const SizedBox(height: 16),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// A drop-down used as a list filter. [options] maps the value sent to the API to its label;
/// the empty value '' means "All".
class FilterDropdown extends StatelessWidget {
  final String value;
  final Map<String, String> options;
  final ValueChanged<String> onChanged;

  const FilterDropdown({super.key, required this.value, required this.options, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.purple100),
      ),
      child: DropdownButton<String>(
        value: value,
        underline: const SizedBox(),
        items: [for (final o in options.entries) DropdownMenuItem(value: o.key, child: Text(o.value))],
        onChanged: (v) => onChanged(v ?? ''),
      ),
    );
  }
}

/// A white card with a table that scrolls both ways when it is bigger than the screen.
class TableCard extends StatelessWidget {
  final List<String> columns;
  final List<List<Widget>> rows;
  final String emptyText;

  const TableCard({super.key, required this.columns, required this.rows, this.emptyText = 'Nothing to show.'});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: colors.purple100),
      ),
      clipBehavior: Clip.antiAlias,
      child: rows.isEmpty
          ? Center(child: Text(emptyText, style: const TextStyle(color: Colors.black54)))
          : LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: constraints.maxWidth),
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(colors.purple50),
                      dataRowMaxHeight: 64,
                      columns: [
                        for (final c in columns)
                          DataColumn(label: Text(c, style: const TextStyle(fontWeight: FontWeight.bold))),
                      ],
                      rows: [
                        for (final r in rows) DataRow(cells: [for (final cell in r) DataCell(cell)]),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

/// Coloured label for a status such as PENDING / VERIFIED / SUCCESS.
class StatusChip extends StatelessWidget {
  final String status;

  const StatusChip(this.status, {super.key});

  Color get _color {
    switch (status) {
      case 'ACCEPTED':
      case 'SUCCESS':
      case 'VERIFIED':
      case 'COMPLETED':
      case 'APPROVED':
      case 'RESOLVED':
      case 'ACTIVE':
        return Colors.green.shade700;
      case 'PENDING':
      case 'IN_PROGRESS':
      case 'OPEN':
        return Colors.orange.shade800;
      case 'REJECTED':
      case 'CANCELLED':
      case 'FAILED':
      case 'BLOCKED':
      case 'INACTIVE':
        return Colors.red.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: _color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
      child: Text(status.replaceAll('_', ' '),
          style: TextStyle(color: _color, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }
}

/// Text cell that cuts long text and shows all of it on hover.
Widget cellText(dynamic value, {double width = 220}) {
  final text = (value ?? '').toString();
  return Tooltip(
    message: text.length > 30 ? text : '',
    child: SizedBox(width: width, child: Text(text, maxLines: 2, overflow: TextOverflow.ellipsis)),
  );
}

// ---------- Dates and money ----------

/// "2026-12-12" -> "12 Dec 2026"
String formatDate(dynamic date) {
  if (date == null) return '';
  try {
    return DateFormat('dd MMM yyyy').format(DateTime.parse(date.toString()));
  } catch (_) {
    return date.toString();
  }
}

/// "10:00:00" -> "10:00 AM"
String formatTime(dynamic time) {
  if (time == null) return '';
  try {
    final parts = time.toString().split(':');
    return DateFormat('hh:mm a').format(DateTime(2000, 1, 1, int.parse(parts[0]), int.parse(parts[1])));
  } catch (_) {
    return time.toString();
  }
}

/// Backend date-time (India time) -> "12 Dec 2026, 10:00 AM"
String formatDateTime(dynamic value) {
  if (value == null) return '';
  try {
    return DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.parse(value.toString()));
  } catch (_) {
    return value.toString();
  }
}

String money(dynamic amount) {
  final value = num.tryParse('${amount ?? 0}') ?? 0;
  return '₹${value == value.roundToDouble() ? value.toInt() : value.toStringAsFixed(2)}';
}
