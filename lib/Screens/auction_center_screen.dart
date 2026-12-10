import 'dart:convert';
import 'package:aflaosi/widgets/images_widget.dart';
import 'package:aflaosi/widgets/product_info2.dart';
import 'package:aflaosi/constants/categories.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../Widgets/ItemCard.dart';
import '../Widgets/loading_view.dart';
import '../models/user_model.dart';
import '../services/api_calls.dart';
import 'BidScreen.dart';

// FIX: Standardized to UpperCamelCase matching standard Dart style guides
class AuctionCenterScreen extends StatefulWidget {
  final user_model merchant;
  const AuctionCenterScreen({super.key, required this.merchant});

  @override
  AuctionCenterScreenState createState() => AuctionCenterScreenState();
}

class AuctionCenterScreenState extends State<AuctionCenterScreen>
    with SingleTickerProviderStateMixin {
  
  final List<dynamic> _item = [];
  bool _isLoading = true;
  int _currentProductPage = 1;
  final int _productsPerPage = 10;
  bool _isFetchingMoreProducts = false;
  bool _hasMoreProducts = true;
  
  final call_api callCenter = call_api();
  final ScrollController _isController = ScrollController();

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this, 
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController, 
      curve: Curves.easeInOut,
    );

    loadAllData();
  }

  @override
  void dispose() {
    // FIX: Added explicit disposal for the ScrollController to stop background memory allocation leaks
    _isController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> loadAllData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      await getItem();
    } catch (e) {
      debugPrint("Error loading auction index data: $e");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // FIX: Isolated the bids state array locally to prevent cross-contamination leaks between separate items
  Future<List<Map<String, dynamic>>> fetchBidsForItem(String auctionCode) async {
    List<Map<String, dynamic>> localizedBids = [];
    try {
      Map<String, dynamic> value = await callCenter.getBid(
        auctionCode, 
        widget.merchant.authorization,
      );

      if (value['message'] == "Bids retrieved" && value['data'] != null) {
        List<dynamic> data = value['data'];
        for (var bid in data.reversed) {
          localizedBids.add({
            "id": bid['id'],
            "auction_code": bid['auction_code'],
            "bidder_id": bid['bidder_uid'],
            "bidder_name": bid['bidder_name'],
            "price": double.tryParse(bid['price'].toString()) ?? 0.0,
            "store_image": bid['store_image'] != null ? jsonDecode(bid['store_image']) : null,
          });
        }
      }
    } catch (e) {
      debugPrint("Error parsing bid collection data payload: $e");
    }
    return localizedBids;
  }

  // Fetch ongoing auctions
  Future<void> getItem() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;
    
    setState(() => _isFetchingMoreProducts = true);

    try {
      Map<String, dynamic> value = await callCenter.getAllAuctions(
        widget.merchant.authorization, 
        _currentProductPage, 
        _productsPerPage,
      );

      if (value['message'] == "Auction Item retrieved" && value['data'] != null) {
        List<dynamic> incomingData = value['data'];
        setState(() {
          _item.addAll(incomingData);
          _currentProductPage++;
          // If less data arrives than configured page size, flag pagination end
            if(value['pagination']['totalPages'] <= _currentProductPage) _hasMoreProducts=false;
          _isFetchingMoreProducts = false;
        });
        _animationController.forward();
      } else {
        setState(() {
          _isFetchingMoreProducts = false;
        });
      }
    } catch (e) {
      debugPrint("Error executing ongoing auction item retrieval request: $e");
      setState(() => _isFetchingMoreProducts = false);
    }
  }

  // FIX: Added clear feedback overlay to block UI freezing while pulling item bid history dependencies asynchronously
  void _navigateToBidScreen(BuildContext context, Map<String, dynamic> currentItem) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: Colors.deepPurple),
      ),
    );

    List<Map<String, dynamic>> associatedBids = await fetchBidsForItem(currentItem['auction_code'] ?? '');
    
    Get.back(); // Dismiss loading spinner cleanly

    Get.to(() => BidScreen(
      item: currentItem,
      merchant: widget.merchant,
      bids: associatedBids,
    ));
  }

  // Helper utility to safely decode base64 strings without throwing application grid crashes
  Uint8List _safeBase64Decode(dynamic imgString) {
    try {
      if (imgString == null || imgString.toString().isEmpty) return Uint8List(0);
      return base64Decode(imgString.toString());
    } catch (e) {
      debugPrint("Base64 string decode corruption warning: $e");
      return Uint8List(0);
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
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'ONGOING AUCTION',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(4)),
        ),
        elevation: 4,
      ),
      body: Column(
        children: [
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: (scrollInfo) {
                if (!_isFetchingMoreProducts &&
                    _hasMoreProducts &&
                    scrollInfo.metrics.pixels >= scrollInfo.metrics.maxScrollExtent * 0.9) {
                  getItem();
                }
                return false;
              },
              child: _isLoading
                  ? const LoadingView()
                  : _item.isEmpty
                      ? const Center(
                          child: Text(
                            'No ongoing auctioned item found',
                            style: TextStyle(
                              color: Colors.black87,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        )
                      : Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: size.width > 1200 ? size.width * 0.1 : 12,
                            vertical: 12,
                          ),
                          child: SizedBox(
                            width: size.width > 1200 ? size.width * 0.8 : size.width,
                            child: Scrollbar(
                              thumbVisibility: true,
                              controller: _isController,
                              child: GridView.builder(
                                controller: _isController,
                                shrinkWrap: true,
                                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: size.width > 1500
                                      ? 4
                                      : size.width <= 1500 && size.width > 1000
                                          ? 3
                                          : 2,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8,
                                  mainAxisExtent: 440,
                                ),
                                itemCount: _item.length,
                                itemBuilder: (context, index) {
                                  final currentItem = _item[index];
                                  bool isNew = index >= _item.length - 4;

                                  Widget itemContent = Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      border: isNew ? Border.all(color: Colors.deepPurple, width: 2) : null,
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Colors.black12,
                                          blurRadius: 6,
                                          offset: Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      children: [
                                        SizedBox(
                                          height: size.height * 0.25,
                                          width: double.infinity,
                                          child: ClipRRect(
                                            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                            child: ImageAnimation(
                                              imageUrls: [
                                                _safeBase64Decode(currentItem['produc_front_images']),
                                                _safeBase64Decode(currentItem['produc_back_images']),
                                                _safeBase64Decode(currentItem['produc_side_images']),
                                              ],
                                            ),
                                          ),
                                        ),
                                        ProductInfo2(
                                          title: currentItem['item_name'] ?? 'Unknown Item',
                                          auctionPrice: double.tryParse(currentItem['auctionPrice']?.toString() ?? '0') ?? 0.0,
                                          description: currentItem['description'] ?? '',
                                          rating: 500,
                                          quantity: 1,
                                          numOfReviews: 500,
                                          isAvailable: true,
                                          color: currentItem['color'] ?? '',
                                          size: currentItem['size'] ?? '',
                                        ),
                                      ],
                                    ),
                                  );

                                  return FadeTransition(
                                    opacity: _fadeAnimation,
                                    child: kIsWeb
                                        ? MouseRegion(
                                            cursor: SystemMouseCursors.click,
                                            child: InkWell(
                                              onTap: () => _navigateToBidScreen(context, currentItem),
                                              child: itemContent,
                                            ),
                                          )
                                        : InkWell(
                                            onTap: () => _navigateToBidScreen(context, currentItem),
                                            child: itemContent,
                                          ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
            ),
          ),
        ],
      ),
    );
  }
}