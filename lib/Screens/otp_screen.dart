import 'package:aflaosi/Screens/PaymentFailedScreen.dart';
import 'package:aflaosi/Screens/PaymentPendingScreen.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pinput/pinput.dart';

class PaymentOTPScreen extends StatefulWidget {
  final String reference;
  final double amount;
  final String method;
  final user_model user;

  const PaymentOTPScreen({
    Key? key,
    required this.reference,
    required this.amount,
    required this.method,
    required this.user,
  }) : super(key: key);

  @override
  State<PaymentOTPScreen> createState() => _PaymentOTPScreenState();
}

class _PaymentOTPScreenState extends State<PaymentOTPScreen> {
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
        Get.to(() => PaymentPendingScreen(
              reference: widget.reference,
              amount: widget.amount,
              user: widget.user,
            ));
      } else {
        setState(() => _isVerifying = false);
        Get.to(() => PaymentFailedScreen(
              errorMessage: "Payment not confirmed yet. Try again.",
              transactionRef: widget.reference,
              user: widget.user,
              amount: widget.amount,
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
    Size size = MediaQuery.of(context).size;

    final theme = Theme.of(context);

    return Scaffold(
                backgroundColor: const Color(0xFFF8F9FA),

      appBar: AppBar(
                        backgroundColor: Colors.transparent,

        title: const Text("VERIFY OTP",style:TextStyle(color:Colors.black)),
        centerTitle: true,
              iconTheme: const IconThemeData(
        color:Colors.black
      ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(2)),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.only(
            left: kIsWeb? size.width * 0.1 : 0,
            right: kIsWeb ? size.width * 0.1 : 0),
        child: SizedBox(
          width: size.width >1200 ? size.width * 0.8 : size.width,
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
                  backgroundColor: Colors.deepPurple,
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
      ),
    );
  }
}
