import 'dart:async';
import 'dart:convert';
import 'package:aflaosi/Widgets/cartAnnes.dart';
import 'package:aflaosi/chat/chat_screen.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:aflaosi/utils/debouncer.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:aflaosi/Widgets/loading_view.dart';
import 'package:aflaosi/models/user_model.dart';

class followers extends StatefulWidget {
  final user_model user;
  const followers({Key? key, required this.user});
  @override
  State createState() => followersState(user: user);
}

class followersState extends State<followers> {
  final user_model user;
  followersState({Key? key, required this.user});
  final FirebaseMessaging firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  final ScrollController listScrollController = ScrollController();
  FirebaseAuth auth = FirebaseAuth.instance;
  int _limit = 10;
  final int _limitIncrement = 20;
  String _textSearch = "";
  bool isLoading = false;
  String currentUserId = "";
  // String user_tryp="";
  Debouncer searchDebouncer = Debouncer(milliseconds: 300);
  StreamController<bool> btnClearController = StreamController<bool>();
  TextEditingController searchBarTec = TextEditingController();
  int position = 0;
  late user_model buyers;
  List<dynamic> recentChatData = [];
  List<dynamic> recentChatData2 = [];
  call_api callCenter = call_api();
  bool _isLoading = true;
  @override
  void initState() {
    super.initState();
    loadAllData();
    listScrollController.addListener(scrollListener);
  }

  @override
  void dispose() {
    super.dispose();
    btnClearController.close();
  }

  Future<void> loadAllData() async {
    setState(() => _isLoading = true);
    try {
      await Future.wait<void>([
        getMM(),
      ]);
    } catch (e) {
      print("Error loading data: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> loadAllDataXx(String BusinessName) async {
    setState(() => _isLoading = true);
    try {
      await Future.wait<void>([
        getMMxx(BusinessName),
      ]);
    } catch (e) {
      print("Error loading data: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  getMM() async {
    Map<String, dynamic> value =
        await callCenter.getFollowersXX(user.user_uid, user.authorization);

    if (value['message'] == "Follower Retrieved") {
      setState(() {
        recentChatData = value['data'];
        recentChatData2 = value['data'];
      });
    }
  }

  getMMxx(String businessName) async {
    Map<String, dynamic> value = await callCenter.getFollowersTxtBuy(
        user.user_uid, businessName, user.authorization);
    if (value['message'] == "Follower Retrieved") {
      setState(() {
        recentChatData = value['data'];
      });
    }
  }

  void scrollListener() {
    if (listScrollController.offset >=
            listScrollController.position.maxScrollExtent &&
        !listScrollController.position.outOfRange) {
      setState(() {
        _limit += _limitIncrement;
      });
    }
  }

  Future<bool> onBackPress() {
    return Future.value(true);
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
          },
        ),
        title: const Text(
          "FRIENDS",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        elevation: 4,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(8)),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.only(
          left: kIsWeb ? size.width * 0.1 : 0,
          right:kIsWeb? size.width * 0.1 : 0,

        ),
        child: Center(
          child: SizedBox(
            width: size.width >1200 ? size.width * 0.6 : size.width,
            child: Column(
              children: [
                buildSearchBar(),
                _isLoading
                    ? const LoadingView()
                    : Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.only(top: 8),
                          itemBuilder: (context, index) =>
                              buildItem(context, recentChatData[index]),
                          itemCount: recentChatData.length,
                          controller: listScrollController,
                        ),
                      ),
                if (isLoading) const LoadingView(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: TextFormField(
        textInputAction: TextInputAction.done,
        controller: searchBarTec,
        onFieldSubmitted: (value) {
          searchDebouncer.run(() {
            if (value.isNotEmpty) {
              loadAllDataXx(value);
              setState(() {
                _textSearch = value;
              });
            } else {
              setState(() {
                _textSearch = "";
              });
            }
          });
        },
        decoration: InputDecoration(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          prefixIcon:
              const Icon(Icons.search_rounded, color: Colors.deepPurple),
          labelText: 'Looking for a follower?',
          hintText: "Looking for a follower?",
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.grey, width: 1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.grey, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.deepPurple, width: 2),
          ),
        ),
        style: const TextStyle(fontSize: 13),
      ),
    );
  }

  Widget buildItem(BuildContext context, Map<String, dynamic> userOpp) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.hardEdge,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.memory(
                base64Decode(userOpp['merchant_photo']),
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
                    children: [
                      const Icon(Icons.person,
                          color: Colors.deepPurple, size: 18),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${userOpp['merchant_name']}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.phone,
                          color: Colors.deepPurple, size: 18),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${userOpp['merchant_contact']}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  CartButtonAnn(
                    press: () {
                      Get.to(() => PrivateChatPage(
                            peerId: userOpp['merchant_uid'],
                            peerAvatar: base64Decode(userOpp['merchant_photo']),
                            peerNickname: userOpp['merchant_name'],
                            vendor: user,
                            token: userOpp['token'] ?? "",
                          ));
                    },
                    title: "CHAT",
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
