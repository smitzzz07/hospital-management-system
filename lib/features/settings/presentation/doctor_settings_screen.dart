import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../widgets/custom_topbar.dart';
import '../../../widgets/doctor_bottom_navbar.dart';

import '../../auth/presentation/welcome/welcome_screen.dart';

import 'doctor_availability_screen.dart';

class DoctorSettingsScreen extends StatefulWidget {
  const DoctorSettingsScreen({super.key});

  @override
  State<DoctorSettingsScreen> createState() => _DoctorSettingsScreenState();
}

class _DoctorSettingsScreenState extends State<DoctorSettingsScreen> {
  bool notification = true;

  bool isLoading = true;

  Map<String, dynamic>? doctorData;

  @override
  void initState() {
    super.initState();
    getDoctorProfile();
  }

  Future<void> getDoctorProfile() async {
    try {
      final authUser = Supabase.instance.client.auth.currentUser;

      if (authUser == null) return;

      final userData = await Supabase.instance.client
          .from('users')
          .select()
          .eq('auth_id', authUser.id)
          .single();

      final doctor = await Supabase.instance.client
          .from('doctors')
          .select()
          .eq('user_id', userData['id'])
          .single();

      setState(() {
        doctorData = doctor;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> editProfileDialog() async {
    final nameController = TextEditingController(
      text: doctorData?['full_name'] ?? '',
    );

    final specializationController = TextEditingController(
      text: doctorData?['specialization'] ?? '',
    );

    final hospitalController = TextEditingController(
      text: doctorData?['hospital_name'] ?? '',
    );

    await showDialog(
      context: context,

      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xff101827),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),

          title: const Text(
            "Edit Profile",

            style: TextStyle(color: Colors.white),
          ),

          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                TextField(
                  controller: nameController,

                  style: const TextStyle(color: Colors.white),

                  decoration: const InputDecoration(
                    labelText: "Full Name",

                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                ),

                const SizedBox(height: 16),

                TextField(
                  controller: specializationController,

                  style: const TextStyle(color: Colors.white),

                  decoration: const InputDecoration(
                    labelText: "Specialization",

                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                ),

                const SizedBox(height: 16),

                TextField(
                  controller: hospitalController,

                  style: const TextStyle(color: Colors.white),

                  decoration: const InputDecoration(
                    labelText: "Hospital Name",

                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                ),
              ],
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },

              child: const Text("Cancel"),
            ),

            ElevatedButton(
              onPressed: () async {
                await Supabase.instance.client
                    .from('doctors')
                    .update({
                      "full_name": nameController.text,

                      "specialization": specializationController.text,

                      "hospital_name": hospitalController.text,
                    })
                    .eq('id', doctorData!['id']);

                Navigator.pop(context);

                getDoctorProfile();

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: Colors.green,

                    content: Text("Profile Updated"),
                  ),
                );
              },

              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  Widget settingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),

        borderRadius: BorderRadius.circular(24),

        border: Border.all(color: Colors.white10),
      ),

      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),

            decoration: BoxDecoration(
              color: Colors.white10,

              borderRadius: BorderRadius.circular(16),
            ),

            child: Icon(icon, color: Colors.white, size: 22),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  title,

                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  subtitle,

                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),

          trailing,
        ],
      ),
    );
  }

  Widget profileCard() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(24),

      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),

        gradient: const LinearGradient(
          colors: [Color(0xff2563EB), Color(0xff1E40AF)],
        ),
      ),

      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(4),

            decoration: BoxDecoration(
              shape: BoxShape.circle,

              border: Border.all(color: Colors.white, width: 2),
            ),

            child: CircleAvatar(
              radius: 42,

              backgroundColor: Colors.white24,

              backgroundImage: doctorData?['profile_image'] != null
                  ? NetworkImage(doctorData!['profile_image'])
                  : null,

              child: doctorData?['profile_image'] == null
                  ? const Icon(Icons.person, color: Colors.white, size: 42)
                  : null,
            ),
          ),

          const SizedBox(height: 18),

          Text(
            "Dr. ${doctorData?['full_name'] ?? ''}",

            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            doctorData?['email'] ?? "",

            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w400,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            doctorData?['specialization'] ?? "Specialist",

            style: const TextStyle(color: Colors.white70, fontSize: 15),
          ),

          const SizedBox(height: 18),

          GestureDetector(
            onTap: editProfileDialog,

            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),

              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),

                borderRadius: BorderRadius.circular(16),
              ),

              child: const Text(
                "Edit Profile",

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

      bottomNavigationBar: DoctorBottomNavbar(
        currentIndex: 3,
        onTap: (index) {},
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    CustomTopBar(
                      title: "MediCare HMS",

                  
                    ),

                    const SizedBox(height: 28),

                    const Text(
                      "Settings",

                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      "Manage your account settings",

                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),

                    const SizedBox(height: 24),

                    profileCard(),

                    const SizedBox(height: 28),

                    settingTile(
                      icon: Icons.notifications,

                      title: "Notifications",

                      subtitle: "Enable appointment alerts",

                      trailing: Switch(
                        value: notification,

                        onChanged: (value) {
                          setState(() {
                            notification = value;
                          });
                        },
                      ),
                    ),

                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,

                          MaterialPageRoute(
                            builder: (_) => const DoctorAvailabilityScreen(),
                          ),
                        );
                      },

                      child: settingTile(
                        icon: Icons.calendar_month,

                        title: "Availability",

                        subtitle: "Manage available date & time",

                        trailing: const Icon(
                          Icons.arrow_forward_ios,

                          color: Colors.white54,

                          size: 18,
                        ),
                      ),
                    ),

                    settingTile(
                      icon: Icons.lock,

                      title: "Privacy",

                      subtitle: "Manage account privacy",

                      trailing: const Icon(
                        Icons.arrow_forward_ios,

                        color: Colors.white54,

                        size: 18,
                      ),
                    ),

                    settingTile(
                      icon: Icons.help,

                      title: "Help & Support",

                      subtitle: "Get support and help",

                      trailing: const Icon(
                        Icons.arrow_forward_ios,

                        color: Colors.white54,

                        size: 18,
                      ),
                    ),

                    const SizedBox(height: 10),

                    SizedBox(
                      width: double.infinity,

                      child: ElevatedButton.icon(
                        onPressed: () async {
                          await Supabase.instance.client.auth.signOut();

                          if (context.mounted) {
                            Navigator.pushAndRemoveUntil(
                              context,

                              MaterialPageRoute(
                                builder: (_) => const WelcomeScreen(),
                              ),

                              (route) => false,
                            );
                          }
                        },

                        icon: const Icon(Icons.logout),

                        label: const Text("Logout"),

                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,

                          padding: const EdgeInsets.symmetric(vertical: 16),

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
    );
  }
}
