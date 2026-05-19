import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../dashboard/presentation/doctor_dashboard_screen.dart';
import '../../dashboard/presentation/patient_dashboard_screen.dart';

import 'complete_profile_screen.dart';
import 'doctor_complete_profile_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() =>
      _AuthGateState();
}

class _AuthGateState
    extends State<AuthGate> {

  @override
  void initState() {
    super.initState();

    checkUser();
  }

  Future<void> checkUser() async {

    final user =
        Supabase.instance.client.auth.currentUser;

    if (user == null) return;

    try {

      final userData =
          await Supabase.instance.client
              .from('users')
              .select()
              .eq(
                'auth_id',
                user.id,
              )
              .maybeSingle();

      if (userData == null) {

        debugPrint(
          "USER DATA NOT FOUND",
        );

        return;
      }

      final role =
          userData['role']
              .toString()
              .toLowerCase();

      final userId =
          userData['id'];

      debugPrint(
        "ROLE => $role",
      );

      debugPrint(
        "USER ID => $userId",
      );

      // =========================
      // DOCTOR
      // =========================
      if (role == 'doctor') {

        final doctor =
            await Supabase.instance.client
                .from('doctors')
                .select()
                .eq(
                  'user_id',
                  userId,
                )
                .maybeSingle();

        debugPrint(
          "DOCTOR => $doctor",
        );

        // PROFILE EXISTS
        if (doctor != null) {

          if (!mounted) return;

          Navigator.pushReplacement(
            context,

            MaterialPageRoute(
              builder: (_) =>
                  const DoctorDashboardScreen(),
            ),
          );

          return;
        }

        // PROFILE NOT EXISTS
        if (!mounted) return;

        Navigator.pushReplacement(
          context,

          MaterialPageRoute(
            builder: (_) =>
                DoctorCompleteProfileScreen(

              fullName:
                  userData['full_name'] ??
                      "",

              email:
                  userData['email'] ??
                      user.email ??
                      "",

              phone:
                  userData['phone'] ??
                      "",
            ),
          ),
        );

        return;
      }

      // =========================
      // PATIENT
      // =========================
      final patient =
          await Supabase.instance.client
              .from('patients')
              .select()
              .eq(
                'user_id',
                userId,
              )
              .maybeSingle();

      debugPrint(
        "PATIENT => $patient",
      );

      // PROFILE EXISTS
      if (patient != null) {

        if (!mounted) return;

        Navigator.pushReplacement(
          context,

          MaterialPageRoute(
            builder: (_) =>
                const PatientDashboardScreen(),
          ),
        );

        return;
      }

      // PROFILE NOT EXISTS
      if (!mounted) return;

      Navigator.pushReplacement(
        context,

        MaterialPageRoute(
          builder: (_) =>
              CompleteProfileScreen(

            fullName:
                userData['full_name'] ??
                    "",

            email:
                userData['email'] ??
                    user.email ??
                    "",

            phone:
                userData['phone'] ??
                    "",
          ),
        ),
      );

    } catch (e) {

      debugPrint(
        "AUTH GATE ERROR => $e",
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    return const Scaffold(
      backgroundColor:
          Color(0xff081018),

      body: Center(
        child:
            CircularProgressIndicator(),
      ),
    );
  }
}