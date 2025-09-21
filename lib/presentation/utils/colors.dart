import 'dart:ui';

import 'package:flutter/material.dart';

Color backc = Colors.transparent;
Color back = Colors.white54;
Color primaryColors= Color(0xff588470);

Color fromCssColorString(String colorStr) {
  print(colorStr);
  if (colorStr.startsWith('#')) {
    String hexColor = colorStr.replaceAll('#', '');
    if (hexColor.length == 6) {
      print(Color(int.parse('0xFF$hexColor')));
      return Color(int.parse('0xFF$hexColor')); // 6 characters
    } else if (hexColor.length == 3) {
      // Handle 3-character hex (e.g., #F00 -> #FF0000)
      hexColor = hexColor.split('').map((e) => e * 2).join('');
      return Color(int.parse('0xFF$hexColor'));
    }
  }

  // Handle RGB color (e.g., rgb(255, 87, 51))
  if (colorStr.startsWith('rgb(') && colorStr.endsWith(')')) {
    final rgbValues = colorStr.substring(4, colorStr.length - 1)
        .split(',')
        .map((e) => int.parse(e.trim()))
        .toList();

    if (rgbValues.length == 3) {
      return Color.fromRGBO(rgbValues[0], rgbValues[1], rgbValues[2], 1.0);
    }
  }

  return Colors.transparent;
}
