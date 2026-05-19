import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../widgets/custom_topbar.dart';
import '../../../widgets/doctor_bottom_navbar.dart';

class DoctorAvailabilityScreen extends StatefulWidget {
  const DoctorAvailabilityScreen({super.key});

  @override
  State<DoctorAvailabilityScreen> createState() =>
      _DoctorAvailabilityScreenState();
}

class _DoctorAvailabilityScreenState
    extends State<DoctorAvailabilityScreen> {

  bool isLoading = false;

  final List<Map<String, dynamic>>
      weeklySchedule = [

    {
      "day": "Monday",
      "enabled": true,
      "slots": [
        {
          "start": "09:00 AM",
          "end": "12:00 PM",
        },
      ],
    },

    {
      "day": "Tuesday",
      "enabled": true,
      "slots": [
        {
          "start": "09:00 AM",
          "end": "12:00 PM",
        },
      ],
    },

    {
      "day": "Wednesday",
      "enabled": true,
      "slots": [
        {
          "start": "09:00 AM",
          "end": "12:00 PM",
        },
      ],
    },

    {
      "day": "Thursday",
      "enabled": true,
      "slots": [
        {
          "start": "09:00 AM",
          "end": "12:00 PM",
        },
      ],
    },

    {
      "day": "Friday",
      "enabled": true,
      "slots": [
        {
          "start": "09:00 AM",
          "end": "12:00 PM",
        },
      ],
    },

    {
      "day": "Saturday",
      "enabled": false,
      "slots": [],
    },

    {
      "day": "Sunday",
      "enabled": false,
      "slots": [],
    },
  ];

  final List<String> timeOptions = [

    "08:00 AM",
    "08:30 AM",

    "09:00 AM",
    "09:30 AM",

    "10:00 AM",
    "10:30 AM",

    "11:00 AM",
    "11:30 AM",

    "12:00 PM",
    "12:30 PM",

    "01:00 PM",
    "01:30 PM",

    "02:00 PM",
    "02:30 PM",

    "03:00 PM",
    "03:30 PM",

    "04:00 PM",
    "04:30 PM",

    "05:00 PM",
    "05:30 PM",

    "06:00 PM",
    "06:30 PM",

    "07:00 PM",
  ];

  Future<void> saveAvailability() async {

    try {

      setState(() {
        isLoading = true;
      });

      final authUser =
          Supabase.instance.client
              .auth.currentUser;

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

      await Supabase.instance.client
          .from('doctor_availability')
          .delete()
          .eq(
            'doctor_id',
            doctor['id'],
          );

      for (var schedule
          in weeklySchedule) {

        if (schedule['enabled'] == false) {
          continue;
        }

        final slots =
            schedule['slots'];

        for (var slot in slots) {

          await Supabase.instance.client
              .from(
                  'doctor_availability')
              .insert({

            "doctor_id":
                doctor['id'],

            "day":
                schedule['day'],

            "start_time":
                slot['start'],

            "end_time":
                slot['end'],
          });
        }
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(

        const SnackBar(
          backgroundColor:
              Colors.green,

          content: Text(
            "Availability saved successfully",
          ),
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

    } finally {

      setState(() {
        isLoading = false;
      });
    }
  }

  Widget timeDropdown({
    required String value,
    required Function(String?) onChanged,
  }) {

    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 14,
      ),

      decoration: BoxDecoration(
        color: Colors.white10,

        borderRadius:
            BorderRadius.circular(16),
      ),

      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(

          value: value,

          isExpanded: true,

          dropdownColor:
              const Color(0xff111827),

          style: const TextStyle(
            color: Colors.white,
          ),

          items: timeOptions.map(
            (time) {

              return DropdownMenuItem(
                value: time,

                child: Text(time),
              );
            },
          ).toList(),

          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget dayCard(
    Map<String, dynamic> schedule,
    int dayIndex,
  ) {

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
            BorderRadius.circular(24),

        border: Border.all(
          color: Colors.white10,
        ),
      ),

      child: Column(
        children: [

          Row(
            children: [

              Expanded(
                child: Text(
                  schedule['day'],

                  style:
                      const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),

              Switch(
                value:
                    schedule['enabled'],

                activeColor:
                    Colors.blue,

                onChanged: (value) {

                  setState(() {

                    weeklySchedule[
                        dayIndex]['enabled'] = value;

                    if (value &&
                        weeklySchedule[
                                dayIndex]['slots']
                            .isEmpty) {

                      weeklySchedule[
                          dayIndex]['slots'] = [

                        {
                          "start": "09:00 AM",
                          "end": "12:00 PM",
                        },
                      ];
                    }
                  });
                },
              ),
            ],
          ),

          if (schedule['enabled'])

            Column(
              children: List.generate(
                schedule['slots'].length,
                (slotIndex) {

                  final slot =
                      schedule['slots']
                          [slotIndex];

                  return Container(
                    margin:
                        const EdgeInsets.only(
                      top: 16,
                    ),

                    padding:
                        const EdgeInsets.all(16),

                    decoration:
                        BoxDecoration(
                      color:
                          Colors.white10,

                      borderRadius:
                          BorderRadius.circular(
                              18),
                    ),

                    child: Column(
                      children: [

                        Row(
                          children: [

                            const Icon(
                              Icons.access_time,
                              color:
                                  Colors.white70,
                            ),

                            const SizedBox(width: 10),

                            const Text(
                              "Available Time",

                              style: TextStyle(
                                color:
                                    Colors.white,
                                fontWeight:
                                    FontWeight.w600,
                              ),
                            ),

                            const Spacer(),

                            if (schedule['slots']
                                    .length >
                                1)

                              GestureDetector(
                                onTap: () {

                                  setState(() {

                                    weeklySchedule[
                                            dayIndex]
                                        ['slots']
                                        .removeAt(
                                            slotIndex);
                                  });
                                },

                                child: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                              ),
                          ],
                        ),

                        const SizedBox(height: 18),

                        Row(
                          children: [

                            Expanded(
                              child:
                                  timeDropdown(
                                value:
                                    slot['start'],

                                onChanged:
                                    (value) {

                                  setState(() {

                                    weeklySchedule[
                                            dayIndex]
                                        ['slots']
                                        [slotIndex]['start'] = value;
                                  });
                                },
                              ),
                            ),

                            const SizedBox(width: 14),

                            const Text(
                              "to",

                              style: TextStyle(
                                color:
                                    Colors.white70,
                              ),
                            ),

                            const SizedBox(width: 14),

                            Expanded(
                              child:
                                  timeDropdown(
                                value:
                                    slot['end'],

                                onChanged:
                                    (value) {

                                  setState(() {

                                    weeklySchedule[
                                            dayIndex]
                                        ['slots']
                                        [slotIndex]['end'] = value;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

          if (schedule['enabled'])

            Padding(
              padding:
                  const EdgeInsets.only(
                top: 16,
              ),

              child: SizedBox(
                width: double.infinity,

                child: OutlinedButton.icon(
                  onPressed: () {

                    setState(() {

                      weeklySchedule[
                          dayIndex]['slots']
                          .add({

                        "start": "09:00 AM",
                        "end": "12:00 PM",
                      });
                    });
                  },

                  style:
                      OutlinedButton.styleFrom(
                    side: const BorderSide(
                      color: Colors.blue,
                    ),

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

                  icon: const Icon(
                    Icons.add,
                    color: Colors.blue,
                  ),

                  label: const Text(
                    "Add Time Slot",

                    style: TextStyle(
                      color: Colors.blue,
                      fontWeight:
                          FontWeight.bold,
                    ),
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

      bottomNavigationBar:
          DoctorBottomNavbar(
        currentIndex: 3,

        onTap: (index) {},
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
                title: 'MediCare HMS',
              ),

              const SizedBox(height: 28),

              const Text(
                'Doctor Availability',

                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Set your available appointment schedule.',

                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 24),

              Expanded(
                child: ListView.builder(

                  itemCount:
                      weeklySchedule.length,

                  itemBuilder:
                      (context, index) {

                    return dayCard(
                      weeklySchedule[index],
                      index,
                    );
                  },
                ),
              ),

              const SizedBox(height: 18),

              SizedBox(
                width: double.infinity,
                height: 58,

                child: ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : saveAvailability,

                  style:
                      ElevatedButton.styleFrom(
                    backgroundColor:
                        Colors.blue,

                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(
                              18),
                    ),
                  ),

                  child: isLoading

                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )

                      : const Text(
                          'Save Availability',

                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight:
                                FontWeight.bold,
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