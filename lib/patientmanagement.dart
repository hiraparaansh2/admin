import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class patientrecord {
  Uint8List? imagebytes;
  String name;
  String age;
  String gender;
  String phone;
  String email;
  String address;
  String notes;
  String lastvisit;
  String status;

  patientrecord({
    this.imagebytes,
    required this.name,
    required this.age,
    required this.gender,
    required this.phone,
    required this.email,
    required this.address,
    required this.notes,
    required this.lastvisit,
    required this.status,
  });
}

class patientmanagement extends StatefulWidget {
  const patientmanagement({super.key});

  @override
  State<patientmanagement> createState() => patientmanagementstate();
}

class patientmanagementstate extends State<patientmanagement> {
  final namecontroller = TextEditingController();
  final agecontroller = TextEditingController();
  final phonecontroller = TextEditingController();
  final emailcontroller = TextEditingController();
  final addresscontroller = TextEditingController();
  final notescontroller = TextEditingController();
  final searchcontroller = TextEditingController();

  String? selectedgender = 'Female';
  Uint8List? selectedimagebytes;
  final picker = ImagePicker();

  patientrecord? storedpatient;

  @override
  void initState() {
    super.initState();
    loaddata();
  }

  Future<void> loaddata() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('patient_name');

    if (name != null && name.isNotEmpty) {
      final base64image = prefs.getString('patient_image');
      Uint8List? imagebytes;
      if (base64image != null && base64image.isNotEmpty) {
        imagebytes = base64Decode(base64image);
      }

      setState(() {
        storedpatient = patientrecord(
          imagebytes: imagebytes,
          name: name,
          age: prefs.getString('patient_age') ?? '',
          gender: prefs.getString('patient_gender') ?? 'Female',
          phone: prefs.getString('patient_phone') ?? '',
          email: prefs.getString('patient_email') ?? '',
          address: prefs.getString('patient_address') ?? '',
          notes: prefs.getString('patient_notes') ?? '',
          lastvisit: prefs.getString('patient_lastvisit') ?? 'Today',
          status: prefs.getString('patient_status') ?? 'Active',
        );
      });
    }
  }

  Future<void> pickimage() async {
    final pickedfile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (pickedfile != null) {
      final bytes = await pickedfile.readAsBytes();
      setState(() {
        selectedimagebytes = bytes;
      });
    }
  }

  Future<void> savepatient() async {
    if (namecontroller.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter patient name')),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();

    final name = namecontroller.text.trim();
    final age = agecontroller.text.trim().isEmpty ? '20' : agecontroller.text.trim();
    final gender = selectedgender ?? 'Female';
    final phone = phonecontroller.text.trim().isEmpty ? '-' : phonecontroller.text.trim();
    final email = emailcontroller.text.trim();
    final address = addresscontroller.text.trim();
    final notes = notescontroller.text.trim();
    const lastvisit = 'Today';
    const status = 'Active';

    await prefs.setString('patient_name', name);
    await prefs.setString('patient_age', age);
    await prefs.setString('patient_gender', gender);
    await prefs.setString('patient_phone', phone);
    await prefs.setString('patient_email', email);
    await prefs.setString('patient_address', address);
    await prefs.setString('patient_notes', notes);
    await prefs.setString('patient_lastvisit', lastvisit);
    await prefs.setString('patient_status', status);

    if (selectedimagebytes != null) {
      final base64image = base64Encode(selectedimagebytes!);
      await prefs.setString('patient_image', base64image);
    } else {
      await prefs.remove('patient_image');
    }

    setState(() {
      storedpatient = patientrecord(
        imagebytes: selectedimagebytes,
        name: name,
        age: age,
        gender: gender,
        phone: phone,
        email: email,
        address: address,
        notes: notes,
        lastvisit: lastvisit,
        status: status,
      );

      namecontroller.clear();
      agecontroller.clear();
      phonecontroller.clear();
      emailcontroller.clear();
      addresscontroller.clear();
      notescontroller.clear();
      selectedimagebytes = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Patient details saved permanently!')),
    );
  }

  Future<void> clearpatient() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('patient_name');
    await prefs.remove('patient_age');
    await prefs.remove('patient_gender');
    await prefs.remove('patient_phone');
    await prefs.remove('patient_email');
    await prefs.remove('patient_address');
    await prefs.remove('patient_notes');
    await prefs.remove('patient_lastvisit');
    await prefs.remove('patient_status');
    await prefs.remove('patient_image');

    setState(() {
      storedpatient = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Patient details deleted!')),
    );
  }

  @override
  void dispose() {
    namecontroller.dispose();
    agecontroller.dispose();
    phonecontroller.dispose();
    emailcontroller.dispose();
    addresscontroller.dispose();
    notescontroller.dispose();
    searchcontroller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildheader(),
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildformpanel(),
                const SizedBox(width: 24),
                buildtablepanel(),
                const SizedBox(width: 40),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildheader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                const Icon(Icons.search, color: Color(0xFF9CA3AF), size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: searchcontroller,
                    decoration: const InputDecoration(
                      hintText: 'Search anything...',
                      hintStyle: TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          const Icon(Icons.notifications_none_outlined, color: Color(0xFF6B7280)),
          const SizedBox(width: 16),
          const Text(
            'Admin',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildformpanel() {
    return Container(
      width: 380,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Add New Patient',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 16),
          buildlabel('Patient Name'),
          buildinputfield(namecontroller, 'e.g., Priya Patel'),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                flex: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildlabel('Age'),
                    buildinputfield(agecontroller, 'Age', keyboard: TextInputType.number),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildlabel('Gender'),
                    Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9FAFB),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedgender,
                          isExpanded: true,
                          items: ['Female', 'Male', 'Other'].map((g) {
                            return DropdownMenuItem(
                              value: g,
                              child: Text(g, style: const TextStyle(fontSize: 14)),
                            );
                          }).toList(),
                          onChanged: (val) {
                            setState(() {
                              selectedgender = val;
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildlabel('Phone Number'),
                    buildinputfield(phonecontroller, 'Phone Number', keyboard: TextInputType.phone),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildlabel('Email ID'),
                    buildinputfield(emailcontroller, 'Email ID'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          buildlabel('Address'),
          buildinputfield(addresscontroller, 'Home Address'),
          const SizedBox(height: 14),
          buildlabel('Medical History / Notes'),
          buildinputfield(notescontroller, 'e.g., Diabetes, Hypertension'),
          const SizedBox(height: 14),
          buildlabel('Upload Profile Image'),
          InkWell(
            onTap: pickimage,
            child: Container(
              height: 80,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: selectedimagebytes != null
                  ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.memory(selectedimagebytes!, fit: BoxFit.cover),
              )
                  : const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.cloud_upload_outlined, color: Color(0xFF6B7280), size: 24),
                  SizedBox(height: 4),
                  Text(
                    'Click to upload or Drag & Drop',
                    style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF111827),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: savepatient,
              child: const Text('Add Patient', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildtablepanel() {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Patient List',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF111827)),
            ),
            const SizedBox(height: 4),
            const Text(
              'Active patients from based on the wireframes',
              style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  SizedBox(width: 50, child: Text('PHOTO', style: headertextstyle)),
                  Expanded(flex: 3, child: Text('NAME', style: headertextstyle)),
                  Expanded(flex: 2, child: Text('AGE/GENDER', style: headertextstyle)),
                  Expanded(flex: 3, child: Text('PHONE', style: headertextstyle)),
                  Expanded(flex: 2, child: Text('LAST VISIT', style: headertextstyle)),
                  Expanded(flex: 2, child: Text('STATUS', style: headertextstyle)),
                  SizedBox(width: 60, child: Text('ACTIONS', style: headertextstyle)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (storedpatient == null)
              Container(
                height: 300,
                alignment: Alignment.center,
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.folder_open_outlined, size: 48, color: Color(0xFFD1D5DB)),
                    SizedBox(height: 10),
                    Text(
                      'No patients added yet',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF9CA3AF)),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Fill out the form on the left to add patient records',
                      style: TextStyle(fontSize: 12, color: Color(0xFFD1D5DB)),
                    ),
                  ],
                ),
              )
            else
              buildtablerow(storedpatient!, clearpatient),
          ],
        ),
      ),
    );
  }

  Widget buildtablerow(patientrecord record, VoidCallback ondelete) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      child: Row(
        children: [
          SizedBox(
            width: 50,
            child: record.imagebytes != null
                ? ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.memory(record.imagebytes!, width: 36, height: 36, fit: BoxFit.cover),
            )
                : Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(Icons.person, color: Color(0xFF9CA3AF), size: 20),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              record.name,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1F2937)),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${record.age} / ${record.gender}',
              style: const TextStyle(fontSize: 13, color: Color(0xFF4B5563)),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              record.phone,
              style: const TextStyle(fontSize: 13, color: Color(0xFF4B5563)),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              record.lastvisit,
              style: const TextStyle(fontSize: 13, color: Color(0xFF4B5563)),
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: record.status == 'Active' ? const Color(0xFFDEF7EC) : const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  record.status,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: record.status == 'Active' ? const Color(0xFF03543F) : const Color(0xFF6B7280),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 60,
            child: IconButton(
              icon: const Icon(Icons.delete_outline, size: 20, color: Color(0xFFEF4444)),
              onPressed: ondelete,
              splashRadius: 18,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildlabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF374151)),
      ),
    );
  }

  Widget buildinputfield(TextEditingController controller, String hint, {TextInputType keyboard = TextInputType.text}) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboard,
        style: const TextStyle(fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
          border: InputBorder.none,
          isDense: true,
        ),
      ),
    );
  }
}

const headertextstyle = TextStyle(
  fontSize: 11,
  fontWeight: FontWeight.w700,
  color: Color(0xFF6B7280),
  letterSpacing: 0.5,
);