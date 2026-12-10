import 'dart:async';

import 'package:aflaosi/constants/categories.dart';
import 'package:aflaosi/models/user_merchart.dart';
import 'package:aflaosi/services/api_calls.dart';

class StoreProvider {
  StoreProvider();

  int _currentProductPage = 2;
  final int _productsPerPage = 10;
  bool _isFetchingMoreProducts = false;
  bool _hasMoreProducts = true;
  categories_model mCategories = new categories_model();

  StreamController<List<merchant_model>> getStreamFireStore(
      String pathCollection,
      int limit,
      String? textSearch,
      String authorization) {
    StreamController<List<merchant_model>>? business;
    call_api callCenter = call_api();
    if (textSearch?.isNotEmpty == true) {
      callCenter
          .getBusinessY(
              textSearch!, authorization, _currentProductPage, _productsPerPage)
          .then((value) {
        business!
            .add(value['data'].map((e) => merchant_model.fromJson(e)).toList());
      });
    } else {
      callCenter
          .getBusinessX(_currentProductPage, _productsPerPage)
          .then((value) {
        business!
            .add(value['data'].map((e) => merchant_model.fromJson(e)).toList());
      });
    }
    return business!;
  }
}
