import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import '../utils/button_style.dart';

class Loginbutton extends StatelessWidget {
  final String imageicon;
  final String titre;
  final VoidCallback onPresseds;

  const Loginbutton({
    Key? key,
    required this.imageicon,
    required this.titre,
    required this.onPresseds,
  }): super(key: key);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: Container(
        height: 60,
        width: 290,
        color: Colors.transparent,
        child: Stack(
          children: [
            //blur effect
            BackdropFilter(filter:
            ImageFilter.blur(
              sigmaX: 2.0,
              sigmaY: 2.0,
            ),
              child: Container(
              ),
            ),
            //gradient
            Container(
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.grey),
                  gradient: LinearGradient(
                      begin:Alignment.topLeft,
                      end:Alignment.topRight,
                      colors: [
                        Colors.white.withOpacity(0.15),
                        Colors.white.withOpacity(0.05)
                      ]
                  )
              ),
            ),
            // child
            Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children:[
                  ElevatedButton(
                    style: buttonprimary,
                    onPressed: onPresseds,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        //image
                        Padding(
                          padding: const EdgeInsets.only(left: 5),
                          child: Container(
                            height: 35 ,
                            width: 35,
                            child: Image.asset(
                              width: 35,
                              imageicon,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        SizedBox(width: 10),

                        Text(titre,
                          style: TextStyle(
                            color: Colors.white,
                          ),),
                        //text
                      ],
                    ),
                  ),

                ]

            )],
        ),

      ),
    );
  }
}
