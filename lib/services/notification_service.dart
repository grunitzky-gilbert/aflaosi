import 'dart:convert';
import 'package:aflaosi/Screens/auctionDelivery.dart';
import 'package:aflaosi/Screens/f_payment_screen.dart';
import 'package:aflaosi/Screens/orderScreen.dart';
import 'package:aflaosi/chat/chat_screen.dart';
import 'package:aflaosi/firebase_options.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:aflaosi/Screens/ShareRedirectPage.dart';
import 'package:aflaosi/Screens/auction_center_screen.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Best practice: Reuse the channel details consistently
  const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
    "aflaosi_general",
    "aflaosi",
    channelDescription: "aflaosi general notifications",
    icon: 'launch_background',
    importance: Importance.max,
    priority: Priority.high,
    ticker: 'ticker',
  );

  if (message.notification != null && !kIsWeb) {
    final FlutterLocalNotificationsPlugin localPlugin =
        FlutterLocalNotificationsPlugin();
    await localPlugin.show(
      id: message.notification.hashCode ?? 0,
      title: message.notification?.title ?? '',
      body: message.notification?.body ?? '',
      notificationDetails: const NotificationDetails(android: androidDetails),
      payload: jsonEncode(message.data), // Serialize complete data map
    );
  }
}

class NotificationService {
  NotificationService._internal();
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;

  static final _fcm = FirebaseMessaging.instance;
  static final _local = FlutterLocalNotificationsPlugin();
  final call_api callCenter = call_api();

  bool isFlutterLocalNotificationsInitialized = false;

  // Unified Android Notification Details config
  static const AndroidNotificationDetails _androidDetails =
      AndroidNotificationDetails(
    "aflaosi_general",
    "aflaosi",
    channelDescription: "aflaosi general notifications",
    icon: 'launch_background',
    importance: Importance.max,
    priority: Priority.high,
    ticker: 'ticker',
  );

  Future<void> init() async {
    await _fcm.requestPermission();

    if (!kIsWeb) {
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const DarwinInitializationSettings initializationSettingsDarwin =
          DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const InitializationSettings settings = InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsDarwin,
      );

      // Setup channels for Android foreground heads-up display
      final androidPlugin = _local.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (androidPlugin != null) {
        await androidPlugin.createNotificationChannel(
          const AndroidNotificationChannel(
            "aflaosi_general",
            "aflaosi",
            description: "aflaosi general notifications",
            importance: Importance.max,
          ),
        );
      }

      await _local.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: _onNotificationClick,
      );

      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    }

    await _fcm.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    FirebaseMessaging.onMessage.listen(_showInApp);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNavigation);

    final message = await _fcm.getInitialMessage();
    if (message != null) {
      _handleNavigation(message);
    }
  }

  static void _showInApp(RemoteMessage message) {
    if (kIsWeb) {
      Get.snackbar(
        message.notification?.title ?? "New Message",
        message.notification?.body ?? "",
        snackPosition: SnackPosition.TOP,
        onTap: (_) => _handleInAppClick(message),
      );
    } else {
      _local.show(
        id: message.notification.hashCode ?? 0,
        title: message.notification?.title ?? '',
        body: message.notification?.body ?? '',
        notificationDetails:
            const NotificationDetails(android: _androidDetails),
        payload: jsonEncode(message.data), // Keep payload format standardized
      );
    }
  }

  static void _handleInAppClick(RemoteMessage message) {
    // Since _handleNavigation is instance-based, you might need
    // to make it static or use a service locator.
    NotificationService()._handleNavigation(message);
  }

  void _onNotificationClick(NotificationResponse response) {
    if (response.payload != null) {
      try {
        Map<String, dynamic> data = jsonDecode(response.payload!);
        _navigateByType(data['type'] ?? '', data);
      } catch (e) {
        print("Error parsing notification payload: $e");
      }
    }
  }

  void _handleNavigation(RemoteMessage message) {
    _navigateByType(message.data['type'] ?? '', message.data);
  }

  void _navigateByType(String type, Map data) async {
    if (type == "new_product") {
      final productCode = data['product_code'] ?? '';
      final productKey = data['product_key'] ?? '';

      Get.to(() => share(
            product_code: productCode,
            product_key: productKey,
          ));
    }

    if (data['peerId'] == null) return;
    Map<String, dynamic> _map_user = await callCenter.getBuyer(data['peerId']);
    user_model? user = user_model.fromJson(_map_user);

    if (user == null) {
      print("Notification Navigation Error: User object is null.");
      return; // Stop execution before trying to read user!.token
    }
    switch (type) {
      case 'CHAT':
        Get.to(() => PrivateChatPage(
              peerId: data['senderId'],
              peerAvatar:
                  callCenter.convertBufferToUint8List(data['peerAvatar']),
              peerNickname: data['peerNickname'],
              vendor: user,
              token: user.token,
            ));

        break;

      case 'NEW_ORDERS':
        Get.to(() => OrderListScreen(
              user: user,
            ));
        break;

      case 'ORDER_ACCEPTED':
        Get.to(() => OrderListScreen(
              user: user,
            ));
        break;

      case 'ORDER_SHIPPED':
        Get.to(() => OrderListScreen(
              user: user,
            ));
        break;

      case 'ORDER_DELIVERED':
        Get.to(() => OrderListScreen(
              user: user,
            ));
        break;
      case 'standard_auction':
        Get.to(() => AuctionCenterScreen(merchant: user));
        break;
      case 'AUCTION_ENDED':
         Get.to(() => AuctionCenterScreen(merchant: user));
        break;
      case 'ORDER_WIN':
        Get.offAll(() => AuctionDeliveryInfoScreen(
              user: user,
              orderID: data['reference_code'],
              total: data['bid'],
            ));

        break;
      case 'AUCTION_ENDED':
         Get.offAll(() => AuctionDeliveryInfoScreen(
              user: user,
              orderID: data['reference_code'],
              total: data['bid'],
        ));

        break;
      case 'ORDER_READY':
       Get.offAll(() => AuctionDeliveryInfoScreen(
              user: user,
              orderID: data['reference_code'],
              total: data['bid'],
        ));

        break;
    }
  }
}
