import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

class setting extends StatefulWidget {
  const setting({super.key});

  @override
  State<setting> createState() => settingstate();
}

class settingstate extends State<setting> {
  int selectedtab = 2;

  final TextEditingController appnamecontroller = TextEditingController();
  final TextEditingController contactemailcontroller = TextEditingController();
  final TextEditingController contactphonecontroller = TextEditingController();

  final TextEditingController adminnamecontroller = TextEditingController();
  final TextEditingController adminemailcontroller = TextEditingController();
  final TextEditingController adminrolecontroller = TextEditingController();

  final TextEditingController titlecontroller = TextEditingController();
  final TextEditingController taglinecontroller = TextEditingController();
  final TextEditingController onbrdtitlecontroller = TextEditingController();
  final TextEditingController onbrdsubcontroller = TextEditingController();

  final TextEditingController privacycontroller = TextEditingController();
  final TextEditingController termscontroller = TextEditingController();
  final TextEditingController helpcontroller = TextEditingController();
  final TextEditingController apikeycontroller = TextEditingController();

  bool pushnotifications = true;
  bool emailnotifications = true;
  bool smsalerts = false;
  bool doctorbookingalerts = true;
  bool twowayauth = true;

  XFile? _logoFile;
  final ImagePicker _picker = ImagePicker();

  final List<Map<String, dynamic>> submenus = [
    {'title': 'General Settings', 'index': 0},
    {'title': 'Profile Settings', 'index': 1},
    {'title': 'Onboarding & Splash', 'index': 2},
    {'title': 'Notification Settings', 'index': 3},
    {'title': 'Privacy Policy', 'index': 4},
    {'title': 'Terms & Conditions', 'index': 5},
    {'title': 'Help & Support Content', 'index': 6},
    {'title': 'Security & API Access', 'index': 7},
  ];

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      appnamecontroller.text = prefs.getString('appname') ?? 'DocHealth';
      contactemailcontroller.text = prefs.getString('contactemail') ?? 'admin@dochealth.com';
      contactphonecontroller.text = prefs.getString('contactphone') ?? '+91 9876543210';

      adminnamecontroller.text = prefs.getString('adminname') ?? 'Ansh Hirapara';
      adminemailcontroller.text = prefs.getString('adminemail') ?? 'ansh@gmail.com';
      adminrolecontroller.text = prefs.getString('adminrole') ?? 'Super Administrator';

      titlecontroller.text = prefs.getString('title') ?? 'DocHealth';
      taglinecontroller.text = prefs.getString('tagline') ?? 'Care • Consult • Connect';
      onbrdtitlecontroller.text = prefs.getString('onbrdtitle') ?? 'Your Health, Our Priority.';
      onbrdsubcontroller.text = prefs.getString('onbrdsub') ?? 'A safe and supportive space for every woman.';

      privacycontroller.text = prefs.getString('privacy') ??
          'Privacy Policy and data compliance consider the standard protocols including secure storage of medical records, prescription data encryption, and confidential consultations across all connected health networks.';
      termscontroller.text = prefs.getString('terms') ??
          'Terms & Conditions specify user consent, doctor availability timelines, refund policies for canceled appointments, and service scope across all departments.';
      helpcontroller.text = prefs.getString('help') ??
          'For customer support, reach out to help@dochealth.com or initiate a live chat ticket under Complaints & Support section.';
      apikeycontroller.text = prefs.getString('apikey') ?? 'rzp_live_9a87bcd8234ff1289c0';

      pushnotifications = prefs.getBool('pushnotifications') ?? true;
      emailnotifications = prefs.getBool('emailnotifications') ?? true;
      smsalerts = prefs.getBool('smsalerts') ?? false;
      doctorbookingalerts = prefs.getBool('doctorbookingalerts') ?? true;
      twowayauth = prefs.getBool('twowayauth') ?? true;

      String? logoPath = prefs.getString('logoPath');
      if (logoPath != null && logoPath.isNotEmpty) {
        _logoFile = XFile(logoPath);
      }
    });
  }

  void showmessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.purple,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void discardallchanges() {


    _loadSettings();
    showmessage('Changes discarded and reloaded');
  }

  Future<void> saveallconfigurations() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('appname', appnamecontroller.text);
    await prefs.setString('contactemail', contactemailcontroller.text);
    await prefs.setString('contactphone', contactphonecontroller.text);

    await prefs.setString('adminname', adminnamecontroller.text);
    await prefs.setString('adminemail', adminemailcontroller.text);
    await prefs.setString('adminrole', adminrolecontroller.text);

    await prefs.setString('title', titlecontroller.text);
    await prefs.setString('tagline', taglinecontroller.text);
    await prefs.setString('onbrdtitle', onbrdtitlecontroller.text);
    await prefs.setString('onbrdsub', onbrdsubcontroller.text);

    await prefs.setString('privacy', privacycontroller.text);
    await prefs.setString('terms', termscontroller.text);
    await prefs.setString('help', helpcontroller.text);
    await prefs.setString('apikey', apikeycontroller.text);

    await prefs.setBool('pushnotifications', pushnotifications);
    await prefs.setBool('emailnotifications', emailnotifications);
    await prefs.setBool('smsalerts', smsalerts);
    await prefs.setBool('doctorbookingalerts', doctorbookingalerts);
    await prefs.setBool('twowayauth', twowayauth);

    if (_logoFile != null) {
      await prefs.setString('logoPath', _logoFile!.path);
    } else {
      await prefs.remove('logoPath');
    }

    showmessage('Configurations saved successfully');
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() {
          _logoFile = image;
        });
        showmessage('Logo updated');
      }
    } catch (e) {
      showmessage('Failed to pick image: $e');
    }
  }

  void _removeLogo() {
    setState(() {
      _logoFile = null;
    });
    showmessage('Logo removed');
  }

  Widget inputfield(String label, TextEditingController controller, {int maxlines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black87),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxlines,
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: Colors.grey.shade50,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.purple, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget generalview() {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.purple.shade100),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'General Application Settings',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.purple),
            ),
            const SizedBox(height: 16),
            inputfield('Application Name', appnamecontroller),
            const SizedBox(height: 14),
            inputfield('Support Email Address', contactemailcontroller),
            const SizedBox(height: 14),
            inputfield('Support Contact Number', contactphonecontroller),
          ],
        ),
      ),
    );
  }

  Widget profileview() {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.purple.shade100),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Admin Profile Information',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.purple),
            ),
            const SizedBox(height: 16),
            inputfield('Full Name', adminnamecontroller),
            const SizedBox(height: 14),
            inputfield('Email Address', adminemailcontroller),
            const SizedBox(height: 14),
            inputfield('Role', adminrolecontroller),
          ],
        ),
      ),
    );
  }

  Widget onboardingsplashview() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 4,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Splash Screen Screen', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 12),
                const Text('Logo Upload', style: TextStyle(color: Colors.black54, fontSize: 13)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.purple.shade50.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.purple.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: _logoFile != null
                            ? (kIsWeb
                                ? Image.network(_logoFile!.path, fit: BoxFit.cover)
                                : Image.file(File(_logoFile!.path), fit: BoxFit.cover))
                            : const Icon(Icons.local_hospital_rounded, color: Colors.purple, size: 26),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(titlecontroller.text.isNotEmpty ? titlecontroller.text : 'DocHealth',
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text(_logoFile != null ? 'Custom logo selected' : 'Default logo, 1 image',
                              style: const TextStyle(color: Colors.black45, fontSize: 11)),
                        ],
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                      onPressed: _pickImage,
                      child: const Text('Change Logo', style: TextStyle(fontSize: 12)),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.redAccent,
                        side: const BorderSide(color: Colors.redAccent),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                      onPressed: _removeLogo,
                      child: const Text('Remove', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text('Taglines', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 10),
                inputfield('Title Text', titlecontroller),
                const SizedBox(height: 10),
                inputfield('Tagline', taglinecontroller),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 4,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('On-Boarding Screen', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 12),
                Container(
                  height: 120,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.purple.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.health_and_safety_rounded, color: Colors.purple.shade400, size: 40),
                        const SizedBox(height: 6),
                        const Text('Doctor Preview Banner', style: TextStyle(fontSize: 12, color: Colors.purple)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                inputfield('Title Text', onbrdtitlecontroller),
                const SizedBox(height: 10),
                inputfield('Subtitle Text', onbrdsubcontroller, maxlines: 3),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.purple,
                      side: const BorderSide(color: Colors.purple),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                    onPressed: () => showmessage('New onboarding slide functionality can be added here'),
                    child: const Text('Add Slide'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 4,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Privacy Policy & Terms', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.purple.shade50.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      IconButton(
                        constraints: const BoxConstraints(),
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.format_bold_rounded, size: 18),
                        onPressed: () => showmessage('Rich text formatting would apply here'),
                      ),
                      IconButton(
                        constraints: const BoxConstraints(),
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.format_italic_rounded, size: 18),
                        onPressed: () => showmessage('Rich text formatting would apply here'),
                      ),
                      IconButton(
                        constraints: const BoxConstraints(),
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.format_underlined_rounded, size: 18),
                        onPressed: () => showmessage('Rich text formatting would apply here'),
                      ),
                      IconButton(
                        constraints: const BoxConstraints(),
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.strikethrough_s_rounded, size: 18),
                        onPressed: () => showmessage('Rich text formatting would apply here'),
                      ),
                      IconButton(
                        constraints: const BoxConstraints(),
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.format_list_bulleted_rounded, size: 18),
                        onPressed: () => showmessage('Rich text formatting would apply here'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: privacycontroller,
                  maxLines: 12,
                  style: const TextStyle(fontSize: 12, height: 1.4),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.grey.shade50,
                    contentPadding: const EdgeInsets.all(12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.purple),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget notificationview() {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.purple.shade100),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Notification Preferences',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.purple),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              activeColor: Colors.purple,
              title: const Text('Push Notifications'),
              subtitle: const Text('Enable alerts on mobile device directly'),
              value: pushnotifications,
              onChanged: (val) {
                setState(() {
                  pushnotifications = val;
                });
              },
            ),
            SwitchListTile(
              activeColor: Colors.purple,
              title: const Text('Email Notifications'),
              subtitle: const Text('Send summary emails for new reports'),
              value: emailnotifications,
              onChanged: (val) {
                setState(() {
                  emailnotifications = val;
                });
              },
            ),
            SwitchListTile(
              activeColor: Colors.purple,
              title: const Text('SMS Reminders'),
              subtitle: const Text('Deliver text messages for doctor appointments'),
              value: smsalerts,
              onChanged: (val) {
                setState(() {
                  smsalerts = val;
                });
              },
            ),
            SwitchListTile(
              activeColor: Colors.purple,
              title: const Text('Doctor Booking Alerts'),
              subtitle: const Text('Notify doctors instantly when booked'),
              value: doctorbookingalerts,
              onChanged: (val) {
                setState(() {
                  doctorbookingalerts = val;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget policydocview(String heading, TextEditingController ctrl) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.purple.shade100),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              heading,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.purple),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: ctrl,
              maxLines: 10,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.grey.shade50,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.purple),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget securityview() {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.purple.shade100),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Security & Payment Gateway Credentials',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.purple),
            ),
            const SizedBox(height: 16),
            inputfield('Razorpay API Key', apikeycontroller),
            const SizedBox(height: 16),
            SwitchListTile(
              activeColor: Colors.purple,
              title: const Text('Two-Factor Authentication (2FA)'),
              subtitle: const Text('Require OTP for all administrative logins'),
              value: twowayauth,
              onChanged: (val) {
                setState(() {
                  twowayauth = val;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget rendertabview(int index) {
    switch (index) {
      case 0:
        return generalview();
      case 1:
        return profileview();
      case 2:
        return onboardingsplashview();
      case 3:
        return notificationview();
      case 4:
        return policydocview('Privacy Policy Settings', privacycontroller);
      case 5:
        return policydocview('Terms & Conditions Settings', termscontroller);
      case 6:
        return policydocview('Help & Support Documentation', helpcontroller);
      case 7:
        return securityview();
      default:
        return onboardingsplashview();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7FC),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'App Settings',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const SizedBox(height: 4),
            const Text(
              'Manage system configurations, policies, notifications, and onboarding content.',
              style: TextStyle(fontSize: 13, color: Colors.black54),
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 210,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: submenus.map((item) {
                        final bool isselected = selectedtab == item['index'];
                        return InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () {
                            setState(() {
                              selectedtab = item['index'] as int;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: isselected ? Colors.purple : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item['title'] as String,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: isselected ? FontWeight.w600 : FontWeight.normal,
                                      color: isselected ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: rendertabview(selectedtab),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.black87,
                    side: BorderSide(color: Colors.grey.shade400),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: discardallchanges,
                  child: const Text('Discard Changes'),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: saveallconfigurations,
                  child: const Text('Save Configurations'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
