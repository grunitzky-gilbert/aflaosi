import 'package:badges/badges.dart';
import 'package:badges/badges.dart' as thBadge;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:aflaosi/Screens/checkoutScreen.dart';
import 'package:aflaosi/Screens/descriptionScreen.dart';
import 'package:aflaosi/Widgets/StatisticsBar_widget.dart';
import 'package:aflaosi/Widgets/cartAnnes.dart';
import 'package:aflaosi/Widgets/custom_snackbar.dart';
import 'package:aflaosi/Widgets/imageAnne.dart';
import 'package:aflaosi/Widgets/loading_view.dart';
import 'package:aflaosi/authentication/register.dart';
import 'package:aflaosi/chat/chat_screen.dart';
import 'package:aflaosi/constants/categories.dart';
import 'package:aflaosi/models/arts_model.dart';
import 'package:aflaosi/models/beauty_model.dart';
import 'package:aflaosi/models/car_model.dart';
import 'package:aflaosi/models/cartItem_model.dart';
import 'package:aflaosi/models/electronics_model.dart';
import 'package:aflaosi/models/food_model.dart';
import 'package:aflaosi/models/home_and_garden_model.dart';
import 'package:aflaosi/models/land_model.dart';
import 'package:aflaosi/models/musical_instrument_model.dart';
import 'package:aflaosi/models/outdoor_model.dart';
import 'package:aflaosi/models/phone_and_tablet_model.dart';
import 'package:aflaosi/models/product_model.dart';
import 'package:aflaosi/models/room_model.dart';
import 'package:aflaosi/models/user_merchart.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:aflaosi/services/addToCart.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:aflaosi/theme/palette.dart';
import 'package:aflaosi/utils/debouncer.dart';
import 'package:aflaosi/vihicle_room_and_land_inspect_screen/book_appointment_screen.dart';

class storesHomePage extends StatefulWidget {
  final user_model? user;
  final merchant_model storeModel;

  const storesHomePage({super.key, required this.storeModel, this.user});

  @override
  State<storesHomePage> createState() => _storesHomePageState();
}

class _storesHomePageState extends State<storesHomePage> {
  int counter_size = 0;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _minPriceController = TextEditingController();
  final TextEditingController _maxPriceController = TextEditingController();
  TextEditingController searchBarTec = TextEditingController();

  List<Map<String, dynamic>> product_2 = [];
  call_api callCenter = call_api();
  Debouncer searchDebouncer = Debouncer(milliseconds: 300);

  int total_visitor = 0;
  int total_orders = 0;
  int total_whatsapp = 0;
  int total_chat = 0;
  bool _isLoading = true;

  final ScrollController _scrollController = ScrollController();
  int _currentProductPage = 1;
  final int _productsPerPage = 6;
  bool _isFetchingMoreProducts = false;
  bool _hasMoreProducts = true;
  categories_model mCategories = categories_model();

  String product_key = "fashion";

  @override
  void initState() {
    super.initState();
    setProduct_key();
    //getFashion();

    loadAllData02();
    addFirstTime();
    loadAllData();
    //getFashion();
  }

  void setProduct_key() {
    setState(() {
      product_key = widget.storeModel.businessCate == "Fashion" ||
              widget.storeModel.businessCate == 'Retail & Wholesale'
          ? "fashion"
          : widget.storeModel.businessCate == "Home & Garden"
              ? "home"
              : widget.storeModel.businessCate == "Beauty & Health" ||
                      widget.storeModel.businessCate == 'Health & Wellness'
                  ? "beauty"
                  : widget.storeModel.businessCate ==
                          "Computers, Phones & Tablets"
                      ? "phone"
                      : widget.storeModel.businessCate ==
                              'Electronics & Accessories'
                          ? 'electronic'
                          : widget.storeModel.businessCate ==
                                  "Land Sales & Rentals"
                              ? 'land'
                              : widget.storeModel.businessCate ==
                                      "Food & Beverages"
                                  ? 'food'
                                  : widget.storeModel.businessCate ==
                                              "House/Rooms Sales & Rental" ||
                                          widget.storeModel.businessCate ==
                                              'Construction & Real Estate'
                                      ? 'room'
                                      : widget.storeModel.businessCate ==
                                              "Automobile Sales"
                                          ? 'vehicle'
                                          : widget.storeModel.businessCate ==
                                                      "Sports & Outdoor" ||
                                                  widget.storeModel
                                                          .businessCate ==
                                                      'Hospitality & Lifestyle'
                                              ? 'outdoor'
                                              : widget.storeModel
                                                          .businessCate ==
                                                      "Musical Instruments"
                                                  ? 'instruments'
                                                  : 'art';
    });
  }

  Future<void> loadAllData() async {
    setState(() => _isLoading = true);
    try {
      await getProductPerformance(
        widget.storeModel.merchant_uid,
        widget.storeModel.authorization,
      );
    } catch (e) {
      debugPrint("Error loading data: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void switchCategory(String key) async {
    setState(() {
      _isLoading = true;
      product_2 = [];
      product_key = key;
      _currentProductPage = 1;
      _hasMoreProducts = true;
      _isFetchingMoreProducts = false;
    });

    await loadAllData02();
  }

  Future<void> loadAllData02() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;
    setState(() => _isFetchingMoreProducts = true);
    try {
      switch (product_key) {
        case "fashion":
          await getFashion();
          break;
        case "food":
          await getFood();
          break;
        case "beauty":
          await getbeauty();
          break;
        case "home":
          await getHome();
          break;
        case "phone":
          await getPhone();
          break;
        case "electronic":
          await getElectronic();
          break;
        case "land":
          await getLand();
          break;
        case "room":
          await getRoom();
          break;
        case "vehicle":
          await getVehicle();
          break;
        case "outdoor":
          await getOutdoor();
          break;
        case "instruments":
          await getinstruments();
          break;
        case "art":
          await getArt();
          break;
        default:
          await getPhone();
      }

      setState(() {
        _currentProductPage++;
        _isFetchingMoreProducts = false;
      });
    } catch (e) {
      debugPrint("Error loading products: $e");
    } finally {
      if (mounted) setState(() => _isFetchingMoreProducts = false);
    }
  }

  Future<void> getProductPerformance(
      String merchantUid, String authorization) async {
    Map<String, dynamic> value =
        await callCenter.getStorePerformance(merchantUid, authorization);
    if (value['message'] == 'Product performance retrieved') {
      int visitors = 0;
      int orders = 0;
      int whatsapp = 0;
      int chat = 0;

      for (var element in value['data']) {
        visitors += int.tryParse("${element['visitor']}") ?? 0;
        orders += int.tryParse("${element['phone_number']}") ?? 0;
        whatsapp += int.tryParse("${element['whatsapp']}") ?? 0;
        chat += int.tryParse("${element['chat']}") ?? 0;
      }

      if (mounted) {
        setState(() {
          total_visitor = visitors;
          total_orders = orders;
          total_whatsapp = whatsapp;
          total_chat = chat;
        });
      }
    }
  }

  void addFirstTime() {
    callCenter.storePeformance(
      widget.storeModel.business_name,
      widget.storeModel.merchant_uid,
      1,
      0,
      0,
      0,
      widget.storeModel.authorization,
    );
  }

  void addFirstTimeChat() {
    callCenter.storePeformance(
      widget.storeModel.business_name,
      widget.storeModel.merchant_uid,
      0,
      0,
      0,
      1,
      widget.storeModel.authorization,
    );
  }

  void addFirstTimeWhat() {
    callCenter.storePeformance(
      widget.storeModel.business_name,
      widget.storeModel.merchant_uid,
      0,
      0,
      1,
      0,
      widget.storeModel.authorization,
    );
  }

  void addFirstTimephone() {
    callCenter.storePeformance(
      widget.storeModel.business_name,
      widget.storeModel.merchant_uid,
      0,
      1,
      0,
      0,
      widget.storeModel.authorization,
    );
  }

  // Generic data loader helper
  Future<void> _fetchCategoryData(Future<Map<String, dynamic>> apiCall) async {
    Map<String, dynamic> value = await apiCall;
    if (value['message'] == "Data retrieved") {
      List data = value['data'];
      if (data.isNotEmpty) {
        final newItems = data.cast<Map<String, dynamic>>();
        if (mounted) {
          setState(() {
            product_2.addAll(newItems);
            if (value['pagination'] != null &&
                value['pagination']['totalPages'] <= _currentProductPage) {
              _hasMoreProducts = false;
            }
          });
        }
      }
    }
  }

  Future<void> getOutdoor() => _fetchCategoryData(callCenter.getProduct(
      widget.storeModel.merchant_uid,
      widget.storeModel.authorization,
      _currentProductPage,
      _productsPerPage,
      mCategories.sub_list_of_Sports_Outdoors));

  Future<void> getinstruments() => _fetchCategoryData(callCenter.getProduct(
      widget.storeModel.merchant_uid,
      widget.storeModel.authorization,
      _currentProductPage,
      _productsPerPage,
      mCategories.sub_list_of_Musical_Instruments));

  Future<void> getElectronic() => _fetchCategoryData(callCenter.getProduct(
      widget.storeModel.merchant_uid,
      widget.storeModel.authorization,
      _currentProductPage,
      _productsPerPage,
      mCategories.sub_list_of_electronics));

  Future<void> getHome() => _fetchCategoryData(callCenter.getProduct(
      widget.storeModel.merchant_uid,
      widget.storeModel.authorization,
      _currentProductPage,
      _productsPerPage,
      mCategories.sub_list_of_Home_Garden));

  Future<void> getbeauty() => _fetchCategoryData(callCenter.getProduct(
      widget.storeModel.merchant_uid,
      widget.storeModel.authorization,
      _currentProductPage,
      _productsPerPage,
      mCategories.sub_list_of_Beauty_Health));

  Future<void> getArt() => _fetchCategoryData(callCenter.getProduct(
      widget.storeModel.merchant_uid,
      widget.storeModel.authorization,
      _currentProductPage,
      _productsPerPage,
      mCategories.sub_list_of_Art_Handmade));

  Future<void> getFashion() => _fetchCategoryData(callCenter.getProduct(
      widget.storeModel.merchant_uid,
      widget.storeModel.authorization,
      _currentProductPage,
      _productsPerPage,
      mCategories.sub_list_of_fashion));

  Future<void> getFood() => _fetchCategoryData(callCenter.getFood(
      widget.storeModel.merchant_uid,
      widget.storeModel.authorization,
      _currentProductPage,
      _productsPerPage));

  Future<void> getVehicle() => _fetchCategoryData(callCenter.getVehicle(
      widget.storeModel.merchant_uid,
      widget.storeModel.authorization,
      _currentProductPage,
      _productsPerPage));

  Future<void> getPhone() => _fetchCategoryData(callCenter.getPhone(
      widget.storeModel.merchant_uid,
      widget.storeModel.authorization,
      _currentProductPage,
      _productsPerPage));

  Future<void> getLand() => _fetchCategoryData(callCenter.getLand(
      widget.storeModel.merchant_uid,
      widget.storeModel.authorization,
      _currentProductPage,
      _productsPerPage));

  Future<void> getRoom() => _fetchCategoryData(callCenter.getRoom(
      widget.storeModel.merchant_uid,
      widget.storeModel.authorization,
      _currentProductPage,
      _productsPerPage));

  // Helper Methods for UI Cleanliness
  String _getItemTitle(Map<String, dynamic> item) {
    if (item['product_name'] != null) return item['product_name'];
    if (item['productName'] != null) return item['productName'];
    if (item['brand'] != null) {
      return "${item['brand']} ${item['model'] ?? ''}".trim();
    }
    if (item['land_location'] != null) return item['land_location'];
    if (item['room_location'] != null) return item['room_location'];
    return "Product";
  }

  double _getItemPrice(Map<String, dynamic> item) {
    if (item['product_price'] != null && item['product_price'] > 0) {
      return double.parse(item['product_price'].toString());
    }
    if (item['roomPrice'] != null && item['roomPrice'] > 0) {
      return double.parse(item['roomPrice'].toString());
    }
    if (item['landPrice'] != null && item['landPrice'] > 0) {
      return double.parse(item['landPrice'].toString());
    }
    return 0.0;
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          widget.storeModel.business_name,
          style: const TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
        ),
        centerTitle: false,
        elevation: 0,
        actions: [
          thBadge.Badge(
            position: BadgePosition.topEnd(top: 8, end: 8),
            badgeContent: Text("$counter_size",
                style: const TextStyle(color: Colors.red, fontSize: 10)),
            child: IconButton(
              icon:
                  const Icon(Icons.shopping_bag_outlined, color: Colors.black),
              onPressed: () {
                if (widget.user != null) {
                  Get.to(() => CheckoutScreen(userX: widget.user));
                } else {
                  customSnackBar("Login Required",
                      "Login or register to proceed", Palette.error);
                  Get.to(() => const RegisterScreen());
                }
              },
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: _buildAppDrawer(context),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: CustomScrollView(
              controller: _scrollController,
              slivers: [
                // 1. Business Header & Banner Section
                SliverToBoxAdapter(child: _buildStoreHeader(size)),

                // 2. Performance Stats
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    child: StatisticsBar(
                      v_value: total_visitor,
                      o_value: total_orders,
                      c_value: total_chat,
                      w_value: total_whatsapp,
                    ),
                  ),
                ),

                // 3. Quick Action CTA Buttons
                SliverToBoxAdapter(child: _buildActionButtons()),

                // 4. Search & Filter Bar
                SliverToBoxAdapter(child: buildSearchBar()),

                // 5. Active Category Headline
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          product_key.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.1,
                            color: Colors.black87,
                          ),
                        ),
                        Text(
                          "${product_2.length} Items",
                          style: TextStyle(
                              color: Colors.grey.shade600, fontSize: 12),
                        )
                      ],
                    ),
                  ),
                ),

                // 6. Product Grid Layout
                _isLoading && product_2.isEmpty
                    ? const SliverFillRemaining(
                        child: Center(child: CircularProgressIndicator()))
                    : product_2.isEmpty
                        ? const SliverFillRemaining(
                            child: Center(
                              child: Text(
                                "No items found in this category.",
                                style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    color: Colors.grey),
                              ),
                            ),
                          )
                        : SliverPadding(
                            padding: const EdgeInsets.all(12),
                            sliver: SliverGrid(
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: size.width > 1100
                                    ? 4
                                    : size.width > 700
                                        ? 3
                                        : 2,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 0.68,
                              ),
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  if (index >= product_2.length) {
                                    return const Center(
                                        child: CircularProgressIndicator());
                                  }
                                  return _buildProductCard(product_2[index]);
                                },
                                childCount: product_2.length +
                                    (_isFetchingMoreProducts ? 1 : 0),
                              ),
                            ),
                          ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Business Header Component
  Widget _buildStoreHeader(Size size) {
    return Container(
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
                child: SizedBox(
                  height: 120,
                  width: double.infinity,
                  child: Image.memory(
                    callCenter.convertBufferToUint8List(
                        widget.storeModel.business_photo),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Container(
                height: 120,
                decoration: BoxDecoration(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(16)),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
                  ),
                ),
              ),
              Positioned(
                bottom: 12,
                left: 16,
                right: 16,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        widget.storeModel.business_name.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Chip(
                      avatar: const Icon(Icons.location_on,
                          size: 14, color: Colors.deepPurple),
                      backgroundColor: Colors.white.withOpacity(0.9),
                      labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                      label: Text(
                        "${widget.storeModel.business_city}, ${widget.storeModel.business_country}",
                        style: const TextStyle(
                            fontSize: 10, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        ],
      ),
    );
  }

  // Quick Action Call, Chat, WhatsApp Buttons
  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: _actionTile(
              icon: Icons.chat_bubble_outline_rounded,
              label: "Chat",
              color: Colors.deepPurple,
              onTap: () {
                if (widget.user != null) {
                  addFirstTimeChat();
                  Get.to(() => PrivateChatPage(
                        peerId: widget.storeModel.merchant_uid,
                        peerAvatar: callCenter.convertBufferToUint8List(
                            widget.storeModel.business_photo),
                        peerNickname: widget.storeModel.business_name,
                        vendor: widget.user!,
                        token: widget.storeModel.token,
                      ));
                } else {
                  customSnackBar("Login Required",
                      "Login or register to proceed", Palette.error);
                  Get.to(() => const RegisterScreen());
                }
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _actionTile(
              icon: Icons.phone_outlined,
              label: "Call",
              color: Colors.blue.shade700,
              onTap: () async {
                addFirstTimephone();
                await launchUrl(Uri.parse(
                    "tel:${widget.storeModel.business_phone_number}"));
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _actionTile(
              icon: Icons.mark_chat_unread_outlined,
              label: "WhatsApp",
              color: Colors.green.shade600,
              onTap: () async {
                addFirstTimeWhat();
                await launchUrl(Uri.parse(
                    'https://wa.me/${widget.storeModel.business_phone_number}?text=Hi%20i%20want%20ask%20question'));
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionTile({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      onPressed: onTap,
      icon: Icon(icon, size: 16),
      label: Text(label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }

  // Modern Product Card Component
  Widget _buildProductCard(Map<String, dynamic> item) {
    final title = _getItemTitle(item);
    final price = _getItemPrice(item);
    final isBookingCategory = item['SproductCategory'] == "vehicle" ||
        item['SproductCategory'] == "land" ||
        item['SproductCategory'] == "room";

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image Display
          Expanded(
            child: ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
              child: Container(
                width: double.infinity,
                color: Colors.grey.shade50,
                child: ImageAnimationX(imageUrls: [
                  callCenter
                      .convertBufferToUint8List(item['produc_front_images']),
                  callCenter
                      .convertBufferToUint8List(item['produc_back_images']),
                  callCenter
                      .convertBufferToUint8List(item['produc_side_images']),
                ]),
              ),
            ),
          ),

          // Details Section
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  "GHS ${price.toStringAsFixed(2)}",
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 34,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isBookingCategory
                          ? Colors.orange.shade800
                          : Colors.deepPurple,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: () {
                      if (isBookingCategory) {
                        if (widget.user != null) {
                          Get.to(() => BookAppointment(
                                userw: widget.user!,
                                item: item,
                                product_key: item['SproductCategory'],
                              ));
                        } else {
                          customSnackBar("Login Required",
                              "Login or register to proceed", Palette.error);
                          Get.to(() => const RegisterScreen());
                        }
                      } else {
                        _showQuantityDialog(
                          context,
                          item['productQuantity'] ??
                              item['product_quantity'] ??
                              10,
                          [
                            callCenter.convertBufferToUint8List(
                                item['produc_front_images']),
                            callCenter.convertBufferToUint8List(
                                item['produc_back_images']),
                            callCenter.convertBufferToUint8List(
                                item['produc_side_images']),
                          ],
                          item['product_code'] ?? '',
                          title,
                          price,
                          item['SproductCategory'] ?? '',
                          0,
                          item['color'] ?? '',
                          '',
                          item['merchant_uid'] ?? '',
                        );
                      }
                    },
                    child: Text(
                      isBookingCategory ? 'BOOK NOW' : 'ADD TO CART',
                      style: const TextStyle(
                          fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  // Refactored Search and Filter Bar
  Widget buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: searchBarTec,
              onSubmitted: (value) {
                if (value.isNotEmpty) {
                  setState(() {
                    product_2 = product_2.where((element) {
                      final title = _getItemTitle(element).toUpperCase();
                      return title.contains(value.toUpperCase());
                    }).toList();
                  });
                }
              },
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded,
                    color: Colors.deepPurple, size: 20),
                hintText: "Search products or services...",
                hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                filled: true,
                fillColor: Colors.white,
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
              ),
              style: const TextStyle(fontSize: 13),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filledTonal(
            style: IconButton.styleFrom(
              backgroundColor: Colors.deepPurple.withOpacity(0.1),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            icon: const Icon(Icons.filter_alt_outlined,
                color: Colors.deepPurple, size: 20),
            onPressed: () => _showFilterDialog(context),
          )
        ],
      ),
    );
  }

  // Navigation Side Drawer
  Widget _buildAppDrawer(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(widget.storeModel.business_name,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            accountEmail: Text(
                "${widget.storeModel.business_city}, ${widget.storeModel.business_country}"),
            currentAccountPicture: CircleAvatar(
              backgroundImage: MemoryImage(callCenter
                  .convertBufferToUint8List(widget.storeModel.business_photo)),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _drawerTile(Icons.checkroom, "Fashion", "fashion"),
                _drawerTile(Icons.restaurant, "Food & Beverages", "food"),
                _drawerTile(Icons.spa, "Beauty & Health", "beauty"),
                _drawerTile(Icons.chair, "Home & Garden", "home"),
                _drawerTile(Icons.phone_android, "Phone & Tablets", "phone"),
                _drawerTile(
                    Icons.electrical_services, "Electronics", "electronic"),
                _drawerTile(Icons.landscape, "Lands", "land"),
                _drawerTile(Icons.king_bed, "Rooms", "room"),
                _drawerTile(Icons.directions_car, "Vehicles", "vehicle"),
                _drawerTile(Icons.sports_soccer, "Sports & Outdoor", "outdoor"),
                _drawerTile(
                    Icons.music_note, "Musical Instruments", "instruments"),
                _drawerTile(Icons.palette, "Arts & Handmade", "art"),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _drawerTile(IconData icon, String title, String key) {
    final bool isSelected = product_key == key;
    return ListTile(
      leading: Icon(icon,
          color: isSelected ? Colors.deepPurple : Colors.grey.shade700),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected ? Colors.deepPurple : Colors.black87,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      onTap: () {
        switchCategory(key);
        Navigator.pop(context);
      },
    );
  }

  // Filter Dialog
  Future<void> _showFilterDialog(BuildContext context) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Filter Products", style: TextStyle(fontSize: 16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _minPriceController,
                decoration: const InputDecoration(labelText: 'Min Price (GHS)'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _maxPriceController,
                decoration: const InputDecoration(labelText: 'Max Price (GHS)'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Get.back(), child: const Text("CANCEL")),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white),
              onPressed: () {
                final min = double.tryParse(_minPriceController.text) ?? 0;
                final max = double.tryParse(_maxPriceController.text) ??
                    double.infinity;

                setState(() {
                  product_2 = product_2.where((element) {
                    final p = _getItemPrice(element);
                    return p >= min && p <= max;
                  }).toList();
                });
                Get.back();
              },
              child: const Text("APPLY"),
            )
          ],
        );
      },
    );
  }

  // Quantity Selector Dialog
  Future<void> _showQuantityDialog(
      BuildContext context,
      int quantity,
      List images,
      String productCode,
      String productName,
      double productPrice,
      String category,
      double productDeliveryFee,
      String productOrderedColor,
      String productOrderedSizes,
      String merchantUid) async {
    int selectedQuantity = 1;

    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, setState) {
          return AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text("Select Quantity",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: selectedQuantity > 1
                          ? () => setState(() => selectedQuantity--)
                          : null,
                    ),
                    Text("$selectedQuantity",
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: selectedQuantity < quantity
                          ? () => setState(() => selectedQuantity++)
                          : null,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                CartButtonAnn(
                    title: 'ADD TO CART',
                    press: () async {
                      if (widget.user != null) {
                        Cart cart = Cart();
                        cartItem_model nProduct = cartItem_model(
                            status: "pending",
                            user_id: widget.user!.user_uid,
                            itemColor: productOrderedColor,
                            itemSize: '',
                            product_code: productCode,
                            productName: productName,
                            price: productPrice,
                            quantity: selectedQuantity,
                            merchant_uid: merchantUid,
                            produc_front_images: images[0],
                            produc_back_images: images[1],
                            produc_side_images: images[2],
                            agentCode: "");
                        cart.addCartProduct(
                            nProduct, widget.user!.authorization, "");
                        customSnackBar(
                            "Cart", "Item added successfully", Palette.success);
                        Get.back();
                      } else {
                        customSnackBar("Login Required",
                            "Login or register to proceed", Palette.error);
                        Get.to(() => const RegisterScreen());
                      }
                    }),
              ],
            ),
          );
        });
      },
    );
  }
}
