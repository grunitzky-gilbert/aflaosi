import 'dart:convert';
import 'dart:typed_data';
import 'package:aflaosi/models/cartItem_model.dart';
import 'package:http/http.dart' as http;
import 'dart:convert' as convert;
import 'dart:typed_data' as ty;

class call_api {
  //hase url for the api
  String base_url = "https://aflaosi.com/api";

  // String base_url="https://e9118f7ce145.ngrok-free.app";

  //get the shared product
  Future<Map<String, dynamic>> getShared(
    String product_code,
  ) async {
    final auth_token_end_point =
        Uri.parse("${base_url}/shared/:${product_code}");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    http.Response responsew =
        await http.get(auth_token_end_point, headers: headers_);

    return convert.jsonDecode(responsew.body);
  }

  //get business using merchant_uid

  Future<Map<String, dynamic>> getBusiness_with_id(String merchant_uid) async {
    // Changed: Removed the ':' from the path string
    final endpoint = Uri.parse("${base_url}/businessB/$merchant_uid");

    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };

    final response = await http.get(endpoint, headers: headers_);
    return convert.jsonDecode(response.body);
  }

  //buyer login
  Future<Map<String, dynamic>> buyerSigin(
      String user_email, String user_password) async {
    final auth_token_end_point = Uri.parse("${base_url}/buyerSigin");
    Map notification_data = {
      'user_email': user_email,
      'user_password': user_password,
    };
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final BusinessLogin_data = jsonEncode(notification_data);
    http.Response responsew = await http.post(auth_token_end_point,
        headers: headers_, body: BusinessLogin_data);

    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> notify(
    String recipientToken,
    String type,
    Map<String, dynamic> metadata,
    String authorization,
  ) async {
    final auth_token_end_point = Uri.parse("${base_url}/note");
    Map notification_data = {
      'recipientToken': recipientToken,
      'type': type,
      'metadata': metadata,
    };
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };

    final b_addRegisteredBusiness = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: b_addRegisteredBusiness,
    );
    return convert.jsonDecode(responsew.body);
  }

  //get business token
  Future<String> getToken(String businessId) async {
    //first of all, i have to generate token for a business
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final authTokenEndPoint =
        Uri.parse("$base_url/getBusinessToken/:$businessId");
    http.Response responsew =
        await http.get(authTokenEndPoint, headers: headers_
            // body:b_getToken
            );
    final Map data3 = convert.jsonDecode(responsew.body);
    var message = data3['tokenw'];
    return message;
  }

  Future<String> shortenUrl(String longUrl) async {
    //first of all, i have to generate token for a business
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final authTokenEndPoint = Uri.parse("$base_url/shorten");
    Map notificationData = {
      'longUrl': longUrl,
    };
    final bAddbusiness = jsonEncode(notificationData);
    http.Response responsew = await http.post(authTokenEndPoint,
        headers: headers_, body: bAddbusiness);
    return convert.jsonDecode(responsew.body)['shortUrl'];
  }

  //add bid
  Future<Map<String, dynamic>> addBid(
      double price,
      String bidder_name,
      String bidder_uid,
      String auction_code,
      ty.Uint8List store_image,
      bool approved,
      DateTime time,
      String authorization) async {
    final auth_token_end_point = Uri.parse("${base_url}/addBid");
    Map notification_data = {
      "price": price,
      "bidder_name": bidder_name,
      "bidder_uid": bidder_uid,
      "auction_code": auction_code,
      "approved": approved,
      "store_image": base64Encode(store_image),
      "time": time.toIso8601String()
    };
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}'
    };
    final _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(auth_token_end_point,
        headers: headers_, body: _addProduct);
    return convert.jsonDecode(responsew.body);
  }

  //add an agent
  //add business
  Future<Map<String, dynamic>> addAgent(
      String fName,
      String agentId,
      String agentCountry,
      String agentCity,
      String agentPhoneNumber,
      String agentIP,
      Uint8List agentPicture,
      double agentWallet,
      String agentAuthorization,
      String AgentToken) async {
    final authTokenEndPoint = Uri.parse("$base_url/addAgent");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $agentAuthorization'
    };

    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notificationData = {
      'fName': fName,
      'agentId': agentId,
      'agentCountry': agentCountry,
      'agentCity': agentCity,
      'agentPhoneNumber': agentPhoneNumber,
      'agentIP': agentIP,
      'agentPicture': base64Encode(agentPicture),
      'agentWallet': agentWallet,
      'agentAuthorization': agentAuthorization,
      'AgentToken': AgentToken
    };

    final bAddbusiness = jsonEncode(notificationData);
    final payloadSizeInBytes =
        utf8.encode(convert.jsonEncode(bAddbusiness)).length;
    http.Response responsew = await http.post(authTokenEndPoint,
        headers: headers_, body: bAddbusiness);

    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> getAgent(
    String agentCode,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint = Uri.parse("$base_url/getAgent");
    Map notificationData = {
      "agentCode": agentCode,
    };
    final addProduct = jsonEncode(notificationData);
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);
    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> getAdsProductCode(
    String product_code,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final authTokenEndPoint = Uri.parse("$base_url/getAdsProductCode");
    Map notificationData = {
      "product_code": product_code,
    };
    final addProduct = jsonEncode(notificationData);
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);
    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> getUserBooking(
    String userId,
    int _currentProductPage,
    int _productsPerPage,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint = Uri.parse("$base_url/getBookingByUser");
    Map notificationData = {
      "user_id": userId,
      "currentProductPage": _currentProductPage,
      "productsPerPage": _productsPerPage,
    };
    final addProduct = jsonEncode(notificationData);
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);
    return convert.jsonDecode(responsew.body);
  }

//reward commssion

  //get adsStat
  Future<Map<String, dynamic>> getaffilateSta(
      String productCode, String agentCode, String authorization) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    Map notificationData = {
      'product_code': productCode,
      'agentCode': agentCode
    };
    final addProduct = jsonEncode(notificationData);

    final authTokenEndPoint = Uri.parse("$base_url/getaffilateSta");
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);
    return convert.jsonDecode(responsew.body);
  }

  //add buyer
  Future<Map<String, dynamic>> addBuyer(
      String userName,
      String userPhoneNumber,
      String userCountry,
      String userCity,
      String userEmail,
      String userPassword,
      ty.Uint8List userPhoto,
      String userUid,
      String authorization,
      String token) async {
    final authTokenEndPoint = Uri.parse("$base_url/addBuyer");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };

    Map notificationData = {
      'user_name': userName,
      'user_phone_number': userPhoneNumber,
      'user_country': userCountry,
      'user_city': userCity,
      'user_email': userEmail,
      'user_password': userPassword,
      'user_uid': userUid,
      'user_photo': base64Encode(userPhoto),
      'authorization': authorization,
      'token': token
    };

    final userData = jsonEncode(notificationData);
    final payloadSizeInBytes = utf8.encode(convert.jsonEncode(userData)).length;
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: userData);

    return convert.jsonDecode(responsew.body);
  }

  //convert buffer to Unit8List
  Uint8List convertBufferToUint8List(dynamic bufferData) {
    if (bufferData is Map && bufferData['type'] == 'Buffer') {
      return Uint8List.fromList(List<int>.from(bufferData['data']));
    } else if (bufferData is List<int>) {
      return Uint8List.fromList(bufferData);
    }
    throw Exception('Invalid buffer format');
  }

  Future<Map<String, dynamic>> getBusinessY(
      String business_name, String authorization, int page, int limit) async {
    final auth_token_end_point = Uri.parse(
        "${base_url}/getBusinessY/:${business_name}?page=${page}&limit=${limit}");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}'
    };
    http.Response responsew =
        await http.get(auth_token_end_point, headers: headers_);

    return convert.jsonDecode(responsew.body);
  }

  //get products
  Future<Map<String, dynamic>> getProduct(
      String merchant_uid,
      String authorization,
      int page,
      int limit,
      List<String> categories) async {
    final categoriesParam = categories.join(",");

    final auth_token_end_point = Uri.parse(
        "${base_url}/getProduct/:${merchant_uid}?page=${page}&limit=${limit}&categories=${categoriesParam}");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}'
    };
    http.Response responsew =
        await http.get(auth_token_end_point, headers: headers_);

    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> fetchGroupedProducts() async {
    final response = await http
        .get(Uri.parse('https://aflaosi.com/api/fetchGroupedProducts?limit=3'));

    if (response.statusCode == 200) {
      //final data = json.decode(response.body);
      // final categoriesJson = data['categories'] as Map<String, dynamic>;

      // We return a map where each key is the category name
      // and the value is the raw list of items
      return convert.jsonDecode(response.body);
    } else {
      throw Exception('Failed to load products');
    }
  }

  Future<Map<String, dynamic>> getProductx(
      int page, int limit, List<String> categories) async {
    final categoriesParam = categories.join(",");

    final authTokenEndPoint = Uri.parse(
        "$base_url/getProductX?page=${page}&limit=${limit}&categories=${categoriesParam}");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    http.Response responsew =
        await http.get(authTokenEndPoint, headers: headers_);

    return convert.jsonDecode(responsew.body);
  }

//get pending payments
  Future<Map<String, dynamic>> getPendingPayments(
    String authorizationToken,
    String buyerId,
  ) async {
    try {
      final response = await http.post(
        Uri.parse(
            "https://aflaosi.com/api/watchPay"), // Matches your router mount path
        headers: {
          "Authorization": "Bearer $authorizationToken",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "buyer_id": buyerId, // Sent in the body as expected by your endpoint
        }),
      );

      if (response.statusCode == 200) {
        return convert.jsonDecode(response.body);
      } else {
        return {"message": "Server Error", "data": []};
      }
    } catch (e) {
      return {"message": "Connection Error", "data": []};
    }
  }
//gdt Buyer

  Future<Map<String, dynamic>> getBuyer(
    String user_uid,
  ) async {
    final authTokenEndPoint = Uri.parse("$base_url/getBuyerA/:${user_uid}");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    http.Response responsew =
        await http.get(authTokenEndPoint, headers: headers_);

    return convert.jsonDecode(responsew.body);
  }

//forgot password
  Future<Map<String, dynamic>> forgotPassword(String email) async {
    final authTokenEndPoint = Uri.parse("$base_url/forgot-password");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };

    Map notificationData = {"email": email};

    final addProduct = jsonEncode(notificationData);
    http.Response responsew = await http.post(
      authTokenEndPoint,
      headers: headers_,
      body: addProduct,
    );
    return convert.jsonDecode(responsew.body);
  }

//reset-password
  Future<Map<String, dynamic>> resetPassword(
      String email, String otp, String newPassword) async {
    final authTokenEndPoint = Uri.parse("$base_url/reset-password',");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };

    Map notificationData = {
      "email": email,
      "otp": otp,
      "newPassword": newPassword
    };

    final addProduct = jsonEncode(notificationData);
    http.Response responsew = await http.post(
      authTokenEndPoint,
      headers: headers_,
      body: addProduct,
    );
    return convert.jsonDecode(responsew.body);
  }

  //add auction

  Future<Map<String, dynamic>> addAuction(
      double auctionPrice,
      String item_name,
      String description,
      String auction_code,
      String auctioner_id,
      String color,
      String size,
      String authorization,
      ty.Uint8List produc_front_images,
      ty.Uint8List produc_back_images,
      ty.Uint8List produc_side_images,
      DateTime started_at,
      DateTime ended_at) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}'
    };
    final auth_token_end_point = Uri.parse("${base_url}/addReverseAuction");
    Map notification_data = {
      "auctionPrice": auctionPrice,
      "item_name": item_name,
      "description": description,
      "auction_code": auction_code,
      "auctioner_id": auctioner_id,
      "color": color,
      "size": size,
      'produc_front_images': base64Encode(produc_front_images),
      'produc_back_images': base64Encode(produc_back_images),
      'produc_side_images': base64Encode(produc_side_images),
      "started_at": started_at.toIso8601String(),
      "ended_at": ended_at.toIso8601String()
    };
    final _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(auth_token_end_point,
        headers: headers_, body: _addProduct);
    return convert.jsonDecode(responsew.body);
  }
//verify payment

  Future<Map<String, dynamic>> verifyPay(
      String reference, String authorization) async {
    final authTokenEndPoint =
        Uri.parse("$base_url/payments/verify?reference=${reference}");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    http.Response responsew = await http.get(
      authTokenEndPoint,
      headers: headers_,
    );
    return convert.jsonDecode(responsew.body);
  }

  //verify payment otp
  Future<Map<String, dynamic>> payVerifytop(
      String otp, String reference, String authorization) async {
    final authTokenEndPoint = Uri.parse("$base_url/payments/submit-otp");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };

    Map notificationData = {
      "otp": otp,
      "reference": reference,
    };

    final addProduct = jsonEncode(notificationData);
    http.Response responsew = await http.post(
      authTokenEndPoint,
      headers: headers_,
      body: addProduct,
    );
    return convert.jsonDecode(responsew.body);
  }

  //verify booking otp
  Future<Map<String, dynamic>> bookingVerifytop(
      String otp, String reference, String authorization) async {
    final authTokenEndPoint = Uri.parse("$base_url/bookings/submit-otp");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };

    Map notificationData = {
      "otp": otp,
      "reference": reference,
    };

    final addProduct = jsonEncode(notificationData);
    http.Response responsew = await http.post(
      authTokenEndPoint,
      headers: headers_,
      body: addProduct,
    );
    return convert.jsonDecode(responsew.body);
  }

  //verification for booking
  Future<Map<String, dynamic>> bookingVerifyPay(
      String reference, String authorization) async {
    final authTokenEndPoint =
        Uri.parse("$base_url/bookings/verify?reference=${reference}");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    http.Response responsew = await http.get(
      authTokenEndPoint,
      headers: headers_,
    );
    return convert.jsonDecode(responsew.body);
  }

  //pay for booking
  Future<Map<String, dynamic>> bookingspay(
      String email,
      double amount,
      String method,
      String phone,
      String network,
      String bookId,
      String agentCode,
      String authorization) async {
    final authTokenEndPoint =
        Uri.parse("$base_url/bookings/initialize_bookPayment");
    Map notificationData = {
      "email": email,
      "amount": amount.ceil(),
      "method": method,
      "phone": phone,
      "network": network,
      "bookId": bookId,
      "agentCode": agentCode
    };
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final addProduct = jsonEncode(notificationData);
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);
    return convert.jsonDecode(responsew.body);
  }

  //pay for oder

  Future<Map<String, dynamic>> pay(
      String email,
      double amount,
      String method,
      String phone,
      String network,
      String orderID,
      String authorization) async {
    final authTokenEndPoint =
        Uri.parse("$base_url/payments/initialize-payment");
    Map notificationData = {
      "email": email,
      "amount": amount.ceil(),
      "method": method,
      "phone": phone,
      "network": network,
      "orderID": orderID,
    };
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final addProduct = jsonEncode(notificationData);
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);
    return convert.jsonDecode(responsew.body);
  }

  //get bids
  Future<Map<String, dynamic>> getBid(
      String auction_code, String authorization) async {
    final auth_token_end_point =
        Uri.parse("${base_url}/getBid/:${auction_code}");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}'
    };
    http.Response responsew =
        await http.get(auth_token_end_point, headers: headers_);
    return convert.jsonDecode(responsew.body);
  }

  //add to cart
  Future<Map<String, dynamic>> addToCart(
      double price,
      String productCode,
      String userId,
      int quantity,
      String productName,
      String itemColor,
      String itemSize,
      String status,
      String merchantUid,
      Uint8List producFrontImages,
      Uint8List producBackImages,
      Uint8List producSideImages,
      String authorization,
      String refererCode) async {
    final authTokenEndPoint = Uri.parse("$base_url/addCartItem");
    Map notificationData = {
      "price": price,
      "product_code": productCode,
      "user_id": userId,
      "quantity": quantity,
      "productName": productName,
      "itemColor": itemColor,
      "itemSize": itemSize,
      "merchant_uid": merchantUid,
      "status": status,
      "produc_front_images": base64Encode(producFrontImages),
      "produc_back_images": base64Encode(producBackImages),
      "produc_side_images": base64Encode(producSideImages),
      "refererCode": refererCode
    };
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final addProduct = jsonEncode(notificationData);
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);
    return convert.jsonDecode(responsew.body);
  }

  //update order id
  Future<Map<String, dynamic>> updateID(
      String oldid, String newid, String authorization) async {
    final authTokenEndPoint = Uri.parse("$base_url/updateOrId/updateReference");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}'
    };
    Map notificationData = {
      "oldReference": oldid,
      "newReference": newid,
    };

    String addProduct = jsonEncode(notificationData);
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);
    return convert.jsonDecode(responsew.body);
  }

  //add Store performance

  Future<Map<String, dynamic>> storePeformance(
      String merchantName,
      String merchantUid,
      int visitor,
      int phoneNumber,
      int whatsapp,
      int chat,
      String authorization) async {
    final authTokenEndPoint =
        Uri.parse("$base_url/addStorePerfomance_first_time");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notificationData = {
      "merchantName": merchantName,
      "merchant_uid": merchantUid,
      "visitor": visitor,
      "phone_number": phoneNumber,
      "whatsapp": whatsapp,
      "chat": chat,
    };
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    String addProduct = jsonEncode(notificationData);
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);
    return convert.jsonDecode(responsew.body);
  }

  //get store performance
  Future<Map<String, dynamic>> getReview(
    String productId,
  ) async {
    final authTokenEndPoint = Uri.parse("$base_url/review/:$productId");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    http.Response responsew =
        await http.get(authTokenEndPoint, headers: headers_);

    return convert.jsonDecode(responsew.body);
  }

//add review
  Future<Map<String, dynamic>> addReview(
      String merchantId,
      String delivery_status,
      String customerId,
      double rating,
      String review,
      DateTime delivery_date,
      String orderID,
      String authorization) async {
    final authTokenEndPoint = Uri.parse("$base_url/review/addReview");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notificationData = {
      "merchantId": merchantId,
      "delivery_status": delivery_status,
      "customerId": customerId,
      "rating": rating,
      "review": review,
      "delivery_date": delivery_date,
      "orderID": orderID,
    };
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    String addProduct = jsonEncode(notificationData);
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);
    return convert.jsonDecode(responsew.body);
  }

  //get store performance
  Future<Map<String, dynamic>> getStorePerformance(
      String merchantUid, String authorization) async {
    final authTokenEndPoint = Uri.parse("$base_url/getStorePeformance");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    Map notificationData = {
      "merchant_uid": merchantUid,
    };
    final addProduct = jsonEncode(notificationData);

    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);

    return convert.jsonDecode(responsew.body);
  }

  //get store performance
  Future<Map<String, dynamic>> getProductMerhcnatUis(
      String merchant_uid,
      String authorization,
      int page,
      int limit,
      List<String> categories) async {
    final auth_token_end_point = Uri.parse(
        "${base_url}/getProduct/:${merchant_uid}?page=${page}&limit=${limit}&categories=${categories}");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}'
    };
    http.Response responsew =
        await http.get(auth_token_end_point, headers: headers_);

    return convert.jsonDecode(responsew.body);
  }

  //get followers
  Future<Map<String, dynamic>> getFollowers(
      String merchantUid, String authorization) async {
    final authTokenEndPoint = Uri.parse("$base_url/getFollowers/:$merchantUid");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    http.Response responsew =
        await http.get(authTokenEndPoint, headers: headers_);
    return convert.jsonDecode(responsew.body);
  }

  //search followers on buyer name
  Future<Map<String, dynamic>> getFollowersTxt(
      String buyerName, String authorization) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint =
        Uri.parse("$base_url/getFollowersTxt/:$buyerName");
    http.Response responsew =
        await http.get(authTokenEndPoint, headers: headers_);
    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> getFollowersTxtBuy(
      String buyer_uid, String merchantName, String authorization) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint = Uri.parse(
        "$base_url/getFollowersTxtBuy/:$merchantName?buyer_uid=${buyer_uid}");
    http.Response responsew =
        await http.get(authTokenEndPoint, headers: headers_);
    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> getFollowersXX(
      String buyerUid, String authorization) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint = Uri.parse("$base_url/getFollowersXX/:$buyerUid");
    http.Response responsew =
        await http.get(authTokenEndPoint, headers: headers_);
    return convert.jsonDecode(responsew.body);
  }

//get reverse auction by auctioner id
  Future<Map<String, dynamic>> getReverseAuctions(
      String authorization, String auctionerId) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint =
        Uri.parse("$base_url/getAllReverseAuction/:${auctionerId}?");
    http.Response responsew =
        await http.get(authTokenEndPoint, headers: headers_);

    return convert.jsonDecode(responsew.body);
  }

  //get auctions using auctioner_id
  Future<Map<String, dynamic>> getBAuctions(
      String authorization, String auctionerId, int page, int limit) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint = Uri.parse(
        "$base_url/getAllAuctionByMerchantID/:${auctionerId}?page=${page}&limit=${limit}");
    http.Response responsew =
        await http.get(authTokenEndPoint, headers: headers_);

    return convert.jsonDecode(responsew.body);
  }

  //get all auction
  Future<Map<String, dynamic>> getAllAuctions(
      String authorization, int page, int limit) async {
    final auth_token_end_point =
        Uri.parse("${base_url}/getAllAuction?page=${page}&limit=${limit}");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}'
    };
    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );
    return convert.jsonDecode(responsew.body);
  }

  //update auction Status
  Future<Map<String, dynamic>> updateAuctionState(
    String auctionCode,
    String authorization,
  ) async {
    final authTokenEndPoint = Uri.parse("$base_url/updateAuctionStattus");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    Map notificationData = {
      auctionCode: auctionCode,
    };
    String addProduct = jsonEncode(notificationData);
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);

    return convert.jsonDecode(responsew.body);
  }

  //update bid Status
  Future<Map<String, dynamic>> updateBidStattus(
      String auctionCode, String authorization, String bidder_uid) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint = Uri.parse("$base_url/updateBidStattus");
    Map notificationData = {
      "auction_code": auctionCode,
      "bidder_uid": bidder_uid
    };
    String addProduct = jsonEncode(notificationData);
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);
    return convert.jsonDecode(responsew.body);
  }

  //get products image
  Future<Map<String, dynamic>> getProductImage(
      String productCode, String authorization) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint =
        Uri.parse("$base_url/getProductImage/:$productCode");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    http.Response responsew =
        await http.get(authTokenEndPoint, headers: headers_);

    return convert.jsonDecode(responsew.body)!;
  }

  //get order id
  Future<Map<String, dynamic>> getOrderStatus(
      String orderID, String merchantUid, String authorization) async {
    final authTokenEndPoint = Uri.parse("$base_url/getOrderStatus");
    Map notificationData = {"orderID": orderID, "merchant_uid": merchantUid};
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final addProduct = jsonEncode(notificationData);

    http.Response responsew = await http.post(
      authTokenEndPoint,
      headers: headers_,
      body: addProduct,
    );

    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> getOrderStatusPending(
      String status, String merchantUid, String authorization) async {
    final authTokenEndPoint = Uri.parse("$base_url/getOrderStatusPending");
    Map notificationData = {"status": status, "merchant_uid": merchantUid};
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final addProduct = jsonEncode(notificationData);

    http.Response responsew = await http.post(
      authTokenEndPoint,
      headers: headers_,
      body: addProduct,
    );

    return convert.jsonDecode(responsew.body);
  }

  //update order status
  Future<Map<String, dynamic>> updateOrderStatus(
    String orderID,
    String merchantUid,
    String status,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint = Uri.parse("$base_url/updateOrderStatus");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notificationData = {
      'orderID': orderID,
      'merchant_uid': merchantUid,
      'status': status,
    };
    final addProduct = jsonEncode(notificationData);
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);

    return convert.jsonDecode(responsew.body);
  }

  //add follower
  Future<Map<String, dynamic>> addFollower(
      String buyerName,
      String buyerUid,
      Uint8List buyPhoto,
      String buyerContact,
      String merchantName,
      String merchantUid,
      Uint8List merchantPhoto,
      String merchantContact,
      DateTime time,
      String authorization) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint = Uri.parse("$base_url/addFollower");
    Map notificationData = {
      'buyer_name': buyerName,
      'buyer_uid': buyerUid,
      'buy_photo': base64Encode(buyPhoto),
      'buyer_contact': buyerContact,
      'merchant_name': merchantName,
      'merchant_uid': merchantUid,
      'merchant_photo': base64Encode(merchantPhoto),
      'merchant_contact': merchantContact,
      'time': time.toIso8601String(),
    };
    String addProduct = jsonEncode(notificationData);

    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);
    return convert.jsonDecode(responsew.body);
  }

  //add offline order
  Future<Map<String, dynamic>> addOfflineOrder(String orderID, String userId,
      List<cartItem_model> items, String authorization) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint = Uri.parse("$base_url/addOfflineOrders");

    Map notificationData = {
      'orderID': orderID,
      'user_id': userId,
      'items': items.map((p) => p.toJson()).toList()
    };
    String addProduct = jsonEncode(notificationData);
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);

    return convert.jsonDecode(responsew.body);
  }

  //add order
  Future<Map<String, dynamic>> addOrder(String orderID, String userId,
      List<cartItem_model> items, String authorization) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint = Uri.parse("$base_url/addOrders");

    Map notificationData = {
      'orderID': orderID,
      'user_id': userId,
      'items': items.map((p) => p.toJson()).toList()
    };
    String addProduct = jsonEncode(notificationData);
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);

    return convert.jsonDecode(responsew.body);
  }

  //add delivery address

  Future<Map<String, dynamic>> addOrderAddress(
      DateTime date,
      String userName,
      String address,
      String countryCode,
      String phone,
      String userId,
      String orderID,
      String country,
      String city,
      String authorization,
      String defaultaddress,
      double latitude,
      double longitude) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint = Uri.parse("$base_url/addOrdersAddress");
    Map notificationData = {
      'date': date.toIso8601String(),
      'user_name': userName,
      'address': address,
      'countryCode': countryCode,
      'phone': phone,
      'userId': userId,
      'orderID': orderID,
      'country': country,
      'city': city,
      'defaultaddress': defaultaddress,
      'latitude': latitude,
      'longitude': longitude
    };
    String addProduct = jsonEncode(notificationData);

    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);

    return convert.jsonDecode(responsew.body);
  }

  //get orders base on the business id
  Future<Map<String, dynamic>> getOrder(
    String merchantUid,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint = Uri.parse("$base_url/getOrder/:$merchantUid");
    http.Response responsew =
        await http.get(authTokenEndPoint, headers: headers_);

    return convert.jsonDecode(responsew.body)!;
  }

  Future<Map<String, dynamic>> getOrderX(
    String userId,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint = Uri.parse("$base_url/getOrderX/:$userId");
    http.Response responsew =
        await http.get(authTokenEndPoint, headers: headers_);

    return convert.jsonDecode(responsew.body)!;
  }

  Future<Map<String, dynamic>> getOrderXxx(
    String orderID,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint = Uri.parse("$base_url/getOrderXxx/:$orderID");
    http.Response responsew =
        await http.get(authTokenEndPoint, headers: headers_);

    return convert.jsonDecode(responsew.body)!;
  }

  Future<Map<String, dynamic>> getCart(String userId) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final authTokenEndPoint = Uri.parse("$base_url/getCart/:$userId");
    http.Response responsew =
        await http.get(authTokenEndPoint, headers: headers_);

    return convert.jsonDecode(responsew.body)!;
  }

  Future<Map<String, dynamic>> addOrderStatus(
    String orderID,
    String merchantUid,
    String status,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint = Uri.parse("$base_url/addOrderStatus");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notificationData = {
      'orderID': orderID,
      'merchant_uid': merchantUid,
      'status': status,
    };
    String addProduct = jsonEncode(notificationData);
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);
    return convert.jsonDecode(responsew.body);
  }

  //add orderstat

  Future<Map<String, dynamic>> UpdateOrderStat(
      int id, int productQuantity, String authorization) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint = Uri.parse("$base_url/updateOrdeStat");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notificationData = {
      'id': id,
      'product_quantity': productQuantity,
    };
    final addProduct = jsonEncode(notificationData);
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);

    return convert.jsonDecode(responsew.body);
  }

//get order statistic using busines id
  Future<Map<String, dynamic>> getOrderStats(
    String merchantUid,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint = Uri.parse("$base_url/getOrderStat/:$merchantUid");

    http.Response responsew =
        await http.get(authTokenEndPoint, headers: headers_);

    return convert.jsonDecode(responsew.body);
  }

  //get delivery details base on the the order id
  Future<Map<String, dynamic>> getOrderDeliveryAddress(
    String orerID,
    String authorization,
  ) async {
    Map notificationData = {"orerID": orerID};
    String addProduct = jsonEncode(notificationData);

    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint = Uri.parse("$base_url/getOrderDelivery");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};

    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);
    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> getOrderDeliveryUserrr(
    String userId,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint =
        Uri.parse("$base_url/getOrderDeliveryUser/:$userId");
    http.Response responsew =
        await http.get(authTokenEndPoint, headers: headers_);
    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> getDefaultOrderDeliveryUser(
    String userId,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint =
        Uri.parse("$base_url/getDefaultOrderDeliveryUser/:$userId");
    http.Response responsew =
        await http.get(authTokenEndPoint, headers: headers_);
    return convert.jsonDecode(responsew.body);
  }

//get food
  Future<Map<String, dynamic>> getFood(
      String merchant_uid, String authorization, int page, int limit) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}'
    };
    final auth_token_end_point = Uri.parse(
        "${base_url}/getFood/:${merchant_uid}?page=${page}&limit=${limit}");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};

    http.Response responsew =
        await http.get(auth_token_end_point, headers: headers_);

    return convert.jsonDecode(responsew.body);
  }

  //get food
  Future<Map<String, dynamic>> getFoodX(int page, int limit) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final auth_token_end_point =
        Uri.parse("${base_url}/getFoodX?page=${page}&limit=${limit}");

    http.Response responsew =
        await http.get(auth_token_end_point, headers: headers_);

    return convert.jsonDecode(responsew.body);
  }

  //add food image
  Future<Map<String, dynamic>> updateCartQuantity(
    String userId,
    String productCode,
    int quantity,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final authTokenEndPoint = Uri.parse("$base_url/updateCartItemQuantity");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notificationData = {
      'user_id': userId,
      'product_code': productCode,
      'quantity': quantity,
    };
    String addProduct = jsonEncode(notificationData);
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);
    return convert.jsonDecode(responsew.body);
  }

  //addToCart delete cart
  Future<Map<String, dynamic>> deleteCartItem(
    String userId,
    String productCode,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final authTokenEndPoint = Uri.parse("$base_url/deleteCartItem");
    Map notificationData = {
      'user_id': userId,
      'product_code': productCode,
    };
    String addProduct = jsonEncode(notificationData);
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);
    return convert.jsonDecode(responsew.body);
  }

  //get vehicles
  Future<Map<String, dynamic>> getVehicle(
      String merchant_uid, String authorization, int page, int limit) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}'
    };
    final auth_token_end_point = Uri.parse(
        "${base_url}/getVehicle/:${merchant_uid}?page=${page}&limit=${limit}");

    http.Response responsew =
        await http.get(auth_token_end_point, headers: headers_);

    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> getVehicleX(int page, int limit) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final authTokenEndPoint =
        Uri.parse("$base_url/getVehicleX?page=${page}&limit=${limit}");

    http.Response responsew =
        await http.get(authTokenEndPoint, headers: headers_);

    return convert.jsonDecode(responsew.body);
  }

  //get phone
  Future<Map<String, dynamic>> getPhone(
      String merchant_uid, String authorization, int page, int limit) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}'
    };
    final auth_token_end_point = Uri.parse(
        "${base_url}/getPhone/:${merchant_uid}?page=${page}&limit=${limit}");

    http.Response responsew =
        await http.get(auth_token_end_point, headers: headers_);
    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> getPhoneX(int page, int limit) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final authTokenEndPoint =
        Uri.parse("$base_url/getPhoneX?page=${page}&limit=${limit}");

    http.Response responsew =
        await http.get(authTokenEndPoint, headers: headers_);
    return convert.jsonDecode(responsew.body);
  }

//get land
  Future<Map<String, dynamic>> getLand(
      String merchant_uid, String authorization, int page, int limit) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}'
    };
    final auth_token_end_point = Uri.parse(
        "${base_url}/getLand/:${merchant_uid}?page=${page}&limit=${limit}");

    http.Response responsew =
        await http.get(auth_token_end_point, headers: headers_);

    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> getLandX(int page, int limit) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final authTokenEndPoint =
        Uri.parse("$base_url/getLandX?page=${page}&limit=${limit}");

    http.Response responsew =
        await http.get(authTokenEndPoint, headers: headers_);

    return convert.jsonDecode(responsew.body);
  }

  //add bookings
  Future<Map<String, dynamic>> addBookings(
      String contactPersonName,
      String contactPersonPhonenumber,
      String userId,
      String agentEngagedName,
      String agentEngagedPhone,
      String agentCode,
      String missionStatus,
      String itemName,
      double itemPrice,
      String itemCode,
      String merchantUid,
      DateTime bookedDate,
      DateTime dateApply,
      String authorization,
      ty.Uint8List producFrontImages,
      ty.Uint8List producBackImages,
      ty.Uint8List producSideImages,
      String payment_status,
      String bookId,
      String latitude,
      String longitude,
      String handshake,
      String meetupAddress) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint = Uri.parse("$base_url/addBookings");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notificationData = {
      'contact_person_name': contactPersonName,
      'contact_person_phoneNumber': contactPersonPhonenumber,
      'user_id': userId,
      'agent_engaged_name': agentEngagedName,
      'agent_engaged_phone': agentEngagedPhone,
      'agentCode': agentCode,
      'missionStatus': missionStatus,
      'item_name': itemName,
      'merchant_uid': merchantUid,
      'item_price': itemPrice,
      'item_code': itemCode,
      'bookedDate': bookedDate.toIso8601String(),
      'dateApply': dateApply.toIso8601String(),
      'produc_front_images': base64Encode(producFrontImages),
      'produc_back_images': base64Encode(producBackImages),
      'produc_side_images': base64Encode(producSideImages),
      'payment_status': payment_status,
      'bookId': bookId
    };
    String addProduct = jsonEncode(notificationData);
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);
    return convert.jsonDecode(responsew.body);
  }

//get room

  Future<Map<String, dynamic>> getRoom(
      String merchant_uid, String authorization, int page, int limit) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}'
    };
    final auth_token_end_point = Uri.parse(
        "${base_url}/getRoom/:${merchant_uid}?page=${page}&limit=${limit}");

    http.Response responsew =
        await http.get(auth_token_end_point, headers: headers_);

    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> getBusinessX(int page, int limit) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final auth_token_end_point =
        Uri.parse("${base_url}/getBusinessX?page=${page}&limit=${limit}");
    http.Response responsew =
        await http.get(auth_token_end_point, headers: headers_);
    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> getBlogById(
    String blogId,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/blog/${blogId}",
    );

    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );
    //print("token ${data3}");
    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> getBlog(
    int page,
    int limit,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/getBlogx?page=${page}&limit=${limit}",
    );

    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );
    //print("token ${data3}");
    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> getMerchantInventory(String merchantUid) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final auth_token_end_point =
        Uri.parse("${base_url}/businessSearch/$merchantUid");
    http.Response responsew =
        await http.get(auth_token_end_point, headers: headers_);
    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> getBusinessXO(
      String search, int page, int limit) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final auth_token_end_point = Uri.parse(
        "${base_url}/getBusinessXO?search=${search}&page=${page}&limit=${limit}");
    http.Response responsew =
        await http.get(auth_token_end_point, headers: headers_);
    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> getRoomX(int page, int limit) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final auth_token_end_point =
        Uri.parse("${base_url}/getRoomX?page=${page}&limit=${limit}");
    http.Response responsew =
        await http.get(auth_token_end_point, headers: headers_);

    return convert.jsonDecode(responsew.body);
  }

  //add stat
  Future<Map<String, dynamic>> addStat(
      String itemName,
      String productCode,
      String agentCode,
      String merchantUid,
      int quantityBought,
      int visitor,
      int orders,
      double commissionMade,
      String authorization) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint =
        Uri.parse("$base_url/addaffilateSta/recordAffiliateStat");
    Map notificationData = {
      "itemName": itemName,
      "product_code": productCode,
      "agentCode": agentCode,
      "merchantUid": merchantUid,
      "quantityBought": quantityBought,
      "visitor": visitor,
      "orders": orders,
      'commissionMade': commissionMade
    };
    final addProduct = jsonEncode(notificationData);
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);
    return convert.jsonDecode(responsew.body);
  }

//update refStata
  Future<Map<String, dynamic>> updateAffiliate(
    int visitor,
    int orders,
    double commissionMade,
    int quantityBought,
    String agentCode,
    String productCode,
    int id,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint = Uri.parse("$base_url/updateAffiliate");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notificationData = {
      "visitor": visitor,
      "orders": orders,
      "commissionMade": commissionMade,
      "quantityBought": quantityBought,
      "agentCode": agentCode,
      "product_code": productCode,
      "id": id
    };
    final addProduct = jsonEncode(notificationData);
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);

    return convert.jsonDecode(responsew.body);
  }

//add initial product into the product performance table

  Future<Map<String, dynamic>> updateProductPerformance(
    String productCode,
    int visitor,
    int ordered,
    int whatsapp,
    int chat,
    int id,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint = Uri.parse("$base_url/updateProductPerformance");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notificationData = {
      "product_code": productCode,
      "visitor": visitor,
      "ordered": ordered,
      "whatsapp": whatsapp,
      "chat": chat,
      "id": id
    };
    final addProduct = jsonEncode(notificationData);
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);

    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> updateStorePerformance(
    int id,
    int visitor,
    int phoneNumber,
    int whatsapp,
    int chat,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint = Uri.parse("$base_url/updateStorePerformance");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notificationData = {
      "id": id,
      "visitor": visitor,
      "phone_number": phoneNumber,
      "whatsapp": whatsapp,
      "whatsapp": whatsapp,
      "chat": chat
    };
    final addProduct = jsonEncode(notificationData);
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);

    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> addProductPerfomance_first_time(
      String merchantUid,
      String productCode,
      String merchantName,
      int visitor,
      int ordered,
      int whatsapp,
      int chat,
      String authorization,
      String productName) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint =
        Uri.parse("$base_url/addProductPerfomance_first_time");
    Map notificationData = {
      "merchant_uid": merchantUid,
      "product_code": productCode,
      "merchantName": merchantName,
      "product_name": productName,
      "visitor": visitor,
      "ordered": ordered,
      "whatsapp": whatsapp,
      "chat": chat,
    };
    String addProduct = jsonEncode(notificationData);
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);

    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> addStorePerfomance_first_time(
    String merchantUid,
    String merchantName,
    int visitor,
    int phoneNumber,
    int whatsapp,
    int chat,
    DateTime date,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint =
        Uri.parse("$base_url/addStorePerfomance_first_time");
    Map notificationData = {
      "merchant_uid": merchantUid,
      "merchantName": merchantName,
      "visitor": visitor,
      "phone_number": phoneNumber,
      "whatsapp": whatsapp,
      "chat": chat,
      "date": date.toIso8601String()
    };
    String addProduct = jsonEncode(notificationData);
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);

    return convert.jsonDecode(responsew.body);
  }

//check account
  Future<bool> checkAccount(String business_id) async {
    //first of all, i have to generate token for a business
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/getSuspended/:${business_id}",
    );
    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
      // body:b_getToken
    );
    final Map data3 = convert.jsonDecode(responsew.body);
    bool message = data3['status'];
    return message;
  }
//merchant account edit endpoint

  Future<Map<String, dynamic>> Update_user_name(
    String userUid,
    String userName,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint = Uri.parse("$base_url/Update_user_name");
    Map notificationData = {
      "user_uid": userUid,
      "user_name": userName,
    };
    String addProduct = convert.json.encode(notificationData);
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);

    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> Update_user_phone(
    String userUid,
    String userPhoneNumber,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint = Uri.parse("$base_url/Update_user_phone");
    Map notificationData = {
      "user_uid": userUid,
      "user_name": userPhoneNumber,
    };
    String addProduct = jsonEncode(notificationData);
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);

    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> deleteBuyer(
    String userUid,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint = Uri.parse("$base_url/deleteBuyer");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notificationData = {
      "user_uid": userUid,
    };
    String addProduct = convert.json.encode(notificationData);
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);

    return convert.jsonDecode(responsew.body);
  }
//product management endpoint
  //edit food price

  //edit phone quantity
  Future<String> Update_PhoneQuantity(String productCode, String merchantUid,
      int productQuantity, String authorization) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint = Uri.parse("$base_url/editPhoneQuantity");
    Map notificationData = {
      "product_code": productCode,
      "merchant_uid": merchantUid,
      "productQuantity": productQuantity,
    };
    String addProduct = convert.json.encode(notificationData);
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);
    final Map data3 = convert.jsonDecode(responsew.body);
    var message = data3['message'];

    return message;
  }

  //add to inbox
  Future<String> addToInbox(
    String peerId,
    String peerName,
    String messageA,
    DateTime time,
    String status,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint = Uri.parse("$base_url/addToInbox");
    Map notificationData = {
      "peerId": peerId,
      "peerName": peerName,
      "message": messageA,
      "time": time.toIso8601String(),
      "status": status,
    };
    String addProduct = convert.json.encode(notificationData);
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);
    final Map data3 = convert.jsonDecode(responsew.body);
    var message = data3['message'];

    return message;
  }

  Future<Map<String, dynamic>> search(
    String search,
    int Limit,
    int page,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final auth_token_end_point =
        Uri.parse("${base_url}/serach/:${search}?Limit=${Limit}&page=${page}");
    http.Response responsew =
        await http.get(auth_token_end_point, headers: headers_);

    return convert.jsonDecode(responsew.body)!;
  }

  //chatting endpoints

  //send message
  Future<Map<String, dynamic>> sendMessage(
    String sender,
    String receiver,
    String messagew,
    String name,
    ty.Uint8List image,
    DateTime timestamp,
    String authorization,
    String who,
    int type,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint = Uri.parse("$base_url/sendMessage");
    Map notificationData = {
      "sender": sender,
      "messagew": messagew,
      "name": name,
      "image": base64Encode(image),
      "receiver": receiver,
      "who": who,
      "type": type,
      "timestamp": timestamp.toIso8601String()
    };
    final addProduct = jsonEncode(notificationData);
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);
    return convert.jsonDecode(responsew.body);
  }

  //get messages
  Future<Map<String, dynamic>> getMessages(
      String sender, String receiver, String authorization) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint = Uri.parse("$base_url/getMessage");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notificationData = {"sender": sender, "receiver": receiver};
    final addProduct = jsonEncode(notificationData);

    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);

    return convert.jsonDecode(responsew.body);
  }

  //get inbox
  Future<Map<String, dynamic>> getInbox(
      String peerId, String authorization) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint = Uri.parse("$base_url/getInbox");
    Map notificationData = {"peerId": peerId};
    final addProduct = jsonEncode(notificationData);

    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);

    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> updateInbox(
      String peerId, String id, String authorization) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint = Uri.parse("$base_url/updateInbox");
    Map notificationData = {"peerId": peerId, "id": id};
    final addProduct = jsonEncode(notificationData);

    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);

    return convert.jsonDecode(responsew.body);
  }

  //send notification
  Future<String> getNotification(String title, String body, String tokens,
      DateTime datae, String authorization) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    final authTokenEndPoint = Uri.parse("$base_url/send-notification");
    Map notificationData = {
      title: title,
      body: body,
      tokens: tokens,
      datae: datae.toIso8601String()
    };
    final addProduct = convert.json.encode(notificationData);

    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);
    final Map data3 = convert.jsonDecode(responsew.body);

    return data3['message'];
  }

  //get product performance
  Future<Map<String, dynamic>> getProductPerformance(
      String productCode, String authorization) async {
    final authTokenEndPoint =
        Uri.parse("$base_url/getProductPerformance/:$productCode");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    http.Response responsew =
        await http.get(authTokenEndPoint, headers: headers_);

    return convert.jsonDecode(responsew.body);
  }

  //Update booking
  Future<Map<String, dynamic>> bookingUpdate(
      String id, String status_, String authorization) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer $authorization'
    };
    Map notificationData = {'id': id, 'status_': status_};
    final addProduct = jsonEncode(notificationData);

    final authTokenEndPoint = Uri.parse("$base_url/bookingStatuUpdate");
    http.Response responsew =
        await http.post(authTokenEndPoint, headers: headers_, body: addProduct);
    return convert.jsonDecode(responsew.body);
  }

/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
}
