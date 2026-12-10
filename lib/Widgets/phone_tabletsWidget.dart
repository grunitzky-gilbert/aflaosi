import 'package:aflaosi/Screens/descriptionScreen.dart';
import 'package:aflaosi/Screens/products_whiteboard_screen.dart';
import 'package:aflaosi/Widgets/custom_button.dart';
import 'package:aflaosi/Widgets/images_widget.dart';
import 'package:aflaosi/Widgets/loading_view.dart';
import 'package:aflaosi/constants/categories.dart';
import 'package:aflaosi/models/phone_and_tablet_model.dart';
import 'package:aflaosi/models/review_model.dart';
import 'package:aflaosi/models/user_merchart.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class phone_tabletsW extends StatelessWidget {
  List<phone_and_tablet_model> phone_tablets;
  List<merchant_model> vender;
  List<Map<String, dynamic>> product_stream;
  user_model? userw;
  phone_tabletsW(
      {required this.phone_tablets,
      required this.vender,
      required this.product_stream,
      this.userw});

  int _currentProductPage = 2;
  final int _productsPerPage = 10;
  bool _isFetchingMoreProducts = false;
  bool _hasMoreProducts = true;
  categories_model mCategories = new categories_model();
  call_api callCenter = call_api();
  bool _isLoading = true;
  final _scrollController = ScrollController();
List<merchant_model> _individualStores=[];
  Future<void> getPhone() async {
    Map<String, dynamic> value =
        await callCenter.getPhoneX(_currentProductPage, _productsPerPage);

    if (value['message'] == "Data retrieved") {
      List data = value['data'];
      data.cast<Map<String, dynamic>>().forEach((element) {
        product_stream.add(element);
        phone_tablets.add(phone_and_tablet_model.fromJson(element));
      });
    } else {}
  }

  //this function will return product review
  List<Review> _loadReveiew(String productCode) {
    List<Review> dataReview = [];
    call_api callCenter = call_api();
    callCenter
        .getReview(
      productCode,
    )
        .then((value) {
      dataReview = value['data'].map((e) => Review.fromMap(e)).toList();
    });
    return dataReview;
  }
    Future<void> _loadIndividualStores(String merchantUid) async {
    Map<String, dynamic> value = await callCenter.getBusiness_with_id(merchantUid);
    if (value['message'] == "Data retrieved" && value['data'] != null) {
      Map<String, dynamic> data = value['data'];
      _individualStores.add(merchant_model.fromJson(data));

    }
  }
  Future<void> _showAlertDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return LoadingView();
      },
    );
  }
  @override
  Widget build(BuildContext context) {

    return phone_tablets.isEmpty
        ? const SizedBox.shrink()
        : phone_tablets_widget(context);
  }

Widget phone_tablets_widget(BuildContext context) {
              Size size = MediaQuery.of(context).size;

  if (phone_tablets.isEmpty) return const SizedBox.shrink();

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Padding(
        padding: EdgeInsets.symmetric(vertical: 10.0),
        child: Text(
          'Phone && Tablets',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ),
      GridView.builder(
        shrinkWrap: true, // Required to use inside a Column
        physics: const NeverScrollableScrollPhysics(), // Let the main page scroll handle it
        itemCount: phone_tablets.length,
        gridDelegate:SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: size.width > 1500
                                  ? 4
                                  : size.width <= 1500 && size.width > 1000
                                      ? 3
                                      : 2,
                              childAspectRatio: 0.2, // Adjust this magic number
                              mainAxisSpacing: 8,
                              crossAxisSpacing: 8,
                              mainAxisExtent: size.width > 1500
                                  ? 350
                                  : size.width <= 1500 && size.width > 1000
                                      ? 350
                                      : 350,
                            ),
        itemBuilder: (context, index) {
          var e = phone_tablets[index];
          return GestureDetector(
            onTap: () async{
              _showAlertDialog(context);
              await _loadIndividualStores(e.merchant_uid);
                        if (Navigator.canPop(context)) Navigator.of(context).pop();

              Get.to(() => ProductDescriptionPage(
                    phone_tablets: e,
                    product_key: 'phone',
                    vender: _individualStores[0],
                    userw: userw,
                    product_stream: product_stream,
                  ));
            },
            child: Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image Section - Expanded to fill available top space
                    Expanded(
                      child: Center(
                        child: ImageAnimation(imageUrls: [
                          callCenter.convertBufferToUint8List(e.produc_front_images),
                          callCenter.convertBufferToUint8List(e.produc_back_images),
                          callCenter.convertBufferToUint8List(e.produc_side_images)
                        ]),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Title
                    Text(
                      "${e.brand} ${e.model}",
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    // Price
                    Text(
                      "GHS${e.product_price.toStringAsFixed(2)}",
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      const SizedBox(height: 16),
      Center(
        child: CustomButton(
          text: 'VIEW MORE',
          onTap: () {
            Get.to(() => ProductsWhiteboardScreen(
                  product_key: "phone",
                  userw: userw,
                   maxPrice: double.parse("0.0"),
            miniPrice: double.parse("0.0"),
                ));
          },
        ),
      ),
      const SizedBox(height: 20),
    ],
  );
}

}
