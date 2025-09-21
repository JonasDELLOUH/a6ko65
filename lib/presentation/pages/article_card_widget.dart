import 'package:flutter/material.dart';

class ArticleCardWidget extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String category;
  final String price;
  final VoidCallback onDetailsPressed;

  const ArticleCardWidget({
    Key? key,
    required this.imageUrl,
    required this.title,
    required this.category,
    required this.price,
    required this.onDetailsPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(5),
      child: GestureDetector(
        onTap: onDetailsPressed,
        child: Stack(
          children: [
            // Image background
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Container(
                height: 275,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: NetworkImage(imageUrl),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),

            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                height: 275,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withOpacity(0.8), // Bottom color
                      Colors.transparent, // Top color
                    ],
                    stops: [0.0, 0.3],
                  ),
                ),
              ),
            ),

            // Information at the bottom left
            // Positioned(
            //   bottom: 0,
            //   left: 0,
            //   child: Padding(
            //     padding: const EdgeInsets.only(bottom: 20, left: 25),
            //     child: Column(
            //       crossAxisAlignment: CrossAxisAlignment.start,
            //       children: [
            //         Text(
            //           toTitleCase(title),
            //           style: TextStyle(fontSize: 13, fontWeight: FontWeight.normal, color: Colors.white),
            //         ),
            //         Text(
            //           category,
            //           style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.w500),
            //         ),
            //       ],
            //     ),
            //   ),
            // ),

            // Price at the bottom right
            Positioned(
              bottom: 0,
              left: 0,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12, left: 12),
                child: Text(
                  '$price XOF',
                  style: TextStyle(fontSize: 14, color: Colors.white, fontWeight: FontWeight.w400),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String toTitleCase(String text) {
    if (text.isEmpty) return text;
    return text.split(' ').map((word) {
      final firstLetter = word[0].toUpperCase();
      final remaining = word.substring(1).toLowerCase();
      return firstLetter + remaining;
    }).join(' ');
  }
}
