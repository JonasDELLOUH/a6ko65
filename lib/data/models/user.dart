class CreatedAt {
  final String type;

  CreatedAt({
    required this.type,
  });

  factory CreatedAt.fromJson(Map<String, dynamic> json) {
    return CreatedAt(
      type: json['type'] ?? '',  // Use an empty string as a fallback if 'type' is null
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
    };
  }
}

class User {
  final String id;
  final String nom;
  final String prenom;
  final String email;
  final String type;
  final String image;
  final String token;
  final String provider;
  final CreatedAt createdAt;

  User({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    required this.type,
    required this.image,
    required this.token,
    required this.provider,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',  // Add a fallback for fields that may be null
      nom: json['nom'] ?? '',
      prenom: json['prenom'] ?? '',
      email: json['email'] ?? '',
      type: json['type'] ?? '',
      image: json['image'] ?? '',
      createdAt: json['createdAt'] != null ? CreatedAt.fromJson(json['createdAt']) : CreatedAt(type: ''),
      token: json['token'] ?? '',
      provider: json['provider'] ?? '',
    );
  }

  // Method to convert a User instance to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'type': type,
      'image': image,
      'createdAt': createdAt.toJson(),
      'token': token,
      'provider': provider,
    };
  }
}
