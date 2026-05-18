import 'package:flutter/material.dart';

import '../login/login_screen.dart';

import '../../../profile/presentation/auth_gate.dart';

import '../../../../core/services/supabase_service.dart';
import '../../../../models/user_model.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  bool obscurePassword = true;

  final nameController = TextEditingController();

  final emailController = TextEditingController();

  final phoneController = TextEditingController();

  final passwordController = TextEditingController();

  String selectedRole = "Patient";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050816),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              const SizedBox(height: 20),

              // BACK BUTTON
              GestureDetector(
                onTap: () => Navigator.pop(context),

                child: Container(
                  height: 48,
                  width: 48,

                  decoration: BoxDecoration(
                    color: const Color(0xFF111827),

                    borderRadius: BorderRadius.circular(16),
                  ),

                  child: const Icon(
                    Icons.arrow_back_ios_new_rounded,

                    color: Colors.white,

                    size: 20,
                  ),
                ),
              ),

              const SizedBox(height: 35),

              // TITLE
              const Text(
                "Create Account",

                style: TextStyle(
                  color: Colors.white,

                  fontSize: 34,

                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                "Create your healthcare account securely.",

                style: TextStyle(
                  color: Colors.white.withOpacity(0.65),

                  fontSize: 16,

                  height: 1.6,
                ),
              ),

              const SizedBox(height: 40),

              // ROLE
              const Text(
                "I am a...",

                style: TextStyle(color: Colors.white70, fontSize: 15),
              ),

              const SizedBox(height: 18),

              Row(
                children: [
                  // PATIENT
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedRole = "Patient";
                        });
                      },

                      child: roleCard(
                        title: "Patient",

                        subtitle: "Manage your health",

                        icon: Icons.person_rounded,

                        isSelected: selectedRole == "Patient",
                      ),
                    ),
                  ),

                  const SizedBox(width: 16),

                  // DOCTOR
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedRole = "Doctor";
                        });
                      },

                      child: roleCard(
                        title: "Doctor",

                        subtitle: "Manage patients",

                        icon: Icons.medical_services_rounded,

                        isSelected: selectedRole == "Doctor",
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 35),

              buildField(
                label: "Full Name",

                hint: "Enter your full name",

                icon: Icons.person_outline_rounded,

                controller: nameController,
              ),

              const SizedBox(height: 22),

              buildField(
                label: "Email",

                hint: "Enter your email",

                icon: Icons.email_outlined,

                controller: emailController,
              ),

              const SizedBox(height: 22),

              buildField(
                label: "Phone Number",

                hint: "Enter your phone number",

                icon: Icons.phone_outlined,

                controller: phoneController,
              ),

              const SizedBox(height: 22),

              // PASSWORD
              const Text(
                "Password",

                style: TextStyle(color: Colors.white70, fontSize: 15),
              ),

              const SizedBox(height: 10),

              TextField(
                controller: passwordController,

                obscureText: obscurePassword,

                style: const TextStyle(color: Colors.white),

                decoration: InputDecoration(
                  hintText: "Enter password",

                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),

                  filled: true,

                  fillColor: const Color(0xFF111827),

                  prefixIcon: const Icon(
                    Icons.lock_outline_rounded,

                    color: Colors.white70,
                  ),

                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        obscurePassword = !obscurePassword;
                      });
                    },

                    icon: Icon(
                      obscurePassword ? Icons.visibility_off : Icons.visibility,

                      color: Colors.white70,
                    ),
                  ),

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),

                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // REGISTER BUTTON
              SizedBox(
                width: double.infinity,

                height: 60,

                child: ElevatedButton(
                  onPressed: () async {
                    try {
                      // CREATE USER MODEL
                      final user = UserModel(
                        fullName: nameController.text.trim(),

                        email: emailController.text.trim(),

                        phone: phoneController.text.trim(),

                        role: selectedRole,
                      );
  
                      // AUTH REGISTER
                      final authResponse = await SupabaseService.client.auth
                          .signUp(
                            email: user.email,

                            password: passwordController.text.trim(),
                          );

                      final authUser = authResponse.user;

                      if (authUser != null) {
                        // SAVE USER DATA
                        await SupabaseService.client.from('users').insert({
                          'auth_id': authUser.id,

                          ...user.toMap(),
                        });

                        // LOGIN
                        await SupabaseService.client.auth.signInWithPassword(
                          email: user.email,

                          password: passwordController.text.trim(),
                        );

                        if (!mounted) return;

                        Navigator.pushReplacement(
                          context,

                          MaterialPageRoute(builder: (_) => const AuthGate()),
                        );
                      }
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
                    backgroundColor: const Color(0xFF2563EB),

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),

                  child: const Text(
                    "Create Account",

                    style: TextStyle(
                      color: Colors.white,

                      fontSize: 18,

                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // LOGIN
              Row(
                mainAxisAlignment: MainAxisAlignment.center,

                children: [
                  Text(
                    "Already have an account? ",

                    style: TextStyle(color: Colors.white.withOpacity(0.6)),
                  ),

                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,

                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    },

                    child: const Text(
                      "Login",

                      style: TextStyle(
                        color: Color(0xFF60A5FA),

                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget roleCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),

      height: 130,

      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF111827),

        borderRadius: BorderRadius.circular(24),

        border: Border.all(
          color: isSelected ? Colors.blueAccent : Colors.white10,

          width: 1.5,
        ),
      ),

      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,

        children: [
          Icon(icon, color: Colors.white, size: 34),

          const SizedBox(height: 12),

          Text(
            title,

            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            subtitle,

            textAlign: TextAlign.center,

            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget buildField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(
          label,

          style: const TextStyle(color: Colors.white70, fontSize: 15),
        ),

        const SizedBox(height: 10),

        TextField(
          controller: controller,

          style: const TextStyle(color: Colors.white),

          decoration: InputDecoration(
            hintText: hint,

            hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),

            filled: true,

            fillColor: const Color(0xFF111827),

            prefixIcon: Icon(icon, color: Colors.white70),

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),

              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}
