import 'dart:async';
import 'dart:convert';
import 'package:aflaosi/controller/user_provider.dart';
import 'package:app_links/app_links.dart';
import 'package:aflaosi/Screens/DashBoard.dart';
import 'package:aflaosi/Screens/referralScreen.dart';
import 'package:aflaosi/controller/home_provider.dart';
import 'package:aflaosi/controller/privateChatProvider.dart';
import 'package:aflaosi/controller/recentChatController.dart';
import 'package:aflaosi/doc/goRouter.dart';
import 'package:aflaosi/firebase_options.dart';
import 'package:aflaosi/models/user_merchart.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:aflaosi/services/addToCart.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:aflaosi/services/notification_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aflaosi/services/handle_dynamic_link.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

//Initialize the [FlutterLocalNotificationsPlugin] package.
Future<void> setupTopSubscription() async{
  if (kIsWeb) {
    print("Firebase Messaging Topics are not supported natively on Web.");
    // Optional: Send the registration token to your backend to subscribe them via Admin SDK
    // String? token = await FirebaseMessaging.instance.getToken();
    return; 
  }
  // 2. Safe guard for Mobile-only platforms
  if (Platform.isAndroid || Platform.isIOS) {
    try {
  await FirebaseMessaging.instance.subscribeToTopic('new_product');
  await FirebaseMessaging.instance.subscribeToTopic('buyers');
    } catch (e) {
      print("Error subscribing to topic: $e");
    }
  }


}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();

  try {
    if (kIsWeb) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } else {
      await Firebase.initializeApp();
    }
    await NotificationService().init();
  } catch (e) {
    print("Firebase initialization error: $e");
  }
  await setupTopSubscription();
  // Handle local persistence synchronously before router bindings parse paths
 await SharedPreferences.getInstance();


  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
            create: (_) =>
                Cart()), // Keeps working if Cart extends ChangeNotifier

        // Use standard Provider and explicitly pass the type if they aren't ChangeNotifiers
        ChangeNotifierProvider(create: (_) => userProvider()),
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {

  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'AFLAOSI',
      theme: ThemeData(
        primaryColor: Colors.deepPurple,
        scaffoldBackgroundColor: Colors.white,
        brightness: Brightness.light,
      ),
      // Individual structural elements feeding to GoRouter bindings seamlessly
      routerDelegate: AppRouter.appRouter.routerDelegate,
      routeInformationParser: AppRouter.appRouter.routeInformationParser,
      routeInformationProvider: AppRouter.appRouter.routeInformationProvider,
    );
  }
}
