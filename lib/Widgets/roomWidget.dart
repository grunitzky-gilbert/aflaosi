import 'package:aflaosi/Screens/descriptionScreen.dart';
import 'package:aflaosi/Screens/products_whiteboard_screen.dart';
import 'package:aflaosi/Widgets/custom_button.dart';
import 'package:aflaosi/Widgets/images_widget.dart';
import 'package:aflaosi/Widgets/loading_view.dart';
import 'package:aflaosi/models/review_model.dart';
import 'package:aflaosi/models/room_model.dart';
import 'package:aflaosi/models/user_merchart.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class roomW extends StatelessWidget {
  final List<room_model> room;
  final List<merchant_model> vender;
  List<Map<String, dynamic>> product_stream;
  user_model? userw;

  roomW(
      {super.key,
      required this.room,
      required this.vender,
      required this.product_stream,
      this.userw});
  call_api callCenter = call_api();
  final _scrollController = ScrollController();
  int _currentProductPage = 2;
  final int _productsPerPage = 10;
  bool _isFetchingMoreProducts = false;
  bool _hasMoreProducts = true;
  bool _isLoading = true;

        List<merchant_model> _individualStores=[];

    Future<void> _loadIndividualStores(String merchantUid) async {
    Map<String, dynamic> value = await callCenter.getBusiness_with_id(merchantUid);
    if (value['message'] == "Data retrieved" && value['data'] != null) {
      Map<String, dynamic> data = value['data'];
      _individualStores.add(merchant_model.fromJson(data));

    }
  }

  Future<void> getRoom() async {
    Map<String, dynamic> value =
        await callCenter.getRoomX(_currentProductPage, _productsPerPage);

    if (value['message'] == "Data retrieved") {
      List data = value['data'];
      data.cast<Map<String, dynamic>>().forEach((element) {
        room.add(room_model.fromJson(element));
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
    return room.isEmpty ? const SizedBox.shrink() : room_widget(context);
  }

Widget room_widget(BuildContext context) {
        Size size = MediaQuery.of(context).size;

  if (room.isEmpty) return const SizedBox.shrink();

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
        child: Text(
          'Rooms',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ),
      GridView.builder(
        shrinkWrap: true, // Allows the GridView to be inside a Column
        physics: const NeverScrollableScrollPhysics(), // Disables inner scrolling
        itemCount: room.length,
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
          var e = room[index];
          return GestureDetector(
            onTap: () async{
              _showAlertDialog(context);
              await _loadIndividualStores(e.merchant_uid);
                        if (Navigator.canPop(context)) Navigator.of(context).pop();

              Get.to(() => ProductDescriptionPage(
                    room: e,
                    product_key: 'room',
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
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image Section
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: ImageAnimation(imageUrls: [
                          callCenter.convertBufferToUint8List(e.produc_front_images),
                          callCenter.convertBufferToUint8List(e.produc_back_images),
                          callCenter.convertBufferToUint8List(e.produc_side_images)
                        ]),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Title Section
                    Text(
                      "${e.roomType} ",
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    // Price Section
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
                  product_key: "room",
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
