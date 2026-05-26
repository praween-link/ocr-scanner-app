import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tech_ass_app/features/scanner/screens/scanner_result_screen.dart';
import 'package:tech_ass_app/core/dependency_injection.dart';
import 'package:tech_ass_app/features/scanner/domain/usecase/scan_card_usecase.dart';
import 'package:tech_ass_app/features/scanner/domain/entities/card_details.dart';
import 'package:tech_ass_app/service/ocr_service.dart';
import 'package:get_it/get_it.dart';
import 'dart:io';

class MockOcrService extends OcrService {
  @override
  Future<String> processImage(String imagePath) async {
    return 'DUMMY_RAW_TEXT';
  }
}

class MockScanCardUseCase extends ScanCardUseCase {
  final Completer<CardDetails> completer = Completer<CardDetails>();

  MockScanCardUseCase() : super(MockOcrService());

  @override
  Future<CardDetails> call({required String rawText}) {
    return completer.future;
  }
}

void main() {
  setUp(() {
    GetIt.I.reset();
  });

  testWidgets('ScannerResultScreen shows Loading, then Success or Error', (
    WidgetTester tester,
  ) async {
    final mockOcrService = MockOcrService();
    GetIt.I.registerSingleton<OcrService>(mockOcrService);
    
    final mockUseCase = MockScanCardUseCase();
    GetIt.I.registerSingleton<ScanCardUseCase>(mockUseCase);

    // Create a dummy image file for the test
    final file = File('dummy.jpg');
    file.createSync();

    await tester.pumpWidget(
      MaterialApp(
        home: ScannerResultScreen(imagePath: 'dummy.jpg', isCard: true),
      ),
    );

    // Initially, it should show the loading indicator
    expect(find.text('Extracting data...'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Complete the future with a valid card
    mockUseCase.completer.complete(
      CardDetails(
        cardNumber: '1234567812345670',
        expiryDate: '12/25',
        cardHolderName: 'JOHN DOE',
      ),
    );

    // Pump to trigger state update
    await tester.pumpAndSettle();

    // Now it should show the success state
    expect(find.text('Extracting data...'), findsNothing);
    expect(find.text('Card Number'), findsOneWidget);
    expect(find.text('XXXX XXXX XXXX 5670'), findsOneWidget);
    expect(find.text('JOHN DOE'), findsOneWidget);

    // Clean up
    if (file.existsSync()) file.deleteSync();
  });
}
