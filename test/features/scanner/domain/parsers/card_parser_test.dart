import 'package:flutter_test/flutter_test.dart';
import 'package:tech_ass_app/features/scanner/domain/parsers/card_parser.dart';

void main() {
  late CardParser parser;

  setUp(() {
    parser = CardParser();
  });

  group('Luhn Algorithm Validation', () {
    test('Should return true for valid card numbers', () {
      expect(parser.isValidCard('1234567812345670'), isTrue);
      expect(parser.isValidCard('49927398716'), isTrue); // valid Luhn but < 13
    });

    test('Should return false for invalid card numbers', () {
      expect(parser.isValidCard('49927398717'), isFalse);
      expect(parser.isValidCard('1234567812345671'), isFalse);
    });
  });

  group('Card Parser Extraction', () {
    test('Should extract valid card details from noisy text', () {
      const rawText = '''
        BANK OF AMERICA
        1234 5678 1234 5670
        VALID THRU
        12/25
        JOHN DOE
        VISA
      ''';

      final details = parser.parseCard(rawText);

      expect(details.cardNumber, '1234567812345670');
      expect(details.expiryDate, '12/25');
      expect(details.cardHolderName, 'JOHN DOE');
    });

    test('Should handle OCR misreads (O instead of 0)', () {
      const rawText = '''
        1234 5678 1234 567O
        12/25
      ''';

      final details = parser.parseCard(rawText);

      expect(details.cardNumber, '1234567812345670');
    });

    test('Should return null for missing fields', () {
      const rawText = '''
        BANK OF AMERICA
        VALID THRU
        JOHN DOE
        VISA
      ''';

      final details = parser.parseCard(rawText);

      expect(details.cardNumber, isNull);
      expect(details.expiryDate, isNull);
      expect(details.cardHolderName, isNull); // Because name extraction relies on card number being present first
    });
  });
}
