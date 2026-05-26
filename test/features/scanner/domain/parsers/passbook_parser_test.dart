import 'package:flutter_test/flutter_test.dart';
import 'package:tech_ass_app/features/scanner/domain/parsers/passbook_parser.dart';

void main() {
  late PassbookParser parser;

  setUp(() {
    parser = PassbookParser();
  });

  group('Passbook Parser Extraction', () {
    test('Should extract valid passbook details', () {
      const rawText = '''
        STATE BANK OF INDIA
        Branch: Main
        IFSC: SBIN0001234
        A/C NO: 12345678901
        Name: JANE DOE
      ''';

      final details = parser.parsePassbook(rawText);

      expect(details.accountNumber, '12345678901');
      expect(details.ifscCode, 'SBIN0001234');
      expect(details.accountHolderName, 'JANE DOE');
    });

    test('Should handle IFSC OCR misreads (O instead of 0)', () {
      const rawText = '''
        IFSC: SBINO001234
        A/C 12345678901
      ''';

      final details = parser.parsePassbook(rawText);

      expect(details.ifscCode, 'SBIN0001234'); // The O should be parsed as 0
    });

    test('Should extract account number without keywords if prominent', () {
      const rawText = '''
        SBIN0001234
        123456789012
        JANE DOE
      ''';

      final details = parser.parsePassbook(rawText);

      expect(details.accountNumber, '123456789012');
      expect(details.ifscCode, 'SBIN0001234');
    });
  });
}
