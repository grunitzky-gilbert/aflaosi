import 'package:aflaosi/services/api_calls.dart';
import 'package:flutter/material.dart';
import 'package:aflaosi/models/user_merchart.dart';

class UserBox extends StatelessWidget {
  call_api callCenter = call_api();
  UserBox({
    super.key,
    required this.user,
    this.width = 100,
    this.height = 100,
  });

  final merchant_model user;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: width,
          height: height,
          child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.memory(
                callCenter.convertBufferToUint8List(user.business_photo),
                fit: BoxFit.cover,
              )),
        ),
        const SizedBox(
          height: 8,
        ),
        Text(
          user.business_name,
          style:
              const TextStyle(fontWeight: FontWeight.w500, color: Colors.black),
        )
      ],
    );
  }
}
