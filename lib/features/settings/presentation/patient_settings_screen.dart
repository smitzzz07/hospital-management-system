import 'package:flutter/material.dart';

import '../../../../widgets/custom_bottom_navbar.dart';
import '../../../../widgets/custom_topbar.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../auth/presentation/welcome/welcome_screen.dart';

class PatientSettingsScreen extends StatefulWidget {
  const PatientSettingsScreen({super.key});

  @override
  State<PatientSettingsScreen> createState() => _PatientSettingsScreenState();
}

class _PatientSettingsScreenState extends State<PatientSettingsScreen> {
  int currentIndex = 2;

  bool notifications = true;

  bool medicineReminder = true;

  Widget settingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,

      child: Container(
        margin: const EdgeInsets.only(bottom: 18),

        padding: const EdgeInsets.all(18),

        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),

          borderRadius: BorderRadius.circular(24),

          border: Border.all(color: Colors.white10),
        ),

        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,

              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.15),

                borderRadius: BorderRadius.circular(16),
              ),

              child: Icon(icon, color: Colors.blue, size: 28),
            ),

            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    title,

                    maxLines: 1,

                    overflow: TextOverflow.ellipsis,

                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    subtitle,

                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),

            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff081018),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),

          child: Column(
            children: [
              // TOP BAR
              const CustomTopBar(
                title: "MediCare HMS",
              ),

              const SizedBox(height: 28),

              Expanded(
                child: ListView(
                  children: [
                    // PROFILE
                    settingTile(
                      icon: Icons.person_rounded,

                      title: "Profile Settings",

                      subtitle: "Update personal information",

                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                        color: Colors.white54,
                        size: 18,
                      ),
                    ),

                    // NOTIFICATION
                    settingTile(
                      icon: Icons.notifications,

                      title: "Notifications",

                      subtitle: "Appointment & medicine alerts",

                      trailing: Switch(
                        value: notifications,

                        activeColor: Colors.blue,

                        onChanged: (value) {
                          setState(() {
                            notifications = value;
                          });
                        },
                      ),
                    ),

                    // MEDICINE REMINDER
                    settingTile(
                      icon: Icons.medication,

                      title: "Medicine Reminder",

                      subtitle: "Daily medicine notifications",

                      trailing: Switch(
                        value: medicineReminder,

                        activeColor: Colors.green,

                        onChanged: (value) {
                          setState(() {
                            medicineReminder = value;
                          });
                        },
                      ),
                    ),

                    // PRIVACY
                    settingTile(
                      icon: Icons.lock_rounded,

                      title: "Privacy & Security",

                      subtitle: "Manage account security",

                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                        color: Colors.white54,
                        size: 18,
                      ),
                    ),

                    // SUPPORT
                    settingTile(
                      icon: Icons.support_agent,

                      title: "Help & Support",

                      subtitle: "Contact hospital support",

                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                        color: Colors.white54,
                        size: 18,
                      ),
                    ),

                    // LOGOUT
                    settingTile(
                      icon: Icons.logout_rounded,

                      title: "Logout",

                      subtitle: "Sign out from your account",

                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                        color: Colors.red,
                        size: 18,
                      ),

                      onTap: () async {
                        await Supabase.instance.client.auth.signOut();

                        if (context.mounted) {
                          Navigator.pushAndRemoveUntil(
                            context,

                            MaterialPageRoute(
                              builder: (_) => const WelcomeScreen(),
                            ),

                            (route) => false,
                          );

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              backgroundColor: Colors.red,

                              behavior: SnackBarBehavior.floating,

                              content: Text("Logout Successfully"),
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),

      // BOTTOM NAVBAR
      bottomNavigationBar: CustomBottomNavbar(
        currentIndex: currentIndex,

        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },
      ),
    );
  }
}
