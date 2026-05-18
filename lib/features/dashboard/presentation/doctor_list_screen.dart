import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DoctorListScreen extends StatefulWidget {
  const DoctorListScreen({super.key});

  @override
  State<DoctorListScreen> createState() =>
      _DoctorListScreenState();
}

class _DoctorListScreenState
    extends State<DoctorListScreen> {

  List doctors = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    getDoctors();
  }

  Future<void> getDoctors() async {

    try {

      final response =
          await Supabase.instance.client
              .from('doctors')
              .select();

      setState(() {
        doctors = response;
        isLoading = false;
      });

    } catch (e) {

      setState(() {
        isLoading = false;
      });
    }
  }

  Widget doctorCard(Map doctor) {

    return Container(
      margin: const EdgeInsets.only(
        bottom: 18,
      ),

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white.withOpacity(
            0.05),

        borderRadius:
            BorderRadius.circular(24),

        border: Border.all(
          color: Colors.white10,
        ),
      ),

      child: Column(
        children: [

          Row(
            children: [

              CircleAvatar(
                radius: 34,

                backgroundColor:
                    Colors.blue.shade200,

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
                        size: 34,
                      )
                    : null,
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,

                  children: [

                    Text(
                      "Dr. ${doctor['full_name'] ?? ''}",

                      style:
                          const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      doctor[
                              'specialization'] ??
                          "",

                      style:
                          const TextStyle(
                        color:
                            Colors.blue,
                        fontSize: 14,
                        fontWeight:
                            FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      "${doctor['experience'] ?? 0} Years Experience",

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
            ],
          ),

          const SizedBox(height: 18),

          Container(
            width: double.infinity,

            padding: const EdgeInsets.all(
                14),

            decoration: BoxDecoration(
              color:
                  Colors.white.withOpacity(
                      0.04),

              borderRadius:
                  BorderRadius.circular(
                      16),
            ),

            child: Row(
              children: [

                const Icon(
                  Icons.local_hospital,
                  color: Colors.white70,
                  size: 20,
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    doctor[
                            'hospital_name'] ??
                        "Hospital",

                    style:
                        const TextStyle(
                      color:
                          Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          SizedBox(
            width: double.infinity,
            height: 52,

            child: ElevatedButton(
              onPressed: () {

                ScaffoldMessenger.of(
                        context)
                    .showSnackBar(

                  SnackBar(
                    backgroundColor:
                        Colors.green,

                    content: Text(
                      "Appointment booked with Dr. ${doctor['full_name']}",
                    ),
                  ),
                );
              },

              style:
                  ElevatedButton.styleFrom(
                backgroundColor:
                    Colors.blue,

                shape:
                    RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius
                          .circular(16),
                ),
              ),

              child: const Text(
                "Book Appointment",

                style: TextStyle(
                  color: Colors.white,
                  fontWeight:
                      FontWeight.bold,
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
      backgroundColor:
          const Color(0xff081018),

      appBar: AppBar(
        backgroundColor:
            const Color(0xff081018),

        elevation: 0,

        title: const Text(
          "Doctors",

          style: TextStyle(
            color: Colors.white,
            fontWeight:
                FontWeight.bold,
          ),
        ),
      ),

      body: isLoading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )

          : doctors.isEmpty
              ? const Center(
                  child: Text(
                    "No Doctors Found",

                    style: TextStyle(
                      color:
                          Colors.white,
                    ),
                  ),
                )

              : ListView.builder(
                  padding:
                      const EdgeInsets.all(
                          16),

                  itemCount:
                      doctors.length,

                  itemBuilder:
                      (context, index) {

                    return doctorCard(
                      doctors[index],
                    );
                  },
                ),
    );
  }
}