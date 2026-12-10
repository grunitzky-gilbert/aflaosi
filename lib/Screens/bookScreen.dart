import 'dart:convert';
import 'package:aflaosi/Screens/PaymentSuccessScreen%20.dart';
import 'package:aflaosi/Screens/finalBooking.dart';
import 'package:aflaosi/Widgets/cartAnnes.dart';
import 'package:aflaosi/Widgets/custom_snackbar.dart';
import 'package:aflaosi/Widgets/imageAnne.dart';
import 'package:aflaosi/Widgets/loading_view.dart';
import 'package:aflaosi/chat/chat_screen.dart';
import 'package:aflaosi/models/cartItem_model.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:aflaosi/services/addToCart.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:aflaosi/theme/palette.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:aflaosi/Screens/trackBooking.dart';
import 'package:http/http.dart' as http;

class BookScreen extends StatefulWidget {
  final user_model user;
  const BookScreen({super.key, required this.user});

  @override
  State<BookScreen> createState() => _BookScreenState(user: user);
}

class _BookScreenState extends State<BookScreen> {
  final user_model user;
  _BookScreenState({required this.user});
  bool loading = false;
  bool _isLoading = true;
  bool _isLoading2 = true;
  List<Map<String, dynamic>> bookings = [];
  List<Map<String, dynamic>> bookings2 = [];
  Map<String, dynamic>? userAgent;
  String radioValue = "";
  Map<String, dynamic>? business;
  int _currentProductPage = 1;
  int _productsPerPage = 10;
  bool _isFetchingMoreProducts = false;
  bool _hasMoreProducts = true;
  final _scrollController = ScrollController();

  List statuses = [
    "ALL",
    "PENDING",
    "ENGAGED",
    "DONE",
    "REJECTED",
    'APPROVED',
    'RESCHEDULED',
    'IN_PROGRESS'
  ];
  String _selectedStatus = "ALL";

  getBusiness(String merchant_uid) async {
    call_api CallCenter = call_api();
    Map<String, dynamic> value =
        await CallCenter.getBusiness_with_id(merchant_uid);
    if (value['message'] == 'Data retrieved') {
      setState(() {
        business = value['data'];
      });
    }
  }

  @override
  void initState() {
    super.initState();
    loadAllData();
  }

  Future<void> loadAllDataAnnex(String status) async {
    setState(() => _isLoading = true);
    try {
      await Future.wait<void>([
        filter(status),
      ]);
      // Only called AFTER all data is loaded
    } catch (e) {
      print("Error loading data: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  filter(String statu) {
    setState(() {
      bookings = bookings2
          .where((element) => element['missionStatus'] == statu)
          .toList();
    });
  }

  Future<void> loadAllData() async {
    setState(() => _isLoading2 = true);
    try {
      await Future.wait<void>([
        getUserBooking(),
      ]);
    } catch (e) {
      print("Error loading data: $e");
    } finally {
      setState(() => _isLoading2 = false);
    }
  }

  Future<void> loadAllDataXx(String agentCode) async {
    setState(() => _isLoading = true);
    try {
      await Future.wait<void>([
        getAAgent(agentCode),
      ]);
    } catch (e) {
      print("Error loading data: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> getAAgent(String agentCode) async {
    call_api CallCenter = call_api();
    Map<String, dynamic> value =
        await CallCenter.getAgent(agentCode, user.authorization);
    if (value['message'] == 'Agent Retrieved') {
      setState(() {
        userAgent = value['data'];
      });
    }
  }

  Future<void> getUserBooking() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;
    setState(() => _isFetchingMoreProducts = true);
    call_api CallCenter = call_api();
    Map<String, dynamic> value = await CallCenter.getUserBooking(user.user_uid,
        _currentProductPage, _productsPerPage, user.authorization);
    if (value['message'] == 'Agent Retrieved') {
      setState(() {
        bookings2.addAll(value['data']);
        bookings.addAll(value['data']);
        _currentProductPage++;
        _hasMoreProducts = true;
        _isFetchingMoreProducts = false;
        if(value['totalPages'] <= _currentProductPage) _hasMoreProducts=false;

      });
    }
  }

  String _generateUniqueCode() {
    return const Uuid().v4().toString().substring(0, 5);
  }

  _showQuantityDialog(BuildContext context, Map<String, dynamic> item) async {
    String step = "INITIAL"; // INITIAL, BUY_CONFIRM, REJECT_FORM
    String? selectedRejectionReason;
    String paymentMethod = "MTN Mobile Money";

    final TextEditingController priceController =
        TextEditingController(text: item['product_price'].toString());
    final TextEditingController reasonController = TextEditingController();

    call_api CallCenter = call_api();

    final List<String> rejectionReasons = [
      "Item condition didn't match photos/description",
      "Item is counterfeit or not authentic",
      "Item is faulty or not working properly",
      "Seller didn't show up or changed terms",
      "I changed my mind / decided not to buy"
    ];

    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, setDialogState) {
          return AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("INSPECTION OUTCOME",
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple)),
                GestureDetector(
                  onTap: () => Get.back(),
                  child: const Icon(Icons.close, color: Colors.grey),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: SizedBox(
                width: MediaQuery.of(context).size.width * 0.9,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // --- STEP 1: INITIAL SELECTION ---
                    if (step == "INITIAL") ...[
                      const Text(
                        "Did you successfully purchase this item from the seller offline?",
                        style: TextStyle(
                            color: Colors.black87, fontSize: 14, height: 1.3),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Colors.red),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                              ),
                              icon: const Icon(Icons.thumb_down_alt_outlined,
                                  color: Colors.red),
                              label: const Text("NO, REJECTED",
                                  style: TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold)),
                              onPressed: () {
                                setDialogState(() {
                                  step = "REJECT_FORM";
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.deepPurple,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                              ),
                              icon: const Icon(Icons.thumb_up_alt_outlined,
                                  color: Colors.white),
                              label: const Text("YES, BOUGHT IT",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold)),
                              onPressed: () {
                                setDialogState(() {
                                  step = "BUY_CONFIRM";
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ],

                    // --- STEP 2A: BUYER CONFIRMED PURCHASE ---
                    if (step == "BUY_CONFIRM") ...[
                      const Text(
                        "Please verify the final price paid",
                        style: TextStyle(fontSize: 13, color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: priceController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: "Final Agreed Price (GHS)",
                          border: OutlineInputBorder(),
                          prefixText: "GHS ",
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: paymentMethod,
                        decoration: const InputDecoration(
                          labelText: "Payment Mode",
                          border: OutlineInputBorder(),
                        ),
                        items: [
                          "MTN Mobile Money",
                          "Vodafone Cash",
                          "Cash in Hand",
                          "Bank Transfer"
                        ]
                            .map((label) => DropdownMenuItem(
                                value: label, child: Text(label)))
                            .toList(),
                        onChanged: (val) => paymentMethod = val!,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton(
                            onPressed: () =>
                                setDialogState(() => step = "INITIAL"),
                            child: const Text("Back",
                                style: TextStyle(color: Colors.grey)),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.deepPurple),
                            onPressed: ()async {
                              String transaction_id = _generateUniqueCode();

                              // Trigger update payload to your Node.js backend
                              CallCenter.bookingUpdate(
                                item['id'],
                                "DONE",
                                user.authorization,
                              ).then((value) async {
                                if (value['message'] == 'Update successful') {
                                  try {
                                    final url = Uri.parse(
                                        'aflaosi.com/api/logOfflinePurchase');

                                    final response = await http.post(
                                      url,
                                      headers: {
                                        'Content-Type': 'application/json',
                                        'Authorization':
                                            'Bearer ${user.authorization}', // Sends the token to pass your JWT middleware
                                      },
                                      body: jsonEncode({
                                        'booking_id': item['id'],
                                        'buyer_uid': item['user_id'],
                                        'buyer_name':
                                            item['contact_person_name'],
                                        'seller_uid': item['merchant_uid'],
                                        'seller_name': item['item_name'],
                                        'agent_uid': item['agentCode'],
                                        'agent_name':
                                            item['agent_engaged_name'],
                                        'amount_paid':
                                            double.parse(priceController.text),
                                        'purchaseId': transaction_id,
                                        'payment_method': paymentMethod
                                      }),
                                    );

                                    if (response.statusCode == 200 ||
                                        response.statusCode == 201) {                                          

                                      final List<cartItem_model> _products = [cartItem_model(
                                        produc_front_images: item['produc_front_images'], 
                                        produc_back_images: item['produc_back_images'], 
                                        produc_side_images: item['produc_side_images'], 
                                        price: double.parse(priceController.text),
                                        product_code: item['item_code'],
                                        user_id: item['user_id'],
                                        quantity: 1, 
                                        productName: item['item_name'], 
                                        status: 'pending', 
                                        itemColor: '', 
                                        itemSize: '',
                                         merchant_uid: item['merchant_uid'], 
                                         agentCode: item['agentCode'])
                                         ];            
                                      await CallCenter.addOfflineOrder(item['id'], user.user_uid, _products, user.authorization);
                                      // Clear Dialog
                                      Get.to(() => PaymentSuccessScreen(
                                          amount: priceController.text,
                                          transactionRef: transaction_id,
                                          date: "${DateTime.now()}",
                                          userName: user.user_name,
                                          user: user));
                                      customSnackBar(
                                          "Deal Finalized",
                                          "Thank you! Your transaction loop is secure. Collect the item bought before leaving",
                                          Palette.success);
                                    } else {
                                      customSnackBar(
                                          "Response",
                                          'Server error: ${response.statusCode}',
                                          Palette.error);
                                    }
                                  } catch (e) {
                                    return {'message': 'Connection failed: $e'};
                                  }
                                } else {
                                  customSnackBar(
                                      "Verification Error",
                                      "Please confirm with the seller.",
                                      Palette.error);
                                }
                              });
                            },
                            child: const Text("SUBMIT DEAL",
                                style: TextStyle(color: Colors.white)),
                          ),
                        ],
                      ),
                    ],

                    // --- STEP 2B: BUYER REJECTED ITEM ---
                    if (step == "REJECT_FORM") ...[
                      const Text(
                        "Help us understand why the inspection failed to keep our marketplace safe.",
                        style: TextStyle(fontSize: 13, color: Color.fromARGB(255, 133, 133, 133)),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        hint: const Text("Select Rejection Reason"),
                        decoration:
                            const InputDecoration(border: OutlineInputBorder()),
                        value: selectedRejectionReason,
                        items: rejectionReasons
                            .map((reason) => DropdownMenuItem(
                                value: reason,
                                child: Text(reason,
                                    style: const TextStyle(fontSize: 13))))
                            .toList(),
                        onChanged: (val) =>
                            setDialogState(() => selectedRejectionReason = val),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: reasonController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: "Additional Comments (Optional)",
                          hintText:
                              "Describe item faults, structural damage, etc.",
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton(
                            onPressed: () =>
                                setDialogState(() => step = "INITIAL"),
                            child: const Text("Back",
                                style: TextStyle(color: Colors.grey)),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red),
                            onPressed: () {
                              if (selectedRejectionReason == null) {
                                customSnackBar(
                                    "Selection Required",
                                    "Please select a reason for cancelling this order.",
                                    Palette.error);
                                return;
                              }

                              CallCenter.bookingUpdate(
                                      item['id'], "CANCEL", user.authorization)
                                  .then((value) {
                                if (value['message'] == 'Update successful') {
                                  Get.back();
                                  customSnackBar(
                                      "BOOKING Cancelled",
                                      "Item catalog status updated. Refund logged.",
                                      Palette.success);
                                } else {
                                  customSnackBar("Error Occurred",
                                      "Try again later", Palette.error);
                                }
                              });
                            },
                            child: const Text("CANCEL BOOKING",
                                style: TextStyle(color: Colors.white)),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        });
      },
    );
  }

  Color statusColor(String status) {
    switch (status) {
      case "PENDING":
        return Colors.orange;
      case "ENGAGED":
        return Colors.blue;
      case "DONE":
        return Colors.green;
      case "CANCEL":
        return Colors.red;
      default:
        return Colors.grey;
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
            onPressed: () {
              Get.back();
            }),
        title: const Text(
          "MY BOOKINGS",
          style: TextStyle(color: Colors.black),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(2)),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.only(
            left: size.width > 1200 ? size.width * 0.1 : 0,
            right: size.width > 1200 ? size.width * 0.1 : 0),
        child: SizedBox(
          width: size.width > 1200 ? size.width * 0.8 : size.width,
          child: _isLoading2 == false
              ? Column(
                  children: [
                    Container(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "FILTER ORDER BY STATUS",
                            style: TextStyle(fontSize: 14, color: Colors.black),
                          ),
                          const SizedBox(
                            width: 20,
                          ),
                          DropdownButton(
                            icon: const Icon(Icons.filter_alt,
                                color: Colors.deepPurple),
                            value: _selectedStatus,
                            onChanged: (newValue) {
                              setState(() {
                                _selectedStatus = newValue!.toString();
                              });
                              if (newValue!.toString() == "ALL") {
                                setState(() {
                                  bookings = bookings2;
                                });
                              }
                              if (newValue.toString() == "PENDING") {
                                loadAllDataAnnex("PENDING");
                                setState(() {
                                  bookings = bookings2
                                      .where((element) =>
                                          element['missionStatus'] == "PENDING")
                                      .toList();
                                });
                              }
                              if (newValue.toString() == "ENGAGED") {
                                loadAllDataAnnex("ENGAGED");
                                setState(() {
                                  bookings = bookings2
                                      .where((element) =>
                                          element['missionStatus'] == "ENGAGED")
                                      .toList();
                                });
                              }
                              if (newValue.toString() == "DONE") {
                                loadAllDataAnnex("DONE");
                                setState(() {
                                  bookings = bookings2
                                      .where((element) =>
                                          element['missionStatus'] == "DONE")
                                      .toList();
                                });
                              }
                              if (newValue.toString() == "REJECTED") {
                                loadAllDataAnnex("REJECTED");
                                setState(() {
                                  bookings = bookings2
                                      .where((element) =>
                                          element['missionStatus'] ==
                                          "REJECTED")
                                      .toList();
                                });
                              }
                              if (newValue.toString() == "APPROVED") {
                                loadAllDataAnnex("APPROVED");
                                setState(() {
                                  bookings = bookings2
                                      .where((element) =>
                                          element['missionStatus'] ==
                                          "APPROVED")
                                      .toList();
                                });
                              }
                              if (newValue.toString() == "RESCHEDULED") {
                                loadAllDataAnnex("RESCHEDULED");
                                setState(() {
                                  bookings = bookings2
                                      .where((element) =>
                                          element['missionStatus'] ==
                                          "RESCHEDULED")
                                      .toList();
                                });
                              }
                            },
                            items: statuses.map((status) {
                              return DropdownMenuItem(
                                value: status,
                                child: Text(status),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: NotificationListener<ScrollNotification>(
                        onNotification: (ScrollNotification scrollInfo) {
                          if (!_isFetchingMoreProducts &&
                              _hasMoreProducts &&
                              scrollInfo.metrics.pixels ==
                                  scrollInfo.metrics.maxScrollExtent) {
                            getUserBooking();
                          }
                          return false;
                        },
                        child: Scrollbar(
                          thumbVisibility: true,
                          controller: _scrollController,
                          child: GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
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
                            itemCount: bookings.length,
                            itemBuilder: (context, index) {
                              return InkWell(
                                onTap: () async {
                                  //navigate to track agent
                                  if (bookings[index]['agentCode'] != "") {
                                    await getBusiness(
                                        bookings[index]['merchant_uid']);
                                    String latString =
                                        bookings[index]['latitude'];
                                    String lngString =
                                        bookings[index]['longitude'];
                                    LatLng agentLocation = LatLng(
                                        double.parse(latString),
                                        double.parse(lngString));
                                    Get.to(() => InspectionTrackingPage(
                                          role: "buyer",
                                          agentCode: bookings[index]
                                              ['agentCode'],
                                          business: business ?? {},
                                          meetupLocation: agentLocation,
                                          bookingId: bookings[index]['bookId'],
                                        ));
                                  } else {
                                    customSnackBar("Sorry",
                                        "No agent assign yet", Palette.warning);
                                  }
                                },
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      margin: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(16),
                                        boxShadow: [
                                          BoxShadow(
                                              color: Colors.deepPurple
                                                  .withOpacity(0.5),
                                              spreadRadius: 2,
                                              blurRadius: 5)
                                        ],
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          ImageAnimationX(imageUrls: [
                                            base64Decode(bookings[index]
                                                ['produc_front_images']),
                                            base64Decode(bookings[index]
                                                ['produc_back_images']),
                                            base64Decode(bookings[index]
                                                ['produc_side_images'])
                                          ]),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceEvenly,
                                            children: [
                                              Text(
                                                bookings[index]['item_name'],
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.deepPurple,
                                                ),
                                              ),
                                              Text(
                                                "GHS${bookings[index]['product_price'].toStringAsFixed(2)}",
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.deepPurple,
                                                ),
                                              ),
                                            ],
                                          ),
                                          Text(
                                            "Appointment Date: ${bookings[index]['bookedDate']}",
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.deepPurple,
                                            ),
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceEvenly,
                                            children: [
                                              const Text(
                                                "Status:",
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.deepPurple,
                                                ),
                                              ),
                                              Container(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 5),
                                                decoration: BoxDecoration(
                                                  color: statusColor(
                                                      bookings[index]
                                                          ['missionStatus']),
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                ),
                                                child: Text(
                                                  "${bookings[index]['missionStatus']}",
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceEvenly,
                                            children: [
                                              const Text(
                                                "Agent Assigned:",
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.deepPurple,
                                                ),
                                              ),
                                              Text(
                                                bookings[index]['agent_engaged_name'] !=
                                                            "" ||
                                                        bookings[index][
                                                                'agent_engaged_name'] !=
                                                            null
                                                    ? "${bookings[index]['agent_engaged_name']}"
                                                    : "Pending Agent Assignment",
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.deepPurple,
                                                ),
                                              ),
                                            ],
                                          ),
                                          bookings[index]['missionStatus'] ==
                                                  "ENGAGED"
                                              ? CartButtonAnn(
                                                  title: 'TRACK AGENT',
                                                  press: () async {
                                                    await getBusiness(
                                                        bookings[index]
                                                            ['merchant_uid']);

                                                    String latString =
                                                        bookings[index]
                                                            ['latitude'];
                                                    String lngString =
                                                        bookings[index]
                                                            ['longitude'];
                                                    LatLng agentLocation =
                                                        LatLng(
                                                            double.parse(
                                                                latString),
                                                            double.parse(
                                                                lngString));
                                                    Get.to(() =>
                                                        InspectionTrackingPage(
                                                          role: "buyer",
                                                          agentCode:
                                                              bookings[index]
                                                                  ['agentCode'],
                                                          business:
                                                              business ?? {},
                                                          meetupLocation:
                                                              agentLocation,
                                                          bookingId:
                                                              bookings[index]
                                                                  ['bookId'],
                                                        ));
                                                  },
                                                )
                                              : SizedBox.shrink(),
                                          bookings[index]['missionStatus'] ==
                                                  "ENGAGED"
                                              ? Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    SizedBox(
                                                      width: 200,
                                                      child: CartButtonAnn(
                                                        title:
                                                            'CHAT WITH AGENT',
                                                        press: () async {
                                                          await loadAllDataXx(
                                                              bookings[index][
                                                                  'agentCode']);
                                                          call_api CallCenter =
                                                              call_api();
                                                          Get.to(() =>
                                                              PrivateChatPage(
                                                                peerId: bookings[
                                                                        index][
                                                                    'agentCode'],
                                                                peerAvatar: CallCenter
                                                                    .convertBufferToUint8List(
                                                                        userAgent![
                                                                            'agentPicture']),
                                                                peerNickname:
                                                                    bookings[
                                                                            index]
                                                                        [
                                                                        'agent_engaged_name'],
                                                                vendor: user,
                                                                token:
                                                                    user.token,
                                                              ));
                                                        },
                                                      ),
                                                    ),
                                                  ],
                                                )
                                              : const SizedBox.shrink(),
                                          bookings[index]['missionStatus'] ==
                                                  "ENGAGED"
                                              ? Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    SizedBox(
                                                      width: 200,
                                                      child: CartButtonAnn(
                                                        title: ' CALL AGENT',
                                                        press: () async {
                                                          bookings[index]['agent_engaged_phone'] !=
                                                                      "" ||
                                                                  bookings[index]
                                                                          [
                                                                          'agent_engaged_phone'] !=
                                                                      null
                                                              ? await launchUrl(
                                                                  Uri.parse(
                                                                      'tel:${bookings[index]['agent_engaged_phone']}'))
                                                              : customSnackBar(
                                                                  "Sorry",
                                                                  "No agent has been assigned yet! We are working on it",
                                                                  Palette
                                                                      .error);
                                                        },
                                                      ),
                                                    ),
                                                  ],
                                                )
                                              : const SizedBox.shrink(),
                                          bookings[index]['missionStatus'] ==
                                                  "IN_PROGRESS"
                                              ? Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    SizedBox(
                                                      width: 200,
                                                      child: CartButtonAnn(
                                                        title:
                                                            'COMPLETE INSPECTION',
                                                        press: () {
                                                          //loadAllDataXx( bookings![index]['agentCode']);
                                                          _showQuantityDialog(
                                                              context,
                                                              bookings[index]);
                                                        },
                                                      ),
                                                    ),
                                                  ],
                                                )
                                              : const SizedBox.shrink(),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : const LoadingView(),
        ),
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

  void loader(BuildContext context) async {
    setState(() {
      loading = true;
    });

    await _showAlertDialog(context);

    // Simulate authentication
    await Future.delayed(const Duration(seconds: 20));

    setState(() {
      loading = false;
    });
  }
}
