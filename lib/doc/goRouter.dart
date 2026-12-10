import 'package:aflaosi/Screens/BlogReaderScreenLoader.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
// Keep all your screen and model imports here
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
import 'package:get/get.dart';
import "package:aflaosi/Screens/return_policy.dart";
import 'package:aflaosi/Screens/contactUs.dart';
import 'package:aflaosi/Screens/BlogFeedScreen.dart';

class AppRouter {
  static final GoRouter appRouter = GoRouter(
    navigatorKey: Get.key, // Links GoRouter with GetX overlays
    initialLocation: '/',
    routes: <RouteBase>[
      // 1. Home Route
      GoRoute(
        path: '/',
        builder: (BuildContext context, GoRouterState state) {
          // Instantiate your home screen widget here
          return HomePage();
        },
      ),

      // 2. Share Route (Handles query parameters)
      GoRoute(
        path: '/share',
        builder: (BuildContext context, GoRouterState state) {
          final productCode = state.uri.queryParameters['product_code'] ?? '';
          final productKey = state.uri.queryParameters['product_key'] ?? '';

          return share(product_code: productCode, product_key: productKey);
        },
      ),

      //business share
      GoRoute(
        path: '/businessShare',
        builder: (BuildContext context, GoRouterState state) {
          final productCode = state.uri.queryParameters['product_code'] ?? '';
          final productKey = state.uri.queryParameters['product_key'] ?? '';

          return share(product_code: productCode, product_key: productKey);
        },
      ),

      // 3. Agent Share Route
      GoRoute(
        path: '/agentShare',
        builder: (BuildContext context, GoRouterState state) {
          final productCode = state.uri.queryParameters['product_code'] ?? '';
          final agentCode =
              state.uri.queryParameters['agentCode'] ??
              state.uri.queryParameters['agentcode'] ??
              '';
          final merchantUid = state.uri.queryParameters['merchant_uid'] ?? '';

          return agentShare(
            product_code: productCode,
            agentCode: agentCode,
            merchant_uid: merchantUid,
          );
        },
      ),

      // 4. Store Routes (Path and Query Styles)
      GoRoute(
        path: '/storesHomePage/:name/:id',
        builder: (BuildContext context, GoRouterState state) {
          final merchantUid = state.pathParameters['id'] ?? '';
          return store(merchant_uid: merchantUid);
        },
      ),

      GoRoute(
        path: '/store/:slug/:id',
        builder: (BuildContext context, GoRouterState state) {
          final merchantUid = state.pathParameters['id'] ?? '';
          //final merchantUid = state.uri.queryParameters['merchant_uid'] ?? '';
          return store(merchant_uid: merchantUid);
        },
      ),

      // 5. Product Routes (Path and Query Styles)
      GoRoute(
        path: '/product/:slug/:product_code',
        builder: (BuildContext context, GoRouterState state) {
          final productCode = state.pathParameters['product_code'] ?? '';
          final productKey = state.uri.queryParameters['product_key'] ?? '';

          return product(product_code: productCode, product_key: productKey);
        },
      ),
      GoRoute(
        path: '/blog/:id',
        builder: (BuildContext context, GoRouterState state) {
          final blogId = state.pathParameters['id'] ?? '';

          return BlogReaderScreenLoader(blogId: blogId);
        },
      ),

      // 5. Basic / Named Routes
      GoRoute(
        path: '/loginScreen',
        builder: (BuildContext context, GoRouterState state) =>
            const LoginScreen(),
      ),
      GoRoute(
        path: '/RegisterScreen',
        builder: (BuildContext context, GoRouterState state) =>
            const RegisterScreen(),
      ),
      GoRoute(
        path: '/questions',
        builder: (BuildContext context, GoRouterState state) => const FAQPage(),
      ),
      GoRoute(
        path: '/FAQPage',
        builder: (BuildContext context, GoRouterState state) => const FAQPage(),
      ),
      GoRoute(
        path: '/AboutUsPage',
        builder: (BuildContext context, GoRouterState state) =>
            const AboutUsPage(),
      ),
      GoRoute(
        path: "/ReturnAndRefundPolicyPage",
        builder: (BuildContext context, GoRouterState state) =>
            const ReturnAndRefundPolicyPage(),
      ),
      GoRoute(
        path: '/ForgotPasswordPage',
        builder: (BuildContext context, GoRouterState state) =>
            const ForgotPasswordPage(),
      ),
      GoRoute(
        path: '/auction',
        builder: (BuildContext context, GoRouterState state) =>
            CheckoutScreen(),
      ),
      GoRoute(
        path: '/contact',
        builder: (BuildContext context, GoRouterState state) => const contact(),
      ),
      GoRoute(
        path: '/BlogFeedScreen',
        builder: (BuildContext context, GoRouterState state) =>
            const BlogFeedScreen(),
      ),
    ],

    // Fallback / Error Page
    errorBuilder: (BuildContext context, GoRouterState state) {
      return HomePage();
    },
  );
}
