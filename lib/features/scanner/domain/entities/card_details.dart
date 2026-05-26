class CardDetails {
  final String? cardNumber;
  final String? expiryDate;
  final String? cardHolderName;

  CardDetails({
    this.cardNumber,
    this.expiryDate,
    this.cardHolderName,
  });

  bool get isValid => cardNumber != null && cardNumber!.isNotEmpty;

  String get maskedCardNumber {
    if (cardNumber == null || cardNumber!.length < 4) return cardNumber ?? '';
    final last4 = cardNumber!.substring(cardNumber!.length - 4);
    return 'XXXX XXXX XXXX $last4';
  }

  @override
  String toString() {
    return 'CardDetails(cardNumber: $cardNumber, expiryDate: $expiryDate, cardHolderName: $cardHolderName)';
  }
}
