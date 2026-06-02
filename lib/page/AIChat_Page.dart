import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AIChatPage extends StatefulWidget {
  const AIChatPage({super.key});

  @override
  State<AIChatPage> createState() => _AIChatPageState();
}

class _AIChatPageState extends State<AIChatPage> {
  final TextEditingController controller = TextEditingController();

  final List<Map<String, dynamic>> messages = [];

  bool loading = false;

  File? selectedImage;

  // ===========================
  // AI REPLY
  // ===========================

  String generateReply(String prompt) {
    String text = prompt.toLowerCase();

    if (text.contains("bunker")) {
      return "• High-end nuclear-grade bunkers with advanced shielding systems";
    }

    if (text.contains("safe room")) {
      return "• Blast-resistant safe rooms with reinforced structural planning";
    }

    if (text.contains("disaster")) {
      return "• Disaster-resilient underground infrastructure for extreme environments";
    }

    if (text.contains("load")) {
      return "• Structural load & stress visualization for complex builds";
    }

    if (text.contains("ventilation")) {
      return "• Ventilation & airflow simulation systems";
    }

    return "Veltrix AI is ready to assist with architecture, engineering & futuristic 3D infrastructure systems.";
  }

  // ===========================
  // SEND MESSAGE
  // ===========================

  Future<void> sendMessage() async {
    if (controller.text.trim().isEmpty) return;

    String prompt = controller.text.trim();

    setState(() {
      messages.add({
        "text": prompt,
        "isUser": true,
      });

      loading = true;
    });

    controller.clear();

    await Future.delayed(
      const Duration(milliseconds: 700),
    );

    String reply = generateReply(prompt);

    setState(() {
      messages.add({
        "text": reply,
        "isUser": false,
      });

      loading = false;
    });
  }

  // ===========================
  // PICK IMAGE
  // ===========================

  Future<void> pickImage() async {
    final picker = ImagePicker();

    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
    );

    if (picked == null) return;

    setState(() {
      selectedImage = File(picked.path);
    });

    messages.add({
      "text":
      "AI scanned uploaded structure successfully.\n\nAdvanced futuristic architecture detected.",
      "isUser": false,
    });

    setState(() {});
  }

  // ===========================
  // UI
  // ===========================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ================= GRID =================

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
            child: Column(
              children: [
                // ================= HEADER =================

                Padding(
                  padding: const EdgeInsets.only(
                    left: 14,
                    right: 14,
                    top: 10,
                  ),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [




                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Color(0xff00FFB2),
                              shape: BoxShape.circle,
                            ),
                          ),

                          const SizedBox(width: 6),

                          const Text(
                            "VELTRIX AI - READY",
                            style: TextStyle(
                              color: Color(0xff00FFB2),
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      const Text(
                        "DESIGN & ENGINEERING INTELLIGENCE",
                        style: TextStyle(
                          color: Colors.yellow,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                          letterSpacing: 1,
                        ),
                      ),

                      const SizedBox(height: 10),
                    ],
                  ),
                ),

                // ================= BODY =================

                Expanded(
                  child: ListView(
                    physics:
                    const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                    ),
                    children: [
                      featureBox(
                        "High-end nuclear-grade bunkers with advanced shielding systems",
                      ),

                      featureBox(
                        "Blast-resistant safe rooms with reinforced structural planning",
                      ),

                      featureBox(
                        "Disaster-resilient underground infrastructure for extreme environments",
                      ),

                      featureBox(
                        "Structural load & stress visualization for complex builds",
                      ),

                      featureBox(
                        "Ventilation & airflow simulation systems",
                      ),

                      featureBox(
                        "Emergency evacuation & safety flow planning",
                      ),

                      // ================= CHAT =================

                      ...messages.map((e) {
                        return chatBubble(
                          e["text"],
                          e["isUser"],
                        );
                      }),

                      const SizedBox(height: 80),
                    ],
                  ),
                ),

                // ================= IMAGE =================

                if (selectedImage != null)
                  Padding(
                    padding:
                    const EdgeInsets.symmetric(
                      horizontal: 12,
                    ),
                    child: ClipRRect(
                      borderRadius:
                      BorderRadius.circular(16),
                      child: Image.file(
                        selectedImage!,
                        height: 120,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),

                // ================= LOADING =================

                if (loading)
                  const Padding(
                    padding: EdgeInsets.all(10),
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.yellow,
                        strokeWidth: 2,
                      ),
                    ),
                  ),

                // ================= INPUT =================

                Padding(
                  padding: const EdgeInsets.only(
                    left: 10,
                    right: 10,
                    bottom: 12,
                    top: 6,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 50,
                          padding:
                          const EdgeInsets.symmetric(
                            horizontal: 10,
                          ),
                          decoration: BoxDecoration(
                            color:
                            Colors.yellow.withOpacity(
                              0.04,
                            ),
                            borderRadius:
                            BorderRadius.circular(
                              28,
                            ),
                            border: Border.all(
                              color: Colors.yellow
                                  .withOpacity(0.22),
                            ),
                          ),
                          child: Row(
                            children: [
                              IconButton(
                                onPressed: pickImage,
                                icon: const Icon(
                                  Icons.image_outlined,
                                  color: Colors.yellow,
                                  size: 20,
                                ),
                              ),

                              Expanded(
                                child: TextField(
                                  controller: controller,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                  decoration:
                                  const InputDecoration(
                                    border:
                                    InputBorder.none,
                                    hintText:
                                    "Ask Veltrix AI anything...",
                                    hintStyle:
                                    TextStyle(
                                      color: Colors.grey,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(width: 10),

                      GestureDetector(
                        onTap: sendMessage,
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [
                                Colors.yellow.shade700,
                                Colors.yellow,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.yellow
                                    .withOpacity(0.35),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.send_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= FEATURE BOX =================

  Widget featureBox(String text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: Colors.yellow.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.yellow.withOpacity(0.14),
        ),
      ),
      child: Text(
        "• $text",
        style: TextStyle(
          color: Colors.grey.shade300,
          fontSize: 10.5,
          height: 1.4,
        ),
      ),
    );
  }

  // ================= CHAT BUBBLE =================

  Widget chatBubble(
      String text,
      bool user,
      ) {
    return Align(
      alignment: user
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(
          top: 6,
          bottom: 6,
        ),
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(
          maxWidth:
          MediaQuery.of(context).size.width * 0.72,
        ),
        decoration: BoxDecoration(
          color: user
              ? Colors.yellow.withOpacity(0.10)
              : Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: user
                ? Colors.yellow.withOpacity(0.25)
                : Colors.white.withOpacity(0.05),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            height: 1.5,
          ),
        ),
      ),
    );
  }
}

// ================= GRID PAINTER =================

class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..color = Colors.yellow.withOpacity(0.07)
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
  bool shouldRepaint(
      covariant CustomPainter oldDelegate) {
    return false;
  }
}