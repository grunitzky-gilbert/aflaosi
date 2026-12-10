import 'dart:convert';

import 'package:aflaosi/Screens/descriptionScreen.dart';
import 'package:aflaosi/Screens/referralScreen.dart';
import 'package:aflaosi/Screens/storeScreen.dart';
import 'package:aflaosi/models/arts_model.dart';
import 'package:aflaosi/models/car_model.dart';
import 'package:aflaosi/models/electronics_model.dart';
import 'package:aflaosi/models/food_model.dart';
import 'package:aflaosi/models/land_model.dart';
import 'package:aflaosi/models/phone_and_tablet_model.dart';
import 'package:aflaosi/models/product_model.dart';
import 'package:aflaosi/models/room_model.dart';
import 'package:aflaosi/models/user_merchart.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:flutter/foundation.dart'; // For kIsWeb
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class store extends StatefulWidget {
  static const String routeName = '/store';
  static Route route({required String merchant_uid}) {
    return MaterialPageRoute(
      settings: RouteSettings(name: '$routeName/$merchant_uid'),
      builder: (_) => store(merchant_uid: merchant_uid),
    );
  }

  final String merchant_uid;

  const store({super.key, required this.merchant_uid});

  @override
  State<store> createState() =>
      _ShareRedirectPageState(merchant_uid: this.merchant_uid);
}

class _ShareRedirectPageState extends State<store> {
  final String merchant_uid;
  _ShareRedirectPageState({required this.merchant_uid});

  @override
  void initState() {
    super.initState();
    _handleRedirection();
  }

  List<Map<String, dynamic>> product_stream = [];
  call_api callCenter = call_api();
  List<merchant_model> _stores = [];

  Future<void> getBusiness(String merchant_uid) async {
    try {
      Map<String, dynamic> value =
          await callCenter.getBusiness_with_id(merchant_uid);

      if (value['message'] == 'Data retrieved' &&
          value['data'] != null &&
          (value['data'] ).isNotEmpty) {
        // FIX: Access the first element [0] of the list before passing to fromJson
        var firstStore = value['data'];
        _stores.add(merchant_model.fromJson(firstStore));
      }
    } catch (e) {
      print("Error parsing business data: $e");
    }
  }




  void _handleRedirection() async {
    await getBusiness(merchant_uid);
    if (_stores.isNotEmpty) {
      // Use Get.off to prevent back-button loops on Web
   
      final prefs = await SharedPreferences.getInstance();
      call_api call_center = call_api();
      final jsonString = prefs.getString('buyer');
      if (jsonString != null) {
        Map<String, dynamic> user = jsonDecode(jsonString);
        user_model newUser = user_model.fromJson(user);
      
         Get.offAll(() => storesHomePage(
            storeModel: _stores[0],
            user:newUser,
        ));
      }else{
         
         Get.offAll(() => storesHomePage(
            storeModel: _stores[0],
        ));
      }
    } else {
      // If store is not found, send them to the marketplace home
      Get.offAllNamed('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(color: Colors.deepPurple),
      ),
    );
  }
}
