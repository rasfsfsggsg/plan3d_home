import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class MatterportWebviewPage
    extends StatefulWidget {

  ////////////////////////////////////////////////////////////
  /// DYNAMIC URL
  ////////////////////////////////////////////////////////////

  final String matterportUrl;

  const MatterportWebviewPage({

    super.key,

    required this.matterportUrl,
  });

  @override
  State<MatterportWebviewPage>
  createState() =>
      _MatterportWebviewPageState();
}

class _MatterportWebviewPageState
    extends State<MatterportWebviewPage> {

  late final WebViewController
  controller;

  bool isLoading = true;

  @override
  void initState() {

    super.initState();

    ////////////////////////////////////////////////////////////
    /// WEBVIEW CONTROLLER
    ////////////////////////////////////////////////////////////

    controller = WebViewController()

      ..setJavaScriptMode(
        JavaScriptMode.unrestricted,
      )

      ..setBackgroundColor(
        const Color(0xff0f172a),
      )

      ..setNavigationDelegate(

        NavigationDelegate(

          onPageStarted: (url) {

            setState(() {

              isLoading = true;
            });
          },

          onPageFinished: (url) {

            setState(() {

              isLoading = false;
            });
          },
        ),
      )

      ..loadRequest(

        Uri.parse(
          widget.matterportUrl,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
      const Color(0xff0f172a),

      ////////////////////////////////////////////////////////////
      /// APPBAR
      ////////////////////////////////////////////////////////////

      appBar: AppBar(

        elevation: 0,

        backgroundColor:
        const Color(0xff0f172a),

        centerTitle: true,

        iconTheme: const IconThemeData(
          color: Colors.white,
        ),

        title: const Text(

          "3D Home Walkthrough",

          style: TextStyle(

            color: Colors.white,

            fontWeight:
            FontWeight.bold,
          ),
        ),

        actions: [

          ////////////////////////////////////////////////////////////
          /// REFRESH BUTTON
          ////////////////////////////////////////////////////////////

          IconButton(

            onPressed: () {

              controller.reload();
            },

            icon: const Icon(
              Icons.refresh,
            ),
          ),
        ],
      ),

      ////////////////////////////////////////////////////////////
      /// BODY
      ////////////////////////////////////////////////////////////

      body: Stack(

        children: [

          ////////////////////////////////////////////////////////////
          /// WEBVIEW
          ////////////////////////////////////////////////////////////

          WebViewWidget(
            controller: controller,
          ),

          ////////////////////////////////////////////////////////////
          /// LOADING
          ////////////////////////////////////////////////////////////

          if (isLoading)

            Container(

              color:
              const Color(0xff0f172a),

              child: const Center(

                child:
                CircularProgressIndicator(
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }
}