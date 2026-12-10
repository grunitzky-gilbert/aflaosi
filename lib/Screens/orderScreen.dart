import 'dart:async';
import 'dart:convert';
import 'package:aflaosi/Screens/ReviewScreen.dart';
import 'package:aflaosi/Screens/f_payment_screen.dart';
import 'package:aflaosi/Widgets/cartAnnes.dart';
import 'package:aflaosi/Widgets/custom_button.dart';
import 'package:aflaosi/Widgets/custom_snackbar.dart';
import 'package:aflaosi/Widgets/loading_view.dart';
import 'package:aflaosi/Widgets/order_process.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:aflaosi/theme/palette.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

class OrderListScreen extends StatefulWidget {
  final user_model user;
  const OrderListScreen({
    super.key,
    required this.user,
  });

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> {
  List<Map<String, dynamic>> orderStream = [];
  call_api callCenter = call_api();
  bool _isLoading = true;
  Map<String, dynamic> delivery_address = {};

  @override
  void initState() {
    super.initState();
    loadAllData();
  }

  Future<void> loadAllData() async {
    setState(() => _isLoading = true);
    try {
      await _loadUserOrders();
    } catch (e) {
      debugPrint("Error loading data: $e");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _loadUserOrders() async {
    Map<String, dynamic> value = await callCenter.getOrderX(
        widget.user.user_uid, widget.user.authorization);
    if (value['message'] == 'Orders retrieved successfully') {
      List<Map<String, dynamic>> fetchedOrders =
          value['data'].cast<Map<String, dynamic>>();
      setState(() {
        orderStream = fetchedOrders;
      });
      for (var element in fetchedOrders) {
        getOrderDeliveryUserxx(element["reference"]);
      }
    } else {
      customSnackBar(
          "Error", value['message'] ?? "Failed to fetch orders", Palette.error);
    }
  }

  Future<void> getOrderDeliveryUserxx(String orderID) async {
    Map<String, dynamic> value = await callCenter.getOrderDeliveryAddress(
        orderID, widget.user.authorization);
    if (value['message'] == "Retrieved") {
      if (value['data'].isEmpty) {
        getOrderDeliveryUserOO();
      } else {
        if (mounted) {
          setState(() {
            delivery_address = value['data'][0];
          });
        }
      }
    }
  }

  Future<void> getOrderDeliveryUserOO() async {
    Map<String, dynamic> value = await callCenter.getDefaultOrderDeliveryUser(
        widget.user.user_uid, widget.user.authorization);

    if (value['message'] == "Retrieved!" && value['data'].isNotEmpty) {
      if (mounted) {
        setState(() {
          delivery_address = value['data'][0];
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
                        backgroundColor: Colors.transparent,

        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'MY ORDERS',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 2,
      ),
      body: SafeArea(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 700),
            padding: EdgeInsets.symmetric(
              horizontal: kIsWeb ? 24.0 : 12.0,
              vertical: 12.0,
            ),
            child: _isLoading
                ? const LoadingView()
                : orderStream.isEmpty
                    ? _buildEmptyOrdersView()
                    : ListView.builder(
                        itemCount: orderStream.length,
                        itemBuilder: (context, index) {
                          final order = orderStream[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 16.0),
                            child: Card(
                              elevation: 3,
                              shadowColor: Colors.black12,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: OrderItem(
                                  itemIndex: index + 1,
                                  orderId: order['reference'] ?? '',
                                  status: order['status'] ?? 'pending',
                                  products_ordered: order['items'] ?? [],
                                  merchant_uid: order['merchant_uid'] ?? '',
                                  userId: order['user_id'] ?? '',
                                  subTotal: double.tryParse(
                                          order['subTotal'].toString()) ??
                                      0.0,
                                  deliveryFee: (double.tryParse(
                                              order['subTotal'].toString()) ??
                                          0.0) *
                                      0.10,
                                  Total: order['subTotal'] +
                                      (order['subTotal'] * 0.10),
                                  paymentStatus:
                                      order['payment_status'] ?? 'pending',
                                  delivery_address: delivery_address,
                                  user: widget.user,
                                  parent_total_amount: double.tryParse(
                                          order['parent_total_amount']
                                              .toString()) ??
                                      0.0,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyOrdersView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_bag_outlined,
              size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            "No Orders Yet",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "When you place an order, it will appear here.",
            style: TextStyle(color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }
}

class OrderItem extends StatelessWidget {
  final String orderId;
  final String status;
  final String merchant_uid;
  final String userId;
  final List<dynamic> products_ordered;
  final double subTotal;
  final double Total;
  final double deliveryFee;
  final String paymentStatus;
  final Map<String, dynamic> delivery_address;
  final user_model user;
  final double parent_total_amount;
  final int itemIndex;

  const OrderItem({
    super.key,
    required this.itemIndex,
    required this.delivery_address,
    required this.orderId,
    required this.status,
    required this.products_ordered,
    required this.merchant_uid,
    required this.userId,
    required this.subTotal,
    required this.deliveryFee,
    required this.Total,
    required this.paymentStatus,
    required this.user,
    required this.parent_total_amount,
  });

  String _generateUniqueCode() {
    return const Uuid().v4().toString().substring(0, 5);
  }

  Future<void> _launchWhatsApp(BuildContext context) async {
    final Uri whatsappUri = Uri.parse(
      'https://wa.me/233546343566?text=Hello%20Aflaosi%20refund%20Support,%20I%20need%20some%20help%20with%20Order%20%23$orderId',
    );

    try {
      if (await canLaunchUrl(whatsappUri)) {
        await launchUrl(
          whatsappUri,
          mode: LaunchMode.externalApplication,
        );
      } else {
        throw 'Could not launch WhatsApp';
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Unable to open WhatsApp. Please ensure the app is installed.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildStatusBadge(String statusText) {
    Color badgeColor;
    Color textColor;
    String formattedText = statusText.toUpperCase();

    switch (statusText.toLowerCase()) {
      case 'delivered':
      case 'accepted':
        badgeColor = Colors.green.shade50;
        textColor = Colors.green.shade800;
        break;
      case 'cancelled':
        badgeColor = Colors.red.shade50;
        textColor = Colors.red.shade800;
        break;
      case 'delivering':
        badgeColor = Colors.blue.shade50;
        textColor = Colors.blue.shade800;
        break;
      default:
        badgeColor = Colors.orange.shade50;
        textColor = Colors.orange.shade800;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        formattedText,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String addressUser = delivery_address['user_name'] ?? 'N/A';
    final String addressStreet = delivery_address['address'] ?? '';
    final String addressCity = delivery_address['city'] ?? '';
    final String addressCountry = delivery_address['country'] ?? '';
    final String addressPhone = delivery_address['phone'] ?? '';
    final String fullAddress = [
      addressStreet,
      addressCity,
      addressCountry,
      addressPhone
    ].where((s) => s.isNotEmpty).join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Card Header Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.deepPurple.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '#$itemIndex',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.deepPurple,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Order Ref',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    Text(
                      orderId,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            _buildStatusBadge(status),
          ],
        ),

        const SizedBox(height: 16),

        // Order Progress Stepper
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
          ),
          child: OrderProgress(
            orderStatus: OrderProcessStatus.done,
            processingStatus: status == "pending"
                ? OrderProcessStatus.processing
                : status == "Cancelled"
                    ? OrderProcessStatus.canceled
                    : OrderProcessStatus.done,
            packedStatus: status == "pending"
                ? OrderProcessStatus.notDoneYeat
                : status == "Cancelled"
                    ? OrderProcessStatus.canceled
                    : status == "accepted"
                        ? OrderProcessStatus.processing
                        : OrderProcessStatus.done,
            shippedStatus: status == "pending"
                ? OrderProcessStatus.notDoneYeat
                : status == "Cancelled"
                    ? OrderProcessStatus.canceled
                    : status == "accepted"
                        ? OrderProcessStatus.notDoneYeat
                        : status == "delivering"
                            ? OrderProcessStatus.processing
                            : OrderProcessStatus.done,
            deliveredStatus: status == "pending"
                ? OrderProcessStatus.notDoneYeat
                : status == "Cancelled"
                    ? OrderProcessStatus.canceled
                    : status == "accepted"
                        ? OrderProcessStatus.notDoneYeat
                        : status == "delivering"
                            ? OrderProcessStatus.processing
                            : OrderProcessStatus.done,
            isCanceled: status == "Cancelled" || status == "cancelled",
          ),
        ),

        const SizedBox(height: 16),

        // Products Section Title
        const Text(
          'Products Ordered',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
          ),
        ),
        const SizedBox(height: 8),

        // Product Items List
        ...products_ordered.map((e) {
          double qty = double.tryParse(e['product_quantity'].toString()) ?? 1.0;
          double unitPrice =
              double.tryParse(e['product_price'].toString()) ?? 0.0;
          double pPrice = unitPrice * qty;

          Uint8List? imageBytes;
          try {
            if (e['produc_front_images'] != null) {
              imageBytes = base64Decode(e['produc_front_images']);
            }
          } catch (_) {}

          return Container(
            margin: const EdgeInsets.only(bottom: 8.0),
            padding: const EdgeInsets.all(10.0),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: 60,
                    height: 60,
                    color: Colors.grey.shade200,
                    child: imageBytes != null
                        ? Image.memory(
                            imageBytes,
                            fit: BoxFit.cover,
                          )
                        : const Icon(Icons.image, color: Colors.grey),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        e['product_name'] ?? 'Product',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        children: [
                          if (e['color'] != null &&
                              e['color'].toString().isNotEmpty)
                            Text(
                              'Color: ${e['color']}',
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey.shade700),
                            ),
                          if (e['size'] != null &&
                              e['size'].toString().isNotEmpty)
                            Text(
                              'Size: ${e['size']}',
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey.shade700),
                            ),
                          Text(
                            'Qty: ${e['product_quantity']}',
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey.shade700),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Text(
                  'GHS ${pPrice.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                ),
              ],
            ),
          );
        }),

        const SizedBox(height: 12),

        // Delivery Address Card
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.purple.shade50.withOpacity(0.4),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.deepPurple.shade100),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.location_on, color: Colors.deepPurple, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      addressUser,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      fullAddress.isEmpty
                          ? 'No address details provided'
                          : fullAddress,
                      style:
                          TextStyle(fontSize: 12, color: Colors.grey.shade700),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Order Financial Breakdown Card
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Subtotal',
                      style:
                          TextStyle(fontSize: 13, color: Colors.grey.shade700)),
                  Text(
                    'GHS ${subTotal.toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Delivery Fee (10%)',
                      style:
                          TextStyle(fontSize: 13, color: Colors.grey.shade700)),
                  Text(
                    'GHS ${deliveryFee.toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const Divider(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Amount',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'GHS ${Total.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Payment Status',
                      style:
                          TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: paymentStatus.toLowerCase() == 'paid' ||
                              paymentStatus.toLowerCase() == 'success'
                          ? Colors.green.shade100
                          : Colors.amber.shade100,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      paymentStatus.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: paymentStatus.toLowerCase() == 'paid' ||
                                paymentStatus.toLowerCase() == 'success'
                            ? Colors.green.shade800
                            : Colors.amber.shade900,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Contextual Action Buttons
        if (paymentStatus == "failed" || paymentStatus == "pending") ...[
          CartButtonAnn(
            title: 'RETRY PAYMENT',
            press: () async {
              final String newId = _generateUniqueCode();
              call_api call = call_api();
              Map<String, dynamic> response =
                  await call.updateID(orderId, newId, user.authorization);
              if (response['message'] ==
                  'Reference and recipient_Id updated successfully') {
                Get.to(() => PaymentMethodScreen(
                      user: user,
                      orderID: newId,
                      amount: parent_total_amount,
                    ));
              } else {
                customSnackBar(
                  "Update Error",
                  response['message'] ?? "Could not retry payment",
                  Palette.error,
                );
              }
            },
          ),
        ],

        if (status == "delivered") ...[
          CartButtonAnn(
            title: 'WRITE A REVIEW',
            press: () {
              Get.to(() => ReviewScreen(
                    merchantId: merchant_uid,
                    customerId: userId,
                    orderID: orderId,
                    totalAmount: Total,
                    user: user,
                  ));
            },
          ),
        ],

        if (status == "cancelled" || status == "Cancelled") ...[
          CartButtonAnn(
            title: 'REQUEST REFUND VIA WHATSAPP',
            press: () async {
              _launchWhatsApp(context);
            },
          ),
        ],
      ],
    );
  }
}
