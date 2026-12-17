
import 'package:admin/appointments.dart';
import 'package:admin/categories.dart';
import 'package:admin/complains.dart';
import 'package:admin/dashboardview.dart';
import 'package:admin/articles.dart';
import 'package:admin/faqs.dart';
import 'package:admin/stories.dart';
import 'package:admin/feedback.dart';
import 'package:admin/loginpage.dart';
import 'package:admin/managedoctors.dart';
import 'package:admin/notification.dart';
import 'package:admin/services/api_service.dart';
import 'package:admin/patientmanagement.dart';
import 'package:admin/payments.dart';
import 'package:admin/services/session.dart';
import 'package:admin/settings.dart';
import 'package:admin/widgets/common.dart';
import 'package:flutter/material.dart';



class dashboard extends StatefulWidget {
  const dashboard({super.key});

  @override
  _dashboardState createState() => _dashboardState();
}

class _dashboardState extends State<dashboard> {
  int selectedMenu = 1;
  int unreadNotifications = 0; // shown as a red number on the bell

  @override
  void initState() {
    super.initState();
    loadUnreadCount();
  }

  /// GET /api/notifications/unread-count
  Future<void> loadUnreadCount() async {
    try {
      final data = await ApiService.get('notifications/unread-count');
      if (mounted) setState(() => unreadNotifications = (data['unreadCount'] as num).toInt());
    } catch (_) {
      // the counter is only a hint; the Notifications page shows the real error
    }
  }

  final List<Map<String, dynamic>> menus = [
    {
      'title': 'Dashboard',
      'icon': Icons.dashboard,
      'index': 1,
    },

    {
      'title' : 'Categories',
      'icon' : Icons.category,
      'index' : 2,
    },

    {
      'title': 'Manage Doctors',
      'icon': Icons.medical_services_outlined,
      'index': 3,
    },
    {
      'title': 'Users',
      'icon': Icons.people_outline,
      'index': 4,
    },
    {
      'title': 'Appointments',
      'icon': Icons.calendar_month,
      'index': 5,
    },
    {
      'title': 'Payments',
      'icon': Icons.payment,
      'index': 6,
    },
    {
      'title': 'Complaints & Support',
      'icon': Icons.rate_review_outlined,
      'index': 7,
    },
    {
      'title': 'Feedback & Ratings',
      'icon': Icons.star_outline,
      'index': 8,
    },
    {
      'title': 'FAQs',
      'icon': Icons.help_center_outlined,
      'index': 9,
    },
    {
      'title': 'Health Articles',
      'icon': Icons.article_outlined,
      'index': 11,
    },
    {
      'title': 'Community Stories',
      'icon': Icons.forum_outlined,
      'index': 12,
    },
    {
      'title': 'Notifications',
      'icon': Icons.notifications_outlined,
      'index': 13,
    },
    {
      'title': 'Settings',
      'icon': Icons.settings_outlined,
      'index': 10,
    },
  ];

  Widget openScreen(int index) {
    switch (index) {
      case 1:
        return dashboardview(onOpen: (index) => setState(() => selectedMenu = index));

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
        return const feedback();

      case 9:
        return const faqs();

      case 10:
        return const setting();

      case 11:
        return const articles();

      case 12:
        return const stories();

      case 13:
        return notification(
          onOpen: (index) => setState(() => selectedMenu = index),
          onChanged: loadUnreadCount,
        );

      default:
        return const SizedBox();
    }
  }

  Future<void> _logout() async {
    if (!await confirm(context, 'Logout?', 'You will need to log in again to use the admin panel.')) return;
    await Session.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
        context, MaterialPageRoute(builder: (context) => const loginpage()), (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          menus.firstWhere((menu) => menu['index'] == selectedMenu)['title'],
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.purple
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () {
              setState(() => selectedMenu = 13);
              loadUnreadCount();
            },
            icon: Badge(
              isLabelVisible: unreadNotifications > 0,
              label: Text('$unreadNotifications'),
              child: const Icon(Icons.notifications_outlined, color: Colors.purple),
            ),
          ),
          TextButton.icon(onPressed: _logout, icon: const Icon(Icons.logout), label: const Text('Logout')),
          const SizedBox(width: 12),
        ],
      ),

      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                color: Colors.purple,
              ),
              padding: const EdgeInsets.all(20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const CircleAvatar(
                    radius: 36,
                    child: Icon(Icons.admin_panel_settings, size: 40),
                  ),

                  const SizedBox(width: 15),

                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          Session.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          Session.email,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            ...menus.map((menu) {
              final bool isSelected =
                  selectedMenu == menu['index'];

              return ListTile(
                leading: Icon(
                  menu['icon'],
                  color: isSelected
                      ? Colors.purple
                      : Colors.grey,
                ),

                title: Text(
                  menu['title'],
                  style: TextStyle(
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: isSelected
                        ? Colors.purple
                        : Colors.black,
                  ),
                ),

                selected: isSelected,

                onTap: () {
                  Navigator.pop(context);

                  setState(() {
                    selectedMenu = menu['index'];
                  });
                },
              );
            }),
          ],
        ),
      ),
      // The key makes Flutter build a fresh screen when the menu changes
      body: KeyedSubtree(key: ValueKey(selectedMenu), child: openScreen(selectedMenu)),
    );
  }
}