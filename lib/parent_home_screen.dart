import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'parent_menu_screen.dart';

class ParentHomeScreen extends StatelessWidget {
  final String parentEmail;

  const ParentHomeScreen({super.key, required this.parentEmail});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffFDF8F2),
      appBar: AppBar(
        toolbarHeight: 85,
        backgroundColor: const Color(0xffFDF8F2),
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        title: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection("students")
              .where("parentEmail", isEqualTo: parentEmail.trim().toLowerCase())
              .snapshots(),
          builder: (context, snapshot) {
            String parentName = "Parent";
            if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
              parentName = snapshot.data!.docs.first["parentName"] ?? "Parent";
            }
            return Row(
              children: [
                Container(
                  height: 52,
                  width: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xff1A6B5A), Color(0xff0D9474)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xff1A6B5A).withValues(alpha: 0.35),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      parentName.isNotEmpty ? parentName[0].toUpperCase() : "P",
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Good day 🌿",
                          style: TextStyle(
                              color: Colors.brown.shade300, fontSize: 12)),
                      const SizedBox(height: 3),
                      Text(
                        parentName,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Color(0xff1C1C1E),
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 18),
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                    color: Colors.brown.withValues(alpha: 0.08), blurRadius: 12)
              ],
            ),
            child: const Icon(Icons.notifications_none_rounded,
                color: Color(0xff1A6B5A), size: 22),
          ),
        ],
      ),
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection("students")
              .where("parentEmail",
              isEqualTo: parentEmail.trim().toLowerCase())
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                  child: CircularProgressIndicator(
                      color: Color(0xff1A6B5A)));
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(
                  child: Text("No records found.",
                      style: TextStyle(color: Colors.grey)));
            }

            final children = snapshot.data!.docs;

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding:
              const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Wallet Card ──────────────────────────────────
                  _buildWalletCard(),
                  const SizedBox(height: 28),

                  // ── My Children ──────────────────────────────────
                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 20,
                        decoration: BoxDecoration(
                          color: const Color(0xff1A6B5A),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text("My Children",
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Color(0xff1C1C1E),
                              letterSpacing: -0.3)),
                    ],
                  ),
                  const SizedBox(height: 14),

                  Column(
                    children: List.generate(children.length, (index) {
                      final child = children[index];
                      final data = child.data() as Map<String, dynamic>;
                      return _buildChildCard(context, child.id, data);
                    }),
                  ),

                  const SizedBox(height: 24),

                  // ── Today's Special ──────────────────────────────
                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 20,
                        decoration: BoxDecoration(
                          color: const Color(0xffE07B39),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text("Today's Special",
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Color(0xff1C1C1E),
                              letterSpacing: -0.3)),
                      const Spacer(),
                      GestureDetector(
                        onTap: () {
                          if (children.isNotEmpty) {
                            final first = children.first;
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ParentMenuScreen(
                                  childId: first.id,
                                  childName: first["name"] ?? "",
                                  parentEmail: parentEmail,
                                ),
                              ),
                            );
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color:
                            const Color(0xffE07B39).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text("View All",
                              style: TextStyle(
                                  color: Color(0xffE07B39),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // ✅ Fixed 3 items — no scroll
                  _buildTodaySpecial(context, children),

                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ── Wallet Card ────────────────────────────────────────────────────
  Widget _buildWalletCard() {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection("wallet")
          .doc("parentWallet")
          .snapshots(),
      builder: (context, snapshot) {
        int balance = 0;
        if (snapshot.hasData && snapshot.data!.exists) {
          balance = snapshot.data!["balance"] ?? 0;
        }
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(26, 24, 26, 26),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xff0D4F40), Color(0xff1A6B5A), Color(0xff0D9474)],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xff0D4F40).withValues(alpha: 0.4),
                blurRadius: 30,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("School Wallet",
                      style: TextStyle(
                          color: Colors.white60,
                          fontSize: 14,
                          letterSpacing: 0.5)),
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.account_balance_wallet_outlined,
                        color: Colors.white, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "Rs $balance",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                        color: Color(0xff5DFFB8), shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  const Text("Available Balance",
                      style: TextStyle(color: Colors.white60, fontSize: 12)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // ── Child Card ─────────────────────────────────────────────────────
  Widget _buildChildCard(
      BuildContext context, String id, Map<String, dynamic> data) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.brown.withValues(alpha: 0.06),
              blurRadius: 16,
              offset: const Offset(0, 5))
        ],
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xffE8F5F1),
              border: Border.all(
                  color: const Color(0xff1A6B5A).withValues(alpha: 0.2), width: 2),
            ),
            child: ClipOval(
              child: data["imageBase64"] != null &&
                  data["imageBase64"].toString().isNotEmpty
                  ? Image.memory(base64Decode(data["imageBase64"]),
                  fit: BoxFit.cover)
                  : const Icon(Icons.person,
                  color: Color(0xff1A6B5A), size: 26),
            ),
          ),
          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data["name"] ?? "",
                    style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: Color(0xff1C1C1E))),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xffF0FAF6),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text("Class ${data["className"] ?? ""}",
                          style: const TextStyle(
                              color: Color(0xff1A6B5A),
                              fontSize: 11,
                              fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(width: 6),
                    Text("Roll ${data["rollNo"] ?? ""}",
                        style: TextStyle(
                            color: Colors.grey.shade400, fontSize: 11)),
                  ],
                ),
              ],
            ),
          ),

          // Order status badge
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection("orders")
                .where("childId", isEqualTo: id)
                .orderBy("createdAt", descending: true)
                .limit(1)
                .snapshots(),
            builder: (context, snap) {
              if (!snap.hasData || snap.data!.docs.isEmpty)
                return const SizedBox();
              final status = snap.data!.docs.first["status"] ?? "";
              if (status.isEmpty) return const SizedBox();
              final isDone = status == "completed";
              return Container(
                margin: const EdgeInsets.only(right: 8),
                padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isDone
                      ? Colors.green.shade50
                      : Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isDone ? "✓ Done" : "⏳ Pending",
                  style: TextStyle(
                      color: isDone ? Colors.green.shade700 : Colors.orange.shade800,
                      fontSize: 10,
                      fontWeight: FontWeight.bold),
                ),
              );
            },
          ),

          // Menu button
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ParentMenuScreen(
                  childId: id,
                  childName: data["name"] ?? "",
                  parentEmail: parentEmail,
                ),
              ),
            ),
            child: Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [Color(0xff1A6B5A), Color(0xff0D9474)]),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                      color: const Color(0xff1A6B5A).withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3))
                ],
              ),
              child: const Text("Menu",
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }

  // ── Today's Special — Fixed 3 items, no scroll ─────────────────────
  Widget _buildTodaySpecial(
      BuildContext context, List<QueryDocumentSnapshot> children) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection("menu")
          .limit(3) // ✅ Sirf 3 items
          .snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const SizedBox(
              height: 80,
              child: Center(
                  child:
                  CircularProgressIndicator(color: Color(0xffE07B39))));
        }
        final docs = snap.data!.docs;
        if (docs.isEmpty) {
          return const Padding(
              padding: EdgeInsets.all(12),
              child: Text("No menu available today"));
        }

        // ✅ Column instead of ListView — fixed, no scroll
        return Column(
          children: List.generate(docs.length, (index) {
            final food = docs[index].data() as Map<String, dynamic>;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                      color: Colors.brown.withValues(alpha: 0.06),
                      blurRadius: 14,
                      offset: const Offset(0, 4))
                ],
              ),
              child: Row(
                children: [
                  // Food image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: SizedBox(
                      width: 60,
                      height: 60,
                      child: food["imageBase64"] != null &&
                          food["imageBase64"].toString().isNotEmpty
                          ? Image.memory(
                          base64Decode(food["imageBase64"]),
                          fit: BoxFit.cover)
                          : Container(
                          color: const Color(0xffFFF0E5),
                          child: const Center(
                              child: Icon(Icons.fastfood,
                                  color: Color(0xffE07B39), size: 28))),
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Name + category
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(food["name"] ?? "",
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                color: Color(0xff1C1C1E)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 4),
                        Text(food["category"] ?? "",
                            style: TextStyle(
                                color: Colors.grey.shade400,
                                fontSize: 12)),
                      ],
                    ),
                  ),

                  // Price pill
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xffFFF0E5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "Rs ${food["price"] ?? '0'}",
                      style: const TextStyle(
                          color: Color(0xffE07B39),
                          fontWeight: FontWeight.w800,
                          fontSize: 13),
                    ),
                  ),
                ],
              ),
            );
          }),
        );
      },
    );
  }
}
