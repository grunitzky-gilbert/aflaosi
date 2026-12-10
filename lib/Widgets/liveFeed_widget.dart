import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:aflaosi/Widgets/loading_view.dart';

class liveFeeds extends StatefulWidget {
  const liveFeeds({super.key});

  @override
  State<liveFeeds> createState() => _liveFeedsState();
}

class _liveFeedsState extends State<liveFeeds> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('streams')
            .orderBy("created_at", descending: true)
            .limit(20)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Text(snapshot.error.toString());
          }
          if (!(snapshot.hasData)) {
            return const LoadingView();
          }
          var usersa = snapshot.data!.docs.map(
            (e) => Padding(
                padding: const EdgeInsets.only(right: 15),
                child: GestureDetector(
                  onTap: () {
                    /*PrivateChatPage(
                          peerId:  e.reference.id,
                          peerAvatar: user_model.fromSnapshot(e).user_photo,
                          peerNickname: user_model.fromSnapshot(e).user_name
                      );*/
                  },
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    margin: const EdgeInsets.symmetric(
                        horizontal: 8), // Spacing between cards
                    child: SizedBox(
                      width: 160, // Adjust the width as needed
                      child: Column(
                        children: [
                          Expanded(
                            child: e['offer']['thumbnail_url'] != null
                                ? Image.network(
                                    e['offer']['thumbnail_url'],
                                    fit: BoxFit.cover,
                                  )
                                : const Icon(Icons.live_tv,
                                    size:
                                        50), // Placeholder icon if no thumbnail
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              e['productDetails']['product_name'] ??
                                  'Live Session',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )),
          );
          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 5),
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                // Padding(padding: const EdgeInsets.only(right: 15), child: _buildSearchBox(),),
                ...usersa
              ],
            ),
          );
        });
  }
}
