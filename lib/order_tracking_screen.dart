import 'package:flutter/material.dart';
import 'parent_home_screen.dart';

class OrderTrackingScreen extends StatelessWidget {
  final String parentEmail;

  const OrderTrackingScreen({super.key, required this.parentEmail});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF0FAF6),
      appBar: AppBar(
        backgroundColor: const Color(0xffF0FAF6),
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: true,
        title: const Text(
          "Order Status",
          style: TextStyle(
              color: Color(0xff0D4F40),
              fontWeight: FontWeight.w800,
              fontSize: 18),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              children: [
                const SizedBox(height: 20),

                // ── Success Icon ─────────────────────────────────────
                Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        height: 140,
                        width: 140,
                        decoration: BoxDecoration(
                          color: const Color(0xff0D9474).withValues(alpha: 0.07),
                          shape: BoxShape.circle,
                        ),
                      ),
                      Container(
                        height: 108,
                        width: 108,
                        decoration: BoxDecoration(
                          color: const Color(0xff0D9474).withValues(alpha: 0.13),
                          shape: BoxShape.circle,
                        ),
                      ),
                      Container(
                        height: 78,
                        width: 78,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xff0D4F40), Color(0xff1A9E7A)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xff0D9474).withValues(alpha: 0.4),
                              blurRadius: 20,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.check_rounded,
                            size: 40, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // ── Title ────────────────────────────────────────────
                const Text(
                  "Order Placed Successfully!",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Color(0xff0D4F40),
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Text(
                    "The order has been sent to the school cafeteria. Your child will receive it fresh and ready! 🍱",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade500,
                        height: 1.5),
                  ),
                ),
                const SizedBox(height: 36),

                // ── Status Card ──────────────────────────────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                        color: const Color(0xff0D9474).withValues(alpha: 0.15)),
                    boxShadow: [
                      BoxShadow(
                          color: const Color(0xff0D9474).withValues(alpha: 0.08),
                          blurRadius: 16,
                          offset: const Offset(0, 5))
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: const Color(0xffFFF4E5),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation<Color>(
                                Color(0xffE07B39)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Current Status",
                              style: TextStyle(
                                  color: Colors.grey.shade400,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500)),
                          const SizedBox(height: 4),
                          const Text(
                            "Pending (In Kitchen) 🍳",
                            style: TextStyle(
                                color: Color(0xff0D4F40),
                                fontSize: 15,
                                fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // ── Steps tracker ────────────────────────────────────
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                          color: const Color(0xff0D9474).withValues(alpha: 0.06),
                          blurRadius: 14,
                          offset: const Offset(0, 4))
                    ],
                  ),
                  child: Column(
                    children: [
                      _buildStep("Order Received", true, isFirst: true),
                      _buildStep("Being Prepared", true),
                      _buildStep("Ready for Pickup", false),
                      _buildStep("Delivered", false, isLast: true),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // ── Go Home Button ───────────────────────────────────
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      elevation: 6,
                      shadowColor:
                      const Color(0xff0D9474).withValues(alpha: 0.35),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ParentHomeScreen(parentEmail: parentEmail),
                        ),
                        (route) => route.isFirst,
                      );
                    },
                    child: Ink(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xff0D4F40), Color(0xff1A9E7A)],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Container(
                        alignment: Alignment.center,
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.home_rounded,
                                color: Colors.white, size: 20),
                            SizedBox(width: 8),
                            Text(
                              "Go Home",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.3),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStep(String label, bool isDone,
      {bool isFirst = false, bool isLast = false}) {
    return Row(
      children: [
        Column(
          children: [
            if (!isFirst)
              Container(
                width: 2,
                height: 18,
                color: isDone
                    ? const Color(0xff0D9474)
                    : Colors.grey.shade200,
              ),
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDone
                    ? const Color(0xff0D9474)
                    : Colors.grey.shade100,
                border: Border.all(
                  color: isDone
                      ? const Color(0xff0D9474)
                      : Colors.grey.shade300,
                  width: 2,
                ),
              ),
              child: Icon(
                isDone ? Icons.check : Icons.circle,
                size: isDone ? 14 : 6,
                color: isDone ? Colors.white : Colors.grey.shade300,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 18,
                color: isDone
                    ? const Color(0xff0D9474)
                    : Colors.grey.shade200,
              ),
          ],
        ),
        const SizedBox(width: 14),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight:
            isDone ? FontWeight.w700 : FontWeight.w500,
            color: isDone
                ? const Color(0xff0D4F40)
                : Colors.grey.shade400,
          ),
        ),
      ],
    );
  }
}
