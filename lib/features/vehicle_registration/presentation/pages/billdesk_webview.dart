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
    // _checkPendingPayment();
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

  /// Many payment gateways work more reliably with an auto-submitting HTML form rather than loadRequest().
  // Future<void> _loadBillDeskPage() async {
  //
  //   final Uint8List body = Uint8List.fromList(
  //     utf8.encode(
  //           "mercid=${widget.paymentResponse.mercid}"
  //           "&bdorderid=${widget.paymentResponse.bdorderid}"
  //           "&rdata=${Uri.encodeComponent(widget.paymentResponse.rdata)}",
  //     ),
  //   );
  //
  //   await controller.loadRequest(
  //     Uri.parse(widget.paymentResponse.redirectUrl),
  //     method: LoadRequestMethod.post,
  //     headers: {
  //       "Authorization": widget.paymentResponse.authorization,
  //       "Content-Type": "application/x-www-form-urlencoded",
  //     },
  //     body: body,
  //   );
  // }

  Future<void> _loadBillDeskPage() async {

    final html = '''
      <!DOCTYPE html>
      <html>
      <head>
      <meta name="viewport" content="width=device-width, initial-scale=1.0">
      </head>
      
      <body onload="document.getElementById('sdklaunch').submit();">
      
      <form
          id="sdklaunch"
          name="sdklaunch"
          action="${widget.paymentResponse.redirectUrl}"
          method="POST">
      
          <input
              type="hidden"
              id="merchantid"
              name="merchantid"
              value="${widget.paymentResponse.mercid}" />
      
          <input
              type="hidden"
              id="bdorderid"
              name="bdorderid"
              value="${widget.paymentResponse.bdorderid}" />
      
          <input
              type="hidden"
              id="rdata"
              name="rdata"
              value="${widget.paymentResponse.rdata}" />
      
      </form>
      
      <p>Redirecting to BillDesk...</p>
      
      </body>
      </html>
      ''';

    debugPrint("===== BILLDESK REQUEST =====");
    debugPrint("URL : ${widget.paymentResponse.redirectUrl}");
    debugPrint("merchantid : ${widget.paymentResponse.mercid}");
    debugPrint("bdorderid : ${widget.paymentResponse.bdorderid}");
    debugPrint("rdata : ${widget.paymentResponse.rdata}");

    await controller.loadHtmlString(html);
  }

  // Future<void> _checkPendingPayment() async {
  //
  //   if(await PaymentSession.isPending()){
  //
  //     final orderId =
  //     await PaymentSession.orderId();
  //
  //     if(!mounted) return;
  //
  //     final resume =
  //     await showDialog<bool>(
  //
  //       context: context,
  //
  //       builder:(_){
  //
  //         return AlertDialog(
  //
  //           title: Text(
  //               "Pending Payment"
  //           ),
  //
  //           content: Text(
  //
  //               "A payment is already in progress."
  //
  //           ),
  //
  //           actions:[
  //
  //             TextButton(
  //
  //               onPressed:(){
  //
  //                 Navigator.pop(
  //                   context,
  //                   false,
  //                 );
  //
  //               },
  //
  //               child: Text(
  //                   "Cancel Payment"
  //               ),
  //
  //             ),
  //
  //             ElevatedButton(
  //
  //               onPressed:(){
  //
  //                 Navigator.pop(
  //                   context,
  //                   true,
  //                 );
  //
  //               },
  //
  //               child: Text(
  //                   "Resume"
  //               ),
  //
  //             ),
  //
  //           ],
  //
  //         );
  //
  //       },
  //
  //     );
  //
  //     if(resume==false){
  //
  //       await _resetPayment();
  //
  //     }
  //
  //   }
  //
  // }

  @override
  Widget build(BuildContext context) {

    return PopScope(

      canPop:false,

      onPopInvokedWithResult:
          (didPop,result) async{

        if(didPop) return;

        final exit =
        await showDialog<bool>(

          context: context,

          builder:(_){

            return AlertDialog(

              title: Text(
                  "Cancel Payment?"
              ),

              content: Text(

                  "Payment has not been completed."

              ),

              actions:[

                TextButton(

                  onPressed:(){

                    Navigator.pop(
                      context,
                      false,
                    );

                  },

                  child: Text(
                      "Continue"
                  ),

                ),

                ElevatedButton(

                  onPressed:(){

                    Navigator.pop(
                      context,
                      true,
                    );

                  },

                  child: Text(
                      "Cancel"
                  ),

                ),

              ],

            );

          },

        );

        if(exit==true){

          Navigator.pop(
            context,
            false,
          );

        }

      },

      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            "BillDesk Payment",
          ),
        ),
        body: WebViewWidget(
          controller: controller,
        ),
      )
    );


  }
}