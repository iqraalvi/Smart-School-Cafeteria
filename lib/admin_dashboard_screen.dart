import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'face_registration_screen.dart';
import 'registered_students_screen.dart';
import 'orders_queue_screen.dart';
import 'reports_screen.dart';
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF6F8FC),

      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: const Text(
          "Admin Dashboard",
          style: TextStyle(color: Colors.white),
        ),
      ),

        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
          children: [

            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("students")
                  .snapshots(),

              builder: (context, snapshot) {

                final total =
                    snapshot.data?.docs.length ?? 0;

                return Container(
                  height: 140,
                  width: double.infinity,

                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xff1565C0),
                        Color(0xff42A5F5),
                      ],
                    ),
                    borderRadius:
                    BorderRadius.circular(25),
                  ),

                  child: Column(
                    mainAxisAlignment:
                    MainAxisAlignment.center,

                    children: [

                      Text(
                        total.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 42,
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),

                      const Text(
                        "Registered Students",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 30),

            dashboardCard(
              context,
              "Register Student",
              Icons.person_add,
              Colors.blue,
              const FaceRegistrationScreen(),
            ),

            const SizedBox(height: 20),

            dashboardCard(
              context,
              "Students",
              Icons.people,
              Colors.green,
              const RegisteredStudentsScreen(),
            ),

            const SizedBox(height: 20),

            dashboardCard(
              context,
              "Dashboard",
              Icons.bar_chart,
              Colors.deepPurple,
              const ReportsScreen(),
            ),
          ],
        ),
      ),
        ) );
  }

  Widget dashboardCard(
      BuildContext context,
      String title,
      IconData icon,
      Color color,
      Widget screen,
      ) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => screen,
          ),
        );
      },

      child: Container(
        height: 110,

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
          BorderRadius.circular(20),

          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 10,
            )
          ],
        ),

        child: Row(
          children: [

            const SizedBox(width: 20),

            CircleAvatar(
              radius: 30,
              backgroundColor:
              color.withOpacity(.15),
              child: Icon(
                icon,
                color: color,
                size: 30,
              ),
            ),

            const SizedBox(width: 20),

            Text(
              title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight:
                FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}