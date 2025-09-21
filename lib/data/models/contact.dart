class Contact {
  final String id;
  final String email;
  final String nom;
  final String prenom;
  final String message;
  final String? navToken;


  Contact({
    required this.id,
    required this.email,
    required this.nom,
    required this.prenom,
    required this.message,
    this.navToken,
  });


  factory Contact.fromJson(Map<String, dynamic> json) {
    return Contact(
      id: json['_id'] ?? '',
      email: json['email'],
      nom: json['nom'],
      prenom: json['prenom'],
      message: json['message'],
      navToken: json['NavToken'],
    );
  }


  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'email': email,
      'nom': nom,
      'prenom': prenom,
      'message': message,
      'NavToken': navToken,
    };
  }
}
