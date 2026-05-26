import '../entities/card_details.dart';

class CardParser {
  CardDetails parseCard(String rawText) {
    // 1. Clean the text, handling basic OCR misreads
    // Though for generic names we keep it, for numbers we might want to handle O vs 0
    final lines = rawText.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

    String? foundCardNumber;
    String? foundExpiryDate;
    String? foundName;

    // Regex for expiry date (e.g. 12/25, 12-25, 1225, 12 / 25)
    final expiryRegex = RegExp(r'\b(0[1-9]|1[0-2])\s*[\/\-]?\s*([0-9]{2})\b');

    // To find names, we look for typical formats (all caps, no numbers, length)
    // Avoid common card keywords
    final ignoreWords = ['VISA', 'MASTERCARD', 'RUPAY', 'DEBIT', 'CREDIT', 'BANK', 'VALID', 'THRU', 'EXPIRES', 'CARD'];

    for (var line in lines) {
      // Clean for number processing
      String cleanLine = '';
      for (var word in line.split(RegExp(r'[\s:,-]'))) {
         if (RegExp(r'[0-9]').hasMatch(word)) {
             cleanLine += word.replaceAll(RegExp(r'[Oo]'), '0').replaceAll(RegExp(r'[Il]'), '1');
         } else {
             cleanLine += word;
         }
      }
      
      // Remove all non-digits to check for card number
      String digitsOnly = cleanLine.replaceAll(RegExp(r'\D'), '');

      // Check for card number (13 to 19 digits)
      if (foundCardNumber == null && digitsOnly.length >= 13 && digitsOnly.length <= 19) {
        if (isValidCard(digitsOnly)) {
          foundCardNumber = digitsOnly;
          continue; // Skip further processing for this line if it's the card number
        }
      }

      // Check for expiry date
      if (foundExpiryDate == null) {
        final match = expiryRegex.firstMatch(line);
        if (match != null) {
          foundExpiryDate = '${match.group(1)}/${match.group(2)}';
          continue;
        }
      }

      // Check for name (Heuristics: Usually all caps, alphabetic with spaces, at least 2 words)
      if (foundName == null && foundCardNumber != null) { // Name usually appears after or near the card number
         bool hasLetters = RegExp(r'[A-Za-z]').hasMatch(line);
         bool hasNumbers = RegExp(r'[0-9]').hasMatch(line);
         if (hasLetters && !hasNumbers) {
            String upperLine = line.toUpperCase();
            bool isIgnored = ignoreWords.any((word) => upperLine.contains(word));
            if (!isIgnored && line.split(' ').length >= 2) {
               foundName = line;
            }
         }
      }
    }

    return CardDetails(
      cardNumber: foundCardNumber,
      expiryDate: foundExpiryDate,
      cardHolderName: foundName,
    );
  }

  /// Validates card number using the Luhn Algorithm
  bool isValidCard(String cardNumber) {
    if (cardNumber.isEmpty) return false;

    int sum = 0;
    bool isSecond = false;

    // Iterate from right to left
    for (int i = cardNumber.length - 1; i >= 0; i--) {
      int? d = int.tryParse(cardNumber[i]);
      if (d == null) return false; // Invalid character

      if (isSecond) {
        d = d * 2;
        if (d > 9) {
          d = d - 9;
        }
      }

      sum += d;
      isSecond = !isSecond;
    }

    return (sum % 10 == 0);
  }
}
