import 'package:aflaosi/Screens/PaymentFailedScreen.dart';
import 'package:aflaosi/Screens/PaymentPendingScreen.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PaystackWebViewScreen extends StatefulWidget {
  final String checkoutUrl;
  final user_model user;
  final String reference; // Paystack transaction reference
  final double amount;

  const PaystackWebViewScreen({
    Key? key,
    required this.checkoutUrl,
    required this.user,
    required this.reference,
    required this.amount,
  }) : super(key: key);

  @override
  State<PaystackWebViewScreen> createState() => _PaystackWebViewScreenState();
}

class _PaystackWebViewScreenState extends State<PaystackWebViewScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _hasNavigatedToVerify = false;

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => _isLoading = true),
          onPageFinished: (_) => setState(() => _isLoading = false),
          onNavigationRequest: (NavigationRequest request) {
            final url = request.url;

            //  Handle successful payment verification redirect
            if (url.contains('/payments/verify')) {
              final uri = Uri.parse(url);
              final reference2 = uri.queryParameters['reference'];
              _hasNavigatedToVerify = true;
              Get.to(() => PaymentPendingScreen(
                    reference: widget.reference,
                    amount: widget.amount,
                    user: widget.user,
                  ));

              return NavigationDecision.prevent;
            }

            // Handle Paystack redirect on failure or cancellation
            if (url.contains('status=failed') ||
                url.contains('status=cancelled')) {
              Get.offAll(() => {
                    PaymentFailedScreen(
                        errorMessage: "Payment failed! Try again",
                        transactionRef: widget.reference,
                        user: widget.user,
                        amount: widget.amount)
                  });
              Navigator.pop(context, {
                "status": "failed",
              });
              return NavigationDecision.prevent;
            }

            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.checkoutUrl));
  }

  @override
  void dispose() {
    //  Detect if user closed before finishing
    if (!_hasNavigatedToVerify) {
      Get.offAll(() => {
            PaymentFailedScreen(
              errorMessage: "Payment failed! Try again",
              transactionRef: widget.reference,
              user: widget.user,
              amount: widget.amount,
            )
          });
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
                backgroundColor: const Color(0xFFF8F9FA),

      appBar: AppBar(
                        backgroundColor: Colors.transparent,

        title: const Text("COMPLETE PAYMENT", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),),
        leading: IconButton(
          icon: const Icon(Icons.close,color:Colors.black),
          onPressed: () {
            Navigator.pop(context, {"status": "cancelled"});
            Get.back();
          },
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(2)),
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(color: Colors.deepPurple),
            ),
        ],
      ),
    );
  }
}
