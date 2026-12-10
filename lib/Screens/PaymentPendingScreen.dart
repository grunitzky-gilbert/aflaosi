import 'package:aflaosi/Screens/PaymentFailedScreen.dart';
import 'package:aflaosi/Screens/PaymentSuccessScreen%20.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PaymentPendingScreen extends StatefulWidget {
  final String reference; // Paystack transaction reference
  final double amount; // Amount being paid
  final user_model user;

  const PaymentPendingScreen({
    Key? key,
    required this.reference,
    required this.amount,
    required this.user,
  }) : super(key: key);

  @override
  State<PaymentPendingScreen> createState() => _PaymentPendingScreenState();
}

class _PaymentPendingScreenState extends State<PaymentPendingScreen> {
  bool _isChecking = true;
  String _statusMessage = "Verifying your payment...";

  @override
  void initState() {
    super.initState();
    _checkPaymentStatus();
  }

  Future<void> _checkPaymentStatus() async {
    // Simulate waiting or call your backend /verify endpoint here
    await Future.delayed(const Duration(seconds: 3));

    // Example: call your API here
    // final response = await http.get(Uri.parse('https://yourapi.com/verify/${widget.reference}'));
    // final result = jsonDecode(response.body);

    // Here we’ll just simulate success
    call_api api_calls = call_api();
    Map<String, dynamic> data =
        await api_calls.verifyPay(widget.reference, widget.user.authorization);
    if (data['status'] == true) {
      setState(() {
        _statusMessage = "Payment confirmed successfully!";
        _isChecking = false;
      });
      // Navigate to success page after a short delay
      await Future.delayed(const Duration(seconds: 2));
      Get.offAll(() => PaymentSuccessScreen(
          amount: widget.amount.toString(),
          transactionRef: widget.reference,
          date: "${DateTime.now()}",
          userName: widget.user.user_name,
          user: widget.user));
    } else {
      setState(() {
        _statusMessage = "Payment not yet confirmed. Please wait or try again.";
        _isChecking = false;
      });
      //await Future.delayed(const Duration(seconds: 2));
      //Get.to(() => PaymentFailedScreen(errorMessage: "Payment not confirmed yet. Try again.",transactionRef: widget.reference));
    }
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: EdgeInsets.only(
              left: kIsWeb ? size.width * 0.1 : 0,
              right: kIsWeb ? size.width * 0.1 : 0),
          child: SizedBox(
            width: size.width > 1200 ? size.width * 0.6 : size.width,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _isChecking
                    ? const CircularProgressIndicator(
                        color: Colors.deepPurple,
                        strokeWidth: 4,
                      )
                    : const Icon(Icons.hourglass_empty,
                        color: Colors.orange, size: 60),
                const SizedBox(height: 24),
                Text(
                  _statusMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  "Reference: ${widget.reference}",
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 8),
                Text(
                  "Amount: GHS${widget.amount}",
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 40),
                if (!_isChecking)
                  ElevatedButton.icon(
                    onPressed: () async {
                      call_api api_calls = call_api();
                      Map<String, dynamic> data = await api_calls.verifyPay(
                          widget.reference, widget.user.authorization);
                      if (data['status'] == true) {
                        setState(() {
                          _statusMessage = "Payment confirmed successfully!";
                          _isChecking = false;
                        });
                        // Navigate to success page after a short delay
                        await Future.delayed(const Duration(seconds: 2));
                        Get.offAll(() => PaymentSuccessScreen(
                            amount: widget.amount.toString(),
                            transactionRef: widget.reference,
                            date: "${DateTime.now()}",
                            userName: widget.user.user_name,
                            user: widget.user));
                      } else {
                        setState(() {
                          _statusMessage =
                              "Payment not yet confirmed. Please wait or try again.";
                          _isChecking = false;
                        });
                        await Future.delayed(const Duration(seconds: 2));
                        Get.to(() => PaymentFailedScreen(
                              errorMessage:
                                  "Payment not confirmed yet. Try again.",
                              transactionRef: widget.reference,
                              user: widget.user,
                              amount: widget.amount,
                            ));
                      }
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text("Recheck Status"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
