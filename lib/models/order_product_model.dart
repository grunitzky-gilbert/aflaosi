
import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class order_product_model extends Equatable{
  final String product_code;
  final String orderID;
  final String product_name;
  final double product_price;
  final int product_quantity;
  final double product_delivery_fee;
  final String product_ordered_category;
  final String product_ordered_color;
  final String product_ordered_sizes;
  final String merchant_uid;
  final String status;
  final String user_id;
  final Uint8List produc_front_images;
  final Uint8List produc_back_images;
  final Uint8List produc_side_images;

  const order_product_model({required this.produc_front_images,required this.produc_side_images,required this.produc_back_images,required this.orderID,required this.product_ordered_color,required this.product_ordered_sizes, required this.product_code,required this.product_name,required this.product_price,required this.product_quantity,required this.product_ordered_category,required this.product_delivery_fee,required this.merchant_uid,required this.status,required this.user_id});

  order_product_model copyWith({
    String? orderID,
    String? product_code,
    String? product_name,
    double? product_price,
    int? product_quantity,
    double? product_delivery_fee,
    String? product_ordered_category,
    String? product_ordered_color,
    String? product_ordered_sizes,
    String? merchant_uid,
    String? status,
    String? user_id,
    Uint8List? produc_front_images,
    Uint8List? produc_back_images,
    Uint8List? produc_side_images,

  }){ return order_product_model(

    orderID: orderID?? this.orderID,
    product_code: product_code?? this.product_code,
    product_name: product_name?? this.product_name,
    product_price: product_price?? this.product_price,
    product_quantity: product_quantity?? this.product_quantity,
    product_delivery_fee: product_delivery_fee?? this.product_delivery_fee,
    product_ordered_category: product_ordered_category?? this.product_ordered_category,
    product_ordered_color: product_ordered_color?? this.product_ordered_color,
    product_ordered_sizes: product_ordered_sizes?? this.product_ordered_sizes,
    merchant_uid: merchant_uid?? this.merchant_uid,
    status: status?? this.status,
    user_id: user_id?? this.user_id,
    produc_front_images: produc_front_images?? this.produc_front_images,
    produc_back_images: produc_back_images?? this.produc_back_images,
    produc_side_images: produc_side_images?? this.produc_side_images,

  );}
  Map<String,dynamic> toMap() {
    return {
      'orderID': orderID,
      'product_code': product_code,
      'product_name': product_name,
      'product_price': product_price,
      'product_quantity': product_quantity,
      'product_delivery_fee': product_delivery_fee,
      'product_ordered_category': product_ordered_category,
      'product_ordered_color': product_ordered_color,
      'product_ordered_sizes': product_ordered_sizes,
      'merchant_uid': merchant_uid,
      'status': status,
      'user_id': user_id,
      'produc_front_images': produc_front_images,
      'produc_back_images': produc_back_images,
      'produc_side_images': produc_side_images,


    };
  }
  factory order_product_model.fromSnapshot(DocumentSnapshot snap){
    Uint8List a=base64Decode(snap['produc_front_images']);
    Uint8List b=base64Decode(snap['produc_back_images']);
    Uint8List c=base64Decode(snap['produc_side_images']);
    return order_product_model(
        product_ordered_color: snap['product_ordered_color'],
        product_ordered_sizes: snap['product_ordered_sizes'],
        product_code: snap['product_code'],
        product_name: snap['product_name'],
        product_price: snap['product_price'],
        product_quantity: snap['product_quantity'],
        product_delivery_fee: snap['product_delivery_fee'],
        product_ordered_category: snap['product_ordered_category'],
        merchant_uid: snap['merchant_uid'],
        status: snap['status'],
        user_id: snap['user_id'],
        orderID: snap['orderID'],
        produc_front_images: a,
        produc_back_images: b,
        produc_side_images: c
    );
  }

  factory order_product_model.fromJson(Map<String, dynamic> snap) {
    return order_product_model(product_ordered_color: snap['product_ordered_color'],product_ordered_sizes: snap['product_ordered_sizes'], product_code: snap['product_code'], product_name: snap['product_name'], product_price: snap['product_price'], product_quantity: snap['product_quantity'], product_delivery_fee: snap['product_delivery_fee'], product_ordered_category: snap['product_ordered_category'], merchant_uid: snap['merchant_uid'], status: snap['status'], user_id: snap['user_id'], orderID: snap['orderID'],produc_front_images: snap['produc_front_images'], produc_back_images: snap['produc_back_images'], produc_side_images: snap['produc_side_images']);
  }

  String  toJson()=>json.encode(toMap());
  @override
  bool get stringify=>true;
  @override
  List<Object?> get props {
    return[
      product_ordered_color,
      product_ordered_sizes,
      product_code,
      product_name,
      product_price,
      product_quantity,
      product_delivery_fee,
      product_ordered_category,
      merchant_uid,
      status,
      user_id,orderID,produc_front_images,produc_back_images,produc_side_images


    ];
  }
}