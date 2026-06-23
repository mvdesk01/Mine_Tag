import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:mine_tags/features/vehicle_registration/data/models/payment_model.dart';
import 'package:webview_flutter/webview_flutter.dart';

class BillDeskWebView extends StatefulWidget {
  final BillDeskResponse paymentResponse;

  const BillDeskWebView({
    super.key,
    required this.paymentResponse,
  });

  @override
  State<BillDeskWebView> createState() =>
      _BillDeskWebViewState();
}

class _BillDeskWebViewState
    extends State<BillDeskWebView> {

  late final WebViewController controller;

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(
        JavaScriptMode.unrestricted,
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            debugPrint(
              "PAGE STARTED : $url",
            );
          },

          onPageFinished: (url) {
            debugPrint(
              "PAGE FINISHED : $url",
            );
          },

          onNavigationRequest: (request) {
            debugPrint("NAVIGATION : ${request.url}",);

            /// TODO:
            /// replace with actual callback url

            if (request.url.contains("BilldeskResponse")) {
              Navigator.pop(
                context,
                true,
              );

              return NavigationDecision.prevent;
            }

            return NavigationDecision.navigate;
          },
        ),
      );

    _loadBillDeskPage();
  }

  Future<void> _loadBillDeskPage() async {

    final body = utf8.encode(
      jsonEncode({
        "mercid": widget.paymentResponse.mercid,
        "bdorderid": widget.paymentResponse.bdorderid,
        "rdata": widget.paymentResponse.rdata,
      }),
    );

    await controller.loadRequest(Uri.parse(
      widget.paymentResponse.redirectUrl,),
      method: LoadRequestMethod.post,
      headers: {
        "Authorization": widget.paymentResponse.authorization,
        "Content-Type": "application/json",
      },
      body: body,
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "BillDesk Payment",
        ),
      ),
      body: WebViewWidget(
        controller: controller,
      ),
    );
  }
}