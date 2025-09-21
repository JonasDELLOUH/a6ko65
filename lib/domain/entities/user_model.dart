class UserG {
  final String email;
  final String? displayName;
  final String? photoUrl;
  final String? id;

  UserG({
    required this.email,
    this.displayName,
    this.photoUrl,
    this.id,
  });

  factory UserG.fromJson(Map<String, dynamic> json) {
    return UserG(
      id: json['id'],
      email: json['email'],
      displayName: json['displayName'],
      photoUrl: json['photoUrl'],
    );
  }
}