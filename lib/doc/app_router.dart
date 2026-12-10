import 'package:aflaosi/Screens/DashBoard.dart';
import 'package:aflaosi/Screens/ShareRedirectPage.dart';
import 'package:aflaosi/Screens/aboutUsPage.dart';
import 'package:aflaosi/Screens/agentShare.dart';
import 'package:aflaosi/Screens/buyersUploadScreen.dart';
import 'package:aflaosi/Screens/checkoutScreen.dart';
import 'package:aflaosi/Screens/descriptionScreen.dart';
import 'package:aflaosi/Screens/forgot_password.dart';
import 'package:aflaosi/Screens/product.dart';
import 'package:aflaosi/Screens/store.dart';
import 'package:aflaosi/Screens/storeScreen.dart';
import 'package:aflaosi/authentication/login.dart';
import 'package:aflaosi/authentication/register.dart';
import 'package:aflaosi/doc/FAQPage.dart';
import 'package:aflaosi/models/arts_model.dart';
import 'package:aflaosi/models/beauty_model.dart';
import 'package:aflaosi/models/car_model.dart';
import 'package:aflaosi/models/electronics_model.dart';
import 'package:aflaosi/models/food_model.dart';
import 'package:aflaosi/models/home_and_garden_model.dart';
import 'package:aflaosi/models/land_model.dart';
import 'package:aflaosi/models/outdoor_model.dart';
import 'package:aflaosi/models/phone_and_tablet_model.dart';
import 'package:aflaosi/models/product_model.dart';
import 'package:aflaosi/models/room_model.dart';
import 'package:aflaosi/models/user_merchart.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppRouter {
  static Route onGenerateRoute(RouteSettings settings) {
    // 1. Parse the URL to handle parameters (like product IDs and agent codes)
    final Uri uri = Uri.parse(settings.name ?? '/');
    final List<String> segments = uri.pathSegments;
  //share
   if (segments.isNotEmpty && segments[0] == 'share') {
      String? product_code;String? product_key;
      product_code = uri.queryParameters['product_code'];
      product_key = uri.queryParameters['product_key'];
      if (product_code != null && product_key !=null) {
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => share(product_code: product_code!,product_key: product_key!,),
            );
      }
    }
    //agent share 
   if (segments.isNotEmpty && segments[0] == 'agentShare') {
     String? agentCode;
      String? merchant_uid;
      String? product_code;
      product_code = uri.queryParameters['product_code'];
      agentCode = uri.queryParameters['agentCode'];
      merchant_uid = uri.queryParameters['merchant_uid'];

      if (product_code != null && agentCode !=null && merchant_uid !=null) {
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => agentShare(product_code: product_code!,agentCode: agentCode!, merchant_uid: merchant_uid!,),
            );
      }
    }
    // 2. Handle the Store Path: segments[0] is 'store', segments[1] is the ID
    if (segments.isNotEmpty && segments[0] == 'store') {
      String? id;

      if (segments.length >= 2) {
        // Path style: /store/MERC_123
        id = segments[1];
      } else {
        // Query style: /store?merchant_uid=MERC_123
        id = uri.queryParameters['merchant_uid'];
      }

      if (id != null && id.isNotEmpty) {
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => store(merchant_uid: id!),
        );
      }
    }

    // 3. Handle Product Path: /product/CODE
    if (segments.isNotEmpty && segments[0] == 'product') {
      // You can send this to your 'share' or 'store' bridge
      String? product_code;
      String? product_key;

      if (segments.length >= 2) {
        // Path style: /store/MERC_123
        product_code = segments[1];
        product_key = uri.queryParameters['product_key'];
      } else {
        // Query style: /store?merchant_uid=MERC_123
        product_code = uri.queryParameters['product_code'];
        product_key = uri.queryParameters['product_key'];
      }
      if (product_code != null && product_key != null) {
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => product(
            product_code: product_code!,
            product_key: product_key!,
          ),
        );
      }
    }
    switch (settings.name) {
      case '/':
        return HomePage.route();
      case '/loginScreen':
        return LoginScreen.route();
      case '/RegisterScreen':
        return RegisterScreen.route();
      case '/questions':
        return FAQPage.route();
      case '/FAQPage':
        return FAQPage.route();
      case '/AboutUsPage': // Add this for your new page
        return MaterialPageRoute(builder: (_) => const AboutUsPage());
      case '/ForgotPasswordPage':
        return MaterialPageRoute(builder: (_) => const ForgotPasswordPage());
      case '/auction':
        return CheckoutScreen.route();
      default:
        return HomePage.route();
    }
  }

  static Route _errorRoute() {
    return HomePage.route();
  }
}
