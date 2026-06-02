import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:plan2home_3d/page/screen/full_3d_viewer_page.dart';
import 'package:plan2home_3d/page/screen/matterport_webview_page.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:plan2home_3d/page/screen/model_link_viewer_page.dart';



class ProjectsPage extends StatefulWidget {

  const ProjectsPage({super.key});

  @override
  State<ProjectsPage> createState() =>
      _ProjectsPageState();
}

class _ProjectsPageState
    extends State<ProjectsPage> {

  Future<void> downloadModel(String modelUrl) async {
    try {
      final response = await http.get(
        Uri.parse(modelUrl),
      );

      if (response.statusCode != 200) {
        throw Exception("Download Failed");
      }

      final fileName =
          "model_${DateTime.now().millisecondsSinceEpoch}.glb";



      // App Storage

      final appDir =
      await getApplicationDocumentsDirectory();

      final file =
      File("${appDir.path}/$fileName");

      await file.writeAsBytes(
        response.bodyBytes,
      );

      // Downloads Folder

      await FlutterFileDialog.saveFile(
        params: SaveFileDialogParams(
          data: response.bodyBytes,
          fileName: fileName,
        ),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            "Downloaded Successfully",
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            "Download Failed: $e",
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    final user =
        FirebaseAuth.instance.currentUser;

    ////////////////////////////////////////////////////////////
    /// USER NOT LOGGED IN
    ////////////////////////////////////////////////////////////

    if (user == null) {

      return const Scaffold(

        backgroundColor:
        Color(0xff0f172a),

        body: Center(

          child: Text(

            "User Not Logged In",

            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
            ),
          ),
        ),
      );
    }

    return Scaffold(

      backgroundColor:
      const Color(0xff0b0808),

      ////////////////////////////////////////////////////////////
      /// APPBAR
      ////////////////////////////////////////////////////////////

      appBar: AppBar(

        backgroundColor:
        Colors.transparent,

        elevation: 0,

        centerTitle: true,

        title: const Text(

          "My 3D Projects",

          style: TextStyle(

            color: Colors.white,

            fontWeight:
            FontWeight.bold,
          ),
        ),
      ),

      ////////////////////////////////////////////////////////////
      /// BODY
      ////////////////////////////////////////////////////////////

      body: StreamBuilder<QuerySnapshot>(

        ////////////////////////////////////////////////////////////
        /// FETCH BOTH COLLECTIONS
        ////////////////////////////////////////////////////////////

        stream: FirebaseFirestore.instance

            .collectionGroup("models")

            .snapshots(),

        builder: (context, imageSnapshot) {

          return StreamBuilder<QuerySnapshot>(

            stream: FirebaseFirestore.instance

                .collectionGroup(
                "text_to_3d_models")

                .snapshots(),

            builder: (
                context,
                textSnapshot,
                ) {

              ////////////////////////////////////////////////////////////
              /// LOADING
              ////////////////////////////////////////////////////////////

              if (imageSnapshot.connectionState ==
                  ConnectionState.waiting ||

                  textSnapshot.connectionState ==
                      ConnectionState.waiting) {

                return const Center(
                  child:
                  CircularProgressIndicator(),
                );
              }

              ////////////////////////////////////////////////////////////
              /// IMAGE MODELS
              ////////////////////////////////////////////////////////////

              List<QueryDocumentSnapshot>
              imageDocs = [];

              if (imageSnapshot.hasData) {

                imageDocs = imageSnapshot
                    .data!.docs

                    .where((doc) {

                  final data =
                  doc.data() as Map<String, dynamic>;

                  return data.containsKey("uid") &&
                      data["uid"] == user.uid;

                }).toList();
              }

              ////////////////////////////////////////////////////////////
              /// TEXT MODELS
              ////////////////////////////////////////////////////////////

              List<QueryDocumentSnapshot>
              textDocs = [];

              if (textSnapshot.hasData) {

                textDocs = textSnapshot
                    .data!.docs

                    .where((doc) {

                  final data =
                  doc.data() as Map<String, dynamic>;

                  return data.containsKey("uid") &&
                      data["uid"] == user.uid;

                }).toList();
              }

              ////////////////////////////////////////////////////////////
              /// MERGE ALL
              ////////////////////////////////////////////////////////////

              List<QueryDocumentSnapshot>
              allDocs = [

                ...imageDocs,

                ...textDocs,
              ];

              ////////////////////////////////////////////////////////////
              /// SORT
              ////////////////////////////////////////////////////////////

              allDocs.sort((a, b) {

                Timestamp ta =
                    a["created_at"] ??
                        Timestamp.now();

                Timestamp tb =
                    b["created_at"] ??
                        Timestamp.now();

                return tb.compareTo(ta);
              });

              ////////////////////////////////////////////////////////////
              /// NO DATA
              ////////////////////////////////////////////////////////////

              if (allDocs.isEmpty) {

                return const Center(

                  child: Text(

                    "No Projects Found",

                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 18,
                    ),
                  ),
                );
              }

              ////////////////////////////////////////////////////////////
              /// GRID
              ////////////////////////////////////////////////////////////

              return GridView.builder(

                padding:
                const EdgeInsets.all(16),
                itemCount:
                allDocs.length + 2,
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(

                  crossAxisCount: 2,

                  crossAxisSpacing: 14,

                  mainAxisSpacing: 14,

                  childAspectRatio: 0.74,
                ),

                itemBuilder:
                    (context, index) {

                  ////////////////////////////////////////////////////////////
                  /// FIXED MATTERPORT CARD
                  ////////////////////////////////////////////////////////////
                      ////////////////////////////////////////////////////////////
                      /// SECOND FIXED CARD
////////////////////////////////////////////////////////////

                      if (index == 1) {

                        return GestureDetector(

                          onTap: () {

                            Navigator.push(

                              context,

                              MaterialPageRoute(

                                builder: (_) =>

                                const MatterportWebviewPage(

                                  matterportUrl:
                                  "https://my.matterport.com/show/?m=SxQL3iGyoDo",
                                ),
                              ),
                            );
                          },

                          child: Container(

                            decoration: BoxDecoration(

                              borderRadius:
                              BorderRadius.circular(22),

                              gradient:
                              const LinearGradient(

                                colors: [

                                  Color(0xff7c3aed),

                                  Color(0xff1e293b),
                                ],

                                begin: Alignment.topLeft,

                                end: Alignment.bottomRight,
                              ),
                            ),

                            child: Column(

                              children: [

                                //////////////////////////////////////////////////////
                                /// IMAGE
                                //////////////////////////////////////////////////////

                                Expanded(

                                  child: ClipRRect(

                                    borderRadius:
                                    const BorderRadius.vertical(

                                      top: Radius.circular(22),
                                    ),

                                    child: Image.network(

                                      "https://images.unsplash.com/photo-1512917774080-9991f1c4c750",

                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),

                                //////////////////////////////////////////////////////
                                /// TEXT
                                //////////////////////////////////////////////////////

                                const Padding(

                                  padding: EdgeInsets.all(14),

                                  child: Column(

                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,

                                    children: [

                                      Text(

                                        "Luxury Villa Tour",

                                        style: TextStyle(

                                          color: Colors.white,

                                          fontSize: 18,

                                          fontWeight:
                                          FontWeight.bold,
                                        ),
                                      ),

                                      SizedBox(height: 8),

                                      Text(

                                        "Explore Premium Real House",

                                        style: TextStyle(
                                          color: Colors.white70,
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

                  if (index == 0) {

                    return GestureDetector(

                      onTap: () {

                        Navigator.push(

                          context,

                          MaterialPageRoute(

                            builder: (_) =>

                            const MatterportWebviewPage(

                              matterportUrl:
                              "https://my.matterport.com/show/?m=Zf8HnTwFvBM&play=1&ts=0",
                            ),
                          ),
                        );
                      },

                      child: Container(

                        decoration: BoxDecoration(

                          borderRadius:
                          BorderRadius.circular(22),

                          gradient:
                          const LinearGradient(

                            colors: [

                              Color(0xff2563eb),

                              Color(0xff1e293b),
                            ],

                            begin: Alignment.topLeft,

                            end: Alignment.bottomRight,
                          ),
                        ),

                        child: Column(

                          children: [

                            //////////////////////////////////////////////////////
                            /// IMAGE
                            //////////////////////////////////////////////////////

                            Expanded(

                              child: ClipRRect(

                                borderRadius:
                                const BorderRadius.vertical(

                                  top: Radius.circular(22),
                                ),

                                child: Image.network(

                                  "https://images.unsplash.com/photo-1600585154526-990dced4db0d",

                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),

                            //////////////////////////////////////////////////////
                            /// TEXT
                            //////////////////////////////////////////////////////

                            const Padding(

                              padding: EdgeInsets.all(14),

                              child: Column(

                                crossAxisAlignment:
                                CrossAxisAlignment.start,

                                children: [

                                  Text(

                                    "Live 3D Home Tour",

                                    style: TextStyle(

                                      color: Colors.white,

                                      fontSize: 18,

                                      fontWeight:
                                      FontWeight.bold,
                                    ),
                                  ),

                                  SizedBox(height: 8),

                                  Text(

                                    "Open Real House Walkthrough",

                                    style: TextStyle(
                                      color: Colors.white70,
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



                      final data =
                      allDocs[index - 2].data()
                  as Map<String, dynamic>;
                      final docRef = allDocs[index - 2].reference;

                  ////////////////////////////////////////////////////////////
                  /// COMMON
                  ////////////////////////////////////////////////////////////

                  final modelUrl =
                      data["model_url"] ?? "";

                  final status =
                      data["status"] ?? "";

                  final progress =
                      data["progress"] ?? 0;

                  final type =
                      data["type"] ?? "";

                  ////////////////////////////////////////////////////////////
                  /// IMAGE TO 3D
                  ////////////////////////////////////////////////////////////

                  final imageUrl =
                      data["image_url"] ?? "";

                  ////////////////////////////////////////////////////////////
                  /// TEXT TO 3D
                  ////////////////////////////////////////////////////////////

                  final prompt =
                      data["prompt"] ?? "";

                  ////////////////////////////////////////////////////////////
                  /// CARD
                  ////////////////////////////////////////////////////////////

                  return GestureDetector(

                    onTap: () {
                      if (modelUrl.isEmpty) return;

                      showModalBottomSheet(
                        context: context,
                        backgroundColor:
                        const Color(0xff1e293b),
                        builder: (_) {
                          return SafeArea(
                            child: Column(
                              mainAxisSize:
                              MainAxisSize.min,
                              children: [

                                ListTile(
                                  leading:
                                  const Icon(
                                    Icons.view_in_ar,
                                    color:
                                    Colors.white,
                                  ),
                                  title: const Text(
                                    "Open Model",
                                    style: TextStyle(
                                      color:
                                      Colors.white,
                                    ),
                                  ),
                                  onTap: () {
                                    Navigator.pop(
                                        context);

                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            Full3DViewerPage(
                                              modelUrl:
                                              modelUrl,
                                            ),
                                      ),
                                    );
                                  },
                                ),

                                ListTile(
                                  leading: const Icon(
                                    Icons.link,
                                    color: Colors.white,
                                  ),
                                  title: const Text(
                                    "Open Model Link",
                                    style: TextStyle(
                                      color: Colors.white,
                                    ),
                                  ),
                                  onTap: () {
                                    Navigator.pop(context);

                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ModelLinkViewerPage(
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                ListTile(
                                  leading: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),

                                  title: const Text(

                                    "Delete Project",

                                    style: TextStyle(
                                      color: Colors.red,
                                    ),
                                  ),

                                  onTap: () async {

                                    Navigator.pop(context);

                                    //////////////////////////////////////////////////////
                                    /// CONFIRM DELETE
                                    //////////////////////////////////////////////////////

                                    bool? confirm = await showDialog(

                                      context: context,

                                      builder: (context) {

                                        return AlertDialog(

                                          backgroundColor:
                                          const Color(0xff1e293b),

                                          title: const Text(

                                            "Delete Project",

                                            style: TextStyle(
                                              color: Colors.white,
                                            ),
                                          ),

                                          content: const Text(

                                            "Are you sure you want to delete this project?",

                                            style: TextStyle(
                                              color: Colors.white70,
                                            ),
                                          ),

                                          actions: [

                                            TextButton(

                                              onPressed: () {

                                                Navigator.pop(
                                                  context,
                                                  false,
                                                );
                                              },

                                              child: const Text(
                                                "Cancel",
                                              ),
                                            ),

                                            TextButton(

                                              onPressed: () {

                                                Navigator.pop(
                                                  context,
                                                  true,
                                                );
                                              },

                                              child: const Text(

                                                "Delete",

                                                style: TextStyle(
                                                  color: Colors.red,
                                                ),
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    );

                                    //////////////////////////////////////////////////////
                                    /// DELETE FIRESTORE DOC
                                    //////////////////////////////////////////////////////

                                    if (confirm == true) {

                                      try {

                                        await docRef.delete();

                                        if (!mounted) return;

                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(

                                          const SnackBar(

                                            content: Text(
                                              "Project Deleted",
                                            ),
                                          ),
                                        );

                                      } catch (e) {

                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(

                                          SnackBar(

                                            content: Text(
                                              "Delete Failed: $e",
                                            ),
                                          ),
                                        );
                                      }
                                    }
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },

                    child: Container(

                      decoration:
                      BoxDecoration(

                        color:
                        Colors.white10,

                        borderRadius:
                        BorderRadius.circular(
                            22),

                        border: Border.all(
                          color:
                          Colors.white12,
                        ),
                      ),

                      child: Column(

                        crossAxisAlignment:
                        CrossAxisAlignment
                            .start,

                        children: [

                          ////////////////////////////////////////////////////////////
                          /// TOP PREVIEW
                          ////////////////////////////////////////////////////////////

                          Expanded(

                            child: ClipRRect(

                              borderRadius:
                              const BorderRadius
                                  .vertical(
                                top:
                                Radius.circular(
                                    22),
                              ),

                              child: Stack(

                                fit:
                                StackFit.expand,

                                children: [

                                  ////////////////////////////////////////////////////////////
                                  /// IMAGE MODEL
                                  ////////////////////////////////////////////////////////////

                                  if (type ==
                                      "image_to_3d")

                                    Image.network(

                                      imageUrl,

                                      fit:
                                      BoxFit.cover,

                                      errorBuilder:
                                          (
                                          _,
                                          __,
                                          ___,
                                          ) {

                                        return Container(
                                          color:
                                          Colors.black26,
                                        );
                                      },
                                    ),

                                  ////////////////////////////////////////////////////////////
                                  /// TEXT MODEL
                                  ////////////////////////////////////////////////////////////

                                  if (type ==
                                      "text_to_3d")

                                    Container(

                                      padding:
                                      const EdgeInsets
                                          .all(16),

                                      decoration:
                                      const BoxDecoration(

                                        gradient:
                                        LinearGradient(

                                          colors: [

                                            Color(
                                                0xff312e81),

                                            Color(
                                                0xff0f172a),
                                          ],

                                          begin:
                                          Alignment
                                              .topLeft,

                                          end:
                                          Alignment
                                              .bottomRight,
                                        ),
                                      ),

                                      child: Center(

                                        child: Text(

                                          prompt,

                                          maxLines: 6,

                                          overflow:
                                          TextOverflow
                                              .ellipsis,

                                          textAlign:
                                          TextAlign
                                              .center,

                                          style:
                                          const TextStyle(

                                            color:
                                            Colors.white,

                                            fontSize:
                                            15,

                                            fontWeight:
                                            FontWeight
                                                .bold,
                                          ),
                                        ),
                                      ),
                                    ),

                                  ////////////////////////////////////////////////////////////
                                  /// OVERLAY
                                  ////////////////////////////////////////////////////////////

                                  Container(
                                    color:
                                    Colors.black26,
                                  ),

                                  ////////////////////////////////////////////////////////////
                                  /// STATUS
                                  ////////////////////////////////////////////////////////////
                                  ////////////////////////////////////////////////////////////
                                  /// DELETE BUTTON
////////////////////////////////////////////////////////////


                                  Positioned(

                                    top: 10,
                                    right: 10,

                                    child: Container(

                                      padding:
                                      const EdgeInsets
                                          .symmetric(

                                        horizontal:
                                        10,

                                        vertical:
                                        5,
                                      ),

                                      decoration:
                                      BoxDecoration(

                                        color:

                                        status ==
                                            "SUCCEEDED"

                                            ? Colors.green

                                            : status ==
                                            "FAILED"

                                            ? Colors.red

                                            : Colors.orange,

                                        borderRadius:
                                        BorderRadius
                                            .circular(
                                            30),
                                      ),

                                      child: Text(

                                        status,

                                        style:
                                        const TextStyle(

                                          color:
                                          Colors.white,

                                          fontSize:
                                          11,

                                          fontWeight:
                                          FontWeight
                                              .bold,
                                        ),
                                      ),
                                    ),
                                  ),

                                  ////////////////////////////////////////////////////////////
                                  /// TYPE BADGE
                                  ////////////////////////////////////////////////////////////

                                  Positioned(

                                    top: 10,
                                    left: 10,

                                    child: Container(

                                      padding:
                                      const EdgeInsets
                                          .symmetric(

                                        horizontal:
                                        10,

                                        vertical:
                                        5,
                                      ),

                                      decoration:
                                      BoxDecoration(

                                        color:
                                        Colors.black54,

                                        borderRadius:
                                        BorderRadius
                                            .circular(
                                            30),
                                      ),

                                      child: Text(

                                        type ==
                                            "image_to_3d"

                                            ? "IMAGE 3D"

                                            : "TEXT 3D",

                                        style:
                                        const TextStyle(

                                          color:
                                          Colors.white,

                                          fontSize:
                                          10,

                                          fontWeight:
                                          FontWeight
                                              .bold,
                                        ),
                                      ),
                                    ),
                                  ),

                                  ////////////////////////////////////////////////////////////
                                  /// MODEL ICON
                                  ////////////////////////////////////////////////////////////

                                  if (modelUrl
                                      .isNotEmpty)

                                    const Center(

                                      child: Icon(

                                        Icons
                                            .view_in_ar,

                                        color:
                                        Colors.white,

                                        size: 60,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),

                          ////////////////////////////////////////////////////////////
                          /// BOTTOM INFO
                          ////////////////////////////////////////////////////////////

                          Padding(

                            padding:
                            const EdgeInsets
                                .all(12),

                            child: Column(

                              crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,

                              children: [

                                ////////////////////////////////////////////////////////////
                                /// TITLE
                                ////////////////////////////////////////////////////////////

                                Text(

                                  type ==
                                      "image_to_3d"

                                      ? "Image AI Model"

                                      : "Text AI Model",

                                  maxLines: 1,

                                  overflow:
                                  TextOverflow
                                      .ellipsis,

                                  style:
                                  const TextStyle(

                                    color:
                                    Colors.white,

                                    fontSize: 16,

                                    fontWeight:
                                    FontWeight
                                        .bold,
                                  ),
                                ),

                                const SizedBox(
                                    height: 8),

                                ////////////////////////////////////////////////////////////
                                /// PROGRESS
                                ////////////////////////////////////////////////////////////

                                LinearProgressIndicator(
                                  value:
                                  progress / 100,
                                ),

                                const SizedBox(
                                    height: 8),

                                ////////////////////////////////////////////////////////////
                                /// TEXT
                                ////////////////////////////////////////////////////////////

                                Text(

                                  "$progress% Completed",

                                  style:
                                  const TextStyle(

                                    color:
                                    Colors.white70,

                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}