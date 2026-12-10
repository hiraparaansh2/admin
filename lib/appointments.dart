import 'package:flutter/material.dart';

class appointmentmodel {
  String id;
  String patientname;
  String doctorname;
  String date;
  String time;
  String fee;
  String status;
  String consultationtype;
  String reason;
  String patientimage;
  String doctorimage;

  appointmentmodel({
    required this.id,
    required this.patientname,
    required this.doctorname,
    required this.date,
    required this.time,
    required this.fee,
    required this.status,
    required this.consultationtype,
    required this.reason,
    required this.patientimage,
    required this.doctorimage,
  });
}

class appointments extends StatefulWidget {
  const appointments({super.key});

  @override
  State<appointments> createState() => appointmentsstate();
}

class appointmentsstate extends State<appointments> {
  List<appointmentmodel>? appointmentlist;

  final TextEditingController patientcontroller = TextEditingController();
  final TextEditingController doctorcontroller = TextEditingController();
  final TextEditingController patientimagecontroller = TextEditingController();
  final TextEditingController doctorimagecontroller = TextEditingController();
  final TextEditingController feecontroller = TextEditingController(text: '500');
  final TextEditingController datecontroller = TextEditingController();
  final TextEditingController timecontroller = TextEditingController();
  final TextEditingController reasoncontroller = TextEditingController();
  final TextEditingController searchcontroller = TextEditingController();

  String consultationtype = 'In-person';
  String selectedstatus = 'Confirmed';
  int activetab = 0;
  appointmentmodel? editingitem;

  final List<String> consultationtypes = [
    'In-person',
    'Online Video',
    'Phone Call',
  ];

  void pickdate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() {
        const months = [
          'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
          'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
        ];
        datecontroller.text = '${picked.day} ${months[picked.month - 1]} ${picked.year}';
      });
    }
  }

  void picktime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        timecontroller.text = picked.format(context);
      });
    }
  }

  void saveappointment() {
    if (patientcontroller.text.trim().isEmpty || doctorcontroller.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter patient and doctor name')),
      );
      return;
    }

    final String finaldate = datecontroller.text.trim().isEmpty ? '16 May 2025' : datecontroller.text.trim();
    final String finaltime = timecontroller.text.trim().isEmpty ? '11:00 AM' : timecontroller.text.trim();
    final String finalfee = feecontroller.text.trim().isEmpty ? '500' : feecontroller.text.trim();

    final String finalpatientimage = patientimagecontroller.text.trim().isEmpty
        ? 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=150'
        : patientimagecontroller.text.trim();

    final String finaldoctorimage = doctorimagecontroller.text.trim().isEmpty
        ? 'https://images.unsplash.com/photo-1559839734-2b71ea197ec2?w=150'
        : doctorimagecontroller.text.trim();

    if (appointmentlist == null) {
      appointmentlist = [];
    }

    if (editingitem == null) {
      setState(() {
        appointmentlist!.add(
          appointmentmodel(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            patientname: patientcontroller.text.trim(),
            doctorname: doctorcontroller.text.trim(),
            date: finaldate,
            time: finaltime,
            fee: finalfee,
            status: selectedstatus,
            consultationtype: consultationtype,
            reason: reasoncontroller.text.trim(),
            patientimage: finalpatientimage,
            doctorimage: finaldoctorimage,
          ),
        );
      });
    } else {
      setState(() {
        editingitem!.patientname = patientcontroller.text.trim();
        editingitem!.doctorname = doctorcontroller.text.trim();
        editingitem!.patientimage = finalpatientimage;
        editingitem!.doctorimage = finaldoctorimage;
        editingitem!.date = finaldate;
        editingitem!.time = finaltime;
        editingitem!.fee = finalfee;
        editingitem!.status = selectedstatus;
        editingitem!.consultationtype = consultationtype;
        editingitem!.reason = reasoncontroller.text.trim();
        editingitem = null;
      });
    }

    clearform();
  }

  void editappointment(appointmentmodel item) {
    setState(() {
      editingitem = item;
      patientcontroller.text = item.patientname;
      doctorcontroller.text = item.doctorname;
      patientimagecontroller.text = item.patientimage;
      doctorimagecontroller.text = item.doctorimage;
      datecontroller.text = item.date;
      timecontroller.text = item.time;
      feecontroller.text = item.fee;
      consultationtype = item.consultationtype;
      reasoncontroller.text = item.reason;
      selectedstatus = item.status;
    });
  }

  void deleteappointment(String id) {
    setState(() {
      appointmentlist?.removeWhere((item) => item.id == id);
      if (appointmentlist != null && appointmentlist!.isEmpty) {
        appointmentlist = null;
      }
      if (editingitem?.id == id) {
        editingitem = null;
        clearform();
      }
    });
  }

  void clearform() {
    patientcontroller.clear();
    doctorcontroller.clear();
    patientimagecontroller.clear();
    doctorimagecontroller.clear();
    datecontroller.clear();
    timecontroller.clear();
    feecontroller.text = '500';
    reasoncontroller.clear();
    consultationtype = 'In-person';
    selectedstatus = 'Confirmed';
    editingitem = null;
    setState(() {});
  }

  List<appointmentmodel> get filteredappointments {
    if (appointmentlist == null) return [];
    final query = searchcontroller.text.toLowerCase().trim();
    return appointmentlist!.where((item) {
      final matchessearch = item.patientname.toLowerCase().contains(query) ||
          item.doctorname.toLowerCase().contains(query);
      if (activetab == 1) {
        return matchessearch && item.status == 'Confirmed';
      } else if (activetab == 2) {
        return matchessearch && (item.status == 'Past' || item.status == 'Cancelled');
      }
      return matchessearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildtopbar(),
              const SizedBox(height: 24),
              buildbreadcrumb(),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth > 920) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: 380, child: buildform()),
                        const SizedBox(width: 20),
                        Expanded(child: buildrightside()),
                      ],
                    );
                  } else {
                    return Column(
                      children: [
                        buildform(),
                        const SizedBox(height: 20),
                        buildrightside(),
                      ],
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildtopbar() {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 44,
            child: TextField(
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFFE5E5F0),
                hintText: 'Search anything...',
                hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF8B8B9E)),
                prefixIcon: const Icon(Icons.search, size: 20, color: Color(0xFF8B8B9E)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 11),
              ),
            ),
          ),
        ),
        const SizedBox(width: 24),
        IconButton(
          onPressed: () {},
          icon: const Badge(
            smallSize: 8,
            child: Icon(Icons.notifications_none, size: 22),
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget buildbreadcrumb() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Appointment Management',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1E1C2E)),
        ),
      ],
    );
  }

  Widget buildform() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          height: 44,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFFEDE9FE),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '  ${editingitem == null ? 'Book New Appointment' : 'Edit Appointment'}',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF2E1065)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        buildlabel('Patient Name'),
        const SizedBox(height: 6),
        TextField(
          controller: patientcontroller,
          decoration: inputdecoration('enter patient name'),
        ),
        const SizedBox(height: 14),
        buildlabel('Patient Image URL'),
        const SizedBox(height: 6),
        TextField(
          controller: patientimagecontroller,
          decoration: inputdecoration('https://example.com/patient.jpg', icon: Icons.link),
        ),
        const SizedBox(height: 14),
        buildlabel('Doctor Name'),
        const SizedBox(height: 6),
        TextField(
          controller: doctorcontroller,
          decoration: inputdecoration('enter doctor name'),
        ),
        const SizedBox(height: 14),
        buildlabel('Doctor Image URL'),
        const SizedBox(height: 6),
        TextField(
          controller: doctorimagecontroller,
          decoration: inputdecoration('https://example.com/doctor.jpg', icon: Icons.link),
        ),
        const SizedBox(height: 14),
        buildlabel('Date & Time'),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: datecontroller,
                readOnly: true,
                onTap: pickdate,
                decoration: inputdecoration('Date', icon: Icons.calendar_today_outlined),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: timecontroller,
                readOnly: true,
                onTap: picktime,
                decoration: inputdecoration('Select Time', icon: Icons.keyboard_arrow_down),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        buildlabel('Consultation Type'),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: consultationtype,
          items: consultationtypes.map((type) {
            return DropdownMenuItem(value: type, child: Text(type, style: const TextStyle(fontSize: 13)));
          }).toList(),
          onChanged: (val) {
            if (val != null) setState(() => consultationtype = val);
          },
          decoration: inputdecoration(''),
        ),
        const SizedBox(height: 14),
        buildlabel('Consultation Fee (₹)'),
        const SizedBox(height: 6),
        TextField(
          controller: feecontroller,
          keyboardType: TextInputType.number,
          decoration: inputdecoration('500'),
        ),
        const SizedBox(height: 14),
        buildlabel('Symptoms / Reason'),
        const SizedBox(height: 6),
        TextField(
          controller: reasoncontroller,
          maxLines: 3,
          decoration: inputdecoration('e.g., General health checkup, consultation'),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            if (editingitem != null) ...[
              OutlinedButton(
                onPressed: clearform,
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  side: const BorderSide(color: Color(0xFFDDD9E9)),
                ),
                child: const Text('Cancel', style: TextStyle(color: Color(0xFF2E1065))),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: ElevatedButton(
                onPressed: saveappointment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF281158),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: Text(
                  editingitem == null ? 'Confirm Appointment' : 'Update Appointment',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget buildrightside() {
    final list = filteredappointments;

    if (appointmentlist == null || appointmentlist!.isEmpty) {
      return const SizedBox(height: 520, width: double.infinity);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Appointments List',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E1C2E)),
                ),
                SizedBox(height: 4),
                Text(
                  'Active appointments from the platform',
                  style: TextStyle(color: Color(0xFF7A798C), fontSize: 12),
                ),
              ],
            ),
            SizedBox(
              width: 210,
              height: 38,
              child: TextField(
                controller: searchcontroller,
                onChanged: (val) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search appointments...',
                  hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF9897A6)),
                  prefixIcon: const Icon(Icons.search, size: 18, color: Color(0xFF9897A6)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFDDD9E9)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFDDD9E9)),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                    borderSide: BorderSide(color: Color(0xFF6B46C1)),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 6),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            buildtabitem('All Appointments', 0),
            buildtabitem('Upcoming', 1),
            buildtabitem('Past', 2),
          ],
        ),
        const Divider(height: 1, color: Color(0xFFE5E4EE)),
        const SizedBox(height: 16),
        buildtableheader(),
        const SizedBox(height: 10),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: list.length,
          separatorBuilder: (context, index) => const Divider(height: 24, color: Color(0xFFEDEBF4)),
          itemBuilder: (context, index) {
            return buildtablerow(list[index]);
          },
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Showing 1-${list.length} of ${list.length} appointments',
              style: const TextStyle(color: Color(0xFF7A798C), fontSize: 12),
            ),
            Row(
              children: [
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.chevron_left, size: 18),
                  style: IconButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFDDD9E9)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.chevron_right, size: 18),
                  style: IconButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFDDD9E9)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget buildtableheader() {
    return const Row(
      children: [
        Expanded(flex: 3, child: Text('PATIENT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF4A495C)))),
        Expanded(flex: 3, child: Text('DOCTOR', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF4A495C)))),
        Expanded(flex: 3, child: Text('DATE & TIME', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF4A495C)))),
        Expanded(flex: 2, child: Text('FEE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF4A495C)))),
        Expanded(flex: 2, child: Text('STATUS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF4A495C)))),
        Expanded(flex: 2, child: Text('ACTIONS', textAlign: TextAlign.end, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF4A495C)))),
      ],
    );
  }

  Widget buildtablerow(appointmentmodel item) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  item.patientimage,
                  width: 36,
                  height: 36,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 36,
                    height: 36,
                    color: const Color(0xFFEDEBF4),
                    child: const Icon(Icons.person, color: Colors.grey, size: 20),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  item.patientname,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF1E1C2E)),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          flex: 3,
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  item.doctorimage,
                  width: 28,
                  height: 28,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 28,
                    height: 28,
                    color: const Color(0xFFEDEBF4),
                    child: const Icon(Icons.medical_services, color: Colors.grey, size: 16),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  item.doctorname,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: Color(0xFF222033)),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.date, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1E1C2E))),
              Text(item.time, style: const TextStyle(fontSize: 11, color: Color(0xFF7A798C))),
            ],
          ),
        ),
        Expanded(
          flex: 2,
          child: Text('₹ ${item.fee}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF1E1C2E))),
        ),
        Expanded(
          flex: 2,
          child: Align(
            alignment: Alignment.centerLeft,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: item.status == 'Confirmed'
                    ? const Color(0xFFE6F4EA)
                    : item.status == 'Pending'
                    ? const Color(0xFFFEF7E0)
                    : const Color(0xFFFCE8E6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '  ${item.status}  ',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: item.status == 'Confirmed'
                      ? const Color(0xFF137333)
                      : item.status == 'Pending'
                      ? const Color(0xFFB06000)
                      : const Color(0xFFC5221F),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                onPressed: () => editappointment(item),
                icon: const Icon(Icons.edit_outlined, size: 18, color: Color(0xFF4A495C)),
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 6),
              IconButton(
                onPressed: () => deleteappointment(item.id),
                icon: const Icon(Icons.delete_outline, size: 18, color: Color(0xFFC5221F)),
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildtabitem(String label, int index) {
    final bool isactive = activetab == index;
    return InkWell(
      onTap: () => setState(() => activetab = index),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isactive ? const Color(0xFF281158) : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isactive ? FontWeight.bold : FontWeight.w500,
            color: isactive ? const Color(0xFF281158) : const Color(0xFF7A798C),
          ),
        ),
      ),
    );
  }

  Widget buildlabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: Color(0xFF2D3748),
      ),
    );
  }

  InputDecoration inputdecoration(String hint, {IconData? icon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF9897A6)),
      suffixIcon: icon != null ? Icon(icon, size: 17, color: const Color(0xFF8B8B9E)) : null,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFDDD9E9)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFDDD9E9)),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: Color(0xFF6B46C1)),
      ),
    );
  }
}