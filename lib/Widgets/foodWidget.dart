import 'package:aflaosi/Screens/descriptionScreen.dart';
import 'package:aflaosi/Screens/products_whiteboard_screen.dart';
import 'package:aflaosi/Widgets/custom_button.dart';
import 'package:aflaosi/Widgets/loading_view.dart';
import 'package:aflaosi/constants/categories.dart';
import 'package:aflaosi/models/food_model.dart';
import 'package:aflaosi/models/review_model.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aflaosi/Widgets/images_widget.dart';
import 'package:aflaosi/models/user_merchart.dart';

class foodW extends StatelessWidget {
  List<food_model> food;
  List<merchant_model> vender;
  user_model? userw;
  List<Map<String, dynamic>> product_stream;
  foodW(
      {required this.food,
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

       Future<void> _showAlertDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return LoadingView();
      },
    );
  }

  //get food
  Future<void> getFood() async {
    Map<String, dynamic> value =
        await callCenter.getFoodX(_currentProductPage, _productsPerPage);

    if (value['message'] == "Data retrieved") {
      List data = value['data'];
      data.cast<Map<String, dynamic>>().forEach((element) {
        product_stream.add(element);
        food.add(food_model.fromJson(element));
      });
    } else {}
  }

    //this function will load list of stores
Future<void> _loadIndividualStores(String merchantUid) async {
    Map<String, dynamic> value = await callCenter.getBusiness_with_id(merchantUid);
    if (value['message'] == "Data retrieved" && value['data'] != null) {
      Map<String, dynamic> data = value['data'];
      _individualStores.add(merchant_model.fromJson(data));

    }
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
    return food.isEmpty ? const SizedBox.shrink() : food_widget(context);
  }

  Widget food_widget(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    if (food.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 10.0, horizontal: 4.0),
          child: Text(
            'Food',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics:
              const NeverScrollableScrollPhysics(), // Scroll handled by the main screen
          itemCount: food.length,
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
            var e = food[index];
            return GestureDetector(
              onTap: ()  async{
                _showAlertDialog(context);
                await _loadIndividualStores(e.merchant_uid);
                          if (Navigator.canPop(context)) Navigator.of(context).pop();

                Get.to(() => ProductDescriptionPage(
                      food: e,
                      product_key: 'food',
                      vender:_individualStores[0],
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
                      // Image Section
                      Expanded(
                        child: Center(
                          child: ImageAnimation(imageUrls: [
                            callCenter.convertBufferToUint8List(
                                e.produc_front_images),
                            callCenter
                                .convertBufferToUint8List(e.produc_back_images),
                            callCenter
                                .convertBufferToUint8List(e.produc_side_images)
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
        const SizedBox(height: 16),
        // View More Action
        Center(
          child: CustomButton(
            text: 'VIEW MORE',
            onTap: () {
              Get.to(() => ProductsWhiteboardScreen(
                    product_key: "food",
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
