import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

// Imports from your project
import 'package:aflaosi/Screens/DashBoard.dart';
import 'package:aflaosi/Screens/delivery_info.dart';
import 'package:aflaosi/Screens/placeOrderScreen.dart';
import 'package:aflaosi/Widgets/cartAnnes.dart';
import 'package:aflaosi/Widgets/custom_snackbar.dart';
import 'package:aflaosi/Widgets/loading_view.dart';
import 'package:aflaosi/authentication/register.dart';
import 'package:aflaosi/models/cartItem_model.dart';
import 'package:aflaosi/models/user_merchart.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:aflaosi/services/addToCart.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:aflaosi/theme/palette.dart';

class CheckoutScreen extends StatefulWidget {
  static const String routeName = '/CheckoutScreen';
  static Route route() {
    return MaterialPageRoute(
      settings: const RouteSettings(name: routeName),
      builder: (_) => CheckoutScreen(),
    );
  }

  final user_model? userX;
  const CheckoutScreen({super.key, this.userX});

  @override
  _CheckoutScreenState createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  user_model? userX;
  bool _isLoading = true;
  Map<String, dynamic> delivery_address = {};
  call_api callCenter = call_api();

  @override
  void initState() {
    super.initState();
    userX = widget.userX;
    loadAllData();
  }

  Future<void> loadAllData() async {
    if (userX == null) {
      setState(() => _isLoading = false);
      return;
    }
    setState(() => _isLoading = true);
    try {
      await Future.wait<void>([
        getOrderDeliveryUserxx(userX!.user_uid),
        getUserCart(userX!.user_uid),
      ]);
    } catch (e) {
      debugPrint("Error loading checkout data: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _generateUniqueCode() {
    return const Uuid().v4().toString().substring(0, 5);
  }

  Future<void> getUserCart(String userId) async {
    final cartxx = Provider.of<Cart>(context, listen: false);
    Map<String, dynamic> value = await callCenter.getCart(userId);
    if (value['message'] == "Data retrieved" && value['data'] != null) {
      for (var element in value['data']) {
        cartxx.setProduct(cartItem_model.fromMap(element));
      }
    }
  }

  Future<void> getOrderDeliveryUserxx(String userId) async {
    Map<String, dynamic> value = await callCenter.getDefaultOrderDeliveryUser(
        userId, userX!.authorization);
    if (value['message'] == "Retrieved!" &&
        value['data'] != null &&
        value['data'].isNotEmpty) {
      if (mounted) {
        setState(() {
          delivery_address = value['data'][0];
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
                        backgroundColor: Colors.transparent,

        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: Colors.black, size: 20),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Shopping Cart',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: _isLoading
          ? const LoadingView()
          : Consumer<Cart>(
              builder: (context, cart, child) {
                if (cart.products.isEmpty) {
                  return _buildEmptyCartView();
                }

                return SingleChildScrollView(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 800),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16.0, vertical: 12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 1. Delivery Address Quick View
                            if (delivery_address.isNotEmpty)
                              _buildDeliveryAddressCard(),

                            // 2. Cart Items List Title
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 8.0),
                              child: Text(
                                'Items (${cart.products.length})',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                            ),

                            // 3. Cart Items List
                            ListView.separated(
                              physics: const NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              itemCount: cart.products.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final item = cart.products[index];
                                return _buildCartItemCard(item, cart);
                              },
                            ),

                            const SizedBox(height: 20),

                            // 4. Order Summary Section
                            _buildOrderSummaryCard(cart),

                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar: Consumer<Cart>(
        builder: (context, cart, child) {
          if (_isLoading || cart.products.isEmpty)
            return const SizedBox.shrink();
          return _buildCheckoutBottomBar(cart);
        },
      ),
    );
  }

  // Delivery Target Card
  Widget _buildDeliveryAddressCard() {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.deepPurple.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.location_on,
                  color: Colors.deepPurple, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Deliver to",
                    style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                        fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "${delivery_address['address'] ?? delivery_address['city'] ?? 'Default Address'}",
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () {
                if (userX != null) {
                  Get.to(() => DeliveryInfoScreen(
                      user: userX!, orderID: _generateUniqueCode()));
                }
              },
              child: const Text("Change",
                  style: TextStyle(
                      color: Colors.deepPurple, fontWeight: FontWeight.bold)),
            )
          ],
        ),
      ),
    );
  }

  // Individual Product Card
  Widget _buildCartItemCard(cartItem_model item, Cart cart) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Container(
                height: 90,
                width: 90,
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

            // Product Details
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
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (item.itemColor.isNotEmpty)
                        Text('Color: ${item.itemColor}   ',
                            style: const TextStyle(
                                fontSize: 11, color: Colors.grey)),
                      if (item.itemSize.isNotEmpty)
                        Text('Size: ${item.itemSize}',
                            style: const TextStyle(
                                fontSize: 11, color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'GHS ${item.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Colors.deepPurple,
                    ),
                  ),
                ],
              ),
            ),

            // Quantity Controls
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[300]!, width: 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      InkWell(
                        onTap: () => cart.decrementQuantity(item.product_code),
                        child: const Padding(
                          padding: EdgeInsets.all(4.0),
                          child: Icon(Icons.remove,
                              size: 16, color: Colors.deepPurple),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Text(
                          '${item.quantity}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                      InkWell(
                        onTap: () => cart.incrementQuantity(item.product_code),
                        child: const Padding(
                          padding: EdgeInsets.all(4.0),
                          child: Icon(Icons.add,
                              size: 16, color: Colors.deepPurple),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Summary Card Widget
  Widget _buildOrderSummaryCard(Cart cart) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Order Summary',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87),
            ),
            const Divider(height: 20),
            _buildPriceRow(
                'Subtotal', 'GHS ${cart.getSubTotal.toStringAsFixed(2)}'),
            const SizedBox(height: 10),
            _buildPriceRow('Delivery Fee',
                'GHS ${cart.getDeliveryFee.toStringAsFixed(2)}'),
            const Divider(height: 24),
            _buildPriceRow(
              'Total',
              'GHS ${cart.getTotal.toStringAsFixed(2)}',
              isTotal: true,
            ),
          ],
        ),
      ),
    );
  }

  // Price Row Helper
  Widget _buildPriceRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 16 : 13,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            color: isTotal ? Colors.black : Colors.grey[700],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 18 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
            color: isTotal ? Colors.deepPurple : Colors.black87,
          ),
        ),
      ],
    );
  }

  // Persistent Bottom Action Bar
  Widget _buildCheckoutBottomBar(Cart cart) {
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
                  const Text('Total Amount',
                      style: TextStyle(fontSize: 11, color: Colors.grey)),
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
              width: 180,
              child: CartButtonAnn(
                title: 'PROCEED',
                press: () {
                  String orderId = _generateUniqueCode();
                  if (userX != null) {
                    if (delivery_address.isEmpty) {
                      Get.to(() => DeliveryInfoScreen(
                            user: userX!,
                            orderID: orderId,
                          ));
                    } else {
                      Get.to(() => PlaceScreen(
                            daliveryAddress: delivery_address,
                            user: userX!,
                            orderID: orderId,
                          ));
                    }
                  } else {
                    customSnackBar(
                      'Login Required',
                      'Please login or register to complete your order',
                      Palette.error,
                    );
                    Get.to(() => const RegisterScreen());
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Empty Cart UI State
  Widget _buildEmptyCartView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          const Text(
            'Your cart is empty',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black54),
          ),
          const SizedBox(height: 8),
          const Text(
            'Looks like you haven\'t added anything yet.',
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Get.offAll(() => HomePage()),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Start Shopping',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
