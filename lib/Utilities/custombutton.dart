import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whisp/Constants/apptheme.dart';

class CustomButton extends StatelessWidget {
  final VoidCallback onPressed;
  final Text buttonText;
  final int width;
  final int height;
  const CustomButton({
    super.key,
    required this.onPressed,
    required this.buttonText,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Apptheme.componentColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15).r,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
        minimumSize: Size(width.w, height.h),
      ),
      onPressed: onPressed,
      child: buttonText,
    );
  }
}
