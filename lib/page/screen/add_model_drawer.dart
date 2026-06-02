/// add_model_drawer.dart

import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AddModelDrawer extends StatefulWidget {
  ////////////////////////////////////////////////////////////
  /// CALLBACK
  ////////////////////////////////////////////////////////////

  final Function(
      String modelUrl,
      String imageUrl,
      String category,
      )? onModelSelected;

  const AddModelDrawer({
    super.key,
    this.onModelSelected,
  });

  @override
  State<AddModelDrawer> createState() =>
      _AddModelDrawerState();
}

class _AddModelDrawerState
    extends State<AddModelDrawer> {
  ////////////////////////////////////////////////////////////
  /// API KEYS
  ////////////////////////////////////////////////////////////


  static const String meshyApiKey = "msy_r3AjnFeXC4unKDpstrtFRIcdbaOYQQLAk8cb";
  static const String imgbbApiKey = "e095016ebf1877e9610589c21975a52a";

  final FirebaseAuth auth =
      FirebaseAuth.instance;

  final FirebaseFirestore firestore =
      FirebaseFirestore.instance;

  ////////////////////////////////////////////////////////////
  /// STATE
  ////////////////////////////////////////////////////////////

  File? selectedImage;

  bool generating = false;

  String selectedCategory = "Sofa";

  String progressText = "";

  final TextEditingController searchController =
  TextEditingController();

  String searchText = "";

  ////////////////////////////////////////////////////////////
  /// CATEGORY LIST
  ////////////////////////////////////////////////////////////

  final List<String> categories = [
    "Sofa",
    "Chair",
    "Table",
    "Bed",
    "TV Unit",
    "Kitchen",
    "Dining",
    "Wardrobe",
    "Office Chair",
    "Bookshelf",
    "Cupboard",
    "Door",
    "Window",
    "Fan",
    "Lamp",
    "Carpet",
    "Plant",
    "Bathroom",
    "Gaming Setup",
  ];

  ////////////////////////////////////////////////////////////
  /// PICK IMAGE
  ////////////////////////////////////////////////////////////

  Future<void> pickImage() async {
    final result =
    await FilePicker.platform.pickFiles(
      type: FileType.image,
    );

    if (result == null) return;

    selectedImage =
        File(result.files.single.path!);

    setState(() {});
  }

  ////////////////////////////////////////////////////////////
  /// IMG BB
  ////////////////////////////////////////////////////////////

  Future<String?> uploadToImgBB(
      File file) async {
    try {
      String base64Image =
      base64Encode(
        await file.readAsBytes(),
      );

      final response = await http.post(
        Uri.parse(
          "https://api.imgbb.com/1/upload",
        ),
        body: {
          "key": imgbbApiKey,
          "image": base64Image,
        },
      );

      final data =
      jsonDecode(response.body);

      if (data["success"] == true) {
        return data["data"]["url"];
      }

      return null;
    } catch (e) {
      debugPrint(e.toString());
      return null;
    }
  }

  ////////////////////////////////////////////////////////////
  /// GENERATE MODEL
  ////////////////////////////////////////////////////////////

  Future<void> generateModel() async {
    if (selectedImage == null) {
      showSnack("Please Select Image");
      return;
    }

    try {
      setState(() {
        generating = true;
        progressText = "Uploading Image...";
      });

      ////////////////////////////////////////////////////////////
      /// IMAGE UPLOAD
      ////////////////////////////////////////////////////////////

      final imageUrl =
      await uploadToImgBB(
        selectedImage!,
      );

      if (imageUrl == null) {
        setState(() {
          generating = false;
        });

        showSnack("Image Upload Failed");
        return;
      }

      ////////////////////////////////////////////////////////////
      /// MESHY API
      ////////////////////////////////////////////////////////////

      setState(() {
        progressText =
        "Generating 3D Model...";
      });

      final response = await http.post(
        Uri.parse(
          "https://api.meshy.ai/openapi/v1/image-to-3d",
        ),
        headers: {
          "Authorization":
          "Bearer $meshyApiKey",
          "Content-Type":
          "application/json",
        },
        body: jsonEncode({
          "image_url": imageUrl,
          "ai_model": "meshy-6",
          "target_formats": ["glb"],
        }),
      );

      if (response.statusCode != 200 &&
          response.statusCode != 202) {
        setState(() {
          generating = false;
        });

        showSnack("Meshy API Error");
        return;
      }

      final taskId =
      jsonDecode(response.body)["result"];

      ////////////////////////////////////////////////////////////
      /// CHECK STATUS
      ////////////////////////////////////////////////////////////

      await checkTaskStatus(
        taskId: taskId,
        imageUrl: imageUrl,
      );
    } catch (e) {
      setState(() {
        generating = false;
      });

      debugPrint(e.toString());
    }
  }

  ////////////////////////////////////////////////////////////
  /// CHECK TASK STATUS
  ////////////////////////////////////////////////////////////

  Future<void> checkTaskStatus({
    required String taskId,
    required String imageUrl,
  }) async {
    bool completed = false;

    while (!completed) {
      await Future.delayed(
        const Duration(seconds: 4),
      );

      final response = await http.get(
        Uri.parse(
          "https://api.meshy.ai/openapi/v1/image-to-3d/$taskId",
        ),
        headers: {
          "Authorization":
          "Bearer $meshyApiKey",
        },
      );

      if (response.statusCode != 200) {
        continue;
      }

      final data =
      jsonDecode(response.body);

      final status = data["status"];

      final progress =
          data["progress"] ?? 0;

      setState(() {
        progressText =
        "$status ($progress%)";
      });

      ////////////////////////////////////////////////////////////
      /// SUCCESS
      ////////////////////////////////////////////////////////////

      if (status == "SUCCEEDED") {
        completed = true;

        final modelUrl =
            data["model_urls"]?["glb"] ??
                data["model_url"] ??
                "";

        ////////////////////////////////////////////////////////////
        /// SAVE FIRESTORE
        ////////////////////////////////////////////////////////////

        await saveToFirestore(
          category: selectedCategory,
          imageUrl: imageUrl,
          modelUrl: modelUrl,
        );

        ////////////////////////////////////////////////////////////
        /// LOAD MODEL
        ////////////////////////////////////////////////////////////

        widget.onModelSelected?.call(
          modelUrl,
          imageUrl,
          selectedCategory,
        );

        setState(() {
          generating = false;
        });

        Navigator.pop(context);

        showSnack("3D Model Ready");
      }

      ////////////////////////////////////////////////////////////
      /// FAILED
      ////////////////////////////////////////////////////////////

      if (status == "FAILED") {
        completed = true;

        setState(() {
          generating = false;
        });

        showSnack("Generation Failed");
      }
    }
  }

  ////////////////////////////////////////////////////////////
  /// SAVE FIRESTORE
  ////////////////////////////////////////////////////////////

  Future<void> saveToFirestore({
    required String category,
    required String imageUrl,
    required String modelUrl,
  }) async {
    try {
      final user = auth.currentUser;

      await firestore
          .collection("models")
          .add({
        "uid": user?.uid,
        "email": user?.email,
        "category": category,
        "image_url": imageUrl,
        "model_url": modelUrl,
        "created_at":
        FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  ////////////////////////////////////////////////////////////
  /// SNACKBAR
  ////////////////////////////////////////////////////////////

  void showSnack(String text) {
    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        backgroundColor:
        const Color(0xff111827),
        content: Text(text),
      ),
    );
  }

  ////////////////////////////////////////////////////////////
  /// MODEL CARD
  ////////////////////////////////////////////////////////////

  Widget modelCard(
      Map<String, dynamic> data,
      ) {
    return GestureDetector(
      onTap: () {
        ////////////////////////////////////////////////////////////
        /// SEND TO VIEWER
        ////////////////////////////////////////////////////////////

        widget.onModelSelected?.call(
          data["model_url"],
          data["image_url"],
          data["category"],
        );

        Navigator.pop(context);
      },

      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xff1e293b),
          borderRadius:
          BorderRadius.circular(22),
          border: Border.all(
            color: Colors.white10,
          ),
        ),

        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,

          children: [
            ////////////////////////////////////////////////////////////
            /// IMAGE
            ////////////////////////////////////////////////////////////

            Expanded(
              child: ClipRRect(
                borderRadius:
                const BorderRadius.vertical(
                  top: Radius.circular(22),
                ),

                child: Image.network(
                  data["image_url"],

                  width: double.infinity,

                  fit: BoxFit.cover,

                  errorBuilder:
                      (context, error, stack) {
                    return Container(
                      color: Colors.black12,

                      child: const Center(
                        child: Icon(
                          Icons.broken_image,
                          color:
                          Colors.white54,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            ////////////////////////////////////////////////////////////
            /// INFO
            ////////////////////////////////////////////////////////////

            Padding(
              padding:
              const EdgeInsets.all(12),

              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [
                  Text(
                    data["category"] ?? "",

                    maxLines: 1,

                    overflow:
                    TextOverflow.ellipsis,

                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    data["email"] ?? "",

                    maxLines: 1,

                    overflow:
                    TextOverflow.ellipsis,

                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  ////////////////////////////////////////////////////////////
  /// BUILD
  ////////////////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor:
      const Color(0xff0f172a),

      child: SafeArea(
        child: Column(
          children: [
            ////////////////////////////////////////////////////////////
            /// HEADER
            ////////////////////////////////////////////////////////////

            Container(
              width: double.infinity,

              padding:
              const EdgeInsets.all(20),

              decoration:
              const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xff2563eb),
                    Color(0xff1d4ed8),
                  ],
                ),
              ),

              child: const Row(
                children: [
                  Icon(
                    Icons.view_in_ar,
                    color: Colors.white,
                    size: 34,
                  ),

                  SizedBox(width: 12),

                  Text(
                    "3D Model Library",

                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            ////////////////////////////////////////////////////////////
            /// IMAGE PICKER
            ////////////////////////////////////////////////////////////

            Padding(
              padding:
              const EdgeInsets.all(16),

              child: GestureDetector(
                onTap: pickImage,

                child: Container(
                  height: 180,

                  decoration: BoxDecoration(
                    color:
                    const Color(0xff1e293b),

                    borderRadius:
                    BorderRadius.circular(
                        24),

                    border: Border.all(
                      color: Colors.white10,
                    ),
                  ),

                  child: selectedImage == null
                      ? const Column(
                    mainAxisAlignment:
                    MainAxisAlignment
                        .center,

                    children: [
                      Icon(
                        Icons
                            .add_photo_alternate_outlined,
                        color:
                        Colors.white,
                        size: 60,
                      ),

                      SizedBox(height: 12),

                      Text(
                        "Upload Furniture Image",

                        style:
                        TextStyle(
                          color: Colors
                              .white,

                          fontSize: 18,

                          fontWeight:
                          FontWeight
                              .w600,
                        ),
                      ),
                    ],
                  )
                      : ClipRRect(
                    borderRadius:
                    BorderRadius
                        .circular(
                        24),

                    child: Image.file(
                      selectedImage!,
                      fit: BoxFit.cover,
                      width:
                      double.infinity,
                    ),
                  ),
                ),
              ),
            ),

            ////////////////////////////////////////////////////////////
            /// CATEGORY
            ////////////////////////////////////////////////////////////

            Padding(
              padding:
              const EdgeInsets.symmetric(
                horizontal: 16,
              ),

              child: Container(
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 16,
                ),

                decoration: BoxDecoration(
                  color:
                  const Color(0xff1e293b),

                  borderRadius:
                  BorderRadius.circular(
                      18),
                ),

                child:
                DropdownButtonHideUnderline(
                  child:
                  DropdownButton<String>(
                    dropdownColor:
                    const Color(
                        0xff1e293b),

                    value: selectedCategory,

                    isExpanded: true,

                    icon: const Icon(
                      Icons
                          .keyboard_arrow_down,
                      color: Colors.white,
                    ),

                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),

                    items:
                    categories.map((e) {
                      return DropdownMenuItem(
                        value: e,
                        child: Text(e),
                      );
                    }).toList(),

                    onChanged: (value) {
                      if (value == null) return;

                      setState(() {
                        selectedCategory =
                            value;
                      });
                    },
                  ),
                ),
              ),
            ),

            const SizedBox(height: 14),

            ////////////////////////////////////////////////////////////
            /// SEARCH
            ////////////////////////////////////////////////////////////

            Padding(
              padding:
              const EdgeInsets.symmetric(
                horizontal: 16,
              ),

              child: TextField(
                controller:
                searchController,

                style: const TextStyle(
                  color: Colors.white,
                ),

                onChanged: (value) {
                  setState(() {
                    searchText = value;
                  });
                },

                decoration: InputDecoration(
                  filled: true,
                  fillColor:
                  const Color(0xff1e293b),

                  hintText:
                  "Search category...",

                  hintStyle:
                  const TextStyle(
                    color: Colors.white54,
                  ),

                  prefixIcon: const Icon(
                    Icons.search,
                    color: Colors.white54,
                  ),

                  border: OutlineInputBorder(
                    borderRadius:
                    BorderRadius.circular(
                        18),
                    borderSide:
                    BorderSide.none,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            ////////////////////////////////////////////////////////////
            /// GENERATE BUTTON
            ////////////////////////////////////////////////////////////

            Padding(
              padding:
              const EdgeInsets.symmetric(
                horizontal: 16,
              ),

              child: SizedBox(
                width: double.infinity,
                height: 55,

                child: ElevatedButton.icon(
                  onPressed: generating
                      ? null
                      : generateModel,

                  style:
                  ElevatedButton.styleFrom(
                    backgroundColor:
                    const Color(0xff2563eb),

                    shape:
                    RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(
                          18),
                    ),
                  ),

                  icon: generating
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child:
                    CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                      : const Icon(
                    Icons.auto_awesome,
                    color: Colors.white,
                  ),

                  label: Text(
                    generating
                        ? progressText
                        : "Generate 3D Model",

                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            ////////////////////////////////////////////////////////////
            /// TITLE
            ////////////////////////////////////////////////////////////

            const Padding(
              padding:
              EdgeInsets.symmetric(
                horizontal: 16,
              ),

              child: Align(
                alignment:
                Alignment.centerLeft,

                child: Text(
                  "All Community Models",

                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            ////////////////////////////////////////////////////////////
            /// MODELS GRID
            ////////////////////////////////////////////////////////////

            Expanded(
              child:
              StreamBuilder<QuerySnapshot>(
                stream: firestore
                    .collection("models")
                    .orderBy(
                  "created_at",
                  descending: true,
                )
                    .snapshots(),

                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(
                      child:
                      CircularProgressIndicator(),
                    );
                  }

                  List<QueryDocumentSnapshot>
                  docs =
                      snapshot.data!.docs;

                  ////////////////////////////////////////////////////////////
                  /// SEARCH FILTER
                  ////////////////////////////////////////////////////////////

                  docs = docs.where((doc) {
                    final data =
                    doc.data()
                    as Map<String,
                        dynamic>;

                    final category =
                        data["category"]
                            ?.toString()
                            .toLowerCase() ??
                            "";

                    return category.contains(
                      searchText.toLowerCase(),
                    );
                  }).toList();

                  if (docs.isEmpty) {
                    return const Center(
                      child: Text(
                        "No Models Found",
                        style: TextStyle(
                          color:
                          Colors.white54,
                        ),
                      ),
                    );
                  }

                  return GridView.builder(
                    padding:
                    const EdgeInsets.all(
                        16),

                    gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 0.80,
                    ),

                    itemCount: docs.length,

                    itemBuilder:
                        (context, index) {
                      final data =
                      docs[index].data()
                      as Map<String,
                          dynamic>;

                      return modelCard(data);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}