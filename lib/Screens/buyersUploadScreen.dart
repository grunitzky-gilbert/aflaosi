import 'package:aflaosi/Screens/auctionItem.dart';
import 'package:aflaosi/Screens/auction_center_screen.dart';
import 'package:aflaosi/Screens/myAuctionList.dart';
import 'package:aflaosi/Widgets/cartAnnes.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class auctionHome extends StatefulWidget {
  static const String routeName = '/auction';
  static Route route() {
    return MaterialPageRoute(
      settings: const RouteSettings(name: routeName),
      builder: (_) => const auctionHome(),
    );
  }

  final user_model? vendor;
  const auctionHome({super.key, this.vendor});
  @override
  State<auctionHome> createState() => _auctionHomeState(vendor: vendor);
}

class _auctionHomeState extends State<auctionHome> {
  final user_model? vendor;
  _auctionHomeState({required this.vendor});
  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
                backgroundColor: const Color(0xFFF8F9FA),

      appBar: AppBar(
                        backgroundColor: Colors.transparent,

        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Get.back();
          },
        ),
        centerTitle: true,
        title: const Text(
          'REQUEST HOME',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w700),
        ),
        elevation: 4,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(12)),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(
            left: size.width > 1200 ? size.width * 0.16 : 12,
            right: size.width > 1200 ? size.width * 0.16 : 12,
            top: 18,
            bottom: 18,
          ),
          child: SizedBox(
            width: size.width >1200 ? size.width * 0.55 : size.width,
            child: Center(
              child: Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'How can we help you?',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepPurple),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: size.width > 1200 ? 420 : double.infinity,
                        child: CartButtonAnn(
                          title: 'REQUEST ITEM',
                          press: () {
                            Get.to(() => auctionItem(vendor: vendor!));
                          },
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: size.width > 1200 ? 420 : double.infinity,
                        child: CartButtonAnn(
                          title: 'REQUESTED ITEMS',
                          press: () {
                            Get.to(() => myAuctionList(merchant: vendor!));
                          },
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: size.width > 1200 ? 420 : double.infinity,
                        child: CartButtonAnn(
                          title: 'ONGOING AUCTION',
                          press: () {
                            Get.to(
                                () => AuctionCenterScreen(merchant: vendor!));
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
