import 'dart:convert';

import 'package:aflaosi/Screens/f_payment_screen.dart';
import 'package:aflaosi/Screens/orderScreen.dart';
import 'package:aflaosi/Widgets/cartAnnes.dart';
import 'package:aflaosi/Widgets/custom_button.dart';
import 'package:aflaosi/Widgets/custom_snackbar.dart';
import 'package:aflaosi/Widgets/loading_view.dart';
import 'package:aflaosi/models/order_product_model.dart';
import 'package:aflaosi/models/product_performance_model.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:aflaosi/services/addToCart.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:aflaosi/theme/palette.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class FinalBookingScreen extends StatefulWidget {
  final user_model user;
  const FinalBookingScreen({super.key, required this.user});

  @override
  FinalBookingScreenState createState() => FinalBookingScreenState(user: user);
}

class FinalBookingScreenState extends State<FinalBookingScreen> {
  final user_model user;
  FinalBookingScreenState({required this.user});
  final _formKey = GlobalKey<FormState>();

  List<String> stripePaymentMethods = [
    // Credit/Debit Cards
    'Visa',
    'Mastercard',
    'American Express',
    'Discover',
    'Diners Club',
    'JCB',
    'UnionPay',
    'Cartes Bancaires',

    // Digital Wallets
    'Apple Pay',
    'Google Pay',
    'Microsoft Pay',
    'Click to Pay',
    'Alipay',
    'WeChat Pay',
    'GrabPay',
    'PayPal',

    // Bank Redirects & Direct Debit
    'SEPA Direct Debit',
    'ACH Debit',
    'iDEAL',
    'Bancontact',
    'EPS',
    'Giropay',
    'Przelewy24',
    'Sofort',
    'FPX',
    'BECS Direct Debit',

    // Buy Now, Pay Later
    'Klarna',
    'Afterpay',
    'Clearpay',
    'Affirm',

    // Bank Transfers & Vouchers
    'PIX',
    'Boleto',
    'Multibanco',
    'OXXO',
    'Konbini',

    // Local Payment Methods
    'PromptPay',
    'PayNow',
    'BLIK',
    'Swish',
    'Twint',
    'Vipps',
    'Alipay+ Partners',

    // Cryptocurrencies
    'USDC',
    'Bitcoin',
    'Ethereum',

    // Other Methods
    'Cash App Pay',
    'Revolut Pay',
    'Trustly',
    //MOBILE MONEY
    'MTN MOMO',
    'AIRTEL CASH',
    'TELECEL CASH',
    'M-PESA',
  ];
  final String _selectedCountry = "Ghana";
  final String _selectPayment = "Visa";
  Map<String, List<order_product_model>> cartItemsByStore = {};
  List<product_performance_model>? product_performance_model_a = [];
  call_api callCenter = call_api();

  List<String> merchantUid = [];
  Map<String, double> totalPriceByStore = {};
  //generate unique code for each product
  String _generateUniqueCode() {
    return const Uuid().v4().toString().substring(0, 5);
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
                backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
                        backgroundColor: Colors.transparent,

        title: const Text(
          'REVIEW ORDER',
          style: TextStyle(color: Colors.black),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
        centerTitle: true,
        elevation: 4,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(12.0)),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(
              left: kIsWeb ? size.width * 0.1 : 0.1,
              right: kIsWeb ? size.width * 0.1 : 0.1),
          child: Consumer<Cart>(builder: (context, cart, child) {
            return SizedBox(
              width: size.width > 1200 ? size.width * 0.5 : size.width,
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Shipping Address Section
                    const Text('PRODUCTS',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const Divider(
                      color: Colors.deepPurple, // Line color
                      thickness: 1.0, // Line thickness
                      height: 20,
                    ),
                    Consumer<Cart>(builder: (context, carte, child) {
                      return ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: carte.products.length,
                        itemBuilder: (context, index) {
                          return Card(
                            margin: const EdgeInsets.symmetric(
                                vertical: 10, horizontal: 12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            elevation: 3,
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  Container(
                                    height: 120,
                                    width: 120,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      color: Colors.grey[100],
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.memory(
                                        carte.products[index]
                                            .produc_front_images,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          carte.products[index].productName,
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 16,
                                              color: Colors.black87),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          "QTY ${carte.products[index].quantity}",
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14,
                                              color: Colors.black54),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          "GHS${carte.products[index].price * carte.products[index].quantity}",
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 16,
                                              color: Colors.deepPurple),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    }),

                    const Divider(
                      color: Colors.deepPurple, // Line color
                      thickness: 1.0, // Line thickness
                      height: 20,
                    ),
                    const Text('Order Summary',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    Container(
                      margin: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.deepPurple.withOpacity(0.5),
                              spreadRadius: 2,
                              blurRadius: 5)
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Container(
                                margin: const EdgeInsets.only(left: 30),
                                child: const Text(
                                  'DELIVERY FEE',
                                  style: TextStyle(
                                      color: Colors.black, fontSize: 14),
                                ),
                              ),
                              Container(
                                margin: const EdgeInsets.only(right: 30),
                                child: const Text(
                                  'GHS${0}',
                                  style: TextStyle(
                                      color: Colors.black, fontSize: 14),
                                ),
                              ),
                            ],
                          ),
                          const Divider(
                            color: Colors.deepPurple, // Line color
                            thickness: 1.0, // Line thickness
                            height: 20, // Space above/below the line
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Container(
                                margin: const EdgeInsets.only(left: 30),
                                child: const Text(
                                  'SUB TOTAL',
                                  style: TextStyle(
                                      color: Colors.black, fontSize: 14),
                                ),
                              ),
                              Container(
                                margin: const EdgeInsets.only(right: 30),
                                child: Text(
                                  'GHS${cart.getSubTotal}',
                                  style: const TextStyle(
                                      color: Colors.black, fontSize: 14),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            "Note!! Please collect item from store for pickup after successful payment. No delivery fee applied.",
                            style: TextStyle(color: Colors.black, fontSize: 14),
                          ),
                          const Divider(
                            color: Colors.deepPurple, // Line color
                            thickness: 1.0, // Line thickness
                            height: 20, // Space above/below the line
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Container(
                                margin: const EdgeInsets.only(left: 30),
                                child: const Text(
                                  "TOTAL",
                                  style: TextStyle(
                                      color: Colors.black, fontSize: 14),
                                ),
                              ),
                              Container(
                                margin: const EdgeInsets.only(right: 30),
                                child: Text(
                                  'GHS${cart.getSubTotal}',
                                  style: const TextStyle(
                                      color: Colors.black, fontSize: 14),
                                ),
                              ),
                            ],
                          ),
                          const Divider(
                            color: Colors.deepPurple, // Line color
                            thickness: 1.0, // Line thickness
                            height: 20, // Space above/below the line
                          ),
                        ],
                      ),
                    ),
                    // CustomButton(text: "view order",onTap: (){Get.to(()=>OrderListScreen(user: user,));},),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: CartButtonAnn(
                          title: 'SUBMIT ORDER',
                          press: () {
                            //cart
                            var orderID = _generateUniqueCode();
                            call_api callCenter = call_api();

                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (BuildContext context) {
                                return AlertDialog(
                                  content: SizedBox(
                                    width: 100,
                                    height: 100,
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: const [
                                        LoadingView(),
                                        SizedBox(height: 20),
                                        Text("Loading..."),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            );
                            callCenter.addOrder(orderID, user.user_uid,
                                cart.products, user.authorization);
                            // customSnackBar( "Order", "Order is placed", Palette.success);
                            Navigator.of(context).pop(); // Close loader

                            Get.offAll(() => PaymentMethodScreen(
                                  user: user,
                                  orderID: orderID,
                                  amount: cart.getTotal,
                                ));
                          }),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
