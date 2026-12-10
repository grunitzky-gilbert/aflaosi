import 'dart:convert';
import 'package:aflaosi/models/promo_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class product_cart_model extends Equatable {
  String product_name;
  String merchant_uid;
  String product_description;
  double product_price;
  String product_category;
  List product_images;
  String product_code;
  int product_quantity;
  double product_weight;
  String product_dimensions;
  List product_colors;
  List product_sizes;
  String SubCat;
  promo_model promo;

  product_cart_model(
      {required this.product_name,
      required this.merchant_uid,
      required this.product_description,
      required this.product_price,
      required this.product_category,
      required this.product_images,
      required this.product_code,
      required this.product_quantity,
      required this.product_weight,
      required this.product_dimensions,
      required this.product_colors,
      required this.product_sizes,
      required this.SubCat,
      required this.promo});

  product_cart_model copyWith({
    String? product_name,
    String? merchant_uid,
    String? product_description,
    double? product_price,
    String? product_category,
    List? product_images,
    String? product_code,
    int? product_quantity,
    double? product_weight,
    String? product_dimensions,
    List? product_colors,
    List? product_sizes,
    String? SubCat,
    promo_model? promo,
  }) {
    return product_cart_model(
      product_name: product_name ?? this.product_name,
      merchant_uid: merchant_uid ?? this.merchant_uid,
      product_description: product_description ?? this.product_description,
      product_price: product_price ?? this.product_price,
      product_category: product_category ?? this.product_category,
      product_images: product_images ?? this.product_images,
      product_code: product_code ?? this.product_code,
      product_quantity: product_quantity ?? this.product_quantity,
      product_weight: product_weight ?? this.product_weight,
      product_dimensions: product_dimensions ?? this.product_dimensions,
      product_colors: product_colors ?? this.product_colors,
      product_sizes: product_sizes ?? this.product_sizes,
      SubCat: SubCat ?? this.SubCat,
      promo: promo ?? this.promo,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'product_name': product_name,
      'merchant_uid': merchant_uid,
      'product_description': product_description,
      'product_price': product_price,
      'product_category': product_category,
      'product_images': product_images,
      'product_code': product_code,
      'product_quantity': product_quantity,
      'product_weight': product_weight,
      'product_dimensions': product_dimensions,
      'product_colors': product_colors,
      'product_sizes': product_sizes,
      'SubCat': SubCat,
      'promo': promo,
    };
  }

  factory product_cart_model.fromSnapshot(DocumentSnapshot snap) {
    return product_cart_model(
        product_name: snap['product_name'],
        merchant_uid: snap['merchant_uid'],
        product_description: snap['product_description'],
        product_price: snap['product_price'],
        product_category: snap['product_category'],
        product_images: snap['product_images'].toList(),
        product_code: snap['product_code'],
        product_quantity: snap['product_quantity'],
        product_weight: snap['product_weight'],
        product_dimensions: snap['product_dimensions'],
        product_colors: snap['product_colors'].toList(),
        product_sizes: snap['product_sizes'].toList(),
        SubCat: snap['SubCat'],
        promo: snap['promo']);
  }

  factory product_cart_model.fromJson(Map<String, dynamic> snap) {
    return product_cart_model(
        product_name: snap['product_name'],
        merchant_uid: snap['merchant_uid'],
        product_description: snap['product_description'],
        product_price: snap['product_price'],
        product_category: snap['product_category'],
        product_images: snap['product_images'].toList(),
        product_code: snap['product_code'],
        product_quantity: snap['product_quantity'],
        product_weight: snap['product_weight'],
        product_dimensions: snap['product_dimensions'],
        product_colors: snap['product_colors'].toList(),
        product_sizes: snap['product_sizes'].toList(),
        SubCat: snap['SubCat'],
        promo: snap['promo']);
  }

  String toJson() => json.encode(toMap());
  @override
  bool get stringify => true;
  @override
  List<Object?> get props {
    return [
      product_name,
      merchant_uid,
      product_description,
      product_price,
      product_category,
      product_images,
      product_code,
      product_quantity,
      product_weight,
      product_dimensions,
      product_colors,
      product_sizes,
      SubCat,
      promo
    ];
  }
}
