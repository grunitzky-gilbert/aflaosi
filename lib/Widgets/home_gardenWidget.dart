import 'package:aflaosi/Screens/descriptionScreen.dart';
import 'package:aflaosi/Screens/products_whiteboard_screen.dart';
import 'package:aflaosi/Widgets/custom_button.dart';
import 'package:aflaosi/Widgets/images_widget.dart';
import 'package:aflaosi/Widgets/loading_view.dart';
import 'package:aflaosi/constants/categories.dart';
import 'package:aflaosi/models/home_and_garden_model.dart';
import 'package:aflaosi/models/review_model.dart';
import 'package:aflaosi/models/user_merchart.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class homeW extends StatelessWidget {
  final List<garden_model> home_garden;
  final List<merchant_model> vender;
  List<Map<String, dynamic>> product_stream;
  user_model? userw;

  homeW(
      {required this.home_garden,
      required this.vender,
      required this.product_stream,
      this.userw});
  call_api callCenter = call_api();
  int _currentProductPage = 2;
  final int _productsPerPage = 10;
  bool _isFetchingMoreProducts = false;
  bool _hasMoreProducts = true;
  categories_model mCategories = new categories_model();
  bool _isLoading = true;
  final _scrollController = ScrollController();
      List<merchant_model> _individualStores=[];

    Future<void> _loadIndividualStores(String merchantUid) async {
    Map<String, dynamic> value = await callCenter.getBusiness_with_id(merchantUid);
    if (value['message'] == "Data retrieved" && value['data'] != null) {
      Map<String, dynamic> data = value['data'];
      _individualStores.add(merchant_model.fromJson(data));

    }
  }

  Future<void> getHome() async {
    Map<String, dynamic> value = await callCenter.getProductx(
        _currentProductPage,
        _productsPerPage,
        mCategories.sub_list_of_Home_Garden);

    if (value['message'] == "Data retrieved") {
      List data = value['data'];
      data.cast<Map<String, dynamic>>().forEach((element) {
        home_garden.add(garden_model.fromJson(element));
      });
    } else {}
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
  List<Review> _loadReveiew(String productCode) {
    List<Review>? dataReview;
    callCenter
        .getReview(
      productCode,
    )
        .then((value) {
      dataReview = value['data'].map((e) => Review.fromMap(e)).toList();
    });
    return dataReview!;
  }

  @override
  Widget build(BuildContext context) {
    return home_garden.isEmpty ? const SizedBox.shrink() : home_garden_widget(context);
  }


Widget home_garden_widget(BuildContext context) {
                      Size size = MediaQuery.of(context).size;

  if (home_garden.isEmpty) return const SizedBox.shrink();

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Padding(
        padding: EdgeInsets.symmetric(vertical: 12.0, horizontal: 4.0),
        child: Text(
          'Home && Garden',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ),
      GridView.builder(
        shrinkWrap: true, // Let the GridView take only the space it needs
        physics: const NeverScrollableScrollPhysics(), // Let the main page handle scrolling
        itemCount: home_garden.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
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
          var e = home_garden[index];
          return GestureDetector(
            onTap: () async{
              _showAlertDialog(context);
              await _loadIndividualStores(e.merchant_uid);
                        if (Navigator.canPop(context)) Navigator.of(context).pop();

              Get.to(() => ProductDescriptionPage(
                    home_garden: e,
                    product_key: 'home',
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
                    // Image Section - Fills available top space
                    Expanded(
                      child: Center(
                        child: ImageAnimation(imageUrls: [
                          callCenter.convertBufferToUint8List(e.produc_front_images),
                          callCenter.convertBufferToUint8List(e.produc_back_images),
                          callCenter.convertBufferToUint8List(e.produc_side_images)
                        ]),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Product Title
                    Text(
                      "${e.productName} ",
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
      const SizedBox(height: 20),
      // "View More" button placed centrally below the grid
      Center(
        child: CustomButton(
          text: 'VIEW MORE',
          onTap: () {
            Get.to(() => ProductsWhiteboardScreen(
                  product_key: "home",
                  userw: userw,
                   maxPrice: double.parse("0.0"),
            miniPrice: double.parse("0.0"),
                ));
          },
        ),
      ),
      const SizedBox(height: 24),
    ],
  );
}
}
