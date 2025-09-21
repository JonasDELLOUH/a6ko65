import 'dart:convert';

class Createur {
  final String id;
  final String entreprise;
  final String? adresse;
  final int? tel;
  final String pays;
  final String logo;
  final String email;
  final bool? valide;
  final bool? refus;

  Createur({
    required this.id,
    required this.entreprise,
    this.adresse,
    this.tel,
    required this.pays,
    required this.logo,
    required this.email,
    this.valide,
    this.refus,
  });

  factory Createur.fromJson(Map<String, dynamic> json) {
    return Createur(
      id: json['_id'] ?? '',
      entreprise: utf8.decode(latin1
          .encode(json['Entreprise'])), // Apply encoding and decoding here
      adresse: json['Adresse'] != null ? json['Adresse'] as String : null,

      // adresse: json['Adresse'] != null
      //     ? // utf8.decode(latin1.encode(json['Adresse']))
      //     : null, // Apply encoding and decoding to adresse, if it's not null
      tel: json['Tel'],
      pays: const Latin1Codec().decode((json['Pays'] as String).codeUnits),
      // pays: utf8.decode(latin1.encode(json['Pays'])), // Apply encoding and decoding to pays
      logo: json['logo'],
      email: json['Email'],
      valide: json['valide'],
      refus: json['refus'],
    );
  }
}
