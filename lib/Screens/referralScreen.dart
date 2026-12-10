import 'dart:async';
import 'dart:convert';
import 'package:aflaosi/Screens/DashBoard.dart';
import 'package:aflaosi/Screens/checkoutScreen.dart';
import 'package:aflaosi/Widgets/CartButton.dart';
import 'package:aflaosi/Widgets/StatisticsCard_widget.dart';
import 'package:aflaosi/Widgets/cartAnnes.dart';
import 'package:aflaosi/Widgets/custom_button.dart';
import 'package:aflaosi/Widgets/custom_snackbar.dart';
import 'package:aflaosi/Widgets/product_info.dart';
import 'package:aflaosi/Widgets/video_preview_widget.dart';
import 'package:aflaosi/authentication/register.dart';
import 'package:aflaosi/chat/chat_screen.dart';
import 'package:aflaosi/constants/categories.dart';
import 'package:aflaosi/models/cartItem_model.dart';
import 'package:aflaosi/models/performance_model.dart';
import 'package:aflaosi/models/product_performance_model.dart';
import 'package:aflaosi/models/review_model.dart';
import 'package:aflaosi/models/user_merchart.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:aflaosi/services/addToCart.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:aflaosi/services/handle_dynamic_link.dart';
import 'package:aflaosi/theme/palette.dart';
import 'package:aflaosi/vihicle_room_and_land_inspect_screen/book_appointment_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class referralScreen extends StatefulWidget {
  final Map<String, dynamic> item;
  final String product_code;
  final String agentCode;
  final double commision;
  final merchant_model vender;
  final List<Map<String, dynamic>> product_stream;

  const referralScreen({
    super.key,
    required this.item,
    required this.product_code,
    required this.agentCode,
    required this.commision,
    required this.vender,
    required this.product_stream,
  });

  @override
  _referralScreenPageState createState() => _referralScreenPageState(
        item: item,
        product_code: product_code,
        agentCode: agentCode,
        commision: commision,
        vender: vender,
        product_stream: product_stream,
      );
}

class _referralScreenPageState extends State<referralScreen> {
  final Map<String, dynamic> item;
  final String product_code;
  final String agentCode;
  final double commision;
  final merchant_model vender;
  final List<Map<String, dynamic>> product_stream;

  _referralScreenPageState({
    required this.item,
    required this.product_code,
    required this.agentCode,
    required this.commision,
    required this.vender,
    required this.product_stream,
  });

  bool isTryingOn = false;
  int quantity = 1;
  String selectedColor = '';
  String selectedSize = '';
  int _mainImageIndex = 0;
  //List<Review> _reviews = [];
  call_api callCenter = call_api();
  List<Map<String, dynamic>>? productStram = [];

  //performance
  int totalFollower = 1;
  List<shop_performance_model>? shop_performance_model_a = [];
  List<product_performance_model>? product_performance_model_a = [];
  int total_visitor = 1;
  int total_orders = 1;
  int total_whatsapp = 1;
  int total_chat = 1;
  List defaulValues = [];
  user_model? userw;
  List<Map<String, dynamic>>? refStat = [];

  int _currentProductPage = 1;
  final int _productsPerPage = 10;
  bool _isFetchingMoreProducts = false;
  bool _hasMoreProducts = true;
  categories_model mCategories = new categories_model();

  List<Uint8List> getImages = [];
  bool _isLoading = true;
  bool addF = false;
  setImage() async {
    setState(() {
      getImages = [
        callCenter.convertBufferToUint8List(item['produc_front_images']),
        callCenter.convertBufferToUint8List(item['produc_back_images']),
        callCenter.convertBufferToUint8List(item['produc_side_images'])
      ];
    });
  }

  @override
  void initState() {
    loadAllData().then((value) {
      getFinalDetails();
      affStat();
      getUser();
    });

    super.initState();
  }

  affStat() async {
    await callCenter.addStat(
        "${item['itemName']}",
        "${item['product_code']}",
        agentCode,
        "${item['merchant_uid']}",
        0,
        1,
        0,
        0.0,
        vender.authorization);
  }

  getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('user');
    if (jsonString != null) {
      Map<String, dynamic> user = jsonDecode(jsonString);
      user_model newUser = user_model.fromJson(user);
      setState(() {
        userw = newUser;
      });
    }
  }

  Future<void> loadAllData() async {
    setState(() => _isLoading = true);

    try {
      await Future.wait<void>([
        setImage(),
        getFollowers(vender.merchant_uid, vender.authorization),
        getBusinessStat(vender.merchant_uid, vender.authorization),
        addFirstTime("${item['product_code']}"),
        getProductPerformance("${item['product_code']}", vender.authorization),
        // getProductsByStore(vender.merchant_uid,vender.authorization),
      ]);
      // Only called AFTER all data is loaded
    } catch (e) {
      print("Error loading data: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  //chat on whatsapp
  void chatOnWhatsapp(String userNumber) async {
    final url = 'https://wa.me/$userNumber';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      customSnackBar("Whatsapp Error",
          "User might exit on whatsapp using this number", Palette.error);
    }
  }

    String get productName {
     return item['productName'] ??
                (item['brand'] && item['model'] != null
                    ? "${item['brand']} ${item['model']}"
                    : item['land_location'] ??
                        (item['roomType'] ??
                            (item['brand'] != null
                                ? "${item['brand']} ${item['model']}"
                                : "")));
    }
  
  double get productPrice {
    return item['product_price'] ??(item['landPrice'] ?? 0.0);
  }
  String get get_product_key{
    categories_model cat=categories_model();
    String? key_a;
    if(cat.sub_list_of_Art_Handmade.contains(item['SproductCategory'])){
      key_a= "art";
    }
 
    if(cat.sub_list_of_Beauty_Health.contains(item['SproductCategory'])){
      key_a= "beauty";

    }
    if(cat.sub_list_of_Food_Beverages.contains(item['SproductCategory'])){
      key_a= "food";

    }
    if(cat.sub_list_of_Home_Garden.contains(item['SproductCategory'])){
      key_a= "home";
    }
    if(cat.sub_list_of_Musical_Instruments.contains(item['SproductCategory'])){
      key_a= "instruments";

    }
    if(cat.sub_list_of_Sports_Outdoors.contains(item['SproductCategory'])){
      key_a= "outdoor";

    }
    if(cat.sub_list_of_electronics.contains(item['SproductCategory'])){
      key_a= "electronic";

    }
    if(cat.sub_list_of_fashion.contains(item['SproductCategory'])){
      key_a= "fashion";
    }
    if(cat.sub_list_of_vehicles.contains(item['SproductCategory'])){
      key_a= "Vehicle";

    }
    if(cat.sub_list_of_phones_and_tables.contains(item['SproductCategory'])){
      key_a= "phone";
    }  

    if(item['SproductCategory'].toString()=="Real Estate"){
      key_a ="land";

    }

   if(item['SproductCategory'].toString()=="room"){
    key_a= "room";

    }
    return key_a!;

  }

  //getStore Followers
  getFollowers(String merchantUid, String authorization) async {
    Map<String, dynamic> value =
        await callCenter.getFollowers(merchantUid, authorization);
    if (value['message'] == "Follower Retrieved") {
      setState(() {
        totalFollower = value['data'].length;
      });
    }
  }

  //get product performance
  getProductPerformance(String productCode, String authorization) async {
    Map<String, dynamic> value =
        await callCenter.getProductPerformance(productCode, authorization);
    if (value['message'] == 'Product performance retrieved') {
      value['data'].forEach((element) {
        setState(() {
          total_visitor = total_visitor + int.parse("${element['visitor']}");
          total_orders = total_orders + int.parse("${element['ordered']}");
          total_whatsapp = total_whatsapp + int.parse("${element['whatsapp']}");
          total_chat = total_chat + int.parse("${element['chat']}");
        });

        setState(() {
          product_performance_model_a
              ?.add(product_performance_model.fromMap(element));
        });
      });
    }
  }

  Future<void> addFirstTime(String productCode) async {
    await callCenter
        .addProductPerfomance_first_time(
            vender.merchant_uid,
            productCode,
            vender.business_name,
            1,
            0,
            0,
            0,
            vender.authorization,
            item['productName'] ??
                (item['brand'] && item['model'] != null
                    ? "${item['brand']} ${item['model']}"
                    : item['land_location'] ??
                        (item['roomType'] ??
                            (item['brand'] != null
                                ? "${item['brand']} ${item['model']}"
                                : ""))))
        .then((value) {});
  }

  addFirstchat(String productCode) async {
    await callCenter
        .addProductPerfomance_first_time(
            vender.merchant_uid,
            productCode,
            vender.business_name,
            0,
            0,
            0,
            1,
            vender.authorization,
            item['productName'] ??
                (item['brand'] && item['model'] != null
                    ? "${item['brand']} ${item['model']}"
                    : item['land_location'] ??
                        (item['roomType'] ??
                            (item['brand'] != null
                                ? "${item['brand']} ${item['model']}"
                                : ""))))
        .then((value) {});
  }

  addFirstWhat(String productCode) async {
    await callCenter
        .addProductPerfomance_first_time(
            vender.merchant_uid,
            productCode,
            vender.business_name,
            0,
            0,
            1,
            0,
            vender.authorization,
            item['productName'] ??
                (item['brand'] && item['model'] != null
                    ? "${item['brand']} ${item['model']}"
                    : item['land_location'] ??
                        (item['roomType'] ??
                            (item['brand'] != null
                                ? "${item['brand']} ${item['model']}"
                                : ""))))
        .then((value) {});
  }

  //get business performance
  getBusinessStat(String merchantUid, String authorization) async {
    Map<String, dynamic> value =
        await callCenter.getStorePerformance(merchantUid, authorization);
    if (value['message'] == 'Product performance retrieved') {
      value['data'].forEach((element) {
        setState(() {
          shop_performance_model_a
              ?.add(shop_performance_model.fromMap(element));
        });
      });
    }
  }

  getFinalDetails() {
    for (var element in shop_performance_model_a!) {
      setState(() {
        total_orders = total_orders + element.phone_number;
        total_whatsapp = total_whatsapp + element.whatsapp;
        total_chat = total_chat + element.chat;
      });
    }
  }

  /* getProductsByStore(String merchantUid,String authorization) async{
    Map<String,dynamic> value=await callCenter.getProductMerhcnatUis(merchantUid, authorization);
    if(value['message']=="Data retrieved"){
      value['data'].forEach((element) {
        setState(() {
          productStram?.add(element);
        });
      });
    }


  }*/
  //get product category
  String getCat() {
    final String catego = item['SproductCategory'];
    return catego;
  }

  //load similar product
  Future<List<Review>> _retrieveReviews() async {
    List<Review>? rew;
    callCenter.getReview('${item['product_code']}').then((value) {
      if (value['message'] == "Data retrieved") {
        rew = value['data'].map((e) => Review.fromMap(e)).toList();
      }
    });

    return rew!;
  }

  _showQuantityDialog(BuildContext context) async {
    int seledtedQuantity = 1;
    final int? maxL = item['productQuantity'] ?? 100;
    return showDialog<void>(
      context: context,
      barrierDismissible: true, // user must tap button!
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, setState) {
          return AlertDialog(
              icon: GestureDetector(
                  onTap: () {
                    Get.back();
                  },
                  child: const Icon(Icons.cancel_outlined)),
              content: SizedBox(
                height: 400,
                child: Column(
                  children: [
                    const Text("HOW MANY DO YOU WANT?",
                        style: TextStyle(color: Colors.black, fontSize: 12)),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      child: Row(
                        children: [
                          const Text("MIN ${1}",
                              style:
                                  TextStyle(color: Colors.black, fontSize: 12)),
                          Slider(
                              label: "$seledtedQuantity",
                              value: seledtedQuantity.toDouble(),
                              min: 1.0,
                              max: maxL!.toDouble(),
                              divisions: maxL,
                              activeColor: Colors.deepPurple,
                              onChanged: (value) {
                                setState(() {
                                  seledtedQuantity = value.toInt();
                                });
                              }),
                          Text("MAX $maxL",
                              style: const TextStyle(
                                  color: Colors.black, fontSize: 12)),
                        ],
                      ),
                    ),
                    Text("$seledtedQuantity",
                        style:
                            const TextStyle(color: Colors.black, fontSize: 12)),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          //buy now button
                          SizedBox(
                            width: 150,
                            child: CartButtonAnn(
                                title: 'BUY NOW',
                                press: () async {
                                  //buy now algorithm
                                  Cart cart = Cart();
                                  cartItem_model nProduct = cartItem_model(
                                      status: "pending",
                                      user_id: userw!.user_uid,
                                      itemColor: item['color'] ?? "",
                                      itemSize: '',
                                      product_code: item['product_code'],
                                      productName: item['productName'] ??
                                          (item['brand'] &&
                                                  item['model'] != null
                                              ? "${item['brand']} ${item['model']}"
                                              : item['land_location'] ??
                                                  (item['roomType'] ??
                                                      (item['brand'] != null
                                                          ? "${item['brand']} ${item['model']}"
                                                          : ""))),
                                      price: item['product_price'] ??
                                          (item['landPrice'] ?? 0.0),
                                      quantity: seledtedQuantity,
                                      merchant_uid: item['merchant_uid'],
                                      produc_front_images: getImages[0],
                                      produc_back_images: getImages[1],
                                      produc_side_images: getImages[2],
                                      agentCode: agentCode);
                                  cart.addCartProduct(nProduct,
                                      vender.authorization, agentCode);
                                  Get.to(() => CheckoutScreen(userX: userw));
                                }),
                          ),
                          //add to cart
                          SizedBox(
                            height: 150,
                            child: CartButtonAnn(
                                title: 'ADD TO CART',
                                press: () async {
                                  // Add to cart logic here

                                  Uint8List? ds;
                                  Cart cart = Cart();
                                  cartItem_model nProduct = cartItem_model(
                                      status: "pending",
                                      user_id: userw!.user_uid,
                                      itemColor: item['color'] ?? "",
                                      itemSize: '',
                                      product_code: item['product_code'],
                                      productName: item['productName'] ??
                                          (item['brand'] &&
                                                  item['model'] != null
                                              ? "${item['brand']} ${item['model']}"
                                              : item['land_location'] ??
                                                  (item['roomType'] ??
                                                      (item['brand'] != null
                                                          ? "${item['brand']} ${item['model']}"
                                                          : ""))),
                                      price: item['product_price'] ??
                                          (item['landPrice'] ?? 0.0),
                                      quantity: seledtedQuantity,
                                      merchant_uid: item['merchant_uid'],
                                      produc_front_images: getImages[0],
                                      produc_back_images: getImages[1],
                                      produc_side_images: getImages[2],
                                      agentCode: agentCode);
                                  cart.addCartProduct(nProduct,
                                      vender.authorization, agentCode);
                                  customSnackBar(
                                      "Cart ",
                                      "item added to successful",
                                      Palette.success);
                                  Get.back();
                                }),
                          ),
                        ]),
                  ],
                ),
              ));
        });
      },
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
                      "",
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
              title: item['productName'] ??
                        (item['brand'] && item['model'] != null
                            ? "${item['brand']} ${item['model']}"
                            : item['land_location'] ??
                                (item['roomType'] ??
                                    (item['brand'] != null
                                        ? "${item['brand']} ${item['model']}"
                                        : ""))),
                    brand: item['brand'] ?? '',
                    description: item['landDescription'] ??
                        (item['landDescription'] ?? ""),
                    rating: 4.4,
                    numOfReviews: 126,
                    isAvailable: true,
                    color: item['color'] ?? "",
                    condtion: item['status'] ?? "",
                    cylinder:
                        item['Cylinders'] != null ? "${item['Cylinders']}" : "",
                    engine: item['engine'] != null ? "${item['engine']}" : "",
                    horsePo: item['Horsepower'] != null
                        ? "${item['Horsepower']}"
                        : "",
                    DriveTrain: item['selectedDriveTrain'] != null
                        ? "${item['selectedDriveTrain']}"
                        : "",
                    fuel: item['fuel'] != null ? "${item['selectedfuel']}" : "",
                    seats: item['Seat'] != null ? "${item['Seat']}" : "",
                    transition: item['Transmition'] != null
                        ? "${item['Transmition']}"
                        : "",
                    year: item['year_manufactured'] != null
                        ? "${item['year_manufactured']}"
                        : "",
                    screenSize: item['Screen_size'] != null
                        ? "${item['Screen_size']}"
                        : "",
                    features:
                        item['Features'] != null ? "${item['Features']}" : "",
                    battery:
                        item['Battery'] != null ? "${item['Battery']}" : "",
                    storage: item['internal_Storage'] != null
                        ? "Internal Storage ${item['internal_Storage']}"
                        : "",
                    ram: item['RAM'] != null ? "RAM ${item['RAM']}" : "",
                    resolution: item['Resolution'] != null
                        ? "${item['Resolution']}"
                        : "",
                    cardSlot:
                        item['card_Slot'] != null ? "${item['card_Slot']}" : "",
                    sim: item['SIM'] != null ? "${item['SIM']}" : "",
                    fc: item['selfie_camera'] != null
                        ? "SELFIE CAMERA  ${item['selfie_camera']}"
                        : "",
                    mc: item['selfie_camera'] != null
                        ? "MAIN CAMERA  ${item['selfie_camera']}"
                        : "",
                    os: item['os'] != null ? "OS ${item['os']}" : "",
                    quantity: item['productQuantity'] ?? 1,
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
                    if (userw != null) {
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
                          final productName = item['productName'] ??
                              (item['brand'] && item['model'] != null
                                  ? "${item['brand']} ${item['model']}"
                                  : item['land_location'] ??
                                      (item['roomType'] ??
                                          (item['brand'] != null
                                              ? "${item['brand']} ${item['model']}"
                                              : "")));
                          final price = item['product_price'] ??
                              (item['landPrice'] ?? 0.0);
                          final imageUrl = base64Encode(getImages[0]);
                          final title = "$productName GHS${price}";
                          final description = item['productDescription'] ??
                              (item['landDescription'] ??
                                  (item['roomDescription'] ?? ""));
                          final productCode = item['product_code'];
                          final shareUrl =
                              Uri.parse('https://aflaosi.com/api/preview')
                                  .replace(queryParameters: {
                            'title': title,
                            'description': description,
                            'product_code': productCode,
                            'image': imageUrl,
                            'deeplink': 'products:/descriptionPage',
                            'app_store_id': '123456', // Your App Store ID
                            'android_pkg':
                                'aflaosi.com.aflaosi', // Your package name
                          }).toString();

                          await Share.share(
                            "$title  Limited time offer! \n $shareUrl",
                          );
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

    bool get isBookingOnly =>
      get_product_key == 'vehicle' ||
      get_product_key == 'land' ||
      get_product_key == 'room';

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
                    item:item,
                    product_key: get_product_key,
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
  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    double maxContentWidth = size.width > 1100 ? 900 : size.width;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.home, color: Colors.black),
          onPressed: () {
            Get.offAll(() => HomePage());
          },
        ),
        title: Text(
          item['productName'] ??
              (item['brand'] && item['model'] != null
                  ? "${item['brand']} ${item['model']}"
                  : item['land_location'] ??
                      (item['roomType'] ??
                          (item['brand'] != null
                              ? "${item['brand']} ${item['model']}"
                              : ""))),
          style:
              const TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        centerTitle: false,
        elevation: 4,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(8)),
        ),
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
                        item['videoLink'] != "" || item['videoLink'] != null ? VideoPreviewWidget(url: item['videoLink']):SizedBox.shrink(),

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
  //similar products

  //Store card
  Widget StoreCard(
      merchant_model vender, int visitor, int orders, int followers, int chat) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CircleAvatar(
              backgroundColor: Colors.transparent,
              radius: 65,
              backgroundImage: MemoryImage(
                  callCenter.convertBufferToUint8List(vender.business_photo)),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.store, color: Colors.deepPurple),
                      Expanded(
                        child: Text(
                          vender.business_name,
                          style: TextStyle(fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.deepPurple),
                      Expanded(
                        child: Text(
                          vender.business_country,
                          style: TextStyle(fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Icon(Icons.location_city, color: Colors.deepPurple),
                      Expanded(
                        child: Text(
                          vender.business_city,
                          style: const TextStyle(fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Icon(Icons.phone, color: Colors.deepPurple),
                      Expanded(
                        child: Text(
                          vender.business_phone_number,
                          style: const TextStyle(fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Icon(Icons.people, color: Colors.deepPurple),
                      Expanded(
                        child: Text(
                          '$followers',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            )
          ],
        ),
      ],
    );
  }


}
