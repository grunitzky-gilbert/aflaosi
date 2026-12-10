import 'dart:convert';
import 'package:aflaosi/Widgets/video_preview_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

// Project Imports
import 'package:aflaosi/Screens/DashBoard.dart';
import 'package:aflaosi/Screens/checkoutScreen.dart';
import 'package:aflaosi/Widgets/CartButton.dart';
import 'package:aflaosi/Widgets/StatisticsCard_widget.dart';
import 'package:aflaosi/Widgets/cartAnnes.dart';
import 'package:aflaosi/Widgets/custom_snackbar.dart';
import 'package:aflaosi/Widgets/product_info.dart';
import 'package:aflaosi/authentication/register.dart';
import 'package:aflaosi/chat/chat_screen.dart';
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
import 'package:aflaosi/models/room_model.dart';
import 'package:aflaosi/models/user_merchart.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:aflaosi/services/addToCart.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:aflaosi/theme/palette.dart';
import 'package:aflaosi/vihicle_room_and_land_inspect_screen/book_appointment_screen.dart';

class product extends StatefulWidget {
  static const String routeName = '/product';

  static Route route({required String product_code, required String product_key}) {
    return MaterialPageRoute(
      settings: RouteSettings(name: '$routeName/$product_code?product_key=$product_key'),
      builder: (_) => product(product_code: product_code, product_key: product_key),
    );
  }

  final String product_code;
  final String product_key;

  const product({super.key, required this.product_code, required this.product_key});

  @override
  State<product> createState() => _productRedirectPageState();
}

class _productRedirectPageState extends State<product> {
  final call_api callCenter = call_api();
  
  List<Map<String, dynamic>> product_stream = [];
  List<merchant_model> _stores = [];

  product_model? product_data;
  art_model? arts;
  car_model? vehicle;
  electronic_model? electronic;
  food_model? food;
  land_model? land;
  musical_instrument_model? instruments;
  room_model? room;
  outdoor_model? outdoor_sport;
  beauty_model? health_beauty;
  garden_model? home_garden;
  phone_and_tablet_model? phone_tablets;

  List<Uint8List> getImages = [];
  int _mainImageIndex = 0;
  bool _isLoading = true;

  int totalFollower = 1;
  int total_visitor = 1;
  int total_orders = 1;
  int total_whatsapp = 1;
  int total_chat = 1;

  List<shop_performance_model>? shop_performance_model_a = [];
  List<product_performance_model>? product_performance_model_a = [];
  user_model? userw;

  @override
  void initState() {
    super.initState();
    loadAllData();
  }

  // ==================== PROPERTY HELPERS ====================
  String get _productName {
    switch (widget.product_key) {
      case 'art': return arts?.productName ?? '';
      case 'vehicle': return '${vehicle?.brand ?? ''} ${vehicle?.model ?? ''}'.trim();
      case 'electronic': return electronic?.productName ?? '';
      case 'food': return food?.productName ?? '';
      case 'land': return '${land?.land_location ?? ''} ${land?.land_size ?? ''}'.trim();
      case 'instruments': return instruments?.productName ?? '';
      case 'room': return room?.roomType ?? '';
      case 'outdoor': return outdoor_sport?.productName ?? '';
      case 'fashion': return product_data?.productName ?? '';
      case 'beauty': return health_beauty?.productName ?? '';
      case 'home': return home_garden?.productName ?? '';
      case 'phone': return '${phone_tablets?.brand ?? ''} ${phone_tablets?.model ?? ''}'.trim();
      default: return product_data?.productName ?? '';
    }
  }

  double get _productPrice {
    switch (widget.product_key) {
      case 'art': return arts?.product_price ?? 0.0;
      case 'vehicle': return vehicle?.product_price ?? 0.0;
      case 'electronic': return electronic?.product_price ?? 0.0;
      case 'food': return food?.product_price ?? 0.0;
      case 'land': return land?.landPrice ?? 0.0;
      case 'instruments': return instruments?.product_price ?? 0.0;
      case 'room': return room?.product_price ?? 0.0;
      case 'outdoor': return outdoor_sport?.product_price ?? 0.0;
      case 'fashion': return product_data?.product_price ?? 0.0;
      case 'beauty': return health_beauty?.product_price ?? 0.0;
      case 'home': return home_garden?.product_price ?? 0.0;
      case 'phone': return phone_tablets?.product_price ?? 0.0;
      default: return product_data?.product_price ?? 0.0;
    }
  }

  String get _productDescription {
    switch (widget.product_key) {
      case 'art': return arts?.productDescription ?? '';
      case 'vehicle': return vehicle?.productDescription ?? '';
      case 'electronic': return electronic?.productDescription ?? '';
      case 'food': return food?.productDescription ?? '';
      case 'land': return land?.landDescription ?? '';
      case 'instruments': return instruments?.productDescription ?? '';
      case 'room': return room?.roomDescription ?? '';
      case 'outdoor': return outdoor_sport?.productDescription ?? '';
      case 'fashion': return product_data?.productDescription ?? '';
      case 'beauty': return health_beauty?.productDescription ?? '';
      case 'home': return home_garden?.productDescription ?? '';
      case 'phone': return phone_tablets?.productDescription ?? '';
      default: return product_data?.productDescription ?? '';
    }
  }

  String get _productBrand {
    switch (widget.product_key) {
      case 'vehicle': return vehicle?.brand ?? '';
      case 'instruments': return instruments?.brand ?? '';
      case 'outdoor': return outdoor_sport?.brand ?? '';
      case 'fashion': return product_data?.brand ?? '';
      case 'beauty': return health_beauty?.brand ?? '';
      case 'home': return home_garden?.brand ?? '';
      case 'phone': return phone_tablets?.brand ?? '';
      default: return product_data?.brand ?? '';
    }
  }
  

  String get _productColor {
    switch (widget.product_key) {
      case 'vehicle': return vehicle?.color ?? '';
      case 'electronic': return electronic?.color ?? '';
      case 'instruments': return instruments?.color ?? '';
      case 'outdoor': return outdoor_sport?.color ?? '';
      case 'fashion': return product_data?.color ?? '';
      case 'home': return home_garden?.color ?? '';
      case 'phone': return phone_tablets?.color ?? '';
      default: return product_data?.color ?? '';
    }
  }

  String get _productCondition {
    switch (widget.product_key) {
      case 'vehicle': return vehicle?.status ?? '';
      case 'electronic': return electronic?.status ?? '';
      case 'instruments': return instruments?.status ?? '';
      case 'outdoor': return outdoor_sport?.status ?? '';
      case 'fashion': return product_data?.status ?? '';
      case 'home': return home_garden?.status ?? '';
      case 'phone': return phone_tablets?.status ?? '';
      default: return product_data?.status ?? '';
    }
  }



 String get videoLinke {
    switch (widget.product_key) {
      case 'art':
        return product_data?.videoLink ?? "";
      case 'vehicle':
        return vehicle?.videoLink ?? "";
      case 'electronic':
        return electronic?.videoLink ?? "";
      case 'food':
        return food?.videoLink ?? "";
      case 'land':
        return land?.videoLink ?? "";
      case 'instruments':
        return instruments?.videoLink ?? "";
      case 'room':
        return room?.videoLink ?? "";
      case 'outdoor':
        return outdoor_sport?.videoLink ?? "";
      case 'fashion':
        return product_data?.videoLink ?? "";
      case 'beauty':
        return health_beauty?.videoLink ?? "";
      case 'home':
        return home_garden?.videoLink ?? "";
      case 'phone':
        return phone_tablets?.videoLink ?? "";
      default:
        return "";
    }
  }

  bool get _isBookingType => widget.product_key == "vehicle" || widget.product_key == "land" || widget.product_key == "room";

  // ==================== DATA METHODS ====================
  Future<void> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('buyer');
    if (jsonString != null) {
      Map<String, dynamic> userMap = jsonDecode(jsonString);
      bool status = await callCenter.checkAccount(userMap['user_uid']);
      if (!status) {
        customSnackBar("LogIn Error", "Your account has been suspended. Contact admin", Palette.error);
      } else {
        setState(() => userw = user_model.fromJson(userMap));
      }
    }
  }

  void chatOnWhatsapp(String userNumber) async {
    final url = 'https://wa.me/$userNumber';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      customSnackBar("WhatsApp Error", "Could not connect to WhatsApp with this number", Palette.error);
    }
  }

  Future<void> loadAllData() async {
    setState(() => _isLoading = true);
    await _handleRedirection();

    try {
      await getUser();
      if (_stores.isNotEmpty) {
        await setImage();
      }
    } catch (e) {
      debugPrint("Error loading product data: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleRedirection() async {
    await getShared();
    if (product_stream.isNotEmpty) {
      final String effectiveMerchantId = product_stream.first['merchant_uid']?.toString() ?? "";
      if (effectiveMerchantId.isNotEmpty) {
        await getBusiness(effectiveMerchantId);
        if (_stores.isNotEmpty) {
          _navigateToContent();
        }
      }
    }
  }

  Future<void> getShared() async {
    Map<String, dynamic> value = await callCenter.getShared(widget.product_code);
    if (value['message'] == 'Data retrieved' && value['data'] != null) {
      var data = value['data'];
      if (data is List && data.isNotEmpty) {
        product_stream.add(Map<String, dynamic>.from(data[0]));
      } else if (data is Map) {
        product_stream.add(Map<String, dynamic>.from(data));
      }
    }
  }

  Future<void> getBusiness(String merchant_uid) async {
    try {
      Map<String, dynamic> value = await callCenter.getBusiness_with_id(merchant_uid);
      if (value['message'] == 'Data retrieved' && value['data'] != null) {
        print('${value['data']}');
        setState(() => _stores.add(merchant_model.fromJson(value['data'])));
      }
    } catch (e) {
      debugPrint("Error parsing business data: $e");
    }
  }

  void _navigateToContent() {
    final productData = product_stream.firstWhere(
      (e) => e['product_code'] == widget.product_code,
      orElse: () => {},
    );

    if (productData.isEmpty) return;

    setState(() {
      switch (widget.product_key) {
        case 'art': arts = art_model.fromJson(productData); break;
        case 'vehicle': vehicle = car_model.fromJson(productData); break;
        case 'electronic': electronic = electronic_model.fromJson(productData); break;
        case 'fashion': product_data = product_model.fromJson(productData); break;
        case 'food': food = food_model.fromJson(productData); break;
        case 'phone': phone_tablets = phone_and_tablet_model.fromJson(productData); break;
        case 'land': land = land_model.fromJson(productData); break;
        case 'instruments': instruments = musical_instrument_model.fromJson(productData); break;
        case 'room': room = room_model.fromJson(productData); break;
        default: product_data = product_model.fromJson(productData); break;
      }
    });
  }

  Future<void> setImage() async {
    dynamic activeModel = _getActiveModel();
    if (activeModel != null) {
      setState(() {
        getImages = [
          callCenter.convertBufferToUint8List(activeModel.produc_front_images),
          callCenter.convertBufferToUint8List(activeModel.produc_back_images),
          callCenter.convertBufferToUint8List(activeModel.produc_side_images),
        ];
      });
    }
  }

  dynamic _getActiveModel() {
    switch (widget.product_key) {
      case 'art': return arts;
      case 'vehicle': return vehicle;
      case 'electronic': return electronic;
      case 'food': return food;
      case 'land': return land;
      case 'instruments': return instruments;
      case 'room': return room;
      case 'outdoor': return outdoor_sport;
      case 'fashion': return product_data;
      case 'beauty': return health_beauty;
      case 'home': return home_garden;
      case 'phone': return phone_tablets;
      default: return product_data;
    }
  }

  // ==================== UI BUILD METHODS ====================
  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Colors.deepPurple)),
      );
    }

    return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
         backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
          onPressed: () => Get.offAll(() => HomePage()),
        ),
        title: const Text(
          "PRODUCT DETAILS",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 768),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image Gallery Section
                  _buildImageGallery(),
                  const SizedBox(height: 16),

                  // Product Details Card
                  _buildProductDetailsCard(),
                  const SizedBox(height: 16),
                   videoLinke != "" || videoLinke != null ? VideoPreviewWidget(url: videoLinke):SizedBox.shrink(),

                  const SizedBox(height: 16),

                  // Product Statistics Card
                  _buildStatisticsSection(),
                  const SizedBox(height: 16),

                  // Seller Profile Card
                  if (_stores.isNotEmpty) _buildSellerCard(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomActionBar(),
    );
  }

  Widget _buildImageGallery() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Container(
        height: 320,
        padding: const EdgeInsets.all(12),
        color: Colors.white,
        child: Row(
          children: [
            // Thumbnails List
            if (getImages.isNotEmpty)
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: getImages.asMap().entries.map((entry) {
                  int idx = entry.key;
                  Uint8List img = entry.value;
                  bool isSelected = _mainImageIndex == idx;

                  return GestureDetector(
                    onTap: () => setState(() => _mainImageIndex = idx),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected ? Colors.deepPurple : Colors.grey[300]!,
                          width: isSelected ? 2.5 : 1.0,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.memory(img, height: 60, width: 60, fit: BoxFit.cover),
                      ),
                    ),
                  );
                }).toList(),
              ),
            const SizedBox(width: 12),

            // Main Highlighted Image
            Expanded(
              child: getImages.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.memory(
                        getImages[_mainImageIndex],
                        fit: BoxFit.contain,
                        width: double.infinity,
                      ),
                    )
                  : const Center(child: Icon(Icons.image_not_supported, size: 50, color: Colors.grey)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductDetailsCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ProductInfo(
          title: _productName,
          brand: _productBrand,
          description: _productDescription,
          rating: 4.5,
          numOfReviews: 128,
          isAvailable: true,
          color: _productColor,
          condtion: _productCondition,
          cylinder: widget.product_key == "vehicle" ? "${vehicle?.Cylinders ?? ''}" : "",
          engine: widget.product_key == "vehicle" ? "${vehicle?.Cylinders ?? ''}" : "",
          horsePo: widget.product_key == "vehicle" ? "${vehicle?.Horsepower ?? ''}" : "",
          DriveTrain: widget.product_key == "vehicle" ? (vehicle?.selectedDriveTrain ?? '') : "",
          fuel: widget.product_key == "vehicle" ? (vehicle?.selectedfuel ?? '') : "",
          seats: widget.product_key == "vehicle" ? "${vehicle?.Seat ?? ''}" : "",
          transition: widget.product_key == "vehicle" ? (vehicle?.Transmition ?? '') : "",
          year: widget.product_key == "vehicle" ? "${vehicle?.year_manufactured ?? ''}" : "",
          screenSize: widget.product_key == "phone" ? (phone_tablets?.Screen_size ?? '') : "",
          features: widget.product_key == "phone" ? (phone_tablets?.Features ?? '') : "",
          battery: widget.product_key == "phone" ? (phone_tablets?.Battery ?? '') : "",
          storage: widget.product_key == "phone" ? "Internal Storage ${phone_tablets?.internal_Storage ?? ''}" : "",
          ram: widget.product_key == "phone" ? "RAM ${phone_tablets?.RAM ?? ''}" : "",
          resolution: widget.product_key == "phone" ? (phone_tablets?.Resolution ?? '') : "",
          cardSlot: widget.product_key == "phone" ? (phone_tablets?.card_Slot ?? '') : "",
          sim: widget.product_key == "phone" ? "SIM ${phone_tablets?.SIM ?? ''}" : "",
          fc: widget.product_key == "phone" ? "Selfie Camera ${phone_tablets?.selfie_camera ?? ''}" : "",
          mc: widget.product_key == "phone" ? "Main Camera ${phone_tablets?.selfie_camera ?? ''}" : "",
          os: widget.product_key == "phone" ? "OS ${phone_tablets?.os ?? ''}" : "",
          quantity: 1,
        ),
      ),
    );
  }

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
              "Performance Overview",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                StatisticsCard(label: "Visitors", count: total_visitor, color: Colors.amber),
                StatisticsCard(label: "Orders", count: total_orders, color: Colors.deepPurple),
                StatisticsCard(label: "Chat", count: total_chat, color: Colors.blue),
                StatisticsCard(label: "WhatsApp", count: total_whatsapp, color: Colors.green),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSellerCard() {
    merchant_model vendor = _stores[0];

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Seller Information",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: Colors.deepPurple[50],
                  backgroundImage: MemoryImage(callCenter.convertBufferToUint8List(vendor.business_photo)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        vendor.business_name,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, size: 14, color: Colors.grey),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              "${vendor.business_city}, ${vendor.business_country}",
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "$totalFollower Followers",
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.deepPurple),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 12),

            // Action Communication Chips
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.person_add_rounded, size: 16),
                    label: const Text("Follow"),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.deepPurple,
                      side: const BorderSide(color: Colors.deepPurple),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    onPressed: () {
                      if (userw != null) {
                        callCenter.addFollower(
                          userw!.user_name,
                          userw!.user_uid,
                          callCenter.convertBufferToUint8List(userw!.user_photo),
                          userw!.user_phone_number,
                          vendor.business_name,
                          vendor.merchant_uid,
                          callCenter.convertBufferToUint8List(vendor.business_photo),
                          vendor.business_phone_number,
                          DateTime.now(),
                          vendor.authorization,
                        ).then((annex) {
                          if (annex['message'] == "follower added") {
                            customSnackBar("Success", "You are now following this store", Palette.success);
                          } else {
                            customSnackBar("Notice", annex['message'] ?? "", Palette.warning);
                          }
                        });
                      } else {
                        _promptLogin();
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.chat_bubble_outline_rounded, size: 16),
                    label: const Text("Chat"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    onPressed: () {
                      if (userw != null) {
                        Get.to(() => PrivateChatPage(
                          peerId: vendor.merchant_uid,
                          peerAvatar: callCenter.convertBufferToUint8List(vendor.business_photo),
                          peerNickname: vendor.business_name,
                          vendor: userw!,
                          token: vendor.token,
                        ));
                      } else {
                        _promptLogin();
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.chat, size: 16),
                    label: const Text("WhatsApp"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF25D366),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    onPressed: () {
                      if (userw != null) {
                        chatOnWhatsapp(vendor.business_phone_number);
                      } else {
                        _promptLogin();
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomActionBar() {
    if (_isBookingType) {
      return Container(
        padding: const EdgeInsets.all(12),
        color: Colors.white,
        child: CartButtonAnn(
          title: "Book Inspection / Tour",
          press: () {
            if (userw != null) {
              Get.to(() => BookAppointment(
                userw: userw!,
                item: widget.product_key == "vehicle"
                    ? vehicle?.toMap() ?? {}
                    : widget.product_key == "room"
                        ? room?.toMap() ?? {}
                        : land?.toMap() ?? {},
                product_key: widget.product_key,
              ));
            } else {
              _promptLogin();
            }
          },
        ),
      );
    }

    return CartButton(
      price: _productPrice,
      press: () {
        if (userw != null) {
          _showQuantityModal(context);
        } else {
          _promptLogin();
        }
      },
    );
  }

  void _promptLogin() {
    customSnackBar("Login Required", "Please log in to perform this action", Palette.error);
    Get.to(() => const RegisterScreen());
  }

  void _showQuantityModal(BuildContext context) {
    int quantity = 1;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Select Quantity", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline, color: Colors.deepPurple),
                        onPressed: quantity > 1 ? () => setModalState(() => quantity--) : null,
                      ),
                      Text("$quantity", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline, color: Colors.deepPurple),
                        onPressed: () => setModalState(() => quantity++),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () async {
                        Cart cart = Cart();
                        cartItem_model newItem = cartItem_model(
                          status: "pending",
                          user_id: userw!.user_uid,
                          itemColor: _productColor,
                          itemSize: '',
                          product_code: widget.product_code,
                          productName: _productName,
                          price: _productPrice,
                          quantity: quantity,
                          merchant_uid: _stores[0].merchant_uid,
                          produc_front_images: getImages.isNotEmpty ? getImages[0] : Uint8List(0),
                          produc_back_images: getImages.length > 1 ? getImages[1] : Uint8List(0),
                          produc_side_images: getImages.length > 2 ? getImages[2] : Uint8List(0),
                          agentCode: "",
                        );

                        cart.addCartProduct(newItem, _stores[0].authorization, "");
                        customSnackBar("Success", "Item added to cart", Palette.success);
                        Get.back();
                      },
                      child: const Text("ADD TO CART", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }
}