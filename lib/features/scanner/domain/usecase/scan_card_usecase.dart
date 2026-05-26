import '../../../../service/ocr_service.dart';
import '../entities/card_details.dart';
import '../parsers/card_parser.dart';

class ScanCardUseCase {
  final OcrService _ocrService;
  final CardParser _parser = CardParser();

  ScanCardUseCase(this._ocrService);

  Future<CardDetails> call({required String rawText}) async {
    return _parser.parseCard(rawText);
  }
}
