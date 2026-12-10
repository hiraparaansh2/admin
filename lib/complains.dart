import 'package:admin/colors.dart';
import 'package:admin/services/admin_api.dart';
import 'package:admin/services/api_error.dart';
import 'package:admin/services/models.dart';
import 'package:admin/widgets/common.dart';
import 'package:flutter/material.dart';

/// Complaints raised by users in the HerHealth app ("Raise complaint"). Admins reply and resolve them.
class complains extends StatefulWidget {
  const complains({super.key});

  @override
  State<complains> createState() => complainsstate();
}

class complainsstate extends State<complains> {
  static const statuses = ['OPEN', 'IN_PROGRESS', 'RESOLVED', 'REJECTED'];
  static const reasonLabels = {
    'doctor_late': 'Doctor was late / unavailable',
    'wrong_prescription': 'Incorrect prescription',
    'payment_issue': 'Payment or refund issue',
    'app_glitch': 'Technical or app glitch',
    'poor_behaviour': 'Unprofessional conduct',
    'other': 'Other',
  };

  String? status = 'OPEN';
  int page = 0;
  late Future<PageResult<Complaint>> future = load();

  Future<PageResult<Complaint>> load() => loadPageWithFallback<PageResult<Complaint>>(
        page,
        (p) => AdminApi.complaints(status: status, page: p),
        (r) => r.items.isEmpty,
        (p) => page = p,
      );

  void reload({bool resetPage = false}) => setState(() {
        if (resetPage) page = 0;
        future = load();
      });

  Future<void> respond(Complaint c) async {
    final response = TextEditingController(text: c.adminResponse ?? '');
    String newStatus = c.status == 'OPEN' ? 'IN_PROGRESS' : c.status;
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Respond to complaint'),
          content: SizedBox(
            width: 480,
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(reasonLabels[c.reason] ?? prettyEnum(c.reason), style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(c.description),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: newStatus,
                decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
                items: statuses.map((s) => DropdownMenuItem(value: s, child: Text(prettyEnum(s)))).toList(),
                onChanged: (v) => setLocal(() => newStatus = v ?? newStatus),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: response,
                maxLines: 4,
                maxLength: 1000,
                decoration: const InputDecoration(labelText: 'Reply to the user', border: OutlineInputBorder()),
              ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: colors.purple),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    final text = response.text.trim();
    WidgetsBinding.instance.addPostFrameCallback((_) => response.dispose());
    if (result != true || !mounted) return;
    try {
      await AdminApi.updateComplaint(c.publicId, status: newStatus, adminResponse: text);
      if (!mounted) return;
      showSnack(context, 'Complaint updated.');
      reload();
    } catch (e) {
      if (mounted) showSnack(context, apiErrorMessage(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SectionHeader(
          title: 'Complains & Support',
          subtitle: 'Raised by patients and doctors in the HerHealth app.',
          actions: [IconButton(onPressed: reload, icon: const Icon(Icons.refresh, color: colors.purple))],
        ),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              chip('All', status == null, () {
                status = null;
                reload(resetPage: true);
              }),
              for (final s in statuses)
                chip(prettyEnum(s), status == s, () {
                  status = s;
                  reload(resetPage: true);
                }),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<PageResult<Complaint>>(
            future: future,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) return const Loading();
              if (snap.hasError) return ErrorState(message: apiErrorMessage(snap.error!), onRetry: reload);
              final result = snap.data!;
              if (result.items.isEmpty) {
                return const EmptyState(icon: Icons.mark_email_read_outlined, message: 'No complaints here.');
              }
              return Column(children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: result.items.length,
                    itemBuilder: (context, i) => card(result.items[i]),
                  ),
                ),
                Pager(
                  page: result.page,
                  totalPages: result.totalPages,
                  totalItems: result.totalItems,
                  onPage: (p) {
                    page = p;
                    reload();
                  },
                ),
              ]);
            },
          ),
        ),
      ],
    );
  }

  Widget card(Complaint c) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const CircleAvatar(backgroundColor: colors.purple100, child: Icon(Icons.support_agent, color: colors.purple800)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(reasonLabels[c.reason] ?? prettyEnum(c.reason),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text(
                  [
                    c.userName ?? 'User',
                    if (c.userRole != null) prettyEnum(c.userRole!),
                    if (c.userEmail != null) c.userEmail!,
                    if (c.userPhone != null) c.userPhone!,
                    if (c.createdAt != null) formatDateTime(c.createdAt!),
                  ].join(' · '),
                  style: const TextStyle(color: Colors.grey),
                ),
              ]),
            ),
            StatusChip(c.status),
          ]),
          const SizedBox(height: 10),
          Text(c.description),
          if (c.adminResponse != null && c.adminResponse!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: colors.purple50, borderRadius: BorderRadius.circular(10)),
              child: Text('Admin reply: ${c.adminResponse}'),
            ),
          ],
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => respond(c),
              icon: const Icon(Icons.reply, color: colors.purple),
              label: Text(c.isOpen ? 'Respond' : 'Edit response', style: const TextStyle(color: colors.purple)),
            ),
          ),
        ]),
      ),
    );
  }

  Widget chip(String label, bool selected, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(label: Text(label), selected: selected, selectedColor: colors.purple100, onSelected: (_) => onTap()),
      );
}
