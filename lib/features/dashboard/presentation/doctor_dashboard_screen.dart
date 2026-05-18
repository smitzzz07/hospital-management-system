import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../appointment/presentation/doctor_appointments_screen.dart';
import '../../patients/doctor_patients_screen.dart';

import '../../../widgets/custom_topbar.dart';
import '../../../widgets/doctor_bottom_navbar.dart';

class DoctorDashboardScreen
    extends StatefulWidget {

  const DoctorDashboardScreen({
    super.key,
  });

  @override
  State<DoctorDashboardScreen>
      createState() =>
          _DoctorDashboardScreenState();
}

class _DoctorDashboardScreenState
    extends State<
        DoctorDashboardScreen> {

  final supabase =
      Supabase.instance.client;

  bool isLoading = true;

  Map<String, dynamic>? doctor;

  List appointments = [];

  List patients = [];

  int totalPatients = 0;

  int totalReports = 0;

  int totalAppointments = 0;

  @override
  void initState() {

    super.initState();

    fetchDashboardData();
  }

  Future<void> fetchDashboardData()
  async {

    try {

      final authUser =
          supabase.auth.currentUser;

      if (authUser == null) return;

      // USER
      final userData =
          await supabase
              .from('users')
              .select()
              .eq(
                'auth_id',
                authUser.id,
              )
              .single();

      // DOCTOR
      final doctorData =
          await supabase
              .from('doctors')
              .select()
              .eq(
                'user_id',
                userData['id'],
              )
              .single();

      // APPOINTMENTS
      final appointmentData =
          await supabase
              .from('appointments')
              .select('''
                *,
                patients (
                  full_name
                )
              ''')
              .eq(
                'doctor_id',
                doctorData['id'],
              );

      // REPORTS
      final reportData =
          await supabase
              .from('lab_reports')
              .select();

      // UNIQUE PATIENTS
      final patientIds =
          appointmentData
              .map(
                (e) =>
                    e['patient_id'],
              )
              .toSet()
              .toList();

      setState(() {

        doctor = doctorData;

        appointments =
            appointmentData;

        totalAppointments =
            appointmentData.length;

        totalPatients =
            patientIds.length;

        totalReports =
            reportData.length;

        isLoading = false;
      });
    }

    catch (e) {

      debugPrint(e.toString());

      setState(() {
        isLoading = false;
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
      padding: const EdgeInsets.all(
          14),

      decoration: BoxDecoration(
        color:
            Colors.white.withOpacity(
                0.06),

        borderRadius:
            BorderRadius.circular(
                22),
      ),

      child: Column(
        mainAxisAlignment:
            MainAxisAlignment.center,

        children: [

          Container(
            padding:
                const EdgeInsets.all(
                    12),

            decoration: BoxDecoration(
              color: color.withOpacity(
                  0.18),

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

            textAlign:
                TextAlign.center,

            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget patientTile(
    String name,
    String issue,
    String time,
  ) {

    return Container(
      margin: const EdgeInsets.only(
          bottom: 14),

      padding: const EdgeInsets.all(
          16),

      decoration: BoxDecoration(
        color:
            Colors.white.withOpacity(
                0.05),

        borderRadius:
            BorderRadius.circular(
                20),
      ),

      child: Row(
        children: [

          const CircleAvatar(
            radius: 24,

            backgroundColor:
                Colors.white24,

            child: Icon(
              Icons.person,
              color: Colors.white,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,

              children: [

                Text(
                  name,

                  maxLines: 1,

                  overflow:
                      TextOverflow
                          .ellipsis,

                  style:
                      const TextStyle(
                    color:
                        Colors.white,

                    fontWeight:
                        FontWeight.bold,

                    fontSize: 15,
                  ),
                ),

                const SizedBox(
                    height: 4),

                Text(
                  issue,

                  maxLines: 2,

                  overflow:
                      TextOverflow
                          .ellipsis,

                  style:
                      const TextStyle(
                    color:
                        Colors.white70,

                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Text(
            time,

            style: const TextStyle(
              color: Colors.green,
              fontWeight:
                  FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget actionCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    Widget page,
  ) {

    return GestureDetector(
      onTap: () {

        Navigator.push(
          context,

          MaterialPageRoute(
            builder: (_) => page,
          ),
        );
      },

      child: Container(
        decoration: BoxDecoration(
          borderRadius:
              BorderRadius.circular(
                  24),

          gradient: LinearGradient(
            colors: [

              color.withOpacity(
                  0.22),

              color.withOpacity(
                  0.08),
            ],
          ),
        ),

        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,

          children: [

            CircleAvatar(
              radius: 24,

              backgroundColor:
                  Colors.white10,

              child: Icon(
                icon,
                color: Colors.white,
                size: 24,
              ),
            ),

            const SizedBox(height: 12),

            Padding(
              padding:
                  const EdgeInsets
                      .symmetric(
                horizontal: 6,
              ),

              child: Text(
                title,

                textAlign:
                    TextAlign.center,

                maxLines: 2,

                overflow:
                    TextOverflow
                        .ellipsis,

                style:
                    const TextStyle(
                  color:
                      Colors.white,

                  fontWeight:
                      FontWeight.bold,

                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor:
          const Color(0xff081018),

      bottomNavigationBar:
          DoctorBottomNavbar(
        currentIndex: 0,
        onTap: (index) {},
      ),

      body: isLoading

          ? const Center(
              child:
                  CircularProgressIndicator(),
            )

          : SafeArea(
              child:
                  SingleChildScrollView(
                padding:
                    const EdgeInsets
                        .all(16),

                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,

                  children: [

                    CustomTopBar(
                      title:
                          "MediCare HMS",

                      
                    ),

                    const SizedBox(
                        height: 24),

                    // HEADER
                    Container(
                      width:
                          double.infinity,

                      padding:
                          const EdgeInsets
                              .all(22),

                      decoration:
                          BoxDecoration(
                        borderRadius:
                            BorderRadius
                                .circular(
                                    28),

                        gradient:
                            const LinearGradient(
                          colors: [
                            Color(
                                0xff16A34A),
                            Color(
                                0xff15803D),
                          ],
                        ),
                      ),

                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,

                        children: [

                          const Text(
                            'Today Schedule',

                            style:
                                TextStyle(
                              color: Colors
                                  .white70,

                              fontSize: 14,
                            ),
                          ),

                          const SizedBox(
                              height: 12),

                          Text(
                            '$totalAppointments Appointments',

                            style:
                                const TextStyle(
                              color:
                                  Colors
                                      .white,

                              fontSize: 34,

                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),

                          const SizedBox(
                              height: 8),

                          const Text(
                            'Realtime doctor dashboard connected with Supabase.',

                            style:
                                TextStyle(
                              color:
                                  Colors
                                      .white,

                              height: 1.5,

                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(
                        height: 22),

                    SizedBox(
                      height: 145,

                      child: Row(
                        children: [

                          Expanded(
                            child:
                                statCard(
                              'Patients',

                              totalPatients
                                  .toString(),

                              Icons.people,

                              Colors.blue,
                            ),
                          ),

                          const SizedBox(
                              width: 14),

                          Expanded(
                            child:
                                statCard(
                              'Reports',

                              totalReports
                                  .toString(),

                              Icons.analytics,

                              Colors.orange,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(
                        height: 28),

                    const Text(
                      'Quick Actions',

                      style: TextStyle(
                        color:
                            Colors.white,

                        fontSize: 22,

                        fontWeight:
                            FontWeight
                                .bold,
                      ),
                    ),

                    const SizedBox(
                        height: 18),

                    GridView.count(
                      shrinkWrap: true,

                      physics:
                          const NeverScrollableScrollPhysics(),

                      crossAxisCount:
                          2,

                      crossAxisSpacing:
                          16,

                      mainAxisSpacing:
                          16,

                      childAspectRatio:
                          0.90,

                      children: [

                        actionCard(
                          context,
                          'Appointments',
                          Icons
                              .calendar_month,
                          Colors.green,
                          const DoctorAppointmentsScreen(),
                        ),

                        actionCard(
                          context,
                          'Patients',
                          Icons.people_alt,
                          Colors.blue,
                          const DoctorPatientsScreen(),
                        ),

                        actionCard(
                          context,
                          'Prescriptions',
                          Icons
                              .medical_information,
                          Colors.orange,
                          const DoctorAppointmentsScreen(),
                        ),

                        actionCard(
                          context,
                          'Reports',
                          Icons.description,
                          Colors.red,
                          const DoctorPatientsScreen(),
                        ),
                      ],
                    ),

                    const SizedBox(
                        height: 28),

                    const Text(
                      'Today Patients',

                      style: TextStyle(
                        color:
                            Colors.white,

                        fontSize: 22,

                        fontWeight:
                            FontWeight
                                .bold,
                      ),
                    ),

                    const SizedBox(
                        height: 18),

                    ...appointments
                        .map((appointment) {

                      return patientTile(

                        appointment[
                                'patients']
                            ?[
                                'full_name']
                            ?.toString() ??
                            "Patient",

                        appointment[
                                'reason'] ??
                            "General Checkup",

                        appointment[
                                'appointment_time']
                            ?.toString() ??
                            "",
                      );
                    }).toList(),
                  ],
                ),
              ),
            ),
    );
  }
}