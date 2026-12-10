import 'dart:io';
import 'package:aflaosi/Screens/PaymentFailedScreen.dart';
import 'package:aflaosi/Screens/PaymentPendingScreen.dart';
import 'package:aflaosi/Screens/PaymentSuccessScreen%20.dart';
import 'package:aflaosi/Screens/PaystackWebViewScreen.dart';
import 'package:aflaosi/Screens/otp_screen.dart';
import 'package:aflaosi/Widgets/custom_snackbar.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:aflaosi/theme/palette.dart';
import 'package:aflaosi/vihicle_room_and_land_inspect_screen/bPaymentOTPScreen.dart';
import 'package:aflaosi/vihicle_room_and_land_inspect_screen/bPaymentPendingScreen.dart';
import 'package:aflaosi/vihicle_room_and_land_inspect_screen/bPaymentSuccessScreen.dart';
import 'package:aflaosi/vihicle_room_and_land_inspect_screen/bPaystackWebViewScreen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class BookPaymentMethodScreen extends StatefulWidget {
  final user_model user;
  final String bookId;
  final double amount;
  final Map<String, dynamic> merchant;
  const BookPaymentMethodScreen(
      {Key? key,
      required this.user,
      required this.bookId,
      required this.amount,
      required this.merchant})
      : super(key: key);

  @override
  State<BookPaymentMethodScreen> createState() => _BookPaymentMethodScreenState(
      user: this.user,
      bookId: this.bookId,
      amount: this.amount,
      merchant: this.merchant);
}

class _BookPaymentMethodScreenState extends State<BookPaymentMethodScreen> {
  final user_model user;
  final String bookId;
  final double amount;
  final Map<String, dynamic> merchant;

  _BookPaymentMethodScreenState(
      {required this.user,
      required this.bookId,
      required this.amount,
      required this.merchant});

  String selectedMethod = "";
  String _selectedNetwork = "";
  final TextEditingController _infoController = TextEditingController();
  void _startVerificationPolling(String reference, context) async {
    const checkInterval = Duration(seconds: 5);
    int maxAttempts = 12; // ~1 minute total

    for (int i = 0; i < maxAttempts; i++) {
      _checkPaymentStatus(reference);
      await Future.delayed(checkInterval);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Payment not confirmed yet. Try again.")),
    );
    Navigator.pop(context, false);
  }

  Future<void> _checkPaymentStatus(String reference) async {
    // Simulate waiting or call your backend /verify endpoint here
    call_api api_calls = call_api();
    Map<String, dynamic> data =
        await api_calls.bookingVerifyPay(reference, user.authorization);
    if (data['status'] == true) {
      Get.to(() => bPaymentSuccessScreen(
          amount: amount.toString(),
          transactionRef: reference,
          date: "${DateTime.now()}",
          userName: user.user_name,
          user: user,
          merchant: widget.merchant));
    } else {
      Get.to(() => PaymentFailedScreen(
            errorMessage: "Payment not confirmed yet. Try again.",
            transactionRef: reference,
            user: user,
            amount: amount,
          ));
    }
  }

  // Payment methods available for Ghana
  final List<Map<String, dynamic>> paymentMethods = [
    {
      "name": "Card",
      "icon": Icons.credit_card,
      "hint": "Enter your email address",
      "key": "card",
    },
    {
      "name": "Mobile Money",
      "icon": Icons.phone_android,
      "hint": "Enter your MoMo number (e.g. 024XXXXXXX)",
      "key": "mobile_money",
    },
    {
      "name": "Bank Transfer",
      "icon": Icons.account_balance,
      "hint": "Enter your account name",
      "key": "bank_transfer",
    },
  ];
  final List<String> momoNetworks = [
    'MTN',
    'Vodafone',
    'AirtelTigo',
  ];

  @override
  Widget build(BuildContext context) {
    final selected = paymentMethods.firstWhere(
      (m) => m['key'] == selectedMethod,
      orElse: () => {},
    );

    return Scaffold(
                backgroundColor: const Color(0xFFF8F9FA),

      appBar: AppBar(
                                backgroundColor: Colors.transparent,

        leading:IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () {
              Get.back();
            }),
        title: const Text("Select Payment Method",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(2)),
        ),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Choose your preferred payment method:",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 20),

            // Payment method buttons
            ...paymentMethods.map((method) {
              final isSelected = selectedMethod == method['key'];
              return GestureDetector(
                onTap: () {
                  setState(() {
                    selectedMethod = method['key'];
                    _infoController.clear();
                  });
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.blue.shade50 : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? Colors.blue : Colors.grey.shade300,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(method['icon'],
                          color: isSelected ? Colors.blue : Colors.grey),
                      const SizedBox(width: 10),
                      Text(
                        method['name'],
                        style: TextStyle(
                          fontSize: 16,
                          color: isSelected ? Colors.blue : Colors.black,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 20),

            if (selectedMethod != null) ...[
              TextField(
                controller: _infoController,
                keyboardType: selectedMethod == "mobile_money"
                    ? TextInputType.phone
                    : TextInputType.text,
                decoration: InputDecoration(
                  labelText: selected['hint'],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Show mobile money network selector only if chosen
              if (selectedMethod == "mobile_money") ...[
                const SizedBox(height: 20),
                const Text(
                  "Select Mobile Money Network",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                ...momoNetworks.map((network) {
                  return RadioListTile<String>(
                    title: Text(network),
                    value: network,
                    groupValue: _selectedNetwork,
                    onChanged: (value) {
                      setState(() {
                        _selectedNetwork = value.toString();
                      });
                    },
                  );
                }),
              ],

              ElevatedButton(
                onPressed: () async {
                  if (_infoController.text.isEmpty &&
                      _selectedNetwork == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text("Please fill in the required field.")),
                    );
                    return;
                  }

                  // You can handle next step here, e.g., send to backend
                  call_api api = call_api();
                  Map<String, dynamic> data = await api.bookingspay(
                      user.user_email,
                      amount,
                      selectedMethod,
                      _infoController.text,
                      _selectedNetwork,
                      bookId,
                      merchant['referralCode'],
                      user.authorization);

                  //check if otp is required and navigate accordingly
                  if (data['message'] == 'OTP required for this transaction') {
                    Get.to(() => bPaymentOTPScreen(
                        method: selectedMethod,
                        amount: amount,
                        reference: bookId,
                        user: user,
                        merchant: widget.merchant));
                  }
                  //check if payment method is card and navigate to card payment screen
                  if (data['message'] ==
                      'Card payment initialized successfully') {
                    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
                      Get.to(() => bPaystackWebViewScreen(
                          checkoutUrl: data['data']['authorization_url'],
                          user: user,
                          reference: bookId,
                          amount: amount,
                          merchant: widget.merchant));
                    }
                  } else if (kIsWeb) {
                    WidgetsBinding.instance.addPostFrameCallback((_) async {
                      await launchUrl(
                          Uri.parse(data['data']['authorization_url']),
                          mode: LaunchMode.externalApplication);
                      _startVerificationPolling(data['reference'], context);
                      Navigator.pop(context, true);
                    });
                  } else if (Platform.isWindows ||
                      Platform.isMacOS ||
                      Platform.isLinux) {
                    WidgetsBinding.instance.addPostFrameCallback((_) async {
                      await launchUrl(
                          Uri.parse(data['data']['authorization_url']),
                          mode: LaunchMode.externalApplication);
                      _startVerificationPolling(data['reference'], context);
                      Navigator.pop(context, true);
                    });
                  } else {
                    customSnackBar(
                        "Error!", "Unsupported platform", Palette.error);
                  }
                  //check if payment is initialize for payment and navigate to pending payment screen for verification
                  if (data['message'] == 'Mobile money payment initiated') {
                    Get.to(() => bPaymentPendingScreen(
                        reference: bookId,
                        amount: amount,
                        user: user,
                        merchant: widget.merchant));
                  }
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text("Pay To Book Now"),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
