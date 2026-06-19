import 'dart:convert';
import 'dart:io';
import 'face_service.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

import 'firebase_service.dart';
import 'child_added_success_screen.dart';

class FaceRegistrationScreen extends StatefulWidget {
  const FaceRegistrationScreen({super.key});

  @override
  State<FaceRegistrationScreen> createState() =>
      _FaceRegistrationScreenState();
}

class _FaceRegistrationScreenState
    extends State<FaceRegistrationScreen> {

  final ImagePicker picker =
  ImagePicker();

  File? selectedImage;

  bool isLoading = false;

  final nameController =
  TextEditingController();

  final classController =
  TextEditingController();

  final rollController =
  TextEditingController();

  final parentController =
  TextEditingController();

  final parentEmailController =
  TextEditingController();

  Future<void> openCamera() async {

    final XFile? image =
    await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 90,
      maxWidth: 1280,
      preferredCameraDevice:
      CameraDevice.front,
    );
    if (image != null) {

      print("CAMERA IMAGE = ${image.path}");

      setState(() {
        selectedImage = File(image.path);
      });
    }
  }

  Future<void> openGallery() async {

    final XFile? image =
    await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (image != null) {

      setState(() {

        selectedImage =
            File(image.path);
      });
    }
  }

  Future<void> saveStudent() async {

    print("SAVE STUDENT CLICKED");

    if (selectedImage == null ||
        nameController.text.isEmpty ||
        classController.text.isEmpty ||
        rollController.text.isEmpty ||
        parentController.text.isEmpty ||
        parentEmailController.text.isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Complete all fields"),
        ),
      );

      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      print("COMPRESSING IMAGE AND CORRECTING ROTATION...");
      final compressed = await FlutterImageCompress.compressWithFile(
        selectedImage!.path,
        quality: 40,
      );

      if (compressed == null) {
        throw Exception("Failed to process/compress the selected image.");
      }

      // Write compressed and auto-rotated bytes to a temporary file for face detection
      final tempDir = Directory.systemTemp;
      final tempFile = File('${tempDir.path}/temp_face_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await tempFile.writeAsBytes(compressed);

      print("CHECKING FACE ON CONVERTED IMAGE...");
      final faces = await FaceService.instance.detectFaces(tempFile);
      final count = faces.length;
      List<double>? embedding;

      if (count == 1) {
        embedding = await FaceService.instance.getEmbedding(tempFile);
      }

      // Clean up the temporary file after face check and embedding generation
      try {
        if (await tempFile.exists()) {
          await tempFile.delete();
        }
      } catch (e) {
        print("Temp file deletion failed: $e");
      }

      if (!mounted) return;

      if (count == 0) {
        ScaffoldMessenger.of(context)
            .showSnackBar(
          const SnackBar(
            content: Text(
              "No face detected",
            ),
          ),
        );

        setState(() {
          isLoading = false;
        });

        return;
      }

      if (count > 1) {

        ScaffoldMessenger.of(context)
            .showSnackBar(
          const SnackBar(
            content: Text(
              "Only one face allowed",
            ),
          ),
        );

        setState(() {
          isLoading = false;
        });

        return;
      }

      if (embedding == null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(
          const SnackBar(
            content: Text(
              "Failed to extract face features. Please try another image.",
            ),
          ),
        );

        setState(() {
          isLoading = false;
        });

        return;
      }

      String imageBase64 = base64Encode(compressed);

      await FirebaseService.saveStudent(

        name:
        nameController.text.trim(),

        className:
        classController.text.trim(),

        rollNo:
        rollController.text.trim(),

        parentName:
        parentController.text.trim(),

        parentEmail:
        parentEmailController.text.trim(),

        imageBase64:
        imageBase64,
        embedding: embedding,
      );

      if (!mounted) return;

      Navigator.pushReplacement(

        context,

        MaterialPageRoute(

          builder: (_) =>
              ChildAddedSuccessScreen(

                studentName:
                nameController.text,

                className:
                classController.text,

                rollNo:
                rollController.text,

                parentName:
                parentController.text,

                imageUrl:
                imageBase64,
              ),
        ),
      );

    } catch (e) {

      ScaffoldMessenger.of(context)
          .showSnackBar(

        SnackBar(
          content:
          Text(e.toString()),
        ),
      );

    } finally {

      if (mounted) {

        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Widget buildField({
    required String hint,
    required TextEditingController controller,
  }) {

    return Padding(

      padding:
      const EdgeInsets.only(
          bottom: 15),

      child: TextField(

        controller: controller,

        decoration: InputDecoration(

          hintText: hint,

          border:
          OutlineInputBorder(
            borderRadius:
            BorderRadius.circular(
                15),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        backgroundColor:
        Colors.blue,
        title: const Text(
          "Register Student",
          style: TextStyle(
            color: Colors.white,
          ),
        ),
      ),

      body: SingleChildScrollView(

        padding:
        const EdgeInsets.all(20),

        child: Column(

          children: [

            CircleAvatar(
              radius: 70,

              backgroundImage:
              selectedImage != null
                  ? FileImage(
                  selectedImage!)
                  : null,

              child:
              selectedImage == null
                  ? const Icon(
                Icons.person,
                size: 70,
              )
                  : null,
            ),

            const SizedBox(height: 20),

            Row(

              children: [

                Expanded(
                  child:
                  ElevatedButton(
                    onPressed:
                    openCamera,
                    child:
                    const Text(
                      "Camera",
                    ),
                  ),
                ),

                const SizedBox(width: 15),

                Expanded(
                  child:
                  ElevatedButton(
                    onPressed:
                    openGallery,
                    child:
                    const Text(
                      "Gallery",
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            buildField(
              hint:
              "Student Name",
              controller:
              nameController,
            ),

            buildField(
              hint: "Class",
              controller:
              classController,
            ),

            buildField(
              hint:
              "Roll Number",
              controller:
              rollController,
            ),

            buildField(
              hint:
              "Parent Name",
              controller:
              parentController,
            ),

            buildField(
              hint: "Parent Email",
              controller: parentEmailController,
            ),
            const SizedBox(height: 20),

            SizedBox(

              width:
              double.infinity,
              height: 55,


              child: ElevatedButton(
              onPressed:
              isLoading
              ? null
              : saveStudent,
              child: isLoading
                  ? const CircularProgressIndicator(
                color: Colors.white,
              )
                  : const Text(
                "SAVE STUDENT",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            )
          ],
        ),
      ),
    );
  }
}
