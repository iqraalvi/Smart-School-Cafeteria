import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditStudentScreen extends StatefulWidget {

  final String studentId;
  final String name;
  final String className;
  final String rollNo;

  const EditStudentScreen({
    super.key,
    required this.studentId,
    required this.name,
    required this.className,
    required this.rollNo,
  });

  @override
  State<EditStudentScreen> createState() =>
      _EditStudentScreenState();
}

class _EditStudentScreenState
    extends State<EditStudentScreen> {

  late TextEditingController nameController;
  late TextEditingController classController;
  late TextEditingController rollController;

  @override
  void initState() {
    super.initState();

    nameController =
        TextEditingController(
          text: widget.name,
        );

    classController =
        TextEditingController(
          text: widget.className,
        );

    rollController =
        TextEditingController(
          text: widget.rollNo,
        );
  }

  Future<void> updateStudent() async {

    await FirebaseFirestore.instance
        .collection("students")
        .doc(widget.studentId)
        .update({

      "name":
      nameController.text,

      "className":
      classController.text,

      "rollNo":
      rollController.text,
    });

    if (!mounted) return;

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title:
        const Text(
          "Edit Student",
        ),
      ),

      body: Padding(

        padding:
        const EdgeInsets.all(20),

        child: Column(

          children: [

            TextField(
              controller:
              nameController,
              decoration:
              const InputDecoration(
                labelText:
                "Student Name",
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller:
              classController,
              decoration:
              const InputDecoration(
                labelText:
                "Class",
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller:
              rollController,
              decoration:
              const InputDecoration(
                labelText:
                "Roll No",
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width:
              double.infinity,

              child:
              ElevatedButton(
                onPressed:
                updateStudent,
                child:
                const Text(
                  "UPDATE",
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}