import 'dart:async';
import 'dart:convert';
import 'package:aflaosi/Screens/ShareRedirectPage.dart';
import 'package:aflaosi/Screens/agentShare.dart';
import 'package:aflaosi/Screens/store.dart';
import 'package:flutter/material.dart'; // Added for WidgetsBinding
import 'package:app_links/app_links.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get/get.dart';

// Your existing imports
import 'package:aflaosi/Screens/descriptionScreen.dart';
import 'package:aflaosi/Screens/referralScreen.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:aflaosi/models/product_model.dart';
import 'package:aflaosi/models/user_merchart.dart';
import 'package:aflaosi/models/arts_model.dart';
import 'package:aflaosi/models/beauty_model.dart';
import 'package:aflaosi/models/car_model.dart';
import 'package:aflaosi/models/electronics_model.dart';
import 'package:aflaosi/models/food_model.dart';
import 'package:aflaosi/models/home_and_garden_model.dart';
import 'package:aflaosi/models/land_model.dart';
import 'package:aflaosi/models/outdoor_model.dart';
import 'package:aflaosi/models/phone_and_tablet_model.dart';
import 'package:aflaosi/models/room_model.dart';

final class DynamicLinkHandler {
  final _appLinks = AppLinks();
  final call_api callCenter = call_api();

  // State management for navigation data
  List<Map<String, dynamic>> product_stream = [];
  List<merchant_model> _stores = [];
  List<Map<String, dynamic>> ads = [];

  void initDeepLinking() async {
    // 1. Handle background/running state
    _appLinks.uriLinkStream.listen((uri) {
      _handleLink(uri);
    }).onError((err) {
      print('Link Stream Error: $err');
    });

    // 2. Handle cold start (App closed)
    final initialUri = await _appLinks.getInitialLink();
    if (initialUri != null) {
      _handleLink(initialUri);
    }
  }

  Future<void> getAdsProductCode(String product_code) async {
    ads.clear();

    Map<String, dynamic> value = await callCenter.getShared(product_code);

    if (value['message'] == 'Retrieved' && value['data'].isNotEmpty) {
      ads.addAll(value['data']);
      // This will run only after loop ends
    }
  }

  void _handleLink(Uri uri) async {
    print(
        'Incoming link details: Host: ${uri.host}, Path: ${uri.path}, Params: ${uri.queryParameters}');

    // Support both /share, /businessShare, and /agentShare
    //RegExp(r'^/agentShare$').hasMatch(uri.path) 
    bool isAgentShare = uri.path.contains('agentShare');
    bool isStandardShare = uri.path.contains('share');
    if (RegExp(r'^/store$').hasMatch(uri.path)) {
      final params = uri.queryParameters;
      String? id = params['merchant_uid'];
      if (id != null) {
        Get.to(() => store(merchant_uid: id!));
      }
    }
    if (RegExp(r'^/share$').hasMatch(uri.path) ) {
      final params = uri.queryParameters;

      String? product_code;
      String? product_key;
      product_code = params['product_code'];
      product_key = params['product_key'];
      if (product_code != null && product_key != null) {
        Get.to(() => share(
              product_code: product_code!,
              product_key: product_key!,
            ));
      }
    }
    if (RegExp(r'^/agentShare$').hasMatch(uri.path)) {
      final params = uri.queryParameters;

      String? agentCode;
      String? merchant_uid;
      String? product_code;
      product_code = params['product_code'];
      agentCode = params['agentCode'];
      merchant_uid = params['merchant_uid'];

      if (product_code != null && agentCode != null && merchant_uid != null) {
        Get.to(() => agentShare(
              product_code: product_code!,
              agentCode: agentCode!,
              merchant_uid: merchant_uid!,
            ));
      }
    }
  }

  Future<String> createProductLink({
    required String id,
    required String title,
    required String product_key,
  }) async {
    // Standard URL format for Aflaosi Marketplace
    final uri = Uri.https('aflaosi.com', '/api/businessShare', {
      'product_code': id,
      'title': title,
      'product_key': product_key,
    });
    return uri.toString();
  }
}
