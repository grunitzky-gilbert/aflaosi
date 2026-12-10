import 'dart:async';
import 'package:aflaosi/models/follower_model.dart';
import 'package:aflaosi/services/api_calls.dart';

class FollowerProvider {
  FollowerProvider();

  StreamController<List<follower_model>> getStreamEndpoiont(String merchantUid,
      int limit, String? textSearch, String authorizationi) {
    StreamController<List<follower_model>>? myFollowers;
    call_api callCenter = call_api();
    if (textSearch?.isNotEmpty == true) {
    } else {}
    return myFollowers!;
  }
}
