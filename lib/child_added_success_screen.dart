import 'dart:convert';
import 'package:flutter/material.dart';

import 'registered_students_screen.dart';

class ChildAddedSuccessScreen
    extends StatelessWidget {

  final String studentName;
  final String className;
  final String rollNo;
  final String parentName;
  final String imageUrl;

  const ChildAddedSuccessScreen({
    super.key,
    required this.studentName,
    required this.className,
    required this.rollNo,
    required this.parentName,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor:
      const Color(0xffF6F8FC),

      body: Center(
        child: Padding(
          padding:
          const EdgeInsets.all(20),

          child: Column(
            mainAxisAlignment:
            MainAxisAlignment.center,

            children: [

              const Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 120,
              ),

              const SizedBox(height: 20),

              CircleAvatar(
                radius: 60,
                backgroundImage:
                MemoryImage(
                  base64Decode(imageUrl),
                ),
              ),

              const SizedBox(height: 20),

              Text(
                studentName,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight:
                  FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text("Class: $className"),
              Text("Roll No: $rollNo"),
              Text("Parent: $parentName"),

              const SizedBox(height: 30),

              ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                      const RegisteredStudentsScreen(),
                    ),
                  );
                },
                child:
                const Text("VIEW STUDENTS"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}