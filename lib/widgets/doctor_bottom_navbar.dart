import 'package:flutter/material.dart';
import '../features/settings/presentation/doctor_settings_screen.dart';
import '../features/appointment/presentation/doctor_appointments_screen.dart';
import '../features/patients/doctor_patients_screen.dart';
import '../features/dashboard/presentation/doctor_dashboard_screen.dart';

class DoctorBottomNavbar extends StatelessWidget {

  final int currentIndex;
  final Function(int) onTap;

  const DoctorBottomNavbar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  Widget navItem({
    required IconData icon,
    required String label,
    required bool isActive,
  }) {

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),

      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),

      decoration: BoxDecoration(
        color: isActive
            ? Colors.green.withOpacity(0.15)
            : Colors.transparent,

        borderRadius: BorderRadius.circular(18),
      ),

      child: Column(
        mainAxisSize: MainAxisSize.min,

        children: [

          Icon(
            icon,

            color: isActive
                ? Colors.green
                : Colors.white60,

            size: 22,
          ),

          const SizedBox(height: 4),

          Text(
            label,

            maxLines: 1,

            overflow: TextOverflow.ellipsis,

            style: TextStyle(
              color: isActive
                  ? Colors.green
                  : Colors.white60,

              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(14),

        padding: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 10,
        ),

        decoration: BoxDecoration(
          color: const Color(0xff111827),

          borderRadius: BorderRadius.circular(30),

          border: Border.all(
            color: Colors.white10,
          ),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),

        child: Row(
          mainAxisAlignment:
              MainAxisAlignment.spaceAround,

          children: [

            // HOME
            GestureDetector(
              onTap: () {

                onTap(0);

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const DoctorDashboardScreen(),
                  ),
                );
              },

              child: navItem(
                icon: Icons.home_rounded,
                label: "Home",
                isActive: currentIndex == 0,
              ),
            ),

            // APPOINTMENTS
            GestureDetector(
              onTap: () {

                onTap(1);

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const DoctorAppointmentsScreen(),
                  ),
                );
              },

              child: navItem(
                icon:
                    Icons.calendar_month_rounded,

                label: "Appointments",

                isActive: currentIndex == 1,
              ),
            ),

            // PATIENTS
            GestureDetector(
              onTap: () {

                onTap(2);

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const DoctorPatientsScreen(),
                  ),
                );
              },

              child: navItem(
                icon: Icons.people_alt_rounded,
                label: "Patients",
                isActive: currentIndex == 2,
              ),
            ),

            // SETTINGS
            GestureDetector(
onTap: () {

  onTap(3);

  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (_) =>
          const DoctorSettingsScreen(),
    ),
  );
},
              child: navItem(
                icon: Icons.settings_rounded,
                label: "Settings",
                isActive: currentIndex == 3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}