import 'dart:convert';

import 'package:aflaosi/Screens/descriptionScreen.dart';
import 'package:aflaosi/Screens/referralScreen.dart';
import 'package:aflaosi/models/arts_model.dart';
import 'package:aflaosi/models/car_model.dart';
import 'package:aflaosi/models/electronics_model.dart';
import 'package:aflaosi/models/food_model.dart';
import 'package:aflaosi/models/land_model.dart';
import 'package:aflaosi/models/musical_instrument_model.dart';
import 'package:aflaosi/models/phone_and_tablet_model.dart';
import 'package:aflaosi/models/product_model.dart';
import 'package:aflaosi/models/room_model.dart';
import 'package:aflaosi/models/user_merchart.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:flutter/foundation.dart'; // For kIsWeb
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aflaosi/Screens/DashBoard.dart';


class share extends StatefulWidget {
  static const String routeName = '/share';
  static Route route(
      {required String product_code, required String product_key}) {
    return MaterialPageRoute(
      settings: RouteSettings(
          name:
              '$routeName?product_code=$product_code&product_key=$product_key'),
      builder: (_) =>
          share(product_code: product_code, product_key: product_key),
    );
  }

  final String product_code;
  final String product_key;
  share({
    super.key,
    required this.product_code,
    required this.product_key,
  });

  @override
  State<share> createState() => _ShareRedirectPageState(
      product_code: product_code, product_key: product_key);
}

class _ShareRedirectPageState extends State<share> {
  _ShareRedirectPageState({
    required this.product_code,
    required this.product_key,
  });
  final String product_code;
  final String product_key;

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

  Future<void> getShared() async {
    Map<String, dynamic> value = await callCenter.getShared(product_code);

    if (value['message'] == 'Data retrieved' && value['data'] != null) {
      var data = value['data'];

      if (data is List && data.isNotEmpty) {
        // If backend returns a list, take the first item

        product_stream.add(Map<String, dynamic>.from(data[0]));
      } else if (data is Map) {
        product_stream.add(Map<String, dynamic>.from(data));
      }
    }
  }

  void _navigateToContent() {
    final productData = _findProduct(product_code);
    final String mUid = product_stream[0]['merchant_uid']?.toString() ?? "";
    final vendorData = _findVendor(mUid);
    if (productData == null) {
      print("Error: Product data not found in stream for $product_code");
      return;
    }
    // Standard Share Navigation

    // Mapping keys to their respective models
    switch (product_key) {
      case 'art':
        Get.offAll(() => ProductDescriptionPage(
            arts: art_model.fromJson(productData),
            product_key: 'art',
            vender: vendorData!,
            product_stream: product_stream));
        break;
      case 'vehicle':
        Get.offAll(() => ProductDescriptionPage(
            vehicle: car_model.fromJson(productData),
            product_key: 'vehicle',
            vender: vendorData!,
            product_stream: product_stream));
        break;
      case 'electronic':
        Get.offAll(() => ProductDescriptionPage(
            electronic: electronic_model.fromJson(productData),
            product_key: 'electronic',
            vender: vendorData!,
            product_stream: product_stream));
        break;
      case 'fashion':
        Get.offAll(() => ProductDescriptionPage(
            product: product_model.fromJson(productData),
            product_key: 'fashion',
            vender: vendorData!,
            product_stream: product_stream));
        break;
      case 'food':
        Get.offAll(() => ProductDescriptionPage(
            food: food_model.fromJson(productData),
            product_key: 'food',
            vender: vendorData!,
            product_stream: product_stream));
        break;
      case 'phone':
        Get.offAll(() => ProductDescriptionPage(
            phone_tablets: phone_and_tablet_model.fromJson(productData),
            product_key: 'phone',
            vender: vendorData!,
            product_stream: product_stream));
        break;
      case 'land':
        Get.offAll(() => ProductDescriptionPage(
            land: land_model.fromJson(productData),
            product_key: product_key,
            vender: vendorData!,
            product_stream: product_stream));
        break;
      case 'instruments':
        Get.offAll(() => ProductDescriptionPage(
            instruments: musical_instrument_model.fromJson(productData),
            product_key: product_key,
            vender: vendorData!,
            product_stream: product_stream));
        break;
      case 'room':
        Get.offAll(() => ProductDescriptionPage(
            room: room_model.fromJson(productData),
            product_key: 'room',
            vender: vendorData!,
            product_stream: product_stream));
        break;
      default:
        print("Unrecognized product key: $product_key");
        Get.offAll(() => HomePage());
    }
  }

  // Helper to find the correct product in the stream safely
  dynamic _findProduct(String code) {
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
    // 1. Capture parameters from the URL

    if (product_code.isEmpty) return;

    // Ensure data is fetched BEFORE navigating
    await getShared();

    if (product_stream.isNotEmpty) {
      // Resolve the merchant ID from the stream if not in URL
      final String effectiveMerchantId = product_stream.first['merchant_uid'];
      if (effectiveMerchantId.isNotEmpty) {
        await getBusiness(effectiveMerchantId);
      }
      // Handle Agent specific data persistence
      _navigateToContent();
    }

    // 3. Web-Specific Redirect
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
