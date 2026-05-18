import 'package:flutter/material.dart';

class DoctorAvailabilityScreen extends StatefulWidget {
  const DoctorAvailabilityScreen({super.key});

  @override
  State<DoctorAvailabilityScreen> createState() =>
      _DoctorAvailabilityScreenState();
}

class _DoctorAvailabilityScreenState
    extends State<DoctorAvailabilityScreen> {

  final List<Map<String, dynamic>>
      weeklySchedule = [

    {
      "day": "Monday",
      "slots": [
        {
          "start": "9:00 AM",
          "end": "1:00 PM",
        },
        {
          "start": "2:00 PM",
          "end": "6:00 PM",
        },
      ],
    },

    {
      "day": "Tuesday",
      "slots": [
        {
          "start": "9:00 AM",
          "end": "1:00 PM",
        },
        {
          "start": "2:00 PM",
          "end": "6:00 PM",
        },
      ],
    },

    {
      "day": "Wednesday",
      "slots": [
        {
          "start": "9:00 AM",
          "end": "1:00 PM",
        },
      ],
    },

    {
      "day": "Thursday",
      "slots": [
        {
          "start": "9:00 AM",
          "end": "1:00 PM",
        },
      ],
    },

    {
      "day": "Friday",
      "slots": [
        {
          "start": "9:00 AM",
          "end": "1:00 PM",
        },
      ],
    },

    {
      "day": "Saturday",
      "slots": [],
    },

    {
      "day": "Sunday",
      "slots": [],
    },
  ];

  bool showCopyBox = false;

  int selectedDayIndex = 0;

  List<bool> selectedDays =
      List.generate(7, (index) => false);

  Widget timeBox(String text) {

    return Container(
      width: 74,
      height: 42,

      alignment: Alignment.center,

      decoration: BoxDecoration(
        color: const Color(0xff0F172A),

        borderRadius:
            BorderRadius.circular(12),

        border: Border.all(
          color: Colors.white10,
        ),
      ),

      child: Text(
        text,

        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget actionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {

    return GestureDetector(
      onTap: onTap,

      child: Container(
        width: 34,
        height: 34,

        decoration: BoxDecoration(
          color: color.withOpacity(0.12),

          borderRadius:
              BorderRadius.circular(10),
        ),

        child: Icon(
          icon,
          color: color,
          size: 16,
        ),
      ),
    );
  }

  Widget slotRow(
    int dayIndex,
    int slotIndex,
    Map<String, dynamic> slot,
  ) {

    return Padding(
      padding: const EdgeInsets.only(
        bottom: 10,
      ),

      child: Row(
        children: [

          Expanded(
            child: Row(
              children: [

                timeBox(
                  slot['start'],
                ),

                const Padding(
                  padding:
                      EdgeInsets.symmetric(
                    horizontal: 4,
                  ),

                  child: Text(
                    "-",

                    style: TextStyle(
                      color:
                          Colors.white70,
                    ),
                  ),
                ),

                timeBox(
                  slot['end'],
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          actionButton(
            icon: Icons.delete_outline,
            color: Colors.red,

            onTap: () {

              setState(() {

                weeklySchedule[dayIndex]
                        ['slots']
                    .removeAt(slotIndex);
              });
            },
          ),
        ],
      ),
    );
  }

  void applyCopiedSchedule() {

    final copiedSlots =
        List<Map<String, dynamic>>.from(
      weeklySchedule[selectedDayIndex]
          ['slots'],
    );

    for (int i = 0;
        i < selectedDays.length;
        i++) {

      if (selectedDays[i]) {

        weeklySchedule[i]['slots'] =
            List<Map<String, dynamic>>.from(
          copiedSlots,
        );
      }
    }

    setState(() {

      showCopyBox = false;

      selectedDays =
          List.generate(7, (index) => false);
    });
  }

  Widget copyPopup() {

    return Container(
      width: 220,

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: const Color(0xff111827),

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

          const Text(
            "Copy hours to...",

            style: TextStyle(
              color: Colors.white70,
              fontSize: 15,
            ),
          ),

          const SizedBox(height: 12),

          ...List.generate(
            weeklySchedule.length,
            (index) {

              return Theme(
                data: ThemeData(
                  unselectedWidgetColor:
                      Colors.white54,
                ),

                child: CheckboxListTile(
                  dense: true,

                  activeColor: Colors.white,

                  checkColor: Colors.black,

                  contentPadding:
                      EdgeInsets.zero,

                  controlAffinity:
                      ListTileControlAffinity
                          .leading,

                  value:
                      selectedDays[index],

                  onChanged: (value) {

                    setState(() {

                      selectedDays[index] =
                          value!;
                    });
                  },

                  title: Text(
                    weeklySchedule[index]
                        ['day'],

                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            height: 46,

            child: ElevatedButton(
              onPressed:
                  applyCopiedSchedule,

              style:
                  ElevatedButton.styleFrom(
                backgroundColor:
                    Colors.black,

                shape:
                    RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(
                          14),
                ),
              ),

              child: const Text(
                "Apply",

                style: TextStyle(
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget scheduleCard(
    BuildContext context,
    int index,
    Map<String, dynamic> data,
  ) {

    List slots = data['slots'];

    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 18,
      ),

      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color:
                Colors.white.withOpacity(
                    0.08),
          ),
        ),
      ),

      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          // DAY NAME
          SizedBox(
            width: 62,

            child: Padding(
              padding:
                  const EdgeInsets.only(
                top: 10,
              ),

              child: Text(
                data['day'],

                maxLines: 1,

                overflow:
                    TextOverflow.ellipsis,

                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(width: 8),

          // SLOT SECTION
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,

              children: [

                if (slots.isEmpty)
                  const Padding(
                    padding:
                        EdgeInsets.only(
                      top: 10,
                    ),

                    child: Text(
                      "Unavailable",

                      style: TextStyle(
                        color:
                            Colors.white54,
                        fontSize: 13,
                      ),
                    ),
                  ),

                if (slots.isNotEmpty)
                  Column(
                    children:
                        List.generate(
                      slots.length,

                      (slotIndex) {

                        return slotRow(
                          index,
                          slotIndex,
                          slots[
                              slotIndex],
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // RIGHT BUTTONS
          SizedBox(
            width: 42,

            child: Column(
              children: [

                actionButton(
                  icon: Icons.add,
                  color: Colors.green,

                  onTap: () {

                    setState(() {

                      slots.add({
                        "start":
                            "9:00 AM",
                        "end":
                            "5:00 PM",
                      });
                    });
                  },
                ),

                const SizedBox(height: 12),

                actionButton(
                  icon: Icons.copy_rounded,
                  color: Colors.blue,

                  onTap: () {

                    setState(() {

                      selectedDayIndex =
                          index;

                      showCopyBox =
                          !showCopyBox;
                    });
                  },
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: 42,
                  height: 34,

                  child: ElevatedButton(
                    onPressed: () {

                      ScaffoldMessenger.of(
                              context)
                          .showSnackBar(

                        SnackBar(
                          backgroundColor:
                              Colors.green,

                          behavior:
                              SnackBarBehavior
                                  .floating,

                          content: Text(
                            "${data['day']} schedule applied",
                          ),
                        ),
                      );
                    },

                    style:
                        ElevatedButton
                            .styleFrom(
                      padding:
                          EdgeInsets.zero,

                      backgroundColor:
                          Colors.white,

                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius
                                .circular(
                                    10),
                      ),
                    ),

                    child: const Text(
                      "OK",

                      style: TextStyle(
                        color:
                            Colors.black,
                        fontSize: 10,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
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
        child: Padding(
          padding: const EdgeInsets.all(
              14),

          child: Stack(
            children: [

              Container(
                width: double.infinity,

                padding:
                    const EdgeInsets.all(
                        16),

                decoration: BoxDecoration(
                  color:
                      Colors.white.withOpacity(
                          0.04),

                  borderRadius:
                      BorderRadius.circular(
                          26),

                  border: Border.all(
                    color: Colors.white10,
                  ),
                ),

                child: Column(
                  children: [

                    // HEADER
                    Row(
                      children: [

                        GestureDetector(
                          onTap: () {
                            Navigator.pop(
                                context);
                          },

                          child: Container(
                            padding:
                                const EdgeInsets
                                    .all(10),

                            decoration:
                                BoxDecoration(
                              color:
                                  Colors.white10,

                              borderRadius:
                                  BorderRadius
                                      .circular(
                                          12),
                            ),

                            child: const Icon(
                              Icons
                                  .arrow_back_ios_new,

                              color:
                                  Colors.white,

                              size: 18,
                            ),
                          ),
                        ),

                        const SizedBox(
                            width: 12),

                        const Expanded(
                          child: Text(
                            "Doctor Schedule",

                            overflow:
                                TextOverflow
                                    .ellipsis,

                            style: TextStyle(
                              color:
                                  Colors.white,

                              fontSize: 22,

                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(
                        height: 24),

                    Expanded(
                      child: ListView.builder(
                        itemCount:
                            weeklySchedule
                                .length,

                        itemBuilder:
                            (context, index) {

                          return scheduleCard(
                            context,
                            index,
                            weeklySchedule[
                                index],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              if (showCopyBox)
                Positioned(
                  top: 140,
                  right: 0,

                  child: copyPopup(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}