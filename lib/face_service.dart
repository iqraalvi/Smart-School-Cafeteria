import 'dart:developer';
import 'dart:io';
import 'dart:math' hide log;

import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

class FaceService {
  static final FaceService instance = FaceService._internal();

  FaceService._internal();

  late Interpreter interpreter;
  bool modelLoaded = false;

  Future<void> initialize() async {
    if (modelLoaded) return;

    interpreter = await Interpreter.fromAsset(
      'assets/models/mobilefacenet.tflite',
    );

    log(
      "Input Shape: ${interpreter.getInputTensor(0).shape}",
    );

    log(
      "Output Shape: ${interpreter.getOutputTensor(0).shape}",
    );

    modelLoaded = true;
    log("MobileFaceNet Loaded");
  }

  Future<List<Face>> detectFaces(
      File imageFile,
      ) async {
    print("DETECT FACES FUNCTION CALLED");
    print("IMAGE PATH = ${imageFile.path}");
    print("FILE EXISTS = ${await imageFile.exists()}");
    print("FILE LENGTH = ${await imageFile.length()}");
    try {
      final inputImage = InputImage.fromFilePath(
        imageFile.path,
      );

      final faceDetector = FaceDetector(
        options: FaceDetectorOptions(
          performanceMode: FaceDetectorMode.fast,
          minFaceSize: 0.05,
        ),
      );
      final faces =
      await faceDetector.processImage(
        inputImage,
      );
      print("DETECTED FACES = ${faces.length}");
      await faceDetector.close();

      return faces;
    } catch (e, stack) {
      print("FACE DETECTION ERROR: $e");
      print(stack);
      return [];
    }
  }

  Future<bool> hasSingleFace(
      File imageFile,
      ) async {
    final faces =
    await detectFaces(imageFile);

    return faces.length == 1;
  }
  Future<int> faceCount(
      File imageFile,
      ) async {

    final faces =
    await detectFaces(imageFile);

    print(
      "FACES DETECTED = ${faces.length}",
    );

    return faces.length;
  }

  Future<List<double>?> getEmbedding(File imageFile) async {
    try {
      final faces = await detectFaces(imageFile);
      if (faces.isEmpty) {
        print("getEmbedding: No faces detected.");
        return null;
      }
      final face = faces.first;

      final bytes = await imageFile.readAsBytes();
      final image = img.decodeImage(bytes);
      if (image == null) {
        print("getEmbedding: Failed to decode image.");
        return null;
      }

      final int left = max(0, face.boundingBox.left.toInt());
      final int top = max(0, face.boundingBox.top.toInt());
      final int width = min(image.width - left, face.boundingBox.width.toInt());
      final int height = min(image.height - top, face.boundingBox.height.toInt());

      final croppedFace = img.copyCrop(
        image,
        x: left,
        y: top,
        width: width,
        height: height,
      );

      final resizedFace = img.copyResize(
        croppedFace,
        width: 112,
        height: 112,
      );

      var input = List.generate(
        1,
        (_) => List.generate(
          112,
          (_) => List.generate(
            112,
            (_) => List.filled(3, 0.0),
          ),
        ),
      );

      for (int y = 0; y < 112; y++) {
        for (int x = 0; x < 112; x++) {
          final pixel = resizedFace.getPixel(x, y);
          input[0][y][x][0] = (pixel.r - 127.5) / 128.0;
          input[0][y][x][1] = (pixel.g - 127.5) / 128.0;
          input[0][y][x][2] = (pixel.b - 127.5) / 128.0;
        }
      }

      var output = List.filled(1 * 192, 0.0).reshape([1, 192]);
      interpreter.run(input, output);

      List<double> embedding = List<double>.from(output[0]);
      return embedding;
    } catch (e, stack) {
      print("getEmbedding ERROR: $e");
      print(stack);
      return null;
    }
  }

  double calculateDistance(List<double> e1, List<double> e2) {
    double sum = 0.0;
    for (int i = 0; i < e1.length; i++) {
      double diff = e1[i] - e2[i];
      sum += diff * diff;
    }
    return sqrt(sum);
  }

  void dispose() {
    interpreter.close();
  }
}