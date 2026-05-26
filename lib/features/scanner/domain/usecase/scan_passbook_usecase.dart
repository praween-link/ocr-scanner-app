import '../../../../service/ocr_service.dart';
import '../entities/bank_details.dart';
import '../parsers/passbook_parser.dart';

class ScanPassbookUseCase {
  final OcrService _ocrService;
  final PassbookParser _parser = PassbookParser();

  ScanPassbookUseCase(this._ocrService);

  Future<BankDetails> call({required String rawText}) async {
    return _parser.parsePassbook(rawText);
  }
}
