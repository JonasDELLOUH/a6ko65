import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../core/constants.dart';
import '../../data/models/mailer.dart';
import '../../data/models/panier.dart';
import '../../data/models/payment_params.dart';
import '../../data/models/transaction.dart';
import '../../data/repositories/mailer_repository.dart';
import '../../data/repositories/panier_repository.dart';
import '../../data/repositories/payment_repository.dart';
import '../../data/repositories/transaction_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../state/app_state.dart';
import '../utils/articlestext_styles.dart';

class PaymentPage extends StatefulWidget {
  final int totalAmount;
  final List<Panier> panierItems;

  PaymentPage({required this.totalAmount, required this.panierItems});

  @override
  _PaymentPageState createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  int selectedTab = 0; // 0 for Mobile Money, 1 for Wallet

  final String _shopKey = Constants.shopKey;
  final PanierRepository _panierRepository = PanierRepository();
  final PaymentRepository _paymentRepository = PaymentRepository();
  final TransactionRepository _transaction = TransactionRepository();
  final EmailRepository _emailRepository = EmailRepository();
  final UserRepository _userRepository = UserRepository();
  // Form fields

  final _formKey = GlobalKey<FormState>(); // Form key to validate the form
  final TextEditingController _phoneController = TextEditingController();
  String? selectedCountry;
  String? selectedOperator;
  String phoneNumber = '';
  bool _isLoading = false;

  // Mobile Money countries and operators
  final List<Map<String, String>> countries = [
    {'code': '229', 'flag': '🇧🇯 (+229)', 'name': 'Benin'},
    // {'code': '228', 'flag': '🇹🇬 (+228)', 'name': 'Togo'},
    // {'code': '225', 'flag': '🇨🇮 (+225)', 'name': 'Ivory Coast'},
    // {'code': '237', 'flag': '🇨🇲 (+237)', 'name': 'Cameroon'},
    // {'code': '242', 'flag': '🇨🇬 (+242)', 'name': 'Congo'},
  ];

  final List<Map<String, String>> operators = [
    // {'name': 'Orange Money BF', 'value': 'ORANGE_BF'},
    {'name': 'MTN Money', 'value': 'MTN_BENIN'},
    {'name': 'Moov Money', 'value': 'MOOV_BENIN'},
  ];

  int _calculateTotalPrice() {
    int total = 0;
    for (var panier in widget.panierItems) {
      total += panier.article.prixC * panier.qte;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus(); // Dismiss keyboard when tapped outside
      },
      child: Scaffold(
        appBar: AppBar(
          actions: [
            const SizedBox(width: 5),
            IconButton(
                onPressed: () {},
                icon: Container(
                    height: 35,
                    width: 35,
                    )),
          ],
          title: Center(child: Text('PAIEMENT', style: ArticlestextStyles.titre)),
          leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: Container(
                  height: 35,
                  width: 35,
                  decoration: BoxDecoration(
                      color: const Color(0xff198754).withOpacity(0.3),
                      borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.arrow_back_ios_new_rounded, size: 18))),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              // Toggle Buttons for Mobile Money and Wallet
              Container(
                margin: EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: () => setState(() => selectedTab = 0),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: selectedTab == 0 ? Color(0xff198754).withOpacity(0.3) : Colors.grey[300],
                      ),
                      child: Text(
                        'Mobile Money',
                        style: TextStyle(
                          color: selectedTab == 0 ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => setState(() => selectedTab = 1),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: selectedTab == 1 ? Color(0xff198754).withOpacity(0.3) : Colors.grey[300],
                      ),
                      child: Text(
                        'Wallet',
                        style: TextStyle(
                          color: selectedTab == 1 ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Display the selected tab content
              selectedTab == 0 ? _buildMobileMoneyForm() : _buildWalletPayment(),
            ],
          ),
        ),
      ),
    );
  }

  // Widget _buildMobileMoneyForm() {
  //   return Padding(
  //     padding: const EdgeInsets.all(10.0),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         // Country and Operator Selection
  //         Row(
  //           children: [
  //             Expanded(
  //               flex: 2, // Flex 1 for the first dropdown (Pays)
  //               child: DropdownButtonFormField<String>(
  //                 decoration: InputDecoration(
  //                   labelText: 'Pays',
  //                   labelStyle: TextStyle(
  //                     color: Colors.black,
  //                   ),
  //                   border: OutlineInputBorder(
  //                     borderSide: BorderSide(color: Color(0xff198754), width: 1), // Border color to project color
  //                   ),
  //                   focusedBorder: OutlineInputBorder(
  //                     borderSide: BorderSide(color: Color(0xff198754), width: 2), // Focused border color to project color
  //                   ),
  //                 ),
  //                 value: selectedCountry,
  //                 items: countries.map((country) {
  //                   return DropdownMenuItem<String>(
  //                     value: country['code'],
  //                     child: Text('${country['flag']}'),
  //                   );
  //                 }).toList(),
  //                 onChanged: (value) {
  //                   setState(() {
  //                     selectedCountry = value;
  //                   });
  //                 },
  //               ),
  //             ),
  //             SizedBox(width: 8),
  //             Expanded(
  //               flex: 3, // Flex 2 for the second dropdown (Opérateur)
  //               child: DropdownButtonFormField<String>(
  //                 decoration: InputDecoration(
  //                   labelText: 'Opérateur',
  //                   labelStyle: TextStyle(
  //                     color: Colors.black,
  //                   ),
  //                   border: OutlineInputBorder(
  //                     borderSide: BorderSide(color: Color(0xff198754), width: 1), // Border color to project color
  //                   ),
  //                   focusedBorder: OutlineInputBorder(
  //                     borderSide: BorderSide(color: Color(0xff198754), width: 2), // Focused border color to project color
  //                   ),
  //                 ),
  //                 value: selectedOperator,
  //                 items: operators.map((operator) {
  //                   return DropdownMenuItem<String>(
  //                     value: operator['value'],
  //                     child: Text(operator['name']!),
  //                   );
  //                 }).toList(),
  //                 onChanged: (value) {
  //                   setState(() {
  //                     selectedOperator = value;
  //                   });
  //                 },
  //               ),
  //             ),
  //           ],
  //         ),
  //         SizedBox(height: 16),
  //         // Phone Number Input
  //         TextField(
  //           decoration: InputDecoration(
  //             labelText: 'Numéro de téléphone',
  //             labelStyle: TextStyle(
  //               color: Colors.black,
  //             ),
  //             border: OutlineInputBorder(
  //               borderSide: BorderSide(color: Color(0xff198754), width: 1), // Border color to project color
  //             ),
  //             focusedBorder: OutlineInputBorder(
  //               borderSide: BorderSide(color: Color(0xff198754), width: 2), // Focused border color to project color
  //             ),
  //           ),
  //           keyboardType: TextInputType.phone,
  //           onChanged: (value) {
  //             setState(() {
  //               phoneNumber = value;
  //             });
  //           },
  //         ),
  //         SizedBox(height: 16),
  //         // Payment Button
  //         ElevatedButton(
  //           onPressed: () {
  //             if (_validateMobileMoneyForm()) {
  //               setState(() {
  //                 _isLoading = true; // Set loading state to true when payment starts
  //               });
  //               _handlePayment(context).then((_) {
  //                 setState(() {
  //                   _isLoading = false; // Set loading state to false when payment is done
  //                 });
  //               });
  //             }
  //           },
  //           style: ElevatedButton.styleFrom(
  //             backgroundColor: Color(0xff198754).withOpacity(0.3),
  //             minimumSize: Size(double.infinity, 50),
  //           ),
  //           child: _isLoading
  //               ? CircularProgressIndicator(
  //             valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
  //           ) // Show loading indicator when isLoading is true
  //               : Text('Payer ${widget.totalAmount.toStringAsFixed(0)} XOF'),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildMobileMoneyForm() {
    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Form(
        key: _formKey, // Form key to validate inputs
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Country and Operator Selection
            Row(
              children: [
                Expanded(
                  flex: 2, // Flex 1 for the first dropdown (Pays)
                  child: DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'Pays',
                      labelStyle: TextStyle(
                        color: Colors.black,
                      ),
                      border: OutlineInputBorder(
                        borderSide: BorderSide(color: Color(0xff198754), width: 1),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Color(0xff198754), width: 2),
                      ),
                    ),
                    value: selectedCountry,
                    items: countries.map((country) {
                      return DropdownMenuItem<String>(
                        value: country['code'],
                        child: Text('${country['flag']}'),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedCountry = value;
                      });
                    },
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  flex: 3, // Flex 2 for the second dropdown (Opérateur)
                  child: DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'Opérateur',
                      labelStyle: TextStyle(
                        color: Colors.black,
                      ),
                      border: OutlineInputBorder(
                        borderSide: BorderSide(color: Color(0xff198754), width: 1),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Color(0xff198754), width: 2),
                      ),
                    ),
                    value: selectedOperator,
                    items: operators.map((operator) {
                      return DropdownMenuItem<String>(
                        value: operator['value'],
                        child: Text(operator['name']!),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedOperator = value;
                      });
                    },
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            // Phone Number Input
            TextFormField(
              controller: _phoneController,
              decoration: InputDecoration(
                labelText: 'Numéro de téléphone',
                labelStyle: TextStyle(
                  color: Colors.black,
                ),
                border: OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xff198754), width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xff198754), width: 2),
                ),
              ),
              keyboardType: TextInputType.phone,
              validator: (value) {
                // Validate the phone number starts with "01" and is 10 digits long
                if (value == null || value.isEmpty) {
                  return 'Veuillez entrer un numéro de téléphone.';
                }
                if (value.length != 10) {
                  return 'Le numéro doit comporter 10 chiffres.';
                }
                if (!value.startsWith('01')) {
                  return 'Le numéro doit commencer par "01".';
                }
                return null;
              },
            ),
            SizedBox(height: 16),
            // Payment Button
            ElevatedButton(
              onPressed: () {
                if (_formKey.currentState?.validate() ?? false) {
                  // If the form is valid, proceed with payment
                  setState(() {
                    _isLoading = true; // Set loading state to true when payment starts
                  });
                  _handlePayment(context).then((_) {
                    setState(() {
                      _isLoading = false; // Set loading state to false when payment is done
                    });
                  });
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xff198754).withOpacity(0.3),
                minimumSize: Size(double.infinity, 50),
              ),
              child: _isLoading
                  ? CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              )
                  : Text('Payer ${widget.totalAmount.toStringAsFixed(0)} XOF', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildWalletPayment() {
    return Center(
      child: Text(
        'Paiement par portefeuille non disponible',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  bool _validateMobileMoneyForm() {
    if (selectedCountry == null) {
      _showError('Veuillez sélectionner un pays.');
      return false;
    }
    if (selectedOperator == null) {
      _showError('Veuillez sélectionner un opérateur. ');
      return false;
    }
    if (phoneNumber.isEmpty) {
      _showError('Veuillez entrer un numéro de téléphone.');
      return false;
    }
    return true;
  }

  void _showError(String message) {
    Fluttertoast.showToast(
      msg: "$message",
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
    );
    // ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _resetForm() {
    // Reset form fields
    setState(() {
      selectedCountry = null;
      selectedOperator = null;
      phoneNumber = '';
    });
  }

  Future<void> _handlePayment(BuildContext context) async {
    int totalPrice = _calculateTotalPrice();
    String countryCode = selectedCountry ?? '';
    String phoneNumber = _phoneController.text;
    String fullPhoneNumber = '+$countryCode$phoneNumber';
    var selectedArticleTitles = widget.panierItems.map((item) => item.article.titre).toList();

    String motif = 'Payment de: ${selectedArticleTitles.join(', ')}';
    PaymentParams paymentParams = PaymentParams(
      phoneNumber: fullPhoneNumber,
      amount: totalPrice,
      // amount: 1,
      shop: _shopKey,
      network: selectedOperator!,
      description: motif,
    );

    print('Téléphone: ${paymentParams.phoneNumber}');
    print('Network: ${paymentParams.network}');
    print('Motif: ${paymentParams.description}');

    try {
      var paymentResponse = await _paymentRepository.makeMobilePayment(paymentParams);

      print('paymentResponse after payment init: $paymentResponse');

      print('paymentResponse data: ${paymentResponse['data']}');

      print('paymentResponse status: ${paymentResponse['data']['status']}');
      print('paymentResponse message: ${paymentResponse['data']['message']}');
      print('paymentResponse reference: ${paymentResponse['data']['reference']}');

      var status = paymentResponse['data']['status'];
      var message = paymentResponse['data']['message'];
      var reference = paymentResponse['data']['reference'];

      if (widget.panierItems.any((panier) => panier.id == null)) {
        print('Erreur : Un ou plusieurs paniers n’ont pas d’ID.');
        for (var panier in widget.panierItems) {
          print('Panier ID: ${panier.id}, Article: ${panier.article}');
        }
        _showErrorP('Un article du panier est invalide (ID manquant).');
        return;
      }

      print('panierItems: ${widget.panierItems}');
      print('panierItems.first: ${widget.panierItems.isNotEmpty ? widget.panierItems.first : 'empty'}');
      print('panier ids: ${widget.panierItems.map((e) => e.id)}');
      print('payment status: $status, message: $message, reference: $reference');
      var transaction = Transaction(
        id: '',
        email: widget.panierItems.first.email,
        dte: DateTime.now().toIso8601String(),
        tracking: Tracking(
          confirmationCrealteur: "false",
          commandeTermine: "false",
          enroute: "false",
          livrer: "false",
        ),
        idPaniers: widget.panierItems.map((panier) => panier.id!).toList(),
        paiement: Paiement(status: status , message: message, reference: reference, reason: ""),
        panier: widget.panierItems.map((panier) => panier.article).toList(),
      );
      print('transaction before create in handle payment: $transaction');
      Transaction createdTransaction;
        createdTransaction = await _transaction.createTransaction(transaction);
        print("Transaction created email: ${createdTransaction.email}");
        print("Transaction created id: ${createdTransaction.id}");
        print('createdTransaction after create in handle payment: $createdTransaction');



      await Future.delayed(Duration(seconds: 20));
      if (paymentResponse['success']) {
        _showPendingPaymentWarning(context);

        var reference = paymentResponse['data']['reference'];
        print(reference);

        // Create a new Paiement instance and update it
        Paiement updatedPaiement = Paiement.fromJson(paymentResponse['data']);
        transaction = createdTransaction.copyWith(paiement: updatedPaiement);

        while (transaction.paiement.status == 'PENDING') {
          await Future.delayed(Duration(seconds: 10));
          var paymentStatusResponse = await _paymentRepository.checkPaymentStatus(reference);

          if (paymentStatusResponse.status == 'FAILED') {
            if (paymentStatusResponse.reason == 'LOW_BALANCE_OR_PAYEE_LIMIT_REACHED_OR_NOT_ALLOWED') {
              print(paymentStatusResponse.reason);

              transaction = transaction.copyWith(
                paiement: Paiement(
                  status: paymentStatusResponse.status!.toString(),
                  reason: paymentStatusResponse.reason,
                  message: paymentStatusResponse.responseMsg,
                ),
              );

              await _transaction.updateTransaction(transaction, createdTransaction.id!);
              _showInsufficientBalanceDialog(context);
              Navigator.pop(context);
            } else if (paymentStatusResponse.reason == 'COULD_NOT_PERFORM_TRANSACTION') {
              print(paymentStatusResponse.reason);

              transaction = transaction.copyWith(
                paiement: Paiement(
                  status: paymentStatusResponse.status!.toString(),
                  reason: paymentStatusResponse.reason,
                  message: paymentStatusResponse.responseMsg,
                ),
              );

              await _transaction.updateTransaction(transaction, createdTransaction.id!);
              _showAbotedPaymentWarning(context);
              Navigator.pop(context);
            } else {
              _showErrorP('Erreur de paiement: ${paymentStatusResponse.responseMsg}');
            }
          }

          if (paymentStatusResponse.status == 'SUCCESSFUL') {
            print(paymentStatusResponse.status);
            print(paymentStatusResponse.responseMsg);
            print(paymentStatusResponse.reference);
            print(paymentStatusResponse.externalId);
            print(paymentStatusResponse.reason);

            var transactionUp = transaction.copyWith(
              paiement: Paiement(
                reference: paymentStatusResponse.reference ?? paymentStatusResponse.externalId,
                status: paymentStatusResponse.status!.toString(),
                reason: paymentStatusResponse.reason,
                message: paymentStatusResponse.responseMsg,
              ),
            );

            print(transaction.paiement.reference);
            print(createdTransaction.id);
            await _transaction.updateTransaction(transactionUp, createdTransaction.id!);
            print('Transaction updated successfully!');

            var reference = paymentStatusResponse.reference ?? paymentStatusResponse.externalId;
            for (var panierItem in widget.panierItems) {
              panierItem = panierItem.copyWith(referancePaiementClient: reference);
              print(panierItem.referancePaiementClient);
              print(panierItem.toString());
              print("update panier item ${panierItem.id}");
              await _panierRepository.updaterPanierItem(panierItem, reference!);
            }

            await _emailRepository.sendEmail(EmailMessage(
              to: widget.panierItems.first.email,
              subject: 'Confirmation de paiement',
              text: 'Votre paiement de ${totalPrice.toStringAsFixed(0)} XOF a été effectué avec succès.',
              html: '<h1>Confirmation de paiement</h1><p>Votre paiement de ${totalPrice.toStringAsFixed(0)} XOF a été effectué avec succès.</p>',
            ));

            // Send email to any user with type 'admin'
            var admins = await _userRepository.getUsers();
            var adminEmails = admins.where((user) => user.type == 'admin').map((user) => user.email).toList();
            await _emailRepository.sendEmail(EmailMessage(
              to: adminEmails.join(', '),
              subject: 'Nouvelle vente effectuée',
              text: 'Un nouveau paiement de ${totalPrice.toStringAsFixed(0)} XOF a été effectué.',
              html: '<h1>Nouveau paiement effectué</h1><p>Un nouveau paiement de ${totalPrice.toStringAsFixed(0)} XOF a été effectué.</p>',
            ));

            _showPaymentSuccessDialog(context, totalPrice);
            final appState = context.read<AppState>();
            await appState.reloadPanier(widget.panierItems.first.email);

            Navigator.pop(context);
            Navigator.pop(context);
            break;
          }
        }
      } else {
        print(paymentResponse);
        _showErrorP('Erreur lors du traitement du paiement.');
      }
    } catch (e) {
      // Catch any error that occurs during payment processing
      print('Error during payment processing: $e');
      _showErrorP('Une erreur est survenue lors du traitement du paiement.');
    }
  }


  void _showPendingPaymentWarning(BuildContext context) {
    print('pending');
    Fluttertoast.showToast(
      msg: "Traitement en cours, veuillez vérifier votre téléphone pour validation.",
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
    );
    // Future.delayed(Duration(milliseconds: 300), () {
    //   showDialog(
    //     context: context,
    //     builder: (context) => AlertDialog(
    //       title: Text('Paiement en attente'),
    //       content: Text('Traitement en cours, veuillez vérifier votre téléphone pour validation.'),
    //       actions: [
    //         TextButton(
    //           onPressed: () {
    //             Navigator.pop(context);
    //             _resetForm();
    //           },
    //           child: Text('OK'),
    //         ),
    //       ],
    //     ),
    //   );
    // });
  }

  void _showAbotedPaymentWarning(BuildContext context) {
    Future.delayed(Duration(milliseconds: 300), () {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Erreur de paiement'),
          content: Text('Paiement interronpu'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
                _resetForm();
              },
              child: Text('OK'),
            ),
          ],
        ),
      );
    });
  }

  void _showPaymentSuccessDialog(BuildContext context, int totalPrice) {
    Future.delayed(Duration(milliseconds: 300), () {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Paiement réussi'),
          content: Text('Votre paiement de ${totalPrice.toStringAsFixed(0)} XOF a été effectué avec succès.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _resetForm();
              },
              child: Text('OK'),
            ),
          ],
        ),
      );
    });
  }

  void _showInsufficientBalanceDialog(BuildContext context) {
    Future.delayed(Duration(milliseconds: 300), () {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Erreur de paiement'),
          content: Text('Solde insuffisant. Veuillez vérifier votre solde et réessayer.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _resetForm();
              },
              child: Text('OK'),
            ),
          ],
        ),
      );
    });
  }

  void _showErrorP(String message) {
    // Show generic error message if anything goes wrong
    Future.delayed(Duration(milliseconds: 300), () {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Erreur'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _resetForm();
              },
              child: Text('OK'),
            ),
          ],
        ),
      );
    });
  }

}
