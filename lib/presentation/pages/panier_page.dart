import 'package:a6ko/presentation/pages/payment_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';  // Import Slidable
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../data/models/article.dart';
import '../../data/models/panier.dart';
import '../../data/models/payment_params.dart';
import '../../data/repositories/panier_repository.dart';
import '../../data/repositories/payment_repository.dart';
import '../../state/app_state.dart';
import '../utils/articlestext_styles.dart';
import '../utils/colors.dart';
import 'detail_page.dart';

class PanierPage extends StatefulWidget {
  final String userEmail;

  const PanierPage({super.key, required this.userEmail});

  @override
  State<PanierPage> createState() => _PanierPageState();
}

class _PanierPageState extends State<PanierPage> with WidgetsBindingObserver{
  // double _keyboardHeight = 0;
  // bool _isKeyboardVisible = false;
  double totalAmount = 0;
  final String _shopKey = Constants.shopKey;
  // final PaymentRepository _paymentRepository = PaymentRepository();
  final PanierRepository _panierRepository = PanierRepository();
  List<Panier> panierItems = [];
  Set<String> selectedItems = {}; // Track selected items by their IDs
  bool selectAll = false;
  bool _isLoading = true;
  bool _hasError = false;
  // int selectedTab = 0; // 0 for Mobile Money, 1 for Wallet
  //
  // // Form fields
  // String? selectedCountry;
  // String? selectedOperator;
  // String phoneNumber = '';
  //
  // // Mobile Money countries and operators
  // final List<Map<String, String>> countries = [
  //   {'code': '229', 'flag': '🇧🇯 (+229)', 'name': 'Benin'},
  //   {'code': '228', 'flag': '🇹🇬 (+228)', 'name': 'Togo'},
  //   {'code': '225', 'flag': '🇨🇮 (+225)', 'name': 'Ivory Coast'},
  //   {'code': '237', 'flag': '🇨🇲 (+237)', 'name': 'Cameroon'},
  //   {'code': '242', 'flag': '🇨🇬 (+242)', 'name': 'Congo'},
  // ];
  //
  // final List<Map<String, String>> operators = [
  //   {'name': 'Orange MoneyBF', 'value': 'ORANGE_BF'},
  //   {'name': 'MTN Money', 'value': 'MTN_BENIN'},
  //   {'name': 'Moov Money', 'value': 'MOOV_BENIN'},
  // ];

  @override
  void initState() {
    super.initState();
    _loadPanierItems();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    // Remove the observer when the widget is disposed
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  // void didChangeMetrics() {
  //   // Detect if the keyboard is visible or not
  //   final keyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;
  //   setState(() {
  //     _isKeyboardVisible = keyboardVisible;
  //     _keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
  //   });
  // }

  void _loadPanierItems() async {
    setState(() {
      _isLoading = true;
    });

    try {
      panierItems = await _panierRepository.getPanierItems(widget.userEmail);
      // print('Panier items loaded: ${panierItems.first.couleurs}');
      setState(() {});
    } catch (e) {
      print('Error loading panier items: $e');
      setState(() {
        _hasError = true;
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  // void _toggleSelectAll(bool? value) {
  //   setState(() {
  //     selectAll = value ?? false;
  //     if (selectAll) {
  //       selectedItems = Set.from(panierItems.map((e) => e.id)); // Select all items
  //     } else {
  //       selectedItems.clear(); // Deselect all items
  //     }
  //   });
  // }
  //
  // void _toggleSelectItem(String id) {
  //   setState(() {
  //     if (selectedItems.contains(id)) {
  //       selectedItems.remove(id); // Deselect item
  //       selectAll = false;
  //     } else {
  //       selectedItems.add(id); // Select item
  //       if (selectedItems.length == panierItems.length) {
  //         selectAll = true; // Select all if all items are selected
  //       }
  //     }
  //   });
  // }
  void _updateQuantity(Panier panier, bool increase) {
    setState(() {
      if (increase) {
        panier.qte++;
      } else if (panier.qte > 1) {
        panier.qte--;
      }
    });
  }

  // Method to delete panier item from the repository and list
  // Future<void> _removePanierItem(Panier panier) async {
  //   try {
  //     await _panierRepository.deletePanierItem(panier); // Call repository to remove item
  //     setState(() {
  //       panierItems.remove(panier); // Remove item from the local list
  //     });
  //   } catch (e) {
  //     print('Error removing item from panier: $e');
  //   }
  // }

  // Method to calculate the total price

  Future<void> _removePanierItem(Panier panier, AppState appState) async {
    try {
      final appState = context.read<AppState>();
      appState.removeFromPanier(panier);

      setState(() {
        panierItems.remove(panier);
      });

    } catch (e) {
      print('Error removing item from panier: $e');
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

  int _calculateTotalPrice() {
    int total = 0;
    for (var panier in panierItems) {
      total += panier.article.prixC * panier.qte;
    }
    return total;
  }

  // Show details of selected items
  void _showDetails() {
    double totalPrice = selectedItems.fold(0, (sum, id) {
      final panier = panierItems.firstWhere((p) => p.id == id);
      return sum + (panier.article.prixC * panier.qte);
    });

    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          padding: EdgeInsets.all(16.0), // Add padding for better spacing
          height: 400, // Increase the height to accommodate all items
          width: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              // Optionally, add a title for the modal
              const SizedBox(height: 10),
              const Text(
                'Détails du panier',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              // Displaying each article in the panier with its price
              Expanded(
                child: ListView.builder(
                  itemCount: panierItems.length, // Iterate over the panierItems
                  itemBuilder: (context, index) {
                    final article = panierItems[index];
                    final articlePrice = article.article.prixC; // Assuming the price is in 'price' field
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(article.article.titre), // Display article title
                        Text('${articlePrice.toStringAsFixed(0)} XOF'), // Display price
                      ],
                    );
                  },
                ),
              ),

              const SizedBox(height: 10),

              // Total price at the bottom
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total:'),
                  Text(
                    // '${totalPrice.toStringAsFixed(0)} XOF',
                    "${_calculateTotalPrice().toStringAsFixed(0)}",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Close button
              ElevatedButton(
                onPressed: () => Navigator.pop(context), // Close the modal
                child: const Text('Fermer'),
              ),
            ],
          ),
        );
      },
    );
  }

  // void _openPaymentModal(BuildContext context) {
  //   showModalBottomSheet(
  //     context: context,
  //     isScrollControlled: true, // This ensures the modal can resize
  //     builder: (BuildContext context) {
  //       return StatefulBuilder(
  //         builder: (context, setState) {
  //           return LayoutBuilder(
  //             builder: (context, constraints) {
  //               final availableHeight = constraints.maxHeight;
  //
  //
  //               // Calculate the modal height based on the keyboard visibility
  //               final modalHeight = _isKeyboardVisible
  //                   ? availableHeight - _keyboardHeight
  //                   : availableHeight;
  //
  //               return SingleChildScrollView(
  //                 child: Container(
  //                   padding: const EdgeInsets.all(16.0),
  //                   height: modalHeight, // Adjust the height to the calculated value
  //                   child: Column(
  //                     mainAxisSize: MainAxisSize.min, // Ensure it takes minimal space
  //                     children: [
  //                       Container(
  //                         margin: EdgeInsets.all(16),
  //                         child: Row(
  //                           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  //                           children: [
  //                             ElevatedButton(
  //                               onPressed: () {
  //                                 setState(() {
  //                                   selectedTab = 0; // Switch to Mobile Money tab
  //                                 });
  //                               },
  //                               style: ElevatedButton.styleFrom(
  //                                 backgroundColor: selectedTab == 0
  //                                     ? Color(0xff198754)
  //                                     : Colors.grey[300],
  //                               ),
  //                               child: Text(
  //                                 'Mobile Money',
  //                                 style: TextStyle(
  //                                   color: selectedTab == 0
  //                                       ? Colors.white
  //                                       : Colors.black,
  //                                 ),
  //                               ),
  //                             ),
  //                             ElevatedButton(
  //                               onPressed: () {
  //                                 setState(() {
  //                                   selectedTab = 1; // Switch to Wallet tab
  //                                 });
  //                               },
  //                               style: ElevatedButton.styleFrom(
  //                                 backgroundColor: selectedTab == 1
  //                                     ? Color(0xff198754)
  //                                     : Colors.grey[300],
  //                               ),
  //                               child: Text(
  //                                 'Wallet',
  //                                 style: TextStyle(
  //                                   color: selectedTab == 1
  //                                       ? Colors.white
  //                                       : Colors.black,
  //                                 ),
  //                               ),
  //                             ),
  //                           ],
  //                         ),
  //                       ),
  //                       // Conditionally display the form based on selectedTab
  //                       selectedTab == 0
  //                           ? _buildMobileMoneyForm()
  //                           : _buildWalletPayment(),
  //                     ],
  //                   ),
  //                 ),
  //               );
  //             },
  //           );
  //         },
  //       );
  //     },
  //   );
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

  void navigateToPayment(BuildContext context, List<Panier> panierItems) {
    if (panierItems.isEmpty) {
      // Show a toast message when panier is empty
      print('Panier is empty');
      showToast('Veiller ajouter des articles au panier avant de payer.');
    } else {
      // Proceed with the navigation to the PaymentPage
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
  }

  @override
  Widget build(BuildContext context) {
    double totalAmount = 0;
    final appState = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(
        actions: [
          const SizedBox(width: 5),
          IconButton(
              onPressed: () {},
              icon: Container(
                  height: 35,
                  width: 35,
                  decoration: BoxDecoration(
                      color: const Color(0xff198754).withOpacity(0.3),
                      borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.add))),
        ],
        title: Center(child: Text("PANIER", style: ArticlestextStyles.titre)),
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
      body: Column(
        children: [
          _isLoading
              ? Center(child: CircularProgressIndicator(color: Color(0xff5ca786),))
              : _hasError
              ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error, color: Colors.red, size: 40),
                SizedBox(height: 10),
                Text(
                  'Failed to load cart items.\nPlease check your network connection.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.red, fontSize: 16),
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _loadPanierItems, // Retry loading panier items
                  child: Text('Retry'),
                ),
              ],
            ),
          )
              : Expanded(
            child: panierItems.isEmpty
                ? Center(child: Text('Votre panier est vide'))
                : ListView.builder(
              itemCount: panierItems.length,
              itemBuilder: (context, index) {
                final panier = panierItems[index];
                totalAmount += panier.article.prixC * panier.qte;

                return Slidable(
                  key: Key(panier.article.id.toString()), // Unique key for each item
                  direction: Axis.horizontal, // Horizontal swipe
                  startActionPane: ActionPane(
                    motion: ScrollMotion(),
                    children: [
                      SlidableAction(
                        onPressed: (context) => _removePanierItem(panier, appState),
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        icon: Icons.delete,
                        label: 'Supprimer',
                      ),
                    ],
                  ),
                  child: Card(
                    margin: const EdgeInsets.all(8),
                    color: Color(0xffF2F2F7),
                    elevation: 0,
                    child: Row(
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Left side - Checkbox and article image
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: GestureDetector(
                            onTap: () {
                              // Navigate to the DetailsPage when the image is clicked
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => DetailsPage(
                                    article: panier.article,
                                    userEmail: widget.userEmail,
                                  ),
                                ),
                              );
                            },
                            child: Hero(
                              tag: "ArticleImage",
                              transitionOnUserGestures: true,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: Image.network(
                                  panier.article.images.i1,
                                  width: 90,
                                  height: 100,
                                  fit: BoxFit.fitWidth,
                                ),
                              ),
                            ),
                          ),
                        ),
                        // Middle side - article details
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.max,
                            crossAxisAlignment: CrossAxisAlignment.start, // Align text to the left
                            children: [
                              Text(
                                panier.article.titre,
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Row(
                                  children: [
                                    Text('${panier.article.genre} * ${panier.article.matieres} * ${panier.article.cat}')
                                  ],
                              ),
                              SizedBox(height: 6),
                              Row(
                                children: [
                                  // Container for "couleurs"
                                  Container(
                                    width: 35, // Set width to give the color a visible block
                                    height: 26, // Set height to match width
                                    decoration: BoxDecoration(
                                      color: fromCssColorString(panier.couleur!), // Use color transformation function
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                  SizedBox(width: 8), // Space between the two containers
                                  // Container for "taille"
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4), // Padding inside the container
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade300, // Ash color background
                                      borderRadius: BorderRadius.only(
                                        topLeft: Radius.circular(15), // Rounded top-left corner
                                        topRight: Radius.circular(15), // Rounded top-right corner
                                        bottomLeft: Radius.circular(15), // Rounded bottom-left corner
                                        bottomRight: Radius.circular(15), // Rounded bottom-right corner
                                      ),
                                    ),
                                    child: Text(
                                      '${panier.taille}',
                                      style: TextStyle(color: Colors.black), // Text color
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 6),
                              Row(
                                children: [
                                  Container(
                                    height: 35,
                                    width: 35,
                                    child: IconButton(
                                      color: Colors.black87,
                                      padding: EdgeInsets.zero,
                                      iconSize: 20,
                                      onPressed: () => _updateQuantity(panier, false), // Decrement quantity
                                      icon: Icon(Icons.remove),
                                    ),
                                  ),
                                  Text('${panier.qte}'), // Display current quantity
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
                                      onPressed: () => _updateQuantity(panier, true), // Increment quantity
                                      icon: Icon(Icons.add, color: Colors.white),
                                    ),
                                  ),
                                ],
                              ),
                              Text('${panier.article.prixC.toStringAsFixed(0)} XOF'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            height: 110,
            decoration: BoxDecoration(
              color: const Color(0xff588470),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(25),
                topRight: Radius.circular(25),
              ),
            ),
            child: Column(
              children: [
                GestureDetector(
                  onTap: _showDetails, // Handle tap to show details
                  child: Container(
                    width: 80, // Set the width of the line
                    child: Divider(
                      color: Color(0xffCCE3D8), // Line color
                      thickness: 5, // Line thickness
                    ),
                  ),
                ),
                SizedBox(height: 20),
                // const Spacer(),
                //   ],
                // ),
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(25),
                    child: SizedBox(
                      height: 48,
                      width: 260,
                      child: ElevatedButton(
                        onPressed: () {
                          // // _openPaymentModal(context);
                          // Navigator.push(
                          //     context,
                          // MaterialPageRoute(
                          //   builder: (context) => PaymentPage(
                          //     totalAmount: _calculateTotalPrice(),
                          //     panierItems: panierItems,
                          //   ),
                          // ),
                          // );
                          navigateToPayment(context, panierItems);
                        },
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 45),
                          child: Row(
                            children: [
                              Icon(Icons.credit_card_rounded,
                                  color: Colors.black),
                              SizedBox(width: 10),
                              Text(
                                "Paiement",
                                style: TextStyle(
                                    color: Colors.black, fontSize: 17),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Widget _buildMobileMoneyForm() {
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       // Country and Operator Selection
  //       Row(
  //         children: [
  //           Container(
  //             width: MediaQuery.of(context).size.width * 0.4, // Set the width to 40% of the screen width
  //             child: DropdownButtonFormField<String>(
  //               decoration: InputDecoration(
  //                 labelText: 'Pays',
  //                 border: OutlineInputBorder(),
  //               ),
  //               value: selectedCountry,
  //               items: countries.map((country) {
  //                 return DropdownMenuItem<String>(
  //                   value: country['code'],
  //                   child: Text('${country['flag']}'),
  //                 );
  //               }).toList(),
  //               onChanged: (value) {
  //                 setState(() {
  //                   selectedCountry = value;
  //                 });
  //               },
  //             ),
  //           ),
  //           SizedBox(width: 8),
  //           Container(
  //             width: MediaQuery.of(context).size.width * 0.45, // Set the width to 40% of the screen width
  //             child: DropdownButtonFormField<String>(
  //               decoration: InputDecoration(
  //                 labelText: 'Opérateur',
  //                 border: OutlineInputBorder(),
  //               ),
  //               value: selectedOperator,
  //               items: operators.map((operator) {
  //                 return DropdownMenuItem<String>(
  //                   value: operator['value'],
  //                   child: Text(operator['name']!),
  //                 );
  //               }).toList(),
  //               onChanged: (value) {
  //                 setState(() {
  //                   selectedOperator = value;
  //                 });
  //               },
  //             ),
  //           ),
  //         ],
  //       ),
  //       SizedBox(height: 16),
  //       // Phone Number Input
  //       TextField(
  //         decoration: InputDecoration(
  //           labelText: 'Numéro de téléphone',
  //           border: OutlineInputBorder(),
  //         ),
  //         keyboardType: TextInputType.phone,
  //         onChanged: (value) {
  //           setState(() {
  //             phoneNumber = value;
  //           });
  //         },
  //       ),
  //       SizedBox(height: 16),
  //       // Payment Button
  //       ElevatedButton(
  //         onPressed: () {
  //           if (_validateMobileMoneyForm()) {
  //             _handlePayment(context);
  //           }
  //         },
  //         style: ElevatedButton.styleFrom(
  //           backgroundColor: Color(0xff198754),
  //           minimumSize: Size(double.infinity, 50),
  //         ),
  //         child: Text('Payer ${_calculateTotalPrice()} XOF'),
  //       ),
  //     ],
  //   );
  // }
  //
  // Widget _buildWalletPayment() {
  //   return Center(
  //     child: Text(
  //       'Wallet Payment - Feature Coming Soon',
  //       style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
  //     ),
  //   );
  // }
  //
  // bool _validateMobileMoneyForm() {
  //   if (selectedCountry == null) {
  //     _showError('Please select a country.');
  //     return false;
  //   }
  //   if (selectedOperator == null) {
  //     _showError('Please select an operator.');
  //     return false;
  //   }
  //   if (phoneNumber.isEmpty) {
  //     _showError('Please enter your phone number.');
  //     return false;
  //   }
  //   return true;
  // }

  void _showError(String message) {
    // ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  // void _resetForm() {
  //   // Reset all the form variables to their initial state
  //   setState(() {
  //     selectedCountry = null;
  //     selectedOperator = null;
  //     phoneNumber = '';
  //     selectedItems.clear();
  //     selectAll = false;
  //   });
  // }
  //
  // void _handlePayment(BuildContext context) async {
  //   int totalPrice = _calculateTotalPrice();
  //   String countryCode = selectedCountry ?? '';
  //   String fullPhoneNumber = '$countryCode$phoneNumber';
  //   List<String> selectedArticleTitles = selectedItems.map((id) {
  //     final panier = panierItems.firstWhere((p) => p.id == id);
  //     return panier.article.titre;
  //   }).toList();
  //
  //   String motif = 'Payment de: ${selectedArticleTitles.join(', ')}';
  //   PaymentParams paymentParams = PaymentParams(
  //     phoneNumber: fullPhoneNumber,
  //     amount: totalPrice,
  //     shop: _shopKey,
  //     network: selectedOperator!,
  //     description: motif,
  //   );
  //
  //   print('Network: ${paymentParams.network}');
  //   print('Motif: ${paymentParams.description}');
  //
  //   try {
  //     // Call makeMobilePayment and get the response
  //     var paymentResponse = await _paymentRepository.makeMobilePayment(paymentParams);
  //
  //     if (paymentResponse['success']) {
  //       // Get the reference from the payment response
  //       var reference = paymentResponse['data']['reference'];
  //
  //       // Check payment status immediately
  //       var paymentStatusResponse = await _paymentRepository.checkPaymentStatus(reference) as Map<String, dynamic>;
  //
  //       // If the payment status is still PENDING, check again after 30 seconds
  //       if (paymentStatusResponse['status'] == 'PENDING') {
  //         // Show a dialog indicating the payment is being processed
  //         Future.delayed(Duration(milliseconds: 300), () {
  //           showDialog(
  //             context: context,
  //             builder: (context) => AlertDialog(
  //               title: Text('Paiement en cours'),
  //               content: Text('Votre paiement de ${totalPrice.toStringAsFixed(0)} XOF est en cours de traitement.'),
  //               actions: [
  //                 TextButton(
  //                   onPressed: () {
  //                     Navigator.pop(context); // Close the dialog
  //                   },
  //                   child: Text('OK'),
  //                 ),
  //               ],
  //             ),
  //           );
  //         });
  //
  //         // Wait for 30 seconds and then check the payment status again
  //         await Future.delayed(Duration(seconds: 30));
  //
  //         // Check payment status again after the delay
  //         paymentStatusResponse = await _paymentRepository.checkPaymentStatus(reference) as Map<String, dynamic>;
  //
  //         // If the payment is successful after 30 seconds
  //         if (paymentStatusResponse['status'] == 'SUCCESS') {
  //           // Show success message
  //           Future.delayed(Duration(milliseconds: 300), () {
  //             showDialog(
  //               context: context,
  //               builder: (context) => AlertDialog(
  //                 title: Text('Paiement validé'),
  //                 content: Text('Votre paiement de ${totalPrice.toStringAsFixed(0)} XOF a été validé avec succès.'),
  //                 actions: [
  //                   TextButton(
  //                     onPressed: () {
  //                       Navigator.pop(context);
  //                       Navigator.pop(context); // Go back to the previous page
  //                       _resetForm();  // Reset all variables when modal is closed
  //                     },
  //                     child: Text('OK'),
  //                   ),
  //                 ],
  //               ),
  //             );
  //           });
  //         } else {
  //           // If payment status is still not successful, show error
  //           _showError('Le paiement a échoué ou est toujours en attente.');
  //         }
  //       } else if (paymentStatusResponse['status'] == 'SUCCESS') {
  //         // If the payment was successful right away, show success message
  //         Future.delayed(Duration(milliseconds: 300), () {
  //           showDialog(
  //             context: context,
  //             builder: (context) => AlertDialog(
  //               title: Text('Paiement réussi'),
  //               content: Text('Votre paiement de ${totalPrice.toStringAsFixed(0)} XOF a été effectué avec succès.'),
  //               actions: [
  //                 TextButton(
  //                   onPressed: () {
  //                     Navigator.pop(context);
  //                     Navigator.pop(context); // Go back to the previous page
  //                     _resetForm();  // Reset all variables when modal is closed
  //                   },
  //                   child: Text('OK'),
  //                 ),
  //               ],
  //             ),
  //           );
  //         });
  //       } else {
  //         // Handle other payment statuses or errors
  //         _showError('Erreur lors du traitement du paiement.');
  //       }
  //     } else {
  //       // Payment initiation failed
  //       _showError('Erreur lors du traitement du paiement.');
  //     }
  //   } catch (e) {
  //     // Check for insufficient balance error and show appropriate message
  //     if (e.toString().contains('Solde insuffisant')) {
  //       // Show alert dialog with insufficient balance error
  //       Future.delayed(Duration(milliseconds: 300), () {
  //         showDialog(
  //           context: context,
  //           builder: (context) => AlertDialog(
  //             title: Text('Erreur de paiement'),
  //             content: Text('Solde insuffisant. Veuillez vérifier votre solde et réessayer.'),
  //             actions: [
  //               TextButton(
  //                 onPressed: () {
  //                   Navigator.pop(context); // Close the dialog
  //                   _resetForm();  // Reset all variables when modal is closed
  //                 },
  //                 child: Text('OK'),
  //               ),
  //             ],
  //           ),
  //         );
  //       });
  //     } else {
  //       // Handle other errors
  //       _showError('Une erreur est survenue lors du traitement du paiement.');
  //     }
  //   }
  // }

}