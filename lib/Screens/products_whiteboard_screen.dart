import 'dart:async';
import 'package:aflaosi/Widgets/loading_view.dart';
import 'package:aflaosi/models/musical_instrument_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:aflaosi/Screens/descriptionScreen.dart';
import 'package:aflaosi/Widgets/cartAnnes.dart';
import 'package:aflaosi/Widgets/custom_button.dart';
import 'package:aflaosi/Widgets/custom_snackbar.dart';
import 'package:aflaosi/Widgets/imageAnne.dart';
import 'package:aflaosi/authentication/register.dart';
import 'package:aflaosi/constants/categories.dart';
import 'package:aflaosi/models/arts_model.dart';
import 'package:aflaosi/models/beauty_model.dart';
import 'package:aflaosi/models/car_model.dart';
import 'package:aflaosi/models/cartItem_model.dart';
import 'package:aflaosi/models/electronics_model.dart';
import 'package:aflaosi/models/food_model.dart';
import 'package:aflaosi/models/home_and_garden_model.dart';
import 'package:aflaosi/models/land_model.dart';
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

class ProductsWhiteboardScreen extends StatefulWidget {
  final double? maxPrice;
  final double? miniPrice;
  final String? searchWord;
  final user_model? userw;
  final String product_key;

  const ProductsWhiteboardScreen({
    super.key,
    this.userw,
    this.maxPrice,
    this.miniPrice,
    this.searchWord,
    required this.product_key,
  });

  @override
  State<ProductsWhiteboardScreen> createState() =>
      _ProductsWhiteboardScreenState();
}

class _ProductsWhiteboardScreenState extends State<ProductsWhiteboardScreen> {
  List<Map<String, dynamic>> product = [];
  List<Map<String, dynamic>> productStream = [];
  final List<merchant_model> _stores = [];
  bool _isLoading = true;

  final TextEditingController _minPriceController = TextEditingController();
  final TextEditingController _maxPriceController = TextEditingController();
  final TextEditingController searchBarTec = TextEditingController();

  Debouncer searchDebouncer = Debouncer(milliseconds: 300);
  String _textSearch = "";
  call_api callCenter = call_api();

  int _currentProductPage = 1;
  final int _productsPerPage = 10;
  bool _isFetchingMoreProducts = false;
  bool _hasMoreProducts = true;
  categories_model mCategories = categories_model();
  final _scrollController = ScrollController();
  bool initialLoadDone = false;
  late String currentProductKey;

  @override
  void initState() {
    super.initState();
    currentProductKey = widget.product_key;

    if (widget.searchWord != null && widget.searchWord!.isNotEmpty) {
      _textSearch = widget.searchWord!;
      searchBarTec.text = widget.searchWord!;
      getSearch();
    } else {
      loadAllData02();
    }
  }

  void switchCategory(String key) async {
    setState(() {
      _isLoading = true;
      product.clear();
      productStream.clear();
      currentProductKey = key;
      _currentProductPage = 1;
      _hasMoreProducts = true;
      _isFetchingMoreProducts = false;
    });

    await loadAllData02();
  }

  // Generic loader helper for category APIs
  Future<void> _fetchCategoryData(Future<Map<String, dynamic>> apiCall) async {
    Map<String, dynamic> value = await apiCall;
    if (value['message'] == "Data retrieved") {
      List data = value['data'];
      if (mounted) {
        setState(() {
          for (var element in data.cast<Map<String, dynamic>>()) {
            product.add(element);
            productStream.add(element);
          }
          if (value['pagination'] != null &&
              value['pagination']['totalPages'] <= _currentProductPage) {
            _hasMoreProducts = false;
          }
        });
      }
    }
  }

  Future<void> getOutdoor() => _fetchCategoryData(callCenter.getProductx(
      _currentProductPage,
      _productsPerPage,
      mCategories.sub_list_of_Sports_Outdoors));

  Future<void> getinstruments() => _fetchCategoryData(callCenter.getProductx(
      _currentProductPage,
      _productsPerPage,
      mCategories.sub_list_of_Musical_Instruments));

  Future<void> getElectronic() => _fetchCategoryData(callCenter.getProductx(
      _currentProductPage,
      _productsPerPage,
      mCategories.sub_list_of_electronics));

  Future<void> getHome() => _fetchCategoryData(callCenter.getProductx(
      _currentProductPage,
      _productsPerPage,
      mCategories.sub_list_of_Home_Garden));

  Future<void> getbeauty() => _fetchCategoryData(callCenter.getProductx(
      _currentProductPage,
      _productsPerPage,
      mCategories.sub_list_of_Beauty_Health));

  Future<void> getArt() => _fetchCategoryData(callCenter.getProductx(
      _currentProductPage,
      _productsPerPage,
      mCategories.sub_list_of_Art_Handmade));

  Future<void> getFashion() => _fetchCategoryData(callCenter.getProductx(
      _currentProductPage, _productsPerPage, mCategories.sub_list_of_fashion));

  Future<void> getFood() => _fetchCategoryData(
      callCenter.getFoodX(_currentProductPage, _productsPerPage));

  Future<void> getVehicle() => _fetchCategoryData(
      callCenter.getVehicleX(_currentProductPage, _productsPerPage));

  Future<void> getPhone() => _fetchCategoryData(
      callCenter.getPhoneX(_currentProductPage, _productsPerPage));

  Future<void> getLand() => _fetchCategoryData(
      callCenter.getLandX(_currentProductPage, _productsPerPage));

  Future<void> getRoom() => _fetchCategoryData(
      callCenter.getRoomX(_currentProductPage, _productsPerPage));

  List<Map<String, dynamic>> safeList(dynamic value) {
    if (value is List) {
      return value.map((e) => Map<String, dynamic>.from(e)).toList();
    }
    return [];
  }

  Future<void> getSearch() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;
    setState(() => _isFetchingMoreProducts = true);

    Map<String, dynamic> value = await callCenter.search(
        _textSearch, _currentProductPage, _productsPerPage);

    if (value['message'] == "Data retrieved" && value['data'] != null) {
      final Map<String, dynamic> data =
          Map<String, dynamic>.from(value['data']);

      if (mounted) {
        setState(() {
          product.addAll(safeList(data['food']));
          product.addAll(safeList(data['product']));
          product.addAll(safeList(data['phone']));
          product.addAll(safeList(data['vehicle']));
          product.addAll(safeList(data['room']));
          product.addAll(safeList(data['land']));

          productStream = List.from(product);
          _currentProductPage++;
          _hasMoreProducts = true;
          _isFetchingMoreProducts = false;
        });
      }
    } else {
      if (mounted) setState(() => _isFetchingMoreProducts = false);
    }
  }

  Future<void> _loadCurrentCategory() async {
    switch (currentProductKey) {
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
  }

  Future<void> loadAllData02() async {
    if (initialLoadDone || !_hasMoreProducts) return;
    setState(() => initialLoadDone = true);
    try {
      await _loadCurrentCategory();
      setState(() {
        _currentProductPage++;
        _hasMoreProducts = true;
      });
    } catch (e) {
      debugPrint("Error loading data: $e");
    } finally {
      if (mounted) setState(() => initialLoadDone = false);
    }
  }

  Future<void> loadAllData2() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;
    setState(() => _isFetchingMoreProducts = true);
    try {
      await _loadCurrentCategory();
      setState(() {
        _currentProductPage++;
      });
    } catch (e) {
      debugPrint("Error loading data: $e");
    } finally {
      if (mounted) setState(() => _isFetchingMoreProducts = false);
    }
  }

  Future<void> loadAllData(String merchantUid) async {
    setState(() => _isLoading = true);
    try {
      await _loadStores(merchantUid);
    } catch (e) {
      debugPrint("Error loading stores: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadStores(String merchantUid) async {
    Map<String, dynamic> value =
        await callCenter.getBusiness_with_id(merchantUid);
    if (value['message'] == "Data retrieved" && value['data'] != null) {
      Map<String, dynamic> data = value['data'];
      if (mounted) {
        setState(() {
          _stores.add(merchant_model.fromJson(data));
        });
      }
    }
  }

  // Clean Parsing Helpers
  String _getItemTitle(Map<String, dynamic> item) {
    if (item['product_name'] != null &&
        item['product_name'].toString().isNotEmpty) {
      return item['product_name'];
    }
    if (item['productName'] != null &&
        item['productName'].toString().isNotEmpty) {
      return item['productName'];
    }
    if (item['brand'] != null) {
      return "${item['brand']} ${item['model'] ?? ''}".trim();
    }
    if (item['land_location'] != null) return item['land_location'];
    if (item['roomLocation'] != null) return item['roomLocation'];
    return "Product Item";
  }

  double _getItemPrice(Map<String, dynamic> item) {
    if (item['product_price'] != null && item['product_price'] > 0) {
      return double.tryParse(item['product_price'].toString()) ?? 0.0;
    }
    if (item['roomPrice'] != null && item['roomPrice'] > 0) {
      return double.tryParse(item['roomPrice'].toString()) ?? 0.0;
    }
    if (item['landPrice'] != null && item['landPrice'] > 0) {
      return double.tryParse(item['landPrice'].toString()) ?? 0.0;
    }
    return 0.0;
  }

  // Unified Product Detail Routing Helper
  void _navigateToDetails(
      Map<String, dynamic> item, BuildContext context) async {
    await loadAllData(item['merchant_uid']);

    final category = item['SproductCategory'] ?? '';
    final List<String> subListOfVehicles = [
      'Buses and Microbuses',
      'Cars',
      'Heavy Equipment',
      'Motorbikes & Scooters',
      'Trucks & Trailers',
      'Vehicles & Accessories',
      'Watercraft * Boats'
    ];

    if (mCategories.sub_list_of_Art_Handmade.contains(category)) {
      if (Navigator.canPop(context)) {
        Navigator.of(context).pop();
      }

      Get.to(() => ProductDescriptionPage(
          arts: art_model.fromJson(item),
          product_key: 'art',
          vender: _stores[0],
          product_stream: productStream,
          userw: widget.userw));
    } else if (subListOfVehicles.contains(category)) {
      if (Navigator.canPop(context)) {
        Navigator.of(context).pop();
      }

      Get.to(() => ProductDescriptionPage(
          vehicle: car_model.fromJson(item),
          product_key: 'vehicle',
          vender: _stores[0],
          product_stream: productStream,
          userw: widget.userw));
    } else if (mCategories.sub_list_of_electronics.contains(category)) {
      if (Navigator.canPop(context)) {
        Navigator.of(context).pop();
      }

      Get.to(() => ProductDescriptionPage(
          electronic: electronic_model.fromJson(item),
          product_key: 'electronic',
          vender: _stores[0],
          product_stream: productStream,
          userw: widget.userw));
    } else if (mCategories.sub_list_of_Food_Beverages.contains(category)) {
      if (Navigator.canPop(context)) {
        Navigator.of(context).pop();
      }

      Get.to(() => ProductDescriptionPage(
          food: food_model.fromJson(item),
          product_key: 'food',
          vender: _stores[0],
          product_stream: productStream,
          userw: widget.userw));
    } else if (mCategories.sub_list_of_Musical_Instruments.contains(category)) {
      if (Navigator.canPop(context)) {
        Navigator.of(context).pop();
      }

      Get.to(() => ProductDescriptionPage(
          instruments: musical_instrument_model.fromJson(item),
          product_key: 'instruments',
          vender: _stores[0],
          product_stream: productStream,
          userw: widget.userw));
    } else if (mCategories.sub_list_of_Sports_Outdoors.contains(category)) {
      if (Navigator.canPop(context)) {
        Navigator.of(context).pop();
      }

      Get.to(() => ProductDescriptionPage(
          outdoor_sport: outdoor_model.fromJson(item),
          product_key: 'outdoor',
          vender: _stores[0],
          product_stream: productStream,
          userw: widget.userw));
    } else if (mCategories.sub_list_of_fashion.contains(category)) {
      if (Navigator.canPop(context)) {
        Navigator.of(context).pop();
      }

      Get.to(() => ProductDescriptionPage(
          product: product_model.fromJson(item),
          product_key: 'fashion',
          vender: _stores[0],
          product_stream: productStream,
          userw: widget.userw));
    } else if (mCategories.sub_list_of_Beauty_Health.contains(category)) {
      if (Navigator.canPop(context)) {
        Navigator.of(context).pop();
      }

      Get.to(() => ProductDescriptionPage(
          health_beauty: beauty_model.fromJson(item),
          product_key: 'beauty',
          vender: _stores[0],
          product_stream: productStream,
          userw: widget.userw));
    } else if (mCategories.sub_list_of_Home_Garden.contains(category)) {
      if (Navigator.canPop(context)) {
        Navigator.of(context).pop();
      }

      Get.to(() => ProductDescriptionPage(
          home_garden: garden_model.fromJson(item),
          product_key: 'home',
          vender: _stores[0],
          product_stream: productStream,
          userw: widget.userw));
    } else if (mCategories.sub_list_of_phones_and_tables.contains(category)) {
      if (Navigator.canPop(context)) {
        Navigator.of(context).pop();
      }

      Get.to(() => ProductDescriptionPage(
          phone_tablets: phone_and_tablet_model.fromJson(item),
          product_key: 'phone',
          vender: _stores[0],
          product_stream: productStream,
          userw: widget.userw));
    } else if (category == "land") {
      if (Navigator.canPop(context)) {
        Navigator.of(context).pop();
      }

      Get.to(() => ProductDescriptionPage(
          land: land_model.fromJson(item),
          product_key: 'land',
          vender: _stores[0],
          product_stream: productStream,
          userw: widget.userw));
    } else if (category == "room") {
      if (Navigator.canPop(context)) {
        Navigator.of(context).pop();
      }

      Get.to(() => ProductDescriptionPage(
          room: room_model.fromJson(item),
          product_key: 'room',
          vender: _stores[0],
          product_stream: productStream,
          userw: widget.userw));
    }
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          currentProductKey.toUpperCase(),
          style: const TextStyle(
              color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
        elevation: 0,
      ),
      drawer: _buildAppDrawer(context),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1200),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Column(
              children: [
                buildSearchBar(),
                Expanded(
                  child: initialLoadDone && product.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : product.isEmpty
                          ? const Center(
                              child: Text(
                                "No products found.",
                                style: TextStyle(
                                    color: Colors.grey,
                                    fontWeight: FontWeight.w500),
                              ),
                            )
                          : NotificationListener<ScrollNotification>(
                              onNotification: (ScrollNotification scrollInfo) {
                                if (!_isFetchingMoreProducts &&
                                    _hasMoreProducts &&
                                    scrollInfo.metrics.pixels ==
                                        scrollInfo.metrics.maxScrollExtent) {
                                  _textSearch.isNotEmpty
                                      ? getSearch()
                                      : loadAllData2();
                                }
                                return false;
                              },
                              child: GridView.builder(
                                controller: _scrollController,
                                padding: const EdgeInsets.only(bottom: 16),
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: size.width > 1200
                                      ? 4
                                      : size.width > 700
                                          ? 3
                                          : 2,
                                  mainAxisSpacing: 12,
                                  crossAxisSpacing: 12,
                                  childAspectRatio: 0.68,
                                ),
                                itemCount: product.length +
                                    (_isFetchingMoreProducts ? 1 : 0),
                                itemBuilder: (context, index) {
                                  if (index == product.length) {
                                    return const Center(
                                        child: CircularProgressIndicator());
                                  }
                                  return _buildProductCard(product[index]);
                                },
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

  // Modernized Product Item Card
  Widget _buildProductCard(Map<String, dynamic> item) {
    final title = _getItemTitle(item);
    final price = _getItemPrice(item);
    final category = item['SproductCategory'] ?? '';
    final isBooking =
        category == "vehicle" || category == "land" || category == "room";

    return InkWell(
      onTap: () {
        _showAlertDialog(context);
        _navigateToDetails(item, context);
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Section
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

            // Item Details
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
                        backgroundColor: isBooking
                            ? Colors.orange.shade800
                            : Colors.deepPurple,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () {
                        _showAlertDialog(context);
                        if (isBooking) {
                          if (widget.userw != null) {
                            if (Navigator.canPop(context))
                              Navigator.of(context).pop();

                            Get.to(() => BookAppointment(
                                  userw: widget.userw!,
                                  item: item,
                                  product_key: category,
                                ));
                          } else {
                            customSnackBar("Login Required",
                                "Login or register to proceed", Palette.error);
                            Get.to(() => const RegisterScreen());
                          }
                        } else {
                          if (widget.userw != null) {
                            final double qty =
                                (item['productQuantity'] ?? 10).toDouble();
                            _showQuantityDialog(
                              context,
                              qty,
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
                              category,
                              0,
                              item['color'] ?? '',
                              '',
                              item['merchant_uid'] ?? '',
                            );
                          } else {
                            customSnackBar("Login Required",
                                "Login or register to proceed", Palette.error);
                            Get.to(() => const RegisterScreen());
                          }
                        }
                      },
                      child: Text(
                        isBooking ? 'BOOK NOW' : 'ADD TO CART',
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Refactored Search Bar & Filter Button
  Widget buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: searchBarTec,
              onSubmitted: (value) {
                searchDebouncer.run(() {
                  if (value.isNotEmpty) {
                    setState(() {
                      _textSearch = value;
                      _currentProductPage = 1;
                      product.clear();
                      productStream.clear();
                    });
                    getSearch();
                  }
                });
              },
              decoration: InputDecoration(
                hintText: 'What are you looking for?',
                hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
                prefixIcon: const Icon(Icons.search_rounded,
                    color: Colors.deepPurple, size: 20),
                filled: true,
                fillColor: Colors.white,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide:
                      const BorderSide(color: Colors.deepPurple, width: 1.5),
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
              padding: const EdgeInsets.all(12),
            ),
            icon: const Icon(Icons.filter_alt_outlined,
                color: Colors.deepPurple, size: 22),
            onPressed: () => filter(context),
          ),
        ],
      ),
    );
  }

  // Side Drawer
  Widget _buildAppDrawer(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 48, 16, 16),
            color: Colors.deepPurple,
            child: const Text(
              "Categories",
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold),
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
          ),
        ],
      ),
    );
  }

  Future<void> _showAlertDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return LoadingView();
      },
    );
  }

  Widget _drawerTile(IconData icon, String title, String key) {
    final bool isSelected = currentProductKey == key;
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

  // Refactored Filter Dialog
  Future<void> filter(BuildContext context) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text("Filter by Price",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _minPriceController,
                      decoration: const InputDecoration(
                          labelText: 'Min Price', prefixText: 'GHS '),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _maxPriceController,
                      decoration: const InputDecoration(
                          labelText: 'Max Price', prefixText: 'GHS '),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              CustomButton(
                text: 'APPLY FILTER',
                onTap: () {
                  final maxP = double.tryParse(_maxPriceController.text) ??
                      double.infinity;
                  final minP = double.tryParse(_minPriceController.text) ?? 0.0;

                  setState(() {
                    product = productStream.where((element) {
                      final price = _getItemPrice(element);
                      return price >= minP && price <= maxP;
                    }).toList();
                  });
                  Get.back();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Refactored Quantity Dialog
  Future<void> _showQuantityDialog(
    BuildContext context,
    double quantity,
    List images,
    String productCode,
    String productName,
    double productPrice,
    String category,
    double productDeliveryFee,
    String productOrderedColor,
    String productOrderedSizes,
    String merchantUid,
  ) async {
    int selectedQuantity = 1;

    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: const Text("Select Quantity",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                  const SizedBox(height: 16),
                  CustomButton(
                    text: 'ADD TO CART',
                    onTap: () async {
                      if (widget.userw != null) {
                        cartItem_model cartItem = cartItem_model(
                          price: productPrice,
                          product_code: productCode,
                          user_id: widget.userw!.user_uid,
                          quantity: selectedQuantity,
                          productName: productName,
                          status: 'pending',
                          itemColor: productOrderedColor,
                          itemSize: productOrderedSizes,
                          merchant_uid: merchantUid,
                          produc_front_images: images[0],
                          produc_back_images: images[1],
                          produc_side_images: images[2],
                          agentCode: "",
                        );

                        Cart cart = Cart();
                        cart.addCartProduct(
                            cartItem, widget.userw!.authorization, "");
                        customSnackBar(
                            "Success", "Item added to cart", Palette.success);
                        Get.back();
                      } else {
                        customSnackBar(
                            "Error", "Please login to proceed!", Palette.error);
                        Get.to(() => const RegisterScreen());
                      }
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
