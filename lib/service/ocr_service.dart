import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OcrService {
  final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);

  Future<String> processImage(String imagePath) async {
    final inputImage = InputImage.fromFilePath(imagePath);
    try {
      final RecognizedText recognizedText = await textRecognizer
          .processImage(inputImage)
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              throw Exception(
                'OCR processing timed out. Please check your connection or device capabilities.',
              );
            },
          );
      return recognizedText.text;
    } catch (e) {
      throw Exception('Failed to process image: $e');
    }
  }

  void dispose() {
    textRecognizer.close();
  }
}
