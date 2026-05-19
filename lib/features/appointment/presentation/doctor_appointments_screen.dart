import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../widgets/custom_topbar.dart';
import '../../../widgets/doctor_bottom_navbar.dart';

class DoctorAppointmentsScreen extends StatefulWidget {
  const DoctorAppointmentsScreen({super.key});

  @override
  State<DoctorAppointmentsScreen> createState() =>
      _DoctorAppointmentsScreenState();
}

class _DoctorAppointmentsScreenState
    extends State<DoctorAppointmentsScreen> {

  List appointments = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    getAppointments();
  }

  Future<void> getAppointments() async {

    try {

      final authUser =
          Supabase.instance.client.auth.currentUser;

      if (authUser == null) {
        return;
      }

      final userData =
          await Supabase.instance.client
              .from('users')
              .select()
              .eq(
                'auth_id',
                authUser.id,
              )
              .single();

      final doctor =
          await Supabase.instance.client
              .from('doctors')
              .select()
              .eq(
                'user_id',
                userData['id'],
              )
              .single();

      final response =
          await Supabase.instance.client
              .from('appointments')
              .select()
              .eq(
                'doctor_id',
                doctor['id'],
              )
              .order(
                'created_at',
                ascending: false,
              );

      List updatedAppointments = [];

      for (var appointment in response) {

        final patient =
            await Supabase.instance.client
                .from('patients')
                .select()
                .eq(
                  'id',
                  appointment['patient_id'],
                )
                .maybeSingle();

        appointment['patient_data'] =
            patient;

        updatedAppointments
            .add(appointment);
      }

      if (!mounted) return;

      setState(() {

        appointments =
            updatedAppointments;

        isLoading = false;
      });

    } catch (e) {

      debugPrint(
        "APPOINTMENT ERROR => $e",
      );

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> updateStatus(
    dynamic appointmentId,
    String status,
  ) async {

    try {

      await Supabase.instance.client
          .from('appointments')
          .update({

        "status": status,

      }).eq(
        'id',
        appointmentId,
      );

      ScaffoldMessenger.of(context)
          .showSnackBar(

        SnackBar(
          backgroundColor:
              status == 'accepted'
                  ? Colors.green
                  : Colors.red,

          content: Text(
            "Appointment $status",
          ),
        ),
      );

      await getAppointments();

    } catch (e) {

      debugPrint(
        "STATUS UPDATE ERROR => $e",
      );
    }
  }

  String formatDate(
    String? date,
  ) {

    if (date == null) {
      return "";
    }

    try {

      final parsed =
          DateTime.parse(date);

      return DateFormat(
        'dd MMM yyyy',
      ).format(parsed);

    } catch (e) {

      return date;
    }
  }

  Widget appointmentCard(
    Map appointment,
  ) {

    final patient =
        appointment['patient_data'];

    final status =
        appointment['status']
            .toString()
            .toLowerCase();

    Color statusColor =
        Colors.orange;

    if (status == 'accepted') {
      statusColor = Colors.green;
    }

    if (status == 'rejected') {
      statusColor = Colors.red;
    }

    return Container(
      margin:
          const EdgeInsets.only(
        bottom: 18,
      ),

      padding:
          const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color:
            Colors.white.withOpacity(
                0.05),

        borderRadius:
            BorderRadius.circular(
                24),

        border: Border.all(
          color: Colors.white10,
        ),
      ),

      child: Column(
        children: [

          Row(
            children: [

              CircleAvatar(
                radius: 28,

                backgroundColor:
                    Colors.blue.shade200,

                backgroundImage:
                    patient != null &&
                            patient[
                                    'profile_image'] !=
                                null
                        ? NetworkImage(
                            patient[
                                'profile_image'],
                          )
                        : null,

                child: patient == null ||
                        patient[
                                'profile_image'] ==
                            null

                    ? const Icon(
                        Icons.person,
                        color:
                            Colors.white,
                        size: 30,
                      )

                    : null,
              ),

              const SizedBox(
                  width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,

                  children: [

                    Text(
                      patient?[
                              'full_name'] ??
                          "Patient",

                      style:
                          const TextStyle(
                        color:
                            Colors.white,

                        fontSize: 17,

                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const SizedBox(
                        height: 5),

                    Text(
                      appointment[
                              'reason'] ??
                          "General Consultation",

                      style:
                          const TextStyle(
                        color:
                            Colors.white70,

                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),

                decoration:
                    BoxDecoration(
                  color:
                      statusColor.withOpacity(
                          0.15),

                  borderRadius:
                      BorderRadius.circular(
                          14),
                ),

                child: Text(
                  status.toUpperCase(),

                  style: TextStyle(
                    color:
                        statusColor,

                    fontWeight:
                        FontWeight.bold,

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
                  padding:
                      const EdgeInsets.all(
                          14),

                  decoration:
                      BoxDecoration(
                    color:
                        Colors.white10,

                    borderRadius:
                        BorderRadius.circular(
                            16),
                  ),

                  child: Column(
                    children: [

                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment
                                .center,

                        children: [

                          const Icon(
                            Icons.calendar_month,

                            color:
                                Colors.white70,

                            size: 18,
                          ),

                          const SizedBox(
                              width: 8),

                          Text(
                            formatDate(
                              appointment[
                                  'appointment_date'],
                            ),

                            style:
                                const TextStyle(
                              color:
                                  Colors.white,

                              fontWeight:
                                  FontWeight.w600,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(
                          height: 10),

                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment
                                .center,

                        children: [

                          const Icon(
                            Icons.access_time,

                            color:
                                Colors.white70,

                            size: 18,
                          ),

                          const SizedBox(
                              width: 8),

                          Text(
                            appointment[
                                    'appointment_time'] ??
                                "",

                            style:
                                const TextStyle(
                              color:
                                  Colors.white,

                              fontWeight:
                                  FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          if (status == 'pending')

            Row(
              children: [

                Expanded(
                  child:
                      ElevatedButton(
                    onPressed: () async {

                      await updateStatus(
                        appointment['id'],
                        'accepted',
                      );
                    },

                    style:
                        ElevatedButton.styleFrom(
                      backgroundColor:
                          Colors.green,

                      padding:
                          const EdgeInsets.symmetric(
                        vertical: 14,
                      ),

                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(
                                16),
                      ),
                    ),

                    child: const Text(
                      'Accept',

                      style: TextStyle(
                        color:
                            Colors.white,
                      ),
                    ),
                  ),
                ),

                const SizedBox(
                    width: 14),

                Expanded(
                  child:
                      ElevatedButton(
                    onPressed: () async {

                      await updateStatus(
                        appointment['id'],
                        'rejected',
                      );
                    },

                    style:
                        ElevatedButton.styleFrom(
                      backgroundColor:
                          Colors.red,

                      padding:
                          const EdgeInsets.symmetric(
                        vertical: 14,
                      ),

                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(
                                16),
                      ),
                    ),

                    child: const Text(
                      'Reject',

                      style: TextStyle(
                        color:
                            Colors.white,
                      ),
                    ),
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
      backgroundColor:
          const Color(0xff081018),

      bottomNavigationBar:
          DoctorBottomNavbar(
        currentIndex: 1,

        onTap: (index) {

          if (index == 0) {
            Navigator.pop(context);
          }
        },
      ),

      body: SafeArea(
        child: Padding(
          padding:
              const EdgeInsets.all(16),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment
                    .start,

            children: [

              const CustomTopBar(
                title:
                    'MediCare HMS',
              ),

              const SizedBox(
                  height: 28),

              const Text(
                'Appointments',

                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Manage all patient appointments.',

                style: TextStyle(
                  color:
                      Colors.white70,
                  fontSize: 14,
                ),
              ),

              const SizedBox(
                  height: 24),

              Expanded(

                child: isLoading

                    ? const Center(
                        child:
                            CircularProgressIndicator(),
                      )

                    : appointments.isEmpty

                        ? const Center(
                            child: Text(
                              "No Appointments Found",

                              style: TextStyle(
                                color:
                                    Colors.white,
                              ),
                            ),
                          )

                        : RefreshIndicator(
                            onRefresh:
                                getAppointments,

                            child:
                                ListView.builder(

                              itemCount:
                                  appointments.length,

                              itemBuilder:
                                  (context,
                                      index) {

                                return appointmentCard(
                                  appointments[index],
                                );
                              },
                            ),
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}