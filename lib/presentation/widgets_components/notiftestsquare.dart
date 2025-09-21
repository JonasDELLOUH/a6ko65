import 'package:flutter/material.dart';

class Notiftestsquare extends StatelessWidget {
  const Notiftestsquare({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 140,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            Container(
              height: 35,
              child:
              Row(
                children: [
                  Container(
                    height: 25,
                    width: 25,
                    decoration: BoxDecoration(
                      color: Colors.grey,
                      shape: BoxShape.circle,
                      border:Border.symmetric(horizontal: BorderSide(color: Colors.black),vertical: BorderSide(color: Colors.black)),
                    ),
                  ),
                  SizedBox(width: 5,),

                  Text("AVA Tech",style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),)
                ],
              ),

            ),
            SizedBox(height: 3,),

            Expanded(
              child: Container(
                child: RichText(text: TextSpan(style: TextStyle(color: Colors.black87,fontWeight: FontWeight.w500),
                  text:"Une nouvelle mise à jour est disponible maintenant. Télécharger l'application sur notre site internet officiel, playstore ou appstore et accèder aux nouvelles fonctionnalité ",
                )),

              ),
            ),
            SizedBox(height: 3,),

            Container(
              alignment: AlignmentDirectional.centerEnd,
              height: 25,
              child: Text("Il y a 1 heure",style: TextStyle(color: Colors.black87,fontSize:12,fontWeight: FontWeight.w400),
              ),),
            SizedBox(height: 10,),
            Divider(
              height:1,
            )


          ],
        ),
      ),
    );
  }
}