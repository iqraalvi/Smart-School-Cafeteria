import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'cart_screen.dart';

class ParentMenuScreen extends StatefulWidget {
  final String childId;
  final String childName;
  final String parentEmail;

  const ParentMenuScreen({
    super.key,
    required this.childId,
    required this.childName,
    required this.parentEmail,
  });

  @override
  State<ParentMenuScreen> createState() => _ParentMenuScreenState();
}

class _ParentMenuScreenState extends State<ParentMenuScreen> {
  final List<Map<String, dynamic>> cart = [];
  final TextEditingController searchController = TextEditingController();
  final Map<String, String> selectedSubItems = {};

  final Map<String, List<String>> staticSubItems = {
    "Burger": ["Zinger Burger", "Beef Burger", "Chicken Burger", "Double Patty"],
    "Pizza": ["Margherita", "Pepperoni", "BBQ Chicken", "Veggie Supreme"],
    "Drinks": ["Coca Cola", "Fanta", "Sprite", "Mineral Water", "Fresh Juice"],
    "Salad": ["Caesar Salad", "Greek Salad", "Pasta Salad"],
    "Dessert": ["Chocolate Cake", "Ice Cream", "Brownie", "Gulab Jamun"],
    "Snacks": ["Samosa", "Spring Roll", "French Fries", "Nuggets"],
  };

  List<String> getSubItems(String? category) => staticSubItems[category] ?? [];

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double cardWidth = (screenWidth - 15 * 2 - 13) / 2;
    final double imageHeight = cardWidth * 0.72;

    return Scaffold(
      backgroundColor: const Color(0xffF0FAF6),
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ──────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xff0D4F40), Color(0xff0D9474)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.arrow_back_ios_new,
                              color: Colors.white, size: 17),
                        ),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.childName,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 21,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.4)),
                            const Text("Today's Cafeteria Menu",
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 12)),
                          ],
                        ),
                      ),
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CartScreen(
                                  childId: widget.childId,
                                  childName: widget.childName,
                                  items: cart,
                                  parentEmail: widget.parentEmail,
                                ),
                              ),
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(Icons.shopping_bag_outlined,
                                  color: Colors.white, size: 24),
                            ),
                          ),
                          if (cart.isNotEmpty)
                            Positioned(
                              right: -4,
                              top: -4,
                              child: Container(
                                padding: const EdgeInsets.all(5),
                                decoration: const BoxDecoration(
                                    color: Color(0xffFF4D6D),
                                    shape: BoxShape.circle),
                                child: Text(cart.length.toString(),
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold)),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.07),
                            blurRadius: 10,
                            offset: const Offset(0, 3))
                      ],
                    ),
                    child: TextField(
                      controller: searchController,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: "Search food...",
                        hintStyle: TextStyle(
                            color: Colors.grey.shade400, fontSize: 14),
                        prefixIcon: Icon(Icons.search_rounded,
                            color: Colors.grey.shade400),
                        border: InputBorder.none,
                        contentPadding:
                        const EdgeInsets.symmetric(vertical: 13),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ── Food Grid ────────────────────────────────────────
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("menu")
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                        child: CircularProgressIndicator(
                            color: Color(0xff0D9474)));
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return _buildEmpty("No Menu Available");
                  }

                  List docs = snapshot.data!.docs.where((doc) {
                    final food = doc.data() as Map<String, dynamic>;
                    final name = food["name"]?.toString().toLowerCase() ?? "";
                    final search = searchController.text.toLowerCase().trim();
                    return name.contains(search);
                  }).toList();

                  if (docs.isEmpty) return _buildEmpty("No results found");

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(15, 0, 15, 20),
                    physics: const BouncingScrollPhysics(),
                    itemCount: (docs.length / 2).ceil(),
                    itemBuilder: (context, rowIndex) {
                      final int i1 = rowIndex * 2;
                      final int i2 = i1 + 1;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 13),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _buildFoodCard(
                                context: context,
                                food: docs[i1].data() as Map<String, dynamic>,
                                docId: docs[i1].id,
                                imageHeight: imageHeight,
                              ),
                            ),
                            const SizedBox(width: 13),
                            Expanded(
                              child: i2 < docs.length
                                  ? _buildFoodCard(
                                context: context,
                                food: docs[i2].data()
                                as Map<String, dynamic>,
                                docId: docs[i2].id,
                                imageHeight: imageHeight,
                              )
                                  : const SizedBox(),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFoodCard({
    required BuildContext context,
    required Map<String, dynamic> food,
    required String docId,
    required double imageHeight,
  }) {
    final category = food["category"]?.toString() ?? "";
    final List<String> subItems = getSubItems(category);
    final bool hasSubItems = subItems.isNotEmpty;
    final String? selectedSub = selectedSubItems[docId];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xff0D9474).withOpacity(0.09),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Image ─────────────────────────────────────────────
          ClipRRect(
            borderRadius:
            const BorderRadius.vertical(top: Radius.circular(20)),
            child: SizedBox(
              height: imageHeight,
              width: double.infinity,
              child: food["imageBase64"] != null &&
                  food["imageBase64"].toString().isNotEmpty
                  ? Image.memory(
                base64Decode(food["imageBase64"]),
                fit: BoxFit.cover,
                gaplessPlayback: true,
              )
                  : Container(
                  color: const Color(0xffEDF7F4),
                  child: const Center(
                      child: Icon(Icons.fastfood,
                          size: 40, color: Color(0xff0D9474)))),
            ),
          ),

          // ── Info ──────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Name
                Text(
                  food["name"] ?? "",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Color(0xff1C1C1E)),
                ),
                const SizedBox(height: 5),

                // Sub-items chips OR category badge
                if (hasSubItems)
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: subItems.take(2).map((sub) {
                      final isChosen = selectedSub == sub;
                      return GestureDetector(
                        onTap: () =>
                            setState(() => selectedSubItems[docId] = sub),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: isChosen
                                ? const Color(0xff0D9474)
                                : const Color(0xffF0FAF6),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: isChosen
                                    ? const Color(0xff0D9474)
                                    : Colors.grey.shade200),
                          ),
                          child: Text(
                            sub,
                            style: TextStyle(
                                fontSize: 9,
                                color: isChosen
                                    ? Colors.white
                                    : const Color(0xff0D6B54),
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                      );
                    }).toList(),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xff0D9474).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      category,
                      style: const TextStyle(
                          fontSize: 9,
                          color: Color(0xff0D6B54),
                          fontWeight: FontWeight.w700),
                    ),
                  ),

                const SizedBox(height: 8),

                // Price + Add button
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        "Rs ${food["price"] ?? '0'}",
                        style: const TextStyle(
                            fontSize: 15,
                            color: Color(0xff0D6B54),
                            fontWeight: FontWeight.w900),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        if (hasSubItems && selectedSubItems[docId] == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content:
                              const Text("Please choose a type first 👆"),
                              backgroundColor: Colors.orange.shade700,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              duration: const Duration(seconds: 1),
                            ),
                          );
                          return;
                        }
                        final itemName = hasSubItems
                            ? "${selectedSubItems[docId]}"
                            : food["name"];
                        cart.add({
                          "name": itemName,
                          "price": food["price"],
                          "imageBase64": food["imageBase64"] ?? "",
                          "category": category,
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("$itemName added 🛍️"),
                            backgroundColor: const Color(0xff0D6B54),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                        setState(() {});
                      },
                      child: Container(
                        height: 34,
                        width: 34,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(colors: [
                            Color(0xff0D4F40),
                            Color(0xff0D9474)
                          ]),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.add,
                            color: Colors.white, size: 18),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty(String msg) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: const BoxDecoration(
                color: Color(0xffEDF7F4), shape: BoxShape.circle),
            child: const Icon(Icons.no_food_outlined,
                size: 48, color: Color(0xff0D9474)),
          ),
          const SizedBox(height: 14),
          Text(msg,
              style: TextStyle(
                  color: Colors.grey.shade400,
                  fontSize: 16,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}