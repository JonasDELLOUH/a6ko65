class PaymentParams {
  final String phoneNumber;
  final int amount;
  final String? shop;
  final String network;
  final String description;

  PaymentParams({
    required this.phoneNumber,
    required this.amount,
    this.shop,
    required this.network,
    required this.description,
  });

  Map<String, dynamic> toJson() {
    return {
      'phoneNumber': phoneNumber,
      'amount': amount,
      'shop': shop,
      'network': network,
      'description': description,
    };
  }
}
