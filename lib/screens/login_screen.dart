import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {

  bool isLoading = false;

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
      duration: const Duration(milliseconds: 1600),
    );

    /// PULSE
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    );

    /// ROTATE
    _rotateController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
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
      begin: const Offset(0, .25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _slideController,
        curve: Curves.easeOutBack,
      ),
    );

    _pulseAnimation = Tween<double>(
      begin: .95,
      end: 1.05,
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
  }

  /// ================= GOOGLE LOGIN =================

  Future<User?> signInWithGoogle() async {

    try {

      setState(() => isLoading = true);

      _showLoadingDialog();

      final GoogleSignInAccount? googleUser =
      await GoogleSignIn().signIn();

      if (googleUser == null) {

        Navigator.pop(context);

        setState(() => isLoading = false);

        return null;
      }

      final GoogleSignInAuthentication googleAuth =
      await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential =
      await FirebaseAuth.instance
          .signInWithCredential(credential);

      final User? user = userCredential.user;

      if (user != null) {

        final prefs =
        await SharedPreferences.getInstance();

        await prefs.setBool(
          "isLoggedIn",
          true,
        );

        Navigator.pop(context);

        _showSuccessDialog(user);
      }

      setState(() => isLoading = false);

      return user;

    } catch (e) {

      Navigator.pop(context);

      setState(() => isLoading = false);

      _showErrorDialog(e.toString());

      return null;
    }
  }

  /// ================= LOADING DIALOG =================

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
                      "Authenticating User...",
                      style: TextStyle(
                        color:
                        Colors.white.withOpacity(.92),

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

  /// ================= SUCCESS DIALOG =================

  void _showSuccessDialog(User user) {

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
                padding: const EdgeInsets.all(26),

                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(.88),

                  borderRadius:
                  BorderRadius.circular(24),

                  border: Border.all(
                    color: Colors.greenAccent
                        .withOpacity(.4),
                  ),
                ),

                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [

                    const Icon(
                      Icons.verified_rounded,
                      color: Colors.greenAccent,
                      size: 78,
                    ),

                    const SizedBox(height: 18),

                    const Text(
                      "LOGIN SUCCESSFUL",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      "Welcome ${user.displayName ?? "User"}",
                      textAlign: TextAlign.center,

                      style: TextStyle(
                        color:
                        Colors.white.withOpacity(.8),

                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 24),

                    InkWell(
                      borderRadius:
                      BorderRadius.circular(40),

                      onTap: () {

                        Navigator.pop(context);

                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                            const MainScreen(),
                          ),
                        );
                      },

                      child: Container(
                        padding:
                        const EdgeInsets.symmetric(
                          horizontal: 34,
                          vertical: 14,
                        ),

                        decoration: BoxDecoration(
                          borderRadius:
                          BorderRadius.circular(40),

                          gradient:
                          const LinearGradient(
                            colors: [
                              Color(0xffFFD700),
                              Color(0xffFFB800),
                            ],
                          ),
                        ),

                        child: const Text(
                          "ENTER SYSTEM",
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// ================= ERROR DIALOG =================

  void _showErrorDialog(String msg) {

    showDialog(
      context: context,

      builder: (_) {

        return AlertDialog(
          backgroundColor: const Color(0xff101010),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),

          title: const Text(
            "Login Failed",
            style: TextStyle(color: Colors.white),
          ),

          content: Text(
            msg,
            style: TextStyle(
              color: Colors.white.withOpacity(.8),
            ),
          ),

          actions: [

            TextButton(
              onPressed: () =>
                  Navigator.pop(context),

              child: const Text(
                "OK",
                style: TextStyle(
                  color: Color(0xffFFD700),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// ================= GLASS CARD =================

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

            borderRadius:
            BorderRadius.circular(30),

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

  /// ================= GLOW CIRCLE =================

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

                      /// ROTATING AI CORE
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
                                      size: 58,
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

                      const SizedBox(height: 12),

                      Text(
                        "AI Powered Authentication System",

                        textAlign: TextAlign.center,

                        style: TextStyle(
                          color: const Color(0xffD89B00)
                              .withOpacity(.95),

                          fontSize: 13,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w500,
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 28),

                      /// LOGIN BUTTON
                      InkWell(

                        onTap:
                        isLoading
                            ? null
                            : signInWithGoogle,

                        borderRadius:
                        BorderRadius.circular(50),

                        child: Container(
                          padding:
                          const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 16,
                          ),

                          decoration: BoxDecoration(

                            borderRadius:
                            BorderRadius.circular(50),

                            gradient:
                            const LinearGradient(
                              colors: [
                                Color(0xffFFD700),
                                Color(0xffFFB800),
                              ],
                            ),

                            boxShadow: [

                              BoxShadow(
                                color:
                                const Color(0xffFFD700)
                                    .withOpacity(.35),

                                blurRadius: 18,
                                spreadRadius: 1,
                              ),
                            ],
                          ),

                          child: Row(
                            mainAxisSize:
                            MainAxisSize.min,

                            children: [

                              Image.asset(
                                "assets/google_logo.png",
                                height: 24,
                              ),

                              const SizedBox(width: 14),

                              const Text(
                                "SIGN IN WITH GOOGLE",

                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 15,
                                  fontWeight:
                                  FontWeight.bold,

                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 28),

                      /// SECURITY LABEL
                      Container(
                        width: 200,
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
                                  BorderRadius.circular(
                                    30,
                                  ),

                                  gradient:
                                  const LinearGradient(
                                    colors: [
                                      Color(0xff00D2FF),
                                      Color(0xff39FFB6),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            const Positioned.fill(
                              child: Center(
                                child: Text(
                                  "SECURE LOGIN SYSTEM",

                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 8,

                                    fontWeight:
                                    FontWeight.bold,

                                    letterSpacing: 1,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 22),

                      Text(
                        "Encrypted • Fast • Futuristic",

                        style: TextStyle(
                          color:
                          Colors.white.withOpacity(.72),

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