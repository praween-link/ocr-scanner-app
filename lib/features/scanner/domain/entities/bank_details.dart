class BankDetails {
  final String? accountHolderName;
  final String? accountNumber;
  final String? ifscCode;

  BankDetails({
    this.accountHolderName,
    this.accountNumber,
    this.ifscCode,
  });

  bool get isValid => accountNumber != null && accountNumber!.isNotEmpty;

  String get maskedAccountNumber {
    if (accountNumber == null || accountNumber!.isEmpty) return 'Not found';
    if (accountNumber!.length <= 4) return accountNumber!;
    final last4 = accountNumber!.substring(accountNumber!.length - 4);
    final masked = List.filled(accountNumber!.length - 4, 'X').join('');
    return '$masked$last4';
  }

  String get maskedIfscCode {
    if (ifscCode == null || ifscCode!.isEmpty) return 'Not found';
    if (ifscCode!.length <= 4) return ifscCode!;
    final first4 = ifscCode!.substring(0, 4);
    final masked = List.filled(ifscCode!.length - 4, 'X').join('');
    return '$first4$masked';
  }

  @override
  String toString() {
    return 'BankDetails(accountHolderName: $accountHolderName, accountNumber: $maskedAccountNumber, ifscCode: $maskedIfscCode)';
  }
}
