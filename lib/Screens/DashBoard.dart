import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:aflaosi/Screens/BidScreen.dart';
import 'package:aflaosi/Screens/auction_center_screen.dart';
import 'package:aflaosi/Screens/bookScreen.dart';
import 'package:aflaosi/Screens/buyersUploadScreen.dart';
import 'package:aflaosi/Screens/checkoutScreen.dart';
import 'package:aflaosi/Screens/contactUs.dart';
import 'package:aflaosi/Screens/find_store.dart';
import 'package:aflaosi/Screens/menuItems.dart';
import 'package:aflaosi/Screens/merchant_settings.dart';
import 'package:aflaosi/Screens/myAuctionedItem.dart';
import 'package:aflaosi/Screens/orderScreen.dart';
import 'package:aflaosi/Screens/products_whiteboard_screen.dart';
import 'package:aflaosi/Screens/recentChatScreen.dart';
import 'package:aflaosi/Screens/storeScreen.dart';
import 'package:aflaosi/Screens/myAuctionList.dart';
import 'package:aflaosi/Widgets/PendingPaymentsSection.dart';
import 'package:aflaosi/Widgets/UserBox.dart';
import 'package:aflaosi/Widgets/artWidget.dart';
import 'package:aflaosi/Widgets/custom_button.dart';
import 'package:aflaosi/Widgets/custom_snackbar.dart';
import 'package:aflaosi/Widgets/electronicWidget.dart';
import 'package:aflaosi/Widgets/fashionWidget.dart';
import 'package:aflaosi/Widgets/foodWidget.dart';
import 'package:aflaosi/Widgets/health_beautyWidget.dart';
import 'package:aflaosi/Widgets/home_gardenWidget.dart';
import 'package:aflaosi/Widgets/images_widget.dart';
import 'package:aflaosi/Widgets/instrumentsWidget.dart';
import 'package:aflaosi/Widgets/landWidget.dart';
import 'package:aflaosi/Widgets/loading_view.dart';
import 'package:aflaosi/Widgets/outdoor_sportWidget.dart';
import 'package:aflaosi/Widgets/phone_tabletsWidget.dart';
import 'package:aflaosi/Widgets/roomWidget.dart';
import 'package:aflaosi/Widgets/vehicleWidget.dart';
import 'package:aflaosi/authentication/register.dart';
import 'package:aflaosi/constants/categories.dart';
import 'package:aflaosi/controller/home_provider.dart';
import 'package:aflaosi/controller/user_provider.dart';
import 'package:aflaosi/inbox/inboxhome.dart';
import 'package:aflaosi/models/arts_model.dart';
import 'package:aflaosi/models/beauty_model.dart';
import 'package:aflaosi/models/car_model.dart';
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
import 'package:aflaosi/services/api_calls.dart';
import 'package:badges/badges.dart' as thBadge;
import 'package:aflaosi/theme/palette.dart';
import 'package:aflaosi/utils/debouncer.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:aflaosi/Screens/BlogFeedScreen.dart';

class HomePage extends StatefulWidget {
  static const String routeName = '/';
  static Route route() {
    return MaterialPageRoute(
      settings: const RouteSettings(name: routeName),
      builder: (_) => HomePage(),
    );
  }

  HomePage({super.key});
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  _HomePageState();
  //product models declarations

  List<art_model> arts = [];
  List<car_model> vehicle = [];
  List<electronic_model> electronic = [];
  List<food_model> food = [];
  List<land_model> land = [];
  List<musical_instrument_model> instruments = [];
  List<room_model> room = [];
  List<outdoor_model> outdoor_sport = [];
  List<product_model> fashion = [];
  List<beauty_model> health_beauty = [];
  List<garden_model> home_garden = [];
  List<phone_and_tablet_model> phone_tablets = [];
  bool _isLoading = true;
  List<Map<String, dynamic>> product_stream = [];
  final List<Map<String, dynamic>> _orders = [];
  List<dynamic> item = [];
  final List<Map<String, dynamic>> _stores = [];
  bool below = false;
  bool above = false;
  int counter_size = 0;
  int Ordercounter_size = 0;
  final List<Map<String, dynamic>> _products = [];
  call_api callCenter = call_api();
  List<Map<String, dynamic>> CartItem = [];

  final List<merchant_model> _storesAnnex = [];
  List<Map<String, dynamic>> inboxMessage = [];
  List<dynamic> pendingOrders = [];
  TextEditingController searchBarTec = TextEditingController();
  Debouncer searchDebouncer = Debouncer(milliseconds: 300);
  StreamController<bool> btnClearController = StreamController<bool>();
  String _textSearch = "";

  int _currentProductPage = 1;
  final int _productsPerPage = 4;
  final int _productsPerPage2 = 10;
  bool _isFetchingMoreProducts = false;
  bool _hasMoreProducts = true;
  String product_key = "fashion";
  categories_model mCategories = new categories_model();
  final _scrollController = ScrollController();
  bool _isInitialLoading = true;
  String fcmToken3 = "";

  @override
  void initState() {
    //get user
    _initializeDashboard();
    super.initState();
  }

  Future<void> getToken() async {
    try {
      String? token;
      final prefs = await SharedPreferences.getInstance();

      if (kIsWeb) {
        // Web version: Requires VAPID key
        token = await FirebaseMessaging.instance.getToken(
          vapidKey:
              'BCtzWU1TLUkVYav1TG-DKmx6gzKKTOVQPZx02zG48EV_C8eT3ImzGmfOwaTzS69zHh9QskFSbM29ASnbhuCtfHQ',
        );
      } else {
        // Android/iOS
        token = await FirebaseMessaging.instance.getToken();
      }

      if (token != null) {
        await prefs.setString('fcm_token', token);
      } else {
        print('FCM token is null');
      }
    } catch (e) {
      print('Error getting FCM token: $e');
    }
  }

  void switchCategory(String key, user_model? xuser) async {
    Get.to(() => ProductsWhiteboardScreen(
        userw: xuser,
        maxPrice: double.parse("0.0"),
        miniPrice: double.parse("0.0"),
        product_key: key));
  }

  getUser() async {
    final userProviderInstance = context.read<userProvider>();

    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('buyer');
    if (jsonString != null) {
      Map<String, dynamic> userx = jsonDecode(jsonString);
      user_model fallbackUser = user_model.fromJson(userx);
      userProviderInstance.updateUser(fallbackUser);
    }
  }

  Future<void> _launchWhatsApp(BuildContext context) async {
    // International format without the plus sign (+233201346402 -> 233201346402)
    final Uri whatsappUri = Uri.parse(
      'https://wa.me/233546343566?text=Hello%20Aflaosi%20Support,%20I%20need%20some%20help.',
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

  Future<void> fetchAllCategories() async {
    try {
      // 1. Fetch data from your Node.js backend
      final dynamic response = await callCenter.fetchGroupedProducts();

      // Cast it safely
      final Map<String, dynamic> value = Map<String, dynamic>.from(response);

      if (value['message'] == "Data retrieved" && value['categories'] != null) {
        Map<String, dynamic> categories =
            Map<String, dynamic>.from(value['categories']);
        // Map<String, dynamic> categories = value['categories'];

        // IMPORTANT: Clear the general stream once before refilling it
        product_stream.clear();

        // Define the Helper "Machine" to process each category
        void processCategory<T>(String key, List<T> list,
            T Function(Map<String, dynamic>) fromJson) {
          if (categories[key] != null && categories[key] is List) {
            list.clear(); // Clear old data
            //final rawList =List<Map<String, dynamic>>.from(categories[key]);
            final Iterable<Map<String, dynamic>> rawList =
                (categories[key] as List)
                    .map((item) => item as Map<String, dynamic>);

            if (mounted) {
              setState(() {
                list.addAll(rawList.map((e) => fromJson(e)).toList());
                product_stream.addAll(rawList);
              });
            }
          } else {
            list.clear(); // Still clear it so old data doesn't stick around
          }
        }

        // Clear specific lists before adding new data to prevent duplicates
        land.clear();
        phone_tablets.clear();
        food.clear();
        vehicle.clear();
        home_garden.clear();
        outdoor_sport.clear();
        instruments.clear();
        electronic.clear();
        fashion.clear();
        health_beauty.clear();
        arts.clear();
        room.clear();

        // USE the helper for every category defined in your model
        processCategory("land", land, land_model.fromJson);
        processCategory(
            "phone", phone_tablets, phone_and_tablet_model.fromJson);
        processCategory("food", food, food_model.fromJson);
        processCategory("vehicle", vehicle, car_model.fromJson);
        processCategory("home", home_garden, garden_model.fromJson);
        processCategory("outdoor", outdoor_sport, outdoor_model.fromJson);
        processCategory(
            "instruments", instruments, musical_instrument_model.fromJson);
        processCategory("electronics", electronic, electronic_model.fromJson);
        processCategory("fashion", fashion, product_model.fromJson);
        processCategory("beauty", health_beauty, beauty_model.fromJson);
        processCategory("art", arts, art_model.fromJson);
        processCategory("room", room, room_model.fromJson);
      }
    } catch (e) {
      print("Error fetching grouped data: $e");
      if (mounted) {
        setState(() => _isFetchingMoreProducts = false);
      }
      customSnackBar(
          "Sync Error", "Could not refresh the marketplace.", Palette.error);
    }
  } //get products instruments

  Future<void> getOutdoor() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;
    Map<String, dynamic> value = await callCenter.getProductx(
        _currentProductPage,
        _productsPerPage,
        mCategories.sub_list_of_Sports_Outdoors);
    if (value['message'] == "Data retrieved" && value['data'] != null) {
      List data = value['data'];
      final newItems = data.cast<Map<String, dynamic>>();
      final List<outdoor_model> newModels =
          newItems.map((e) => outdoor_model.fromJson(e)).toList();
      if (mounted) {
        setState(() {
          product_stream.addAll(newItems);
          outdoor_sport.addAll(newModels);
        });
      }
    } else {
      //setState(() => _isFetchingMoreProducts = false);
    }
  }

  List<Map<String, dynamic>> bids = [];

  Future<void> getBids(String auction_code) async {
    final user = context.read<userProvider>().currentUser;
    if (user == null) return;
    Map<String, dynamic> value =
        await callCenter.getBid(auction_code, user!.authorization);

    if (value['message'] == "Bids retrieved") {
      List<dynamic> data = value['data'];
      for (var bid in data.reversed) {
        Map<String, dynamic> newBid = {
          "id": bid['id'],
          "auction_code": bid['auction_code'],
          "bidder_id": bid['bidder_uid'],
          "bidder_name": bid['bidder_name'],
          "price": double.parse(bid['price'].toString()),
          "store_image": jsonDecode(bid['store_image']),
        };
        bids.insert(0, newBid);
      }
    }
  }

//get instrument
  Future<void> getinstruments() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;
    Map<String, dynamic> value = await callCenter.getProductx(
        _currentProductPage,
        _productsPerPage,
        mCategories.get_main_Musical_Instruments());
    if (value['message'] == "Data retrieved" && value['data'] != null) {
      List data = value['data'];
      final newItems = data.cast<Map<String, dynamic>>();
      final List<musical_instrument_model> newModels =
          newItems.map((e) => musical_instrument_model.fromJson(e)).toList();
      if (mounted) {
        setState(() {
          product_stream.addAll(newItems);
          instruments.addAll(newModels);
        });
      }
    } else {
      //setState(() => _isFetchingMoreProducts = false);
    }
  }

// electronic
  Future<void> getElectronic() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;
    Map<String, dynamic> value = await callCenter.getProductx(
        _currentProductPage,
        _productsPerPage,
        mCategories.sub_list_of_electronics);
    if (value['message'] == "Data retrieved" && value['data'] != null) {
      List data = value['data'];
      final newItems = data.cast<Map<String, dynamic>>();
      final List<electronic_model> newModels =
          newItems.map((e) => electronic_model.fromJson(e)).toList();
      if (mounted) {
        setState(() {
          product_stream.addAll(newItems);
          electronic.addAll(newModels);
        });
      }
    } else {
      //setState(() => _isFetchingMoreProducts = false);
    }
  }

//home
  Future<void> getHome() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;

    Map<String, dynamic> value = await callCenter.getProductx(
        _currentProductPage,
        _productsPerPage,
        mCategories.sub_list_of_Home_Garden);

    if (value['message'] == "Data retrieved" && value['data'] != null) {
      List data = value['data'];
      final newItems = data.cast<Map<String, dynamic>>();
      final List<garden_model> newModels =
          newItems.map((e) => garden_model.fromJson(e)).toList();
      if (mounted) {
        setState(() {
          product_stream.addAll(newItems);
          home_garden.addAll(newModels);
        });
      }
    } else {
      //setState(() => _isFetchingMoreProducts = false);
    }
  }

//beauty
  Future<void> getbeauty() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;

    Map<String, dynamic> value = await callCenter.getProductx(
        _currentProductPage,
        _productsPerPage,
        mCategories.sub_list_of_Beauty_Health);

    if (value['message'] == "Data retrieved" && value['data'] != null) {
      List data = value['data'];
      final newItems = data.cast<Map<String, dynamic>>();
      final List<beauty_model> newModels =
          newItems.map((e) => beauty_model.fromJson(e)).toList();
      if (mounted) {
        setState(() {
          product_stream.addAll(newItems);
          health_beauty.addAll(newModels);
        });
      }
    } else {
      //setState(() => _isFetchingMoreProducts = false);
    }
  }

//arts
  Future<void> getArt() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;

    Map<String, dynamic> value = await callCenter.getProductx(
        _currentProductPage,
        _productsPerPage,
        mCategories.sub_list_of_Art_Handmade);
    if (value['message'] == "Data retrieved" && value['data'] != null) {
      List data = value['data'];
      final newItems = data.cast<Map<String, dynamic>>();
      final List<art_model> newModels =
          newItems.map((e) => art_model.fromJson(e)).toList();
      if (mounted) {
        setState(() {
          product_stream.addAll(newItems);
          arts.addAll(newModels);
        });
      }
    } else {
      //setState(() => _isFetchingMoreProducts = false);
    }
  }

//fashion
  Future<void> getFashion() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;

    Map<String, dynamic> value = await callCenter.getProductx(
        _currentProductPage, _productsPerPage, mCategories.sub_list_of_fashion);

    if (value['message'] == "Data retrieved" && value['data'] != null) {
      List data = value['data'];
      final newItems = data.cast<Map<String, dynamic>>();
      final List<product_model> newModels =
          newItems.map((e) => product_model.fromJson(e)).toList();
      if (mounted) {
        setState(() {
          product_stream.addAll(newItems);
          fashion.addAll(newModels);
        });
      }
    } else {
      // setState(() => _isFetchingMoreProducts = false);
    }
  }

  //get food
  Future<void> getFood() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;

    Map<String, dynamic> value =
        await callCenter.getFoodX(_currentProductPage, _productsPerPage);

    if (value['message'] == "Data retrieved" && value['data'] != null) {
      List data = value['data'];
      final newItems = data.cast<Map<String, dynamic>>();
      final List<food_model> newModels =
          newItems.map((e) => food_model.fromJson(e)).toList();
      if (mounted) {
        setState(() {
          product_stream.addAll(newItems);
          food.addAll(newModels);
        });
      }
    } else {
      //setState(() => _isFetchingMoreProducts = false);
    }
  }

  //get food
  Future<void> getItem(String authorization) async {
    call_api callCenter = call_api();
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;

    Map<String, dynamic> value = await callCenter.getAllAuctions(
        authorization, _currentProductPage, _productsPerPage);

    if (value['message'] == "Auction Item retrieved" && value['data'] != null) {
      List data = value['data'];
      final newItems = data.cast<Map<String, dynamic>>();
      setState(() {
        item.addAll(newItems);
      });
    } else {
      //setState(() => _isFetchingMoreProducts = false);
    }
  }

  //get Vehicle
  Future<void> getVehicle() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;

    Map<String, dynamic> value =
        await callCenter.getVehicleX(_currentProductPage, _productsPerPage);

    if (value['message'] == "Data retrieved" && value['data'] != null) {
      List data = value['data'];
      final newItems = data.cast<Map<String, dynamic>>();
      final List<car_model> newModels =
          newItems.map((e) => car_model.fromJson(e)).toList();
      if (mounted) {
        setState(() {
          product_stream.addAll(newItems);
          vehicle.addAll(newModels);
        });
      }
    } else {
      // setState(() => _isFetchingMoreProducts = false);
    }
  }

  //get phone
  Future<void> getPhone() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;
    Map<String, dynamic> value =
        await callCenter.getPhoneX(_currentProductPage, _productsPerPage);
    if (value['message'] == "Data retrieved" && value['data'] != null) {
      List data = value['data'];
      final newItems = data.cast<Map<String, dynamic>>();
      final List<phone_and_tablet_model> newModels =
          newItems.map((e) => phone_and_tablet_model.fromJson(e)).toList();
      if (mounted) {
        setState(() {
          product_stream.addAll(newItems);
          phone_tablets.addAll(newModels);
        });
      }
    } else {
      // customSnackBar("message failed","${value['message']}",Palette.success);

      //setState(() => _isFetchingMoreProducts = false);
    }
  }

  //get land
  Future<void> getLand() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;

    Map<String, dynamic> value =
        await callCenter.getLandX(_currentProductPage, _productsPerPage);

    if (value['message'] == "Data retrieved" && value['data'] != null) {
      List data = value['data'];
      final newItems = data.cast<Map<String, dynamic>>();
      final List<land_model> newModels =
          newItems.map((e) => land_model.fromJson(e)).toList();
      if (mounted) {
        setState(() {
          product_stream.addAll(newItems);
          land.addAll(newModels);
        });
      }
    } else {
      //setState(() => _isFetchingMoreProducts = false);
    }
  }

  //get room
  Future<void> getRoom() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;

    Map<String, dynamic> value =
        await callCenter.getRoomX(_currentProductPage, _productsPerPage);

    if (value['message'] == "Data retrieved" && value['data'] != null) {
      List data = value['data'];
      final newItems = data.cast<Map<String, dynamic>>();
      final List<room_model> newModels =
          newItems.map((e) => room_model.fromJson(e)).toList();
      if (mounted) {
        setState(() {
          product_stream.addAll(newItems);
          room.addAll(newModels);
        });
      }
    } else {
      //setState(() => _isFetchingMoreProducts = false);
    }
  }

  //get user cart have not been invoke yet
  getUserCart(String userId) async {
    Map<String, dynamic> value = await callCenter.getCart(userId);
    if (value['message'] == "Data retrieved") {
      value['data'].forEach((element) {
        setState(() {
          CartItem.add(element);
        });
      });
    }
  }

  Future<void> _loadStores() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;
    Map<String, dynamic> value =
        await callCenter.getBusinessX(_currentProductPage, _productsPerPage2);

    if (value['message'] == "Data retrieved" && value['data'] != null) {
      List data = value['data'];
      if (data.length > 0) {
        final newItems = data.cast<Map<String, dynamic>>();
        final List<merchant_model> newModels =
            newItems.map((e) => merchant_model.fromJson(e)).toList();
        setState(() {
          _storesAnnex.addAll(newModels);
          _stores.addAll(newItems);
        });
      }
    } else {
      // setState(() => _isFetchingMoreProducts = false);
    }
  }

  //this function will load list of current users orders
  _loadUserOrders(user_model currentUser) async {
    Map<String, dynamic> value = await callCenter.getOrderX(
        currentUser.user_uid, currentUser.authorization);
    if (value['message'] == "Data retrieved" && value['data'] != null) {
      List data = value['data'];
      final newItems = data.cast<Map<String, dynamic>>();
      setState(() {
        _orders.addAll(newItems);
      });
    }
  }

  _getInbox(user_model currentUser) async {
    Map<String, dynamic> value = await callCenter.getInbox(
        currentUser.user_uid, currentUser.authorization);
    if (value['message'] == "Inbox retrieved") {
      value['data'].forEach((element) {
        setState(() {
          inboxMessage.add(element);
        });
      });
    }
  }

  getPendingPayment(user_model currentUser) async {
    Map<String, dynamic> value = await callCenter.getPendingPayments(
        currentUser.authorization, currentUser.user_uid);
    if (value['message'] == "Retrieved" && value['data'] == []) {
      value['data'].forEach((element) {
        setState(() {
          pendingOrders.add(element);
        });
      });
    }
  }

  Future<void> _initializeDashboard() async {
    final prefs = await SharedPreferences.getInstance();
    print("STAMP 1: Dashboard Init Started");
    await getUser();

    print("STAMP 2: Attempting API Calls...");
    try {
      await fetchAllCategories();
      print("STAMP 3: Categories Fetched");
      await checkUser();
      await _loadStores();
      prefs.getString('fcm_token') != null
          ? await getToken()
          : print(" FCM token found in SharedPreferences");
    } catch (e) {
      print("STAMP ERROR: $e");
    }

    if (mounted) {
      setState(() {
        _isInitialLoading = false;
        print("STAMP 4: Loading Finished");
      });
    }
  }

  Future<void> loadAllData() async {
    setState(() {
      _isFetchingMoreProducts = false;
    });
    getFood();
    getFashion();
    getPhone();
    getElectronic();
    getbeauty();
    getOutdoor();
    getHome();
    getRoom();
    getinstruments();
    getLand();
    getVehicle();
    getArt();
  }

  Future<void> checkUser() async {
    final currentUser = context.read<userProvider>().currentUser;
    if (currentUser != null) {
      await _loadUserOrders(currentUser);
      await getUserCart(currentUser!.user_uid);
      await getItem(currentUser!.authorization);
      await _getInbox(currentUser);
      await getPendingPayment(currentUser!);
    }
  }

  final TextEditingController _searchController = TextEditingController();
  String search_word = "";
  @override
  Widget build(BuildContext context) {
    final user = context.watch<userProvider>().currentUser;
    Size size = MediaQuery.of(context).size;
    // 4. IMPROVED: Better loading UX
    if (_isInitialLoading) {
      return const Scaffold(body: LoadingView());
    }
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('AFLAOSI',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          thBadge.Badge(
            position: thBadge.BadgePosition.topEnd(top: 10, end: 10),
            badgeContent: Text("${CartItem.length}",
                style: const TextStyle(color: Colors.black)),
            child: IconButton(
              icon: const Icon(
                Icons.shopping_cart,
                color: Colors.red,
              ),
              onPressed: () {
                if (user != null) {
                  Get.to(() => CheckoutScreen(userX: user!));
                } else {
                  customSnackBar("Login Required ",
                      "Login or register to processed", Palette.error);
                  Get.to(() => const RegisterScreen());
                }
              },
            ),
          ),
          thBadge.Badge(
            position: thBadge.BadgePosition.topEnd(top: 10, end: 10),
            badgeContent: Text("${_orders.length}",
                style: const TextStyle(color: Colors.black)),
            child: IconButton(
              icon: const Icon(
                Icons.shopping_bag,
                color: Colors.red,
              ),
              onPressed: () {
                //this logic should take user to checkout page
                if (user != null) {
                  Get.to(() => OrderListScreen(user: user!));
                } else {
                  customSnackBar("Login Required ",
                      "Login or register to processed", Palette.error);
                  Get.to(() => const RegisterScreen());
                }
              },
            ),
          ),
          thBadge.Badge(
            position: thBadge.BadgePosition.topEnd(top: 10, end: 10),
            badgeContent: Text(
                "${inboxMessage.where((element) => element['status'] != "read").length}",
                style: const TextStyle(color: Colors.black)),
            child: IconButton(
              icon: const Icon(
                Icons.message,
                color: Colors.red,
              ),
              onPressed: () {
                //this logic should take user to checkout page
                if (user != null) {
                  Get.to(() =>
                      InboxMain(user: user!, inboxMessages: inboxMessage));
                } else {
                  customSnackBar("Login Required ",
                      "Login or register to processed", Palette.error);
                  Get.to(() => const RegisterScreen());
                }
              },
            ),
          ),
        ],
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(12)),
        ),
      ),
      drawer: _buildAppDrawer(context, user),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(
              left: size.width > 1200 ? size.width * 0.08 : 12,
              right: size.width > 1200 ? size.width * 0.08 : 12,
              top: 16,
              bottom: 16),
          child: SizedBox(
            width: size.width > 1200 ? size.width * 0.84 : size.width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _isFetchingMoreProducts ? const SizedBox.shrink() : MenuItems(),
                const SizedBox(
                  height: 10,
                ),
                _isFetchingMoreProducts
                    ? const SizedBox.shrink()
                    : buildSearchBar(context, user),
                _isFetchingMoreProducts
                    ? const LoadingView()
                    : _buildRecentUsers(context, user),
                pendingOrders.length > 0 && user != null
                    ? PendingPaymentsSection(
                        pendingOrders: pendingOrders,
                        authorizationToken: user.authorization,
                        user: user,
                      )
                    : SizedBox.shrink(),
                auctionFeed(context, user),
                foodW(
                  food: food,
                  vender: _storesAnnex,
                  product_stream: product_stream,
                  userw: user,
                ),
                fashionW(
                  fashion: fashion,
                  vender: _storesAnnex,
                  product_stream: product_stream,
                  userw: user,
                ),
                phone_tabletsW(
                  phone_tablets: phone_tablets,
                  vender: _storesAnnex,
                  product_stream: product_stream,
                  userw: user,
                ),
                electronicW(
                  electronic: electronic,
                  vender: _storesAnnex,
                  product_stream: product_stream,
                  userw: user,
                ),
                beauty_modelW(
                  health_beauty_a: health_beauty,
                  vender: _storesAnnex,
                  product_stream: product_stream,
                  userw: user,
                ),
                outdoor_sportW(
                  outdoor_sport: outdoor_sport,
                  vender: _storesAnnex,
                  product_stream: product_stream,
                  userw: user,
                ),
                homeW(
                  home_garden: home_garden,
                  vender: _storesAnnex,
                  product_stream: product_stream,
                  userw: user,
                ),
                roomW(
                  room: room,
                  vender: _storesAnnex,
                  product_stream: product_stream,
                  userw: user,
                ),
                InstrumentW(
                  instruments: instruments,
                  vender: _storesAnnex,
                  product_stream: product_stream,
                  userw: user,
                ),
                landW(
                  land: land,
                  vender: _storesAnnex,
                  product_stream: product_stream,
                  userw: user,
                ),
                vehicleW(
                  vehicle: vehicle,
                  vender: _storesAnnex,
                  product_stream: product_stream,
                  userw: user,
                ),
                artW(
                  art: arts,
                  vender: _storesAnnex,
                  product_stream: product_stream,
                  userw: user,
                ),
                SizedBox(height: 20),
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        child: Column(children: [
                          Text(
                            'Aflaosi Headquarters',
                            style: TextStyle(fontSize: 10, color: Colors.black),
                          ),
                          Text(
                            'Torgbui Sedro Avenue,',
                            style: TextStyle(fontSize: 10, color: Colors.black),
                          ),
                          Text(
                            'Viepe, Volta Region',
                            style: TextStyle(fontSize: 10, color: Colors.black),
                          ),
                        ]),
                      ),
                      InkWell(
                        onTap: () {
                          Get.to(() => contact());
                        },
                        child: Container(
                          child: Column(children: [
                            Text(
                              'Contact Us',
                              style:
                                  TextStyle(fontSize: 10, color: Colors.black),
                            ),
                            Text('Email: support@aflaosi.com',
                                style: TextStyle(
                                    fontSize: 10, color: Colors.black)),
                            Text('Phone: +233 54 634 3566',
                                style: TextStyle(
                                    fontSize: 10, color: Colors.black)),
                          ]),
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          Get.to(() => BlogFeedScreen());
                        },
                        child: Container(
                          child: Text(
                            'Blogs',
                            style: TextStyle(fontSize: 10, color: Colors.black),
                          ),
                        ),
                      ),
                    ]),
                SizedBox(height: 40),
                Center(
                  child: Text('© 2026 Aflaosi. All rights reserved.',
                      style: TextStyle(fontSize: 10, color: Colors.black)),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        elevation: 8,
        backgroundColor: Colors.deepPurple,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          if (index == 0) {
            //go to messages page or screen
            if (user != null) {
              Get.to(() => BookScreen(
                    user: user!,
                  ));
            } else {
              customSnackBar("Login Required ",
                  "Login or register to processed", Palette.error);
              Get.to(() => const RegisterScreen());
            }
          }
          if (index == 1) {
            //go to messages page or screen
            if (user != null) {
              Get.to(() => followers(
                    user: user!,
                  ));
            } else {
              customSnackBar("Login Required ",
                  "Login or register to processed", Palette.error);
              Get.to(() => const RegisterScreen());
            }
          }
          if (index == 2) {
            if (user != null) {
              Get.to(() => OrderListScreen(user: user!));
            } else {
              customSnackBar("Login Required ",
                  "Login or register to processed", Palette.error);
              Get.to(() => const RegisterScreen());
            }
          }
          if (index == 3) {
            if (user != null) {
              Get.to(() => auctionHome(
                    vendor: user!,
                  ));
            } else {
              customSnackBar("Login Required ",
                  "Login or register to processed", Palette.error);
              Get.to(() => const RegisterScreen());
            }
          }
          if (index == 4) {
            if (user != null) {
              Get.to(() => ProfileSettingsScreen(
                    user: user!,
                  ));
            } else {
              customSnackBar("Login Required ",
                  "Login or register to processed", Palette.error);
              Get.to(() => const RegisterScreen());
            }
          }
        },
        items: const [
          BottomNavigationBarItem(
              icon: Icon(
                Icons.book,
                color: Colors.white,
              ),
              label: "BOOKINGS",
              tooltip: "BOOKINGS"),
          BottomNavigationBarItem(
              icon: Icon(
                Icons.chat,
                color: Colors.white,
              ),
              label: "CHAT",
              tooltip: "CHAT"),
          BottomNavigationBarItem(
              icon: Icon(
                Icons.shopping_bag,
                color: Colors.white,
              ),
              label: "ORDERS",
              tooltip: "ORDERS"),
          BottomNavigationBarItem(
              icon: Icon(
                Icons.add,
                color: Colors.white,
              ),
              label: "WANTS",
              tooltip: "Tell us what you want"),
          BottomNavigationBarItem(
              icon: Icon(
                Icons.settings,
                color: Colors.white,
              ),
              label: "SETTINGS",
              tooltip: "SETTINGS"),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _launchWhatsApp(context),
        backgroundColor: Colors.deepPurple, // Aligns with your accent color
        foregroundColor: Colors.white,
        tooltip: 'Chat on WhatsApp',
        child: const Icon(Icons.chat), // Use your preferred chat icon
      ),
    );
  }

  // Side Drawer
  Widget _buildAppDrawer(BuildContext context, user_model? xuser) {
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
                _drawerTile(Icons.checkroom, "Fashion", "fashion", xuser),
                _drawerTile(
                    Icons.restaurant, "Food & Beverages", "food", xuser),
                _drawerTile(Icons.spa, "Beauty & Health", "beauty", xuser),
                _drawerTile(Icons.chair, "Home & Garden", "home", xuser),
                _drawerTile(
                    Icons.phone_android, "Phone & Tablets", "phone", xuser),
                _drawerTile(Icons.electrical_services, "Electronics",
                    "electronic", xuser),
                _drawerTile(Icons.landscape, "Lands", "land", xuser),
                _drawerTile(Icons.king_bed, "Rooms", "room", xuser),
                _drawerTile(Icons.directions_car, "Vehicles", "vehicle", xuser),
                _drawerTile(
                    Icons.sports_soccer, "Sports & Outdoor", "outdoor", xuser),
                _drawerTile(Icons.music_note, "Musical Instruments",
                    "instruments", xuser),
                _drawerTile(Icons.palette, "Arts & Handmade", "art", xuser),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawerTile(
      IconData icon, String title, String key, user_model? xuser) {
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
        Get.to(() => ProductsWhiteboardScreen(
            userw: xuser,
            maxPrice: double.parse("0.0"),
            miniPrice: double.parse("0.0"),
            product_key: key));

        //switchCategory(key, xuser);
        // Navigator.pop(context);
      },
    );
  }

  //recent user
  Widget _buildRecentUsers(BuildContext context, user_model? xuser) {
    // final currentUser = context.read<userProvider>().currentUser;
    var usersa = _storesAnnex.map(
      (e) => Padding(
          padding: const EdgeInsets.only(right: 15),
          child: GestureDetector(
              onTap: () {
                Get.to(() => storesHomePage(
                      user: xuser,
                      storeModel: e,
                    ));
              },
              child: UserBox(user: e))),
    );
    return _storesAnnex.isEmpty
        ? const SizedBox.shrink()
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('BUSINESSES',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple),
                  textAlign: TextAlign.right),
              Scrollbar(
                thumbVisibility: true,
                controller: _scrollController,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(
                            height: 20,
                          ),
                          Row(
                            children: [
                              Padding(
                                  padding: const EdgeInsets.only(right: 15),
                                  child: Row(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.all(16.0),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 10,
                                          ),
                                          decoration: BoxDecoration(
                                            color:
                                                Colors.white.withOpacity(0.8),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black
                                                    .withOpacity(0.1),
                                                blurRadius: 8,
                                                offset: const Offset(0, 4),
                                              ),
                                            ],
                                          ),
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: [
                                              const Text(
                                                'Haven\'t found what you want?',
                                                style: TextStyle(
                                                    fontSize: 18,
                                                    fontWeight:
                                                        FontWeight.bold),
                                              ),
                                              const SizedBox(height: 10),
                                              const Text('Tell us about it!'),
                                              const SizedBox(height: 16),
                                              GestureDetector(
                                                onTap: () {
                                                  if (xuser != null) {
                                                    Get.to(() => auctionHome(
                                                        vendor: xuser!));
                                                  } else {
                                                    customSnackBar(
                                                        "Login Require ",
                                                        "Login or register to processed",
                                                        Palette.error);
                                                    Get.offAll(() =>
                                                        const RegisterScreen());
                                                  }
                                                },
                                                child: const Text(
                                                  'Tell Us Now',
                                                  style: TextStyle(
                                                      color: Colors.deepPurple),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      _buildSearchBox(),
                                    ],
                                  )),
                              ...usersa,
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
  }

  Widget _buildSearchBox() {
    final currentUser = context.read<userProvider>().currentUser;
    return GestureDetector(
      onTap: () {
        if (currentUser != null) {
          Get.to(() => Stores_avail(
                user: currentUser,
                storesAnnex: _storesAnnex,
              ));
        } else {
          customSnackBar("Login Require ", "Login or register to processed",
              Palette.error);
          Get.to(() => const RegisterScreen());
        }
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.search, color: Colors.deepPurple),
          ),
          const SizedBox(
            height: 8,
          ),
          const Text(
            "Find Business",
            style: TextStyle(fontWeight: FontWeight.w500),
          )
        ],
      ),
    );
  }

  Widget auctionFeed(BuildContext context, user_model? currentUser) {
    // final currentUser = context.read<userProvider>().currentUser;
    if (currentUser == null) return const SizedBox.shrink();
    Size size = MediaQuery.of(context).size;

    if (item.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.0, vertical: 10.0),
          child: Text(
            'ONGOING AUCTION',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: item.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: size.width > 1500
                ? 4
                : size.width <= 1500 && size.width > 1000
                    ? 3
                    : 2,
            childAspectRatio: 0.2, // Adjust this magic number
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            mainAxisExtent: size.width > 1500
                ? 350
                : size.width <= 1500 && size.width > 1000
                    ? 350
                    : 350,
          ),
          itemBuilder: (context, index) {
            final e = item[index];
            return GestureDetector(
              onTap: () async {
                await getBids(e['auction_code']);
                Get.to(() =>
                    BidScreen(item: e, merchant: currentUser!, bids: bids));
              },
              child: Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Image Animation
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: ImageAnimation(imageUrls: [
                            base64Decode(e['produc_front_images']),
                            base64Decode(e['produc_back_images']),
                            base64Decode(e['produc_side_images'])
                          ]),
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Item Name
                      Text(
                        "${e['item_name']} ",
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.deepPurple,
                          height: 1.1,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      // Price
                      Text(
                        "GHS${(double.tryParse("${e['auctionPrice']}") ?? 0.0).toStringAsFixed(2)}",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const Text(
                        "Starting Bid",
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                      const SizedBox(height: 8),
                      // Bid Button
                      SizedBox(
                        width: double.infinity,
                        height: 38,
                        child: CustomButton(
                          text: 'Bid Now',
                          onTap: () async {
                            await getBids(e['auction_code']);
                            Get.to(() => BidScreen(
                                item: e, merchant: currentUser!, bids: bids));
                          },
                        ),
                      )
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        Center(
          child: CustomButton(
            text: 'VIEW MORE',
            onTap: () {
              Get.to(() => AuctionCenterScreen(merchant: currentUser!));
            },
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget buildSearchBar(BuildContext context, user_model? xuser) {
    final currentUser = context.read<userProvider>().currentUser;
    return Row(
      children: [
        Flexible(
          fit: FlexFit.loose,
          child: TextFormField(
            autocorrect: true,
            textInputAction: TextInputAction.done,
            controller: searchBarTec,
            onFieldSubmitted: (value) {
              searchDebouncer.run(() {
                if (value.isNotEmpty) {
                  setState(() {
                    _textSearch = value;
                  });
                  Get.to(() => ProductsWhiteboardScreen(
                      userw: xuser,
                      maxPrice: double.parse("0.0"),
                      miniPrice: double.parse("0.0"),
                      searchWord: value,
                      product_key: "phone"));
                } else {
                  setState(() {
                    _textSearch = "";
                  });
                }
              });
            },
            decoration: InputDecoration(
              prefixIcon:
                  const Icon(Icons.search_rounded, color: Colors.deepPurple),
              labelText: 'What are you looking for?',
              contentPadding: const EdgeInsets.fromLTRB(20, 15, 20, 15),
              hintText: "What are you looking for?",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
