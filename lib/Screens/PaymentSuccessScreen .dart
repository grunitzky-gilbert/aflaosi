import 'package:aflaosi/Screens/DashBoard.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
//import 'package:firebase_analytics/firebase_analytics.dart';

class PaymentSuccessScreen extends StatelessWidget {
  final String amount;
  final String transactionRef;
  final String date;
  final String userName;
  final user_model user;

  const PaymentSuccessScreen(
      {Key? key,
      required this.amount,
      required this.transactionRef,
      required this.date,
      required this.userName,
      required this.user})
      : super(key: key);

/*Future<void> trackPurchase({
  required String transactionId,
  required double totalAmount,
  required String currency, // e.g., 'GHS', 'USD'
}) async {
  final FirebaseAnalytics analytics = FirebaseAnalytics.instance;

  await analytics.logPurchase(
    transactionId: transactionId,
    value: totalAmount,
    currency: currency,
  );

  print('Purchase event tracked successfully: $transactionId');
}

*/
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
            width: size.width > 1200 ? size.width * 0.5 : size.width,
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
                  onPressed: () async {
                    /*await trackPurchase(
                      transactionId: transactionRef,
                      totalAmount: double.tryParse(amount) ?? 0.0,
                      currency: 'GHS',
                    );*/
                    //go back to homepage
                    Get.offAll(() => HomePage());
                  },
                  icon: Icon(Icons.home),
                  label: Text('Back to Home'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 30, vertical: 15),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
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
