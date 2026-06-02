import 'dart:io';

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'add_model_drawer.dart';
import 'model_upload_service.dart';

class Full3DViewerPage extends StatefulWidget {
  final String modelUrl;

  const Full3DViewerPage({
    super.key,
    required this.modelUrl,
  });

  @override
  State<Full3DViewerPage> createState() =>
      _Full3DViewerPageState();
}

class _Full3DViewerPageState
    extends State<Full3DViewerPage> {


  late WebViewController controller;

  bool loading = true;

  ////////////////////////////////////////////////////////////
  /// SCAFFOLD
  ////////////////////////////////////////////////////////////

  final GlobalKey<ScaffoldState> scaffoldKey =
  GlobalKey<ScaffoldState>();

  ////////////////////////////////////////////////////////////
  /// MODELS
  ////////////////////////////////////////////////////////////

  final List<Map<String, dynamic>> models = [];

  int selectedModelIndex = 0;

  ////////////////////////////////////////////////////////////
  /// GESTURE
  ////////////////////////////////////////////////////////////

  double startScale = 1.0;
  double startRotation = 0.0;

  Offset lastFocalPoint = Offset.zero;

  ////////////////////////////////////////////////////////////
  /// CAMERA
  ////////////////////////////////////////////////////////////

  double cameraAngle = 75;

  ////////////////////////////////////////////////////////////
  /// VIEW MODE
  ////////////////////////////////////////////////////////////

  bool viewMode = false;

  ////////////////////////////////////////////////////////////
  /// INIT
  ////////////////////////////////////////////////////////////

  @override
  void initState() {
    super.initState();
    debugPrint("MODEL URL => ${widget.modelUrl}");


    models.add({
      "id": "model_0",
      "url": widget.modelUrl,
      "x": 0.0,
      "y": 0.0,
      "scale": 1.6,
      "rotation": 0.0,
      "locked": false,
    });

    initViewer();
  }

  ////////////////////////////////////////////////////////////
  /// SAVE MODEL
////////////////////////////////////////////////////////////

  Future<void> saveModelLink() async {

    ////////////////////////////////////////////////////////////
    /// LOCAL FILE PATH
    ////////////////////////////////////////////////////////////

    final file = File(
      "/storage/emulated/0/Download/model.glb",
    );

    ////////////////////////////////////////////////////////////
    /// UPLOAD
    ////////////////////////////////////////////////////////////

    final link =
    await ModelUploadService.uploadModel(
      file,
    );

    ////////////////////////////////////////////////////////////
    /// SHOW RESULT
    ////////////////////////////////////////////////////////////

    if (link != null) {

      showDialog(

        context: context,

        builder: (_) {

          return AlertDialog(

            title: const Text(
              "Model Link",
            ),

            content: SelectableText(
              link,
            ),

            actions: [

              TextButton(

                onPressed: () {

                  Navigator.pop(context);

                },

                child: const Text(
                  "OK",
                ),
              ),
            ],
          );
        },
      );

    } else {

      ScaffoldMessenger.of(context)
          .showSnackBar(

        const SnackBar(

          content: Text(
            "Upload Failed",
          ),
        ),
      );
    }
  }

  ////////////////////////////////////////////////////////////
  /// HTML VIEWER
  ////////////////////////////////////////////////////////////

  void initViewer() {

    final html = '''
<!DOCTYPE html>
<html>

<head>

<meta name="viewport"
content="width=device-width, initial-scale=1.0">

<script type="module"
src="https://unpkg.com/@google/model-viewer@4.2.0/dist/model-viewer.min.js">
</script>

<style>

html, body {

margin:0;
padding:0;
width:100%;
height:100%;
overflow:hidden;
background:#020617;
font-family:sans-serif;
touch-action:none;
}

#scene{

position:relative;
width:100%;
height:100%;
overflow:hidden;

background:

radial-gradient(
circle at top,
#1e293b 0%,
#0f172a 40%,
#020617 100%
);

}

.floor{

position:absolute;
bottom:0;
width:100%;
height:35%;

background:
linear-gradient(
to top,
rgba(255,255,255,0.12),
transparent
);

border-top:
1px solid rgba(255,255,255,0.08);

backdrop-filter: blur(4px);

}

.model-box{

position:absolute;

width:420px;
height:420px;

left:50%;
top:50%;

margin-left:-210px;
margin-top:-210px;

transform-origin:center center;

transition:transform 0.01s linear;

will-change:transform;

pointer-events:none;
}

model-viewer{

width:100%;
height:100%;

background:transparent;

--progress-bar-color: transparent;

filter:

drop-shadow(0 30px 50px rgba(0,0,0,0.55))
drop-shadow(0 0 20px rgba(255,255,255,0.12));

}

</style>

</head>

<body>

<div id="scene">

<div class="floor"></div>

</div>

<script>

////////////////////////////////////////////////////////////
/// ADD MODEL
////////////////////////////////////////////////////////////

function addModel(id, url){

const scene =
document.getElementById("scene");

const box =
document.createElement("div");

box.className = "model-box";

box.id = id;

box.innerHTML = `

<model-viewer

id="viewer-\${id}"

src="\${url}"

camera-controls

shadow-intensity="2"

shadow-softness="1"

environment-image="neutral"

exposure="1.5"

interaction-prompt="none"

touch-action="pan-y"

disable-tap

camera-orbit="0deg 75deg 4.5m"

field-of-view="45deg"

min-camera-orbit="auto auto 1m"

max-camera-orbit="auto auto 15m"

min-field-of-view="25deg"

max-field-of-view="120deg"

auto-rotate-delay="0"

tone-mapping="aces"

ar

>

</model-viewer>

`;

scene.appendChild(box);
}

////////////////////////////////////////////////////////////
/// UPDATE MODEL
////////////////////////////////////////////////////////////

function updateModel(
id,
x,
y,
scale,
rotation
){

const box =
document.getElementById(id);

if(!box) return;

box.style.transform =

`translate(
\${x}px,
\${y}px
)

scale(\${scale})

rotate(\${rotation}deg)`;

}

////////////////////////////////////////////////////////////
/// CAMERA
////////////////////////////////////////////////////////////

function setCameraAngle(angle){

const viewers =
document.querySelectorAll("model-viewer");

viewers.forEach(v=>{

v.cameraOrbit =
'0deg ' + angle + 'deg 4.5m';

v.fieldOfView =
'45deg';

});

}

////////////////////////////////////////////////////////////
/// INSIDE VIEW
////////////////////////////////////////////////////////////

function insideView(){

const viewers =
document.querySelectorAll("model-viewer");

viewers.forEach(v=>{

v.cameraOrbit =
'0deg 90deg 0.4m';

v.fieldOfView =
'95deg';

});

}

////////////////////////////////////////////////////////////
/// RESET VIEW
////////////////////////////////////////////////////////////

function resetView(){

const viewers =
document.querySelectorAll("model-viewer");

viewers.forEach(v=>{

v.cameraOrbit =
'0deg 75deg 4.5m';

v.fieldOfView =
'45deg';

});

}

////////////////////////////////////////////////////////////
/// VIEW MODE
////////////////////////////////////////////////////////////

function setViewMode(enabled){

const viewers =
document.querySelectorAll("model-viewer");

viewers.forEach(v=>{

if(enabled){

v.cameraControls = true;

v.disablePan = false;

v.style.pointerEvents = "auto";

}else{

v.style.pointerEvents = "none";

}

});

}

</script>

</body>
</html>
''';

    controller = WebViewController()

      ..setJavaScriptMode(
        JavaScriptMode.unrestricted,
      )

      ..setBackgroundColor(
        Colors.transparent,
      )

      ..setNavigationDelegate(
        NavigationDelegate(

          onPageStarted: (url) {

            setState(() {
              loading = true;
            });

          },

          onPageFinished: (url) async {

            setState(() {
              loading = false;
            });

            for (final model in models) {
              await addModelToScene(model);
            }

          },
        ),
      )

      ..loadHtmlString(html);
  }

  ////////////////////////////////////////////////////////////
  /// ADD MODEL
  ////////////////////////////////////////////////////////////

  Future<void> addModelToScene(
      Map<String, dynamic> model,
      ) async {

    debugPrint(
      "ADDING MODEL => ${model["url"]}",
    );
    await controller.runJavaScript("""

      addModel(
        "${model["id"]}",
        "${model["url"]}"
      );

    """);

    await updateModelTransform(model);
  }

  ////////////////////////////////////////////////////////////
  /// UPDATE MODEL
  ////////////////////////////////////////////////////////////

  Future<void> updateModelTransform(
      Map<String, dynamic> model,
      ) async {

    await controller.runJavaScript("""

      updateModel(
        "${model["id"]}",
        ${model["x"]},
        ${model["y"]},
        ${model["scale"]},
        ${model["rotation"]}
      );

    """);
  }

  ////////////////////////////////////////////////////////////
  /// SELECTED MODEL
  ////////////////////////////////////////////////////////////

  Map<String, dynamic> get selectedModel =>
      models[selectedModelIndex];

  ////////////////////////////////////////////////////////////
  /// CAMERA
  ////////////////////////////////////////////////////////////

  Future<void> cameraUp() async {

    cameraAngle -= 10;

    if (cameraAngle < 35) {
      cameraAngle = 35;
    }

    await controller.runJavaScript("""

      setCameraAngle($cameraAngle);

    """);
  }

  Future<void> cameraDown() async {

    cameraAngle += 10;

    if (cameraAngle > 115) {
      cameraAngle = 115;
    }

    await controller.runJavaScript("""

      setCameraAngle($cameraAngle);

    """);
  }

  ////////////////////////////////////////////////////////////
  /// INSIDE VIEW
  ////////////////////////////////////////////////////////////

  Future<void> enterInsideView() async {

    await controller.runJavaScript("""

      insideView();

    """);
  }

  ////////////////////////////////////////////////////////////
  /// RESET VIEW
  ////////////////////////////////////////////////////////////

  Future<void> resetViewer() async {

    cameraAngle = 75;

    for (final model in models) {

      model["x"] = 0.0;
      model["y"] = 0.0;
      model["scale"] = 1.6;
      model["rotation"] = 0.0;

      await updateModelTransform(model);
    }

    await controller.runJavaScript("""

      resetView();

    """);

    setState(() {});
  }

  ////////////////////////////////////////////////////////////
  /// VIEW MODE
  ////////////////////////////////////////////////////////////

  Future<void> toggleViewMode() async {

    viewMode = !viewMode;

    await controller.runJavaScript("""

      setViewMode($viewMode);

    """);

    setState(() {});
  }

  ////////////////////////////////////////////////////////////
  /// LOAD NEW MODEL
  ////////////////////////////////////////////////////////////

  Future<void> loadNewModel(
      String modelUrl,
      ) async {

    final model = {

      "id": "model_${models.length}",
      "url": modelUrl,
      "x": 0.0,
      "y": 0.0,
      "scale": 1.5,
      "rotation": 0.0,
      "locked": false,

    };

    models.add(model);

    selectedModelIndex =
        models.length - 1;

    await addModelToScene(model);

    setState(() {});
  }

  ////////////////////////////////////////////////////////////
  /// GESTURE START
  ////////////////////////////////////////////////////////////

  ////////////////////////////////////////////////////////////
  /// GROUP LOCK MOVE + ZOOM
////////////////////////////////////////////////////////////

  bool areAllLocked() {

    if (models.isEmpty) return false;

    return models.every(
          (m) => m["locked"] == true,
    );
  }

////////////////////////////////////////////////////////////
  /// GESTURE START
////////////////////////////////////////////////////////////

  void onScaleStart(
      ScaleStartDetails details,
      ) {

    startScale =
    selectedModel["scale"];

    startRotation =
    selectedModel["rotation"];

    lastFocalPoint =
        details.focalPoint;

    ////////////////////////////////////////////////////////////
    /// SAVE START VALUES
    ////////////////////////////////////////////////////////////

    for (final model in models) {

      model["startScale"] =
      model["scale"];

      model["startRotation"] =
      model["rotation"];

      model["startX"] =
      model["x"];

      model["startY"] =
      model["y"];
    }
  }

////////////////////////////////////////////////////////////
  /// GESTURE UPDATE
////////////////////////////////////////////////////////////

  Future<void> onScaleUpdate(
      ScaleUpdateDetails details,
      ) async {

    ////////////////////////////////////////////////////////////
    /// VIEW MODE ENABLED
    ////////////////////////////////////////////////////////////

    if (viewMode) return;

    ////////////////////////////////////////////////////////////
    /// ALL LOCKED = GROUP MODE
    ////////////////////////////////////////////////////////////

    if (areAllLocked()) {

      ////////////////////////////////////////////////////////////
      /// SINGLE FINGER MOVE ALL
      ////////////////////////////////////////////////////////////

      if (details.pointerCount == 1) {

        final dx =
            details.focalPoint.dx -
                lastFocalPoint.dx;

        final dy =
            details.focalPoint.dy -
                lastFocalPoint.dy;

        for (final model in models) {

          model["x"] += dx;
          model["y"] += dy;

          await updateModelTransform(
            model,
          );
        }

        lastFocalPoint =
            details.focalPoint;
      }

      ////////////////////////////////////////////////////////////
      /// DOUBLE FINGER ZOOM + ROTATE ALL
      ////////////////////////////////////////////////////////////

      if (details.pointerCount >= 2) {

        for (final model in models) {

          ////////////////////////////////////////////////////////
          /// SCALE
          ////////////////////////////////////////////////////////

          double newScale =
              model["startScale"] *
                  details.scale;

          if (newScale < 0.3) {
            newScale = 0.3;
          }

          if (newScale > 6) {
            newScale = 6;
          }

          model["scale"] =
              newScale;

          ////////////////////////////////////////////////////////
          /// ROTATION
          ////////////////////////////////////////////////////////

          model["rotation"] =
              model["startRotation"] +
                  (details.rotation * 57.2958);

          await updateModelTransform(
            model,
          );
        }
      }

      setState(() {});
      return;
    }

    ////////////////////////////////////////////////////////////
    /// SINGLE MODEL LOCKED
    ////////////////////////////////////////////////////////////

    if (selectedModel["locked"] == true) {
      return;
    }

    ////////////////////////////////////////////////////////////
    /// SINGLE FINGER MOVE
    ////////////////////////////////////////////////////////////

    if (details.pointerCount == 1) {

      final dx =
          details.focalPoint.dx -
              lastFocalPoint.dx;

      final dy =
          details.focalPoint.dy -
              lastFocalPoint.dy;

      selectedModel["x"] += dx;

      selectedModel["y"] += dy;

      lastFocalPoint =
          details.focalPoint;
    }

    ////////////////////////////////////////////////////////////
    /// DOUBLE FINGER SCALE + ROTATE
    ////////////////////////////////////////////////////////////

    if (details.pointerCount >= 2) {

      ////////////////////////////////////////////////////////////
      /// SCALE
      ////////////////////////////////////////////////////////////

      double newScale =
          startScale * details.scale;

      if (newScale < 0.3) {
        newScale = 0.3;
      }

      if (newScale > 6) {
        newScale = 6;
      }

      selectedModel["scale"] =
          newScale;

      ////////////////////////////////////////////////////////////
      /// ROTATION
      ////////////////////////////////////////////////////////////

      selectedModel["rotation"] =
          startRotation +
              (details.rotation * 57.2958);
    }

    ////////////////////////////////////////////////////////////
    /// UPDATE
    ////////////////////////////////////////////////////////////

    await updateModelTransform(
      selectedModel,
    );

    setState(() {});
  }
  ////////////////////////////////////////////////////////////
  /// LOCK
  ////////////////////////////////////////////////////////////

  void toggleLock() {

    selectedModel["locked"] =
    !(selectedModel["locked"] as bool);

    setState(() {});
  }




  ////////////////////////////////////////////////////////////
  /// DELETE
  ////////////////////////////////////////////////////////////

  void deleteCurrentModel() {

    if (models.length == 1) return;

    models.removeAt(selectedModelIndex);

    if (selectedModelIndex >= models.length) {

      selectedModelIndex =
          models.length - 1;
    }

    setState(() {});
  }

  ////////////////////////////////////////////////////////////
  /// BUILD
  ////////////////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {

    final locked =
        selectedModel["locked"] == true;

    return Scaffold(

      key: scaffoldKey,

      backgroundColor: Colors.black,

      drawer: AddModelDrawer(

        onModelSelected: (
            modelUrl,
            imageUrl,
            category,
            ) async {

          await loadNewModel(modelUrl);

        },
      ),

      appBar: AppBar(

        backgroundColor:
        const Color(0xff0f172a),

        elevation: 0,

        title: const Text(
          "3D Room Viewer",
        ),

        actions: [

          IconButton(

            onPressed: saveModelLink,

            icon: const Icon(
              Icons.save,
            ),
          ),

          IconButton(



            onPressed: toggleLock,

            icon: Icon(
              locked
                  ? Icons.lock
                  : Icons.lock_open,
            ),
          ),

          IconButton(

            onPressed: toggleViewMode,

            icon: Icon(

              viewMode
                  ? Icons.visibility
                  : Icons.visibility_off,

            ),
          ),

          IconButton(

            onPressed: deleteCurrentModel,

            icon: const Icon(
              Icons.delete,
            ),
          ),

          Padding(

            padding:
            const EdgeInsets.only(
              right: 10,
            ),

            child: ElevatedButton.icon(

              onPressed: () {

                scaffoldKey.currentState
                    ?.openDrawer();

              },

              style:
              ElevatedButton.styleFrom(

                backgroundColor:
                Colors.white10,

                foregroundColor:
                Colors.white,

                elevation: 0,

                shape:
                RoundedRectangleBorder(

                  borderRadius:
                  BorderRadius.circular(
                    14,
                  ),
                ),
              ),

              icon: const Icon(
                Icons.add,
              ),

              label: const Text(
                "Add Material",
              ),
            ),
          ),
        ],
      ),

      body: Stack(

        children: [

          GestureDetector(

            behavior:
            HitTestBehavior.opaque,

            onScaleStart:
            viewMode
                ? null
                : onScaleStart,

            onScaleUpdate:
            viewMode
                ? null
                : onScaleUpdate,

            child: WebViewWidget(
              controller: controller,
            ),
          ),

          if (loading)

            Container(

              color: Colors.black,

              child: const Center(
                child:
                CircularProgressIndicator(),
              ),
            ),

          Positioned(

            top: 15,
            left: 10,
            right: 10,

            child: SingleChildScrollView(

              scrollDirection:
              Axis.horizontal,

              child: Row(

                children: [

                  topButton(
                    icon:
                    Icons.keyboard_arrow_up,
                    text: "UP VIEW",
                    onTap: cameraUp,
                  ),

                  const SizedBox(width: 10),

                  topButton(
                    icon:
                    Icons.keyboard_arrow_down,
                    text: "DOWN VIEW",
                    onTap: cameraDown,
                  ),

                  const SizedBox(width: 10),

                  topButton(
                    icon:
                    Icons.home_work_outlined,
                    text: "INSIDE",
                    onTap: enterInsideView,
                  ),

                  const SizedBox(width: 10),

                  topButton(
                    icon:
                    Icons.refresh,
                    text: "RESET",
                    onTap: resetViewer,
                  ),
                ],
              ),
            ),
          ),

          Positioned(

            left: 15,
            top: 90,

            child: Container(

              padding:
              const EdgeInsets.all(12),

              decoration: BoxDecoration(

                color: Colors.black54,

                borderRadius:
                BorderRadius.circular(14),

                border: Border.all(
                  color: Colors.white12,
                ),
              ),

              child: Column(

                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [

                  const Text(
                    "1 Finger = Move",
                    style: TextStyle(
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 4),

                  const Text(
                    "2 Finger = Zoom + Rotate",
                    style: TextStyle(
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    viewMode
                        ? "View Mode ON"
                        : "Edit Mode ON",
                    style: TextStyle(
                      color: viewMode
                          ? Colors.greenAccent
                          : Colors.orangeAccent,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

          Positioned(

            left: 10,
            right: 10,
            bottom: 25,

            child: SizedBox(

              height: 85,

              child: ListView.builder(

                scrollDirection:
                Axis.horizontal,

                itemCount:
                models.length,

                itemBuilder:
                    (context, index) {

                  final model =
                  models[index];

                  final selected =
                      selectedModelIndex ==
                          index;

                  return GestureDetector(

                    onTap: () {

                      setState(() {

                        selectedModelIndex =
                            index;

                      });

                    },

                    child: AnimatedContainer(

                      duration:
                      const Duration(
                        milliseconds: 200,
                      ),

                      margin:
                      const EdgeInsets.only(
                        right: 12,
                      ),

                      padding:
                      const EdgeInsets.symmetric(
                        horizontal: 18,
                      ),

                      decoration:
                      BoxDecoration(

                        color: selected
                            ? Colors.blue
                            : Colors.white10,

                        borderRadius:
                        BorderRadius.circular(
                          18,
                        ),

                        border: Border.all(
                          color:
                          Colors.white24,
                        ),

                        boxShadow: [

                          if (selected)

                            BoxShadow(

                              color:
                              Colors.blue
                                  .withOpacity(
                                0.4,
                              ),

                              blurRadius: 20,
                            ),
                        ],
                      ),

                      child: Row(

                        children: [

                          Icon(

                            model["locked"]
                                ? Icons.lock
                                : Icons.view_in_ar,

                            color:
                            Colors.white,
                          ),

                          const SizedBox(
                            width: 8,
                          ),

                          Text(

                            "Model ${index + 1}",

                            style:
                            const TextStyle(

                              color:
                              Colors.white,

                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  ////////////////////////////////////////////////////////////
  /// TOP BUTTON
  ////////////////////////////////////////////////////////////

  Widget topButton({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {

    return ElevatedButton.icon(

      onPressed: onTap,

      style:
      ElevatedButton.styleFrom(

        backgroundColor:
        Colors.white10,

        foregroundColor:
        Colors.white,

        elevation: 0,

        padding:
        const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),

        shape:
        RoundedRectangleBorder(

          borderRadius:
          BorderRadius.circular(14),
        ),
      ),

      icon: Icon(icon),

      label: Text(text),
    );
  }
}