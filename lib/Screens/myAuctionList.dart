import 'package:aflaosi/Screens/myAuctionedItem.dart';
import 'package:aflaosi/widgets/ItemCard.dart';
import 'package:aflaosi/widgets/loading_view.dart';
import 'package:aflaosi/constants/categories.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';

class myAuctionList extends StatefulWidget {
  final user_model merchant;
  const myAuctionList({super.key, required this.merchant});

  @override
  myAuctionListState createState() => myAuctionListState(merchant: merchant);
}

class myAuctionListState extends State<myAuctionList> {
  final user_model merchant;
  myAuctionListState({required this.merchant});

  bool _isLoading = true;
  final List<dynamic> _item = [];

  int _currentProductPage = 1;
  final int _productsPerPage = 10;
  bool _isFetchingMoreProducts = false;
  bool _hasMoreProducts = true;
  final call_api callCenter = call_api();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    loadInitialData();
  }

  Future<void> loadInitialData() async {
    setState(() => _isLoading = true);
    await getItem();
    setState(() => _isLoading = false);
  }

  Future<void> loadMoreData() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;
    setState(() => _isFetchingMoreProducts = true);
    try {
      await getItem();
    } catch (e) {
      debugPrint("Error sourcing next page items: $e");
    } finally {
      setState(() => _isFetchingMoreProducts = false);
    }
  }

  Future<void> getItem() async {
    Map<String, dynamic> value = await callCenter.getReverseAuctions(
      merchant.authorization,
      merchant.user_uid,
    );


    if (value['message'] == "Auction Item retrieved") {
      List data = value['data'];
      setState(() {
        if (data.isEmpty) {
         if(value['pagination']['totalPages']<= _currentProductPage) _hasMoreProducts=false;

        } else {
          _item.addAll(data.cast<Map<String, dynamic>>());
          _currentProductPage++;
          if(value['pagination']['totalPages']<= _currentProductPage) _hasMoreProducts=false;

        }
      });
    } else {
      setState(() => _hasMoreProducts = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
                        backgroundColor: Colors.transparent,

        leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Get.back()),
        title: const Text(
          'REQUESTED ITEMS',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        elevation: 2,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(4)),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(
            horizontal: kIsWeb ? size.width * 0.1 : 16, vertical: 16),
        child: SizedBox(
          width: size.width > 1200 ? size.width * 0.8 : size.width,
          child: _isLoading
              ? const LoadingView()
              : _item.isEmpty
                  ? const Center(
                      child: Text(
                        'No requested items found.',
                        style: TextStyle(
                            color: Colors.black54,
                            fontSize: 16,
                            fontWeight: FontWeight.w500),
                      ),
                    )
                  : Column(
                      children: [
                        Expanded(
                          child: NotificationListener<ScrollNotification>(
                            onNotification: (ScrollNotification scrollInfo) {
                              if (!_isFetchingMoreProducts &&
                                  _hasMoreProducts &&
                                  scrollInfo.metrics.pixels ==
                                      scrollInfo.metrics.maxScrollExtent) {
                                loadMoreData();
                              }
                              return false;
                            },
                            child: Scrollbar(
                              thumbVisibility: true,
                              controller: _scrollController,
                              child: GridView.builder(
                                controller: _scrollController,
                                shrinkWrap: true,
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: size.width > 1500
                                      ? 4
                                      : size.width <= 1500 && size.width > 1000
                                          ? 3
                                          : 2,
                                  mainAxisSpacing: 12,
                                  crossAxisSpacing: 12,
                                  mainAxisExtent: 400,
                                ),
                                itemCount: _item.length,
                                itemBuilder: (context, index) {
                                  return ItemCard(
                                    item: _item[index],
                                    merchant: merchant,
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                        if (_isFetchingMoreProducts)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: CircularProgressIndicator(
                                color: Colors.deepPurple),
                          ),
                      ],
                    ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
