import 'package:aflaosi/Widgets/custom_snackbar.dart';
import 'package:aflaosi/models/cartItem_model.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:aflaosi/theme/palette.dart';
import 'package:flutter/material.dart';

class Cart with ChangeNotifier {
  final List<cartItem_model> _products = [];
  List<cartItem_model> get products => _products;

  void setProduct(cartItem_model products2) {
    final existingIndex =
        _products.indexWhere((i) => i.product_code == products2.product_code);
    if (existingIndex >= 0) {
      // _products[existingIndex].quantity += _products2.quantity;
    } else {
      _products.add(products2);
    }
  }

  void addCartProduct(
      cartItem_model products2, String authorization, String refererCode) {
    final existingIndex =
        _products.indexWhere((i) => i.product_code == products2.product_code);
    if (existingIndex >= 0) {
      _products[existingIndex].quantity += products2.quantity;
      call_api callCenter = call_api();
      callCenter
          .updateCartQuantity(products2.user_id, products2.product_code,
              _products[existingIndex].quantity)
          .then((value) {
        if (value['message'] == 'Item added to updated successfully') {
          customSnackBar("Cart ", value['message'], Palette.success);
        } else {
          customSnackBar("Error!! ", value['message'], Palette.error);
        }
      });
    } else {
      _products.add(products2);
      call_api callCenter = call_api();
      callCenter
          .addToCart(
              products2.price,
              products2.product_code,
              products2.user_id,
              products2.quantity,
              products2.productName,
              products2.itemColor,
              products2.itemSize,
              "pending",
              products2.merchant_uid,
              products2.produc_front_images,
              products2.produc_back_images,
              products2.produc_side_images,
              authorization,
              refererCode)
          .then((value) {
        if (value['message'] == 'Item added to cart successfully') {
          //inform the the user that product already exist
          customSnackBar("Cart ", value['message'], Palette.success);
        } else {
          customSnackBar("Error!! ", value['message'], Palette.error);
        }
      });
    }

    notifyListeners();
  }

  void removeItem(String productCode) {
    final index =
        _products.indexWhere((item) => item.product_code == productCode);
    // deleteCartItem
    call_api callCenter = call_api();
    callCenter
        .deleteCartItem(_products[index].user_id, _products[index].product_code)
        .then((value) {
      if (value['message'] == 'Item deleted from cart') {
        _products.removeWhere((item) => item.product_code == productCode);
        customSnackBar("Cart ", value['message'], Palette.success);
      } else {
        customSnackBar("Error!! ", value['message'], Palette.error);
      }
    });

    notifyListeners();
  }

  void incrementQuantity(String productCode) {
    final index =
        _products.indexWhere((item) => item.product_code == productCode);
    if (index >= 0) {
      _products[index].quantity++;
      call_api callCenter = call_api();
      callCenter
          .updateCartQuantity(_products[index].user_id,
              _products[index].product_code, _products[index].quantity)
          .then((value) {
        if (value['message'] == 'Item added to updated successfully') {
          customSnackBar("Cart ", value['message'], Palette.success);
        } else {
          customSnackBar("Error!! ", value['message'], Palette.error);
        }
      });
      notifyListeners();
    }
  }

  void decrementQuantity(String productCode) {
    final index =
        _products.indexWhere((item) => item.product_code == productCode);
    if (index >= 0) {
      if (_products[index].quantity > 1) {
        _products[index].quantity--;
        call_api callCenter = call_api();
        callCenter
            .updateCartQuantity(_products[index].user_id,
                _products[index].product_code, _products[index].quantity)
            .then((value) {
          if (value['message'] == 'Item added to updated successfully') {
            customSnackBar("Cart ", value['message'], Palette.success);
          } else {
            customSnackBar("Error!! ", value['message'], Palette.error);
          }
        });
      } else {
        call_api callCenter = call_api();
        final index =
            _products.indexWhere((item) => item.product_code == productCode);
        callCenter
            .deleteCartItem(
                _products[index].user_id, _products[index].product_code)
            .then((value) {
          if (value['message'] == 'Item deleted from cart') {
            _products.removeWhere((item) => item.product_code == productCode);
            customSnackBar("Cart ", value['message'], Palette.success);
          } else {
            customSnackBar("Error!! ", value['message'], Palette.error);
          }
        });
      }
      notifyListeners();
    }
  }

  double get getSubTotal {
    return _products.fold(
        0.0,
        (total, product) =>
            total + double.parse("${product.price}") * product.quantity);
  }

  double get getDeliveryFee {
    return _products.fold(
            0.0,
            (total, product) =>
                total + double.parse("${product.price}") * product.quantity) *
        0.10;
  }

  double get getTotal {
    return getSubTotal + getDeliveryFee;
  }
}
