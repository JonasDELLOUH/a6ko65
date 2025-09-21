import 'dart:convert';

class Categorie {
  final String id;
  final String titre;

  Categorie({
    required this.id,
    required this.titre,
  });

  factory Categorie.fromJson(Map<String, dynamic> json) {
    return Categorie(
        id: json['_id'] ?? '',
        titre: json[
            "titre"] // utf8.decode(latin1.encode(json['titre'])), // Apply encoding and decoding to titre
        );
  }
}
