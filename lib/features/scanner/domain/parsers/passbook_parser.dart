import '../entities/bank_details.dart';

class PassbookParser {
  BankDetails parsePassbook(String rawText) {
    final lines = rawText.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

    String? foundAccountNumber;
    String? foundIfscCode;
    String? foundName;

    // Regex for Indian IFSC Code: 4 Letters, 1 Zero, 6 Alphanumeric
    final ifscRegex = RegExp(r'\b([A-Z]{4}0[A-Z0-9]{6})\b');
    
    // Keywords for Account Number
    final acctKeywords = ['A/C', 'ACCOUNT', 'ACCT', 'A/C NO', 'ACC NO'];
    
    // Keywords for Name
    final nameKeywords = ['NAME', 'MR', 'MRS', 'MS'];

    for (int i = 0; i < lines.length; i++) {
      String line = lines[i];
      String upperLine = line.toUpperCase();
      
      // Fix common OCR zero vs 'O' issues
      String cleanLineForNumbers = '';
      for (var word in line.split(RegExp(r'[\s:,-]'))) {
         if (RegExp(r'[0-9]').hasMatch(word)) {
             cleanLineForNumbers += word.replaceAll(RegExp(r'[Oo]'), '0');
         } else {
             cleanLineForNumbers += word;
         }
      }

      // 1. Extract IFSC
      if (foundIfscCode == null) {
        // Fix for IFSC where '0' might be read as 'O'
        String ifscAttempt = line.toUpperCase().replaceAll('O', '0'); // This is a bit risky but standard for the 5th character
        if (ifscAttempt.length >= 11) {
             final match = ifscRegex.firstMatch(ifscAttempt);
             if (match != null) {
                foundIfscCode = match.group(1);
             } else {
                // Sometime OCR adds spaces in IFSC, so we can try stripping spaces
                String noSpaceIfsc = ifscAttempt.replaceAll(' ', '');
                final matchNoSpace = ifscRegex.firstMatch(noSpaceIfsc);
                if (matchNoSpace != null) {
                   foundIfscCode = matchNoSpace.group(1);
                }
             }
        }
      }

      // 2. Extract Account Number
      if (foundAccountNumber == null) {
        // Check if line contains account keyword
        bool hasAcctKeyword = acctKeywords.any((kw) => upperLine.contains(kw));
        
        // Find digit sequences
        String digitsOnly = cleanLineForNumbers.replaceAll(RegExp(r'\D'), '');
        
        if (hasAcctKeyword && digitsOnly.length >= 9 && digitsOnly.length <= 18) {
           foundAccountNumber = digitsOnly;
        } else if (digitsOnly.length >= 9 && digitsOnly.length <= 18) {
           // If we don't have a keyword, but it's a long number, it might be the account number
           // We prefer the one with keywords, but keep this as fallback
           // Let's check the context (previous or next line)
           bool contextHasKeyword = false;
           if (i > 0 && acctKeywords.any((kw) => lines[i-1].toUpperCase().contains(kw))) contextHasKeyword = true;
           
           if (contextHasKeyword) {
               foundAccountNumber = digitsOnly;
           } else if (foundAccountNumber == null) {
               // Just tentative
               foundAccountNumber = digitsOnly;
           }
        }
      }

      // 3. Extract Name
      if (foundName == null) {
         bool hasNameKeyword = nameKeywords.any((kw) => upperLine.contains(kw));
         if (hasNameKeyword) {
             // Example: "Name: John Doe"
             final parts = line.split(RegExp(r'[:\-]'));
             if (parts.length > 1) {
                foundName = parts.last.trim();
             } else {
                // If it's just "Mr. John Doe"
                foundName = line.replaceAll(RegExp(r'name|mr\.?|mrs\.?|ms\.?', caseSensitive: false), '').trim();
             }
         } else if (foundAccountNumber != null && foundIfscCode != null) {
             // If we already found acc and ifsc, name might be a clean alphabetic line
             bool hasLetters = RegExp(r'[A-Za-z]').hasMatch(line);
             bool hasNumbers = RegExp(r'[0-9]').hasMatch(line);
             if (hasLetters && !hasNumbers && line.split(' ').length >= 2) {
                 // Might be the bank name, so exclude "Bank"
                 if (!upperLine.contains('BANK')) {
                     foundName = line;
                 }
             }
         }
      }
    }

    return BankDetails(
      accountHolderName: foundName?.isNotEmpty == true ? foundName : null,
      accountNumber: foundAccountNumber,
      ifscCode: foundIfscCode,
    );
  }
}
