import 'package:flutter/material.dart';

class TaskScreen extends StatefulWidget {
  const TaskScreen({super.key});

  @override
  State<TaskScreen> createState() =>
      _TaskScreenState();
}

class _TaskScreenState
    extends State<TaskScreen> {

  final List<Map<String, dynamic>>
      tasks = [

    {
      "title": "Morning Medicine",
      "time": "08:00 AM",
      "done": false,
    },

    {
      "title": "Doctor Appointment",
      "time": "11:30 AM",
      "done": true,
    },

    {
      "title": "Drink Water",
      "time": "01:00 PM",
      "done": false,
    },

    {
      "title": "Evening Walk",
      "time": "06:00 PM",
      "done": false,
    },

    {
      "title": "Night Medicine",
      "time": "09:00 PM",
      "done": false,
    },
  ];

  Widget taskCard(
    int index,
    Map<String, dynamic> task,
  ) {

    return Container(
      margin: const EdgeInsets.only(
        bottom: 18,
      ),

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color:
            Colors.white.withOpacity(0.05),

        borderRadius:
            BorderRadius.circular(24),

        border: Border.all(
          color: Colors.white10,
        ),
      ),

      child: Row(
        children: [

          Container(
            width: 54,
            height: 54,

            decoration: BoxDecoration(
              color: task['done']
                  ? Colors.green
                      .withOpacity(0.15)
                  : Colors.blue
                      .withOpacity(0.15),

              borderRadius:
                  BorderRadius.circular(
                      16),
            ),

            child: Icon(
              task['done']
                  ? Icons.check_circle
                  : Icons.access_time,

              color: task['done']
                  ? Colors.green
                  : Colors.blue,

              size: 28,
            ),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,

              children: [

                Text(
                  task['title'],

                  maxLines: 1,

                  overflow:
                      TextOverflow
                          .ellipsis,

                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  task['time'],

                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          Checkbox(
            value: task['done'],

            activeColor: Colors.green,

            onChanged: (value) {

              setState(() {

                tasks[index]['done'] =
                    value!;
              });
            },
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
              18),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [

              // HEADER
              Row(
                children: [

                  Container(
                    padding:
                        const EdgeInsets
                            .all(14),

                    decoration:
                        BoxDecoration(
                      color:
                          Colors.white10,

                      borderRadius:
                          BorderRadius
                              .circular(
                                  18),
                    ),

                    child: const Icon(
                      Icons.task_alt,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),

                  const SizedBox(width: 14),

                  const Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                      children: [

                        Text(
                          "Daily Tasks",

                          style: TextStyle(
                            color:
                                Colors.white,

                            fontSize: 28,

                            fontWeight:
                                FontWeight
                                    .bold,
                          ),
                        ),

                        SizedBox(height: 4),

                        Text(
                          "Manage your daily health routine",

                          style: TextStyle(
                            color:
                                Colors.white70,

                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // TODAY CARD
              Container(
                padding:
                    const EdgeInsets.all(
                        22),

                decoration: BoxDecoration(
                  gradient:
                      const LinearGradient(
                    colors: [
                      Color(0xff2563EB),
                      Color(0xff1D4ED8),
                    ],
                  ),

                  borderRadius:
                      BorderRadius.circular(
                          28),
                ),

                child: Row(
                  children: [

                    const Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,

                        children: [

                          Text(
                            "Today's Progress",

                            style: TextStyle(
                              color:
                                  Colors.white70,
                              fontSize: 15,
                            ),
                          ),

                          SizedBox(height: 10),

                          Text(
                            "2 / 5 Tasks Completed",

                            style: TextStyle(
                              color:
                                  Colors.white,
                              fontSize: 26,
                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Container(
                      width: 70,
                      height: 70,

                      decoration:
                          BoxDecoration(
                        color:
                            Colors.white24,

                        borderRadius:
                            BorderRadius
                                .circular(
                                    20),
                      ),

                      child: const Icon(
                        Icons.health_and_safety,
                        color: Colors.white,
                        size: 36,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              const Text(
                "Today's Schedule",

                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(height: 18),

              Expanded(
                child: ListView.builder(
                  itemCount: tasks.length,

                  itemBuilder:
                      (context, index) {

                    return taskCard(
                      index,
                      tasks[index],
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