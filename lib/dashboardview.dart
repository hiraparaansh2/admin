import 'dart:io';
import 'package:admin/notification.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class doctormodel {
  String name;
  String category;
  String phone;
  String email;
  String experience;
  int patients;
  bool isActive;
  String? imagePath;

  doctormodel({
    required this.name,
    required this.category,
    required this.phone,
    required this.email,
    required this.experience,
    this.patients = 0,
    this.isActive = true,
    this.imagePath,
  });

  factory doctormodel.fromMap(Map<String, dynamic> map) {
    return doctormodel(
      name: map['name'] ?? '',
      category: map['category'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      experience: map['experience'] ?? '',
      patients: map['patients'] ?? 0,
      isActive: map['isActive'] ?? true,
      imagePath: map['imagePath'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'phone': phone,
      'email': email,
      'experience': experience,
      'patients': patients,
      'isActive': isActive,
      'imagePath': imagePath,
    };
  }
}

class dashboardview extends StatefulWidget {
  const dashboardview({super.key});

  @override
  State<dashboardview> createState() => dashboardviewstate();
}

class dashboardviewstate extends State<dashboardview> {
  List<doctormodel> doctorList = [];

  final List<String> categories = [
    'Gynecology',
    'Dermatologist',
    'Nutritionist',
    'General Physician',
    'Psychologist',
  ];

  String? selectedCategory;
  File? selectedImage;
  final ImagePicker _picker = ImagePicker();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController expController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  bool isLoggedIn = false;
  final String correctEmail = 'admin@gmail.com';
  final String correctPassword = '123456';

  @override
  void initstate() {
    super.initState();
    selectedCategory = categories.first;
  }

  @override
  void initState() {
    initstate();
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    expController.dispose();
    super.dispose();
  }

  Future<void> pickimage(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(
      source: source,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      setState(() {
        selectedImage = File(pickedFile.path);
      });
    }
  }

  void showimagesourcedialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(ctx);
                pickimage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take a Photo'),
              onTap: () {
                Navigator.pop(ctx);
                pickimage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  void showauthdialog() {
    if (isLoggedIn) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: const Text(
            'Admin Profile',
            style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E1435)),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Logged in as:', style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 4),
              Text(
                correctEmail,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {
                setState(() {
                  isLoggedIn = false;
                });
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Logged out successfully.')),
                );
              },
              child: const Text('Logout', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    } else {
      final TextEditingController loginEmailController =
      TextEditingController(text: correctEmail);
      final TextEditingController loginPasswordController =
      TextEditingController(text: correctPassword);
      final GlobalKey<FormState> loginFormKey = GlobalKey<FormState>();

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: const Text(
            'Admin Login',
            style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E1435)),
          ),
          content: SizedBox(
            width: 320,
            child: Form(
              key: loginFormKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: loginEmailController,
                    readOnly: true,
                    decoration: buildinputdecoration('Email').copyWith(
                      prefixIcon: const Icon(Icons.email_outlined, size: 20),
                      fillColor: Colors.grey.shade100,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: loginPasswordController,
                    readOnly: true,
                    obscureText: true,
                    decoration: buildinputdecoration('Password').copyWith(
                      prefixIcon: const Icon(Icons.lock_outline, size: 20),
                      fillColor: Colors.grey.shade100,
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E1045),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {
                setState(() {
                  isLoggedIn = true;
                });
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Login successful! Welcome Admin.'),
                    backgroundColor: Color(0xFF38104D),
                  ),
                );
              },
              child: const Text('Login', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }
  }

  void addnewdoctor() {
    if (formKey.currentState!.validate()) {
      Map<String, dynamic> doctorData = {
        'name': nameController.text.trim(),
        'category': selectedCategory ?? 'General',
        'phone': phoneController.text.trim(),
        'email': emailController.text.trim(),
        'experience': expController.text.trim(),
        'patients': 0,
        'isActive': true,
        'imagePath': selectedImage?.path,
      };

      setState(() {
        doctorList.add(doctormodel.fromMap(doctorData));
        selectedImage = null;
      });

      nameController.clear();
      phoneController.clear();
      emailController.clear();
      expController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Doctor successfully added!'),
          backgroundColor: Color(0xFF38104D),
        ),
      );
    }
  }

  void deletedoctor(int index) {
    setState(() {
      doctorList.removeAt(index);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Doctor deleted.')),
    );
  }

  void toggledoctorstatus(int index) {
    setState(() {
      doctorList[index].isActive = !doctorList[index].isActive;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: const Icon(Icons.medication_outlined, size: 30),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1E1435)),
        title: const Text(
          'DocHealth',
          style: TextStyle(
            color: Color(0xFF1E1435),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.grey),
            onPressed: () {
             Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>notification()));
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: InkWell(
              onTap: showauthdialog,
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: isLoggedIn ? const Color(0xFF2E1045) : Colors.grey.shade400,
                    child: const Icon(Icons.person, color: Colors.white, size: 22),
                  ),
                  if (isLoggedIn)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: Colors.greenAccent.shade400,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Doctor Management',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E1435),
              ),
            ),
            const SizedBox(height: 20),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 850) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 4, child: buildadddoctorform()),
                      const SizedBox(width: 24),
                      Expanded(flex: 6, child: builddoctorlistsection()),
                    ],
                  );
                } else {
                  return Column(
                    children: [
                      buildadddoctorform(),
                      const SizedBox(height: 24),
                      builddoctorlistsection(),
                    ],
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget buildadddoctorform() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F8FD),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add New Doctor',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E1435),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Doctor Name', style: TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 6),
            TextFormField(
              controller: nameController,
              decoration: buildinputdecoration('Doctor name'),
              validator: (val) =>
              val == null || val.isEmpty ? 'Please enter doctor name' : null,
            ),
            const SizedBox(height: 14),
            const Text('Category', style: TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: selectedCategory,
              decoration: buildinputdecoration(''),
              items: categories.map((cat) {
                return DropdownMenuItem(value: cat, child: Text(cat));
              }).toList(),
              onChanged: (val) {
                setState(() {
                  selectedCategory = val;
                });
              },
            ),
            const SizedBox(height: 14),
            const Text('Phone Number', style: TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 6),
            TextFormField(
              controller: phoneController,
              decoration: buildinputdecoration('Phone Number'),
              validator: (val) =>
              val == null || val.isEmpty ? 'Please enter phone number' : null,
            ),
            const SizedBox(height: 14),
            const Text('Email ID', style: TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 6),
            TextFormField(
              controller: emailController,
              decoration: buildinputdecoration('Email ID'),
              validator: (val) =>
              val == null || val.isEmpty ? 'Please enter email' : null,
            ),
            const SizedBox(height: 14),
            const Text('Experience', style: TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 6),
            TextFormField(
              controller: expController,
              decoration: buildinputdecoration('Years'),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: showimagesourcedialog,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: double.infinity,
                height: 140,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.purple.shade200,
                    style: BorderStyle.solid,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
                child: selectedImage != null
                    ? Stack(
                  alignment: Alignment.center,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(7),
                      child: Image.file(
                        selectedImage!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            selectedImage = null;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                  ],
                )
                    : const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.cloud_upload_outlined,
                      color: Colors.purple,
                      size: 36,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Click to Upload Image',
                      style: TextStyle(
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E1045),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: addnewdoctor,
                child: const Text(
                  'Add Doctor',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget builddoctorlistsection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Doctor List',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E1435),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Active medical personnel list',
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(height: 20),
          doctorList.isEmpty
              ? Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 60),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.person_off_outlined, size: 60, color: Colors.grey),
                SizedBox(height: 12),
                Text(
                  'No Doctors Available',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Submit the form to add a doctor to the list.',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          )
              : ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: doctorList.length,
            separatorBuilder: (context, index) => const Divider(height: 24),
            itemBuilder: (context, index) {
              final doctor = doctorList[index];
              return Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.purple.shade50,
                    backgroundImage: doctor.imagePath != null
                        ? FileImage(File(doctor.imagePath!))
                        : null,
                    child: doctor.imagePath == null
                        ? const Icon(Icons.person, color: Color(0xFF38104D))
                        : null,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          doctor.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        Text(
                          doctor.category,
                          style: const TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () => toggledoctorstatus(index),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: doctor.isActive ? Colors.green.shade50 : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        doctor.isActive ? 'Active' : 'Inactive',
                        style: TextStyle(
                          color: doctor.isActive ? Colors.green : Colors.grey,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => deletedoctor(index),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  InputDecoration buildinputdecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
    );
  }
}