// import 'package:flutter/material.dart';
// import 'package:http/http.dart';
// import 'dart:async';
//
// import '../../state/app_state.dart';
// import '../models/transaction.dart';
// import '../repositories/mailer_repository.dart';
// import '../repositories/panier_repository.dart';
// import '../repositories/payment_repository.dart';
// import '../repositories/transaction_repository.dart'; // For Future.delayed
//
// class PaymentUtils {
//   final PaymentRepository _paymentRepository;
//   final TransactionRepository _transactionRepository;
//   final PanierRepository _panierRepository;
//   final EmailRepository _emailRepository;
//   final BuildContext context;
//
//   PaymentUtils({
//     required PaymentRepository paymentRepository,
//     required TransactionRepository transactionRepository,
//     required PanierRepository panierRepository,
//     required EmailRepository emailRepository,
//     required this.context,
//   })  : _paymentRepository = paymentRepository,
//         _transactionRepository = transactionRepository,
//         _panierRepository = panierRepository,
//         _emailRepository = emailRepository;
//
//   Future<void> checkPaymentStatusAndUpdateTransaction(
//       String reference,
//       Transaction transaction,
//       String email,
//       int totalPrice,
//       List<PanierItem> panierItems,
//       ) async {
//     try {
//       // Polling loop while the payment is pending
//       while (transaction.paiement.status == 'PENDING') {
//         await Future.delayed(Duration(seconds: 10)); // Delay before checking again
//
//         // Check the payment status
//         var paymentStatusResponse = await _paymentRepository.checkPaymentStatus(reference);
//
//         // Handle payment failure scenarios
//         if (paymentStatusResponse.status == 'FAILED') {
//           await _handlePaymentFailure(paymentStatusResponse, transaction, email);
//           break;
//         }
//
//         // Handle payment success scenarios
//         if (paymentStatusResponse.status == 'SUCCESSFUL') {
//           await _handlePaymentSuccess(paymentStatusResponse, transaction, email, totalPrice, panierItems);
//           break;
//         }
//       }
//     } catch (e) {
//       print('Error while checking payment status: $e');
//       _showErrorP('Erreur lors du suivi de l\'état du paiement.');
//     }
//   }
//
//   Future<void> _handlePaymentFailure(
//       PaymentStatusResponse paymentStatusResponse, Transaction transaction, String email) async {
//     // Handle specific failure reasons
//     if (paymentStatusResponse.reason == 'LOW_BALANCE_OR_PAYEE_LIMIT_REACHED_OR_NOT_ALLOWED') {
//       print(paymentStatusResponse.reason);
//       transaction = transaction.copyWith(
//         paiement: Paiement(
//           status: paymentStatusResponse.status!.toString(),
//           reason: paymentStatusResponse.reason,
//           message: paymentStatusResponse.responseMsg,
//         ),
//       );
//
//       await _transactionRepository.updateTransaction(transaction, transaction.id);
//       _showInsufficientBalanceDialog(context);
//       Navigator.pop(context);
//     } else if (paymentStatusResponse.reason == 'COULD_NOT_PERFORM_TRANSACTION') {
//       print(paymentStatusResponse.reason);
//       transaction = transaction.copyWith(
//         paiement: Paiement(
//           status: paymentStatusResponse.status!.toString(),
//           reason: paymentStatusResponse.reason,
//           message: paymentStatusResponse.responseMsg,
//         ),
//       );
//
//       await _transactionRepository.updateTransaction(transaction, transaction.id);
//       _showAbotedPaymentWarning(context);
//       Navigator.pop(context);
//     } else {
//       _showErrorP('Erreur de paiement: ${paymentStatusResponse.responseMsg}');
//     }
//   }
//
//   Future<void> _handlePaymentSuccess(PaymentStatusResponse paymentStatusResponse, Transaction transaction,
//       String email, int totalPrice, List<PanierItem> panierItems) async {
//     // Handle the successful payment status
//     print(paymentStatusResponse.status);
//     print(paymentStatusResponse.responseMsg);
//
//     transaction = transaction.copyWith(
//       paiement: Paiement(
//         reference: paymentStatusResponse.reference ?? paymentStatusResponse.externalId,
//         status: paymentStatusResponse.status!.toString(),
//         reason: paymentStatusResponse.reason,
//         message: paymentStatusResponse.responseMsg,
//       ),
//     );
//
//     await _transactionRepository.updateTransaction(transaction, transaction.id);
//     print('Transaction updated successfully!');
//
//     // Once the payment is successful, update the panier items
//     var reference = paymentStatusResponse.reference ?? paymentStatusResponse.externalId;
//     for (var panierItem in panierItems) {
//       panierItem = panierItem.copyWith(referancePaiementClient: reference);
//       print(panierItem.referancePaiementClient);
//       await _panierRepository.updaterPanierItem(panierItem, reference!);
//     }
//
//     // Send confirmation email to the user
//     await _emailRepository.sendEmail(EmailMessage(
//       to: email,
//       subject: 'Confirmation de paiement',
//       text: 'Votre paiement de ${totalPrice.toStringAsFixed(0)} XOF a été effectué avec succès.',
//       html: '<h1>Confirmation de paiement</h1><p>Votre paiement de ${totalPrice.toStringAsFixed(0)} XOF a été effectué avec succès.</p>',
//     ));
//
//     // Notify admin about the new transaction
//     var admins = await _userRepository.getUsers();
//     var adminEmails = admins.where((user) => user.type == 'admin').map((user) => user.email).toList();
//     await _emailRepository.sendEmail(EmailMessage(
//       to: adminEmails.join(', '),
//       subject: 'Nouvelle vente effectuée',
//       text: 'Un nouveau paiement de ${totalPrice.toStringAsFixed(0)} XOF a été effectué.',
//       html: '<h1>Nouveau paiement effectué</h1><p>Un nouveau paiement de ${totalPrice.toStringAsFixed(0)} XOF a été effectué.</p>',
//     ));
//
//     _showPaymentSuccessDialog(context, totalPrice);
//
//     // Reload the panier
//     final appState = context.read<AppState>();
//     await appState.reloadPanier(email);
//
//     Navigator.pop(context);
//   }
//
//   void _showErrorP(String message) {
//     // Show error dialog with the given message
//     showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: Text('Erreur'),
//           content: Text(message),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: Text('OK'),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   void _showPaymentSuccessDialog(BuildContext context, int totalPrice) {
//     // Show success dialog
//     showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: Text('Paiement réussi'),
//           content: Text('Votre paiement de ${totalPrice.toStringAsFixed(0)} XOF a été effectué avec succès.'),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: Text('OK'),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   void _showInsufficientBalanceDialog(BuildContext context) {
//     // Show insufficient balance error dialog
//     showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: Text('Solde insuffisant'),
//           content: Text('Votre solde est insuffisant pour effectuer cette transaction.'),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: Text('OK'),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   void _showAbotedPaymentWarning(BuildContext context) {
//     // Show aborted payment warning
//     showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: Text('Transaction abandonnée'),
//           content: Text('La transaction a été abandonnée. Veuillez réessayer plus tard.'),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: Text('OK'),
//             ),
//           ],
//         );
//       },
//     );
//   }
// }
//
// // PaymentUtils paymentUtils = PaymentUtils(
// //   paymentRepository: _paymentRepository,
// //   transactionRepository: _transactionRepository,
// //   panierRepository: _panierRepository,
// //   emailRepository: _emailRepository,
// //   context: context,
// // );
// //
// // await paymentUtils.checkPaymentStatusAndUpdateTransaction(
// // reference,
// // transaction,
// // email,
// // totalPrice,
// // panierItems,
// // );
