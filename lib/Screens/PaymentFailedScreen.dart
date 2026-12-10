import 'package:aflaosi/Screens/PaymentPendingScreen.dart';
import 'package:aflaosi/Screens/f_payment_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aflaosi/models/user_model.dart';

class PaymentFailedScreen extends StatelessWidget {
  final String? errorMessage;
  final String? transactionRef;
  final double amount;
  final user_model user;

  const PaymentFailedScreen({
    Key? key,
    this.errorMessage,
    this.transactionRef,
    required this.amount,
    required this.user,
  }) : super(key: key);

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
            width: size.width >1200 ? size.width * 0.6 : size.width,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.cancel_rounded, color: Colors.redAccent, size: 100),
                const SizedBox(height: 20),
                Text(
                  'Payment Failed!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  errorMessage ?? 'Something went wrong during your payment.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[700], fontSize: 16),
                ),
                const SizedBox(height: 10),
                if (transactionRef != null)
                  Text(
                    'Ref: $transactionRef',
                    style: TextStyle(color: Colors.grey[500], fontSize: 14),
                  ),
                const SizedBox(height: 30),
                ElevatedButton.icon(
                  onPressed: () {
                    // Go back to payment page for retry
                    Get.to(() => PaymentPendingScreen(
                          reference: transactionRef!,
                          amount: amount,
                          user: user,
                        ));
                  },
                  icon: Icon(Icons.refresh),
                  label: Text('Retry Payment Verification'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 30, vertical: 15),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () {
                    // Maybe choose another payment method
                    Get.offAll(() => {
                          PaymentMethodScreen(
                              user: user,
                              orderID: transactionRef!,
                              amount: amount)
                        });
                  },
                  icon: Icon(Icons.payment_outlined),
                  label: Text('Change Payment Method'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 25, vertical: 15),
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
}
