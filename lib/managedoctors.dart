import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class managedoctors extends StatefulWidget {
  const managedoctors({super.key});

  @override
  State<managedoctors> createState() => managedoctorsstate();
}

class managedoctorsstate extends State<managedoctors> {
  final TextEditingController namecontroller = TextEditingController();
  final TextEditingController specialtycontroller = TextEditingController();
  final TextEditingController phonecontroller = TextEditingController();
  final TextEditingController emailcontroller = TextEditingController();
  final TextEditingController experiencecontroller = TextEditingController();
  final TextEditingController imageurlcontroller = TextEditingController();
  final TextEditingController searchcontroller = TextEditingController();

  List<String> categories = [];
  String? selectedcategory;
  String? editingdoctorid;
  int currentpage = 1;
  final int itemsperpage = 4;

  List<Map<String, dynamic>> doctors = [];
  bool isloading = true;

  @override
  void initState() {
    super.initState();
    initdata();
  }

  Future<void> initdata() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final savedcategories = prefs.getString('saved_categories');
      if (savedcategories != null) {
        final List decodedcats = jsonDecode(savedcategories);
        categories = decodedcats.map((e) => e.toString()).toList();
      } else {
        categories = [
          'Gynecology',
          'Dermatologist',
          'Nutritionist',
          'General Physician',
          'Psychologist',
          'Cardiologist',
          'Pediatrician',
        ];
        await prefs.setString('saved_categories', jsonEncode(categories));
      }

      selectedcategory = categories.isNotEmpty ? categories.first : null;

      final saveddocs = prefs.getString('saved_doctors');
      if (saveddocs != null) {
        final List decodeddocs = jsonDecode(saveddocs);
        doctors = decodeddocs.map((e) => Map<String, dynamic>.from(e)).toList();
      } else {
        doctors = [];
        await prefs.setString('saved_doctors', jsonEncode(doctors));
      }
    } catch (_) {
      categories = ['General Physician'];
      selectedcategory = 'General Physician';
      doctors = [];
    } finally {
      if (mounted) {
        setState(() {
          isloading = false;
        });
      }
    }
  }

  Future<void> savedata() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('saved_doctors', jsonEncode(doctors));
  }

  void resetform() {
    namecontroller.clear();
    specialtycontroller.clear();
    phonecontroller.clear();
    emailcontroller.clear();
    experiencecontroller.clear();
    imageurlcontroller.clear();
    setState(() {
      selectedcategory = categories.isNotEmpty ? categories.first : null;
      editingdoctorid = null;
    });
  }

  void savedoctor() {
    if (namecontroller.text.trim().isEmpty || selectedcategory == null) return;

    final photo = imageurlcontroller.text.trim();

    if (editingdoctorid != null) {
      final index = doctors.indexWhere((d) => d['id'] == editingdoctorid);
      if (index != -1) {
        doctors[index]['name'] = namecontroller.text.trim();
        doctors[index]['category'] = selectedcategory!;
        doctors[index]['specialty'] = specialtycontroller.text.trim().isEmpty
            ? selectedcategory!
            : specialtycontroller.text.trim();
        doctors[index]['phone'] = phonecontroller.text.trim();
        doctors[index]['email'] = emailcontroller.text.trim();
        doctors[index]['experience'] = experiencecontroller.text.trim().isEmpty
            ? '1 Year'
            : experiencecontroller.text.trim();
        doctors[index]['photo'] = photo;
      }
    } else {
      final newdoctor = {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'name': namecontroller.text.trim(),
        'category': selectedcategory!,
        'specialty': specialtycontroller.text.trim().isEmpty
            ? selectedcategory!
            : specialtycontroller.text.trim(),
        'phone': phonecontroller.text.trim(),
        'email': emailcontroller.text.trim(),
        'experience': experiencecontroller.text.trim().isEmpty
            ? '1 Year'
            : experiencecontroller.text.trim(),
        'patients': '0',
        'status': 'Active',
        'photo': photo,
      };
      doctors.insert(0, newdoctor);
    }

    savedata();
    resetform();
  }

  void editdoctor(Map<String, dynamic> doc) {
    setState(() {
      editingdoctorid = doc['id'];
      namecontroller.text = doc['name'] ?? '';
      selectedcategory = categories.contains(doc['category'])
          ? doc['category']
          : (categories.isNotEmpty ? categories.first : null);
      specialtycontroller.text = doc['specialty'] ?? '';
      phonecontroller.text = doc['phone'] ?? '';
      emailcontroller.text = doc['email'] ?? '';
      experiencecontroller.text = doc['experience'] ?? '';
      imageurlcontroller.text = doc['photo'] ?? '';
    });
  }

  void deletedoctor(String id) {
    setState(() {
      doctors.removeWhere((d) => d['id'] == id);
      if (editingdoctorid == id) {
        resetform();
      }
    });
    savedata();
  }

  void togglestatus(String id) {
    setState(() {
      final index = doctors.indexWhere((d) => d['id'] == id);
      if (index != -1) {
        doctors[index]['status'] =
        doctors[index]['status'] == 'Active' ? 'Inactive' : 'Active';
      }
    });
    savedata();
  }

  List<Map<String, dynamic>> getfiltereddoctors() {
    final query = searchcontroller.text.toLowerCase().trim();
    if (query.isEmpty) return doctors;
    return doctors.where((d) {
      final name = (d['name'] ?? '').toString().toLowerCase();
      final cat = (d['category'] ?? '').toString().toLowerCase();
      final spec = (d['specialty'] ?? '').toString().toLowerCase();
      return name.contains(query) || cat.contains(query) || spec.contains(query);
    }).toList();
  }

  Widget buildnetworkavatar(String? url, {double radius = 16}) {
    if (url == null || url.trim().isEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: const Color(0xFFF1F5F9),
        child: Icon(Icons.person, size: radius * 1.2, color: const Color(0xFF64748B)),
      );
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFFF1F5F9),
      child: ClipOval(
        child: Image.network(
          url.trim(),
          width: radius * 2,
          height: radius * 2,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Icon(Icons.person, size: radius * 1.2, color: const Color(0xFF64748B));
          },
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return const Center(
              child: SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isloading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF8FAFC),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final filtered = getfiltereddoctors();
    final totalpages = (filtered.length / itemsperpage).ceil().clamp(1, 999);
    final startindex = (currentpage - 1) * itemsperpage;
    final endindex = (startindex + itemsperpage).clamp(0, filtered.length);
    final pageddoctors = startindex < filtered.length
        ? filtered.sublist(startindex, endindex)
        : <Map<String, dynamic>>[];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bool iswide = constraints.maxWidth >= 900;
            final double hpadding = constraints.maxWidth > 1200
                ? 32.0
                : (constraints.maxWidth > 600 ? 20.0 : 14.0);

            return Column(
              children: [
                buildtopbar(hpadding),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: hpadding, vertical: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        buildbreadcrumbs(),
                        const SizedBox(height: 20),
                        if (iswide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 360,
                                child: buildformcard(),
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                child: buildlistcard(filtered, pageddoctors, totalpages),
                              ),
                            ],
                          )
                        else ...[
                          buildformcard(),
                          const SizedBox(height: 20),
                          buildlistcard(filtered, pageddoctors, totalpages),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget buildtopbar(double padding) {
    return Container(
      height: 64,
      padding: EdgeInsets.symmetric(horizontal: padding),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 320),
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const TextField(
                decoration: InputDecoration(
                  hintText: 'Search anything...',
                  hintStyle: TextStyle(fontSize: 13, color: Colors.grey),
                  prefixIcon: Icon(Icons.search, size: 18, color: Colors.grey),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildbreadcrumbs() {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 8,
      children: const [
        Text(
          'Doctor Management',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E293B),
          ),
        ),
      ],
    );
  }

  Widget buildformcard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            editingdoctorid != null ? 'Edit Doctor' : 'Add New Doctor',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 16),
          buildinputfield('Doctor Name', namecontroller, 'e.g., Dr. Neha Sharma'),
          const SizedBox(height: 12),
          const Text(
            'Category',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF374151)),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFCBD5E1)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: selectedcategory,
                items: categories
                    .map((cat) => DropdownMenuItem(
                  value: cat,
                  child: Text(cat),
                ))
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      selectedcategory = val;
                    });
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          buildinputfield('Specialty Details', specialtycontroller, 'Enter Doctor Specialty'),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, fieldConstraints) {
              if (fieldConstraints.maxWidth > 280) {
                return Row(
                  children: [
                    Expanded(child: buildinputfield('Phone Number', phonecontroller, 'Phone Number')),
                    const SizedBox(width: 10),
                    Expanded(child: buildinputfield('Email ID', emailcontroller, 'Email ID')),
                  ],
                );
              } else {
                return Column(
                  children: [
                    buildinputfield('Phone Number', phonecontroller, 'Phone Number'),
                    const SizedBox(height: 12),
                    buildinputfield('Email ID', emailcontroller, 'Email ID'),
                  ],
                );
              }
            },
          ),
          const SizedBox(height: 12),
          buildinputfield('Experience (Years)', experiencecontroller, 'e.g., 8 Years'),
          const SizedBox(height: 12),
          buildinputfield('Network Image URL', imageurlcontroller, 'https://example.com/photo.jpg'),
          const SizedBox(height: 10),
          Center(
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: imageurlcontroller,
              builder: (context, val, child) {
                return buildnetworkavatar(val.text, radius: 24);
              },
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 40,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E293B),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              ),
              onPressed: savedoctor,
              child: Text(
                editingdoctorid != null ? 'Update Doctor' : 'Add Doctor',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          if (editingdoctorid != null) ...[
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              height: 34,
              child: OutlinedButton(
                onPressed: resetform,
                child: const Text('Cancel Edit', style: TextStyle(color: Colors.grey)),
              ),
            ),
          ]
        ],
      ),
    );
  }
  Widget buildinputfield(String label, TextEditingController ctrl, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF374151)),
        ),
        const SizedBox(height: 6),
        Container(
          height: 38,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFFCBD5E1)),
          ),
          child: TextField(
            controller: ctrl,
            style: const TextStyle(fontSize: 13),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildlistcard(
      List<Map<String, dynamic>> filtered, List<Map<String, dynamic>> paged, int totalpages) {
    final startindex = (currentpage - 1) * itemsperpage;
    final endindex = (startindex + itemsperpage).clamp(0, filtered.length);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 10,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Doctor List',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  Text(
                    'Showing ${filtered.length} registered doctors',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                ],
              ),
              Container(
                width: 220,
                height: 34,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFCBD5E1)),
                ),
                child: TextField(
                  controller: searchcontroller,
                  onChanged: (v) {
                    setState(() {
                      currentpage = 1;
                    });
                  },
                  decoration: const InputDecoration(
                    hintText: 'Search Doctors...',
                    hintStyle: TextStyle(fontSize: 12, color: Colors.grey),
                    prefixIcon: Icon(Icons.search, size: 16, color: Colors.grey),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: 700,
              child: Table(
                columnWidths: const {
                  0: FixedColumnWidth(50),
                  1: FlexColumnWidth(2),
                  2: FlexColumnWidth(2),
                  3: FlexColumnWidth(1.4),
                  4: FlexColumnWidth(1),
                  5: FlexColumnWidth(1.2),
                  6: FixedColumnWidth(80),
                },
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                children: [
                  TableRow(
                    decoration: const BoxDecoration(
                      border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
                    ),
                    children: const [
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'PHOTO',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey),
                        ),
                      ),
                      Text('NAME', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                      Text('CATEGORY/SPECIALTY', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                      Text('EXPERIENCE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                      Text('PATIENTS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                      Text('STATUS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                      Text('ACTIONS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                    ],
                  ),
                  if (paged.isEmpty)
                    const TableRow(
                      children: [
                        SizedBox(height: 40),
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Text('No doctors added yet', style: TextStyle(fontSize: 12, color: Colors.grey)),
                        ),
                        SizedBox(),
                        SizedBox(),
                        SizedBox(),
                        SizedBox(),
                        SizedBox(),
                      ],
                    )
                  else
                    ...paged.map((doc) => TableRow(
                      decoration: const BoxDecoration(
                        border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: buildnetworkavatar(doc['photo'], radius: 16),
                        ),
                        Text(
                          doc['name'] ?? '',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                        Text(
                          '${doc['category']}',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
                        ),
                        Text(
                          doc['experience'] ?? '',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
                        ),
                        Text(
                          doc['patients'] ?? '0',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
                        ),
                        InkWell(
                          onTap: () => togglestatus(doc['id']),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: doc['status'] == 'Active' ? const Color(0xFFDCFCE7) : const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              doc['status'] ?? '',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: doc['status'] == 'Active' ? const Color(0xFF15803D) : const Color(0xFF64748B),
                              ),
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, size: 16, color: Color(0xFF475569)),
                              onPressed: () => editdoctor(doc),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, size: 16, color: Color(0xFFE11D48)),
                              onPressed: () => deletedoctor(doc['id']),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                      ],
                    )),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Text(
                'Showing ${filtered.isEmpty ? 0 : startindex + 1}-$endindex of ${filtered.length} doctors',
                style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left, size: 18),
                    onPressed: currentpage > 1
                        ? () {
                      setState(() {
                        currentpage--;
                      });
                    }
                        : null,
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right, size: 18),
                    onPressed: currentpage < totalpages
                        ? () {
                      setState(() {
                        currentpage++;
                      });
                    }
                        : null,
                  ),
                ],
              ),
            ],
          )
        ],
      ),
    );
  }
}