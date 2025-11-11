import 'package:flutter/material.dart';

class Apptheme {
  static final Color primaryColor = Color(0xFF6C63FF);
  static final Color backGroundColor = Color(0xFFF5F6FA);
  static final Color componentColor = Color(0xFF0473f3);
  static final Color textColor = Color(0xFF424f63);

  ThemeData appColorsData = ThemeData(
    scaffoldBackgroundColor: backGroundColor,
    primaryColor: primaryColor,
    fontFamily: 'SpaceGrotesk',
    
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
  );
}
