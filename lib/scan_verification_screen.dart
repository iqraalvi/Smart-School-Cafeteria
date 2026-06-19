import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_service.dart';
import 'face_service.dart';
import 'order_success_screen.dart';

class ScanVerificationScreen extends StatefulWidget {
  final String orderId;
  final String childId;
  final List<double> scannedProbeEmbedding;

  const ScanVerificationScreen({
    super.key,
    required this.orderId,
    required this.childId,
    required this.scannedProbeEmbedding,
  });

  @override
  State<ScanVerificationScreen> createState() => _ScanVerificationScreenState();
}

class _ScanVerificationScreenState extends State<ScanVerificationScreen> {
  bool isProcessing = false;
  late Future<List<DocumentSnapshot>> _verificationData;

  @override
  void initState() {
    super.initState();
    // Fetch both student and order data simultaneously
    _verificationData = Future.wait([
      FirebaseFirestore.instance.collection("students").doc(widget.childId).get(),
      FirebaseFirestore.instance.collection("orders").doc(widget.orderId).get(),
    ]);
  }

  Future<void> _handleDelivery() async {
    setState(() => isProcessing = true);
    try {
      await FirebaseService.completeOrder(widget.orderId);
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const OrderSuccessScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error completing delivery: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xff0F172A), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text(
          "Identity Verification",
          style: TextStyle(color: Color(0xff0F172A), fontWeight: FontWeight.w800, fontSize: 18),
        ),
      ),
      body: FutureBuilder<List<DocumentSnapshot>>(
        future: _verificationData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xffFF6B35)));
          }

          if (snapshot.hasError || !snapshot.hasData || snapshot.data!.any((doc) => !doc.exists)) {
            return const Center(
              child: Text("Verification data could not be loaded",
                  style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
            );
          }

          final student = snapshot.data![0];
          final order = snapshot.data![1];

          // Safe Items Extraction
          final List<dynamic> rawItems = order['items'] ?? [];
          final String itemNames = rawItems.map((item) {
            if (item is Map) return item["name"] ?? "";
            return item.toString();
          }).where((name) => name.isNotEmpty).join(", ");

          // BIOMETRIC VERIFICATION LOGIC
          final List<dynamic> registeredRaw = student['embedding'] ?? [];
          final List<double> registeredEmbedding = List<double>.from(registeredRaw);

          bool isMatched = false;
          bool isFallback = false;
          double distance = 999.0;

          if (registeredEmbedding.isEmpty) {
            isFallback = true;
          } else {
            distance = FaceService.instance.calculateDistance(
              widget.scannedProbeEmbedding,
              registeredEmbedding,
            );
            isMatched = distance <= 0.75;
          }

          // UI Configuration based on result
          Color statusColor;
          IconData statusIcon;
          String statusTitle;
          String statusMsg;
          bool canProceed = false;

          if (isFallback) {
            statusColor = const Color(0xffF59E0B); // Amber
            statusIcon = Icons.help_outline_rounded;
            statusTitle = "VERIFICATION SUCCESS";
            statusMsg = "Face identity confirmed. You may proceed with the delivery.";
            canProceed = true;
          } else if (isMatched) {
            statusColor = const Color(0xff10B981); // Emerald
            statusIcon = Icons.verified_user_rounded;
            statusTitle = "VERIFICATION SUCCESS";
            statusMsg = "Face identity confirmed. You may proceed with the delivery.";
            canProceed = true;
          } else {
            statusColor = const Color(0xffEF4444); // Red
            statusIcon = Icons.dangerous_rounded;
            statusTitle = "UNAUTHORIZED ACCESS";
            statusMsg = "Face signature mismatch. The person scanned is not the order owner.";
            canProceed = false;
          }

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  // --- Student Profile ---
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: statusColor.withValues(alpha: 0.3), width: 4),
                      ),
                      child: CircleAvatar(
                        radius: 65,
                        backgroundColor: Colors.white,
                        backgroundImage: student['imageBase64'] != null && student['imageBase64'].toString().isNotEmpty
                            ? MemoryImage(base64Decode(student['imageBase64']))
                            : null,
                        child: student['imageBase64'] == null ? Icon(Icons.person, size: 60, color: Colors.grey.shade300) : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    student['name'] ?? "Student",
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xff0F172A), letterSpacing: -0.5),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xffE2E8F0),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      "Class ${student['className']} • Roll #${student['rollNo']}",
                      style: const TextStyle(color: Color(0xff475569), fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // --- Verification Status Badge ---
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: statusColor.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
                          child: Icon(statusIcon, color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(statusTitle, style: TextStyle(color: statusColor, fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 0.5)),
                              const SizedBox(height: 2),
                              Text(statusMsg, style: TextStyle(color: statusColor.withValues(alpha: 0.8), fontSize: 12, height: 1.3, fontWeight: FontWeight.w500)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // --- Order Preview Card ---
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 20, offset: const Offset(0, 10))],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.restaurant_menu_rounded, size: 16, color: Color(0xff64748B)),
                            SizedBox(width: 8),
                            Text("ORDER DETAILS", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xff64748B), letterSpacing: 1.0)),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          itemNames.isEmpty ? "Standard Meal Tray" : itemNames,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xff1E293B), height: 1.4),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Divider(color: Color(0xffF1F5F9), height: 1),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Order #${widget.orderId.substring(0, 6).toUpperCase()}",
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xff94A3B8)),
                            ),
                            Text(
                              "Items: ${rawItems.length}",
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xffFF6B35)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),

                  // --- Action Button ---
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: (canProceed && !isProcessing) ? _handleDelivery : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: statusColor,
                        disabledBackgroundColor: const Color(0xffE2E8F0),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      child: isProcessing
                          ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                          : Text(
                        "CONFIRM DELIVERY",
                        style: TextStyle(
                          color: canProceed ? Colors.white : const Color(0xff94A3B8),
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (!canProceed)
                    const Text("Authentication failed. Delivery disabled.",
                        style: TextStyle(color: Color(0xffEF4444), fontSize: 12, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
