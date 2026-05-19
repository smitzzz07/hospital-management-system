import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../dashboard/presentation/patient_dashboard_screen.dart';

class CompleteProfileScreen extends StatefulWidget {

  final String fullName;
  final String email;
  final String phone;

  const CompleteProfileScreen({
    super.key,
    required this.fullName,
    required this.email,
    required this.phone,
  });

  @override
  State<CompleteProfileScreen> createState() =>
      _CompleteProfileScreenState();
}

class _CompleteProfileScreenState
    extends State<CompleteProfileScreen> {

  late TextEditingController fullNameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;

  final addressController =
      TextEditingController();

  final heightController =
      TextEditingController();

  final weightController =
      TextEditingController();

  String selectedGender = "Male";

  String selectedBloodGroup = "A+";

  DateTime? selectedDob;

  int currentPage = 0;

  bool isLoading = false;

  final List<String> genderList = [
    "Male",
    "Female",
    "Other",
  ];

  final List<String> bloodGroups = [

    "A+",
    "A-",

    "B+",
    "B-",

    "AB+",
    "AB-",

    "O+",
    "O-",
  ];

  @override
  void initState() {
    super.initState();

    fullNameController =
        TextEditingController(
      text: widget.fullName,
    );

    emailController =
        TextEditingController(
      text: widget.email,
    );

    phoneController =
        TextEditingController(
      text: widget.phone,
    );
  }

  @override
  void dispose() {

    fullNameController.dispose();
    emailController.dispose();
    phoneController.dispose();

    addressController.dispose();
    heightController.dispose();
    weightController.dispose();

    super.dispose();
  }

  Future<void> pickDate() async {

    final pickedDate =
        await showDatePicker(
      context: context,

      initialDate:
          DateTime(2000),

      firstDate:
          DateTime(1950),

      lastDate:
          DateTime.now(),

      builder: (context, child) {

        return Theme(
          data: ThemeData.dark(),

          child: child!,
        );
      },
    );

    if (pickedDate != null) {

      setState(() {
        selectedDob = pickedDate;
      });
    }
  }

  Future<void> savePatientProfile() async {

    final authUser =
        Supabase.instance.client.auth.currentUser;

    if (authUser == null) return;

    setState(() {
      isLoading = true;
    });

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

      await Supabase.instance.client
          .from('patients')
          .insert({

        "user_id":
            userData['id'],

        "full_name":
            fullNameController.text,

        "email":
            emailController.text,

        "phone":
            phoneController.text,

        "gender":
            selectedGender,

        "dob":
            selectedDob
                ?.toIso8601String(),

        "blood_group":
            selectedBloodGroup,

        "address":
            addressController.text,

        "height":
            heightController.text,

        "weight":
            weightController.text,
      });

      if (!mounted) return;

      Navigator.pushReplacement(
        context,

        MaterialPageRoute(
          builder: (_) =>
              const PatientDashboardScreen(),
        ),
      );

    } catch (e) {

      ScaffoldMessenger.of(context)
          .showSnackBar(

        SnackBar(
          backgroundColor:
              Colors.red,

          content:
              Text(e.toString()),
        ),
      );
    }

    setState(() {
      isLoading = false;
    });
  }

  Widget textField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool enabled = true,
    TextInputType keyboard =
        TextInputType.text,
    int maxLines = 1,
  }) {

    return Padding(
      padding:
          const EdgeInsets.only(
        bottom: 18,
      ),

      child: TextField(
        controller: controller,

        enabled: enabled,

        keyboardType: keyboard,

        maxLines: maxLines,

        style: const TextStyle(
          color: Colors.white,
        ),

        decoration: InputDecoration(
          hintText: hint,

          hintStyle:
              const TextStyle(
            color: Colors.white54,
          ),

          filled: true,

          fillColor:
              Colors.white10,

          prefixIcon:
              Icon(
            icon,
            color:
                Colors.white70,
          ),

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
    );
  }

  Widget dropdownField({
  required String value,
  required List<String> items,
  required String hint,
  required IconData icon,
  required Function(String?) onChanged,
}) {

  return Padding(
    padding:
        const EdgeInsets.only(
      bottom: 18,
    ),

    child: Container(
      width: double.infinity,

      padding:
          const EdgeInsets.symmetric(
        horizontal: 16,
      ),

      decoration: BoxDecoration(
        color: Colors.white10,

        borderRadius:
            BorderRadius.circular(
                18),
      ),

      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(

          isExpanded: true,

          value: value,

          dropdownColor:
              const Color(
                  0xff111827),

          iconEnabledColor:
              Colors.white,

          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
          ),

          items: items.map((item) {

            return DropdownMenuItem(
              value: item,

              child: Text(item),
            );
          }).toList(),

          onChanged: onChanged,
        ),
      ),
    ),
  );
}

  Widget datePickerField() {

    return GestureDetector(
      onTap: pickDate,

      child: Container(
        margin:
            const EdgeInsets.only(
          bottom: 18,
        ),

        padding:
            const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),

        decoration: BoxDecoration(
          color: Colors.white10,

          borderRadius:
              BorderRadius.circular(
                  18),
        ),

        child: Row(
          children: [

            const Icon(
              Icons.calendar_month,
              color: Colors.white70,
            ),

            const SizedBox(width: 14),

            Text(
              selectedDob == null

                  ? "Select Date Of Birth"

                  : "${selectedDob!.day}/${selectedDob!.month}/${selectedDob!.year}",

              style: TextStyle(
                color:
                    selectedDob == null
                        ? Colors.white54
                        : Colors.white,

                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildPage1() {

    return Column(
      children: [

        textField(
          controller:
              fullNameController,

          hint: "Full Name",

          icon: Icons.person,

          enabled: false,
        ),

        textField(
          controller:
              emailController,

          hint: "Email Address",

          icon: Icons.email,

          enabled: false,
        ),

        textField(
          controller:
              phoneController,

          hint: "Phone Number",

          icon: Icons.phone,

          enabled: false,
        ),
      ],
    );
  }

  Widget buildPage2() {

    return Column(
      children: [

        dropdownField(
          value:
              selectedGender,

          items:
              genderList,

          hint: "Gender",

          icon:
              Icons.transgender,

          onChanged: (value) {

            setState(() {
              selectedGender =
                  value!;
            });
          },
        ),

        datePickerField(),

        dropdownField(
          value:
              selectedBloodGroup,

          items:
              bloodGroups,

          hint:
              "Blood Group",

          icon:
              Icons.bloodtype,

          onChanged: (value) {

            setState(() {
              selectedBloodGroup =
                  value!;
            });
          },
        ),
      ],
    );
  }

  Widget buildPage3() {

    return Column(
      children: [

        textField(
          controller:
              addressController,

          hint: "Address",

          icon:
              Icons.location_on,

          maxLines: 2,
        ),

        textField(
          controller:
              heightController,

          hint:
              "Height (CM)",

          icon:
              Icons.height,

          keyboard:
              TextInputType.number,
        ),

        textField(
          controller:
              weightController,

          hint:
              "Weight (KG)",

          icon:
              Icons.monitor_weight,

          keyboard:
              TextInputType.number,
        ),
      ],
    );
  }

  Widget currentPageWidget() {

    if (currentPage == 0) {
      return buildPage1();
    }

    if (currentPage == 1) {
      return buildPage2();
    }

    return buildPage3();
  }

  void nextPage() {

    if (currentPage < 2) {

      setState(() {
        currentPage++;
      });

    } else {

      savePatientProfile();
    }
  }

  void previousPage() {

    if (currentPage > 0) {

      setState(() {
        currentPage--;
      });

    } else {

      Navigator.pop(context);
    }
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

        leading: IconButton(
          onPressed:
              previousPage,

          icon: const Icon(
            Icons.arrow_back,
            color: Colors.white,
          ),
        ),

        centerTitle: true,

        title: Text(
          "Step ${currentPage + 1} of 3",

          style: const TextStyle(
            color: Colors.white,
            fontWeight:
                FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding:
              const EdgeInsets.all(
                  20),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment
                    .start,

            children: [

              const SizedBox(
                  height: 10),

              const Text(
                "Complete Patient Profile",

                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(
                  height: 8),

              const Text(
                "Patient personal medical information",

                style: TextStyle(
                  color:
                      Colors.white70,

                  fontSize: 15,
                ),
              ),

              const SizedBox(
                  height: 30),

              Center(
                child: Container(
                  width: 120,
                  height: 120,

                  decoration:
                      const BoxDecoration(
                    shape:
                        BoxShape.circle,

                    gradient:
                        LinearGradient(
                      colors: [
                        Color(
                            0xff2563EB),
                        Color(
                            0xff1D4ED8),
                      ],
                    ),
                  ),

                  child: const Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 50,
                  ),
                ),
              ),

              const SizedBox(
                  height: 35),

              currentPageWidget(),

              const SizedBox(
                  height: 30),

              SizedBox(
                width:
                    double.infinity,

                height: 58,

                child:
                    ElevatedButton(
                  onPressed:
                      isLoading
                          ? null
                          : nextPage,

                  style:
                      ElevatedButton
                          .styleFrom(
                    backgroundColor:
                        currentPage == 2
                            ? Colors.green
                            : Colors.blue,

                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius
                              .circular(
                                  18),
                    ),
                  ),

                  child: isLoading
                      ? const CircularProgressIndicator(
                          color:
                              Colors.white,
                        )

                      : Text(
                          currentPage == 2
                              ? "Complete Profile"
                              : "Next",

                          style:
                              const TextStyle(
                            color:
                                Colors.white,

                            fontSize: 18,

                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                ),
              ),

              const SizedBox(
                  height: 30),
            ],
          ),
        ),
      ),
    );
  }
}