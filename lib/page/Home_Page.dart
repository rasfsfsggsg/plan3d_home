import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:plan2home_3d/page/screen/PhotosTo_3DScreen.dart';
import 'package:plan2home_3d/page/screen/TextTo_3DScreen.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      backgroundColor: const Color(0xff05070D),
      body: Stack(
        children: [
          /// GRID BACKGROUND
          Positioned.fill(
            child: CustomPaint(
              painter: GridPainter(),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 18),

                    /// AI ENGINE READY


                    const SizedBox(height: 25),

                    /// TITLE
                    const Center(
                      child: Text(
                        "VELTRIX • CONVERSION STUDIO",
                        style: TextStyle(
                          color: Color(0xffD4A017),
                          fontSize: 12,
                          letterSpacing: 3,
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    /// MAIN HEADING
                    RichText(
                      textAlign: TextAlign.center,
                      text: const TextSpan(
                        children: [
                          TextSpan(
                            text: "Turn any plan into a\n",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 42,
                              fontWeight: FontWeight.w400,
                              height: 1.2,
                              fontFamily: 'serif',
                            ),
                          ),
                          TextSpan(
                            text: "3D walkthrough",
                            style: TextStyle(
                              color: Color(0xffFFD233),
                              fontSize: 42,
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.w400,
                              height: 1.2,
                              fontFamily: 'serif',
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    /// TEXT TO 3D CARD
                    _buildCard(
                      context: context,
                      borderColor: const Color(0xffD946EF),
                      glowColor: const Color(0xffD946EF),
                      icon: Icons.edit_outlined,
                      title: "Text → 3D",
                      description:
                      "Describe a design in text. AI generates a complete 3D walkable space.",
                      chipText: "CREATIVE",
                      chipColor: const Color(0xffD946EF),

                      /// SCREEN NAVIGATION
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const TextTo3DScreen(),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 18),

                    /// PHOTOS TO 3D CARD
                    _buildCard(
                      context: context,
                      borderColor: const Color(0xff00C8FF),
                      glowColor: const Color(0xff00C8FF),
                      icon: Icons.image_aspect_ratio_outlined,
                      title: "Photos → 3D",
                      description:
                      "Upload drone footage or phone photos.",
                      chipText: "EXISTING",
                      chipColor: const Color(0xff00C8FF),

                      /// SCREEN NAVIGATION
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PhotosTo3DScreen(),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard({
    required BuildContext context,
    required Color borderColor,
    required Color glowColor,
    required IconData icon,
    required String title,
    required String description,
    required String chipText,
    required Color chipColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: borderColor.withOpacity(0.5),
            width: 1,
          ),
          gradient: LinearGradient(
            colors: [
              Colors.black.withOpacity(0.9),
              const Color(0xff0B0F18),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: glowColor.withOpacity(0.15),
              blurRadius: 20,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Row(
          children: [
            /// LEFT ICON
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: borderColor.withOpacity(0.6),
                ),
                color: borderColor.withOpacity(0.08),
              ),
              child: Icon(
                icon,
                color: borderColor,
                size: 28,
              ),
            ),

            const SizedBox(width: 16),

            /// TEXT AREA
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    description,
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 13,
                      height: 1.6,
                    ),
                  ),

                  const SizedBox(height: 14),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      color: chipColor.withOpacity(0.12),
                      border: Border.all(
                        color: chipColor.withOpacity(0.5),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.auto_awesome,
                          color: chipColor,
                          size: 14,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          chipText,
                          style: TextStyle(
                            color: chipColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 12),

            /// ARROW
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Colors.white.withOpacity(0.05),
                border: Border.all(
                  color: Colors.white10,
                ),
              ),
              child: const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.white70,
                size: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// GRID BACKGROUND
class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..color = Colors.orange.withOpacity(0.08)
      ..strokeWidth = 1;

    double gap = 28;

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
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}