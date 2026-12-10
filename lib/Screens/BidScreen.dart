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

class BidScreen extends StatefulWidget {
  final user_model merchant;
  final Map<String, dynamic> item;
  final List<Map<String, dynamic>> bids;

  const BidScreen({
    super.key,
    required this.item,
    required this.merchant,
    required this.bids,
  });

  @override
  State<BidScreen> createState() => _BidScreenState();
}

class _BidScreenState extends State<BidScreen> {
  // UI & Hardware Layer Controllers
  final TextEditingController textController = TextEditingController();
  final ScrollController scrollController = ScrollController();
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  final AudioPlayer _audioPlayer = AudioPlayer();

  // Reactive State Properties
  late List<Map<String, dynamic>> _localBids;
  WebSocketChannel? channel;
  bool auctionEnded = false;
  DateTime? serverEndTime;
  List<dynamic> leaderboard = [];
  List<Uint8List> getImages = [];
  int _mainImageIndex = 0;

  // Real-Time Input Error State Tracker
  String? _inputError;

  final String wsUrl = "ws://aflaosi.com/api/wss/auction";

  @override
  void initState() {
    super.initState();

    // Defensive copy isolates mutations local to this view state lifecycle
    _localBids = List<Map<String, dynamic>>.from(widget.bids);

    // Safeguard base64 byte array decoding pipeline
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
      return Uint8List(0);
    }
  }

  // ===================== STREAM CHANNELS =====================
  void _connectWebSocket() {
    try {
      channel = WebSocketChannel.connect(Uri.parse(wsUrl));
      channel!.sink.add(jsonEncode({
        "type": "JOIN_AUCTION",
        "auction_code": widget.item['auction_code'],
      }));
      channel!.stream.listen(_handleMessage,
          onError: (err) => debugPrint("WS Error: $err"));
    } catch (e) {
      debugPrint("WebSocket initialization failed: $e");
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
        "store_image": data['store_image'] != null
            ? jsonDecode(data['store_image'])
            : null,
      };

      // Stop current playback context frame to eliminate rapid audio overlapping exceptions
      try {
        await _audioPlayer.stop();
        await _audioPlayer.play(AssetSource('sounds/bid_sound.mp3'));
      } catch (e) {
        debugPrint("Audio driver context exception tracking: $e");
      }

      setState(() {
        _localBids.insert(0, bid);
        _listKey.currentState
            ?.insertItem(0, duration: const Duration(milliseconds: 300));
        _updateLeaderboard();

        // Re-evaluate current user text input against the freshly arrived highest top bid
        if (textController.text.isNotEmpty) {
          _validateInput(textController.text);
        }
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
        _inputError = null;
      });
    }

    if (data['type'] == 'LEADERBOARD_UPDATE') {
      setState(() {
        leaderboard = data['leaders'];
      });
    }
  }

  // ===================== REAL-TIME VALIDATION ENGINE =====================
  void _validateInput(String value) {
    if (value.isEmpty) {
      setState(() => _inputError = null);
      return;
    }

    final double? inputBid = double.tryParse(value);
    if (inputBid == null) {
      setState(() => _inputError = "Please enter a valid number");
      return;
    }

    // 1. Fetch initial listing floor base price
    final double startingPrice =
        double.tryParse(widget.item['auctionPrice']?.toString() ?? '0') ?? 0.0;

    // 2. Locate current highest offer from sorted live leaderboard records
    double currentHighestBid = 0.0;
    if (leaderboard.isNotEmpty) {
      currentHighestBid =
          double.tryParse(leaderboard.first['amount']?.toString() ?? '0') ??
              0.0;
    }

    // 3. Establish mathematical verification threshold bounds
    final double minimumRequired =
        currentHighestBid > 0 ? currentHighestBid : startingPrice;

    setState(() {
      if (inputBid <= minimumRequired) {
        if (currentHighestBid > 0) {
          _inputError =
              "Bid must clear current top leader position (GHS $currentHighestBid)";
        } else {
          _inputError =
              "Bid must clear initial listing floor base (GHS $startingPrice)";
        }
      } else {
        _inputError = null; // Target pass verified
      }
    });
  }

  void sendBid() {
    if (auctionEnded || textController.text.isEmpty) return;

    // Double-check validation rules before pushing upstream data packages
    _validateInput(textController.text);
    if (_inputError != null) {
      Get.snackbar(
        "Bid Refused",
        _inputError!,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }

    channel?.sink.add(jsonEncode({
      "type": "NEW_BID",
      "auctionCode": widget.item['auction_code'],
      "bidder_id": widget.merchant.user_uid,
      "bidder_name": widget.merchant.user_name,
      "bid_amount": textController.text,
      "store_image": jsonEncode(widget.merchant.user_photo),
    }));

    textController.clear();
    setState(() => _inputError = null);
    FocusScope.of(context).unfocus();
  }

  void _updateLeaderboard() {
    Map<String, Map<String, dynamic>> temp = {};
    for (var bid in _localBids) {
      final bidderId = bid['bidder_id'];
      double bidPrice = bid['price'];
      if (!temp.containsKey(bidderId)) {
        temp[bidderId] = {
          'name': bid['bidder_name'],
          'amount': bidPrice,
          'total': 1,
        };
      } else {
        if (bidPrice > temp[bidderId]!['amount']) {
          temp[bidderId]!['amount'] = bidPrice;
        }
        temp[bidderId]!['total'] += 1;
      }
    }
    leaderboard = temp.values.toList()
      ..sort(
          (a, b) => (b['amount'] as double).compareTo(a['amount'] as double));
  }

  // ===================== UI DESIGN INTERACTION LAYERS =====================
  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
                        backgroundColor: Colors.transparent,

        title: const Text("Auction Center",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Get.back(),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              controller: scrollController,
              padding: EdgeInsets.symmetric(
                  horizontal: kIsWeb ? size.width * 0.1 : 16,
                  vertical: kIsWeb ? 24 : 16),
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
                              color: Colors.black87),
                        ),
                      ),
                      _buildStatusChip(),
                    ],
                  ),
                  const SizedBox(height: 15),
                  _buildBiddingStats(),
                  const SizedBox(height: 20),
                  if (serverEndTime != null || widget.item['ended_at'] != null)
                    AuctionCountdown(
                        serverEndTime: serverEndTime ??
                            DateTime.parse(widget.item['ended_at'])),
                  const SizedBox(height: 25),
                  if (leaderboard.isNotEmpty) ...[
                    const Text("Top Bidders",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    AuctionLeaderboard(leaders: leaderboard),
                  ],
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 15),
                    child: Text("Live Bids",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                  AnimatedList(
                    key: _listKey,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    initialItemCount: _localBids.length,
                    itemBuilder: (context, index, animation) {
                      return SizeTransition(
                        sizeFactor: animation,
                        child: BidCard(
                          bid: _localBids[index],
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
          ),

          // Render operational controls input row only if current client isn't listing merchant
          if (widget.item['auctioner_id'] != widget.merchant.user_uid)
            _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildImageSection(Size size) {
    if (getImages.isEmpty || getImages.every((img) => img.isEmpty)) {
      return SizedBox(
        height: size.height * 0.3,
        child: const Center(
            child:
                Icon(Icons.image_not_supported, size: 50, color: Colors.grey)),
      );
    }
    return SizedBox(
      height: size.height * 0.3,
      child: Row(
        children: [
          Column(
            children: List.generate(
                getImages.length, (index) => _buildThumbnail(index)),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(color: Colors.black12, blurRadius: 8)
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child:
                    Image.memory(getImages[_mainImageIndex], fit: BoxFit.cover),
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
          border: Border.all(
              color: isSelected ? Colors.deepPurple : Colors.transparent,
              width: 2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Image.memory(getImages[index],
              height: 50, width: 50, fit: BoxFit.cover),
        ),
      ),
    );
  }

  Widget _buildStatusChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: auctionEnded ? Colors.grey : Colors.green.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: auctionEnded ? Colors.grey : Colors.green),
      ),
      child: Text(
        auctionEnded ? "ENDED" : "LIVE",
        style: TextStyle(
            color: auctionEnded ? Colors.white : Colors.green,
            fontSize: 10,
            fontWeight: FontWeight.bold),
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
          _statItem("Starting Price", "GHS ${widget.item['auctionPrice']}"),
          _statItem("Total Bids", "${_localBids.length}"),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Text(value,
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple)),
      ],
    );
  }

  Widget _buildInputBar() {
    final bool isButtonDisabled =
        auctionEnded || _inputError != null || textController.text.isEmpty;

    return Container(
      padding: const EdgeInsets.only(left: 20, right: 10, bottom: 30, top: 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              color: Colors.black12, blurRadius: 10, offset: Offset(0, -2))
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment
            .start, // Stabilizes structural heights across error state updates
        children: [
          Expanded(
            child: TextField(
              controller: textController,
              enabled: !auctionEnded,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged:
                  _validateInput, // Runs state inspection parameters synchronously on value edits
              decoration: InputDecoration(
                hintText:
                    auctionEnded ? "Auction has ended" : "Enter your bid...",
                errorText:
                    _inputError, // Inline framework rendering for layout warning messaging
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide:
                      const BorderSide(color: Colors.redAccent, width: 1),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide:
                      const BorderSide(color: Colors.redAccent, width: 1.5),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: FloatingActionButton.small(
              onPressed: isButtonDisabled ? null : sendBid,
              backgroundColor:
                  isButtonDisabled ? Colors.grey : Colors.deepPurple,
              child: const Icon(Icons.gavel, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    // Explicit system resource lifecycle recycling block prevents memory pool leak degradation
    textController.dispose();
    scrollController.dispose();
    channel?.sink.close();
    _audioPlayer.dispose();
    super.dispose();
  }
}
