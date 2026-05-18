import 'package:flutter/material.dart';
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
      searchController = TextEditingController();

  List<Map<String, dynamic>> patients = [

    {
      "name": "John Smith",
      "age": "28",
      "problem": "Chest Pain",
      "report": true,
      "notes":
          "Patient should avoid stress and continue medicines.",
    },

    {
      "name": "Emma Watson",
      "age": "31",
      "problem": "Routine Checkup",
      "report": false,
      "notes":
          "Healthy condition. Recommended yearly checkup.",
    },

    {
      "name": "Michael Brown",
      "age": "42",
      "problem": "Diabetes",
      "report": true,
      "notes":
          "Need strict sugar control and proper diet.",
    },

    {
      "name": "Sophia Taylor",
      "age": "25",
      "problem": "Fever",
      "report": false,
      "notes":
          "Prescribed antibiotics for 5 days.",
    },

    {
      "name": "Daniel Wilson",
      "age": "54",
      "problem": "Blood Pressure",
      "report": true,
      "notes":
          "Monitor BP daily and reduce salt intake.",
    },
  ];

  List<Map<String, dynamic>>
      filteredPatients = [];

  @override
  void initState() {
    super.initState();

    filteredPatients = patients;
  }

  void searchPatients(String value) {

    setState(() {

      filteredPatients = patients
          .where(
            (patient) =>
                patient['name']
                    .toString()
                    .toLowerCase()
                    .contains(
                      value.toLowerCase(),
                    ),
          )
          .toList();
    });
  }

  void showPatientDetails(
      Map<String, dynamic> patient) {

    showDialog(
      context: context,

      builder: (context) {

        return Dialog(
          backgroundColor:
              const Color(0xff111827),

          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(28),
          ),

          child: Padding(
            padding: const EdgeInsets.all(22),

            child: SingleChildScrollView(
              child: Column(
                mainAxisSize:
                    MainAxisSize.min,

                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [

                  Row(
                    children: [

                      const CircleAvatar(
                        radius: 28,

                        backgroundColor:
                            Colors.white24,

                        child: Icon(
                          Icons.person,
                          color: Colors.white,
                        ),
                      ),

                      const SizedBox(width: 14),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,

                          children: [

                            Text(
                              patient['name'],

                              style:
                                  const TextStyle(
                                color:
                                    Colors.white,
                                fontSize: 20,
                                fontWeight:
                                    FontWeight
                                        .bold,
                              ),
                            ),

                            const SizedBox(
                                height: 4),

                            Text(
                              "Age: ${patient['age']}",

                              style:
                                  const TextStyle(
                                color:
                                    Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    "Problem",

                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Container(
                    width: double.infinity,

                    padding:
                        const EdgeInsets.all(16),

                    decoration: BoxDecoration(
                      color:
                          Colors.white10,

                      borderRadius:
                          BorderRadius.circular(
                              18),
                    ),

                    child: Text(
                      patient['problem'],

                      style:
                          const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    "Reports",

                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Container(
                    width: double.infinity,

                    padding:
                        const EdgeInsets.all(16),

                    decoration: BoxDecoration(
                      color:
                          Colors.white10,

                      borderRadius:
                          BorderRadius.circular(
                              18),
                    ),

                    child: Text(

                      patient['report']
                          ? "Medical reports available"
                          : "No reports uploaded",

                      style:
                          const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    "Doctor Notes",

                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Container(
                    width: double.infinity,

                    padding:
                        const EdgeInsets.all(16),

                    decoration: BoxDecoration(
                      color:
                          Colors.white10,

                      borderRadius:
                          BorderRadius.circular(
                              18),
                    ),

                    child: Text(
                      patient['notes'],

                      style:
                          const TextStyle(
                        color: Colors.white,
                        height: 1.5,
                        fontSize: 15,
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  SizedBox(
                    width: double.infinity,

                    child: ElevatedButton.icon(
                      onPressed: () {},

                      icon: const Icon(
                        Icons.add,
                      ),

                      label: const Text(
                        "Add New Note",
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
      },
    );
  }

  Widget patientCard(
      Map<String, dynamic> patient) {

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
            const EdgeInsets.only(bottom: 16),

        padding: const EdgeInsets.all(16),

        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),

          borderRadius:
              BorderRadius.circular(24),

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

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [

                  Text(
                    patient['name'],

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

                  const SizedBox(height: 4),

                  Text(
                    patient['problem'],

                    maxLines: 1,

                    overflow:
                        TextOverflow.ellipsis,

                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 10),

            Container(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),

              decoration: BoxDecoration(
                color: Colors.green
                    .withOpacity(0.15),

                borderRadius:
                    BorderRadius.circular(14),
              ),

              child: const Text(
                "View",

                style: TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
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
        currentIndex: 2,

        onTap: (index) {},
      ),

      floatingActionButton:
          FloatingActionButton(
        backgroundColor: Colors.green,

        onPressed: () {},

        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [

              const CustomTopBar(
                title: "MediCare HMS",
           
              ),

              const SizedBox(height: 28),

              const Text(
                "Patients",

                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                "Last 10 patient records",

                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 24),

              TextField(
                controller: searchController,

                onChanged: searchPatients,

                style: const TextStyle(
                  color: Colors.white,
                ),

                decoration: InputDecoration(
                  hintText:
                      "Search patient...",

                  hintStyle:
                      const TextStyle(
                    color: Colors.white54,
                  ),

                  prefixIcon: const Icon(
                    Icons.search,
                    color: Colors.white70,
                  ),

                  filled: true,

                  fillColor: Colors.white10,

                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(
                            18),

                    borderSide:
                        BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              Expanded(
                child: ListView.builder(
                  itemCount:
                      filteredPatients.length,

                  itemBuilder:
                      (context, index) {

                    return patientCard(
                      filteredPatients[index],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}