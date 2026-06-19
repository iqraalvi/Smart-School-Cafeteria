import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  static final FirebaseFirestore firestore = FirebaseFirestore.instance;

  // --- Student aur Parent registration logic ---
  static Future<void> saveStudent({
    required String name,
    required String className,
    required String rollNo,
    required String parentName,
    required String parentEmail,
    required String imageBase64,
    List<double>? embedding,
  }) async {
    final parentQuery = await firestore
        .collection("parents")
        .where("email", isEqualTo: parentEmail.trim())
        .get();

    String parentId;

    if (parentQuery.docs.isNotEmpty) {
      parentId = parentQuery.docs.first.id;
    } else {
      final parentRef = await firestore.collection("parents").add({
        "parentName": parentName,
        "email": parentEmail.trim().toLowerCase(),
        "password": parentEmail, // Default password
        "createdAt": FieldValue.serverTimestamp(),
      });
      parentId = parentRef.id;
    }

    final studentRef = firestore.collection("students").doc();
    await studentRef.set({
      "studentId": studentRef.id,
      "name": name,
      "className": className,
      "rollNo": rollNo,
      "parentName": parentName,
      "parentEmail": parentEmail.trim().toLowerCase(),
      "parentId": parentId,
      "imageBase64": imageBase64,
      "embedding": embedding ?? [],
      "createdAt": FieldValue.serverTimestamp(),
    });
  }

  // --- Wallet Initialization ---
  static Future<void> createWalletIfNotExists() async {
    final doc = await firestore.collection("wallet").doc("parentWallet").get();
    if (!doc.exists) {
      await firestore.collection("wallet").doc("parentWallet").set({
        "balance": 8000,
      });
    }
  }

  // --- ORDER SAVING LOGIC (With Status & Timestamp) ---
  static Future<void> saveOrder({
    required String childId,
    required String childName,
    required List<Map<String, dynamic>> items,
  }) async {
    final studentDoc = await firestore.collection("students").doc(childId).get();

    String className = "";
    String rollNo = "";

    if (studentDoc.exists) {
      final data = studentDoc.data()!;
      className = data["className"] ?? "";
      rollNo = data["rollNo"] ?? "";
    }

    // 1. Clean items: Image hata di hai taake Firestore 1MB limit hit na kare
    List<Map<String, dynamic>> cleanedItems = items.map((item) {
      var priceVal = item["price"];
      int finalPrice = 0;
      if (priceVal is num) {
        finalPrice = priceVal.toInt();
      } else if (priceVal is String) {
        finalPrice = int.tryParse(priceVal) ?? 0;
      }

      return {
        "name": item["name"] ?? "Unknown Item",
        "price": finalPrice,
      };
    }).toList();

    // 2. Safe calculation
    int calculatedTotalPrice = cleanedItems.fold(
      0, (sum, item) => sum + (item["price"] as int),
    );

    final orderRef = firestore.collection("orders").doc();

    await orderRef.set({
      "orderId": orderRef.id,
      "childId": childId,
      "childName": childName,
      "className": className,
      "rollNo": rollNo,
      "items": cleanedItems,
      "totalItems": cleanedItems.length,
      "totalPrice": calculatedTotalPrice,
      "status": "pending", // Shuru mein status hamesha pending hoga
      "createdAt": FieldValue.serverTimestamp(), // Timing ke liye zaroori hai
    });
  }

  // --- Wallet Deduction (Crash Proof Data Types) ---
  static Future<void> deductWallet(int totalPrice) async {
    final walletDoc = await firestore.collection("wallet").doc("parentWallet").get();
    if (!walletDoc.exists) throw Exception("Wallet Not Found");

    var rawBalance = walletDoc["balance"] ?? 0;
    int currentBalance = 0;

    if (rawBalance is num) {
      currentBalance = rawBalance.toInt();
    } else if (rawBalance is String) {
      currentBalance = int.tryParse(rawBalance) ?? 0;
    }

    if (currentBalance < totalPrice) {
      throw Exception("Insufficient Balance");
    }

    await firestore.collection("wallet").doc("parentWallet").update({
      "balance": currentBalance - totalPrice,
    });
  }

  // --- Get Wallet Balance (Safe Cast) ---
  static Future<int> getWalletBalance() async {
    final doc = await firestore.collection("wallet").doc("parentWallet").get();
    if (!doc.exists) return 0;

    var rawBalance = doc["balance"] ?? 0;
    if (rawBalance is num) {
      return rawBalance.toInt();
    } else if (rawBalance is String) {
      return int.tryParse(rawBalance) ?? 0;
    }
    return 0;
  }

  // --- ORDER COMPLETION (Deliver Button Logic) ---
  static Future<void> completeOrder(String orderId) async {
    await firestore.collection("orders").doc(orderId).update({
      "status": "completed", // Ye status update hote hi Parent App pe 'Delivered' show hoga
      "completedAt": FieldValue.serverTimestamp(),
    });
  }

  // --- Fetching Orders for specific child ---
  static Future<List<QueryDocumentSnapshot>> getStudentOrders(String childId) async {
    final result = await firestore
        .collection("orders")
        .where("childId", isEqualTo: childId)
        .orderBy("createdAt", descending: true) // Latest order upar aayega
        .get();

    return result.docs;
  }

  // --- DELETE STUDENT & CORRESPONDING PENDING ORDERS ---
  static Future<void> deleteStudentAndOrders(String studentId) async {
    final batch = firestore.batch();

    // 1. Student document ki reference target karein aur batch mein dalein
    final studentRef = firestore.collection("students").doc(studentId);
    batch.delete(studentRef);

    // 2. Is specific child ke saare 'pending' orders find karein
    final pendingOrdersQuery = await firestore
        .collection("orders")
        .where("childId", isEqualTo: studentId)
        .where("status", isEqualTo: "pending")
        .get();

    // 3. Har pending order ko batch delete mein add karein
    for (var doc in pendingOrdersQuery.docs) {
      batch.delete(doc.reference);
    }

    // 4. Batch ko atomic commit karein (Ya sab kuch delete hoga ya kuch bhi nahi)
    await batch.commit();
  }
}