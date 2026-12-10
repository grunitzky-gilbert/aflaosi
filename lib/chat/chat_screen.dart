import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:aflaosi/Widgets/custom_snackbar.dart';
import 'package:aflaosi/Widgets/loading_view.dart';
import 'package:aflaosi/controller/privateChatProvider.dart';
import 'package:aflaosi/models/message_model.dart';
import 'package:aflaosi/models/user_model.dart';
import 'package:aflaosi/services/api_calls.dart';
import 'package:aflaosi/services/audiowave.dart';
import 'package:aflaosi/services/chatService.dart';
import 'package:aflaosi/services/imageService.dart';
import 'package:aflaosi/services/recordAnex.dart';
import 'package:aflaosi/services/webaudioPlayer.dart';
import 'package:aflaosi/theme/palette.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:flutter/foundation.dart';
import 'dart:typed_data';
import 'package:record/record.dart';
import 'package:just_audio/just_audio.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class PrivateChatPage extends StatefulWidget {
  final String peerId;
  final Uint8List peerAvatar;
  final String peerNickname;
  final user_model vendor;
  final String token;

  const PrivateChatPage(
      {super.key,
      required this.peerId,
      required this.peerAvatar,
      required this.peerNickname,
      required this.vendor,
      required this.token});

  @override
  State createState() => privateChatPageState(
      peerId: peerId,
      peerAvatar: peerAvatar,
      peerNickname: peerNickname,
      vendor: vendor,
      token: token);
}

class privateChatPageState extends State<PrivateChatPage> {
  privateChatPageState(
      {Key? key,
      required this.peerId,
      required this.peerAvatar,
      required this.peerNickname,
      required this.vendor,
      required this.token});
  final user_model vendor;
  String peerId;
  Uint8List peerAvatar;
  String peerNickname;
  String token;
  late String currentUserId;
  final player = AudioPlayer();
  bool _isPlaying = false;

  List<QueryDocumentSnapshot> listMessage = [];
  int _limit = 20;
  final int _limitIncrement = 20;
  String groupChatId = "";

  File? imageFile;
  bool isLoading = false;
  bool isShowSticker = false;
  String imageUrl = "";
  String my_name = "";
  String my_photo = "";
  String my_token = "";

  final TextEditingController textEditingController = TextEditingController();
  final ScrollController listScrollController = ScrollController();
  final FocusNode focusNode = FocusNode();
  call_api callCenter = call_api();

  late privateChatProvider chatProvider;
  FirebaseAuth auth = FirebaseAuth.instance;
  bool _isLoading = false;
  List<dynamic> messageData = [];

  late ChatService chatService;
  bool isRecording = false;
  String recordDuration = "00:00";
  Timer? _timer;
  String baseurlaas = "https://aflaosi.com/api";

  @override
  void initState() {
    super.initState();
    chatService = ChatService(vendor.user_uid);
    chatService.connect();
    // Listen for new messages
    chatService.messages.listen((data) {
      final msg = jsonDecode(data);
      setState(() {
        messageData.insert(0, msg); // Add new message to top
      });
    });

    loadAllData();
  }

  Future<void> loadAllData() async {
    setState(() => _isLoading = true);
    try {
      await Future.wait<void>([
        getMM(),
      ]);
    } catch (e) {
      print("Error loading data: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  getMM() async {
    Map<String, dynamic> value = await callCenter.getMessages(
        vendor.user_uid, peerId, vendor.authorization);
    setState(() {
      messageData = value['data'];
    });
  }

  _scrollListener() {
    if (listScrollController.offset >=
            listScrollController.position.maxScrollExtent &&
        !listScrollController.position.outOfRange &&
        _limit <= listMessage.length) {
      setState(() {
        _limit += _limitIncrement;
      });
    }
  }

  void onFocusChange() {
    if (focusNode.hasFocus) {
      // Hide sticker when keyboard appear
      setState(() {
        isShowSticker = false;
      });
    }
  }

  void onSendMessage(String content, String type) {
    if (content.trim().isNotEmpty) {
      Uint8List avarta = callCenter.convertBufferToUint8List(vendor.user_photo);
      textEditingController.clear();
      chatService.sendMessage(
          vendor.user_uid,
          peerId,
          content,
          vendor.user_name,
          avarta,
          DateTime.now(),
          vendor.authorization,
          vendor.user_uid,
          "text",
          vendor.token);

      //chatProvider.sendMessage(vendor,content,type,vendor.user_uid, peerId,vendor.user_name, avarta,  vendor.token );
      listScrollController.animateTo(0,
          duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    } else {
      customSnackBar("Error sending ", "Nothing to send", Palette.error);
    }
  }

  Widget buildItem(int index, Map<String, dynamic>? document) {
    if (document != null) {
      message_chat messageChat = message_chat.fromMap(document);
      bool isMe = messageChat.who == vendor.user_uid;

      final bubbleColor = isMe
          ? LinearGradient(colors: [Colors.deepPurple, Colors.purpleAccent])
          : LinearGradient(
              colors: [Colors.grey.shade200, Colors.grey.shade300]);

      return Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisAlignment:
              isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!isMe)
              CircleAvatar(
                radius: 18,
                backgroundImage: messageChat.image.isNotEmpty
                    ? MemoryImage(base64Decode(messageChat.image))
                    : null,
                child: messageChat.image.isEmpty
                    ? const Icon(Icons.account_circle, color: Colors.white)
                    : null,
                backgroundColor: Colors.deepPurple,
              ),
            if (!isMe) const SizedBox(width: 8),
            Flexible(
              child: Column(
                crossAxisAlignment:
                    isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: bubbleColor,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(18),
                        topRight: Radius.circular(18),
                        bottomLeft: Radius.circular(isMe ? 18 : 0),
                        bottomRight: Radius.circular(isMe ? 0 : 18),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 4,
                          spreadRadius: 1,
                        )
                      ],
                    ),
                    child: messageChat.type == "text"
                        ? Text(
                            messageChat.message,
                            style: TextStyle(
                                color: isMe ? Colors.white : Colors.black87,
                                fontWeight: FontWeight.w500),
                          )
                        : messageChat.type == "image" &&
                                messageChat.fileUrl.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  "$baseurlaas${messageChat.fileUrl}",
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.broken_image,
                                          color: Colors.red),
                                ),
                              )
                            : messageChat.fileUrl.isNotEmpty
                                ? IconButton(
                                    icon: Icon(
                                      _isPlaying
                                          ? Icons.pause_circle
                                          : Icons.play_circle,
                                      color: isMe
                                          ? Colors.white
                                          : Colors.deepPurple,
                                      size: 30,
                                    ),
                                    onPressed: () async {
                                      try {
                                        await player.setUrl(
                                            "$baseurlaas${messageChat.fileUrl}");
                                        if (_isPlaying) {
                                          setState(() {
                                            _isPlaying = false;
                                          });
                                          player.pause();
                                        } else {
                                          setState(() {
                                            _isPlaying = true;
                                          });
                                          player.play();
                                          setState(() {
                                            _isPlaying = false;
                                          });
                                        }
                                      } catch (e) {
                                        print("Error playing audio: $e");
                                      }
                                    },
                                  )
                                : const SizedBox.shrink(),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('hh:mm a').format(
                        DateTime.parse(messageChat.timestamp.toString())),
                    style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                        fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
            if (isMe) const SizedBox(width: 8),
            if (isMe)
              CircleAvatar(
                radius: 18,
                backgroundImage: messageChat.image.isNotEmpty
                    ? MemoryImage(base64Decode(messageChat.image))
                    : null,
                child: messageChat.image.isEmpty
                    ? const Icon(Icons.account_circle, color: Colors.white)
                    : null,
                backgroundColor: Colors.deepPurple,
              ),
          ],
        ),
      );
    } else {
      return const SizedBox.shrink();
    }
  }

  Future<bool> onBackPress() {
    if (isShowSticker) {
      setState(() {
        isShowSticker = false;
      });
    } else {
      Get.back();
    }

    return Future.value(false);
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    return Scaffold(
                backgroundColor: const Color(0xFFF8F9FA),

      appBar: AppBar(
                backgroundColor: Colors.transparent,

        title: Row(
          children: [
            Material(
              child: peerAvatar.isNotEmpty
                  ? Image.memory(
                      peerAvatar,
                      width: 35,
                      height: 35,
                      fit: BoxFit.cover,
                    )
                  : Icon(
                      Icons.account_circle,
                      size: 35,
                      color: Colors.deepPurple,
                    ),
              borderRadius: BorderRadius.all(Radius.circular(18)),
              clipBehavior: Clip.hardEdge,
            ),
            const SizedBox(width: 12),
            Text(
              peerNickname,
              style: const TextStyle(
                  color: Colors.black, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        centerTitle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(2)),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.only(
            left: size.width > 1200 ? size.width * 0.1 : 0,
            right: size.width > 1200 ? size.width * 0.1 : 0),
        child: Container(
          width:  size.width >1200 ? size.width * 0.8 : size.width,
          child: WillPopScope(
            onWillPop: onBackPress,
            child: Stack(
              children: <Widget>[
                Column(
                  children: <Widget>[
                    // List of messages
                    buildListMessage(),
                  ],
                ),

                // Loading
                buildLoading()
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: buildInput(),
    );
  }

  Widget buildLoading() {
    return Positioned(
      child: isLoading ? const LoadingView() : const SizedBox.shrink(),
    );
  }

  Widget buildInput() {
    return Container(
      width: double.infinity,
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      color: Colors.white,
      child: Row(
        children: <Widget>[
          Flexible(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(25),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                onSubmitted: (value) {
                  onSendMessage(textEditingController.text, "text");
                },
                style: const TextStyle(color: Colors.black, fontSize: 15),
                controller: textEditingController,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: "Type your message...",
                ),
                focusNode: focusNode,
              ),
            ),
          ),
          const SizedBox(width: 6),
          ImagePickerWidget(
            onSend: (file) async {
              Uint8List avarta =
                  callCenter.convertBufferToUint8List(vendor.user_photo);
              await chatService.sendImage(
                vendor.user_uid,
                peerId,
                "",
                vendor.user_name,
                avarta,
                DateTime.now(),
                vendor.authorization,
                vendor.user_uid,
                "image",
                token,
                file,
              );
            },
          ),
          const SizedBox(width: 6),
          AudioRecorderWidget(
            onSend: (file) async {
              Uint8List avarta =
                  callCenter.convertBufferToUint8List(vendor.user_photo);
              await chatService.stopRecording(
                vendor.user_uid,
                peerId,
                "",
                vendor.user_name,
                avarta,
                DateTime.now(),
                vendor.authorization,
                vendor.user_uid,
                "voice",
                token,
                file,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget buildListMessage() {
    return Flexible(
      child: !_isLoading
          ? messageData.isNotEmpty
              ? Container(
                  color: Colors.white70,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(10),
                    itemBuilder: (context, index) =>
                        buildItem(index, messageData[index]),
                    itemCount: messageData.length,
                    reverse: true,
                    controller: listScrollController,
                  ),
                )
              : const Center(child: Text("No message here yet"))
          : const Center(
              child: CircularProgressIndicator(
                color: Colors.deepPurple,
              ),
            ),
    );
  }
}
