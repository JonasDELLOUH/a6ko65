import 'dart:convert';

import 'article.dart';


class DemandePayementCreateur {
  final String? numCashout;
  final String? idTransaction;
  final Map<String, dynamic>? objetTransation;
  final bool payementEffective;
  final bool encaisser;

  DemandePayementCreateur({
    this.numCashout,
    this.idTransaction,
    this.objetTransation,
    required this.payementEffective,
    required this.encaisser,
  });

  factory DemandePayementCreateur.fromJson(Map<String, dynamic> json) {
    return DemandePayementCreateur(
      numCashout: json['numCashout'],
      idTransaction: json['IdTransaction'],
      objetTransation: json['ObjetTransation'] ?? {},
      payementEffective: json['PayementEffective'],
      encaisser: json['encaisser'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'numCashout': numCashout,
      'IdTransaction': idTransaction,
      'ObjetTransation': objetTransation,
      'PayementEffective': payementEffective,
      'encaisser': encaisser,
    };
  }
}

class Tracking {
  final String? confirmationCrealteur;
  final String? commandeTermine;
  final String? enroute;
  final String? livrer;

  Tracking({
    this.confirmationCrealteur,
    this.commandeTermine,
    this.enroute,
    this.livrer,
  });

  factory Tracking.fromJson(Map<String, dynamic> json) {
    return Tracking(
      confirmationCrealteur: json['confirmationCrealteur']?.toString(),
      commandeTermine: json['Commandetermine']?.toString(),
      enroute: json['Enroute']?.toString(),
      livrer: json['livrer']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'confirmationCrealteur': confirmationCrealteur,
      'Commandetermine': commandeTermine,
      'Enroute': enroute,
      'livrer': livrer,
    };
  }
}

class Panier {
  final String? id;
  final String email;
  final DateTime dte;
  final DateTime? dteTranClient;
  final Article article;
  final String? note;
  int qte;
  final String? taille;
  final String? couleur;
  final String? navToken;
  final Tracking traking;
  final DemandePayementCreateur demandePayementCreateur;
  late final String? referancePaiementClient;

  Panier({
    this.id,
    required this.email,
    required this.dte,
    this.dteTranClient,
    required this.article,
    this.note,
    required this.qte,
    this.taille,
    this.couleur,
    this.navToken,
    required this.traking,
    required this.demandePayementCreateur,
    this.referancePaiementClient,
  });

  factory Panier.fromJson(Map<String, dynamic> json) {
    return Panier(
      id: json['_id'] as String?,
      email: json['Email'] as String,
      dte: DateTime.parse(json['Dte']),
      dteTranClient: json['DteTranClient'] != null ? DateTime.parse(json['DteTranClient']) : null,
      article: Article.fromJson(json['article']),
      note: json['note'] as String?,
      qte: (json['qte'] is int) ? (json['qte'] as int) : json['qte'] ?? 0,
      taille: json['taille'] as String,
      couleur: json['couleur'] as String? ?? 'defaultColor',
      navToken: json['NavToken'] as String?,
      traking: Tracking.fromJson(json['traking']),
      demandePayementCreateur: DemandePayementCreateur.fromJson(json['demandePayementCreateur']),
      referancePaiementClient: json['ReferancePaiementClient'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'Email': email,
      'Dte': dte.toIso8601String(),
      'DteTranClient': dteTranClient?.toIso8601String(),
      'article': article,
      'note': note,
      'qte': qte,
      'taille': taille,
      'couleur': couleur,
      'NavToken': navToken,
      'traking': traking.toJson(),
      'demandePayementCreateur': demandePayementCreateur.toJson(),
      'ReferancePaiementClient': referancePaiementClient,
    };
  }

  Panier copyWith({
    String? id,
    String? email,
    DateTime? dte,
    DateTime? dteTranClient,
    Article? article,
    String? note,
    int? qte,
    String? taille,
    String? couleur,
    String? navToken,
    Tracking? traking,
    DemandePayementCreateur? demandePayementCreateur,
    String? referancePaiementClient,
  }) {
    return Panier(
      id: id ?? this.id,
      email: email ?? this.email,
      dte: dte ?? this.dte,
      dteTranClient: dteTranClient ?? this.dteTranClient,
      article: article ?? this.article,
      note: note ?? this.note,
      qte: qte ?? this.qte,
      taille: taille ?? this.taille,
      couleur: couleur ?? this.couleur,
      navToken: navToken ?? this.navToken,
      traking: traking ?? this.traking,
      demandePayementCreateur: demandePayementCreateur ?? this.demandePayementCreateur,
      referancePaiementClient: referancePaiementClient ?? this.referancePaiementClient,
    );
  }
}




