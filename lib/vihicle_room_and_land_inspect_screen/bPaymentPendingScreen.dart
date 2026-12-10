import 'package:aflaosi/Screens/PaymentFailedScreen.dart';
import 'package:aflaosi/Screens/PaymentSuccessScreen%20.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:aflaosi/vihicle_room_and_land_inspect_screen/bPaymentFailedScreen.dart';
import 'package:aflaosi/vihicle_room_and_land_inspect_screen/bPaymentSuccessScreen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class bPaymentPendingScreen extends StatefulWidget {
  final String reference; // Paystack transaction reference
  final double amount; // Amount being paid
  final user_model user;
  final Map<String,dynamic> merchant;


  const bPaymentPendingScreen({
    Key? key,
    required this.reference,
    required this.amount,
    required this.user, required this.merchant
  }) : super(key: key);

  @override
  State<bPaymentPendingScreen> createState() => _bPaymentPendingScreenState();
}

class _bPaymentPendingScreenState extends State<bPaymentPendingScreen> {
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
    call_api api_calls = call_api();
    Map<String, dynamic> data = await api_calls.bookingVerifyPay(
        widget.reference, widget.user.authorization);
    if (data['status'] == true) {
      setState(() {
        _statusMessage = "Payment confirmed successfully!";
        _isChecking = false;
      });
      // Navigate to success page after a short delay
      await Future.delayed(const Duration(seconds: 2));
      Get.offAll(() => bPaymentSuccessScreen(
          amount: widget.amount.toString(),
          transactionRef: widget.reference,
          date: "${DateTime.now()}",
          userName: widget.user.user_name,
          user: widget.user,
                                    merchant:widget.merchant

          ));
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
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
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
                      Get.offAll(() => bPaymentSuccessScreen(
                          amount: widget.amount.toString(),
                          transactionRef: widget.reference,
                          date: "${DateTime.now()}",
                          userName: widget.user.user_name,
                          user: widget.user,
                          merchant:widget.merchant
                          ));
                    } else {
                      setState(() {
                        _statusMessage =
                            "Payment not yet confirmed. Please wait or try again.";
                        _isChecking = false;
                      });
                      Get.to(() => bPaymentFailedScreen(
                            errorMessage:
                                "Payment not confirmed yet. Try again.",
                            transactionRef: widget.reference,
                            user: widget.user,
                            amount: widget.amount,
                            merchant: widget.merchant,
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
    );
  }
}
