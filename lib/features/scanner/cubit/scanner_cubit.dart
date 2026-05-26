import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/dependency_injection.dart';
import '../../../service/ocr_service.dart';
import '../domain/usecase/scan_card_usecase.dart';
import '../domain/usecase/scan_passbook_usecase.dart';
import 'scanner_state.dart';

class ScannerCubit extends Cubit<ScannerState> {
  ScannerCubit() : super(ScannerInitialState());

  Future<void> processCard(String imagePath) async {
    emit(ScannerLoadingState());
    try {
      final rawText = await locator<OcrService>().processImage(imagePath);
      final cardDetails = await locator<ScanCardUseCase>().call(rawText: rawText);
      if (cardDetails.isValid) {
        emit(ScannerSuccessState(
          cardDetails: cardDetails,
          imagePath: imagePath,
          isCard: true,
          rawText: rawText,
        ));
      } else {
        emit(ScannerFailureState('Could not extract valid card details. Please try again.', rawText: rawText));
      }
    } catch (e) {
      emit(ScannerFailureState(e.toString()));
    }
  }

  Future<void> processPassbook(String imagePath) async {
    emit(ScannerLoadingState());
    try {
      final rawText = await locator<OcrService>().processImage(imagePath);
      final bankDetails = await locator<ScanPassbookUseCase>().call(rawText: rawText);
      if (bankDetails.isValid) {
        emit(ScannerSuccessState(
          bankDetails: bankDetails,
          imagePath: imagePath,
          isCard: false,
          rawText: rawText,
        ));
      } else {
        emit(ScannerFailureState('Could not extract valid passbook details. Please try again.', rawText: rawText));
      }
    } catch (e) {
      emit(ScannerFailureState(e.toString()));
    }
  }
  
  void reset() {
    emit(ScannerInitialState());
  }
}
