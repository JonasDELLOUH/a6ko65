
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

class Notifications {
  final String id;
  final String email;
  final String name;
  final String too;
  final Dte dte; // DateTime for Dte
  final String message;
  late final bool lu; // Boolean for lu


  Notifications({
    required this.id,
    required this.email,
    required this.name,
    required this.too,
    required this.dte,
    required this.message,
    required this.lu,
  });


  factory Notifications.fromJson(Map<String, dynamic> json) {
    return Notifications(
      id: json['_id'] ?? '',
      email: json['email'] ?? '',
      name: json['name'] ?? '',
      too: json['too'] ?? '',
      dte: Dte.fromJson(json['Dte']),
      message: json['message'] ?? '',
      lu: json['lu'] ?? false,
    );
  }

  // Method to convert Notification object to JSON
  Map<String, dynamic> toJson() {
    return {
      '_id': id,  // Added id to the JSON map
      'email': email,
      'name': name,
      'too': too,
      'Dte': dte.toJson(),
      'message': message,
      'lu': lu,
    };
  }
}
