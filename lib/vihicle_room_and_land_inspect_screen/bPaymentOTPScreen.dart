import 'package:aflaosi/Screens/PaymentPendingScreen.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:aflaosi/vihicle_room_and_land_inspect_screen/bPaymentFailedScreen.dart';
import 'package:aflaosi/vihicle_room_and_land_inspect_screen/bPaymentPendingScreen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pinput/pinput.dart';

class bPaymentOTPScreen extends StatefulWidget {
  final String reference;
  final double amount;
  final String method;
  final user_model user;
  final Map<String,dynamic>merchant;

  const bPaymentOTPScreen({
    Key? key,
    required this.reference,
    required this.amount,
    required this.method,
    required this.user,required this.merchant
  }) : super(key: key);

  @override
  State<bPaymentOTPScreen> createState() => _bPaymentOTPScreenState();
}

class _bPaymentOTPScreenState extends State<bPaymentOTPScreen> {
  final TextEditingController _otpController = TextEditingController();
  bool _isVerifying = false;

  void _verifyOTP() async {
    final otp = _otpController.text.trim();

    if (otp.isEmpty || otp.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid OTP.")),
      );
      return;
    }

    setState(() => _isVerifying = true);

    try {
      call_api call = call_api();
      Map<String, dynamic> data = await call.bookingVerifytop(
          otp, widget.reference, widget.user.authorization);
      if (data['status'] == true) {
        Get.to(() => bPaymentPendingScreen(
              reference: widget.reference,
              amount: widget.amount,
              user: widget.user,
             merchant:widget.merchant

            ));
      } else {
        setState(() => _isVerifying = false);
        Get.to(() => bPaymentFailedScreen(
              errorMessage: "Payment not confirmed yet. Try again.",
              transactionRef: widget.reference,
              user: widget.user,
              amount: widget.amount,
              merchant: widget.merchant,
            ));
      }

      // Navigate or show success
      Navigator.pop(context, true);
    } catch (e) {
      setState(() => _isVerifying = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("OTP verification failed: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
                backgroundColor: const Color(0xFFF8F9FA),

      appBar: AppBar(
                                backgroundColor: Colors.transparent,

        title: const Text("Verify Otp",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(2)),
        ),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            Icon(Icons.lock_outline, size: 60, color: theme.primaryColor),
            const SizedBox(height: 20),
            Text(
              "Enter OTP to Confirm Payment",
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              "We’ve sent a code to your ${widget.method} account for GHS${widget.amount}",
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 30),

            // OTP Input Field
            Pinput(
              controller: _otpController,
              length: 6,
              showCursor: true,
              keyboardType: TextInputType.number,
              defaultPinTheme: PinTheme(
                width: 50,
                height: 60,
                textStyle: const TextStyle(fontSize: 20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade400),
                ),
              ),
            ),
            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: _isVerifying ? null : _verifyOTP,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: _isVerifying
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Verify OTP"),
            ),
          ],
        ),
      ),
    );
  }
}
