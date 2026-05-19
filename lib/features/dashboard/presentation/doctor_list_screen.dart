import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DoctorListScreen extends StatefulWidget {
  const DoctorListScreen({super.key});

  @override
  State<DoctorListScreen> createState() => _DoctorListScreenState();
}

class _DoctorListScreenState extends State<DoctorListScreen> {
  List doctors = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    getDoctors();
  }

  Future<void> getDoctors() async {
    try {
      final response = await Supabase.instance.client.from('doctors').select();

      setState(() {
        doctors = response;

        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> bookAppointment(Map doctor) async {
    DateTime? selectedDate;

    List<String> availableSlots = [];

    String? selectedTime;

    final reasonController = TextEditingController();

    await showModalBottomSheet(
      context: context,

      backgroundColor: const Color(0xff111827),

      isScrollControlled: true,

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),

      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,

                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),

              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Center(
                      child: Container(
                        width: 60,
                        height: 5,

                        decoration: BoxDecoration(
                          color: Colors.white24,

                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    Text(
                      "Book Dr. ${doctor['full_name']}",

                      style: const TextStyle(
                        color: Colors.white,

                        fontSize: 22,

                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 25),

                    // DATE PICKER
                    GestureDetector(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,

                          firstDate: DateTime.now(),

                          lastDate: DateTime(2030),

                          initialDate: DateTime.now(),

                          builder: (context, child) {
                            return Theme(data: ThemeData.dark(), child: child!);
                          },
                        );

                        if (picked != null) {
                          final dayName = [
                            "Sunday",
                            "Monday",
                            "Tuesday",
                            "Wednesday",
                            "Thursday",
                            "Friday",
                            "Saturday",
                          ][picked.weekday % 7];

                          // GET DOCTOR AVAILABILITY
                          final availability = await Supabase.instance.client
                              .from('doctor_availability')
                              .select()
                              .eq('doctor_id', doctor['id'])
                              .eq('day', dayName);

                          List<String> slots = [];

                          for (var item in availability) {
                            slots.add(item['start_time']);
                          }

                          // REMOVE BOOKED SLOTS
                          final bookedSlots = await Supabase.instance.client
                              .from('appointments')
                              .select()
                              .eq('doctor_id', doctor['id']);

                          for (var booked in bookedSlots) {
                            final bookedDate = DateTime.parse(
                              booked['appointment_date'],
                            );

                            // SAME DATE
                            final sameDate =
                                bookedDate.year == picked.year &&
                                bookedDate.month == picked.month &&
                                bookedDate.day == picked.day;

                            if (sameDate) {
                              slots.remove(booked['appointment_time']);
                            }
                          }

                          setModalState(() {
                            selectedDate = picked;

                            availableSlots = slots;

                            if (availableSlots.isNotEmpty) {
                              selectedTime = availableSlots.first;
                            }
                          });
                        }
                      },

                      child: Container(
                        width: double.infinity,

                        padding: const EdgeInsets.all(18),

                        decoration: BoxDecoration(
                          color: Colors.white10,

                          borderRadius: BorderRadius.circular(18),
                        ),

                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_month,

                              color: Colors.white70,
                            ),

                            const SizedBox(width: 14),

                            Text(
                              selectedDate == null
                                  ? "Select Appointment Date"
                                  : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",

                              style: TextStyle(
                                color: selectedDate == null
                                    ? Colors.white54
                                    : Colors.white,

                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // AVAILABLE SLOT
                    if (availableSlots.isNotEmpty)
                      Container(
                        width: double.infinity,

                        padding: const EdgeInsets.symmetric(horizontal: 16),

                        decoration: BoxDecoration(
                          color: Colors.white10,

                          borderRadius: BorderRadius.circular(18),
                        ),

                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selectedTime,

                            isExpanded: true,

                            dropdownColor: const Color(0xff111827),

                            style: const TextStyle(color: Colors.white),

                            items: availableSlots.map((slot) {
                              return DropdownMenuItem(
                                value: slot,

                                child: Text(slot),
                              );
                            }).toList(),

                            onChanged: (value) {
                              setModalState(() {
                                selectedTime = value!;
                              });
                            },
                          ),
                        ),
                      ),

                    if (selectedDate != null && availableSlots.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: 10),

                        child: Text(
                          "Doctor not available on this date",

                          style: TextStyle(color: Colors.red),
                        ),
                      ),

                    const SizedBox(height: 18),

                    // REASON
                    TextField(
                      controller: reasonController,

                      style: const TextStyle(color: Colors.white),

                      maxLines: 3,

                      decoration: InputDecoration(
                        hintText: "Reason for appointment",

                        hintStyle: const TextStyle(color: Colors.white54),

                        filled: true,

                        fillColor: Colors.white10,

                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),

                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,

                      height: 56,

                      child: ElevatedButton(
                        onPressed: () async {
                          if (selectedDate == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Please select date"),
                              ),
                            );

                            return;
                          }

                          if (selectedTime == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("No slot available"),
                              ),
                            );

                            return;
                          }

                          try {
                            final authUser =
                                Supabase.instance.client.auth.currentUser;

                            if (authUser == null) return;

                            // USER
                            final userData = await Supabase.instance.client
                                .from('users')
                                .select()
                                .eq('auth_id', authUser.id)
                                .single();

                            // PATIENT
                            final patient = await Supabase.instance.client
                                .from('patients')
                                .select()
                                .eq('user_id', userData['id'])
                                .single();

                            // CHECK SLOT
                            // =========================
                            // GET ALL APPOINTMENTS
                            // =========================
                            final existingAppointments = await Supabase
                                .instance
                                .client
                                .from('appointments')
                                .select();

                            // =========================
                            // VALIDATIONS
                            // =========================
                            for (var appointment in existingAppointments) {
                              final bookedDate = DateTime.parse(
                                appointment['appointment_date'],
                              );

                              final sameDate =
                                  bookedDate.year == selectedDate!.year &&
                                  bookedDate.month == selectedDate!.month &&
                                  bookedDate.day == selectedDate!.day;

                              // ==================================
                              // SAME DOCTOR SAME SLOT
                              // ==================================
                              if (sameDate &&
                                  appointment['doctor_id'] == doctor['id'] &&
                                  appointment['appointment_time'] ==
                                      selectedTime) {
                                if (!mounted) {
                                  return;
                                }

                                showDialog(
                                  context: context,

                                  barrierDismissible: false,

                                  builder: (context) {
                                    return AlertDialog(
                                      backgroundColor: const Color(0xff111827),

                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(24),
                                      ),

                                      title: Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(10),

                                            decoration: BoxDecoration(
                                              color: Colors.red.withOpacity(
                                                0.15,
                                              ),

                                              shape: BoxShape.circle,
                                            ),

                                            child: const Icon(
                                              Icons.close_rounded,
                                              color: Colors.red,
                                              size: 28,
                                            ),
                                          ),

                                          const SizedBox(width: 14),

                                          const Expanded(
                                            child: Text(
                                              "Slot Already Booked",

                                              style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 20,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),

                                      content: const Text(
                                        "Another patient has already booked this appointment slot.\n\nPlease select a different available time.",

                                        style: TextStyle(
                                          color: Colors.white70,
                                          height: 1.5,
                                          fontSize: 15,
                                        ),
                                      ),

                                      actions: [
                                        SizedBox(
                                          width: double.infinity,
                                          height: 50,

                                          child: ElevatedButton(
                                            onPressed: () {
                                              Navigator.pop(context);
                                            },

                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.blue,

                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                              ),
                                            ),

                                            child: const Text(
                                              "Choose Another Slot",

                                              style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                );

                                return;
                              }

                              // ==================================
                              // SAME USER SAME DOCTOR MULTIPLE SLOT
                              // ==================================
                              if (sameDate &&
                                  appointment['patient_id'] == patient['id'] &&
                                  appointment['doctor_id'] == doctor['id']) {
                                if (!mounted) {
                                  return;
                                }

                                showDialog(
                                  context: context,

                                  builder: (context) {
                                    return AlertDialog(
                                      backgroundColor: const Color(0xff111827),

                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(24),
                                      ),

                                      title: Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(10),

                                            decoration: BoxDecoration(
                                              color: Colors.orange.withOpacity(
                                                0.15,
                                              ),

                                              shape: BoxShape.circle,
                                            ),

                                            child: const Icon(
                                              Icons.info_outline,
                                              color: Colors.orange,
                                            ),
                                          ),

                                          const SizedBox(width: 14),

                                          const Expanded(
                                            child: Text(
                                              "Appointment Exists",

                                              style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),

                                      content: const Text(
                                        "You already booked an appointment with this doctor on this date.",

                                        style: TextStyle(
                                          color: Colors.white70,
                                          height: 1.5,
                                        ),
                                      ),

                                      actions: [
                                        SizedBox(
                                          width: double.infinity,

                                          child: ElevatedButton(
                                            onPressed: () {
                                              Navigator.pop(context);
                                            },

                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.orange,
                                            ),

                                            child: const Text(
                                              "OK",

                                              style: TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                );

                                return;
                                
                              }

                              // ==================================
                              // SAME USER SAME TIME OTHER DOCTOR
                              // ==================================
                              if (sameDate &&
                                  appointment['patient_id'] == patient['id'] &&
                                  appointment['appointment_time'] ==
                                      selectedTime) {
                                if (!mounted) {
                                  return;
                                }

                                showDialog(
                                  context: context,

                                  builder: (context) {
                                    return AlertDialog(
                                      backgroundColor: const Color(0xff111827),

                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(24),
                                      ),

                                      title: Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(10),

                                            decoration: BoxDecoration(
                                              color: Colors.orange.withOpacity(
                                                0.15,
                                              ),

                                              shape: BoxShape.circle,
                                            ),

                                            child: const Icon(
                                              Icons.access_time,
                                              color: Colors.orange,
                                            ),
                                          ),

                                          const SizedBox(width: 14),

                                          const Expanded(
                                            child: Text(
                                              "Time Conflict",

                                              style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),

                                      content: const Text(
                                        "You already booked another doctor at the same time.\n\nPlease choose another available slot.",

                                        style: TextStyle(
                                          color: Colors.white70,
                                          height: 1.5,
                                        ),
                                      ),

                                      actions: [
                                        SizedBox(
                                          width: double.infinity,

                                          child: ElevatedButton(
                                            onPressed: () {
                                              Navigator.pop(context);
                                            },

                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.orange,
                                            ),

                                            child: const Text(
                                              "Choose Another Time",

                                              style: TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                );

                                return;
                              }
                            }
                            // INSERT APPOINTMENT
// =========================
// FINAL REALTIME SLOT CHECK
// =========================
final latestAppointments =
    await Supabase.instance.client
        .from('appointments')
        .select()
        .eq(
          'doctor_id',
          doctor['id'],
        );

bool slotTaken = false;

for (var appointment
    in latestAppointments) {

  final bookedDate =
      DateTime.parse(
    appointment['appointment_date'],
  );

  final sameDate =

      bookedDate.year ==
          selectedDate!.year &&

      bookedDate.month ==
          selectedDate!.month &&

      bookedDate.day ==
          selectedDate!.day;

  if (

      sameDate &&

      appointment[
              'appointment_time'] ==
          selectedTime) {

    slotTaken = true;

    break;
  }
}

// SLOT ALREADY TAKEN
if (slotTaken) {

  if (!mounted) return;

  showDialog(
    context: context,

    barrierDismissible: false,

    builder: (context) {

      return AlertDialog(
        backgroundColor:
            const Color(0xff111827),

        shape:
            RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(
                  24),
        ),

        title: Row(
          children: [

            Container(
              padding:
                  const EdgeInsets.all(
                      10),

              decoration:
                  BoxDecoration(
                color:
                    Colors.red
                        .withOpacity(
                            0.15),

                shape:
                    BoxShape.circle,
              ),

              child: const Icon(
                Icons.close_rounded,
                color: Colors.red,
                size: 28,
              ),
            ),

            const SizedBox(width: 14),

            const Expanded(
              child: Text(
                "Slot Unavailable",

                style: TextStyle(
                  color: Colors.white,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ),
          ],
        ),

        content: const Text(
          "Another patient has already booked this slot.\n\nPlease choose another available time.",

          style: TextStyle(
            color: Colors.white70,
            height: 1.5,
          ),
        ),

        actions: [

          SizedBox(
            width: double.infinity,

            child: ElevatedButton(
              onPressed: () {

                Navigator.pop(context);
              },

              style:
                  ElevatedButton.styleFrom(
                backgroundColor:
                    Colors.red,
              ),

              child: const Text(
                "OK",

                style: TextStyle(
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      );
    },
  );

  return;
}

// =========================
// INSERT APPOINTMENT
// =========================
await Supabase.instance.client
    .from('appointments')
    .insert({

  "patient_id":
      patient['id'],

  "doctor_id":
      doctor['id'],

  "appointment_date":
      selectedDate!
          .toIso8601String(),

  "appointment_time":
      selectedTime,

  "reason":
      reasonController.text,

  "status":
      "pending",
});

                            if (!mounted) {
                              return;
                            }

                            Navigator.pop(context);

                            showDialog(
                              context: context,

                              builder: (context) {
                                return AlertDialog(
                                  backgroundColor: const Color(0xff111827),

                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(24),
                                  ),

                                  title: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(10),

                                        decoration: BoxDecoration(
                                          color: Colors.green.withOpacity(0.15),

                                          shape: BoxShape.circle,
                                        ),

                                        child: const Icon(
                                          Icons.check_circle,
                                          color: Colors.green,
                                        ),
                                      ),

                                      const SizedBox(width: 14),

                                      const Expanded(
                                        child: Text(
                                          "Appointment Confirmed",

                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  content: Text(
                                    "Your appointment with Dr. ${doctor['full_name']} has been booked successfully.",

                                    style: const TextStyle(
                                      color: Colors.white70,
                                      height: 1.5,
                                    ),
                                  ),

                                  actions: [
                                    SizedBox(
                                      width: double.infinity,

                                      child: ElevatedButton(
                                        onPressed: () {
                                          Navigator.pop(context);
                                        },

                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green,
                                        ),

                                        child: const Text(
                                          "OK",

                                          style: TextStyle(color: Colors.white),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: Colors.red,

                                content: Text(e.toString()),
                              ),
                            );
                          }
                        },

                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),

                        child: const Text(
                          "Confirm Appointment",

                          style: TextStyle(
                            color: Colors.white,

                            fontSize: 16,

                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget doctorCard(Map doctor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),

        borderRadius: BorderRadius.circular(24),

        border: Border.all(color: Colors.white10),
      ),

      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 34,

                backgroundColor: Colors.blue.shade200,

                backgroundImage: doctor['profile_image'] != null
                    ? NetworkImage(doctor['profile_image'])
                    : null,

                child: doctor['profile_image'] == null
                    ? const Icon(Icons.person, color: Colors.white, size: 34)
                    : null,
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      "Dr. ${doctor['full_name'] ?? ''}",

                      style: const TextStyle(
                        color: Colors.white,

                        fontSize: 18,

                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      doctor['specialization'] ?? "",

                      style: const TextStyle(
                        color: Colors.blue,

                        fontSize: 14,

                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      "${doctor['experience'] ?? 0} Years Experience",

                      style: const TextStyle(
                        color: Colors.white70,

                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Container(
            width: double.infinity,

            padding: const EdgeInsets.all(14),

            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),

              borderRadius: BorderRadius.circular(16),
            ),

            child: Row(
              children: [
                const Icon(
                  Icons.local_hospital,

                  color: Colors.white70,

                  size: 20,
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    doctor['hospital_name'] ?? "Hospital",

                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          SizedBox(
            width: double.infinity,

            height: 52,

            child: ElevatedButton(
              onPressed: () {
                bookAppointment(doctor);
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),

              child: const Text(
                "Book Appointment",

                style: TextStyle(
                  color: Colors.white,

                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff081018),

      appBar: AppBar(
        backgroundColor: const Color(0xff081018),

        elevation: 0,

        title: const Text(
          "Doctors",

          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : doctors.isEmpty
          ? const Center(
              child: Text(
                "No Doctors Found",

                style: TextStyle(color: Colors.white),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),

              itemCount: doctors.length,

              itemBuilder: (context, index) {
                return doctorCard(doctors[index]);
              },
            ),
    );
  }
}
