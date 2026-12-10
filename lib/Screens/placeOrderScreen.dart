import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

// Imports from your project
import 'package:aflaosi/Screens/DashBoard.dart';
import 'package:aflaosi/Screens/delivery_info.dart';
import 'package:aflaosi/Screens/f_payment_screen.dart';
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

class PlaceScreen extends StatefulWidget {
  final user_model user;
  final Map<String, dynamic> daliveryAddress;
  final String orderID;

  const PlaceScreen({
    super.key,
    required this.daliveryAddress,
    required this.user,
    required this.orderID,
  });

  @override
  State<PlaceScreen> createState() => _PlaceScreenState();
}

class _PlaceScreenState extends State<PlaceScreen> {
  final _formKey = GlobalKey<FormState>();
  call_api callCenter = call_api();
  int _selectedDeliveryPartner = 2; // Default to DHL (15 days)

  final List<Map<String, String>> deliveryPartners = const [
    {'name': 'FedEx', 'time': '21 days', 'code': 'FEDEX'},
    {'name': 'UPS', 'time': '23 days', 'code': 'UPS'},
    {'name': 'DHL Express', 'time': '15 days', 'code': 'DHL'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
                        backgroundColor: Colors.transparent,

        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Review Order',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Consumer<Cart>(
        builder: (context, cart, child) {
          if (cart.products.isEmpty) {
            return const Center(child: Text("No items to review"));
          }

          return SingleChildScrollView(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Delivery Address Card
                        _buildSectionHeader(Icons.location_on_outlined, "Shipping Address"),
                        const SizedBox(height: 8),
                        _buildShippingAddressCard(),

                        const SizedBox(height: 20),

                        // 2. Items List Section
                        _buildSectionHeader(Icons.shopping_bag_outlined, "Order Items (${cart.products.length})"),
                        const SizedBox(height: 8),
                        _buildProductListCard(cart),

                        const SizedBox(height: 20),

                        // 3. Delivery Partners Section
                        _buildSectionHeader(Icons.local_shipping_outlined, "Delivery Option"),
                        const SizedBox(height: 8),
                        _buildDeliveryPartnersCard(),

                        const SizedBox(height: 20),

                        // 4. Order Summary Section
                        _buildSectionHeader(Icons.receipt_long_outlined, "Payment Summary"),
                        const SizedBox(height: 8),
                        _buildOrderSummaryCard(cart),

                        const SizedBox(height: 28),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: Consumer<Cart>(
        builder: (context, cart, child) {
          if (cart.products.isEmpty) return const SizedBox.shrink();
          return _buildBottomActionBar(cart);
        },
      ),
    );
  }

  // Section Header Helper
  Widget _buildSectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.deepPurple),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  // Shipping Address Card Component
  Widget _buildShippingAddressCard() {
    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "${widget.daliveryAddress['user_name'] ?? widget.user.user_name}",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                InkWell(
                  onTap: () {
                    Get.to(() => DeliveryInfoScreen(
                          user: widget.user,
                          orderID: widget.orderID,
                        ));
                  },
                  child: const Text(
                    "CHANGE",
                    style: TextStyle(
                      color: Colors.deepPurple,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              "${widget.daliveryAddress['address'] ?? ''}, ${widget.daliveryAddress['city'] ?? ''}, ${widget.daliveryAddress['country'] ?? ''}",
              style: TextStyle(fontSize: 13, color: Colors.grey[700]),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.phone_outlined, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  "${widget.daliveryAddress['countryCode'] ?? ''} ${widget.daliveryAddress['phone'] ?? ''}",
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Product List Component
  Widget _buildProductListCard(Cart cart) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        padding: const EdgeInsets.all(12),
        itemCount: cart.products.length,
        separatorBuilder: (context, index) => const Divider(height: 20),
        itemBuilder: (context, index) {
          final item = cart.products[index];
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 80,
                  height: 80,
                  color: Colors.grey[200],
                  child: Image.memory(
                    item.produc_front_images,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.image_not_supported, color: Colors.grey),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.productName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        if (item.itemColor.isNotEmpty)
                          Text("Color: ${item.itemColor}   ",
                              style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                        if (item.itemSize.isNotEmpty)
                          Text("Size: ${item.itemSize}",
                              style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "GHS ${item.price.toStringAsFixed(2)}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Colors.deepPurple,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: Text(
                            "Qty: ${item.quantity}",
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // Delivery Partners Selector
  Widget _buildDeliveryPartnersCard() {
    return SizedBox(
      height: 75,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: deliveryPartners.length,
        itemBuilder: (context, index) {
          final partner = deliveryPartners[index];
          final bool isSelected = _selectedDeliveryPartner == index;

          return GestureDetector(
            onTap: () => setState(() => _selectedDeliveryPartner = index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 130,
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected ? Colors.deepPurple.withOpacity(0.05) : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? Colors.deepPurple : Colors.grey[300]!,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        partner['name']!,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: isSelected ? Colors.deepPurple : Colors.black87,
                        ),
                      ),
                      if (isSelected)
                        const Icon(Icons.check_circle, size: 14, color: Colors.deepPurple),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    partner['time']!,
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // Order Summary Card
  Widget _buildOrderSummaryCard(Cart cart) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildSummaryRow("Subtotal", "GHS ${cart.getSubTotal.toStringAsFixed(2)}"),
            const SizedBox(height: 10),
            _buildSummaryRow("Delivery Fee", "GHS ${cart.getDeliveryFee.toStringAsFixed(2)}"),
            const Divider(height: 24),
            _buildSummaryRow(
              "Total Amount",
              "GHS ${cart.getTotal.toStringAsFixed(2)}",
              isTotal: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 15 : 13,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            color: isTotal ? Colors.black : Colors.grey[700],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 17 : 13,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
            color: isTotal ? Colors.deepPurple : Colors.black87,
          ),
        ),
      ],
    );
  }

  // Sticky Bottom Navigation Bar
  Widget _buildBottomActionBar(Cart cart) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          )
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total to pay', style: TextStyle(fontSize: 11, color: Colors.grey)),
                  Text(
                    'GHS ${cart.getTotal.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 200,
              child: CartButtonAnn(
                title: 'PAY NOW',
                press: () async {
                  _processOrderAndNavigate(cart);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Handler for placing order
  Future<void> _processOrderAndNavigate(Cart cart) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return LoadingView();
      },
    );

    try {
      Map<String, dynamic> response = await callCenter.addOrder(
        widget.orderID,
        widget.user.user_uid,
        cart.products,
        widget.user.authorization,
      );

      if (mounted) Navigator.of(context, rootNavigator: true).pop(); // Close loader

      Get.to(() => PaymentMethodScreen(
            user: widget.user,
            orderID: widget.orderID,
            amount: cart.getTotal,
          ));
    } catch (e) {
      if (mounted) Navigator.of(context, rootNavigator: true).pop();
      customSnackBar("Order Error", "Failed to place order. Please try again.", Palette.error);
    }
  }
}