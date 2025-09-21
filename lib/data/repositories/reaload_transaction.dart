import 'package:a6ko/data/models/panier.dart';
import 'package:a6ko/data/repositories/panier_repository.dart';
import 'package:a6ko/data/repositories/payment_repository.dart';
import 'package:a6ko/data/repositories/transaction_repository.dart';
import 'package:a6ko/data/repositories/user_repository.dart';

import '../models/mailer.dart';
import '../models/transaction.dart';
import 'mailer_repository.dart';

final PanierRepository _panierRepository = PanierRepository();
final PaymentRepository _paymentRepository = PaymentRepository();
final TransactionRepository _transaction = TransactionRepository();
final EmailRepository _emailRepository = EmailRepository();
final UserRepository _userRepository = UserRepository();
late int totalPrice = 0;


int _calculateTotalPrice(List<Panier> panier) {
  int total = 0;
  for (var panierItem in panier) {
    total += panierItem.article.prixC * panierItem.qte;
  }
  return total;
}


Future<void> reloadPendingTransactions(String email) async {
  try {
    // Fetch all pending transactions for the user with the provided email
    List<Transaction> pendingTransactions = await _transaction.getTransactionPending(email);


    if (pendingTransactions.isEmpty) {
      List<Transaction> allTransactions = await _transaction.fetchTransaction(filtre: {
        'Email': email,
      });

      // print('All Transactions: $allTransactions');
      //
      // for (var transaction in allTransactions) {
      //   print('Transaction ID: ${transaction.id}, Status: ${transaction.paiement.status}');
      // }
    } else {
      print('Pending Transactions refresh start');

      for (var transaction in pendingTransactions) {
        var transactionId = transaction.id;
        print('Transaction ID: ${transactionId}, Status: ${transaction.paiement.status}');

        var reference = transaction.paiement.reference;

        // Monitor the status of the transaction while it is pending
        while (transaction.paiement.status == 'PENDING') {
          await Future.delayed(Duration(seconds: 10)); // Delay before checking again

          // Call the payment status API to check the status of the transaction
          var paymentStatusResponse = await _paymentRepository.checkPaymentStatus(reference!);

          if (paymentStatusResponse.status == 'FAILED') {
            // Handle the failed payment status
            if (paymentStatusResponse.reason == 'LOW_BALANCE_OR_PAYEE_LIMIT_REACHED_OR_NOT_ALLOWED') {
              print(paymentStatusResponse.reason);
              transaction = transaction.copyWith(
                paiement: Paiement(
                  status: paymentStatusResponse.status!.toString(),
                  reason: paymentStatusResponse.reason,
                  message: paymentStatusResponse.responseMsg,
                ),
              );

              await _transaction.updateTransaction(transaction, transaction.id!);
            } else if (paymentStatusResponse.reason == 'COULD_NOT_PERFORM_TRANSACTION') {
              print(paymentStatusResponse.reason);
              transaction = transaction.copyWith(
                paiement: Paiement(
                  status: paymentStatusResponse.status!.toString(),
                  reason: paymentStatusResponse.reason,
                  message: paymentStatusResponse.responseMsg,
                ),
              );

              await _transaction.updateTransaction(transaction, transaction.id!);

            } else if (paymentStatusResponse.responseMsg == "FAILED") {
              print("responseMsg: ${paymentStatusResponse.responseMsg}");
              var transactionUp = transaction.copyWith(
                paiement: Paiement(
                  status: paymentStatusResponse.status!.toString(),
                  reason: paymentStatusResponse.reason,
                  message: paymentStatusResponse.responseMsg,
                ),
              );

              print('Transaction ID: ${transaction.id}, Status: ${transaction.paiement.status}');

              await _transaction.updateTransaction(transactionUp, transaction.id!);
            }
            else {
              // _showErrorP('Erreur de paiement: ${paymentStatusResponse.responseMsg}');
            }
          }

          if (paymentStatusResponse.status == 'SUCCESSFUL') {
            // Handle successful payment status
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

            if (transactionId != null) {
              print('Transaction ID: ${transaction.id}');
              await _transaction.updateTransaction(transactionUp, transactionId);
            } else {
              print("Transaction ID is null.");
              // Handle this case appropriately
            }
            print('Transaction updated successfully!');

            var reference = paymentStatusResponse.reference ?? paymentStatusResponse.externalId;

            for (var panierItemId in transaction.idPaniers) {
              // Fetch all panier items for the user
              var panierList = await _panierRepository.getPanierItems(email);
              print('Panier List: $panierList');

              totalPrice = _calculateTotalPrice(panierList);

              // Find the panierItem that matches the current id in the transaction's idPaniers list
              Panier? panierItem;
              print('panierItemId: $panierList.first.id');
              for (var panier in panierList) {
                print('panier.id: ${panier.id}');

                if (panierItemId == panier.id) {
                  panierItem = panier;

                  break; // Stop once the matching item is found
                }
              }

              print('panierItem: $panierItem');

              // Check if the panierItem is found
              if (panierItem != null) {
                // Copy with updated reference (Paiement Client Reference)
                panierItem = panierItem.copyWith(referancePaiementClient: reference);

                // Debug print to check the reference
                print(panierItem.referancePaiementClient);
                print('reference: $reference');

                // Update the panier item in the repository
                await _panierRepository.updaterPanierItem(panierItem, reference!);
              } else {
                // Handle case where no matching panierItem is found (optional)
                print("No matching panier item found for id: $panierItemId");
              }
            }


            // Send the success email to the user
            await _emailRepository.sendEmail(EmailMessage(
              to: transaction.email,
              subject: 'Confirmation de paiement',
              text: 'Votre paiement de ${totalPrice.toStringAsFixed(0)} XOF a été effectué avec succès.',
              html: '<h1>Confirmation de paiement</h1><p>Votre paiement de ${totalPrice.toStringAsFixed(0)} XOF a été effectué avec succès.</p>',
            ));

            var admins = await _userRepository.getUsers();
            var adminEmails = admins.where((user) => user.type == 'admin').map((user) => user.email).toList();
            await _emailRepository.sendEmail(EmailMessage(
              to: adminEmails.join(', '),
              subject: 'Nouvelle vente effectuée',
              text: 'Un nouveau paiement de ${totalPrice.toStringAsFixed(0)} XOF a été effectué.',
              html: '<h1>Nouveau paiement effectué</h1><p>Un nouveau paiement de ${totalPrice.toStringAsFixed(0)} XOF a été effectué.</p>',
            ));

            break;
          }
        }
      }

      print('Pending Transactions refresh end');
    }
  } catch (e) {
    print('Error while monitoring pending transactions: $e');
    // _showErrorP('Erreur lors du suivi des transactions en attente.');
  }
}

// void _showAbotedPaymentWarning(BuildContext context) {
//   Future.delayed(Duration(milliseconds: 300), () {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text('Erreur de paiement'),
//         content: Text('Paiement interronpu'),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//               Navigator.pop(context);
//               _resetForm();
//             },
//             child: Text('OK'),
//           ),
//         ],
//       ),
//     );
//   });
// }
//
// void _showPaymentSuccessDialog(BuildContext context, int totalPrice) {
//   Future.delayed(Duration(milliseconds: 300), () {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text('Paiement réussi'),
//         content: Text('Votre paiement de ${totalPrice.toStringAsFixed(0)} XOF a été effectué avec succès.'),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//               _resetForm();
//             },
//             child: Text('OK'),
//           ),
//         ],
//       ),
//     );
//   });
// }
//
// void _showInsufficientBalanceDialog(BuildContext context) {
//   Future.delayed(Duration(milliseconds: 300), () {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text('Erreur de paiement'),
//         content: Text('Solde insuffisant. Veuillez vérifier votre solde et réessayer.'),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//               _resetForm();
//             },
//             child: Text('OK'),
//           ),
//         ],
//       ),
//     );
//   });
// }
//
// void _showErrorP(String message) {
//   // Show generic error message if anything goes wrong
//   Future.delayed(Duration(milliseconds: 300), () {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text('Erreur'),
//         content: Text(message),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//               _resetForm();
//             },
//             child: Text('OK'),
//           ),
//         ],
//       ),
//     );
//   });
// }
