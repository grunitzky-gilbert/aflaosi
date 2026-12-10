import 'package:flutter/material.dart';

import '../theme/palette.dart';

/// Customized button to be used in whole app.
class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;

  const CustomButton({super.key, required this.text, this.onTap});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          foregroundColor:   Colors.deepPurple,
          backgroundColor:  Colors.deepPurple,
          shape: RoundedRectangleBorder(
              side: BorderSide(color: Palette.bg),
              borderRadius: const BorderRadius.all(Radius.circular(4))),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.white,
          ),
        ));
  }
}
