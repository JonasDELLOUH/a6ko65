import 'package:flutter/material.dart';

class Slide extends StatelessWidget {
  final String imagePath;
  final double height;
  final double width;
  final BorderRadius? borderRadius;

  const Slide({
    Key? key,
    required this.imagePath,
    this.height = 230,
    this.width = 330,
    this.borderRadius,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
      child: ClipRRect(
        borderRadius: borderRadius ?? BorderRadius.circular(20),
        child: Container(
          height: height,
          width: width,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(imagePath),
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }
}