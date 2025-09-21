import 'dart:convert';

import 'article.dart';

class Dte {
  final DateTime type;

  Dte({
    required this.type,
  });

  factory Dte.fromJson(Map<String, dynamic> json) {

    return Dte(
      type: DateTime.parse(json['type'] ?? ''),  // Add null check here
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.toIso8601String(),
    };
  }
}

class Souhait {
  final String? id;
  final String email;
  final Dte dte;
  final Article article;
  final String? navToken;

  Souhait({
    this.id,
    required this.email,
    required this.dte,
    required this.article,
    this.navToken,
  });


  factory Souhait.fromJson(Map<String, dynamic> json) {

    return Souhait(
      id: json['_id'] ?? '',
      email: json['Email'] ?? '',
      dte: Dte.fromJson(json['Dte']),
      article: Article.fromJson(json['article']),
      navToken: json['NavToken'] ?? '',
    );
  }


  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'Email': email,
      'Dte': dte.toJson(),
      'article': article.toJson(),
      'NavToken': navToken,
    };
  }
}
