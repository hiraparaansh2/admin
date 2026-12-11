
import 'package:admin/appointments.dart';
import 'package:admin/categories.dart';
import 'package:admin/complains.dart';
import 'package:admin/dashboardview.dart';
import 'package:admin/feedback.dart';
import 'package:admin/managedoctors.dart';
import 'package:admin/patientmanagement.dart';
import 'package:admin/payments.dart';
import 'package:admin/prescriptions.dart';
import 'package:admin/settings.dart';
import 'package:flutter/material.dart';



class dashboard extends StatefulWidget {
  const dashboard({super.key});

  @override
  _dashboardState createState() => _dashboardState();
}

class _dashboardState extends State<dashboard> {
  int selectedMenu = 1;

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
      'title': 'Patient Management',
      'icon': Icons.receipt_long,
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
      'title': 'Complains & Support',
      'icon': Icons.rate_review_outlined,
      'index': 7,
    },
    {
      'title': 'Feedback & Rating',
      'icon': Icons.help_center_outlined,
      'index': 8,
    },
    {
      'title': 'Settings',
      'icon': Icons.settings_outlined,
      'index': 9,
    },
  ];

  Widget openScreen(int index) {
    switch (index) {
      case 1:
        return dashboardview();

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
        return const setting();

      default:
        return _dashboardContent();
    }
  }

  Widget _dashboardContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Welcome to Admin Dashboard',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Manage your HerHealth application from here.',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),

          const SizedBox(height: 25),
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _dashboardCard(
                'Doctors',
                Icons.medical_services_outlined,
                Colors.blue,
              ),
              _dashboardCard(
                'Patients',
                Icons.people_outline,
                Colors.green,
              ),
              _dashboardCard(
                'Appointments',
                Icons.calendar_month,
                Colors.orange,
              ),
              _dashboardCard(
                'Payments',
                Icons.payment,
                Colors.purple,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dashboardCard(
      String title,
      IconData icon,
      Color color,
      ) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 40,
              color: color,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          menus[selectedMenu - 1]['title'],
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.purple
          ),
        ),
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
                    backgroundImage:
                    AssetImage('assets/images/person.jpg'),
                    radius: 40,
                  ),

                  const SizedBox(width: 15),

                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'admin',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),

                        SizedBox(height: 8),

                        Text(
                          'admin@gmail.com',
                          style: TextStyle(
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
      body: openScreen(selectedMenu),
    );
  }
}