import 'package:admin/appointments.dart';
import 'package:admin/categories.dart';
import 'package:admin/complains.dart';
import 'package:admin/dashboardview.dart';
import 'package:admin/loginpage.dart';
import 'package:admin/managedoctors.dart';
import 'package:admin/patientmanagement.dart';
import 'package:admin/payments.dart';
import 'package:admin/settings.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Admin panel shell: drawer menu + the selected section.
class dashboard extends StatefulWidget {
  const dashboard({super.key});

  @override
  State<dashboard> createState() => _dashboardState();
}

class _dashboardState extends State<dashboard> {
  int selectedMenu = 1;

  static const List<Map<String, dynamic>> menus = [
    {'title': 'Dashboard', 'icon': Icons.dashboard, 'index': 1},
    {'title': 'Categories', 'icon': Icons.category, 'index': 2},
    {'title': 'Manage Doctors', 'icon': Icons.medical_services_outlined, 'index': 3},
    {'title': 'Patient Management', 'icon': Icons.receipt_long, 'index': 4},
    {'title': 'Appointments', 'icon': Icons.calendar_month, 'index': 5},
    {'title': 'Payments', 'icon': Icons.payment, 'index': 6},
    {'title': 'Complains & Support', 'icon': Icons.rate_review_outlined, 'index': 7},
    {'title': 'Settings', 'icon': Icons.settings_outlined, 'index': 8},
  ];

  void open(int index) => setState(() => selectedMenu = index);

  Widget openScreen(int index) {
    switch (index) {
      case 2:
        return const categories();
      case 3:
        return const managedoctors();
      case 4:
        return const patientmanagement();
      case 5:
        return const appointments();
      case 6:
        return const payments();
      case 7:
        return const complains();
      case 8:
        return const setting();
      default:
        return dashboardview(onOpen: open);
    }
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const loginpage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          menus[selectedMenu - 1]['title'] as String,
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.purple),
        ),
        actions: [
          IconButton(tooltip: 'Log out', icon: const Icon(Icons.logout, color: Colors.purple), onPressed: logout),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.purple),
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  const CircleAvatar(backgroundImage: AssetImage('assets/images/person.jpg'), radius: 40),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.displayName ?? 'Admin',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          user?.email ?? '',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 14, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            ...menus.map((menu) {
              final bool isSelected = selectedMenu == menu['index'];
              return ListTile(
                leading: Icon(menu['icon'] as IconData, color: isSelected ? Colors.purple : Colors.grey),
                title: Text(
                  menu['title'] as String,
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? Colors.purple : Colors.black,
                  ),
                ),
                selected: isSelected,
                onTap: () {
                  Navigator.pop(context);
                  open(menu['index'] as int);
                },
              );
            }),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Log out', style: TextStyle(color: Colors.red)),
              onTap: logout,
            ),
          ],
        ),
      ),
      body: openScreen(selectedMenu),
    );
  }
}
