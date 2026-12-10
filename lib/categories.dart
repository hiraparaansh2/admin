import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:image_picker/image_picker.dart';

class category {
  String? key;
  final String name;
  final String description;
  final String dateadded;
  final String imagebase64;
  final int totaldoctors;
  final String status;

  category({
    this.key,
    required this.name,
    required this.description,
    required this.dateadded,
    required this.imagebase64,
    required this.totaldoctors,
    required this.status,
  });

  factory category.frommap(Map<dynamic, dynamic> map, String key) {
    return category(
      key: key,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      dateadded: map['dateadded'] ?? '',
      imagebase64: map['imagebase64'] ?? '',
      totaldoctors: map['totaldoctors'] ?? 0,
      status: map['status'] ?? 'Active',
    );
  }
}

class categories extends StatefulWidget {
  const categories({super.key});

  @override
  State<categories> createState() => categoriesstate();
}

class categoriesstate extends State<categories> {
  final TextEditingController namecontroller = TextEditingController();
  final TextEditingController desccontroller = TextEditingController();
  final TextEditingController doctorscontroller = TextEditingController();
  final ImagePicker picker = ImagePicker();
  
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref().child('categories');

  String selectedstatus = 'Active';
  Uint8List? selectedimagebytes;
  String? selectedimagebase64;
  int? editingindex;
  bool _isLoading = true;

  List<category> categorylist = [];

  @override
  void initState() {
    super.initState();
    _fetchCategories();
  }

  void _fetchCategories() {
    _dbRef.onValue.listen((event) {
      if (event.snapshot.value != null) {
        final Map<dynamic, dynamic> categoriesMap = event.snapshot.value as Map<dynamic, dynamic>;
        
        List<category> tempList = [];
        categoriesMap.forEach((key, value) {
          tempList.add(category.frommap(value as Map<dynamic, dynamic>, key as String));
        });

        if (mounted) {
          setState(() {
            categorylist = tempList;
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            categorylist = [];
            _isLoading = false;
          });
        }
      }
    }, onError: (error) {
      debugPrint("Error fetching categories: $error");
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    });
  }

  Future<void> pickimage() async {
    try {
      final XFile? pickedfile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 600,
        maxHeight: 600,
        imageQuality: 80,
      );

      if (pickedfile != null) {
        final Uint8List bytes = await pickedfile.readAsBytes();
        setState(() {
          selectedimagebytes = bytes;
          selectedimagebase64 = base64Encode(bytes);
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to pick image: $e')),
      );
    }
  }

  Future<void> saveorupdatecategory() async {
    final String name = namecontroller.text.trim();
    final String desc = desccontroller.text.trim();
    final int doctors = int.tryParse(doctorscontroller.text.trim()) ?? 0;

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter category name')),
      );
      return;
    }

    if (editingindex != null) {
      final oldcat = categorylist[editingindex!];
      if (oldcat.key != null) {
        final updatedData = {
          'name': name,
          'description': desc.isEmpty ? "No description provided." : desc,
          'dateadded': oldcat.dateadded,
          'imagebase64': selectedimagebase64 ?? oldcat.imagebase64,
          'totaldoctors': doctors,
          'status': selectedstatus,
        };

        await _dbRef.child(oldcat.key!).update(updatedData);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Category updated successfully')),
          );
        }
      }
    } else {
      final newData = {
        'name': name,
        'description': desc.isEmpty ? "No description provided." : desc,
        'dateadded': "${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}",
        'imagebase64': selectedimagebase64 ?? '',
        'totaldoctors': doctors,
        'status': selectedstatus,
      };

      await _dbRef.push().set(newData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Category added successfully')),
        );
      }
    }

    resetform();
  }

  void startinlineedit(int index) {
    final item = categorylist[index];
    setState(() {
      editingindex = index;
      namecontroller.text = item.name;
      desccontroller.text = item.description == "No description provided."
          ? ""
          : item.description;
      doctorscontroller.text = item.totaldoctors.toString();
      selectedstatus = item.status;
      if (item.imagebase64.isNotEmpty) {
        selectedimagebase64 = item.imagebase64;
        selectedimagebytes = base64Decode(item.imagebase64);
      } else {
        selectedimagebase64 = null;
        selectedimagebytes = null;
      }
    });
  }

  void resetform() {
    namecontroller.clear();
    desccontroller.clear();
    doctorscontroller.clear();
    setState(() {
      selectedimagebytes = null;
      selectedimagebase64 = null;
      selectedstatus = 'Active';
      editingindex = null;
    });
  }

  Future<void> deletecategory(int index) async {
    final item = categorylist[index];
    if (item.key != null) {
      await _dbRef.child(item.key!).remove();
    }
    if (editingindex == index) {
      resetform();
    }
  }

  @override
  void dispose() {
    namecontroller.dispose();
    desccontroller.dispose();
    doctorscontroller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5FA),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Categories Management',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E1E2C),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 4,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                editingindex != null
                                    ? 'Edit Category'
                                    : 'Add New Category',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2E1A47),
                                ),
                              ),
                              if (editingindex != null)
                                TextButton(
                                  onPressed: resetform,
                                  child: const Text('Cancel',
                                      style: TextStyle(color: Colors.redAccent)),
                                ),
                            ],
                          ),
                          const Divider(height: 30),
                          const Text('Category Name',
                              style: TextStyle(fontWeight: FontWeight.w500)),
                          const SizedBox(height: 8),
                          TextField(
                            controller: namecontroller,
                            decoration: InputDecoration(
                              hintText: 'e.g., Dermatology, Cardiology',
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8)),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text('Total Doctors',
                              style: TextStyle(fontWeight: FontWeight.w500)),
                          const SizedBox(height: 8),
                          TextField(
                            controller: doctorscontroller,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              hintText: 'e.g., 12',
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8)),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text('Status',
                              style: TextStyle(fontWeight: FontWeight.w500)),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            value: selectedstatus,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8)),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                            ),
                            items: const [
                              DropdownMenuItem(
                                  value: 'Active', child: Text('Active')),
                              DropdownMenuItem(
                                  value: 'Inactive', child: Text('Inactive')),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  selectedstatus = val;
                                });
                              }
                            },
                          ),
                          const SizedBox(height: 16),
                          const Text('Description',
                              style: TextStyle(fontWeight: FontWeight.w500)),
                          const SizedBox(height: 8),
                          TextField(
                            controller: desccontroller,
                            maxLines: 3,
                            decoration: InputDecoration(
                              hintText: 'Describe this category...',
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8)),
                              contentPadding: const EdgeInsets.all(12),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text('Image / Icon Upload',
                              style: TextStyle(fontWeight: FontWeight.w500)),
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: pickimage,
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              width: double.infinity,
                              height: 120,
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(8),
                                color: const Color(0xFFFBFBFC),
                              ),
                              child: selectedimagebytes != null
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          Image.memory(
                                            selectedimagebytes!,
                                            fit: BoxFit.cover,
                                          ),
                                          Positioned(
                                            right: 8,
                                            top: 8,
                                            child: InkWell(
                                              onTap: () {
                                                setState(() {
                                                  selectedimagebytes = null;
                                                  selectedimagebase64 = null;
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
                                                  size: 16,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          )
                                        ],
                                      ),
                                    )
                                  : const Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.cloud_upload_outlined,
                                            size: 36, color: Colors.grey),
                                        SizedBox(height: 6),
                                        Text('Upload Category Icon',
                                            style: TextStyle(color: Colors.grey)),
                                      ],
                                    ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: saveorupdatecategory,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2E1A47),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8)),
                              ),
                              child: Text(
                                editingindex != null
                                    ? 'Update Category'
                                    : 'Create Category',
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 16),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    flex: 6,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Category List',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2E1A47)),
                          ),
                          const SizedBox(height: 4),
                          const Text('All Registered Categories',
                              style:
                                  TextStyle(color: Colors.grey, fontSize: 12)),
                          const Divider(height: 30),
                          if (_isLoading)
                            const Center(child: CircularProgressIndicator())
                          else if (categorylist.isEmpty)
                            Container(
                              height: 300,
                              alignment: Alignment.center,
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.category_outlined,
                                      size: 60, color: Colors.grey),
                                  SizedBox(height: 12),
                                  Text(
                                    'No categories added yet.',
                                    style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey,
                                        fontWeight: FontWeight.w500),
                                  ),
                                  Text(
                                    'Add categories from the left panel.',
                                    style: TextStyle(
                                        fontSize: 12, color: Colors.grey),
                                  ),
                                ],
                              ),
                            )
                          else
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: categorylist.length,
                              separatorBuilder: (context, index) =>
                                  const Divider(),
                              itemBuilder: (context, index) {
                                final item = categorylist[index];
                                final bool isactive = item.status == 'Active';
                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8.0),
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 24,
                                        backgroundColor:
                                            const Color(0xFFF5F5FA),
                                        backgroundImage: item
                                                .imagebase64.isNotEmpty
                                            ? MemoryImage(
                                                base64Decode(item.imagebase64))
                                            : null,
                                        child: item.imagebase64.isEmpty
                                            ? const Icon(
                                                Icons.category_outlined,
                                                color: Color(0xFF2E1A47),
                                                size: 24,
                                              )
                                            : null,
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.name,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 15),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              item.description,
                                              style: const TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 12),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 4),
                                            Row(
                                              children: [
                                                const Icon(
                                                    Icons.medical_services_outlined,
                                                    size: 14,
                                                    color: Color(0xFF6C63FF)),
                                                const SizedBox(width: 4),
                                                Text(
                                                  '${item.totaldoctors} Doctors',
                                                  style: const TextStyle(
                                                      fontSize: 12,
                                                      color: Color(0xFF6C63FF),
                                                      fontWeight:
                                                          FontWeight.w500),
                                                ),
                                                const SizedBox(width: 12),
                                                Text(
                                                  'Added: ${item.dateadded}',
                                                  style: const TextStyle(
                                                      fontSize: 11,
                                                      color: Colors.grey),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: isactive
                                              ? Colors.green.shade50
                                              : Colors.red.shade50,
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          item.status,
                                          style: TextStyle(
                                              color: isactive
                                                  ? Colors.green.shade700
                                                  : Colors.red.shade700,
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      IconButton(
                                        icon: const Icon(Icons.edit_outlined,
                                            color: Color(0xFF6C63FF), size: 20),
                                        onPressed: () => startinlineedit(index),
                                        tooltip: 'Edit',
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline,
                                            color: Colors.redAccent, size: 20),
                                        onPressed: () => deletecategory(index),
                                        tooltip: 'Delete',
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
