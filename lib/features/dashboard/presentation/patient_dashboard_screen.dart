import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../widgets/custom_topbar.dart';
import '../../../widgets/custom_bottom_navbar.dart';
import 'doctor_list_screen.dart';

class PatientDashboardScreen extends StatefulWidget {
  const PatientDashboardScreen({super.key});

  @override
  State<PatientDashboardScreen> createState() =>
      _PatientDashboardScreenState();
}

class _PatientDashboardScreenState
    extends State<PatientDashboardScreen> {

  Map<String, dynamic>? appointment;

  bool isLoadingAppointment = true;

  int reportsCount = 0;

  bool isLoadingReports = true;

  @override
  void initState() {
    super.initState();

    getAppointment();

    getReportsCount();
  }

  Future<void> getAppointment() async {

    try {

      final user =
          Supabase.instance.client.auth.currentUser;

      if (user == null) return;

      final userData =
          await Supabase.instance.client
              .from('users')
              .select()
              .eq('auth_id', user.id)
              .single();

      final patient =
          await Supabase.instance.client
              .from('patients')
              .select()
              .eq('user_id', userData['id'])
              .single();

      final response =
          await Supabase.instance.client
              .from('appointments')
              .select('''
                *,
                doctors (
                  full_name,
                  specialization,
                  profile_image
                )
              ''')
              .eq(
                'patient_id',
                patient['id'],
              )
              .order(
                'created_at',
                ascending: false,
              )
              .limit(1)
              .maybeSingle();

      setState(() {

        appointment = response;

        isLoadingAppointment = false;
      });

    } catch (e) {

      setState(() {
        isLoadingAppointment = false;
      });
    }
  }

  Future<void> getReportsCount() async {

    try {

      final user =
          Supabase.instance.client.auth.currentUser;

      if (user == null) return;

      final userData =
          await Supabase.instance.client
              .from('users')
              .select()
              .eq('auth_id', user.id)
              .single();

      final patient =
          await Supabase.instance.client
              .from('patients')
              .select()
              .eq('user_id', userData['id'])
              .single();

      final reports =
          await Supabase.instance.client
              .from('reports')
              .select()
              .eq(
                'patient_id',
                patient['id'],
              );

      setState(() {

        reportsCount = reports.length;

        isLoadingReports = false;
      });

    } catch (e) {

      setState(() {
        isLoadingReports = false;
      });
    }
  }

  Widget statCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {

    return Container(
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),

        borderRadius:
            BorderRadius.circular(22),

        border: Border.all(
          color: Colors.white10,
        ),
      ),

      child: Column(
        mainAxisAlignment:
            MainAxisAlignment.center,

        children: [

          Container(
            padding:
                const EdgeInsets.all(12),

            decoration: BoxDecoration(
              color:
                  color.withOpacity(0.15),

              borderRadius:
                  BorderRadius.circular(
                      16),
            ),

            child: Icon(
              icon,
              color: color,
              size: 24,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            value,

            maxLines: 1,

            overflow:
                TextOverflow.ellipsis,

            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            title,

            textAlign: TextAlign.center,

            maxLines: 2,

            overflow:
                TextOverflow.ellipsis,

            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget featureCard(
    String title,
    String subtitle,
    IconData icon,
    Color color,
  ) {

    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        borderRadius:
            BorderRadius.circular(24),

        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,

          colors: [
            color.withOpacity(0.25),
            color.withOpacity(0.08),
          ],
        ),

        border: Border.all(
          color: Colors.white10,
        ),
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          Container(
            padding:
                const EdgeInsets.all(12),

            decoration: BoxDecoration(
              color:
                  Colors.white.withOpacity(
                      0.08),

              borderRadius:
                  BorderRadius.circular(
                      16),
            ),

            child: Icon(
              icon,
              color: Colors.white,
              size: 24,
            ),
          ),

          const Spacer(),

          Text(
            title,

            maxLines: 1,

            overflow:
                TextOverflow.ellipsis,

            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            subtitle,

            maxLines: 3,

            overflow:
                TextOverflow.ellipsis,

            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget appointmentCard() {

    if (isLoadingAppointment) {

      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child:
              CircularProgressIndicator(),
        ),
      );
    }

    if (appointment == null) {

      return Container(
        margin:
            const EdgeInsets.only(top: 10),

        padding: const EdgeInsets.all(
            20),

        decoration: BoxDecoration(
          color:
              Colors.white.withOpacity(
                  0.06),

          borderRadius:
              BorderRadius.circular(24),
        ),

        child: const Center(
          child: Column(
            children: [

              Icon(
                Icons.calendar_month,
                color: Colors.white54,
                size: 40,
              ),

              SizedBox(height: 12),

              Text(
                "No Appointment Yet",

                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              SizedBox(height: 6),

              Text(
                "Book your first appointment",

                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final doctor =
        appointment!['doctors'];

    return Container(
      margin:
          const EdgeInsets.only(top: 10),

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color:
            Colors.white.withOpacity(
                0.06),

        borderRadius:
            BorderRadius.circular(24),
      ),

      child: Row(
        children: [

          CircleAvatar(
            radius: 26,

            backgroundColor:
                Colors.white24,

            backgroundImage:
                doctor['profile_image'] !=
                        null
                    ? NetworkImage(
                        doctor[
                            'profile_image'],
                      )
                    : null,

            child: doctor[
                        'profile_image'] ==
                    null
                ? const Icon(
                    Icons.person,
                    color: Colors.white,
                  )
                : null,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,

              children: [

                Text(
                  'Dr. ${doctor['full_name']}',

                  maxLines: 1,

                  overflow:
                      TextOverflow
                          .ellipsis,

                  style:
                      const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  doctor[
                          'specialization'] ??
                      '',

                  style:
                      const TextStyle(
                    color:
                        Colors.white70,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  appointment![
                              'appointment_date']
                          ?.toString() ??
                      "",

                  style:
                      const TextStyle(
                    color: Colors.blue,
                    fontWeight:
                        FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Container(
            padding:
                const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),

            decoration: BoxDecoration(
              color:
                  Colors.blue.withOpacity(
                      0.15),

              borderRadius:
                  BorderRadius.circular(
                      12),
            ),

            child: const Text(
              'Join',

              style: TextStyle(
                color: Colors.blue,
                fontWeight:
                    FontWeight.bold,
                fontSize: 13,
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
      backgroundColor:
          const Color(0xff081018),

      bottomNavigationBar:
          CustomBottomNavbar(
        currentIndex: 0,
        onTap: (index) {},
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding:
              const EdgeInsets.all(16),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [

              const CustomTopBar(
                title: "CarePoint",
              ),

              const SizedBox(height: 24),

              Container(
                width: double.infinity,

                padding:
                    const EdgeInsets.all(
                        22),

                decoration: BoxDecoration(
                  borderRadius:
                      BorderRadius.circular(
                          28),

                  gradient:
                      const LinearGradient(
                    colors: [
                      Color(0xff2563EB),
                      Color(0xff1E40AF),
                    ],
                  ),
                ),

                child: const Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,

                  children: [

                    Text(
                      'Your Health Score',

                      style: TextStyle(
                        color:
                            Colors.white70,
                        fontSize: 14,
                      ),
                    ),

                    SizedBox(height: 12),

                    Text(
                      '89%',

                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 48,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 8),

                    Text(
                      'Excellent health condition this month.',

                      style: TextStyle(
                        color: Colors.white,
                        height: 1.5,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              SizedBox(
                height: 150,

                child: Row(
                  children: [

                    Expanded(
                      child: statCard(
                        'Appointments',
                        appointment == null
                            ? '0'
                            : '1',
                        Icons.calendar_month,
                        Colors.blue,
                      ),
                    ),

                    const SizedBox(width: 14),

                    Expanded(
                      child: statCard(
                        'Reports',
                        reportsCount
                            .toString(),
                        Icons.monitor_heart,
                        Colors.red,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              const Text(
                'Upcoming Appointment',

                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              appointmentCard(),

              const SizedBox(height: 28),

              const Text(
                'Healthcare Services',

                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(height: 18),

              GridView.count(
                shrinkWrap: true,

                physics:
                    const NeverScrollableScrollPhysics(),

                crossAxisCount: 2,

                crossAxisSpacing: 16,

                mainAxisSpacing: 16,

                childAspectRatio: 0.78,

                children: [

                  GestureDetector(
                    onTap: () {

                      Navigator.push(
                        context,

                        MaterialPageRoute(
                          builder: (_) =>
                              const DoctorListScreen(),
                        ),
                      );
                    },

                    child: featureCard(
                      'Doctors',
                      'Find specialist doctors instantly.',
                      Icons.medical_services,
                      Colors.green,
                    ),
                  ),

                  featureCard(
                    'Reports',
                    'Access medical records and reports.',
                    Icons.description,
                    Colors.orange,
                  ),

                  featureCard(
                    'Medicines',
                    'Track prescriptions and medicines.',
                    Icons.medication,
                    Colors.purple,
                  ),

                  featureCard(
                    'Emergency',
                    'Emergency help and ambulance support.',
                    Icons.emergency,
                    Colors.red,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}