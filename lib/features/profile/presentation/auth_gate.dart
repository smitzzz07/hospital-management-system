import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../dashboard/presentation/doctor_dashboard_screen.dart';
import '../../dashboard/presentation/patient_dashboard_screen.dart';

import 'complete_profile_screen.dart';
import 'doctor_complete_profile_screen.dart';

class AuthGate extends StatefulWidget {

  const AuthGate({
    super.key,
  });

  @override
  State<AuthGate> createState() =>
      _AuthGateState();
}

class _AuthGateState
    extends State<AuthGate> {

  @override
  void initState() {

    super.initState();

    checkProfile();
  }

  Future<void> checkProfile()
  async {

    final authUser =
        Supabase.instance.client
            .auth.currentUser;

    if (authUser == null) {
      return;
    }

    try {

      final userData =
          await Supabase.instance.client
              .from('users')
              .select()
              .eq(
                'auth_id',
                authUser.id,
              )
              .single();

      final role =
          userData['role'];

      // ======================
      // PATIENT FLOW
      // ======================

      if (role == "Patient") {

        final patientData =
            await Supabase
                .instance.client
                .from('patients')
                .select()
                .eq(
                  'user_id',
                  userData['id'],
                )
                .maybeSingle();

        if (!mounted) return;

        // COMPLETE PROFILE
        if (patientData == null) {

          Navigator.pushReplacement(
            context,

            MaterialPageRoute(
              builder: (_) =>
                  const CompleteProfileScreen(),
            ),
          );
        }

        // DASHBOARD
        else {

          Navigator.pushReplacement(
            context,

            MaterialPageRoute(
              builder: (_) =>
                  const PatientDashboardScreen(),
            ),
          );
        }
      }

      // ======================
      // DOCTOR FLOW
      // ======================

      else if (role == "Doctor") {

        final doctorData =
            await Supabase
                .instance.client
                .from('doctors')
                .select()
                .eq(
                  'user_id',
                  userData['id'],
                )
                .maybeSingle();

        if (!mounted) return;

        // COMPLETE PROFILE
        if (doctorData == null) {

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
                        "",

                phone:
                    userData['phone'] ??
                        "",
              ),
            ),
          );
        }

        // DASHBOARD
        else {

          Navigator.pushReplacement(
            context,

            MaterialPageRoute(
              builder: (_) =>
                  const DoctorDashboardScreen(),
            ),
          );
        }
      }
    }

    catch (e) {

      debugPrint(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {

    return const Scaffold(
      backgroundColor:
          Color(0xff0F172A),

      body: Center(
        child:
            CircularProgressIndicator(),
      ),
    );
  }
}