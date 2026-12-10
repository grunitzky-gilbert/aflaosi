import 'dart:convert';
import 'dart:typed_data';

import 'package:aflaosi/services/api_calls.dart';

class cartItem_model {
  final double price;
  final String product_code;
  final String user_id;
  int quantity;
  final String productName;
  final String itemColor;
  final String itemSize;
  final String status;
  final String merchant_uid;
  final Uint8List produc_front_images;
  final Uint8List produc_back_images;
  final Uint8List produc_side_images;
  final String agentCode;

  cartItem_model(
      {required this.produc_front_images,
      required this.produc_back_images,
      required this.produc_side_images,
      required this.price,
      required this.product_code,
      required this.user_id,
      required this.quantity,
      required this.productName,
      required this.status,
      required this.itemColor,
      required this.itemSize,
      required this.merchant_uid,
      required this.agentCode});
  Uint8List convertBufferToUint8List(dynamic bufferData) {
    if (bufferData is Map && bufferData['type'] == 'Buffer') {
      return Uint8List.fromList(List<int>.from(bufferData['data']));
    } else if (bufferData is List<int>) {
      return Uint8List.fromList(bufferData);
    }
    throw Exception('Invalid buffer format');
  }

  Map<String, dynamic> toJson() {
    return {
      'product_code': product_code,
      'productName': productName,
      'price': price,
      'quantity': quantity,
      'itemColor': itemColor,
      'itemSize': itemSize,
      'merchant_uid': merchant_uid,
      'status': status,
      'user_id': user_id,
      'produc_front_images': base64Encode(produc_front_images),
      'produc_back_images': base64Encode(produc_back_images),
      'produc_side_images': base64Encode(produc_side_images),
    };
  }

  factory cartItem_model.fromMap(Map<String, dynamic> map) {
    call_api callCenter = call_api();
    Uint8List a = base64Decode(map['produc_front_images']);
    Uint8List b = base64Decode(map['produc_back_images']);
    Uint8List c = base64Decode(map['produc_side_images']);

    return cartItem_model(
        price:  double.tryParse(map['price'].toString()) ?? 0.0,
        product_code: map['product_code'],
        user_id: map['user_id'],
        quantity: map['quantity'],
        productName: map['productName'],
        itemColor: map['itemColor'],
        itemSize: map['itemSize'],
        merchant_uid: map['merchant_uid'],
        status: map['status'],
        produc_front_images: a,
        produc_back_images: b,
        produc_side_images: c,
        agentCode: map['agentCode']);
  }
}
