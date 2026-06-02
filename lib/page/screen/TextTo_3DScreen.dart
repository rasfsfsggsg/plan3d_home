import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:webview_flutter/webview_flutter.dart';

class TextTo3DScreen extends StatefulWidget {
  const TextTo3DScreen({super.key});

  @override
  State<TextTo3DScreen> createState() => _TextTo3DScreenState();
}

class _TextTo3DScreenState extends State<TextTo3DScreen> {

  //---------------------------------------
  // API KEY
  //---------------------------------------

  static const String apiKey =
      "msy_r3AjnFeXC4unKDpstrtFRIcdbaOYQQLAk8cb";

  //---------------------------------------
  // FIREBASE
  //---------------------------------------

  final FirebaseFirestore firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth auth =
      FirebaseAuth.instance;

  //---------------------------------------
  // CONTROLLER
  //---------------------------------------

  final TextEditingController controller =
  TextEditingController();

  //---------------------------------------
  // STATE
  //---------------------------------------

  bool isLoading = false;

  String status = "";

  int progress = 0;

  String previewTaskId = "";

  String refineTaskId = "";

  String finalModelUrl = "";

  String errorMessage = "";

  Timer? timer;

  WebViewController? webController;

  //---------------------------------------
  // CREATE PREVIEW
  //---------------------------------------

  Future<void> createPreview() async {

    if (controller.text.trim().isEmpty) {

      showSnack("Enter prompt");

      return;
    }

    setState(() {

      isLoading = true;

      status = "Creating Preview...";

      progress = 0;

      errorMessage = "";

      finalModelUrl = "";

      webController = null;
    });

    try {

      print("🚀 STEP 1: Creating Preview");

      final response = await http.post(

        Uri.parse(
          "https://api.meshy.ai/openapi/v2/text-to-3d",
        ),

        headers: {

          "Authorization": "Bearer $apiKey",

          "Content-Type": "application/json",
        },

        body: jsonEncode({

          "mode": "preview",

          "prompt":
          controller.text.trim(),

          "ai_model": "latest",

          "target_formats": ["glb"]
        }),
      );

      print("📡 PREVIEW STATUS: ${response.statusCode}");

      print("📡 BODY: ${response.body}");

      //---------------------------------------
      // SUCCESS
      //---------------------------------------

      if (response.statusCode == 200 ||
          response.statusCode == 202) {

        final data =
        jsonDecode(response.body);

        previewTaskId =
        data["result"];

        print(
            "🆔 PREVIEW TASK ID: $previewTaskId");

        //---------------------------------------
        // SAVE FIRESTORE
        //---------------------------------------

        await saveTaskToFirestore(
          taskId: previewTaskId,
          taskType: "preview",
        );

        //---------------------------------------
        // START CHECK
        //---------------------------------------

        checkPreviewStatus(
            previewTaskId);

      } else {

        throw Exception(
            "Preview API Failed");
      }

    } catch (e) {

      print("❌ PREVIEW ERROR: $e");

      setState(() {

        isLoading = false;

        errorMessage =
        "Preview Failed";
      });
    }
  }

  //---------------------------------------
  // CHECK PREVIEW STATUS
  //---------------------------------------

  void checkPreviewStatus(String id) {

    timer?.cancel();

    timer = Timer.periodic(
      const Duration(seconds: 3),
          (timer) async {

        print(
            "📡 CHECKING PREVIEW STATUS");

        final response = await http.get(

          Uri.parse(
            "https://api.meshy.ai/openapi/v2/text-to-3d/$id",
          ),

          headers: {
            "Authorization":
            "Bearer $apiKey"
          },
        );

        if (response.statusCode != 200) {
          return;
        }

        final data =
        jsonDecode(response.body);

        print("📊 PREVIEW DATA: $data");

        String newStatus =
        data["status"];

        int newProgress =
            data["progress"] ?? 0;

        //---------------------------------------
        // UI UPDATE
        //---------------------------------------

        setState(() {

          status =
          "Preview: $newStatus";

          progress = newProgress;
        });

        //---------------------------------------
        // FIRESTORE UPDATE
        //---------------------------------------

        await updateFirestore(
          taskId: previewTaskId,
          status: newStatus,
          progress: newProgress,
        );

        //---------------------------------------
        // SUCCESS
        //---------------------------------------

        if (newStatus ==
            "SUCCEEDED") {

          print(
              "✅ PREVIEW SUCCESS");

          timer.cancel();

          createRefine();
        }

        //---------------------------------------
        // FAILED
        //---------------------------------------

        if (newStatus ==
            "FAILED") {

          timer.cancel();

          setState(() {

            isLoading = false;

            errorMessage =
            "Preview Failed";
          });

          await updateFirestore(
            taskId: previewTaskId,
            status: "FAILED",
            progress: progress,
          );
        }
      },
    );
  }

  //---------------------------------------
  // CREATE REFINE
  //---------------------------------------

  Future<void> createRefine() async {

    print("🎨 STEP 2: CREATE REFINE");

    setState(() {

      status = "Refining...";

      progress = 0;
    });

    try {

      final response = await http.post(

        Uri.parse(
          "https://api.meshy.ai/openapi/v2/text-to-3d",
        ),

        headers: {

          "Authorization":
          "Bearer $apiKey",

          "Content-Type":
          "application/json",
        },

        body: jsonEncode({

          "mode": "refine",

          "preview_task_id":
          previewTaskId,

          "enable_pbr": true,

          "target_formats": ["glb"]
        }),
      );

      print(
          "📡 REFINE STATUS: ${response.statusCode}");

      print(
          "📡 REFINE BODY: ${response.body}");

      //---------------------------------------
      // SUCCESS
      //---------------------------------------

      if (response.statusCode == 200 ||
          response.statusCode == 202) {

        final data =
        jsonDecode(response.body);

        refineTaskId =
        data["result"];

        print(
            "🆔 REFINE TASK ID: $refineTaskId");

        //---------------------------------------
        // SAVE FIRESTORE
        //---------------------------------------

        await saveTaskToFirestore(
          taskId: refineTaskId,
          taskType: "refine",
        );

        //---------------------------------------
        // START CHECK
        //---------------------------------------

        checkRefineStatus(
            refineTaskId);

      } else {

        throw Exception(
            "Refine API Failed");
      }

    } catch (e) {

      print("❌ REFINE ERROR: $e");

      setState(() {

        isLoading = false;

        errorMessage =
        "Refine Failed";
      });
    }
  }

  //---------------------------------------
  // CHECK REFINE STATUS
  //---------------------------------------

  void checkRefineStatus(String id) {

    timer?.cancel();

    timer = Timer.periodic(
      const Duration(seconds: 3),
          (timer) async {

        print(
            "📡 CHECKING REFINE STATUS");

        final response = await http.get(

          Uri.parse(
            "https://api.meshy.ai/openapi/v2/text-to-3d/$id",
          ),

          headers: {
            "Authorization":
            "Bearer $apiKey"
          },
        );

        if (response.statusCode != 200) {
          return;
        }

        final data =
        jsonDecode(response.body);

        print("📊 REFINE DATA: $data");

        String newStatus =
        data["status"];

        int newProgress =
            data["progress"] ?? 0;

        //---------------------------------------
        // UI UPDATE
        //---------------------------------------

        setState(() {

          status =
          "Refine: $newStatus";

          progress = newProgress;
        });

        //---------------------------------------
        // FIRESTORE UPDATE
        //---------------------------------------

        await updateFirestore(
          taskId: refineTaskId,
          status: newStatus,
          progress: newProgress,
        );

        //---------------------------------------
        // SUCCESS
        //---------------------------------------

        if (newStatus ==
            "SUCCEEDED") {

          timer.cancel();

          print(
              "🎉 FINAL SUCCESS");

          String url =
              data["model_urls"]?["glb"] ??
                  "";

          print(
              "🔗 FINAL MODEL URL: $url");

          //---------------------------------------
          // FINAL URL
          //---------------------------------------

          finalModelUrl = url;

          //---------------------------------------
          // UI UPDATE
          //---------------------------------------

          setState(() {

            isLoading = false;
          });

          //---------------------------------------
          // SAVE FINAL MODEL
          //---------------------------------------

          await updateFirestore(
            taskId: refineTaskId,
            status: "SUCCEEDED",
            progress: 100,
            modelUrl: url,
          );

          //---------------------------------------
          // LOAD MODEL
          //---------------------------------------

          loadModel(url);
        }

        //---------------------------------------
        // FAILED
        //---------------------------------------

        if (newStatus ==
            "FAILED") {

          timer.cancel();

          setState(() {

            isLoading = false;

            errorMessage =
            "Refine Failed";
          });

          await updateFirestore(
            taskId: refineTaskId,
            status: "FAILED",
            progress: progress,
          );
        }
      },
    );
  }

  //---------------------------------------
  // SAVE TASK TO FIRESTORE
  //---------------------------------------

  Future<void> saveTaskToFirestore({

    required String taskId,

    required String taskType,

  }) async {

    try {

      final user =
          auth.currentUser;

      if (user == null) {

        showSnack(
            "User Not Logged In");

        return;
      }

      await firestore

          .collection("users")

          .doc(user.uid)

          .collection("text_to_3d_models")

          .doc(taskId)

          .set({

        //---------------------------------------
        // USER INFO
        //---------------------------------------

        "uid": user.uid,

        "email":
        user.email ?? "",

        //---------------------------------------
        // TASK
        //---------------------------------------

        "task_id": taskId,

        "task_type":
        taskType,

        "prompt":
        controller.text.trim(),

        //---------------------------------------
        // MODEL
        //---------------------------------------

        "model_url": "",

        "status": "PENDING",

        "progress": 0,

        //---------------------------------------
        // TYPE
        //---------------------------------------

        "type": "text_to_3d",

        //---------------------------------------
        // DATES
        //---------------------------------------

        "created_at":
        FieldValue.serverTimestamp(),
      });

      print(
          "🔥 FIRESTORE SAVED");

    } catch (e) {

      print(
          "❌ FIRESTORE SAVE ERROR: $e");
    }
  }

  //---------------------------------------
  // UPDATE FIRESTORE
  //---------------------------------------

  Future<void> updateFirestore({

    required String taskId,

    required String status,

    required int progress,

    String? modelUrl,

  }) async {

    try {

      final user =
          auth.currentUser;

      if (user == null) return;

      await firestore

          .collection("users")

          .doc(user.uid)

          .collection("text_to_3d_models")

          .doc(taskId)

          .update({

        //---------------------------------------
        // STATUS
        //---------------------------------------

        "status": status,

        "progress": progress,

        //---------------------------------------
        // DATE
        //---------------------------------------

        "updated_at":
        FieldValue.serverTimestamp(),

        //---------------------------------------
        // MODEL URL
        //---------------------------------------

        if (modelUrl != null)
          "model_url":
          modelUrl,
      });

      print(
          "🔥 FIRESTORE UPDATED");

    } catch (e) {

      print(
          "❌ FIRESTORE UPDATE ERROR: $e");
    }
  }

  //---------------------------------------
  // LOAD MODEL
  //---------------------------------------

  void loadModel(String url) {

    final html = '''

    <html>

    <head>

    <script type="module"

    src="https://unpkg.com/@google/model-viewer/dist/model-viewer.min.js">

    </script>

    </head>

    <body style="margin:0; background:black;">

    <model-viewer

      src="$url"

      auto-rotate

      camera-controls

      shadow-intensity="1"

      style="width:100%; height:100%;">

    </model-viewer>

    </body>

    </html>
    ''';

    webController = WebViewController()

      ..setJavaScriptMode(
        JavaScriptMode.unrestricted,
      )

      ..loadHtmlString(html);

    setState(() {});
  }

  //---------------------------------------
  // UI
  //---------------------------------------

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
      const Color(0xff0F1117),

      appBar: AppBar(

        title:
        const Text("Text → 3D"),
      ),

      body: Column(

        children: [

          //---------------------------------------
          // TEXTFIELD
          //---------------------------------------

          Padding(

            padding:
            const EdgeInsets.all(16),

            child: TextField(

              controller:
              controller,

              style: const TextStyle(
                color: Colors.white,
              ),

              maxLines: 3,

              decoration:
              InputDecoration(

                hintText:
                "Enter Prompt",

                hintStyle:
                const TextStyle(
                  color:
                  Colors.white54,
                ),

                filled: true,

                fillColor:
                Colors.white10,

                border:
                OutlineInputBorder(

                  borderRadius:
                  BorderRadius.circular(
                    15,
                  ),
                ),
              ),
            ),
          ),



          Padding(

            padding:
            const EdgeInsets.symmetric(
              horizontal: 16,
            ),

            child: SizedBox(

              width:
              double.infinity,

              height: 55,

              child: ElevatedButton(

                onPressed:
                isLoading
                    ? null
                    : createPreview,

                child: Text(

                  isLoading
                      ? "Processing..."
                      : "Generate 3D",

                  style:
                  const TextStyle(
                    fontSize: 18,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          //---------------------------------------
          // LOADING
          //---------------------------------------

          if (isLoading)

            Padding(

              padding:
              const EdgeInsets.symmetric(
                horizontal: 16,
              ),

              child: Column(

                children: [

                  Text(

                    status,

                    style:
                    const TextStyle(
                      color:
                      Colors.white,
                    ),
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  LinearProgressIndicator(
                    value:
                    progress / 100,
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  Text(

                    "$progress%",

                    style:
                    const TextStyle(
                      color:
                      Colors.white,
                    ),
                  ),
                ],
              ),
            ),

          //---------------------------------------
          // ERROR
          //---------------------------------------

          if (errorMessage
              .isNotEmpty)

            Padding(

              padding:
              const EdgeInsets.all(10),

              child: Text(

                errorMessage,

                style:
                const TextStyle(

                  color: Colors.red,

                  fontSize: 16,
                ),
              ),
            ),

          //---------------------------------------
          // WEBVIEW
          //---------------------------------------

          if (webController != null)

            Expanded(

              child: Padding(

                padding:
                const EdgeInsets.all(12),

                child: ClipRRect(

                  borderRadius:
                  BorderRadius.circular(
                    20,
                  ),

                  child: WebViewWidget(
                    controller:
                    webController!,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  //---------------------------------------
  // SNACKBAR
  //---------------------------------------

  void showSnack(String text) {

    ScaffoldMessenger.of(context)
        .showSnackBar(

      SnackBar(
        content: Text(text),
      ),
    );
  }


  @override
  void dispose() {

    timer?.cancel();

    controller.dispose();

    super.dispose();
  }
}