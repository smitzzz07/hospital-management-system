import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CustomTopBar extends StatefulWidget {

  final String title;

  const CustomTopBar({
    super.key,
    required this.title,
  });

  @override
  State<CustomTopBar> createState() =>
      _CustomTopBarState();
}

class _CustomTopBarState
    extends State<CustomTopBar> {

  final supabase =
      Supabase.instance.client;

  Map<String, dynamic>? userData;

  bool isLoading = true;

  @override
  void initState() {

    super.initState();

    fetchUserData();
  }

  Future<void> fetchUserData() async {

    final user =
        supabase.auth.currentUser;

    if (user == null) {

      setState(() {

        userData = {

          "name": "Guest User",
          "email": "",
          "role": "Guest",
        };

        isLoading = false;
      });

      return;
    }

    try {

      // FIND USER TABLE DATA
      final userTableData =
          await supabase
              .from('users')
              .select()
              .eq('auth_id', user.id)
              .maybeSingle();

      if (userTableData == null) {

        setState(() {

          userData = {

            "name": "User",
            "email": user.email ?? "",
            "role": "User",
          };

          isLoading = false;
        });

        return;
      }

      final userId =
          userTableData['id'];

      // =========================
      // DOCTOR CHECK
      // =========================
      final doctorData =
          await supabase
              .from('doctors')
              .select()
              .eq('user_id', userId)
              .maybeSingle();

      if (doctorData != null) {

        setState(() {

          userData = {

            "name":
                "Dr. ${doctorData['full_name'] ?? 'Doctor'}",

            "email":
                doctorData['email'] ??
                    user.email ??
                    "",

            "role": "Doctor",
          };

          isLoading = false;
        });

        return;
      }

      // =========================
      // PATIENT CHECK
      // =========================
      final patientData =
          await supabase
              .from('patients')
              .select()
              .eq('user_id', userId)
              .maybeSingle();

      if (patientData != null) {

        setState(() {

          userData = {

            "name":
                patientData['full_name'] ??
                    "Patient",

            "email":
                patientData['email'] ??
                    user.email ??
                    "",

            "role": "Patient",
          };

          isLoading = false;
        });

        return;
      }

      // FALLBACK
      setState(() {

        userData = {

          "name":
              user.email
                      ?.split('@')
                      .first ??
                  "User",

          "email":
              user.email ?? "",

          "role": "User",
        };

        isLoading = false;
      });

    } catch (e) {

      debugPrint(
        "PROFILE ERROR: $e",
      );

      setState(() {

        userData = {

          "name": "User",

          "email":
              user.email ?? "",

          "role": "Unknown",
        };

        isLoading = false;
      });
    }
  }

  Widget profileTile({
    required IconData icon,
    required String title,
    required String value,
  }) {

    return Row(
      children: [

        Container(
          width: 46,
          height: 46,

          decoration: BoxDecoration(
            color:
                Colors.blue.withOpacity(
                    0.15),

            borderRadius:
                BorderRadius.circular(
                    14),
          ),

          child: Icon(
            icon,
            color: Colors.blue,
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
                title,

                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 13,
                ),
              ),

              const SizedBox(height: 3),

              Text(
                value,

                maxLines: 1,

                overflow:
                    TextOverflow.ellipsis,

                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight:
                      FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void showProfileDialog() {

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
            padding:
                const EdgeInsets.all(24),

            child: Column(
              mainAxisSize:
                  MainAxisSize.min,

              children: [

                // PROFILE IMAGE
                Container(
                  padding:
                      const EdgeInsets.all(
                          4),

                  decoration: BoxDecoration(
                    shape: BoxShape.circle,

                    border: Border.all(
                      color: Colors.blue,
                      width: 2,
                    ),
                  ),

                  child: const CircleAvatar(
                    radius: 40,

                    backgroundColor:
                        Colors.white24,

                    child: Icon(
                      Icons.person,
                      size: 42,
                      color: Colors.white,
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                Text(
                  userData?['name'] ??
                      "Loading...",

                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  userData?['email'] ??
                      "",

                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 28),

                // INFO CARD
                Container(
                  padding:
                      const EdgeInsets.all(
                          18),

                  decoration: BoxDecoration(
                    color:
                        Colors.white10,

                    borderRadius:
                        BorderRadius
                            .circular(
                                22),
                  ),

                  child: Column(
                    children: [

                      profileTile(
                        icon:
                            Icons.person,

                        title:
                            "Username",

                        value:
                            userData?[
                                    'name'] ??
                                "",
                      ),

                      const SizedBox(
                          height: 16),

                      profileTile(
                        icon:
                            Icons.email,

                        title:
                            "Email",

                        value:
                            userData?[
                                    'email'] ??
                                "",
                      ),

                      const SizedBox(
                          height: 16),

                      profileTile(
                        icon:
                            Icons
                                .local_hospital,

                        title:
                            "Role",

                        value:
                            userData?[
                                    'role'] ??
                                "",
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 26),

                // LOGOUT BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 52,

                  child:
                      ElevatedButton.icon(
                    onPressed:
                        () async {

                      await supabase.auth
                          .signOut();

                      if (!mounted) {
                        return;
                      }

                      Navigator.pop(
                          context);

                      Navigator
                          .pushNamedAndRemoveUntil(
                        context,
                        '/',
                        (route) =>
                            false,
                      );
                    },

                    style:
                        ElevatedButton
                            .styleFrom(
                      backgroundColor:
                          Colors.red,

                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius
                                .circular(
                                    16),
                      ),
                    ),

                    icon: const Icon(
                      Icons.logout,
                      color: Colors.white,
                    ),

                    label: const Text(
                      "Logout",

                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),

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

          // LEFT SIDE
          Expanded(
            child: Row(
              children: [

                Container(
                  padding:
                      const EdgeInsets.all(
                          12),

                  decoration: BoxDecoration(
                    gradient:
                        const LinearGradient(
                      colors: [
                        Color(0xff2563EB),
                        Color(0xff1D4ED8),
                      ],
                    ),

                    borderRadius:
                        BorderRadius
                            .circular(
                                16),
                  ),

                  child: const Icon(
                    Icons.local_hospital,
                    color: Colors.white,
                    size: 22,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,

                    mainAxisSize:
                        MainAxisSize.min,

                    children: [

                      Text(
                        widget.title,

                        maxLines: 1,

                        overflow:
                            TextOverflow
                                .ellipsis,

                        style:
                            const TextStyle(
                          color:
                              Colors.white,

                          fontSize: 18,

                          fontWeight:
                              FontWeight
                                  .bold,
                        ),
                      ),

                      const SizedBox(
                          height: 4),

                      isLoading
                          ? const Text(
                              "Loading...",

                              style:
                                  TextStyle(
                                color:
                                    Colors.white70,

                                fontSize: 12,
                              ),
                            )

                          : Text(
                              userData?[
                                      'name'] ??
                                  "",

                              maxLines: 1,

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
              ],
            ),
          ),

          const SizedBox(width: 10),

          // RIGHT SIDE
          Row(
            mainAxisSize:
                MainAxisSize.min,

            children: [

              // NOTIFICATION
              Container(
                padding:
                    const EdgeInsets.all(
                        10),

                decoration: BoxDecoration(
                  color: Colors.white10,

                  borderRadius:
                      BorderRadius
                          .circular(14),
                ),

                child: Stack(
                  clipBehavior: Clip.none,

                  children: [

                    const Icon(
                      Icons
                          .notifications_none_rounded,

                      color:
                          Colors.white,

                      size: 22,
                    ),

                    Positioned(
                      right: -1,
                      top: -1,

                      child: Container(
                        height: 9,
                        width: 9,

                        decoration:
                            const BoxDecoration(
                          color: Colors.red,
                          shape:
                              BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 10),

              // PROFILE
              GestureDetector(
                onTap:
                    showProfileDialog,

                child: Container(
                  padding:
                      const EdgeInsets
                          .all(2),

                  decoration:
                      BoxDecoration(
                    shape:
                        BoxShape.circle,

                    border: Border.all(
                      color: Colors.blue,
                      width: 2,
                    ),
                  ),

                  child:
                      const CircleAvatar(
                    radius: 18,

                    backgroundColor:
                        Colors.white24,

                    child: Icon(
                      Icons.person,
                      color:
                          Colors.white,
                      size: 20,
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
}