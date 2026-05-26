import 'package:get_it/get_it.dart';
import '../features/scanner/domain/usecase/scan_card_usecase.dart';
import '../features/scanner/domain/usecase/scan_passbook_usecase.dart';
import '../service/ocr_service.dart';

final locator = GetIt.instance;

void setupLocator() {
  // Services
  locator.registerLazySingleton<OcrService>(() => OcrService());

  // UseCases
  locator.registerLazySingleton<ScanCardUseCase>(() => ScanCardUseCase(locator<OcrService>()));
  locator.registerLazySingleton<ScanPassbookUseCase>(() => ScanPassbookUseCase(locator<OcrService>()));
}
