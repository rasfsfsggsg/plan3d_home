import 'dart:async';
import 'dart:ui';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'home_screen.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _pulseController;
  late AnimationController _rotateController;
  late AnimationController _glowController;

  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();

    /// FADE
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    /// SLIDE
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    /// PULSE
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );

    /// ROTATE
    _rotateController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );

    /// GLOW
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, .35),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _slideController,
        curve: Curves.easeOutBack,
      ),
    );

    _pulseAnimation = Tween<double>(
      begin: .95,
      end: 1.06,
    ).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );

    _glowAnimation = Tween<double>(
      begin: .25,
      end: .85,
    ).animate(
      CurvedAnimation(
        parent: _glowController,
        curve: Curves.easeInOut,
      ),
    );

    _fadeController.forward();
    _slideController.forward();

    _pulseController.repeat(reverse: true);
    _rotateController.repeat();
    _glowController.repeat(reverse: true);

    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {

    await Future.delayed(
      const Duration(seconds: 3),
    );

    if (!mounted) return;

    final prefs =
    await SharedPreferences.getInstance();

    final bool isLoggedIn =
        prefs.getBool("isLoggedIn") ?? false;

    final User? user =
        FirebaseAuth.instance.currentUser;

    if (!mounted) return;

    _showLoadingDialog();

    await Future.delayed(
      const Duration(seconds: 2),
    );

    if (!mounted) return;

    Navigator.pop(context);

    if (isLoggedIn && user != null) {

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const MainScreen(),
        ),
      );

    } else {

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
      );
    }
  }

  void _showLoadingDialog() {

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {

        return Dialog(
          backgroundColor: Colors.transparent,

          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),

            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: 20,
                sigmaY: 20,
              ),

              child: Container(
                padding: const EdgeInsets.all(24),

                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(.88),
                  borderRadius:
                  BorderRadius.circular(24),

                  border: Border.all(
                    color: const Color(0xffFFD700)
                        .withOpacity(.35),
                  ),
                ),

                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [

                    const CircularProgressIndicator(
                      color: Color(0xffFFD700),
                      strokeWidth: 2.5,
                    ),

                    const SizedBox(height: 18),

                    Text(
                      "Initializing VELTRIX...",
                      style: TextStyle(
                        color: Colors.white.withOpacity(.92),
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget glassCard({
    required Widget child,
  }) {

    return ClipRRect(
      borderRadius: BorderRadius.circular(30),

      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 22,
          sigmaY: 22,
        ),

        child: Container(
          width: 360,

          padding: const EdgeInsets.symmetric(
            horizontal: 28,
            vertical: 34,
          ),

          decoration: BoxDecoration(
            color: Colors.white.withOpacity(.05),

            borderRadius: BorderRadius.circular(30),

            border: Border.all(
              color: const Color(0xffFFD700)
                  .withOpacity(.25),
            ),

            boxShadow: [

              BoxShadow(
                color: const Color(0xffFFD700)
                    .withOpacity(.06),

                blurRadius: 35,
                spreadRadius: 2,
              ),
            ],
          ),

          child: child,
        ),
      ),
    );
  }

  Widget glowCircle(
      double size,
      Color color,
      ) {

    return Container(
      width: size,
      height: size,

      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }

  @override
  void dispose() {

    _fadeController.dispose();
    _slideController.dispose();
    _pulseController.dispose();
    _rotateController.dispose();
    _glowController.dispose();

    super.dispose();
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

          /// GRID
          Positioned.fill(
            child: CustomPaint(
              painter: GridPainter(),
            ),
          ),

          /// TOP GLOW
          Positioned(
            top: -90,
            left: -60,

            child: glowCircle(
              240,
              const Color(0xffFFD700)
                  .withOpacity(.05),
            ),
          ),

          /// BOTTOM GLOW
          Positioned(
            bottom: -120,
            right: -80,

            child: glowCircle(
              280,
              Colors.cyanAccent.withOpacity(.04),
            ),
          ),

          /// CENTER UI
          Center(
            child: FadeTransition(

              opacity: _fadeAnimation,

              child: SlideTransition(

                position: _slideAnimation,

                child: glassCard(

                  child: Column(
                    mainAxisSize: MainAxisSize.min,

                    children: [

                      /// ROTATING ACTIVE ICON
                      RotationTransition(
                        turns: _rotateController,

                        child: Container(
                          width: 170,
                          height: 170,

                          decoration: BoxDecoration(
                            shape: BoxShape.circle,

                            border: Border.all(
                              color: const Color(0xffFFD700)
                                  .withOpacity(.10),
                            ),
                          ),

                          child: Center(

                            child: ScaleTransition(
                              scale: _pulseAnimation,

                              child: AnimatedBuilder(
                                animation: _glowAnimation,

                                builder: (_, __) {

                                  return Container(
                                    width: 118,
                                    height: 118,

                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,

                                      color: const Color(0xff0b0b0b),

                                      border: Border.all(
                                        color: const Color(0xffFFD700)
                                            .withOpacity(.7),
                                        width: 2,
                                      ),

                                      boxShadow: [

                                        BoxShadow(
                                          color: const Color(0xffFFD700)
                                              .withOpacity(
                                            _glowAnimation.value,
                                          ),

                                          blurRadius: 35,
                                          spreadRadius: 3,
                                        ),
                                      ],
                                    ),

                                    child: const Icon(
                                      Icons.settings,
                                      color: Color(0xffFFD700),
                                      size: 60,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 34),

                      /// APP NAME
                      ShaderMask(

                        shaderCallback: (bounds) {

                          return const LinearGradient(
                            colors: [
                              Color(0xffFFF8C6),
                              Color(0xffFFD700),
                            ],
                          ).createShader(bounds);
                        },

                        child: const Text(
                          "VELTRIX",

                          style: TextStyle(
                            color: Colors.white,

                            fontSize: 42,
                            fontWeight: FontWeight.w300,

                            letterSpacing: 8,
                            height: 1,
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        "Powered by VisionAR",

                        style: TextStyle(
                          color: const Color(0xffD89B00)
                              .withOpacity(.95),

                          fontSize: 12,
                          letterSpacing: 1.4,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      const SizedBox(height: 26),

                      /// VERSION BAR
                      Container(
                        width: 180,
                        height: 16,

                        decoration: BoxDecoration(
                          borderRadius:
                          BorderRadius.circular(30),

                          border: Border.all(
                            color: Colors.cyanAccent
                                .withOpacity(.6),
                          ),
                        ),

                        child: Stack(

                          children: [

                            Positioned.fill(
                              child: Container(

                                decoration: BoxDecoration(
                                  borderRadius:
                                  BorderRadius.circular(30),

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
                              left: 12,
                              top: 1,
                              bottom: 0,

                              child: Center(
                                child: Text(
                                  "AI SYSTEM V1.0",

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
                      ),

                      const SizedBox(height: 28),

                      /// LOADING BAR
                      Container(
                        width: 220,
                        height: 5,

                        decoration: BoxDecoration(
                          color: Colors.white10,
                          borderRadius:
                          BorderRadius.circular(100),
                        ),

                        child: const LinearProgressIndicator(
                          backgroundColor: Colors.transparent,
                          color: Color(0xffFFD700),
                          minHeight: 5,
                        ),
                      ),

                      const SizedBox(height: 18),

                      Text(
                        "Loading Futuristic Experience...",

                        textAlign: TextAlign.center,

                        style: TextStyle(
                          color: Colors.white.withOpacity(.72),
                          fontSize: 13,
                          letterSpacing: .5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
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
      const Color(0xffFFD700).withOpacity(.05)

      ..strokeWidth = .6;

    const gap = 30.0;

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
  bool shouldRepaint(
      covariant CustomPainter oldDelegate,
      ) {

    return false;
  }
}