import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import '../../data/datasources/string_cam.dart';
import '../../data/models/article.dart';
import '../../data/models/panier.dart';
import '../../data/models/souhait.dart';
import '../../data/repositories/panier_repository.dart';
import '../../data/repositories/souhait_repository.dart';
import '../../state/app_state.dart';

class ArticleCard extends StatelessWidget {
  final Article article;
  final String userEmail; // Assuming you get the user's email dynamically
  final VoidCallback? onDetailsPressed;

  const ArticleCard({
    Key? key,
    required this.article,
    required this.userEmail,  // Accept user's email as parameter
    this.onDetailsPressed,
  }) : super(key: key);

  Future<void> _addToCart(BuildContext context, AppState appState) async {
    try {
      Panier panier = Panier(
        email: userEmail, // Use the dynamic user email
        dte: DateTime.now(), // Current date and time
        article: article,
        qte: 1, // Assuming 1 item added for now
        taille: article.taille.first,
        couleur: article.couleurs.first,
        note: article.description,
        traking: Tracking(
          confirmationCrealteur: "false",
          commandeTermine: "false",
          enroute: "false",
          livrer: "false",
        ),
        demandePayementCreateur: DemandePayementCreateur(
          payementEffective: false,
          encaisser: false,
        ),
      );

      // Add to panier using AppState
      await appState.addToPanier(panier);

      // Show success dialog for cart
      // showDialog(
      //   context: context,
      //   builder: (context) {
      //     return AlertDialog(
      //       title: Text("${article.titre} au panier"),
      //       content: Text("Article ajouté au panier"),
      //       actions: [
      //         TextButton(
      //           onPressed: () {
      //             Navigator.of(context).pop();  // Close the dialog
      //           },
      //           child: Text("OK"),
      //         ),
      //       ],
      //     );
      //   },
      // );
    } catch (e) {
      if (e.toString().contains("L'article existe déjà dans le panier.")) {
        showToast("L'article existe déjà dans le panier.");
      }else{
        showToast("Echec de l'ajout de l'article au panier");
      }
      // Show error dialog for cart
      // showDialog(
      //   context: context,
      //   builder: (context) {
      //     return AlertDialog(
      //       title: Text("Erreur"),
      //       content: Text('$e'),
      //       actions: [
      //         TextButton(
      //           onPressed: () {
      //             Navigator.of(context).pop();  // Close the dialog
      //           },
      //           child: Text("OK"),
      //         ),
      //       ],
      //     );
      //   },
      // );
    }
  }

  void showToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT, // Show for a short duration
      gravity: ToastGravity.TOP, // Position at the top of the screen
      timeInSecForIosWeb: 1, // Duration for iOS/Web
      backgroundColor: Colors.black.withOpacity(0.7),
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }

  Future<void> _addToSouhait(BuildContext context, AppState appState) async {
    try {
      final souhait = Souhait(
        email: userEmail, // Use the dynamic user email
        dte: Dte(type: DateTime.now()), // Pass a Dte instance instead of DateTime
        article: article,
      );

      // Add to Souhait (wishlist) using AppState
      await appState.addToSouhait(souhait);

      // Show success dialog for wishlist
      // showDialog(
      //   context: context,
      //   builder: (context) {
      //     return AlertDialog(
      //       title: Text("${article.titre} ajouté à la liste des souhaits!"),
      //       content: Text("Article ajouté à la liste des souhaits"),
      //       actions: [
      //         TextButton(
      //           onPressed: () {
      //             Navigator.of(context).pop();  // Close the dialog
      //           },
      //           child: Text("OK"),
      //         ),
      //       ],
      //     );
      //   },
      // );
    } catch (e) {
      if (e.toString().contains("L'article existe déjà dans la liste des souhaits.")) {
        showToast("L'article existe déjà dans la liste des souhaits.");
      }else{
        showToast("Echec de l'ajout de l'article à la liste des souhaits");
      }
      // showToast('$e');
      // Show error dialog for wishlist
      // showDialog(
      //   context: context,
      //   builder: (context) {
      //     return AlertDialog(
      //       title: Text("Erreur"),
      //       content: Text("$e"),
      //       actions: [
      //         TextButton(
      //           onPressed: () {
      //             Navigator.of(context).pop();  // Close the dialog
      //           },
      //           child: Text("OK"),
      //         ),
      //       ],
      //     );
      //   },
      // );
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final isSouhait = appState.souhaitList.any((souhait) => souhait.article.id == article.id);
    final isPanier = appState.panierList.any((panier) => panier.article.id == article.id);

    return Padding(
      padding: const EdgeInsets.all(10),
      child: GestureDetector(
        onTap: onDetailsPressed,
        child: Stack(
          children: [
            // Image background
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                height: 275,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: NetworkImage(article.images.i1),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),


            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                height: 275, // Adjust the height as needed
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withOpacity(0.8), // Bottom color
                      Colors.transparent, // Top color
                    ],
                    stops: [0.0, 0.3], // Controls where the gradient transitions (from bottom to top)
                  ),
                ),
              ),
            ),
            // Information LEFT
            // Positioned(
            //   top: 0,
            //   left: 0,
            //   child: Container(
            //     child: Padding(
            //       padding: const EdgeInsets.all(15),
            //       child: Column(
            //         crossAxisAlignment: CrossAxisAlignment.start,
            //         children: [
            //           Text(toTitleCase(article.titre), style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            //           // Text(article.taille, style: TextStyle(fontSize: 14)),
            //           // Text(article.matieres, style: TextStyle(fontSize: 14)),
            //           // Text(article.cat, style: TextStyle(fontSize: 14)),
            //         ],
            //       ),
            //     ),
            //   ),
            // ),


            Positioned(
              top: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.only(top: 10, right: 15),
                child: _ActionButton(
                  icon: isSouhait ? Icons.favorite : Icons.favorite_border_outlined,
                  onPressed: () => _addToSouhait(context, appState),
                ),
              ),
            ),

            Positioned(
              top: 0,
              right: 50,
              child: Padding(
                padding: const EdgeInsets.only(top: 10, right: 15),
                child: _ActionButton(
                  icon: isPanier ? Icons.shopping_bag : Icons.shopping_bag_outlined,
                  onPressed: () => _addToCart(context, appState),
                ),
              ),
            ),



            Positioned(
              bottom: 0,
              left: 0,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 20, left: 25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(toTitleCase(article.titre), style: TextStyle(fontSize: 13, fontWeight: FontWeight.normal, color: Colors.white)),
                    // Text(article.taille, style: TextStyle(fontSize: 14)),
                    // Text(article.matieres, style: TextStyle(fontSize: 14)),
                    Text(article.cat, style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            ),

            Positioned(
              bottom: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 20, right: 25),
                child: Text(
                  '${article.prixC} XOF',
                  style: TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.w400),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;

  const _ActionButton({
    required this.icon,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: Container(
        height: 40,
        width: 40,
        color: Color(0xffAED2C1),
        child: IconButton(
          icon: Icon(icon, color: Colors.black),
          onPressed: onPressed,
        ),
      ),
    );
  }
}