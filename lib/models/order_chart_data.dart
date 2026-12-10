import 'dart:convert';
import 'package:aflaosi/models/order_product_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

//i will have to app this packages later
class order_chart_model extends Equatable {
  //define the variables needed for the order
  final List<order_product_model> products_ordered;
  final double delivery_fee;
  final double subTotal;
  final double total;
  final DateTime date;
  final String merchant_uid;
  final String user_name;
  final String address;
  final String countryCode;
  final String phone;
  final String paymentOption;
  final String userId;
  final String status;
  final String orderID;
  final String country;
  final String city;

  const order_chart_model(
      {required this.products_ordered,
      required this.delivery_fee,
      required this.subTotal,
      required this.total,
      required this.date,
      required this.merchant_uid,
      required this.user_name,
      required this.address,
      required this.countryCode,
      required this.phone,
      required this.paymentOption,
      required this.userId,
      required this.status,
      required this.orderID,
      required this.country,
      required this.city});

  order_chart_model copyWith({
    List<order_product_model>? products_ordered,
    double? delivery_fee,
    double? subTotal,
    double? total,
    DateTime? date,
    String? merchant_uid,
    String? user_name,
    String? address,
    String? countryCode,
    String? phone,
    String? paymentOption,
    String? userId,
    String? status,
    String? orderID,
    String? country,
    String? city,
  }) {
    return order_chart_model(
      products_ordered: products_ordered ?? this.products_ordered,
      delivery_fee: delivery_fee ?? this.delivery_fee,
      subTotal: subTotal ?? this.subTotal,
      total: total ?? this.total,
      date: date ?? this.date,
      merchant_uid: merchant_uid ?? this.merchant_uid,
      user_name: user_name ?? this.user_name,
      address: address ?? this.address,
      countryCode: countryCode ?? this.countryCode,
      phone: phone ?? this.phone,
      paymentOption: paymentOption ?? this.paymentOption,
      userId: userId ?? this.userId,
      status: status ?? this.status,
      orderID: orderID ?? this.orderID,
      country: country ?? this.country,
      city: city ?? this.city,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'products_ordered': products_ordered,
      'delivery_fee': delivery_fee,
      'subTotal': subTotal,
      'total': total,
      'date': date,
      'merchant_uid': merchant_uid,
      'user_name': user_name,
      'address': address,
      'countryCode': countryCode,
      'phone': phone,
      'paymentOption': paymentOption,
      'userId': userId,
      'status': status,
      'orderID': orderID,
      'country': country,
      'city': city,
    };
  }

  factory order_chart_model.fromSnapshot(DocumentSnapshot snap) {
    return order_chart_model(
        products_ordered: snap['products_ordered'],
        delivery_fee: snap['delivery_fee'],
        subTotal: snap['subTotal'],
        total: snap['total'],
        date: snap['date'].toDate(),
        merchant_uid: snap['merchant_uid'],
        user_name: snap['user_name'],
        address: snap['address'],
        countryCode: snap['countryCode'],
        phone: snap['phone'],
        paymentOption: snap['paymentOption'].toList(),
        userId: snap['userId'],
        status: snap['status'],
        orderID: snap['orderID'],
        country: snap['country'],
        city: snap['city']);
  }

  factory order_chart_model.fromJson(Map<String, dynamic> snap) {
    return order_chart_model(
        products_ordered: snap['products_ordered'],
        delivery_fee: snap['delivery_fee'],
        subTotal: snap['subTotal'],
        total: snap['total'],
        date: snap['date'].toDate(),
        merchant_uid: snap['merchant_uid'],
        user_name: snap['user_name'],
        address: snap['address'],
        countryCode: snap['countryCode'],
        phone: snap['phone'],
        paymentOption: snap['paymentOption'].toList(),
        userId: snap['userId'],
        status: snap['status'],
        orderID: snap['orderID'],
        country: snap['country'],
        city: snap['city']);
  }
  String toJson() => json.encode(toMap());

  @override
  bool get stringify => true;
  @override
  List<Object?> get props {
    return [
      products_ordered,
      delivery_fee,
      subTotal,
      total,
      date,
      merchant_uid,
      user_name,
      address,
      countryCode,
      phone,
      paymentOption,
      userId,
      status,
      orderID,
      country,
      city
    ];
  }
}
