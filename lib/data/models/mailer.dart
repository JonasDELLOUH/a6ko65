class EmailMessage {
  final String to;
  final String subject;
  final String text;
  final String html;

  EmailMessage({
    required this.to,
    required this.subject,
    required this.text,
    required this.html,
  });

  factory EmailMessage.fromJson(Map<String, dynamic> json) {
    return EmailMessage(
      to: json['to'] ?? '',
      subject: json['subject'] ?? '',
      text: json['text'] ?? '',
      html: json['html'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'to': to,
      'subject': subject,
      'text': text,
      'html': html,
    };
  }
}
