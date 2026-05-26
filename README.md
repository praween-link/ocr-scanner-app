# OCR Scanner Application

This application allows users to scan physical credit/debit cards and bank passbooks using OCR and extracts relevant details using custom parsing logic.

## Features
- **Card Scanner:** Scans credit/debit cards and extracts the Card Number, Expiry Date, and Card Holder Name. Masks the card number for security. Validates using Luhn Algorithm.
- **Passbook Scanner:** Scans bank passbooks to extract Account Holder Name, Account Number, and IFSC Code.
- Clean Architecture (Feature-first Flutter Bloc approach).

## Steps to run the project
1. Ensure Flutter is installed and set up correctly. (SDK version: `^3.11.0-200.1.beta` or compatible).
2. Run `flutter pub get` to fetch the dependencies.
3. For iOS: Navigate to the `ios` directory and run `pod install` (if you plan to run on iOS). Ensure you add `NSCameraUsageDescription` and `NSPhotoLibraryUsageDescription` in `Info.plist` if needed by `image_picker`.
4. Run the app on an emulator or physical device using:
   ```bash
   flutter run
   ```
5. To run the tests, execute:
   ```bash
   flutter test
   ```

## Libraries Used
- **google_mlkit_text_recognition:** For on-device Optical Character Recognition (OCR) to extract raw text from images.
- **image_picker:** To capture images using the device camera or select from the gallery.
- **flutter_bloc:** For state management using the Cubit pattern.
- **get_it:** For dependency injection.
- **go_router:** For declarative navigation and routing.
- **equatable:** For value-based state comparison in Bloc/Cubit.

## Assumptions Made
- The app uses `image_picker` to take photos instead of a live camera feed. This fulfills the "Open camera and scan" requirement while being stable across devices.
- No backend API is used. All parsing is done locally on the device as per the prompt requirements.
- The Luhn validation expects card numbers between 13 to 19 digits.
- Custom parsers use heuristics to identify fields. e.g. IFSC code has a strict regex format (`^[A-Z]{4}0[A-Z0-9]{6}$`), while names are extracted based on capitalizations and context.
- The assignment mentioned "Do not use backend services". Therefore, `dio` was not included even though the architectural guide mentioned it as standard.

## What was skipped and why
- **Complex UI Animations:** Skipped to focus on the core algorithms, state management, and project architecture within the time limit.
- **Live Camera OCR (Streaming):** Skipped using the `camera` plugin with live frame analysis in favor of `image_picker` to ensure stability, handle noisy data better (capturing a still image is often clearer than a blurry moving frame), and to adhere to a 3-4 hours time constraint.
- **Extensive UI Testing:** Focus was placed on domain logic tests (Card, Passbook, Luhn) which carry 40% weight, over widget tests which can be brittle without a fully finalized design.
