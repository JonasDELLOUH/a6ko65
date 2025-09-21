
import 'package:a6ko/data/models/panier.dart';

import 'article.dart';

class Paiement {
  final String? reference;
  late final String? message;
  late final String status;
  late final String? reason;
  final FinancialTransaction? payer;

  Paiement({
    this.reference,
    this.message,
    required this.status,
    this.reason,
    this.payer,
  });

  factory Paiement.fromJson(Map<String, dynamic> json) {
    return Paiement(
      reference: json['reference'] ?? '',
      message: json['message'] ?? '',
      status: json['status'] ?? '',
      reason: json['reason'],
      payer: json['payer'] != null
          ? FinancialTransaction.fromJson(json['payer'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'reference': reference,
      'message': message,
      'status': status,
      'reason': reason,
      'payer': payer?.toJson(),
    };
  }
}

class FinancialTransaction {
  final String partyIdType;
  final String partyId;

  FinancialTransaction({
    required this.partyIdType,
    required this.partyId,
  });

  factory FinancialTransaction.fromJson(Map<String, dynamic> json) {
    return FinancialTransaction(
      partyIdType: json['partyIdType'] ?? '',
      partyId: json['partyId'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'partyIdType': partyIdType,
      'partyId': partyId,
    };
  }
}



class Transaction {
  final String id;
  final String email;
  final String dte;
  final Tracking tracking;
  final List<String> idPaniers;
  late final Paiement paiement;
  final List<Article> panier;

  Transaction({
    required this.id,
    required this.email,
    required this.dte,
    required this.tracking,
    required this.idPaniers,
    required this.paiement,
    required this.panier,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['_id'],
      email: json['Email'] ?? '',
      dte: json['Dte'],
      tracking: Tracking.fromJson(json['traking']),
      idPaniers: List<String>.from(json['IdPaniers']),
      paiement: Paiement.fromJson(json['Paiement']),
      panier: List<Article>.from(json['panier'].map((x) => Article.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'Email': email,
      'Dte': dte,
      'traking': tracking.toJson(),
      'IdPaniers': idPaniers,
      'Paiement': paiement.toJson(),
      'panier': List<dynamic>.from(panier.map((x) => x.toJson())),
    };
  }

  Transaction copyWith({
    String? email,
    String? dte,
    Tracking? tracking,
    List<String>? idPaniers,
    Paiement? paiement,
    List<Article>? panier,
  }) {
    return Transaction(
      id: id,
      email: email ?? this.email,
      dte: dte ?? this.dte,
      tracking: tracking ?? this.tracking,
      idPaniers: idPaniers ?? this.idPaniers,
      paiement: paiement ?? this.paiement,
      panier: panier ?? this.panier,
    );
  }
}
