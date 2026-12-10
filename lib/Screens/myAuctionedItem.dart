import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:aflaosi/widgets/AuctionCountdown.dart';
import 'package:aflaosi/widgets/AuctionLeaderboard.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../Widgets/bidCards.dart';
import '../models/user_model.dart';

class myAuctionedItem extends StatefulWidget {
  final user_model merchant;
  final Map<String, dynamic> item;
  final List<Map<String, dynamic>> bids;

  const myAuctionedItem({
    super.key,
    required this.item,
    required this.merchant,
    required this.bids,
  });

  @override
  State<myAuctionedItem> createState() => _myAuctionedItemState();
}

class _myAuctionedItemState extends State<myAuctionedItem> {
  final TextEditingController textController = TextEditingController();
  final ScrollController scrollController = ScrollController();
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  final AudioPlayer _audioPlayer = AudioPlayer();

  WebSocketChannel? channel;
  bool auctionEnded = false;
  DateTime? serverEndTime;
  List<dynamic> leaderboard = [];

  final String wsUrl = "ws://aflaosi.com/api/wss/reverse";
  List<Uint8List> getImages = [];
  int _mainImageIndex = 0;

  @override
  void initState() {
    super.initState();

    getImages = [
      _safeBase64Decode(widget.item['produc_front_images']),
      _safeBase64Decode(widget.item['produc_back_images']),
      _safeBase64Decode(widget.item['produc_side_images'])
    ];
    
    _updateLeaderboard();
    _connectWebSocket();
  }

  Uint8List _safeBase64Decode(dynamic value) {
    try {
      if (value == null || value.toString().isEmpty) return Uint8List(0);
      return base64Decode(value.toString());
    } catch (e) {
      debugPrint("Decoding stream byte collision: $e");
      return Uint8List(0);
    }
  }

  void _connectWebSocket() {
    try {
      channel = WebSocketChannel.connect(Uri.parse(wsUrl));
      channel!.sink.add(jsonEncode({
        "type": "JOIN_AUCTION",
        "auction_code": widget.item['auction_code'],
      }));
      channel!.stream.listen(_handleMessage, onError: (err) => debugPrint("WS Error: $err"));
    } catch (e) {
      debugPrint("WS Connection Initialization fault: $e");
    }
  }

  void _handleMessage(dynamic message) async {
    final data = jsonDecode(message);

    if (data['type'] == 'BID_UPDATE') {
      final bid = {
        "id": DateTime.now().millisecondsSinceEpoch,
        "auction_code": data['auctionCode'],
        "bidder_id": data['bidder_id'],
        "bidder_name": data['bidder_name'],
        "price": double.tryParse(data['bid_amount'].toString()) ?? 0.0,
        "store_image": data['store_image'] != null ? jsonDecode(data['store_image']) : null,
      };

      try {
        await _audioPlayer.stop();
        await _audioPlayer.play(AssetSource('sounds/bid_sound.mp3'));
      } catch (e) {
        debugPrint("Audio engine error: $e");
      }

      setState(() {
        widget.bids.insert(0, bid);
        _listKey.currentState?.insertItem(0, duration: const Duration(milliseconds: 300));
        _updateLeaderboard();
      });
    }

    if (data['type'] == 'AUCTION_STARTED') {
      setState(() {
        serverEndTime = DateTime.parse(data['ended_at']).toUtc();
        auctionEnded = false;
      });
    }

    if (data['type'] == 'AUCTION_ENDED') {
      setState(() {
        auctionEnded = true;
      });
    }

    if (data['type'] == 'LEADERBOARD_UPDATE') {
      setState(() {
        leaderboard = data['leaders'];
      });
    }
  }

  void sendBid() {
    if (auctionEnded || textController.text.isEmpty) return;

    channel?.sink.add(jsonEncode({
      "type": "NEW_BID",
      "auctionCode": widget.item['auction_code'],
      "bidder_id": widget.merchant.user_uid,
      "bidder_name": widget.merchant.user_name,
      "bid_amount": textController.text,
      "store_image": jsonEncode(widget.merchant.user_photo),
    }));

    textController.clear();
    FocusScope.of(context).unfocus();
  }

  void _updateLeaderboard() {
    Map<String, Map<String, dynamic>> temp = {};

    for (var bid in widget.bids) {
      final bidderId = bid['bidder_id'];
      double bidPrice = bid['price'];
      if (!temp.containsKey(bidderId)) {
        temp[bidderId] = {
          'name': bid['bidder_name'],
          'amount': bidPrice,
          'total': 1,
        };
      } else {
        // REVERSE AUCTION RULE: Keep track of the LOWEST offer submitted by each vendor
        if (bidPrice < temp[bidderId]!['amount']) {
          temp[bidderId]!['amount'] = bidPrice;
        }
        temp[bidderId]!['total'] += 1;
      }
    }

    // REVERSE AUCTION LEADERBOARD RULE: Sort ascending (lowest price hits position #1)
    leaderboard = temp.values.toList()
      ..sort((a, b) => (a['amount'] as double).compareTo(b['amount'] as double));
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
                        backgroundColor: Colors.transparent,

        title: const Text("Request Details", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        elevation: 2,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(4)),
        ),
      ),
      body: SingleChildScrollView(
        controller: scrollController,
        padding: EdgeInsets.symmetric(
            horizontal: kIsWeb ? size.width * 0.1 : 16, 
            vertical: 16
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImageSection(size),
            const SizedBox(height: 20),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '${widget.item['item_name']}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                _buildStatusChip(),
              ],
            ),
            
            const SizedBox(height: 15),
            _buildBiddingStats(),
            const SizedBox(height: 20),

            // Fixed Single-instance Conditional Countdown Frame
            AuctionCountdown(
                serverEndTime: serverEndTime ?? DateTime.parse(widget.item['ended_at'])),

            const SizedBox(height: 25),

            if (leaderboard.isNotEmpty) ...[
              const Text("Leading Low Offers", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
              const SizedBox(height: 10),
              AuctionLeaderboard(leaders: leaderboard),
            ],

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 15),
              child: Text("Live Offers Received", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
            ),

            AnimatedList(
              key: _listKey,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              initialItemCount: widget.bids.length,
              itemBuilder: (context, index, animation) {
                return SizeTransition(
                  sizeFactor: animation,
                  child: BidCard(
                    bid: widget.bids[index],
                    item: widget.item,
                    vender: widget.merchant,
                    auctioner_id: widget.item['auctioner_id'],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSection(Size size) {
    if (getImages.isEmpty || getImages.every((img) => img.isEmpty)) {
      return SizedBox(
        height: size.height * 0.25,
        child: const Center(child: Icon(Icons.image_not_supported, size: 50, color: Colors.grey)),
      );
    }
    return SizedBox(
      height: size.height * 0.25,
      child: Row(
        children: [
          Column(
            children: List.generate(getImages.length, (index) => _buildThumbnail(index)),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.memory(getImages[_mainImageIndex], fit: BoxFit.cover),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThumbnail(int index) {
    if (getImages[index].isEmpty) return const SizedBox.shrink();
    bool isSelected = _mainImageIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _mainImageIndex = index),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          border: Border.all(color: isSelected ? Colors.deepPurple : Colors.transparent, width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.memory(getImages[index], height: 42, width: 42, fit: BoxFit.cover),
        ),
      ),
    );
  }

  Widget _buildStatusChip() {
    String statusText = (widget.item['status'] ?? (auctionEnded ? 'ENDED' : 'LIVE')).toString().toUpperCase();
    bool isLive = statusText == 'LIVE';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isLive ? Colors.green.withOpacity(0.1) : Colors.grey.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isLive ? Colors.green : Colors.grey),
      ),
      child: Text(
        statusText,
        style: TextStyle(color: isLive ? Colors.green : Colors.black54, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildBiddingStats() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.deepPurple.withOpacity(0.05),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Clear Sourcing Terminology: Maximum Budget instead of Starting Price
          _statItem("Maximum Budget", "GHS ${widget.item['auctionPrice']}"),
          _statItem("Offers Received", "${widget.bids.length}"),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
      ],
    );
  }

  @override
  void dispose() {
    textController.dispose();
    scrollController.dispose();
    channel?.sink.close();
    _audioPlayer.dispose();
    super.dispose();
  }
}