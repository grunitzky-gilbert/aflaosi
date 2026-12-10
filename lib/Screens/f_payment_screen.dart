import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

// Your existing imports
import 'package:aflaosi/Screens/PaymentFailedScreen.dart';
import 'package:aflaosi/Screens/PaymentPendingScreen.dart';
import 'package:aflaosi/Screens/PaymentSuccessScreen%20.dart';
import 'package:aflaosi/Screens/PaystackWebViewScreen.dart';
import 'package:aflaosi/Screens/otp_screen.dart';
import 'package:aflaosi/Widgets/custom_snackbar.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:aflaosi/theme/palette.dart';

class PaymentMethodScreen extends StatefulWidget {
  final user_model user;
  final String orderID;
  final double amount;

  const PaymentMethodScreen({
    Key? key,
    required this.user,
    required this.orderID,
    required this.amount,
  }) : super(key: key);

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  // Local UI State
  String selectedMethod = "";
  String _selectedNetwork = "";
  final TextEditingController _infoController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _infoController.dispose(); // Clean up controller
    super.dispose();
  }

  void _startVerificationPolling(String reference, BuildContext context) async {
    bool paymentVerified = false;
    int attempts = 0;
    const int maxAttempts = 15;
    final call_api api_calls = call_api();

    while (!paymentVerified && attempts < maxAttempts) {
      await Future.delayed(const Duration(seconds: 3));

      try {
        Map<String, dynamic> data =
            await api_calls.verifyPay(reference, widget.user.authorization);

        if (data['status'] == true) {
          paymentVerified = true;
          if (mounted) {
            Get.off(() => PaymentSuccessScreen(
                  amount: widget.amount.toString(),
                  transactionRef: reference,
                  date: "${DateTime.now()}",
                  userName: widget.user.user_name,
                  user: widget.user,
                ));
          }
          return;
        }
      } catch (e) {
        debugPrint("Polling error: $e");
      }
      attempts++;
    }

    if (mounted && !paymentVerified) {
      customSnackBar("Payment", "Payment not completed", Palette.warning);
      Get.to(() => PaymentFailedScreen(
            errorMessage: "Payment not confirmed. Please try again.",
            transactionRef: reference,
            user: widget.user,
            amount: widget.amount,
          ));
    }
  }

  Future<void> _checkPaymentStatus(String reference) async {
    final call_api api_calls = call_api();
    try {
      Map<String, dynamic> data =
          await api_calls.verifyPay(reference, widget.user.authorization);

      if (data['status'] == true) {
        Get.to(() => PaymentSuccessScreen(
              amount: widget.amount.toString(),
              transactionRef: reference,
              date: "${DateTime.now()}",
              userName: widget.user.user_name,
              user: widget.user,
            ));
      } else {
        Get.to(() => PaymentFailedScreen(
              errorMessage: "Payment not confirmed yet. Try again.",
              transactionRef: reference,
              user: widget.user,
              amount: widget.amount,
            ));
      }
    } catch (e) {
      customSnackBar("Error", "Could not verify payment", Palette.error);
    }
  }

  final List<Map<String, dynamic>> paymentMethods = [
    {
      "name": "Card",
      "icon": Icons.credit_card,
      "hint": "Enter your email address",
      "key": "card"
    },
    {
      "name": "Mobile Money",
      "icon": Icons.phone_android,
      "hint": "Enter MoMo number (e.g. 024XXXXXXX)",
      "key": "mobile_money"
    },
    {
      "name": "Bank Transfer",
      "icon": Icons.account_balance,
      "hint": "Enter your account name",
      "key": "bank_transfer"
    },
  ];

  final List<String> momoNetworks = [
    'MTN',
    'Vodafone',
    'AirtelTigo',
    'M-PESA',
    'Orange',
    'Wave'
  ];

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    final selected = paymentMethods.firstWhere(
      (m) => m['key'] == selectedMethod,
      orElse: () => {},
    );

    return Scaffold(
                backgroundColor: const Color(0xFFF8F9FA),

      appBar: AppBar(
                        backgroundColor: Colors.transparent,

        title: const Text("PAYMENT METHOD",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(2)),
        ),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: kIsWeb ? size.width * 0.2 : 20,
            vertical: 20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Choose your preferred payment method:",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              ...paymentMethods.map((method) {
                final isSelected = selectedMethod == method['key'];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    onTap: () => setState(() {
                      selectedMethod = method['key'];
                      _infoController.clear();
                    }),
                    borderRadius: BorderRadius.circular(12),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.deepPurple.withOpacity(0.05)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? Colors.deepPurple
                              : Colors.grey.shade300,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(method['icon'],
                              color:
                                  isSelected ? Colors.deepPurple : Colors.grey),
                          const SizedBox(width: 15),
                          Text(
                            method['name'],
                            style: TextStyle(
                              fontSize: 16,
                              color: isSelected
                                  ? Colors.deepPurple
                                  : Colors.black87,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                          const Spacer(),
                          if (isSelected)
                            const Icon(Icons.check_circle,
                                color: Colors.deepPurple, size: 20),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
              if (selectedMethod.isNotEmpty) ...[
                const SizedBox(height: 20),
                if (selectedMethod == "mobile_money") ...[
                  TextField(
                    controller: _infoController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: selected['hint'],
                      prefixIcon: const Icon(Icons.phone_iphone),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(height: 25),
                  const Text("Select Mobile Money Network",
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    children: momoNetworks.map((network) {
                      return ChoiceChip(
                        label: Text(network),
                        selected: _selectedNetwork == network,
                        selectedColor: Colors.deepPurple.withOpacity(0.2),
                        onSelected: (val) =>
                            setState(() => _selectedNetwork = network),
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 40),
                ElevatedButton(
                  onPressed: () async {
                          if (_infoController.text.isEmpty &&
                              selectedMethod == "mobile_money") {
                            customSnackBar("Required",
                                "Please enter your number", Palette.warning);
                            return;
                          }

                          setState(() => _isLoading = true);
                          call_api api = call_api();

                          try {
                            Map<String, dynamic> data = await api.pay(
                                widget.user.user_email,
                                widget.amount,
                                selectedMethod,
                                _infoController.text,
                                _selectedNetwork,
                                widget.orderID,
                                widget.user.authorization);


                            // 1. Handle OTP
                            if (data['message'] ==
                                'OTP required for this transaction') {
                              Get.to(() => PaymentOTPScreen(
                                    method: selectedMethod,
                                    amount: widget.amount,
                                    reference: widget.orderID,
                                    user: widget.user,
                                  ));
                            }

                            // 2. Handle Card/Web
                            else if (data['message']
                                    ?.contains('successfully') ??
                                false) {
                              final String authUrl =
                                  data['data']['authorization_url'];
                              final String ref = data['data']['reference'];

                              if (kIsWeb ||
                                  Platform.isWindows ||
                                  Platform.isMacOS) {
                                await launchUrl(Uri.parse(authUrl),
                                    mode: LaunchMode.externalApplication);
                                _startVerificationPolling(ref, context);
                              } else {
                                Get.to(() => PaystackWebViewScreen(
                                      checkoutUrl: authUrl,
                                      user: widget.user,
                                      reference: ref,
                                      amount: widget.amount,
                                    ));
                              }
                            }

                            // 3. Handle Mobile Money Pending
                            else if (data['message'] ==
                                'Mobile money payment initiated') {
                              Get.to(() => PaymentPendingScreen(
                                    reference: widget.orderID,
                                    amount: widget.amount,
                                    user: widget.user,
                                  ));
                            }
                          } catch (e) {
                            customSnackBar(
                                "Error",
                                "Transaction failed to initialize",
                                Palette.error);
                          } finally {
                            if (mounted) setState(() => _isLoading = false);
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 55),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Continue to Payment",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ]
            ],
          ),
        ),
      ),
    );
  }
}
