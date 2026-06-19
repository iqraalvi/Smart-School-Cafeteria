import 'package:flutter/material.dart';
import 'admin_login_screen.dart';
import 'parent_login_screen.dart';
import 'staff_login_screen.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xff0D4F40), Color(0xff1A9E7A)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ── Top section — logo + title ─────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 22, 24, 0),
                child: Row(
                  children: [
                    // Logo circle
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: Colors.white.withOpacity(0.4), width: 1.5),
                      ),
                      child: ClipOval(
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Image.asset("assets/images/logo.png",
                              fit: BoxFit.contain),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Smart School",
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4)),
                        Text("Cafeteria System",
                            style: TextStyle(
                                color: Colors.white.withOpacity(0.75),
                                fontSize: 12,
                                fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ],
                ),
              ),

              // ── School illustration ────────────────────────────
              SizedBox(
                height: size.height * 0.22,
                child: Center(
                  child: Image.asset(
                    "assets/images/school.png",
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              // ── White bottom card ──────────────────────────────
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
                  decoration: const BoxDecoration(
                    color: Color(0xffF4FBF8),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(36),
                      topRight: Radius.circular(36),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Welcome text
                      const Text(
                        "Welcome Back 👋",
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Color(0xff0D4F40),
                            letterSpacing: -0.4),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Select your role to continue",
                        style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade500,
                            fontWeight: FontWeight.w500),
                      ),

                      const SizedBox(height: 24),

                      // ── Role cards ───────────────────────────
                      _roleCard(
                        context,
                        title: "Admin",
                        subtitle: "Manage school & cafeteria",
                        icon: Icons.admin_panel_settings_rounded,
                        gradientColors: [Color(0xff1565C0), Color(0xff42A5F5)],
                        screen: const AdminLoginScreen(),
                      ),
                      const SizedBox(height: 14),
                      _roleCard(
                        context,
                        title: "Parent",
                        subtitle: "Order food for your child",
                        icon: Icons.family_restroom_rounded,
                        gradientColors: [Color(0xff0D4F40), Color(0xff1A9E7A)],
                        screen: const ParentLoginScreen(),
                      ),
                      const SizedBox(height: 14),
                      _roleCard(
                        context,
                        title: "Cafeteria Staff",
                        subtitle: "Manage & prepare orders",
                        icon: Icons.fastfood_rounded,
                        gradientColors: [Color(0xffE8500A), Color(0xffFF8C38)],
                        screen: const StaffLoginScreen(),
                      ),

                      const Spacer(),

                      // Footer
                      Center(
                        child: Text(
                          "Smart School © 2025",
                          style: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 11,
                              fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _roleCard(
      BuildContext context, {
        required String title,
        required String subtitle,
        required IconData icon,
        required List<Color> gradientColors,
        required Widget screen,
      }) {
    return GestureDetector(
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => screen)),
      child: Container(
        height: 76,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: gradientColors[0].withOpacity(0.12),
              blurRadius: 16,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            const SizedBox(width: 14),

            // Icon box with gradient
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: gradientColors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: gradientColors[0].withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),

            const SizedBox(width: 14),

            // Title + subtitle
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Color(0xff1C1C1E),
                        letterSpacing: -0.2),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade400,
                        fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),

            // Arrow
            Container(
              margin: const EdgeInsets.only(right: 14),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: gradientColors[0].withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.arrow_forward_ios_rounded,
                  color: gradientColors[0], size: 14),
            ),
          ],
        ),
      ),
    );
  }
}