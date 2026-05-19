import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'patient_details_screen.dart';
import '../../../widgets/custom_topbar.dart';
import '../../../widgets/doctor_bottom_navbar.dart';

class DoctorPatientsScreen extends StatefulWidget {
  const DoctorPatientsScreen({super.key});

  @override
  State<DoctorPatientsScreen> createState() =>
      _DoctorPatientsScreenState();
}

class _DoctorPatientsScreenState
    extends State<DoctorPatientsScreen> {

  final TextEditingController
      searchController =
      TextEditingController();

  List<Map<String, dynamic>>
      patients = [];

  List<Map<String, dynamic>>
      filteredPatients = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    getPatients();
  }

  Future<void> getPatients() async {

    try {

      final authUser =
          Supabase.instance.client
              .auth.currentUser;

      if (authUser == null) {
        return;
      }

      // USER
      final userData =
          await Supabase.instance.client
              .from('users')
              .select()
              .eq(
                'auth_id',
                authUser.id,
              )
              .single();

      // DOCTOR
      final doctor =
          await Supabase.instance.client
              .from('doctors')
              .select()
              .eq(
                'user_id',
                userData['id'],
              )
              .single();

      // APPOINTMENTS
      final appointments =
          await Supabase.instance.client
              .from('appointments')
              .select()
              .eq(
                'doctor_id',
                doctor['id'],
              );

      List<Map<String, dynamic>>
    loadedPatients = [];

Set patientIds = {};

for (var appointment
    in appointments) {

  final patientId =
      appointment['patient_id'];

  // SKIP DUPLICATE PATIENT
  if (patientIds.contains(
      patientId)) {

    continue;
  }

  patientIds.add(patientId);

  final patient =
      await Supabase.instance.client
          .from('patients')
          .select()
          .eq(
            'id',
            patientId,
          )
          .maybeSingle();

  if (patient != null) {

    loadedPatients.add({

      "id":
          patient['id'],

      "name":
          patient[
                  'full_name'] ??
              "",

      "age":
          patient['dob'] !=
                  null

              ? calculateAge(
                  patient['dob'])
              : "0",

      "problem":
          appointment[
                  'reason'] ??
              "General Checkup",

      "report":
          true,

      "notes":
          appointment[
                  'doctor_notes'] ??
              "No notes available",

      "gender":
          patient['gender'] ??
              "",

      "blood_group":
          patient[
                  'blood_group'] ??
              "",

      "address":
          patient['address'] ??
              "",

      "height":
          patient['height']
                  ?.toString() ??
              "",

      "weight":
          patient['weight']
                  ?.toString() ??
              "",
    });
  }
}

      if (!mounted) return;

      setState(() {

        patients =
            loadedPatients;

        filteredPatients =
            loadedPatients;

        isLoading = false;
      });

    } catch (e) {

      debugPrint(
        "PATIENT ERROR => $e",
      );

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  String calculateAge(
    String dob,
  ) {

    try {

      final birthDate =
          DateTime.parse(dob);

      final today =
          DateTime.now();

      int age =
          today.year -
              birthDate.year;

      if (today.month <
              birthDate.month ||
          (today.month ==
                  birthDate.month &&
              today.day <
                  birthDate.day)) {

        age--;
      }

      return age.toString();

    } catch (e) {

      return "0";
    }
  }

  void searchPatients(
    String value,
  ) {

    setState(() {

      filteredPatients = patients
          .where(
            (patient) => patient[
                    'name']
                .toString()
                .toLowerCase()
                .contains(
                  value.toLowerCase(),
                ),
          )
          .toList();
    });
  }

  Widget patientCard(
      Map<String, dynamic>
          patient) {

    return GestureDetector(
      onTap: () {

        Navigator.push(
          context,

          MaterialPageRoute(
            builder: (_) =>
                PatientDetailsScreen(
              patient: patient,
            ),
          ),
        );
      },

      child: Container(
        margin:
            const EdgeInsets.only(
                bottom: 16),

        padding:
            const EdgeInsets.all(
                16),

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

        child: Row(
          children: [

            const CircleAvatar(
              radius: 26,

              backgroundColor:
                  Colors.white24,

              child: Icon(
                Icons.person,
                color: Colors.white,
              ),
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
                    patient['name'],

                    maxLines: 1,

                    overflow:
                        TextOverflow
                            .ellipsis,

                    style:
                        const TextStyle(
                      color:
                          Colors.white,

                      fontSize: 16,

                      fontWeight:
                          FontWeight
                              .bold,
                    ),
                  ),

                  const SizedBox(
                      height: 4),

                  Text(
                    patient['problem'],

                    maxLines: 1,

                    overflow:
                        TextOverflow
                            .ellipsis,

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

            const SizedBox(
                width: 10),

            Container(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),

              decoration:
                  BoxDecoration(
                color: Colors.green
                    .withOpacity(
                        0.15),

                borderRadius:
                    BorderRadius.circular(
                        14),
              ),

              child: const Text(
                "View",

                style: TextStyle(
                  color:
                      Colors.green,

                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(
      BuildContext context) {

    return Scaffold(
      backgroundColor:
          const Color(0xff081018),

      bottomNavigationBar:
          DoctorBottomNavbar(
        currentIndex: 2,

        onTap: (index) {},
        ),

      body: SafeArea(
        child: Padding(
          padding:
              const EdgeInsets.all(
                  16),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment
                    .start,

            children: [

              const CustomTopBar(
                title:
                    "MediCare HMS",
              ),

              const SizedBox(
                  height: 28),

              const Text(
                "Patients",

                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(
                  height: 8),

              const Text(
                "All connected patients",

                style: TextStyle(
                  color:
                      Colors.white70,
                  fontSize: 14,
                ),
              ),

              const SizedBox(
                  height: 24),

              TextField(
                controller:
                    searchController,

                onChanged:
                    searchPatients,

                style:
                    const TextStyle(
                  color: Colors.white,
                ),

                decoration:
                    InputDecoration(
                  hintText:
                      "Search patient...",

                  hintStyle:
                      const TextStyle(
                    color:
                        Colors.white54,
                  ),

                  prefixIcon:
                      const Icon(
                    Icons.search,
                    color:
                        Colors.white70,
                  ),

                  filled: true,

                  fillColor:
                      Colors.white10,

                  border:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(
                            18),

                    borderSide:
                        BorderSide.none,
                  ),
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

                    : filteredPatients
                            .isEmpty

                        ? const Center(
                            child: Text(
                              "No Patients Found",

                              style: TextStyle(
                                color:
                                    Colors.white,
                              ),
                            ),
                          )

                        : RefreshIndicator(
                            onRefresh:
                                getPatients,

                            child:
                                ListView.builder(

                              itemCount:
                                  filteredPatients
                                      .length,

                              itemBuilder:
                                  (context,
                                      index) {

                                return patientCard(
                                  filteredPatients[
                                      index],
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