import 'dart:async';
import 'dart:io';
import 'package:aflaosi/Screens/storeScreen.dart';
import 'package:aflaosi/Widgets/cartAnnes.dart';
import 'package:aflaosi/Widgets/loading_view.dart';
import 'package:aflaosi/constants/categories.dart';
import 'package:aflaosi/controller/home_provider.dart';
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
import 'package:aflaosi/utils/debouncer.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

class Stores_avail extends StatefulWidget {
  final user_model? user;
  List<merchant_model> storesAnnex;
  Stores_avail({Key? key, required this.user, required this.storesAnnex});
  @override
  State createState() => StoresState(user: user, storesAnnex: storesAnnex);
}

class StoresState extends State<Stores_avail> {
  final user_model? user;
  List<merchant_model> storesAnnex;

  StoresState({Key? key, required this.user, required this.storesAnnex});

  final FirebaseMessaging firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  FirebaseAuth auth = FirebaseAuth.instance;

  String _textSearch = "";
  bool isLoading = false;
  String currentUserId = "";
  late StoreProvider homeProvider;
  Debouncer searchDebouncer = Debouncer(milliseconds: 300);
  StreamController<bool> btnClearController = StreamController<bool>();
  TextEditingController searchBarTec = TextEditingController();

  call_api callCenter = call_api();
  List<merchant_model> storesAnnex2 = [];

  int _currentProductPage = 1;
  final int _productsPerPage = 10;
  bool _isFetchingMoreProducts = false;
  bool _hasMoreProducts = true;
  final _scrollController = ScrollController();

  int total_visitor = 1;
  int total_orders = 1;
  int total_whatsapp = 1;
  int total_chat = 1;

  @override
  void initState() {
    super.initState();
    // Initialize local list with constructor items
    storesAnnex2 = List<merchant_model>.from(storesAnnex);
  }

  Future<void> loadAllData() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;

    setState(() => _isFetchingMoreProducts = true);

    try {
      await _loadStores();
    } catch (e) {
      print("Error loading data: $e");
    } finally {
      if (mounted) {
        setState(() => _isFetchingMoreProducts = false);
      }
    }
  }

  Future<void> _loadStores() async {
    Map<String, dynamic> value = await callCenter.getBusinessXO(
        _textSearch, _currentProductPage, _productsPerPage);

    if (value['message'] == "Data retrieved" && value['data'] != null) {
      List data = value['data'];
      if (data.isNotEmpty) {
        List<merchant_model> newStores = data
            .cast<Map<String, dynamic>>()
            .map((element) => merchant_model.fromJson(element))
            .toList();

        setState(() {
          storesAnnex2.addAll(newStores);

          // Check pagination bounds
          if (value['pagination'] != null &&
              value['pagination']['totalPages'] <= _currentProductPage) {
            _hasMoreProducts = false;
          } else {
            _currentProductPage++;
          }
        });
      } else {
        setState(() {
          _hasMoreProducts = false;
        });
      }
    }
  }

  @override
  void dispose() {
    btnClearController.close();
    _scrollController.dispose();
    searchBarTec.dispose();
    super.dispose();
  }

  void registerNotification() {
    firebaseMessaging.requestPermission();
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.notification != null) {
        showNotification(message.notification!);
      }
    });
  }

  void configLocalNotification() {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings();

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );

    flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (response.payload != null) {
          // Handle notification click routing here
        }
      },
    );
  }

  void showNotification(RemoteNotification remoteNotification) async {
    await flutterLocalNotificationsPlugin.show(
      id: 0,
      title: remoteNotification.title,
      body: remoteNotification.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          "aflaosi_general",
          "aflaosi",
          channelDescription: "General notifications for aflaosi",
          icon: 'launch_background',
          importance: Importance.max,
          priority: Priority.high,
          ticker: 'ticker',
        ),
      ),
      payload: null,
    );
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 4,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Get.back();
          },
        ),
        title: const Text(
          "BUSINESSES",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(8)),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.only(
            left: kIsWeb ? size.width * 0.1 : 0,
            right: kIsWeb ? size.width * 0.1 : 0),
        child: SizedBox(
          width: size.width > 1200 ? size.width * 0.8 : size.width,
          child: Column(
            children: [
              buildSearchBar(),
              const SizedBox(height: 8),
              Expanded(
                child: NotificationListener<ScrollNotification>(
                  onNotification: (ScrollNotification scrollInfo) {
                    if (!_isFetchingMoreProducts &&
                        _hasMoreProducts &&
                        scrollInfo.metrics.pixels >=
                            scrollInfo.metrics.maxScrollExtent - 200) {
                      loadAllData();
                    }
                    return false;
                  },
                  child: Scrollbar(
                    thumbVisibility: true,
                    controller: _scrollController,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(10),
                      itemCount: storesAnnex2.length +
                          (_isFetchingMoreProducts ? 1 : 0),
                      controller: _scrollController,
                      itemBuilder: (context, index) {
                        if (index == storesAnnex2.length) {
                          return const LoadingView();
                        }
                        return buildItem(
                          context,
                          storesAnnex2[index],
                          total_visitor,
                          total_orders,
                          total_whatsapp,
                          total_chat,
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildSearchBar() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: TextFormField(
            textInputAction: TextInputAction.done,
            controller: searchBarTec,
            onFieldSubmitted: (value) {
              searchDebouncer.run(() {
                setState(() {
                  _textSearch = value.trim();
                  storesAnnex2
                      .clear(); // Clear existing list for new search results
                  _currentProductPage = 1; // Reset pagination page
                  _hasMoreProducts = true; // Reset pagination flag
                });
                loadAllData();
              });
            },
            decoration: InputDecoration(
              prefixIcon:
                  const Icon(Icons.search_rounded, color: Colors.deepPurple),
              labelText: 'Looking for a business?',
              contentPadding: const EdgeInsets.fromLTRB(20, 15, 20, 15),
              hintText: "Looking for a business?",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            style: const TextStyle(fontSize: 13),
          ),
        ),
      ],
    );
  }

  Widget buildItem(BuildContext context, merchant_model vender,
      int totalVisitor, int totalOrders, int totalWhatsapp, int totalChat) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.memory(
                callCenter.convertBufferToUint8List(vender.business_photo),
                height: 90,
                width: 90,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Row(
                          children: [
                            const Icon(Icons.store,
                                color: Colors.deepPurple, size: 18),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                vender.business_name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    color: Colors.deepPurple,
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Row(
                          children: [
                            const Icon(Icons.phone,
                                color: Colors.deepPurple, size: 16),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                vender.business_phone_number,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style:
                                    const TextStyle(color: Colors.deepPurple),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_city,
                          color: Colors.deepPurple, size: 16),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          vender.business_city,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.deepPurple),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(Icons.location_on_rounded,
                          color: Colors.deepPurple, size: 16),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          vender.business_country,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.deepPurple),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: CartButtonAnn(
                      press: () {
                        Get.to(() => storesHomePage(
                              storeModel: vender,
                              user: user,
                            ));
                      },
                      title: "VISIT",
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
}
