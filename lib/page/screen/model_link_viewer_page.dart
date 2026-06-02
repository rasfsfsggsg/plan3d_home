import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class ModelLinkViewerPage extends StatefulWidget {
  const ModelLinkViewerPage({super.key});

  @override
  State<ModelLinkViewerPage> createState() =>
      _ModelLinkViewerPageState();
}

class _ModelLinkViewerPageState
    extends State<ModelLinkViewerPage> {

  //////////////////////////////////////////////////////
  /// DUMMY MATTERPORT LINK
  //////////////////////////////////////////////////////

  final String matterportLink =
      "https://my.matterport.com/show/?m=Zf8HnTwFvBM&play=1&ts=0";

  //////////////////////////////////////////////////////
  /// SCREENSHOT CONTROLLER
  //////////////////////////////////////////////////////

  final ScreenshotController screenshotController =
  ScreenshotController();

  //////////////////////////////////////////////////////
  /// OPEN VIEWER
  //////////////////////////////////////////////////////

  Future<void> openViewer() async {
    final uri = Uri.parse(matterportLink);

    await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
  }

  //////////////////////////////////////////////////////
  /// COPY LINK
  //////////////////////////////////////////////////////

  Future<void> copyLink() async {
    await Clipboard.setData(
      ClipboardData(text: matterportLink),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Link Copied"),
      ),
    );
  }

  //////////////////////////////////////////////////////
  /// SHARE QR CODE IMAGE
  //////////////////////////////////////////////////////

  Future<void> shareQrCode() async {
    try {

      final Uint8List? image =
      await screenshotController.capture();

      if (image == null) return;

      final directory =
      await getTemporaryDirectory();

      final imagePath =
          "${directory.path}/matterport_qr.png";

      final file = File(imagePath);

      await file.writeAsBytes(image);

      await Share.shareXFiles(
        [XFile(file.path)],
        text:
        "Scan QR to Open 3D Matterport Tour\n\n$matterportLink",
      );

    } catch (e) {

      debugPrint("SHARE ERROR => $e");

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString(),
          ),
        ),
      );
    }
  }

  //////////////////////////////////////////////////////
  /// UI
  //////////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff0f172a),

      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          "Matterport QR Share",
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.center,

          children: [

            //////////////////////////////////////////////////////
            /// TITLE
            //////////////////////////////////////////////////////

            const Text(
              "Matterport 3D Tour",
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            //////////////////////////////////////////////////////
            /// LINK BOX
            //////////////////////////////////////////////////////

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),

              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius:
                BorderRadius.circular(12),
              ),

              child: SelectableText(
                matterportLink,
                style: const TextStyle(
                  color: Colors.greenAccent,
                ),
              ),
            ),

            const SizedBox(height: 30),

            //////////////////////////////////////////////////////
            /// QR AREA
            //////////////////////////////////////////////////////

            Screenshot(
              controller: screenshotController,

              child: Container(
                padding: const EdgeInsets.all(20),

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                  BorderRadius.circular(20),
                ),

                child: Column(
                  children: [

                    const Text(
                      "Scan To Open 3D Tour",
                      style: TextStyle(
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    QrImageView(
                      data: matterportLink,
                      version: QrVersions.auto,
                      size: 250,
                      backgroundColor:
                      Colors.white,
                    ),

                    const SizedBox(height: 20),

                    Text(
                      matterportLink,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              "Scan to Experience the Property.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white70,
              ),
            ),

            const SizedBox(height: 30),

            //////////////////////////////////////////////////////
            /// OPEN VIEWER
            //////////////////////////////////////////////////////

            SizedBox(
              width: double.infinity,
              height: 50,

              child: ElevatedButton.icon(
                onPressed: openViewer,

                icon: const Icon(
                  Icons.open_in_browser,
                ),

                label: const Text(
                  "Open Viewer",
                ),
              ),
            ),

            const SizedBox(height: 15),

            //////////////////////////////////////////////////////
            /// COPY LINK
            //////////////////////////////////////////////////////

            SizedBox(
              width: double.infinity,
              height: 50,

              child: ElevatedButton.icon(
                onPressed: copyLink,

                icon: const Icon(Icons.copy),

                label: const Text(
                  "Copy Link",
                ),
              ),
            ),

            const SizedBox(height: 15),

            //////////////////////////////////////////////////////
            /// SHARE QR
            //////////////////////////////////////////////////////

            SizedBox(
              width: double.infinity,
              height: 50,

              child: ElevatedButton.icon(
                onPressed: shareQrCode,

                icon: const Icon(Icons.share),

                label: const Text(
                  "Share QR on WhatsApp",
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}