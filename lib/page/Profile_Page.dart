import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../screens/login_screen.dart';

class ProfilePage extends StatelessWidget {
  ProfilePage({super.key});

  final User? user = FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    final String name = user?.displayName ?? "Rahul Sharma";
    final String email = user?.email ?? "rahul@gmail.com";

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ================= GRID BACKGROUND =================

          Positioned.fill(
            child: CustomPaint(
              painter: GridPainter(),
            ),
          ),

          // ================= BOTTOM GLOW =================

          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 100,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.yellow.withOpacity(0.12),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Column(
                  children: [
                    // ================= PROFILE CARD =================

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.yellow.withOpacity(0.03),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: Colors.yellow.withOpacity(0.2),
                        ),
                      ),
                      child: Column(
                        children: [
                          // PROFILE ICON

                          Container(
                            width: 62,
                            height: 62,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [
                                  Colors.yellow.shade700,
                                  Colors.yellow,
                                ],
                              ),
                            ),
                            child: Center(
                              child: Text(
                                name.isNotEmpty
                                    ? name[0].toUpperCase()
                                    : "R",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 8),

                          // NAME

                          Text(
                            name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w400,
                              letterSpacing: 1,
                              fontFamily: "serif",
                            ),
                          ),

                          const SizedBox(height: 2),

                          // EMAIL

                          Text(
                            email,
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 10,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // ================= STATS =================

                    Row(
                      children: [
                        Expanded(
                          child: statBox(
                            "24",
                            "WALKABLES",
                          ),
                        ),

                        const SizedBox(width: 8),

                        Expanded(
                          child: statBox(
                            "512",
                            "VIEWS",
                          ),
                        ),

                        const SizedBox(width: 8),

                        Expanded(
                          child: statBox(
                            "₹4.8Cr",
                            "CLOSED",
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // ================= MENU =================

                    menuTile(
                      icon: Icons.person_outline,
                      title: "My Profile",
                      onTap: () {},
                    ),

                    menuTile(
                      icon: Icons.credit_card_outlined,
                      title: "Subscription & Billing",
                      onTap: () {},
                    ),

                    menuTile(
                      icon: Icons.share_outlined,
                      title: "Share Veltrix",
                      onTap: () {},
                    ),

                    menuTile(
                      icon: Icons.support_agent_outlined,
                      title: "Support & Help",
                      onTap: () {},
                    ),

                    menuTile(
                      icon: Icons.info_outline,
                      title: "About Veltrix",
                      onTap: () {},
                    ),

                    const SizedBox(height: 14),

                    // ================= LOGOUT =================

                    GestureDetector(
                      onTap: () async {
                        await FirebaseAuth.instance.signOut();

                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                            const LoginScreen(),
                          ),
                              (route) => false,
                        );
                      },
                      child: Container(
                        width: double.infinity,
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: Colors.red.withOpacity(0.3),
                          ),
                        ),
                        child: const Center(
                          child: Text(
                            "LOG OUT",
                            style: TextStyle(
                              color: Colors.red,
                              letterSpacing: 3,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget menuTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),

        decoration: BoxDecoration(
          // BLACK BACKGROUND
          color: Colors.black.withOpacity(0.65),

          borderRadius: BorderRadius.circular(18),

          border: Border.all(
            color: Colors.yellow.withOpacity(0.15),
          ),

          boxShadow: [
            BoxShadow(
              color: Colors.yellow.withOpacity(0.04),
              blurRadius: 8,
              spreadRadius: 1,
            ),
          ],
        ),

        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,

              decoration: BoxDecoration(
                color: Colors.yellow.withOpacity(0.08),

                borderRadius: BorderRadius.circular(10),

                border: Border.all(
                  color: Colors.yellow.withOpacity(0.25),
                ),
              ),

              child: Icon(
                icon,
                color: Colors.yellow.shade700,
                size: 18,
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            Icon(
              Icons.arrow_forward_ios,
              color: Colors.grey.shade600,
              size: 12,
            ),
          ],
        ),
      ),
    );
  }

  Widget statBox(String value, String label) {
    return Container(
      height: 68,
      decoration: BoxDecoration(
        color: Colors.yellow.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.yellow.withOpacity(0.2),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.yellow,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 1),

          Text(
            label,
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 7.5,
              letterSpacing: 1.2,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// ================= GRID PAINTER =================

class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..color = Colors.yellow.withOpacity(0.08)
      ..strokeWidth = 0.5;

    double gap = 22;

    for (double i = 0; i < size.width; i += gap) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i, size.height),
        paint,
      );
    }

    for (double i = 0; i < size.height; i += gap) {
      canvas.drawLine(
        Offset(0, i),
        Offset(size.width, i),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}