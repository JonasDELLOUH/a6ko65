import 'dart:convert';
import 'package:flutter/foundation.dart';

class Images {
  final String i1;
  final String? i2;
  final String? i3;
  final String? v1;

  Images({
    required this.i1,
    this.i2,
    this.i3,
    this.v1,
  });

  factory Images.fromJson(Map<String, dynamic> json) {
    return Images(
      i1: json['i1'] ?? '',
      i2: json['i2'],
      i3: json['i3'],
      v1: json['v1'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'i1': i1,
      'i2': i2,
      'i3': i3,
      'v1': v1,
    };
  }
}

class CreatedAt {
  final String type;

  CreatedAt({
    required this.type,
  });

  factory CreatedAt.fromJson(Map<String, dynamic> json) {
    return CreatedAt(
      type: json['type'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
    };
  }
}

class Article {
  final String id;
  final String genre;
  final List<String> taille;
  final String titre;
  final String description;
  final List<String> couleurs;
  final String matieres;
  final Images images;
  final int prix;
  final int prixC;
  final int quantite;
  final String idCreateur;
  final String idCat;
  final String cat;
  final String idScat;
  final String sCat;
  final CreatedAt createdAt;
  final DateTime updatedAt;
  final String emailCreateur;
  final String nomEntreprise;
  final String? paysEntreprise;
  final String type;
  final bool? statutArticle;
  final bool? refus;
  final bool? coeur;

  Article({
    required this.id,
    required this.genre,
    required this.taille,
    required this.titre,
    required this.description,
    required this.couleurs,
    required this.matieres,
    required this.images,
    required this.prix,
    required this.prixC,
    required this.quantite,
    required this.idCreateur,
    required this.idCat,
    required this.cat,
    required this.idScat,
    required this.sCat,
    required this.createdAt,
    required this.updatedAt,
    required this.emailCreateur,
    required this.nomEntreprise,
    this.paysEntreprise,
    required this.type,
    this.statutArticle,
    this.refus,
    this.coeur,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    try {
      // Debugging: Print the raw JSON response
      // print('Raw JSON: $json');

      int parseToInt(dynamic value) {
        if (value is int) {
          return value;
        } else if (value is double) {
          return value.toInt();
        } else {
          return 0;
        }
      }

      var tailleList = json['taille'];
      List<String> tailleParsed = [];
      if (tailleList is List) {
        tailleParsed = List<String>.from(tailleList.map((e) => e.toString()));
      }

      var couleursList = json['couleurs'];
      List<String> couleursParsed = [];
      if (couleursList is List) {
        couleursParsed =
            List<String>.from(couleursList.map((e) => e.toString()));
      }

      // Handle other fields
      String parseStringField(dynamic value) {
        if (value is String) {
          return value;
        } else if (value is List) {
          // Handle cases where a list is unexpectedly returned
          return value.join(', '); // or any other appropriate fallback
        } else {
          return value?.toString() ?? '';
        }
      }

      return Article(
        id: json['_id'] ?? '',
        genre: parseStringField(json["genre"]),
        // genre: utf8.decode(latin1.encode(parseStringField(json['genre']))),
        taille: tailleParsed,
        titre: parseStringField(json["titre"]),
        // titre: utf8.decode(latin1.encode(parseStringField(json['titre']))),
        description: parseStringField(json['description']),
        // description: utf8.decode(latin1.encode(parseStringField(json['description']))),
        couleurs: couleursParsed,
        matieres: parseStringField(json['matieres']),
        // matieres: utf8.decode(latin1.encode(parseStringField(json['matieres']))),
        images: json['images'] != null
            ? Images.fromJson(json['images'])
            : Images(i1: ''),
        prix: parseToInt(json['prix']),
        prixC: parseToInt(json['prixC']),
        quantite: json['quantite'] ?? 0,
        idCreateur: json['idCreateur'] ?? '',
        idCat: json['idCat'] ?? '',
        cat: parseStringField(json['Cat']),
        // cat: utf8.decode(latin1.encode(parseStringField(json['Cat']))),
        idScat: json['idScat'] ?? '',
        sCat: json['sCat'] ?? '',
        createdAt: json['createdAt'] != null
            ? CreatedAt.fromJson(json['createdAt'])
            : CreatedAt(type: ''),
        updatedAt:
            DateTime.parse(json['updatedAt'] ?? DateTime.now().toString()),
        emailCreateur: json['emailCreateur'] ?? '',
        nomEntreprise: parseStringField(json['nomEntreprise']),
        // nomEntreprise: utf8.decode(latin1.encode(parseStringField(json['nomEntreprise']))),
        paysEntreprise: json['paysEntreprise'] != null
            ? parseStringField(json['paysEntreprise'])
            : null,
        type: parseStringField(json['type']),
        statutArticle: json['statutarticle'],
        refus: json['refus'],
        coeur: json['coeur'],
      );
    } catch (e) {
      print('Error parsing article: $e');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'genre': genre,
      'taille': taille, // Directly serialize taille as a list
      'titre': titre,
      'description': description,
      'couleurs': couleurs,
      'matieres': matieres,
      'images': images.toJson(),
      'prix': prix,
      'prixC': prixC,
      'quantite': quantite,
      'idCreateur': idCreateur,
      'idCat': idCat,
      'Cat': cat,
      'idScat': idScat,
      'sCat': sCat,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toIso8601String(),
      'emailCreateur': emailCreateur,
      'nomEntreprise': nomEntreprise,
      'paysEntreprise': paysEntreprise,
      'type': type,
      'statutarticle': statutArticle,
      'refus': refus,
      'coeur': coeur,
    };
  }
}
