import 'dart:convert';

import 'package:aflaosi/Screens/descriptionScreen.dart';
import 'package:aflaosi/Screens/referralScreen.dart';
import 'package:aflaosi/models/arts_model.dart';
import 'package:aflaosi/models/car_model.dart';
import 'package:aflaosi/models/electronics_model.dart';
import 'package:aflaosi/models/food_model.dart';
import 'package:aflaosi/models/land_model.dart';
import 'package:aflaosi/models/phone_and_tablet_model.dart';
import 'package:aflaosi/models/product_model.dart';
import 'package:aflaosi/models/room_model.dart';
import 'package:aflaosi/models/user_merchart.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:flutter/foundation.dart'; // For kIsWeb
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class agentShare extends StatefulWidget {
  static const String routeName = '/agentShare';
  static Route route(
      {required String product_code,
      required String agentCode,
      required String merchant_uid}) {
    return MaterialPageRoute(
      settings: RouteSettings(
          name:
              '$routeName?product_code=$product_code&agentCode=$agentCode&merchant_uid=$merchant_uid'),
      builder: (_) => agentShare(
        product_code: product_code,
        agentCode: agentCode,
        merchant_uid: merchant_uid,
      ),
    );
  }

  final String product_code;
  final String agentCode;
  final String merchant_uid;
  agentShare(
      {super.key,
      required this.product_code,
      required this.agentCode,
      required this.merchant_uid});

  @override
  State<agentShare> createState() => _agentSharetate(
        product_code: product_code,
        agentCode: agentCode,
        merchant_uid: merchant_uid,
      );
}

class _agentSharetate extends State<agentShare> {
  _agentSharetate(
      {required this.product_code,
      required this.agentCode,
      required this.merchant_uid});

  final String product_code;
  final String agentCode;
  final String merchant_uid;

  List<Map<String, dynamic>> product_stream = [];
  call_api callCenter = call_api();
  List<merchant_model> _stores = [];
  List<Map<String, dynamic>> ads = [];

  @override
  void initState() {
    super.initState();

    _handleRedirection();
  }

  Future<void> getBusiness(String merchant_uid) async {
    try {
      Map<String, dynamic> value =
          await callCenter.getBusiness_with_id(merchant_uid);

      if (value['message'] == 'Data retrieved' &&
          value['data'] != null &&
          (value['data'] as List).isNotEmpty) {
        // FIX: Access the first element [0] of the list before passing to fromJson
        var firstStore = value['data'][0];
        _stores.add(merchant_model.fromJson(firstStore));
      }
    } catch (e) {
      print("Error parsing business data: $e");
    }
  }

  Future<void> getShared() async {
          await getAdsProductCode();


    Map<String, dynamic> value = await callCenter.getShared(product_code);

    if (value['message'] == 'Data retrieved' && value['data'] != null) {
      var data = value['data'];

      if (data is List && data.isNotEmpty) {
        product_stream.add(Map<String, dynamic>.from(data[0]));
      } else if (data is Map) {
        product_stream.add(Map<String, dynamic>.from(data));
      }
    }
  }

  Future<void> getAdsProductCode() async {

    Map<String, dynamic> value =
        await callCenter.getAdsProductCode(product_code);

    if (value['message'] == 'Retrieved' && value['data'].isNotEmpty) {
       ads.add(Map<String, dynamic>.from(value['data'][0]));
   ;
      //ads.addAll(value['data']);
      // This will run only after loop ends
    }
  }

  void _navigateToContent() {
    
    final productData = _findProduct(product_code);
    final  vendorData = _findVendor(merchant_uid);
 

    if (productData == null) {
      return;
    }
    if (productData != null && vendorData != null) {
      Get.offAll(() => referralScreen(
            item: productData,
            product_code: product_code,
            agentCode: agentCode,
            commision:double.tryParse("${ads[0]['commissionPerUnit']}") ?? 0.0,
            vender: vendorData,
            product_stream: product_stream,
          ));
    }
  }

  static Future<void> addReferredItem(Map<String, dynamic> refItem) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? refListString = prefs.getString("ref");
      List<dynamic> referralList =
          refListString != null ? jsonDecode(refListString) : [];

      if (!referralList
          .any((item) => item['product_code'] == refItem['product_code'])) {
        referralList.add(refItem);
        await prefs.setString("ref", jsonEncode(referralList));
      }
    } catch (e) {
      print("Referral Save Error: $e");
    }
  }

  // Helper to find the correct product in the stream safely
  Map<String, dynamic> _findProduct(String code) {
    return product_stream.firstWhere(
      (e) => e['product_code'] == code,
      orElse: () => {},
    );
  }

  // Helper to find the correct vendor safely
  merchant_model? _findVendor(String uid) {
    return _stores.firstWhere(
      (e) => e.merchant_uid == uid,
      orElse: () => _stores.isNotEmpty
          ? _stores.first
          : merchant_model(
              businessCate: '',
              business_owner_name: '',
              business_phone_number: '',
              business_name: '',
              business_country: '',
              business_city: '',
              merchant_email: '',
              merchant_password: '',
              business_owner_photo: null,
              business_photo: null,
              assets: 0.0,
              balance: 0.0,
              merchant_uid: '',
              review: 0,
              authorization: '',
              paymentOption: '',
              token: '',
              date: DateTime.now(),
              registered: '',
              planId: '',
              reference: '',
              referralCode: '',
              status: '',
              endDate: DateTime.now(),
              paymentAuthorizationUrl: '',
              latitude: 0.0,
              longitude: 0.0),
    );
  }

  void _handleRedirection() async {
   

    if (product_code.isEmpty || agentCode.isEmpty) {
         return;
    }

    await getShared(); // This now also awaits getAdsProductCode internally

    if (product_stream.isNotEmpty) {
      final String effectiveMerchantId =
          product_stream.first['merchant_uid']?.toString() ?? "";
     

      if (effectiveMerchantId.isNotEmpty) {
        await getBusiness(effectiveMerchantId);
      }

      // SAFE ACCESS: Check if ads exist before grabbing commission

      await addReferredItem({
        "product_code": product_code,
        "agentCode": agentCode,
        "commission": double.tryParse("${ads[0]['commissionPerUnit']}"),
        "merchant_uid": effectiveMerchantId,
      });

      _navigateToContent();
    } else {

      return;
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
