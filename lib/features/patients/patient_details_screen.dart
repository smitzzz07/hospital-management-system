import 'package:flutter/material.dart';

class PatientDetailsScreen extends StatelessWidget {

  final Map<String, dynamic> patient;

  const PatientDetailsScreen({
    super.key,
    required this.patient,
  });

  Widget infoBox(
    String title,
    String value,
  ) {

    return Container(
      width: double.infinity,

      margin: const EdgeInsets.only(
        bottom: 18,
      ),

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),

        borderRadius:
            BorderRadius.circular(22),

        border: Border.all(
          color: Colors.white10,
        ),
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          Text(
            title,

            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            value,

            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              height: 1.5,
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

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [

              // BACK BUTTON
              Row(
                children: [

                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },

                    child: Container(
                      padding:
                          const EdgeInsets.all(12),

                      decoration: BoxDecoration(
                        color: Colors.white10,

                        borderRadius:
                            BorderRadius.circular(
                                16),
                      ),

                      child: const Icon(
                        Icons.arrow_back_ios_new,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),

                  const SizedBox(width: 16),

                  const Text(
                    "Patient Details",

                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // PROFILE
              Container(
                width: double.infinity,

                padding: const EdgeInsets.all(22),

                decoration: BoxDecoration(
                  borderRadius:
                      BorderRadius.circular(28),

                  gradient: const LinearGradient(
                    colors: [
                      Color(0xff2563EB),
                      Color(0xff1E40AF),
                    ],
                  ),
                ),

                child: Column(
                  children: [

                    const CircleAvatar(
                      radius: 42,

                      backgroundColor:
                          Colors.white24,

                      child: Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 42,
                      ),
                    ),

                    const SizedBox(height: 16),

                    Text(
                      patient['name'],

                      textAlign: TextAlign.center,

                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      "Age : ${patient['age']}",

                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              infoBox(
                "Problem Description",
                patient['problem'],
              ),

              infoBox(
                "Reports",
                patient['report']
                    ? "Medical reports uploaded"
                    : "No reports available",
              ),

              infoBox(
                "Doctor Notes",
                patient['notes'],
              ),

              // PRESCRIPTION
              Container(
                width: double.infinity,

                padding: const EdgeInsets.all(20),

                decoration: BoxDecoration(
                  color:
                      Colors.green.withOpacity(
                          0.08),

                  borderRadius:
                      BorderRadius.circular(24),

                  border: Border.all(
                    color:
                        Colors.green.withOpacity(
                            0.3),
                  ),
                ),

                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [

                    Row(
                      children: [

                        Container(
                          padding:
                              const EdgeInsets
                                  .all(12),

                          decoration:
                              BoxDecoration(
                            color: Colors.green
                                .withOpacity(
                                    0.15),

                            borderRadius:
                                BorderRadius
                                    .circular(
                                        14),
                          ),

                          child: const Icon(
                            Icons.medical_services,
                            color: Colors.green,
                          ),
                        ),

                        const SizedBox(width: 14),

                        const Expanded(
                          child: Text(
                            "Prescription",

                            style: TextStyle(
                              color:
                                  Colors.white,
                              fontSize: 20,
                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    const Text(
                      "• Paracetamol 500mg\n\n"
                      "• Vitamin C Tablets\n\n"
                      "• Drink More Water\n\n"
                      "• Take Proper Rest\n\n"
                      "• Follow-up after 7 days",

                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        height: 1.7,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,

                child: ElevatedButton.icon(
                  onPressed: () {},

                  icon: const Icon(
                    Icons.add,
                  ),

                  label: const Text(
                    "Add Prescription",
                  ),

                  style:
                      ElevatedButton.styleFrom(
                    backgroundColor:
                        Colors.green,

                    padding:
                        const EdgeInsets
                            .symmetric(
                      vertical: 16,
                    ),

                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius
                              .circular(
                                  18),
                    ),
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