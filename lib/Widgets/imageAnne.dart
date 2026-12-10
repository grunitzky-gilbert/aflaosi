import 'dart:async';
import 'package:aflaosi/Widgets/loading_view.dart';
import 'package:flutter/material.dart';
import 'dart:typed_data' as ty;

class ImageAnimationX extends StatefulWidget {
  final List<ty.Uint8List> imageUrls;

  const ImageAnimationX({super.key, required this.imageUrls});
  @override
  _ImageAnimationStateX createState() =>
      _ImageAnimationStateX(imageUrls: imageUrls);
}

class _ImageAnimationStateX extends State<ImageAnimationX> {
  final List<ty.Uint8List> imageUrls;
  _ImageAnimationStateX({required this.imageUrls});

  int currentIndex = 0;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      setState(() {
        currentIndex = (currentIndex + 1) % imageUrls.length;
      });
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: imageUrls.isNotEmpty
          ? SizedBox(
              width: 200,
              height: 200,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  fit: BoxFit.contain,
                  imageUrls[currentIndex],
                ),
              ),
            )
          : const LoadingView(),
    );
  }
}
