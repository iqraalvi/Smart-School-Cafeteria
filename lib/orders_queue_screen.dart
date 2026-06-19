import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'face_scan_screen.dart';
import 'menu_management_screen.dart';

class OrdersQueueScreen extends StatefulWidget {
  const OrdersQueueScreen({super.key});

  @override
  State<OrdersQueueScreen> createState() => _OrdersQueueScreenState();
}

class _OrdersQueueScreenState extends State<OrdersQueueScreen> {
  String searchText = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF4F6FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
            "Cafeteria Queue",
            style: TextStyle(color: Color(0xff1A1D26), fontWeight: FontWeight.bold, fontSize: 20)
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.restaurant_menu_rounded, color: Color(0xffFF6B35), size: 26),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MenuManagementScreen())),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Column(
        children: [
          // --- Premium Search Bar ---
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 4))
                ],
              ),
              child: TextField(
                onChanged: (value) => setState(() => searchText = value.toLowerCase()),
                decoration: InputDecoration(
                  hintText: "Search student, class, roll no...",
                  hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                  prefixIcon: const Icon(Icons.search_rounded, color: Color(0xffFF6B35)),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),

          // --- Orders Stream ---
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("orders")
                  .where("status", isEqualTo: "pending")
                  .snapshots(),
              builder: (context, ordersSnapshot) {
                if (ordersSnapshot.hasError) return Center(child: Text("Error: ${ordersSnapshot.error}"));
                if (ordersSnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xffFF6B35)));
                }

                final orderDocs = ordersSnapshot.data!.docs;

                // 🌟 FIX: We use a single FutureBuilder to safely evaluate all student cross-references
                return FutureBuilder<List<Map<String, dynamic>>>(
                  future: _processValidOrders(orderDocs),
                  builder: (context, processedSnapshot) {
                    if (processedSnapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: Color(0xffFF6B35)));
                    }

                    final filteredOrders = processedSnapshot.data ?? [];

                    if (filteredOrders.isEmpty) {
                      return const Center(
                        child: Text("No Pending Orders Found", style: TextStyle(fontSize: 15, color: Colors.grey, fontWeight: FontWeight.w500)),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      physics: const BouncingScrollPhysics(),
                      itemCount: filteredOrders.length,
                      itemBuilder: (context, index) {
                        final currentOrder = filteredOrders[index];

                        return Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 12, offset: const Offset(0, 4))
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: const Color(0xffFF6B35).withOpacity(0.08),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.person_rounded, color: Color(0xffFF6B35), size: 24),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            currentOrder["studentName"],
                                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xff1A1D26)),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            "Class ${currentOrder["className"]}  •  Roll No ${currentOrder["rollNo"]}",
                                            style: TextStyle(color: Colors.grey.shade500, fontSize: 12, fontWeight: FontWeight.w500),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: const Color(0xffFF9F1C).withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Text(
                                          "PREPARING",
                                          style: TextStyle(color: Color(0xffFF9F1C), fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 0.5)
                                      ),
                                    ),
                                  ],
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 14),
                                  child: Divider(color: Color(0xffF4F6FA), height: 1, thickness: 1.5),
                                ),
                                const Text("ITEMS ORDERED", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
                                const SizedBox(height: 5),
                                Text(
                                    currentOrder["itemNames"].isEmpty ? "No Items Listed" : currentOrder["itemNames"],
                                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xff2D3142))
                                ),
                                const SizedBox(height: 16),
                                SizedBox(
                                  width: double.infinity,
                                  height: 48,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xffFF6B35),
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                    ),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => FaceScanScreen(
                                            orderId: currentOrder["orderId"],
                                            childId: currentOrder["childId"],
                                          ),
                                        ),
                                      );
                                    },
                                    child: const Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.face_unlock_rounded, color: Colors.white, size: 18),
                                        SizedBox(width: 8),
                                        Text("SCAN & VERIFY", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 0.5)),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // 🌟 HELPER METHOD: Process orders, filter out deleted students, and handle search filters synchronously
  Future<List<Map<String, dynamic>>> _processValidOrders(List<QueryDocumentSnapshot> orderDocs) async {
    List<Map<String, dynamic>> verifiedList = [];

    for (var doc in orderDocs) {
      final Map<String, dynamic> orderData = doc.data() as Map<String, dynamic>;
      final String childId = orderData["childId"] ?? "";

      // Fetch student snapshot instantly
      final studentDoc = await FirebaseFirestore.instance.collection("students").doc(childId).get();

      // If student is completely deleted from school database, ignore this order!
      if (!studentDoc.exists) continue;

      final Map<String, dynamic> studentData = studentDoc.data() as Map<String, dynamic>;

      String studentName = studentData["name"] ?? orderData["childName"] ?? "Unknown Student";
      String className = studentData["className"] ?? orderData["className"] ?? "N/A";
      String rollNo = studentData["rollNo"]?.toString() ?? orderData["rollNo"]?.toString() ?? "N/A";

      // Apply Local UI Text Search matching
      final nameLower = studentName.toLowerCase();
      final classLower = className.toLowerCase();
      final rollLower = rollNo.toLowerCase();

      if (searchText.isNotEmpty &&
          !nameLower.contains(searchText) &&
          !classLower.contains(searchText) &&
          !rollLower.contains(searchText)) {
        continue;
      }

      // Format clean string names for food items ordered
      final List<dynamic> items = orderData["items"] is List ? orderData["items"] : [];
      final itemNames = items.map((item) {
        if (item is Map) return item["name"] ?? "";
        return item.toString();
      }).where((name) => name.isNotEmpty).join(", ");

      verifiedList.add({
        "orderId": doc.id,
        "childId": childId,
        "studentName": studentName,
        "className": className,
        "rollNo": rollNo,
        "itemNames": itemNames,
      });
    }

    return verifiedList;
  }
}
