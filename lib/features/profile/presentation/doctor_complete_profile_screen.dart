import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../dashboard/presentation/doctor_dashboard_screen.dart';

class DoctorCompleteProfileScreen extends StatefulWidget {
  final String fullName;
  final String email;
  final String phone;

  const DoctorCompleteProfileScreen({
    super.key,
    required this.fullName,
    required this.email,
    required this.phone,
  });

  @override
  State<DoctorCompleteProfileScreen> createState() =>
      _DoctorCompleteProfileScreenState();
}

class _DoctorCompleteProfileScreenState
    extends State<DoctorCompleteProfileScreen> {
  late TextEditingController fullNameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;

  final specializationController = TextEditingController();
  final qualificationController = TextEditingController();
  final experienceController = TextEditingController();

  final addressController = TextEditingController();
  final hospitalController = TextEditingController();
  final aboutController = TextEditingController();

  bool isLoading = false;

  int currentPage = 0;

  File? selectedImage;

  final ImagePicker picker = ImagePicker();

  @override
  void initState() {
    super.initState();

    fullNameController =
        TextEditingController(text: widget.fullName);

    emailController =
        TextEditingController(text: widget.email);

    phoneController =
        TextEditingController(text: widget.phone);
  }

  @override
  void dispose() {
    fullNameController.dispose();
    emailController.dispose();
    phoneController.dispose();

    specializationController.dispose();
    qualificationController.dispose();
    experienceController.dispose();

    addressController.dispose();
    hospitalController.dispose();
    aboutController.dispose();

    super.dispose();
  }

  Future<void> pickImage() async {
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image != null) {
      setState(() {
        selectedImage = File(image.path);
      });
    }
  }

  Future<String?> uploadImage() async {
    if (selectedImage == null) return null;

    try {
      final fileName =
          'doctor_${DateTime.now().millisecondsSinceEpoch}.jpg';

      await Supabase.instance.client.storage
          .from('doctor-images')
          .upload(fileName, selectedImage!);

      final imageUrl = Supabase
          .instance.client.storage
          .from('doctor-images')
          .getPublicUrl(fileName);

      return imageUrl;
    } catch (e) {
      return null;
    }
  }

  Future<void> saveDoctorProfile() async {
    final authUser =
        Supabase.instance.client.auth.currentUser;

    if (authUser == null) return;

    setState(() {
      isLoading = true;
    });

    try {
      final imageUrl = await uploadImage();

      final userData = await Supabase.instance.client
          .from('users')
          .select()
          .eq('auth_id', authUser.id)
          .single();

      await Supabase.instance.client
          .from('doctors')
          .insert({
        "user_id": userData['id'],
        "full_name": fullNameController.text,
        "email": emailController.text,
        "phone": phoneController.text,
        "specialization":
            specializationController.text,
        "qualification":
            qualificationController.text,
        "experience":
            int.tryParse(
                    experienceController.text) ??
                0,
        "hospital_name":
            hospitalController.text,
        "address": addressController.text,
        "about": aboutController.text,
        "profile_image": imageUrl,
      });

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              const DoctorDashboardScreen(),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(e.toString()),
        ),
      );
    }

    setState(() {
      isLoading = false;
    });
  }

  InputDecoration decoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Colors.white54,
      ),
      filled: true,
      fillColor: Colors.white10,
      prefixIconColor: Colors.white70,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget textField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    bool enabled = true,
    TextInputType keyboard =
        TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextField(
        controller: controller,
        enabled: enabled,
        keyboardType: keyboard,
        maxLines: maxLines,
        style: const TextStyle(
          color: Colors.white,
        ),
        decoration:
            decoration(hint).copyWith(
          prefixIcon: Icon(icon),
        ),
      ),
    );
  }

  Widget buildPage1() {
    return Column(
      children: [
        textField(
          controller: fullNameController,
          hint: "Full Name",
          icon: Icons.person,
          enabled: false,
        ),

        textField(
          controller: emailController,
          hint: "Email Address",
          icon: Icons.email,
          enabled: false,
        ),

        textField(
          controller: phoneController,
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
        textField(
          controller:
              specializationController,
          hint: "Specialization",
          icon: Icons.local_hospital,
        ),

        textField(
          controller:
              qualificationController,
          hint: "Qualification",
          icon:
              Icons.workspace_premium,
        ),

        textField(
          controller:
              experienceController,
          hint: "Experience (Years)",
          icon: Icons.work_history,
          keyboard:
              TextInputType.number,
        ),
      ],
    );
  }

  Widget buildPage3() {
    return Column(
      children: [
        textField(
          controller:
              hospitalController,
          hint: "Hospital Name",
          icon: Icons.business,
        ),

        textField(
          controller: addressController,
          hint: "Address",
          icon: Icons.location_on,
          maxLines: 2,
        ),

        textField(
          controller: aboutController,
          hint: "About Doctor",
          icon: Icons.info,
          maxLines: 4,
        ),
      ],
    );
  }

  Widget currentStepWidget() {
    if (currentPage == 0) {
      return buildPage1();
    } else if (currentPage == 1) {
      return buildPage2();
    } else {
      return buildPage3();
    }
  }

  void nextPage() {
    if (currentPage < 2) {
      setState(() {
        currentPage++;
      });
    } else {
      saveDoctorProfile();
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
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.white,
          ),
          onPressed: previousPage,
        ),

        centerTitle: true,

        title: Text(
          "Step ${currentPage + 1} of 3",
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding:
              const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              const SizedBox(height: 10),

              const Text(
                "Complete Doctor Profile",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                "Professional doctor information",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 15,
                ),
              ),

              const SizedBox(height: 30),

              Center(
                child: Stack(
                  children: [
                    Container(
                      width: 120,
                      height: 120,

                      decoration:
                          BoxDecoration(
                        shape: BoxShape.circle,
                        gradient:
                            const LinearGradient(
                          colors: [
                            Color(0xff2563EB),
                            Color(0xff1D4ED8),
                          ],
                        ),

                        image: selectedImage != null
                            ? DecorationImage(
                                image:
                                    FileImage(
                                        selectedImage!),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),

                      child: selectedImage == null
                          ? const Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 50,
                            )
                          : null,
                    ),

                    Positioned(
                      bottom: 0,
                      right: 0,

                      child: GestureDetector(
                        onTap: pickImage,

                        child: Container(
                          padding:
                              const EdgeInsets.all(
                                  8),

                          decoration:
                              const BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,
                          ),

                          child: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 35),

              currentStepWidget(),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 58,

                child: ElevatedButton(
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
                              .circular(18),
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

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}