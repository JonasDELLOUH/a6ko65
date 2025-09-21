import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import '../../data/models/panier.dart';
import '../../data/models/souhait.dart';
import '../../data/repositories/panier_repository.dart';
import '../../data/repositories/souhait_repository.dart';
import '../../data/models/article.dart';
import '../../state/app_state.dart';
import '../utils/articlestext_styles.dart';
import 'detail_page.dart';

class SouhaitListPage extends StatefulWidget {
  final String email; // User email passed from the HomePage
  const SouhaitListPage({super.key, required this.email});

  @override
  State<SouhaitListPage> createState() => _SouhaitListPageState();
}

class _SouhaitListPageState extends State<SouhaitListPage> {
  final SouhaitRepository _souhaitRepository = SouhaitRepository();
  List<Souhait> _souhaitList = [];
  bool _isLoading = false; // Loading indicator flag
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadSouhaitList();
  }

  void _retryLoadSouhaitList() {
    setState(() {
      _hasError = false;
    });
    _loadSouhaitList();
  }

  // Add to cart method, now accepts article
  Future<void> _addToCart(BuildContext context, Article article, AppState appState) async {
    try {
      // Create Panier model instance dynamically using the article details and user email
      Panier panier = Panier(
        email: widget.email, // Use the dynamic user email
        dte: DateTime.now(), // Current date and time
        article: article,
        qte: 1, // Assuming 1 item added for now
        taille: article.taille.first,
        couleur: article.couleurs.first,
        note: article.description ?? 'No description', // Default note if null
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

      // final PanierRepository panierRepository = PanierRepository();
      //
      // // Add article to panier using the repository
      // await panierRepository.addArticleToPanier(panier);

      // Show success message
      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(content: Text('${article.titre} added to cart!')),
      // );

      await appState.addToPanier(panier);
      // showDialog(
      //   context: context,
      //   builder: (context) {
      //     return AlertDialog(
      //       title: Text("Ajout au panier"),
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
      // Handle errors
      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(content: Text('Failed to add to cart: $e')),
      // );
      // AlertDialog(content: Text("Erreur lors de l'ajout au panier"),);

      if (e.toString().contains("L'article existe déjà dans le panier.")) {
        showToast("L'article existe déjà dans le panier.");
      }else{
        showToast("Echec de l'ajout de l'article au panier");
      }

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

  // Fetch the souhait list for the user
  Future<void> _loadSouhaitList() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      List<Souhait> souhaitList = await _souhaitRepository.getSouhaitByEmail(widget.email);
      setState(() {
        _souhaitList = souhaitList;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
      print('Error loading souhait list: $e');
      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(content: Text('Failed to load wish list. Please try again.')),
      // );
    }
  }

  // Remove an article from the souhait list
  // Future<void> _removeFromSouhait(Souhait souhait) async {
  //   try {
  //     await _souhaitRepository.deleteSouhaitByEmail(souhait);
  //     setState(() {
  //       _souhaitList.remove(souhait);
  //     });
  //     AlertDialog(content: Text("Article supprimé avec succès"),);
  //
  //   } catch (e) {
  //
  //     AlertDialog(content: Text("Erreur lors de la suppression de l'article"),);
  //   }
  // }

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

  Future<void> _removeFromSouhait(Souhait souhait, AppState appState) async {
    try {

      appState.removeFromSouhait(souhait);

      setState(() {
        _souhaitList.remove(souhait);
      });

      print("Article supprimé avec succès");
    } catch (e) {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text("Erreur"),
            content: Text('$e'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();  // Close the dialog
                },
                child: Text("OK"),
              ),
            ],
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();


    return Scaffold(
      appBar: AppBar(
        title: Center(child: Text("MES SOUHAITS", style: ArticlestextStyles.titre)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xff5ca786))) // Loading indicator
          : _hasError
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, color: Colors.red, size: 40),
            SizedBox(height: 10),
            Text(
              'Failed to load wish list.\nPlease check your network connection.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.red, fontSize: 16),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _retryLoadSouhaitList, // Retry loading the list
              child: Text('Retry'),
            ),
          ],
        ),
      )
          : _souhaitList.isEmpty
          ? const Center(child: Text('Aucun article dans la liste des souhaits.'))
          : ListView.builder(
        itemCount: _souhaitList.length,
        itemBuilder: (context, index) {
          final souhait = _souhaitList[index];
          final isPanier = appState.panierList.any((panier) => panier.article.id == souhait.article.id);

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
            elevation: 4.0,
            child: ListTile(
              // Card content
              leading: GestureDetector(
                onTap: () {
                  // Navigate to the DetailsPage when the image is clicked
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DetailsPage(
                        article: souhait.article,
                        userEmail: widget.email, // Pass userEmail to DetailsPage
                      ),
                    ),
                  );
                },
                child: CircleAvatar(
                  radius: 30, // Adjust the size of the circle
                  backgroundImage: NetworkImage(souhait.article.images.i1), // Image URL
                ),
              ),
              title: Text(souhait.article.titre), // Article title
              subtitle: Text(souhait.article.cat), // Article description
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(isPanier ? Icons.shopping_cart: Icons.shopping_cart_outlined),
                    onPressed: () => _addToCart(context, souhait.article, appState), // Add to cart when clicked
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _removeFromSouhait(souhait, appState), // Remove item from wishlist
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}