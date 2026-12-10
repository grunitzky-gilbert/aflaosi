import 'dart:async';
import 'dart:typed_data';
import 'package:aflaosi/models/user_model.dart';
import 'package:aflaosi/services/api_calls.dart';

class privateChatProvider {
  privateChatProvider();

  String? getPref(String key) {
    return null;

    //return prefs.getString(key);
  }

  List<dynamic> getChatStream(
      user_model vendor, String sender, String receiver, int limit) {
    List<dynamic>? controller = [];
    call_api callCenter = call_api();
    callCenter
        .getMessages(sender, receiver, vendor.authorization)
        .then((value) {
      controller = value['data'];
    });

    return controller!;
  }

  Future<void> sendMessage(
      user_model vendor,
      String content,
      int type,
      String currentUserId,
      String peerId,
      String name,
      Uint8List avatar,
      String rToken) async {
    call_api callCenter = call_api();
    callCenter
        .sendMessage(vendor.user_uid, peerId, content, vendor.user_name, avatar,
            DateTime.now(), vendor.authorization, vendor.user_uid, type)
        .then((value) {
      if (value['message'] == "message sent successful") {
        callCenter.addToInbox(currentUserId, name, content, DateTime.now(),
            "not_opened", vendor.authorization);
        callCenter.getNotification("New message from $name", content,
            vendor.token, DateTime.now(), vendor.authorization);
      }
    });
  }
}

class TypeMessage {
  static const text = 0;
  static const image = 1;
  static const sticker = 2;
}
