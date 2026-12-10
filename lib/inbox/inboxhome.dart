import 'package:aflaosi/models/user_model.dart';
import 'package:aflaosi/utils/utilities.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:aflaosi/Screens/recentChatScreen.dart';

class InboxMain extends StatefulWidget {
  final List<Map<String, dynamic>> inboxMessages;
  final user_model user;
  const InboxMain({Key? key, required this.user, required this.inboxMessages});
  @override
  _InboxMainState createState() =>
      _InboxMainState(inboxMessages: inboxMessages, user: user);
}

class _InboxMainState extends State<InboxMain> {
  // Bubble length state management
  final user_model user;
  final List<Map<String, dynamic>> inboxMessages;
  _InboxMainState({required this.user, required this.inboxMessages});
  late String selectId;
  late int selectAction;
  call_api callCenter = call_api();
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
                backgroundColor: const Color(0xFFF8F9FA),

      appBar: AppBar(
                        backgroundColor: Colors.transparent,

        title: const Text("Inbox", style: TextStyle(color: Colors.black)),
        centerTitle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
        ),
      ),
      body: ListView.builder(
          itemCount: inboxMessages.length,
          itemBuilder: (context, index) {
            return buildItem(context, inboxMessages[index]);
          }),
    );
  }

  Widget buildItem(BuildContext context, Map<String, dynamic>? document) {
    Size size = MediaQuery.of(context).size;
    if (document != null) {
      if (document['peerId'] == user.user_uid) {
        return const SizedBox.shrink();
      } else {
        return Padding(
          padding: EdgeInsets.only(
              left: size.width > 1200 ? size.width * 0.1 : 0,
              right: size.width > 1200 ? size.width * 0.1 : 0),
          child: Container(
            width: size.width > 1200 ? size.width * 0.8 : size.width,
            margin: const EdgeInsets.only(bottom: 10, left: 5, right: 5),
            child: TextButton(
              onPressed: () {
                if (Utilities.isKeyboardShowing()) {
                  Utilities.closeKeyboard(context);
                }

                //update table

                callCenter.updateInbox(
                    document['Id'], document['peerId'], user.authorization);
                Get.to(() => followers(user: user));
              },
              style: ButtonStyle(
                backgroundColor:
                    MaterialStateProperty.all<Color>(Colors.deepPurple),
                shape: MaterialStateProperty.all<OutlinedBorder>(
                  const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                ),
              ),
              child: Row(
                children: <Widget>[
                  Flexible(
                    child: Container(
                      margin: const EdgeInsets.only(left: 20),
                      child: Column(
                        children: <Widget>[
                          Container(
                            alignment: Alignment.centerLeft,
                            margin: const EdgeInsets.fromLTRB(10, 0, 0, 5),
                            child: Text(
                              'New message from ${document['peerName']} ',
                              maxLines: 1,
                              style: TextStyle(color: Colors.black),
                            ),
                          ),
                          Container(
                            alignment: Alignment.centerLeft,
                            margin: const EdgeInsets.fromLTRB(10, 0, 0, 0),
                            child: Text(
                              '${document['time']}',
                              maxLines: 1,
                              style: TextStyle(color: Colors.black),
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }
    } else {
      return const SizedBox.shrink();
    }
  }
}
