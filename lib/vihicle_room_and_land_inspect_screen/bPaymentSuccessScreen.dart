import 'package:aflaosi/Screens/DashBoard.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class bPaymentSuccessScreen extends StatelessWidget {
  final String amount;
  final String transactionRef;
  final String date;
  final String userName;
  final user_model user;
  final Map<String, dynamic> merchant;

  const bPaymentSuccessScreen(
      {Key? key,
      required this.amount,
      required this.transactionRef,
      required this.date,
      required this.userName,
      required this.user,
      required this.merchant})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 100),
              const SizedBox(height: 20),
              Text(
                'Payment Successful!',
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87),
              ),
              const SizedBox(height: 20),
              Text('Thank you, $userName',
                  style: TextStyle(fontSize: 18, color: Colors.grey[700])),
              const SizedBox(height: 20),
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      infoRow('Amount Paid', 'GHS$amount'),
                      infoRow('Transaction Ref', transactionRef),
                      infoRow('Date', date),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton.icon(
                onPressed: () async{
                  call_api api_calls = call_api();

                  //go back to homepage
                  await api_calls.notify(
                    merchant['token'],
                    "NEW_INSPECTION",
                    {
                      "peerId": merchant['merchant_uid'],
                      "click_action": 'FLUTTER_NOTIFICATION_CLICK',
                    },
                    user.authorization,
                  );

                  Get.offAll(() => HomePage());
                },
                icon: Icon(Icons.home),
                label: Text('Back to Home'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextStyle(fontSize: 16, color: Colors.grey[700])),
          Text(value,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
