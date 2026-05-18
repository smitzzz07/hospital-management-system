import 'package:flutter/material.dart';

import '../features/dashboard/presentation/patient_dashboard_screen.dart';

import '../features/task/presentation/task_screen.dart';

import '../features/settings/presentation/patient_settings_screen.dart';

class CustomBottomNavbar extends StatelessWidget {

  final int currentIndex;

  final Function(int) onTap;

  const CustomBottomNavbar({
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
      duration:
          const Duration(milliseconds: 250),

      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 10,
      ),

      decoration: BoxDecoration(
        color: isActive
            ? Colors.blue.withOpacity(0.15)
            : Colors.transparent,

        borderRadius:
            BorderRadius.circular(18),
      ),

      child: Column(
        mainAxisSize: MainAxisSize.min,

        children: [

          Icon(
            icon,

            color: isActive
                ? Colors.blue
                : Colors.white60,

            size: 24,
          ),

          const SizedBox(height: 4),

          Text(
            label,

            style: TextStyle(
              color: isActive
                  ? Colors.blue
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

    return Container(
      margin: const EdgeInsets.all(16),

      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 10,
      ),

      decoration: BoxDecoration(
        color: const Color(0xff111827),

        borderRadius:
            BorderRadius.circular(30),

        border: Border.all(
          color: Colors.white10,
        ),

        boxShadow: [

          BoxShadow(
            color:
                Colors.black.withOpacity(0.3),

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

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const PatientDashboardScreen(),
                ),
              );
            },

            child: navItem(
              icon: Icons.home_rounded,
              label: "Home",
              isActive: currentIndex == 0,
            ),
          ),

          // TASK
          GestureDetector(
            onTap: () {

              onTap(1);

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const TaskScreen(),
                ),
              );
            },

            child: navItem(
              icon: Icons.task_alt_rounded,
              label: "Task",
              isActive: currentIndex == 1,
            ),
          ),

          // SETTINGS
          GestureDetector(
            onTap: () {

              onTap(2);

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const PatientSettingsScreen(),
                ),
              );
            },

            child: navItem(
              icon: Icons.settings_rounded,
              label: "Settings",
              isActive: currentIndex == 2,
            ),
          ),
        ],
      ),
    );
  }
}