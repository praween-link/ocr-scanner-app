# OCR Scanner Application

This application allows users to scan physical credit/debit cards and bank passbooks using OCR and extracts relevant details using custom parsing logic.

## Overview
Built as a Flutter mobile application, this project focuses on scanning and extracting structured data from physical cards and bank documents. The application leverages on-device Optical Character Recognition (OCR) to convert images into text and uses manual, custom parsing logic to extract required fields without relying on third-party parsing libraries.

## Features

### 1. Card Scanner
- **Camera/Gallery Integration:** Capture or upload an image of a credit/debit card.
- **Data Extraction:** Extracts the **Card Number**, **Expiry Date**, and **Card Holder Name** using custom regex and heuristics.
- **Security:** Masks the card number in the UI (e.g., `XXXX XXXX XXXX 1234`).
- **Validation:** Validates the extracted card number using a custom implementation of the **Luhn Algorithm**.

### 2. Passbook / Bank Document Scanner
- **Camera/Gallery Integration:** Capture or upload an image of a bank passbook.
- **Data Extraction:** Extracts the **Account Holder Name**, **Account Number**, and **IFSC Code** using customized parsers and pattern matching.
- **Masking:** Sensitive information like the Account Number and IFSC code are masked for security.

### 3. Image Pre-processing
- Added crop and rotate functionality before parsing to ensure better OCR accuracy and user control.

### 4. Clean & Intuitive UI
- Simple, modern, and clean interface.
- Shows a preview of the scanned and cropped image.
- Displays structured data clearly on the screen.
- Handles error states gracefully (e.g., invalid scans, no data found).

## Core Algorithms (Implemented Manually)
- **Card Parser (`parseCard`):** Handles different card number formats, varying spacing, and detects multiple expiry date formats (like `12/25`, `12-25`, `1225`). Ignores invalid numbers.
- **Passbook Parser (`parsePassbook`):** Navigates noisy text to extract the correct account number, detects IFSC patterns, and attempts to extract names based on context.
- **Luhn Algorithm (`isValidCard`):** Validates the extracted card number mathematically.

## Technical Details & Architecture
- **Architecture:** Feature-first Clean Architecture using the Bloc pattern.
- **State Management:** `flutter_bloc` using Cubit for state control.
- **Dependency Injection:** `get_it` for locator and UseCase injection.
- **Routing:** `go_router` for declarative navigation.
- **OCR Engine:** `google_mlkit_text_recognition` for raw text extraction. No parsing library was used.
- **Image Handling:** `image_picker` for capturing/uploading and `image_cropper` for cropping and rotating.
- **Testing:** Unit tests have been written for core algorithms (`CardParser`, `PassbookParser`, and `Luhn Validator`) to ensure data accuracy.

## Steps to Run the Project
1. Ensure Flutter is installed and set up correctly. (SDK version: `^3.11.0-200.1.beta` or compatible).
2. Clone the repository and navigate to the project root.
3. Run `flutter pub get` to fetch dependencies.
4. For iOS: Navigate to the `ios` directory and run `pod install`. Ensure you have the required camera and photo library usage descriptions in `Info.plist`.
5. Run the app on an emulator or physical device using:
   ```bash
   flutter run
   ```

## Running Tests
Unit tests cover the core parsing algorithms (Card, Passbook, and Luhn validation).
To run the tests, execute:
```bash
flutter test
```

## Assumptions & Design Decisions
- `image_picker` + `image_cropper` are used instead of a live camera stream. Capturing a still frame, cropping, and rotating yields significantly better results for OCR compared to analyzing blurry video frames.
- No backend API is used; all text recognition and parsing happen on-device to adhere to the requirements.
- Due to time constraints (3-4 hours limit), the focus was strictly on building robust algorithms, state management, and ensuring correct extraction of noisy data over complex UI animations.
