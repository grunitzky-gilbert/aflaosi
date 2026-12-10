import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

// Imports from your project
import 'package:aflaosi/Screens/DashBoard.dart';
import 'package:aflaosi/Screens/checkoutScreen.dart';
import 'package:aflaosi/Widgets/CartButton.dart';
import 'package:aflaosi/Widgets/StatisticsCard_widget.dart';
import 'package:aflaosi/Widgets/artWidget.dart';
import 'package:aflaosi/Widgets/cartAnnes.dart';
import 'package:aflaosi/Widgets/custom_button.dart';
import 'package:aflaosi/Widgets/custom_snackbar.dart';
import 'package:aflaosi/Widgets/electronicWidget.dart';
import 'package:aflaosi/Widgets/fashionWidget.dart';
import 'package:aflaosi/Widgets/foodWidget.dart';
import 'package:aflaosi/Widgets/health_beautyWidget.dart';
import 'package:aflaosi/Widgets/home_gardenWidget.dart';
import 'package:aflaosi/Widgets/instrumentsWidget.dart';
import 'package:aflaosi/Widgets/landWidget.dart';
import 'package:aflaosi/Widgets/outdoor_sportWidget.dart';
import 'package:aflaosi/Widgets/phone_tabletsWidget.dart';
import 'package:aflaosi/Widgets/product_info.dart';
import 'package:aflaosi/Widgets/roomWidget.dart';
import 'package:aflaosi/Widgets/vehicleWidget.dart';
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
import 'package:aflaosi/models/performance_model.dart';
import 'package:aflaosi/models/phone_and_tablet_model.dart';
import 'package:aflaosi/models/product_model.dart';
import 'package:aflaosi/models/product_performance_model.dart';
import 'package:aflaosi/models/review_model.dart';
import 'package:aflaosi/models/room_model.dart';
import 'package:aflaosi/models/user_merchart.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:aflaosi/services/addToCart.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:aflaosi/services/handle_dynamic_link.dart';
import 'package:aflaosi/theme/palette.dart';
import 'package:aflaosi/vihicle_room_and_land_inspect_screen/book_appointment_screen.dart';
import 'package:aflaosi/Widgets/video_preview_widget.dart';

class ProductDescriptionPage extends StatefulWidget {
  final product_model? product;
  final art_model? arts;
  final car_model? vehicle;
  final electronic_model? electronic;
  final food_model? food;
  final land_model? land;
  final musical_instrument_model? instruments;
  final room_model? room;
  final outdoor_model? outdoor_sport;
  final beauty_model? health_beauty;
  final garden_model? home_garden;
  final phone_and_tablet_model? phone_tablets;
  final user_model? userw;
  final String product_key;
  final merchant_model vender;
  final List<Map<String, dynamic>> product_stream;

  const ProductDescriptionPage({
    super.key,
    required this.product_stream,
    required this.vender,
    required this.product_key,
    this.product,
    this.arts,
    this.vehicle,
    this.electronic,
    this.food,
    this.land,
    this.instruments,
    this.room,
    this.outdoor_sport,
    this.home_garden,
    this.phone_tablets,
    this.health_beauty,
    this.userw,
  });

  @override
  _ProductDescriptionPageState createState() => _ProductDescriptionPageState();
}

class _ProductDescriptionPageState extends State<ProductDescriptionPage> {
  int _mainImageIndex = 0;
  bool _isLoading = true;
  user_model? userw;
  List<Uint8List> getImages = [];
  call_api callCenter = call_api();

  // Performance stats
  int totalFollower = 0;
  int total_visitor = 0;
  int total_orders = 0;
  int total_whatsapp = 0;
  int total_chat = 0;

  List<shop_performance_model> shop_performance_model_a = [];
  List<product_performance_model> product_performance_model_a = [];

  // Data Clean Getters
  String get productName {
    switch (widget.product_key) {
      case 'art':
        return widget.arts?.productName ?? '';
      case 'vehicle':
        return '${widget.vehicle?.brand ?? ''} ${widget.vehicle?.model ?? ''}';
      case 'electronic':
        return widget.electronic?.productName ?? '';
      case 'food':
        return widget.food?.productName ?? '';
      case 'land':
        return '${widget.land?.land_location ?? ''} (${widget.land?.land_size ?? ''})';
      case 'instruments':
        return widget.instruments?.productName ?? '';
      case 'room':
        return '${widget.room?.roomType ?? ''} - ${widget.room?.room_location ?? ''}';
      case 'outdoor':
        return widget.outdoor_sport?.productName ?? '';
      case 'fashion':
        return widget.product?.productName ?? '';
      case 'beauty':
        return widget.health_beauty?.productName ?? '';
      case 'home':
        return widget.home_garden?.productName ?? '';
      case 'phone':
        return '${widget.phone_tablets?.brand ?? ''} ${widget.phone_tablets?.model ?? ''}';
      default:
        return 'Product Details';
    }
  }

  String get productColor {
    switch (widget.product_key) {
      case 'art':
        return widget.arts?.color ?? '';
      case 'vehicle':
        return '${widget.vehicle?.color ?? ''} ';
      case 'electronic':
        return widget.electronic?.color ?? '';
      case 'food':
        return '';
      case 'land':
        return '';
      case 'instruments':
        return widget.instruments?.color ?? '';
      case 'room':
        return '';
      case 'outdoor':
        return widget.outdoor_sport?.color ?? '';
      case 'fashion':
        return widget.product?.color ?? '';
      case 'beauty':
        return widget.health_beauty?.color ?? '';
      case 'home':
        return widget.home_garden?.color ?? '';
      case 'phone':
        return '${widget.phone_tablets?.color ?? ''} ';
      default:
        return 'Product Details';
    }
  }

  String get productDescription {
    switch (widget.product_key) {
      case 'art':
        return widget.arts?.productDescription ?? '';
      case 'vehicle':
        return widget.vehicle?.productDescription ?? '';
      case 'electronic':
        return widget.electronic?.productDescription ?? '';
      case 'food':
        return widget.food?.productDescription ?? '';
      case 'land':
        return widget.land?.landDescription ?? '';
      case 'instruments':
        return widget.instruments?.productDescription ?? '';
      case 'room':
        return widget.room?.roomDescription ?? '';
      case 'outdoor':
        return widget.outdoor_sport?.productDescription ?? '';
      case 'fashion':
        return widget.product?.productDescription ?? '';
      case 'beauty':
        return widget.health_beauty?.productDescription ?? '';
      case 'home':
        return widget.home_garden?.productDescription ?? '';
      case 'phone':
        return widget.phone_tablets?.productDescription ?? '';
      default:
        return '';
    }
  }

 String get videoLinke {
    switch (widget.product_key) {
      case 'art':
        return widget.arts?.videoLink ?? "";
      case 'vehicle':
        return widget.vehicle?.videoLink ?? "";
      case 'electronic':
        return widget.electronic?.videoLink ?? "";
      case 'food':
        return widget.food?.videoLink ?? "";
      case 'land':
        return widget.land?.videoLink ?? "";
      case 'instruments':
        return widget.instruments?.videoLink ?? "";
      case 'room':
        return widget.room?.videoLink ?? "";
      case 'outdoor':
        return widget.outdoor_sport?.videoLink ?? "";
      case 'fashion':
        return widget.product?.videoLink ?? "";
      case 'beauty':
        return widget.health_beauty?.videoLink ?? "";
      case 'home':
        return widget.home_garden?.videoLink ?? "";
      case 'phone':
        return widget.phone_tablets?.videoLink ?? "";
      default:
        return "";
    }
  }



  double get productPrice {
    switch (widget.product_key) {
      case 'art':
        return widget.arts?.product_price ?? 0.0;
      case 'vehicle':
        return widget.vehicle?.product_price ?? 0.0;
      case 'electronic':
        return widget.electronic?.product_price ?? 0.0;
      case 'food':
        return widget.food?.product_price ?? 0.0;
      case 'land':
        return widget.land?.landPrice ?? 0.0;
      case 'instruments':
        return widget.instruments?.product_price ?? 0.0;
      case 'room':
        return widget.room?.product_price ?? 0.0;
      case 'outdoor':
        return widget.outdoor_sport?.product_price ?? 0.0;
      case 'fashion':
        return widget.product?.product_price ?? 0.0;
      case 'beauty':
        return widget.health_beauty?.product_price ?? 0.0;
      case 'home':
        return widget.home_garden?.product_price ?? 0.0;
      case 'phone':
        return widget.phone_tablets?.product_price ?? 0.0;
      default:
        return 0.0;
    }
  }

  String get productCode {
    switch (widget.product_key) {
      case 'art':
        return widget.arts?.product_code ?? '';
      case 'vehicle':
        return widget.vehicle?.product_code ?? '';
      case 'electronic':
        return widget.electronic?.product_code ?? '';
      case 'food':
        return widget.food?.product_code ?? '';
      case 'land':
        return widget.land?.product_code ?? '';
      case 'instruments':
        return widget.instruments?.product_code ?? '';
      case 'room':
        return widget.room?.product_code ?? '';
      case 'outdoor':
        return widget.outdoor_sport?.product_code ?? '';
      case 'fashion':
        return widget.product?.product_code ?? '';
      case 'beauty':
        return widget.health_beauty?.product_code ?? '';
      case 'home':
        return widget.home_garden?.product_code ?? '';
      case 'phone':
        return widget.phone_tablets?.product_code ?? '';
      default:
        return '';
    }
  }

  bool get isBookingOnly =>
      widget.product_key == 'vehicle' ||
      widget.product_key == 'land' ||
      widget.product_key == 'room';


getUser() async {
    final prefs = await SharedPreferences.getInstance();
    call_api call_center = call_api();
    final jsonString = prefs.getString('buyer');
    if (jsonString != null) {
      Map<String, dynamic> user = jsonDecode(jsonString);
      user_model newUser = user_model.fromJson(user);
      setState((){
        userw = newUser;
      });

    }
  }    

  @override
  void initState() {
    super.initState();
    getUser();
    userw = widget.userw;
    loadAllData();
  }

  Future<void> loadAllData() async {
    setState(() => _isLoading = true);
    try {
      setImage();
      await Future.wait([
        getFollowers(widget.vender.merchant_uid, widget.vender.authorization),
        addFirstTime(productCode),
        getBusinessStat(
            widget.vender.merchant_uid, widget.vender.authorization),
        getProductPerformance(productCode, widget.vender.authorization),
      ]);
    } catch (e) {
      debugPrint('Error loading product performance data: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void setImage() {
    List<Uint8List> images = [];
    try {
      dynamic currentModel;
      switch (widget.product_key) {
        case 'art':
          currentModel = widget.arts;
          break;
        case 'vehicle':
          currentModel = widget.vehicle;
          break;
        case 'electronic':
          currentModel = widget.electronic;
          break;
        case 'food':
          currentModel = widget.food;
          break;
        case 'land':
          currentModel = widget.land;
          break;
        case 'instruments':
          currentModel = widget.instruments;
          break;
        case 'room':
          currentModel = widget.room;
          break;
        case 'outdoor':
          currentModel = widget.outdoor_sport;
          break;
        case 'fashion':
          currentModel = widget.product;
          break;
        case 'beauty':
          currentModel = widget.health_beauty;
          break;
        case 'home':
          currentModel = widget.home_garden;
          break;
        case 'phone':
          currentModel = widget.phone_tablets;
          break;
      }

      if (currentModel != null) {
        images = [
          callCenter.convertBufferToUint8List(currentModel.produc_front_images),
          callCenter.convertBufferToUint8List(currentModel.produc_back_images),
          callCenter.convertBufferToUint8List(currentModel.produc_side_images),
        ];
      }
    } catch (e) {
      debugPrint('Error loading images: $e');
    }
    setState(() => getImages = images);
  }

  Future<void> getFollowers(String merchantUid, String authorization) async {
    Map<String, dynamic> value =
        await callCenter.getFollowers(merchantUid, authorization);
    if (value['message'] == 'Follower Retrieved' && value['data'] != null) {
      setState(() => totalFollower = value['data'].length);
    }
  }

  Future<void> getProductPerformance(String code, String authorization) async {
    Map<String, dynamic> value =
        await callCenter.getProductPerformance(code, authorization);
    if (value['message'] == 'Product performance retrieved' &&
        value['data'] != null) {
      for (var element in value['data']) {
        total_visitor += int.tryParse("${element['visitor']}") ?? 0;
        total_orders += int.tryParse("${element['ordered']}") ?? 0;
        total_whatsapp += int.tryParse("${element['whatsapp']}") ?? 0;
        total_chat += int.tryParse("${element['chat']}") ?? 0;
      }
      if (mounted) setState(() {});
    }
  }

  Future<void> addFirstTime(String code) async {
    await callCenter.addProductPerfomance_first_time(
      widget.vender.merchant_uid,
      code,
      widget.vender.business_name,
      1,
      0,
      0,
      0,
      widget.vender.authorization,
      productName,
    );
  }

  Future<void> getBusinessStat(String merchantUid, String authorization) async {
    var value2 =
        await callCenter.getStorePerformance(merchantUid, authorization);
    if (value2['message'] == 'Product performance retrieved' &&
        value2['data'] != null) {
      for (var element in value2['data']) {
        shop_performance_model_a.add(shop_performance_model.fromMap(element));
      }
    }
  }

  void chatOnWhatsapp(String userNumber) async {
    final url = 'https://wa.me/$userNumber';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      customSnackBar('WhatsApp Error',
          'Could not open WhatsApp for this contact.', Palette.error);
    }
  }

  _showQuantityDialog(BuildContext context) async {
    int selectedQuantity = 1;
    final int? maxL = 100;

    if (maxL == null || maxL < 1) {
      customSnackBar("Error", "Invalid product quantity", Palette.error);
      return;
    }

    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              icon: GestureDetector(
                onTap: () {
                  if (Navigator.canPop(context)) Navigator.of(context).pop();
                },
                child: const Icon(Icons.cancel_outlined),
              ),
              content: SizedBox(
                height: 400,
                child: Column(
                  children: [
                    const Text(
                      "HOW MANY DO YOU WANT?",
                      style: TextStyle(color: Colors.black, fontSize: 12),
                    ),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        child: Row(
                          children: [
                            const Text(
                              "MIN 1",
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 12,
                              ),
                            ),
                            Expanded(
                              child: Slider(
                                label: "$selectedQuantity",
                                value: selectedQuantity.toDouble(),
                                min: 1.0,
                                max: maxL.toDouble(),
                                divisions: maxL > 1 ? maxL - 1 : 1,
                                activeColor: Colors.deepPurple,
                                onChanged: (value) {
                                  setState(() {
                                    selectedQuantity = value.toInt();
                                  });
                                },
                              ),
                            ),
                            Text(
                              "MAX $maxL",
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Text(
                      "$selectedQuantity",
                      style: const TextStyle(color: Colors.black, fontSize: 12),
                    ),
                    Container(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          //buy now button
                          SizedBox(
                            width: 120,
                            height: 50,
                            child: CartButtonAnn(
                              title: 'BUY NOW',
                              press: () async {
                                if (userw == null ) {
                                  Get.to(() => const RegisterScreen());
                                } else {
                                  //buy now algorithm
                                  Cart cart = Cart();
                                  cartItem_model nProduct = cartItem_model(
                                    status: "pending",
                                    user_id:userw!.user_uid,
                                    itemColor: productColor,
                                    itemSize: '',
                                    product_code: productCode,
                                    productName: productName,
                                    price: productPrice,
                                    quantity: selectedQuantity,
                                    merchant_uid: widget.vender.merchant_uid,
                                    produc_front_images: getImages.isNotEmpty
                                        ? getImages[0]
                                        : Uint8List(0),
                                    produc_back_images: getImages.isNotEmpty
                                        ? getImages[1]
                                        : Uint8List(0),
                                    produc_side_images: getImages.isNotEmpty
                                        ? getImages[2]
                                        : Uint8List(0),
                                    agentCode: widget.vender.referralCode,
                                  );
                                  cart.addCartProduct(
                                    nProduct,
                                    widget.vender.authorization,
                                    widget.vender.referralCode,
                                  );
                                  Get.to(
                                    () => CheckoutScreen(userX: userw),
                                  );
                                }
                              },
                            ),
                          ),
                          SizedBox(
                            width: 120,
                            height: 50,
                            child: CartButtonAnn(
                              title: 'ADD TO CART',
                              press: () async {
                                // Add to  cart logic here
                                if (userw == null ) {
                                  Get.to(() => const RegisterScreen());
                                  if (Navigator.canPop(context))
                                    Navigator.of(context).pop();
                                } else {
                                  Uint8List? ds;
                                  Cart cart = Cart();
                                  cartItem_model nProduct = cartItem_model(
                                    status: "pending",
                                    user_id:  userw!.user_uid,
                                    itemColor: productColor,
                                    price: productPrice,
                                    quantity: selectedQuantity,
                                    productName: productName,
                                    merchant_uid: widget.vender.merchant_uid,
                                    product_code: productCode,
                                    itemSize: '',
                                    produc_front_images: getImages.isNotEmpty
                                        ? getImages[0]
                                        : Uint8List(0),
                                    produc_back_images: getImages.isNotEmpty
                                        ? getImages[1]
                                        : Uint8List(0),
                                    produc_side_images: getImages.isNotEmpty
                                        ? getImages[2]
                                        : Uint8List(0),
                                    agentCode: widget.vender.referralCode,
                                  );
                                  cart.addCartProduct(
                                    nProduct,
                                    widget.vender.authorization,
                                    widget.vender.referralCode,
                                  );
                                  customSnackBar(
                                    "Cart ",
                                    "item added to successful",
                                    Palette.success,
                                  );
                                  if (Navigator.canPop(context))
                                    Navigator.of(context).pop();
                                }
                              },
                            ),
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
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    double maxContentWidth = size.width > 1100 ? 900 : size.width;


    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: Colors.black, size: 20),
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Get.back();
            } else {
              Get.offAll(() => HomePage());
            }
          },
        ),
        title: Text(
          productName,
          style: const TextStyle(
              color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: _isLoading || getImages.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Center(
                child: SizedBox(
                  width: maxContentWidth,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Image Gallery Section
                        _buildImageGallerySection(size),
                        const SizedBox(height: 16),

                        // 2. Price Header & Basic Product Info
                        _buildPriceHeader(),
                        const SizedBox(height: 16),

                        // 3. Main Specifications Section
                        _buildProductDetailsCard(),
                        const SizedBox(height: 16),
                        
                        // 4. Product video                         
                        const SizedBox(height: 16),
                        videoLinke != "" || videoLinke != null ? VideoPreviewWidget(url: videoLinke):SizedBox.shrink(),

                        // 5. Performance Statistics Section
                        _buildStatisticsSection(),
                        const SizedBox(height: 16),

                        // 6. Connect with Seller (Quick Actions)
                        _buildSellerActionsCard(),
                        const SizedBox(height: 16),

                        // 7. Seller Profile Card
                        _buildSellerProfileCard(),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
            ),
      bottomNavigationBar: _buildBottomActionBar(context),
    );
  }

  // Gallery Component
  Widget _buildImageGallerySection(Size size) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            // Main Display Image
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                height: size.height * 0.32,
                width: double.infinity,
                color: Colors.grey[200],
                child: Image.memory(
                  getImages[_mainImageIndex],
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Thumbnail Strip
            SizedBox(
              height: 60,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: getImages.asMap().entries.map((entry) {
                  int idx = entry.key;
                  Uint8List img = entry.value;
                  bool isSelected = _mainImageIndex == idx;
                  return GestureDetector(
                    onTap: () => setState(() => _mainImageIndex = idx),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected
                              ? Colors.deepPurple
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.memory(img,
                            width: 50, height: 50, fit: BoxFit.cover),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Price & Title Header
  Widget _buildPriceHeader() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    productName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.deepPurple.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      widget.product_key.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.deepPurple,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Text(
              "GHS ${productPrice.toStringAsFixed(2)}",
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Product Specs Card
  Widget _buildProductDetailsCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Product Overview",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const Divider(height: 20),
            ProductInfo(
              title: productName,
              brand: widget.vehicle?.brand ??
                  widget.phone_tablets?.brand ??
                  widget.product?.brand ??
                  '',
              description: productDescription,
              rating: 4.5,
              numOfReviews: 120,
              isAvailable: true,
              color: widget.vehicle?.color ??
                  widget.electronic?.color ??
                  widget.phone_tablets?.color ??
                  '',
              condtion: widget.vehicle?.status ??
                  widget.electronic?.status ??
                  widget.phone_tablets?.status ??
                  '',
              cylinder: "${widget.vehicle?.Cylinders ?? ''}",
              engine: "${widget.vehicle?.Cylinders ?? ''}",
              horsePo: "${widget.vehicle?.Horsepower ?? ''}",
              DriveTrain: widget.vehicle?.selectedDriveTrain ?? '',
              fuel: widget.vehicle?.selectedfuel ?? '',
              seats: "${widget.vehicle?.Seat ?? ''}",
              transition: widget.vehicle?.Transmition ?? '',
              year: "${widget.vehicle?.year_manufactured ?? ''}",
              screenSize: widget.phone_tablets?.Screen_size ?? '',
              features: widget.phone_tablets?.Features ?? '',
              battery: widget.phone_tablets?.Battery ?? '',
              storage: widget.phone_tablets?.internal_Storage ?? '',
              ram: widget.phone_tablets?.RAM ?? '',
              resolution: widget.phone_tablets?.Resolution ?? '',
              cardSlot: widget.phone_tablets?.card_Slot ?? '',
              sim: widget.phone_tablets?.SIM ?? '',
              fc: widget.phone_tablets?.selfie_camera ?? '',
              mc: widget.phone_tablets?.selfie_camera ?? '',
              os: widget.phone_tablets?.os ?? '',
              quantity: widget.vehicle?.productQuantity ??
                  widget.phone_tablets?.productQuantity ??
                  1,
            ),
          ],
        ),
      ),
    );
  }

  // Performance Stats Card
  Widget _buildStatisticsSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Product Activity",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                StatisticsCard(
                    label: "Visitors",
                    count: total_visitor,
                    color: Colors.amber),
                StatisticsCard(
                    label: "Orders",
                    count: total_orders,
                    color: Colors.deepPurple),
                StatisticsCard(
                    label: "Chats", count: total_chat, color: Colors.indigo),
                StatisticsCard(
                    label: "WhatsApp",
                    count: total_whatsapp,
                    color: Colors.green),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Seller Action Buttons
  Widget _buildSellerActionsCard() {

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Contact Seller",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 3.2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              children: [
                _buildActionButton(
                  label: "Follow",
                  icon: Icons.person_add_outlined,
                  color: Colors.deepPurple,
                  isOutlined: true,
                  onPressed: () {
                    if ( userw != null) {
                      callCenter
                          .addFollower(
                        userw!.user_name,
                        userw!.user_uid,
                        callCenter.convertBufferToUint8List(userw!.user_photo),
                        userw!.user_phone_number,
                        widget.vender.business_name,
                        widget.vender.merchant_uid,
                        callCenter.convertBufferToUint8List(
                            widget.vender.business_photo),
                        widget.vender.business_phone_number,
                        DateTime.now(),
                        widget.vender.authorization,
                      )
                          .then((annex) {
                        if (annex['message'] == "follower added") {
                          customSnackBar(
                              "Success",
                              "You are now following this store",
                              Palette.success);
                        } else {
                          customSnackBar(
                              "Error", annex['message'], Palette.error);
                        }
                      });
                    } else {
                      Get.to(() => const RegisterScreen());
                    }
                  },
                ),
                _buildActionButton(
                  label: "Share",
                  icon: Icons.share_outlined,
                  color: Colors.blueGrey,
                  isOutlined: true,
                  onPressed: () async {
                    DynamicLinkHandler dLink = DynamicLinkHandler();
                    String dynamicLink = await dLink.createProductLink(
                      id: productCode,
                      title: "$productName - GHS $productPrice",
                      product_key: widget.product_key,
                    );
                    await Share.share(
                        "$productName\nCheck out this offer on Aflaosi: $dynamicLink");
                  },
                ),
                _buildActionButton(
                  label: "In-App Chat",
                  icon: Icons.chat_bubble_outline,
                  color: Colors.deepPurple,
                  isOutlined: false,
                  onPressed: () {
                    if (userw != null) {
                      Get.to(() => PrivateChatPage(
                            peerId: widget.vender.merchant_uid,
                            peerAvatar: callCenter.convertBufferToUint8List(
                                widget.vender.business_photo),
                            peerNickname: widget.vender.business_name,
                            vendor: userw!,
                            token: widget.vender.token,
                          ));
                    } else {
                      Get.to(() => const RegisterScreen());
                    }
                  },
                ),
                _buildActionButton(
                  label: "WhatsApp",
                  icon: Icons.phone_android,
                  color: Colors.green[700]!,
                  isOutlined: false,
                  onPressed: () {
                    if (userw != null) {
                      chatOnWhatsapp(widget.vender.business_phone_number);
                    } else {
                      Get.to(() => const RegisterScreen());
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Seller Info Card
  Widget _buildSellerProfileCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 35,
              backgroundColor: Colors.grey[200],
              backgroundImage: MemoryImage(
                callCenter
                    .convertBufferToUint8List(widget.vender.business_photo),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.vender.business_name,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        "${widget.vender.business_city}, ${widget.vender.business_country}",
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.people_alt_outlined,
                          size: 14, color: Colors.deepPurple),
                      const SizedBox(width: 4),
                      Text(
                        "$totalFollower Followers",
                        style: const TextStyle(
                            fontSize: 12,
                            color: Colors.deepPurple,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Bottom Action Bar
  Widget _buildBottomActionBar(BuildContext context) {
    if (isBookingOnly) {
      return Container(
        padding: const EdgeInsets.all(12),
        color: Colors.white,
        child: CartButtonAnn(
          title: "BOOK APPOINTMENT",
          press: () {
            if (userw != null) {
              Get.to(() => BookAppointment(
                    userw: userw!,
                    item: widget.vehicle?.toMap() ??
                        widget.room?.toMap() ??
                        widget.land?.toMap() ??
                        {},
                    product_key: widget.product_key,
                  ));
            } else {
              Get.to(() => const RegisterScreen());
            }
          },
        ),
      );
    }

    return CartButton(
      price: productPrice,
      press: () {
        if (userw != null) {
          // Trigger your quantity dialog
          _showQuantityDialog(context);
        } else {
          Get.to(() => const RegisterScreen());
        }
      },
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required bool isOutlined,
    required VoidCallback onPressed,
  }) {
    return isOutlined
        ? OutlinedButton.icon(
            onPressed: onPressed,
            icon: Icon(icon, size: 16, color: color),
            label: Text(label,
                style: TextStyle(
                    fontSize: 12, color: color, fontWeight: FontWeight.bold)),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: color),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          )
        : ElevatedButton.icon(
            onPressed: onPressed,
            icon: Icon(icon, size: 16, color: Colors.white),
            label: Text(label,
                style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                    fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          );
  }
}
