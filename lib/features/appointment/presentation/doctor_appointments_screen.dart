import 'package:flutter/material.dart';

import '../../../widgets/custom_topbar.dart';
import '../../../widgets/doctor_bottom_navbar.dart';

class DoctorAppointmentsScreen extends StatefulWidget {
  const DoctorAppointmentsScreen({super.key});

  @override
  State<DoctorAppointmentsScreen> createState() =>
      _DoctorAppointmentsScreenState();
}

class _DoctorAppointmentsScreenState extends State<DoctorAppointmentsScreen> {
  List<Map<String, dynamic>> appointments = [
    {
      "name": "John Smith",
      "issue": "Chest Pain Consultation",
      "time": "09:30 AM",
      "status": "pending",
    },
    {
      "name": "Emma Watson",
      "issue": "Routine Checkup",
      "time": "10:00 AM",
      "status": "pending",
    },
    {
      "name": "Michael Brown",
      "issue": "Diabetes Follow-up",
      "time": "11:30 AM",
      "status": "accepted",
    },
  ];

  Widget appointmentCard(int index) {
    final appointment = appointments[index];

    Color statusColor = Colors.orange;

    if (appointment['status'] == 'accepted') {
      statusColor = Colors.green;
    }

    if (appointment['status'] == 'rejected') {
      statusColor = Colors.red;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),

        borderRadius: BorderRadius.circular(24),

        border: Border.all(color: Colors.white10),
      ),

      child: Column(
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 26,
                backgroundColor: Colors.white24,

                child: Icon(Icons.person, color: Colors.white),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      appointment['name'],

                      maxLines: 1,

                      overflow: TextOverflow.ellipsis,

                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      appointment['issue'],

                      maxLines: 2,

                      overflow: TextOverflow.ellipsis,

                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),

                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.15),

                  borderRadius: BorderRadius.circular(14),
                ),

                child: Text(
                  appointment['status'],

                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),

                  decoration: BoxDecoration(
                    color: Colors.white10,

                    borderRadius: BorderRadius.circular(14),
                  ),

                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,

                    children: [
                      const Icon(
                        Icons.access_time,
                        color: Colors.white70,
                        size: 18,
                      ),

                      const SizedBox(width: 6),

                      Text(
                        appointment['time'],

                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          if (appointment['status'] == 'pending')
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        appointments[index]['status'] = 'accepted';
                      });
                    },

                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,

                      padding: const EdgeInsets.symmetric(vertical: 14),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),

                    child: const Text('Accept'),
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        appointments[index]['status'] = 'rejected';
                      });
                    },

                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,

                      padding: const EdgeInsets.symmetric(vertical: 14),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),

                    child: const Text('Reject'),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff081018),

      bottomNavigationBar: DoctorBottomNavbar(
        currentIndex: 1,
        onTap: (index) {
          if (index == 0) {
            Navigator.pop(context);
          }
        },
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              const CustomTopBar(
                title: 'MediCare HMS',
          
              ),

              const SizedBox(height: 28),

              const Text(
                'Appointments',

                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Manage all patient appointments.',

                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),

              const SizedBox(height: 24),

              Expanded(
                child: ListView.builder(
                  itemCount: appointments.length,

                  itemBuilder: (context, index) {
                    return appointmentCard(index);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
