import 'package:flutter/material.dart';

class MyButtons extends StatelessWidget {
  final Color intialColor;
  final Color secondColor;
  final VoidCallback onTap;
  final String buttonText;
  const MyButtons({super.key, required this.intialColor, required this.secondColor, required this.onTap, required this.buttonText});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: intialColor,
        foregroundColor: secondColor,
      ),
      onPressed: onTap,
      child: Text(buttonText),
    );
  }
}
