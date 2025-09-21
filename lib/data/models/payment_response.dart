
class PaymentResponse {
  final String? reference;
  final String? orderId;
  final String? paymentUrl;
  final String? status;
  final String? responseMsg;
  final String? transRef;
  final int? statusCode;
  final String? url;
  final String? externalId;
  final String? reason;
  final String? message;

  PaymentResponse({
    this.reference,
    this.orderId,
    this.paymentUrl,
    this.message,
    this.status,
    this.responseMsg,
    this.transRef,
    this.statusCode,
    this.url,
    this.externalId,
    this.reason,
  });

  factory PaymentResponse.fromJson(Map<String, dynamic> json) {
    return PaymentResponse(
      reference: json['reference'] as String?,
      orderId: json['order_id'] as String?,
      externalId: json['externalId'] as String?,
      paymentUrl: json['payment_url'] as String?,
      status: json['status'] as String?,
      responseMsg: json['responsemsg'] as String?,
      transRef: json['transref'] as String?,
      statusCode: json['statusCode'] as int?,
      message: json['message'] ?? '',
      reason: json['reason'] as String?,
      url: json['url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'reference': reference,
      'order_id': orderId,
      'payment_url': paymentUrl,
      'status': status,
      'responsemsg': responseMsg,
      'transref': transRef,
      'statusCode': statusCode,
      'url': url,
    };
  }
}
