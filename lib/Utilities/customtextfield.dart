import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:whisp/Constants/apptheme.dart';

class CustomTextField extends StatefulWidget {
  final String hintText;
  final bool passWordTestField;
  final TextEditingController controller;
  const CustomTextField({
    super.key,
    required this.hintText,
    required this.passWordTestField,
    required this.controller,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool obscureText = false;

  @override
  void initState() {
    super.initState();
    obscureText = widget.passWordTestField;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: REdgeInsets.symmetric(horizontal: 20.0.w),
      child: TextField(
        controller: widget.controller,
        obscureText: widget.passWordTestField ? obscureText : false,
        cursorColor: Apptheme.primaryColor,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          hint: Text(
            widget.hintText,
            style: TextStyle(fontSize: 16.sp, color: Colors.grey),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0).r,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0).r,
            borderSide: BorderSide(color: Apptheme.primaryColor, width: 2.w),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 15,
          ),
          suffixIcon: widget.passWordTestField
              ? IconButton(
                  onPressed: () {
                    setState(() {
                      obscureText = !obscureText;
                    });
                  },
                  icon: Icon(
                    obscureText ? Icons.visibility_off : Icons.remove_red_eye,
                    color: Apptheme.componentColor,
                  ),
                )
              : null,
        ),
      ),
    );
  }
}
