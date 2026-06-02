// lib/home_screen.dart

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:webview_flutter/webview_flutter.dart';

class PhotosTo3DScreen extends StatefulWidget {
  const PhotosTo3DScreen({super.key});

  @override
  State<PhotosTo3DScreen> createState() => _PhotosTo3DScreenState();
}

class _PhotosTo3DScreenState extends State<PhotosTo3DScreen> {

  //---------------------------------------
  // API KEYS
  //---------------------------------------

  static const String meshyApiKey = "msy_r3AjnFeXC4unKDpstrtFRIcdbaOYQQLAk8cb";
  static const String imgbbApiKey = "e095016ebf1877e9610589c21975a52a";

  //---------------------------------------
  // FIREBASE
  //---------------------------------------

  final FirebaseAuth auth = FirebaseAuth.instance;

  final FirebaseFirestore firestore =
      FirebaseFirestore.instance;

  //---------------------------------------
  // STATE
  //---------------------------------------

  File? selectedImage;

  bool isLoading = false;

  String status = "";

  int progress = 0;

  String taskId = "";

  String modelUrl = "";

  String uploadedImageUrl = "";

  String errorMessage = "";

  Timer? timer;

  WebViewController? webController;

  //---------------------------------------
  // PICK IMAGE
  //---------------------------------------

  Future<void> pickImage() async {

    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
    );

    if (result == null) return;

    selectedImage = File(result.files.single.path!);

    print("📷 Image Selected: ${selectedImage!.path}");

    setState(() {
      modelUrl = "";
      errorMessage = "";
      progress = 0;
      status = "";
      webController = null;
    });
  }

  //---------------------------------------
  // UPLOAD TO IMGBB
  //---------------------------------------

  Future<String?> uploadToImgBB(File file) async {

    try {

      print("⬆️ Uploading to ImgBB...");

      String base64Image =
      base64Encode(await file.readAsBytes());

      final response = await http.post(
        Uri.parse("https://api.imgbb.com/1/upload"),
        body: {
          "key": imgbbApiKey,
          "image": base64Image,
        },
      );

      final data = jsonDecode(response.body);

      if (data["success"] == true) {

        String url = data["data"]["image"]["url"];

        print("✅ IMAGE URL: $url");

        return url;

      } else {

        showSnack("ImgBB failed");

        return null;
      }

    } catch (e) {

      print("❌ ImgBB ERROR: $e");

      return null;
    }
  }

  //---------------------------------------
  // CREATE MODEL
  //---------------------------------------

  Future<void> create3DModel() async {

    if (selectedImage == null) {

      showSnack("Select image first");

      return;
    }

    setState(() {

      isLoading = true;

      status = "Uploading...";

      progress = 0;

      modelUrl = "";

      errorMessage = "";
    });

    //---------------------------------------
    // UPLOAD IMAGE
    //---------------------------------------

    String? imageUrl =
    await uploadToImgBB(selectedImage!);

    if (imageUrl == null) {

      setState(() => isLoading = false);

      return;
    }

    uploadedImageUrl = imageUrl;

    //---------------------------------------
    // SEND TO MESHY
    //---------------------------------------

    print("🚀 Sending to Meshy...");

    final response = await http.post(

      Uri.parse(
        "https://api.meshy.ai/openapi/v1/image-to-3d",
      ),

      headers: {

        "Authorization": "Bearer $meshyApiKey",

        "Content-Type": "application/json",
      },

      body: jsonEncode({

        "image_url": imageUrl,

        "ai_model": "meshy-6",

        "target_formats": ["glb"]
      }),
    );

    //---------------------------------------
    // SUCCESS
    //---------------------------------------

    if (response.statusCode == 200 ||
        response.statusCode == 202) {

      taskId = jsonDecode(response.body)["result"];

      print("🆔 TASK ID: $taskId");

      //---------------------------------------
      // SAVE INITIAL TASK TO FIRESTORE
      //---------------------------------------

      await saveTaskToFirestore();

      //---------------------------------------
      // START STATUS CHECK
      //---------------------------------------

      checkTaskStatus(taskId);

    } else {

      setState(() => isLoading = false);

      print(response.body);

      showSnack("Meshy error");
    }
  }

  //---------------------------------------
  // SAVE TASK TO FIRESTORE
  //---------------------------------------

  Future<void> saveTaskToFirestore() async {

    try {

      final user = auth.currentUser;

      if (user == null) {

        showSnack("User not logged in");

        return;
      }

      await firestore
          .collection("users")
          .doc(user.uid)
          .collection("models")
          .doc(taskId)
          .set({

        //---------------------------------------
        // USER INFO
        //---------------------------------------

        "uid": user.uid,

        "email": user.email ?? "",

        //---------------------------------------
        // MODEL INFO
        //---------------------------------------

        "task_id": taskId,

        "image_url": uploadedImageUrl,

        "model_url": "",

        "status": "PENDING",

        "progress": 0,

        //---------------------------------------
        // DATES
        //---------------------------------------

        "created_at":
        FieldValue.serverTimestamp(),

        //---------------------------------------
        // EXTRA
        //---------------------------------------

        "type": "image_to_3d",
      });

      print("🔥 Firestore Saved");

    } catch (e) {

      print("❌ FIRESTORE ERROR: $e");
    }
  }

  //---------------------------------------
  // UPDATE FIRESTORE
  //---------------------------------------

  Future<void> updateFirestore({
    required String status,
    required int progress,
    String? modelUrl,
  }) async {

    try {

      final user = auth.currentUser;

      if (user == null) return;

      await firestore
          .collection("users")
          .doc(user.uid)
          .collection("models")
          .doc(taskId)
          .update({

        "status": status,

        "progress": progress,

        "updated_at":
        FieldValue.serverTimestamp(),

        if (modelUrl != null)
          "model_url": modelUrl,
      });

      print("🔥 Firestore Updated");

    } catch (e) {

      print("❌ UPDATE ERROR: $e");
    }
  }

  //---------------------------------------
  // CHECK STATUS
  //---------------------------------------

  Future<void> checkTaskStatus(String id) async {

    timer?.cancel();

    timer = Timer.periodic(
      const Duration(seconds: 3),
          (timer) async {

        print("📡 Checking Status...");

        final response = await http.get(

          Uri.parse(
            "https://api.meshy.ai/openapi/v1/image-to-3d/$id",
          ),

          headers: {
            "Authorization": "Bearer $meshyApiKey"
          },
        );

        if (response.statusCode != 200) return;

        final data = jsonDecode(response.body);

        String newStatus = data["status"];

        int newProgress =
            data["progress"] ?? 0;

        print(
            "📊 STATUS: $newStatus | PROGRESS: $newProgress%");

        //---------------------------------------
        // UPDATE UI
        //---------------------------------------

        setState(() {

          status = newStatus;

          progress = newProgress;
        });

        //---------------------------------------
        // UPDATE FIRESTORE
        //---------------------------------------

        await updateFirestore(
          status: newStatus,
          progress: newProgress,
        );

        //---------------------------------------
        // SUCCESS
        //---------------------------------------

        if (newStatus == "SUCCEEDED") {

          timer.cancel();

          String url =
              data["model_urls"]?["glb"] ??
                  data["model_url"] ??
                  "";

          print("🎉 MODEL URL:\n$url");

          //---------------------------------------
          // UPDATE UI
          //---------------------------------------

          setState(() {

            modelUrl = url;

            isLoading = false;
          });

          //---------------------------------------
          // SAVE FINAL MODEL URL
          //---------------------------------------

          await updateFirestore(
            status: "SUCCEEDED",
            progress: 100,
            modelUrl: url,
          );

          //---------------------------------------
          // LOAD MODEL
          //---------------------------------------

          loadModelInWebView(url);
        }

        //---------------------------------------
        // FAILED
        //---------------------------------------

        if (newStatus == "FAILED") {

          timer.cancel();

          setState(() {

            isLoading = false;

            errorMessage = "Generation Failed";
          });

          //---------------------------------------
          // UPDATE FIRESTORE
          //---------------------------------------

          await updateFirestore(
            status: "FAILED",
            progress: progress,
          );
        }
      },
    );
  }

  //---------------------------------------
  // LOAD MODEL IN WEBVIEW
  //---------------------------------------

  void loadModelInWebView(String url) {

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

      backgroundColor: const Color(0xff0F1117),

      appBar: AppBar(

        backgroundColor: Colors.transparent,

        title: const Text("Meshy AI 3D"),
      ),

      body: Column(

        children: [

          //---------------------------------------
          // IMAGE PICKER
          //---------------------------------------

          GestureDetector(

            onTap: pickImage,

            child: Container(

              height: 220,

              margin: const EdgeInsets.all(16),

              width: double.infinity,

              decoration: BoxDecoration(

                color: Colors.white10,

                borderRadius: BorderRadius.circular(20),
              ),

              child: selectedImage == null

                  ? const Center(

                child: Text(

                  "Select Image",

                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                  ),
                ),
              )

                  : ClipRRect(

                borderRadius:
                BorderRadius.circular(20),

                child: Image.file(

                  selectedImage!,

                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),

          //---------------------------------------
          // BUTTON
          //---------------------------------------

          Padding(

            padding:
            const EdgeInsets.symmetric(horizontal: 16),

            child: SizedBox(

              width: double.infinity,

              height: 55,

              child: ElevatedButton(

                onPressed:
                isLoading ? null : create3DModel,

                child: Text(

                  isLoading
                      ? "Processing..."
                      : "Create 3D",

                  style: const TextStyle(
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
              const EdgeInsets.symmetric(horizontal: 16),

              child: Column(

                children: [

                  Text(

                    status,

                    style: const TextStyle(
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 10),

                  LinearProgressIndicator(
                    value: progress / 100,
                  ),

                  const SizedBox(height: 10),

                  Text(

                    "$progress%",

                    style: const TextStyle(
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

          //---------------------------------------
          // ERROR
          //---------------------------------------

          if (errorMessage.isNotEmpty)

            Padding(

              padding: const EdgeInsets.all(10),

              child: Text(

                errorMessage,

                style: const TextStyle(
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

                padding: const EdgeInsets.all(12),

                child: ClipRRect(

                  borderRadius:
                  BorderRadius.circular(20),

                  child: WebViewWidget(
                    controller: webController!,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  //---------------------------------------
  // SNACK
  //---------------------------------------

  void showSnack(String text) {

    ScaffoldMessenger.of(context).showSnackBar(

      SnackBar(content: Text(text)),
    );
  }

  //---------------------------------------
  // DISPOSE
  //---------------------------------------

  @override
  void dispose() {

    timer?.cancel();

    super.dispose();
  }
}