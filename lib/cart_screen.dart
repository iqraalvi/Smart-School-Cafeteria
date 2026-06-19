import 'dart:convert';
import 'package:flutter/material.dart';
import 'firebase_service.dart';
import 'order_tracking_screen.dart';

class CartScreen extends StatefulWidget {
  final String childId;
  final String childName;
  final List<Map<String, dynamic>> items;
  final String parentEmail;

  const CartScreen({
    super.key,
    required this.childId,
    required this.childName,
    required this.items,
    required this.parentEmail,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool isLoading = false;
  int walletBalance = 0;

  @override
  void initState() {
    super.initState();
    _initializeQuantities();
    loadWallet();
  }

  void _initializeQuantities() {
    for (var item in widget.items) {
      item["quantity"] ??= 1;
    }
  }

  Future<void> loadWallet() async {
    try {
      walletBalance = await FirebaseService.getWalletBalance();
      if (mounted) setState(() {});
    } catch (e) {
      debugPrint("Wallet Error: $e");
    }
  }

  // ✅ FIX 1: All numeric types handled properly
  int _parsePrice(dynamic priceVal) {
    if (priceVal is int) return priceVal;
    if (priceVal is double) return priceVal.toInt();
    if (priceVal is num) return priceVal.toInt();
    if (priceVal is String) return int.tryParse(priceVal.trim()) ?? 0;
    return 0;
  }

  // ✅ FIX 2: qty cast to int safely
  int _parseQty(dynamic qtyVal) {
    if (qtyVal is int) return qtyVal;
    if (qtyVal is num) return qtyVal.toInt();
    return 1;
  }

  int get totalPrice {
    int total = 0;
    for (var item in widget.items) {
      int price = _parsePrice(item["price"]);
      int qty = _parseQty(item["quantity"]);
      total += price * qty;
    }
    return total;
  }

  int get remainingBalance => walletBalance - totalPrice;

  Future<void> placeOrder() async {
    if (widget.items.isEmpty) {
      _showSnack("Cart is empty!", Colors.orange);
      return;
    }
    if (walletBalance < totalPrice) {
      _showSnack("Insufficient balance! Rs $walletBalance available.", Colors.red);
      return;
    }

    setState(() => isLoading = true);

    try {
      await FirebaseService.deductWallet(totalPrice);

      List<Map<String, dynamic>> expandedItems = [];
      for (var item in widget.items) {
        // ✅ FIX 3: qty safely parsed here too
        int qty = _parseQty(item["quantity"]);
        for (int i = 0; i < qty; i++) {
          expandedItems.add({
            "name": item["name"] ?? "Unknown Item",
            "price": item["price"],
          });
        }
      }

      await FirebaseService.saveOrder(
        childId: widget.childId.trim(),
        childName: widget.childName,
        items: expandedItems,
      );

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              OrderTrackingScreen(parentEmail: widget.parentEmail),
        ),
      );
    } catch (e) {
      if (mounted) _showSnack("Order failed: $e", Colors.red);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF0FAF6),
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ───────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xff0D4F40), Color(0xff1A9E7A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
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
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("My Cart",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 21,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.4)),
                            Text("${widget.childName}'s order",
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 12)),
                          ],
                        ),
                      ),
                      if (widget.items.isNotEmpty)
                        GestureDetector(
                          onTap: () => setState(() => widget.items.clear()),
                          child: Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.delete_sweep_rounded,
                                color: Colors.white, size: 20),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.25), width: 1),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildBalanceTile(
                            icon: Icons.account_balance_wallet_outlined,
                            label: "Wallet",
                            amount: "Rs $walletBalance",
                            amountColor: Colors.white,
                          ),
                        ),
                        Container(width: 1, height: 36, color: Colors.white24),
                        Expanded(
                          child: _buildBalanceTile(
                            icon: Icons.receipt_long_outlined,
                            label: "Total",
                            amount: "Rs $totalPrice",
                            amountColor: Colors.white,
                          ),
                        ),
                        Container(width: 1, height: 36, color: Colors.white24),
                        Expanded(
                          child: _buildBalanceTile(
                            icon: Icons.savings_outlined,
                            label: "After",
                            amount: "Rs $remainingBalance",
                            amountColor: remainingBalance < 0
                                ? const Color(0xffFF6B6B)
                                : const Color(0xff5DFFB8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Cart items ───────────────────────────────────────────
            Expanded(
              child: widget.items.isEmpty
                  ? _buildEmptyCart()
                  : ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                itemCount: widget.items.length,
                itemBuilder: (context, index) {
                  final item = widget.items[index];

                  int qty = _parseQty(item["quantity"]);
                  int unitPrice = _parsePrice(item["price"]);
                  int itemTotal = unitPrice * qty;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xff0D9474).withOpacity(0.07),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: SizedBox(
                            width: 64,
                            height: 64,
                            child: item["imageBase64"] != null &&
                                item["imageBase64"]
                                    .toString()
                                    .isNotEmpty
                                ? Image.memory(
                                base64Decode(item["imageBase64"]),
                                fit: BoxFit.cover)
                                : Container(
                                color: const Color(0xffEDF7F4),
                                child: const Icon(Icons.fastfood,
                                    color: Color(0xff0D9474),
                                    size: 28)),
                          ),
                        ),
                        const SizedBox(width: 13),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item["name"] ?? "Item",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xff1C1C1E))),
                              const SizedBox(height: 5),
                              Row(
                                children: [
                                  Text("Rs $unitPrice",
                                      style: TextStyle(
                                          color: Colors.grey.shade400,
                                          fontSize: 12)),
                                  if (qty > 1) ...[
                                    Text(" × $qty = ",
                                        style: TextStyle(
                                            color: Colors.grey.shade400,
                                            fontSize: 12)),
                                    Text("Rs $itemTotal",
                                        style: const TextStyle(
                                            color: Color(0xff0D6B54),
                                            fontWeight: FontWeight.w800,
                                            fontSize: 13)),
                                  ] else
                                    Text("  Rs $unitPrice",
                                        style: const TextStyle(
                                            color: Color(0xff0D6B54),
                                            fontWeight: FontWeight.w800,
                                            fontSize: 13)),
                                ],
                              ),
                            ],
                          ),
                        ),

                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xffEDF7F4),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              _qtyButton(
                                icon: qty > 1
                                    ? Icons.remove_rounded
                                    : Icons.delete_outline_rounded,
                                color: qty > 1
                                    ? const Color(0xff0D6B54)
                                    : Colors.red.shade400,
                                onTap: () {
                                  setState(() {
                                    if (qty > 1) {
                                      item["quantity"] = qty - 1;
                                    } else {
                                      widget.items.removeAt(index);
                                    }
                                  });
                                },
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 4),
                                child: Text("$qty",
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15,
                                        color: Color(0xff0D4F40))),
                              ),
                              _qtyButton(
                                icon: Icons.add_rounded,
                                color: const Color(0xff0D6B54),
                                onTap: () => setState(
                                        () => item["quantity"] = qty + 1),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // ── Bottom checkout panel ────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(28),
                    topRight: Radius.circular(28)),
                boxShadow: [
                  BoxShadow(
                      color: const Color(0xff0D9474).withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, -4))
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Total Bill",
                              style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500)),
                          const SizedBox(height: 3),
                          Text("Rs $totalPrice",
                              style: const TextStyle(
                                  fontSize: 26,
                                  color: Color(0xff0D4F40),
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.5)),
                        ],
                      ),
                      const Spacer(),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text("${widget.items.length} item(s)",
                              style: TextStyle(
                                  color: Colors.grey.shade400,
                                  fontSize: 12)),
                          const SizedBox(height: 3),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: remainingBalance < 0
                                  ? Colors.red.shade50
                                  : const Color(0xffEDF7F4),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              remainingBalance < 0
                                  ? "⚠️ Low Balance"
                                  : "✓ Sufficient",
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: remainingBalance < 0
                                      ? Colors.red
                                      : const Color(0xff0D6B54)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        elevation: 6,
                        shadowColor:
                        const Color(0xff0D9474).withOpacity(0.35),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: isLoading ? null : placeOrder,
                      child: Ink(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: remainingBalance < 0
                                ? [Colors.grey.shade400, Colors.grey.shade500]
                                : const [
                              Color(0xff0D4F40),
                              Color(0xff1A9E7A)
                            ],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Container(
                          alignment: Alignment.center,
                          child: isLoading
                              ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2.5),
                          )
                              : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.check_circle_outline_rounded,
                                  color: Colors.white, size: 20),
                              SizedBox(width: 8),
                              Text("Confirm Order",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.3)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  if (remainingBalance < 0) ...[
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(12)),
                      child: const Text(
                          "⚠️ Wallet balance insufficient. Please top up.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                              fontWeight: FontWeight.w600)),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceTile({
    required IconData icon,
    required String label,
    required String amount,
    required Color amountColor,
  }) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 16),
        const SizedBox(height: 4),
        Text(label,
            style: const TextStyle(color: Colors.white60, fontSize: 10)),
        const SizedBox(height: 3),
        Text(amount,
            style: TextStyle(
                color: amountColor,
                fontSize: 13,
                fontWeight: FontWeight.w800)),
      ],
    );
  }

  Widget _qtyButton(
      {required IconData icon,
        required Color color,
        required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
                color: Color(0xffEDF7F4), shape: BoxShape.circle),
            child: const Icon(Icons.shopping_bag_outlined,
                size: 52, color: Color(0xff0D9474)),
          ),
          const SizedBox(height: 16),
          const Text("Your cart is empty",
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Color(0xff0D4F40))),
          const SizedBox(height: 6),
          Text("Add items from the menu",
              style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
        ],
      ),
    );
  }
}