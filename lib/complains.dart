import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class complainsmodel {
  String id;
  String name;
  String category;
  String phone;
  String email;
  int patients;
  bool isActive;
  String? imagePath;

  complainsmodel({
    required this.id,
    required this.name,
    required this.category,
    required this.phone,
    required this.email,
    this.patients = 0,
    this.isActive = true,
    this.imagePath,
  });
}

class complains extends StatefulWidget {
  const complains({super.key});

  @override
  State<complains> createState() => complainsstate();
}

class complainsstate extends State<complains> {
  List<complainsmodel> complainslist = [];

  List<String> categories = [
    'billing issue',
    'doctor delay',
    'staff behavior',
    'wrong prescription',
    'facility hygiene',
  ];

  String? selectedCategory;
  File? selectedImage;
  final ImagePicker _picker = ImagePicker();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController newCategoryController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  bool isLoggedIn = false;
  final String correctEmail = 'admin@gmail.com';
  final String correctPassword = '123456';

  @override
  void initState() {
    super.initState();
    selectedCategory = categories.first;
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    newCategoryController.dispose();
    super.dispose();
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
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF2E1045), width: 1.5),
      ),
    );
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
              title: const Text('choose from gallery'),
              onTap: () {
                Navigator.pop(ctx);
                pickimage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('take a photo'),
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

  void showaddcategorydialog() {
    newCategoryController.clear();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text(
          'add complaint type',
          style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E1435)),
        ),
        content: TextFormField(
          controller: newCategoryController,
          decoration: buildinputdecoration('enter complaint type'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E1045),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              final newCat = newCategoryController.text.trim().toLowerCase();
              if (newCat.isNotEmpty && !categories.contains(newCat)) {
                setState(() {
                  categories.add(newCat);
                  selectedCategory = newCat;
                });
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('complaint type added!'),
                    backgroundColor: Color(0xFF38104D),
                  ),
                );
              }
            },
            child: const Text('add', style: TextStyle(color: Colors.white)),
          ),
        ],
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
            'admin profile',
            style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E1435)),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('logged in as:', style: TextStyle(color: Colors.grey)),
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
              child: const Text('cancel', style: TextStyle(color: Colors.grey)),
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
                  const SnackBar(content: Text('logged out successfully.')),
                );
              },
              child: const Text('logout', style: TextStyle(color: Colors.white)),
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
            'admin login',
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
                    decoration: buildinputdecoration('email').copyWith(
                      prefixIcon: const Icon(Icons.email_outlined, size: 20),
                      fillColor: Colors.grey.shade100,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: loginPasswordController,
                    readOnly: true,
                    obscureText: true,
                    decoration: buildinputdecoration('password').copyWith(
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
              child: const Text('cancel', style: TextStyle(color: Colors.grey)),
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
                    content: Text('login successful! welcome admin.'),
                    backgroundColor: Color(0xFF38104D),
                  ),
                );
              },
              child: const Text('login', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }
  }

  void addnewcomplains() {
    if (formKey.currentState!.validate()) {
      final newComplains = complainsmodel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: nameController.text.trim(),
        category: selectedCategory ?? 'general',
        phone: phoneController.text.trim(),
        email: emailController.text.trim(),
        patients: 0,
        isActive: true,
        imagePath: selectedImage?.path,
      );

      setState(() {
        complainslist.insert(0, newComplains);
        selectedImage = null;
      });

      nameController.clear();
      phoneController.clear();
      emailController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('complaint successfully added!'),
          backgroundColor: Color(0xFF38104D),
        ),
      );
    }
  }

  void deletecomplains(int index) {
    setState(() {
      complainslist.removeAt(index);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('complaint deleted.')),
    );
  }

  void togglecomplainsstatus(int index) {
    setState(() {
      complainslist[index].isActive = !complainslist[index].isActive;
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
          'dochealth',
          style: TextStyle(
            color: Color(0xFF1E1435),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.grey),
            onPressed: () {},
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
              'complaint management',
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
                      Expanded(flex: 4, child: buildaddcomplainsform()),
                      const SizedBox(width: 24),
                      Expanded(flex: 6, child: buildcomplainslistsection()),
                    ],
                  );
                } else {
                  return Column(
                    children: [
                      buildaddcomplainsform(),
                      const SizedBox(height: 24),
                      buildcomplainslistsection(),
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

  Widget buildaddcomplainsform() {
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
              'add new complaint',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E1435),
              ),
            ),
            const SizedBox(height: 16),
            const Text('name', style: TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 6),
            TextFormField(
              controller: nameController,
              decoration: buildinputdecoration('enter name'),
              validator: (val) =>
              val == null || val.isEmpty ? 'please enter name' : null,
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('complaint type', style: TextStyle(fontWeight: FontWeight.w500)),
                InkWell(
                  onTap: showaddcategorydialog,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 2.0),
                    child: Text(
                      '+ add type',
                      style: TextStyle(
                        color: Color(0xFF2E1045),
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: selectedCategory,
              decoration: buildinputdecoration('select type'),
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
            const Text('phone number', style: TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 6),
            TextFormField(
              controller: phoneController,
              decoration: buildinputdecoration('phone number'),
              validator: (val) =>
              val == null || val.isEmpty ? 'please enter phone number' : null,
            ),
            const SizedBox(height: 14),
            const Text('email id', style: TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 6),
            TextFormField(
              controller: emailController,
              decoration: buildinputdecoration('email id'),
              validator: (val) =>
              val == null || val.isEmpty ? 'please enter email' : null,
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
                    : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_a_photo_outlined,
                        size: 32, color: Colors.purple.shade400),
                    const SizedBox(height: 8),
                    Text(
                      'upload image',
                      style: TextStyle(
                        color: Colors.purple.shade400,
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
              height: 45,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E1045),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: addnewcomplains,
                child: const Text(
                  'add complaint',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildcomplainslistsection() {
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'registered complaints',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E1435),
                ),
              ),
              Text(
                'total: ${complainslist.length}',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          complainslist.isEmpty
              ? const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: Text(
                'no complaints registered yet.',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          )
              : ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: complainslist.length,
            separatorBuilder: (context, index) => const Divider(height: 20),
            itemBuilder: (context, index) {
              final item = complainslist[index];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  radius: 24,
                  backgroundColor: const Color(0xFFF0EBF8),
                  backgroundImage: item.imagePath != null
                      ? FileImage(File(item.imagePath!))
                      : null,
                  child: item.imagePath == null
                      ? const Icon(Icons.person, color: Color(0xFF2E1045))
                      : null,
                ),
                title: Text(
                  item.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '${item.category}\n${item.phone}',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Switch(
                      value: item.isActive,
                      activeColor: const Color(0xFF2E1045),
                      onChanged: (val) => togglecomplainsstatus(index),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      onPressed: () => deletecomplains(index),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}