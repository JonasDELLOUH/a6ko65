import 'dart:ui';
import 'package:a6ko/presentation/pages/panier_page.dart';
import 'package:a6ko/presentation/pages/payment_page.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../data/datasources/string_cam.dart';
import '../../data/models/article.dart';
import '../../data/models/panier.dart';
import '../../data/models/souhait.dart';
import '../../data/repositories/panier_repository.dart';
import '../../state/app_state.dart';
import '../utils/articlestext_styles.dart';
import '../utils/button_style.dart';
import '../utils/colors.dart';

class DetailsPage extends StatefulWidget {
  final Article article;
  final String userEmail;

  const DetailsPage({
    Key? key,
    required this.userEmail,
    required this.article,
  }) : super(key: key);

  @override
  State<DetailsPage> createState() => _DetailsPageState();
}

class _DetailsPageState extends State<DetailsPage> {
  final PanierRepository _panierRepository = PanierRepository();
  final ScrollController _scrollController = ScrollController();
  final ScrollController _tailleController = ScrollController();
  final ScrollController _couleurController = ScrollController();
  final String _articleDefaultImage = Constants.articleDefaultImage;
  // List<String> list = ["M", "L", "X", "XXL"];
  // List<Color> colors = [Colors.orange, Colors.blue, Colors.red, Colors.black87];
  String? selectedColor;
  int indexsize = 0;
  int quantitycount = 1;
  String selectedImage = '';




  // Article _getModifiedArticle() {
  //   List<String> selectedSize = [
  //     (indexsize >= 0 && indexsize < list.length)
  //         ? list[indexsize]
  //         : widget.article.taille[0]
  //   ];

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

  Panier? _getModifiedPanier() {
    // Check if there are available sizes
    if (widget.article.taille.isNotEmpty && (indexsize < 0 || indexsize >= widget.article.taille.length)) {
      showToast("Sélection de taille invalide. Veuillez sélectionner une taille valide.");
      return null;
    }

    List<String> validColors = widget.article.couleurs.where((color) {
      final parsed = fromCssColorString(color);
      return parsed != Colors.transparent;
    }).toList();

    print('Couleurs valides : $validColors');

    // Check if there are available colors
    if (validColors.isEmpty) {
      // If there are no valid colors, just select the first available color
      selectedColor = widget.article.couleurs.first;
      print('Couleur sélectionnée par défaut : $selectedColor');
    } else if (widget.article.couleurs.isNotEmpty && (selectedColor == null || selectedColor!.isEmpty)) {
      // If colors are available but selection is invalid, show a toast
      showToast("Sélection de couleur invalide. Veuillez sélectionner une couleur valide.");
      return null;
    }

    // Return the Panier object with the required fields
    return Panier(
      email: widget.userEmail, // Use the dynamic user email
      dte: DateTime.now(), // Current date and time
      article: widget.article,
      qte: quantitycount, // Selected quantity
      taille: widget.article.taille.isNotEmpty ? widget.article.taille[indexsize] : null, // Use the selected size if available
      couleur: widget.article.couleurs.isNotEmpty ? selectedColor! : null, // Use the selected color if available
      note: widget.article.description,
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
  }


  Future<void> _addToPanier(BuildContext context, AppState appState) async {
    try {
      final panier = _getModifiedPanier();

      // If panier is null due to invalid size or color, stop the process
      if (panier == null) {
        return;  // Don't proceed further
      }

      // Check if the article already exists in the panier
      final existingPanier = appState.panierList.any((p) => p.article.id == panier.article.id);
      if (existingPanier) {
        // If article already exists in the panier, show a message and stop the process
        showToast("L'article est déjà dans le panier.");
        return;  // Stop the process if the item is already in the panier
      }

      // Proceed to add the article to the panier
      print(panier.toJson());

      await appState.addToPanier(panier);

      // Navigator.push(
      //   context,
      //   MaterialPageRoute(
      //     builder: (context) => PanierPage(
      //       userEmail: widget.userEmail,
      //     ),
      //   ),
      // );
    } catch (e) {
      print('Error: $e');
    }
  }

  Future<void> navigateToPayment(BuildContext context, AppState appState) async {
    final panier = _getModifiedPanier();

    if (panier == null) {
      return;
    }

    final existingPanier = appState.panierList.any((p) => p.article.id == panier.article.id);

    if (!existingPanier) {
      await appState.addToPanier(panier);
      print('Panier added successfully');
    }

    // Fetch les paniers enregistrés avec ID depuis le backend
    var panierList = await _panierRepository.getPanierItems(widget.userEmail);
    print('Panier List: $panierList');

    // Maintenant, récupère le panier depuis la liste avec ID
    List<Panier> panierItems = panierList.where((p) => p.article.id == panier.article.id).toList();

    if (panierItems.isEmpty) {
      print('Erreur : Aucun panier correspondant trouvé dans la base.');
      // _showErrorP('Problème lors du chargement du panier pour le paiement.');
      return;
    }

    print('Panier items: ${panierItems.first.toJson()}');

    int _calculateTotalPrice() {
      return panierItems.first.qte * panierItems.first.article.prixC;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentPage(
          totalAmount: _calculateTotalPrice(),
          panierItems: panierItems,
        ),
      ),
    );
  }


  Future<void> _addToSouhait(BuildContext context, AppState appState) async {
    try {
      // final modifiedArticle = _getModifiedArticle();
      final souhait = Souhait(
        email: widget.userEmail,
        dte: Dte(
            type: DateTime.now()),
        article: widget.article,
      );

      // final SouhaitRepository souhaitRepository = SouhaitRepository();
      //
      // // Add to Souhait (wishlist) repository
      // bool success = await souhaitRepository.createSouhait(souhait);

      await appState.addToSouhait(souhait);
      // showDialog(
      //   context: context,
      //   builder: (context) {
      //     return AlertDialog(
      //       title: Text("${widget.article.titre} ajouté à la liste des souhaits!"),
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
      // if (success) {
      //   // Show success dialog for wishlist
      //   showDialog(
      //     context: context,
      //     builder: (context) {
      //       return AlertDialog(
      //         title: Text("${widget.article.titre} ajouté à la liste des souhaits"),
      //         content: Text("L'article a été ajouté à la liste des souhaits."),
      //         actions: [
      //           TextButton(
      //             onPressed: () {
      //               Navigator.of(context).pop(); // Close the dialog
      //             },
      //             child: Text("OK"),
      //           ),
      //         ],
      //       );
      //     },
      //   );
      // } else {
      //   // Show error dialog for wishlist failure
      //   showDialog(
      //     context: context,
      //     builder: (context) {
      //       return AlertDialog(
      //         title: Text("Erreur"),
      //         content: Text("Échec de l'ajout à la liste des souhaits."),
      //         actions: [
      //           TextButton(
      //             onPressed: () {
      //               Navigator.of(context).pop(); // Close the dialog
      //             },
      //             child: Text("OK"),
      //           ),
      //         ],
      //       );
      //     },
      //   );
      // }
    } catch (e) {
      print('Error: $e');
      if (e.toString().contains("L'article existe déjà dans la liste des souhaits.")) {
        showToast("L'article existe déjà dans la liste des souhaits.");
      }else{
        showToast("Echec de l'ajout de l'article à la liste des souhaits");
      }
    }
  }

  void decrementquantity() {
    setState(() {
      if (quantitycount > 0) quantitycount--;
    });
  }

  void incrementquantity() {
    setState(() {
      quantitycount++;
    });
  }

  @override
  void initState() {
    super.initState();

    selectedImage = widget.article.images.i1;
    Future.delayed(Duration(seconds: 1), () async{
      await _scrollController.animateTo(
        300.0, // Scroll position to animate to (in pixels)
        duration: Duration(seconds: 2), // Animation duration
        curve: Curves.easeInOut, // Animation curve
      );

      // Scroll backward after forward animation completes
      await _scrollController.animateTo(
        0.0, // Back to the start position
        duration: Duration(seconds: 3), // Animation duration
        curve: Curves.easeInOut, // Animation curve
      );

      await _tailleController.animateTo(
        300.0, // Scroll position for TAILLE (you can adjust this)
        duration: Duration(seconds: 5),
        curve: Curves.easeInOut,
      );
      // Scroll TAILLE backward
      await _tailleController.animateTo(
        0.0,
        duration: Duration(seconds: 5),
        curve: Curves.easeInOut,
      );

      // Scroll COULEUR forward
      await _couleurController.animateTo(
        300.0, // Scroll position for COULEUR (you can adjust this)
        duration: Duration(seconds: 5),
        curve: Curves.easeInOut,
      );
      // Scroll COULEUR backward
      await _couleurController.animateTo(
        0.0,
        duration: Duration(seconds: 5),
        curve: Curves.easeInOut,
      );
    });
    print(widget.article.couleurs);
  }

  double _getPositionedRightvalue(){
    int imageCount = 0;
    if (widget.article.images.i1.isNotEmpty) imageCount++;
    if (widget.article.images.i2?.isNotEmpty ?? false) imageCount++;
    if (widget.article.images.i3?.isNotEmpty ?? false) imageCount++;

    if (imageCount == 1) return 142.0;
    if (imageCount == 2) return 110.0;
    if (imageCount == 3) return 90.0;

    return 0.0;

  }

  double _getContainerWidth() {
    int imageCount = 0;
    if (widget.article.images.i1.isNotEmpty) imageCount++;
    if (widget.article.images.i2?.isNotEmpty ?? false) imageCount++;
    if (widget.article.images.i3?.isNotEmpty ?? false) imageCount++;

    // Return the width based on image count
    if (imageCount == 1) return 60.0;
    if (imageCount == 2) return 118.0;
    if (imageCount == 3) return 175.0;

    return 0.0; // Default to 0 if no images
  }

  List<Widget> _buildImageWidgets() {
    List<Widget> imageWidgets = [];

    if (widget.article.images.i1.isNotEmpty) {
      imageWidgets.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
          child: GestureDetector(
            onTap: () {
              setState(() {
                selectedImage =
                    widget.article.images.i1;
              });
            },
            child: Container(
              height: 40,
              width: 50,
              decoration: BoxDecoration(
                image: DecorationImage(
                  fit: BoxFit.cover,
                  image: NetworkImage(widget.article.images.i1),
                ),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
      );
    }

    if (widget.article.images.i2?.isNotEmpty ?? false) {
      imageWidgets.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
          child: GestureDetector(
            onTap: () {
              setState(() {
                selectedImage =
                    widget.article.images.i2!; // Update selected image
              });
            },
            child: Container(
              height: 40,
              width: 50,
              decoration: BoxDecoration(
                image: DecorationImage(
                  fit: BoxFit.cover,
                  image: NetworkImage(widget.article.images.i2!),
                ),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
      );
    }

    if (widget.article.images.i3?.isNotEmpty ?? false) {
      imageWidgets.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
          child: GestureDetector(
            onTap: () {
              setState(() {
                selectedImage =
                    widget.article.images.i3!; // Update selected image
              });
            },
            child: Container(
              height: 40,
              width: 50,
              decoration: BoxDecoration(
                image: DecorationImage(
                  fit: BoxFit.cover,
                  image: NetworkImage(widget.article.images.i3!),
                ),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
      );
    }

    return imageWidgets;
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    // final isSouhait = appState.souhaitList
    //     .any((souhait) => souhait.article.id == widget.article.id);
    final isPanier = appState.panierList.any((panier) => panier.article.id == widget.article.id);
    // double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        actions: [
          const SizedBox(width: 5),
          IconButton(
            onPressed: () {
              // _addToSouhait(context, appState);
              _addToPanier(context, appState);
            },
            icon: Container(
              height: 35,
              width: 35,
              decoration: BoxDecoration(
                color: const Color(0xff198754).withOpacity(0.3),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                  isPanier ? Icons.shopping_bag : Icons.shopping_bag_outlined,
                // isSouhait ? Icons.favorite : Icons.favorite_border_outlined,
                color: Colors.black, // You can customize the icon color
              ),
            ),
          )
        ],
        title: Center(child: Text("DETAILS", style: ArticlestextStyles.titre)),
        leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Container(
                height: 35,
                width: 35,
                decoration: BoxDecoration(
                    color: const Color(0xff198754).withOpacity(0.3),
                    borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.arrow_back_ios_new_rounded, size: 18))),
      ),
      body: ListView(
        children: [
          Stack(
            children: [
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Container(
                      height: 300,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          fit: BoxFit.cover,
                          image: NetworkImage(selectedImage),
                        ),
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                  ),
                  const SizedBox(height: 35),
                ],
              ),
              Positioned(
                bottom: 10,
                right: _getPositionedRightvalue(),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    height: 70,
                    width: _getContainerWidth(), // Dynamically adjust width
                    decoration: const BoxDecoration(color: Colors.transparent),
                    child: Stack(
                      children: [
                        BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 8.0, sigmaY: 8.0),
                          child: Container(),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.topRight,
                              colors: [
                                Colors.grey.withOpacity(0.5),
                                Colors.grey.withOpacity(0.5),
                              ],
                            ),
                          ),
                        ),
                        Center(
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children:
                            _buildImageWidgets(), // Build images dynamically
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          AnimatedContainer(
            duration: Duration(seconds: 2),
            curve: Curves.easeInOut,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  toTitleCase(widget.article.titre),
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                // SizedBox(height: 20),
                // Wrapping the Row with SingleChildScrollView for horizontal scrolling
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  controller: _scrollController, // Attach scroll controller here
                  child: Row(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Text(
                        "${toTitleCase(widget.article.genre)}",
                        style: ArticlestextStyles.detail,
                      ),
                      SizedBox(width: 16),
                      Text(
                        "· ${toTitleCase(widget.article.matieres)}",
                        style: ArticlestextStyles.detail,
                      ),
                      SizedBox(width: 16),
                      Text(
                        "· ${widget.article.cat}",
                        style: ArticlestextStyles.detail,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.max,
            children: [

              AnimatedContainer(
                duration: Duration(seconds: 2),
                curve: Curves.easeInOut,
                child: widget.article.taille.isNotEmpty  // Only show if there are sizes available
                    ? Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TAILLE',
                        style: ArticlestextStyles.detail.copyWith(
                          fontSize: MediaQuery.of(context).size.width * 0.04,  // Responsive font size
                        ),
                      ),
                      SizedBox(height: 8),  // Add spacing
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal, // Makes the Row scrollable horizontally
                        controller: _tailleController, // Attach the taille scroll controller
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: widget.article.taille.asMap().entries.map((entry) {
                            int index = entry.key;
                            String item = entry.value;
                            bool isSelected = index == indexsize;

                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  indexsize = index;
                                });
                              },
                              child: Container(
                                margin: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                                decoration: BoxDecoration(
                                  color: isSelected ? Colors.green : Colors.transparent,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Center(
                                  child: Text(
                                    item,
                                    style: TextStyle(
                                      color: isSelected ? Colors.white : Colors.black,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                )
                    : Container(),  // If no sizes, show an empty container
              ),

              // Color Row - Scrollable
              AnimatedContainer(
                duration: Duration(seconds: 2),
                curve: Curves.easeInOut,
                child: widget.article.couleurs.isNotEmpty  // Only show if there are colors available
                    ? Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'COULEUR',
                        style: ArticlestextStyles.detail.copyWith(
                          fontSize: MediaQuery.of(context).size.width * 0.04,  // Responsive font size
                        ),
                      ),
                      SizedBox(height: 8),  // Add spacing
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal, // Makes the Row scrollable horizontally
                        controller: _couleurController, // Attach the couleur scroll controller
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: widget.article.couleurs.asMap().entries.map((entry) {
                            print("Entry: $entry"); // For debugging
                            int index = entry.key;
                            String colorStr = entry.value; // Original color string
                            Color color = fromCssColorString(colorStr); // Convert to Color for display
                            bool isSelected = selectedColor == colorStr; // Compare with the string

                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  selectedColor = colorStr; // Store the original color string
                                  print("Selected Color: $selectedColor");
                                });
                              },
                              child: AnimatedContainer(
                                duration: Duration(milliseconds: 300),
                                width: isSelected ? 30 : 20, // Adjust the width when selected
                                height: 30,                  // Maintain a consistent height
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: color,  // Use the Color object for display
                                  border: Border.all(
                                    color: isSelected ? Colors.black : Colors.transparent, // Border when selected
                                    width: 1,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                )
                    : Container(),  // If no colors, show an empty container
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("QUANTITE",
                          style: ArticlestextStyles.detail),
                      SizedBox(height: 2),
                      Padding(
                        padding: const EdgeInsets.only(left: 33),
                        child: Row(
                          children: [
                            Container(
                              height: 35,
                              width: 35,
                              child: IconButton(
                                color: Colors.black87,
                                padding: EdgeInsets.zero,
                                iconSize: 20,
                                onPressed: decrementquantity,
                                icon: Icon(Icons.remove),
                              ),
                            ),
                            Text('$quantitycount'),
                            SizedBox(width: 8),
                            Container(
                              height: 35,
                              width: 35,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: Colors.black87,
                              ),
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                iconSize: 20,
                                onPressed: incrementquantity,
                                icon: Icon(Icons.add,
                                    color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 5),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("PRIX UNITAIRE",
                          style: ArticlestextStyles.detail),
                      SizedBox(height: 5),
                      Text(
                          '${widget.article.prixC.toStringAsFixed(0)} XOF',
                          style: ArticlestextStyles.TIdetail),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          Container(
            height: 55,
            child: Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(25),
                child: Container(
                  height: 48,
                  width: 260,
                  color: Color(0xff588470),
                  child: ElevatedButton(
                    style: buttonprimary,
                    onPressed: () {
                      navigateToPayment(context, appState);
                    },
                    child: Center(
                      child: Text(
                        "Achetez maintenant",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Container(
          //   height: 50,
          //   child: Center(
          //     child: ClipRRect(
          //       borderRadius: BorderRadius.circular(25),
          //       child: Container(
          //         height: 48,
          //         width: 260,
          //         color: Color(0xff588470),
          //         child: ElevatedButton(
          //           style: buttonprimary,
          //           onPressed: () {
          //             _addToPanier(context, appState);
          //           },
          //           child: Center(
          //             child: Text(
          //               "Ajouter au panier",
          //               style: TextStyle(
          //                 color: Colors.white,
          //                 fontSize: 17,
          //               ),
          //             ),
          //           ),
          //         ),
          //       ),
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }
}
