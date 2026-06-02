import 'dart:ui';
import 'package:flutter/material.dart';

import '../page/AIChat_Page.dart';
import '../page/Home_Page.dart';
import '../page/Profile_Page.dart';
import '../page/Projects_Page.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen>
    with TickerProviderStateMixin {
  int currentIndex = 0;

  final List<Widget> screens = [
    const HomePage(),
    const ProjectsPage(),
    const AIChatPage(),
    ProfilePage(),
  ];

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );

    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  /// ================= CYBER ICON =================
  Widget cyberIcon(
      IconData icon, {
        bool showDot = false,
      }) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xff111111),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xffFFD700).withOpacity(.45),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xffFFD700).withOpacity(.08),
            blurRadius: 12,
          ),
        ],
      ),
      child: Stack(
        children: [
          Center(
            child: Icon(
              icon,
              color: const Color(0xffFFD700),
              size: 22,
            ),
          ),

          if (showDot)
            Positioned(
              top: 11,
              right: 11,
              child: Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// ================= VERSION BAR =================
  Widget versionBar() {
    return Container(
      width: 165,
      height: 16,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: Colors.cyanAccent.withOpacity(.6),
        ),
      ),
      child: Stack(
        children: [
          /// FULL BLUE BAR
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                gradient: const LinearGradient(
                  colors: [
                    Color(0xff00D2FF),
                    Color(0xff39FFB6),
                  ],
                ),
              ),
            ),
          ),

          const Positioned(
            left: 10,
            top: 1,
            bottom: 0,
            child: Center(
              child: Text(
                "V1.0",
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  /// ================= TOP APP BAR =================
  Widget topCyberBar() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: const Color(0xff090909),
        border: Border.all(
          color: const Color(0xffFFD700).withOpacity(.35),
        ),
      ),
      child: Stack(
        children: [
          /// GRID LINES
          Positioned.fill(
            child: CustomPaint(
              painter: GridPainter(),
            ),
          ),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// LEFT SIDE
              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) {
                        return const LinearGradient(
                          colors: [
                            Color(0xffFFF387),
                            Color(0xffFFD700),
                          ],
                        ).createShader(bounds);
                      },
                      child: const Text(
                        "VELTRIX",
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.w300,
                          letterSpacing: 7,
                          height: 1,
                        ),
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      "Powered by VisionAR",
                      style: TextStyle(
                        color: const Color(0xffD89B00)
                            .withOpacity(.95),
                        fontSize: 11,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: 12),

                    versionBar(),
                  ],
                ),
              ),

              const SizedBox(width: 10),

              /// RIGHT SIDE
              Row(
                children: [
                  cyberIcon(
                    Icons.notifications_none_rounded,
                    showDot: true,
                  ),

                  const SizedBox(width: 12),

                  cyberIcon(
                    Icons.person_outline_rounded,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// ================= GLASS NAV =================
  Widget glassContainer({
    required Widget child,
    double radius = 24,
    EdgeInsets padding = const EdgeInsets.all(18),
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 18,
          sigmaY: 18,
        ),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: const Color(0xff111111)
                .withOpacity(.75),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: const Color(0xffFFD700)
                  .withOpacity(.28),
            ),
          ),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      body: Stack(
        children: [
          /// BACKGROUND
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xff050505),
                  Color(0xff000000),
                ],
              ),
            ),
          ),

          /// BODY
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                children: [
                  /// TOP BAR
                  topCyberBar(),

                  /// SCREEN
                  Expanded(
                    child: AnimatedSwitcher(
                      duration:
                      const Duration(milliseconds: 350),
                      child: screens[currentIndex],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      /// ================= BOTTOM NAV =================
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(
          12,
          0,
          12,
          12,
        ),
        child: glassContainer(
          radius: 22,
          padding: const EdgeInsets.symmetric(
            horizontal: 6,
            vertical: 8,
          ),
          child: Row(
            mainAxisAlignment:
            MainAxisAlignment.spaceAround,
            children: [
              navItem(
                Icons.home_rounded,
                "HOME",
                0,
              ),
              navItem(
                Icons.tv,
                "PROJECTS",
                1,
              ),
              navItem(
                Icons.chat,
                "AI CHAT",
                2,
              ),
              navItem(
                Icons.person_rounded,
                "PROFILE",
                3,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ================= NAV ITEM =================
  Widget navItem(
      IconData icon,
      String label,
      int index,
      ) {
    bool isSelected = currentIndex == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            currentIndex = index;
          });
        },
        child: AnimatedContainer(
          duration:
          const Duration(milliseconds: 250),
          margin:
          const EdgeInsets.symmetric(horizontal: 4),
          padding:
          const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: isSelected
                ? const Color(0xffFFD700)
                .withOpacity(.10)
                : Colors.transparent,
            border: Border.all(
              color: isSelected
                  ? const Color(0xffFFD700)
                  .withOpacity(.40)
                  : Colors.transparent,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isSelected
                    ? const Color(0xffFFD700)
                    : Colors.white54,
                size: 22,
              ),

              const SizedBox(height: 4),

              Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isSelected
                      ? const Color(0xffFFD700)
                      : Colors.white54,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ================= GRID PAINTER =================
class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color =
      const Color(0xffFFD700).withOpacity(.08)
      ..strokeWidth = .6;

    const gap = 28.0;

    for (double x = 0; x < size.width; x += gap) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint,
      );
    }

    for (double y = 0; y < size.height; y += gap) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}