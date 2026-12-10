import 'dart:typed_data';

import 'package:flutter/material.dart';

class AvatarImage extends StatelessWidget {
  const AvatarImage(
    this.name, {super.key, 
    this.width = 100,
    this.height = 100,
    this.bgColor,
    this.borderWidth = 0,
    this.borderColor,
    this.trBackground = false,
    this.isSVG = true,
    this.radius = 50,
  });

  final Uint8List name;
  final double width;
  final double height;
  final double borderWidth;
  final Color? borderColor;
  final Color? bgColor;
  final bool trBackground;
  final bool isSVG;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return  _buildNetworkImage(context);
  }

  Widget _buildNetworkImage(context) {
    return SizedBox(
      width: width,
      height: height,
      child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.memory(name, fit: BoxFit.cover,)),
    );
  }


}
