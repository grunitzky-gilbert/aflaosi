import 'dart:convert';

import 'package:aflaosi/Screens/DashBoard.dart';
import 'package:aflaosi/Screens/delivery_info.dart';
import 'package:aflaosi/Screens/f_payment_screen.dart';
import 'package:aflaosi/Screens/orderScreen.dart';
import 'package:aflaosi/Widgets/cartAnnes.dart';
import 'package:aflaosi/Widgets/custom_button.dart';
import 'package:aflaosi/Widgets/custom_snackbar.dart';
import 'package:aflaosi/Widgets/loading_view.dart';
import 'package:aflaosi/models/cartItem_model.dart';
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

class ReviewAuctionScreen extends StatefulWidget {
  final user_model user;
  final Map<String, dynamic> daliveryAddress;
  final String orderID;
  final List<Map<String,dynamic>>  product;
  final double bid;
  final double deliveryFee;
  const ReviewAuctionScreen(
      {super.key,
      required this.daliveryAddress,
      required this.user,
      required this.orderID,
      required this.product,
      required this.bid,
      required this.deliveryFee});

  @override
  ReviewAuctionScreenState createState() => ReviewAuctionScreenState(
      daliveryAddress: daliveryAddress,
      user: user,
      orderID: orderID,
      product: this.product,
      bid: bid,
      deliveryFee: deliveryFee);
}

class ReviewAuctionScreenState extends State<ReviewAuctionScreen> {
  final user_model user;
  final Map<String, dynamic> daliveryAddress;
  final String orderID;
  final List<Map<String,dynamic>> product;
  final double bid;
  final double deliveryFee;
  ReviewAuctionScreenState(
      {required this.daliveryAddress,
      required this.user,
      required this.orderID,
      required this.product,
      required this.bid,
      required this.deliveryFee});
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

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
                backgroundColor: const Color(0xFFF8F9FA),

      appBar: AppBar(
                        backgroundColor: Colors.transparent,

        title: const Text(
          'REVIEW ORDER',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
        ),
              iconTheme: const IconThemeData(
        color:Colors.black
      ),
        centerTitle: true,
        elevation: 4,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(2.0)),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(
              left: kIsWeb ? size.width * 0.1 : 0,
              right:kIsWeb ? size.width * 0.1 : 0,
             ),
          child: Center(
            child: SizedBox(
              width: size.width >1200 ? size.width * 0.6 : size.width,
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Shipping Address Section
                    const Text('Products',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    const Divider(
                      color: Colors.deepPurple, // Line color
                      thickness: 1.0, // Line thickness
                      height: 20,
                    ),
                    ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: product.length,
                      itemBuilder: (context, index) {
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8.0),
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          clipBehavior: Clip.hardEdge,
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    width: 90,
                                    height: 90,
                                    color: Colors.grey[200],
                                    child: Image.memory(
                                     base64Decode(product[index]['produc_front_images']) ,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 12.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          product[index]['productName'],
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 13,
                                              color: Colors.black),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          "Qty: ${product[index]['quantity']}",
                                          style: TextStyle(
                                              fontWeight: FontWeight.w500,
                                              fontSize: 12,
                                              color: Colors.grey[700]),
                                        ),
                                        Text(
                                          "Color: ${product[index]['itemColor']}",
                                          style: TextStyle(
                                              fontWeight: FontWeight.w500,
                                              fontSize: 12,
                                              color: Colors.grey[700]),
                                        ),
                                        Text(
                                          "Size: ${product[index]['itemSize']}",
                                          style: TextStyle(
                                              fontWeight: FontWeight.w500,
                                              fontSize: 12,
                                              color: Colors.grey[700]),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          "GHS${product[index]['price']}.toStringAsFixed(2)",
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                              color: Colors.deepPurple),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                    const Divider(
                      color: Colors.deepPurple, // Line color
                      thickness: 1.0, // Line thickness
                      height: 20,
                    ),
                    const Text('Shipping address',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    const Divider(
                      color: Colors.deepPurple, // Line color
                      thickness: 1.0, // Line thickness
                      height: 20,
                    ),
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          children: [
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text("${daliveryAddress['user_name']}"),
                              subtitle: Text(
                                  "${daliveryAddress['address']}, ${daliveryAddress['city']}, ${daliveryAddress['country']}, ${daliveryAddress['countryCode']}-${daliveryAddress['phone']}"),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Payment Cards Footer
                    const Divider(
                      color: Colors.deepPurple, // Line color
                      thickness: 1.0, // Line thickness
                      height: 20,
                    ),
                    const Text('Delivery Partners',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    const Divider(
                      color: Colors.deepPurple, // Line color
                      thickness: 1.0, // Line thickness
                      height: 20,
                    ),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          Card(
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 12),
                              child: Column(
                                children: const [
                                  Text('FedEx',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14)),
                                  SizedBox(height: 4),
                                  Text('21 days',
                                      style: TextStyle(
                                          fontSize: 12, color: Colors.grey))
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Card(
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 12),
                              child: Column(
                                children: const [
                                  Text('UPS',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14)),
                                  SizedBox(height: 4),
                                  Text('23 days',
                                      style: TextStyle(
                                          fontSize: 12, color: Colors.grey))
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Card(
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 12),
                              child: Column(
                                children: const [
                                  Text('DHL',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14)),
                                  SizedBox(height: 4),
                                  Text('15 days',
                                      style: TextStyle(
                                          fontSize: 12, color: Colors.grey))
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(
                      color: Colors.deepPurple, // Line color
                      thickness: 1.0, // Line thickness
                      height: 20,
                    ),
                    const Text('Order Summary',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      clipBehavior: Clip.hardEdge,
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
                                child: Text(
                                  'GHS0.0',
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
                                  'GHS${bid}',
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
                                  'GHS${bid}',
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
                    const SizedBox(height: 16),
                    CartButtonAnn(
                        title: 'PAY AND PLACE ORDER',
                        press: () async {
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                content: SizedBox(
                                  width: 100,
                                  height: 100,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: const [
                                      LoadingView(),
                                      SizedBox(height: 20),
                                      Text("Placing Order..."),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                          //cart

                          // customSnackBar( "Order", "Order is placed", Palette.success);
                          Navigator.of(context).pop(); // Close loader

                          Get.offAll(() => PaymentMethodScreen(
                                user: user,
                                orderID: orderID,
                                amount: bid ,
                              ));
                        }),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
