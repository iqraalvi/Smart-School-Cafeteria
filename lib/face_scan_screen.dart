import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'face_service.dart';
import 'scan_verification_screen.dart';

class FaceScanScreen extends StatefulWidget {
  final String orderId;
  final String childId;

  const FaceScanScreen({
    super.key,
    required this.orderId,
    required this.childId,
  });

  @override
  State<FaceScanScreen> createState() =>
      _FaceScanScreenState();
}

class _FaceScanScreenState
    extends State<FaceScanScreen> {

  File? scannedImage;
  bool isLoading = false;

  Future<void> scanStudent() async {

    final XFile? image =
    await ImagePicker().pickImage(
      source: ImageSource.camera,
    );

    if (image == null) return;

    setState(() {
      isLoading = true;
      scannedImage = File(image.path);
    });

    try {
      print("COMPRESSING SCAN IMAGE AND CORRECTING ROTATION...");
      final compressed = await FlutterImageCompress.compressWithFile(
        image.path,
        quality: 40,
      );

      if (compressed == null) {
        throw Exception("Failed to process scanned image.");
      }

      // Write to a temporary file
      final tempDir = Directory.systemTemp;
      final tempFile = File('${tempDir.path}/temp_scan_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await tempFile.writeAsBytes(compressed);

      print("EXTRACTING PROBE EMBEDDING...");
      final embedding = await FaceService.instance.getEmbedding(tempFile);

      // Clean up the temporary file
      try {
        if (await tempFile.exists()) {
          await tempFile.delete();
        }
      } catch (e) {
        print("Temp file deletion failed: $e");
      }

      if (!mounted) return;

      if (embedding == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("No face detected in scan. Please scan again with a clear face."),
          ),
        );
        setState(() {
          isLoading = false;
        });
        return;
      }

      setState(() {
        isLoading = false;
      });

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              ScanVerificationScreen(
                orderId: widget.orderId,
                childId: widget.childId,
                scannedProbeEmbedding: embedding,
              ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Scan Error: ${e.toString()}")),
        );
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        backgroundColor: Colors.orange,
        title: const Text(
          "Scan Student",
          style: TextStyle(
            color: Colors.white,
          ),
        ),
      ),

      body: Padding(
        padding:
        const EdgeInsets.all(20),

        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,

          children: [

            Container(
              width: double.infinity,
              height: 250,

              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius:
                BorderRadius.circular(20),
              ),

              child: isLoading
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(color: Colors.orange),
                          SizedBox(height: 15),
                          Text("Extracting face features..."),
                        ],
                      ),
                    )
                  : scannedImage == null
                      ? const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.face,
                              size: 100,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 10),
                            Text(
                              "No Face Scanned",
                            ),
                          ],
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image.file(
                            scannedImage!,
                            fit: BoxFit.cover,
                          ),
                        ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 55,

              child: isLoading
                  ? null
                  : ElevatedButton.icon(
                      onPressed: scanStudent,
                      icon: const Icon(
                        Icons.camera_alt,
                      ),
                      label: const Text(
                        "SCAN STUDENT",
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}