import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/extensions/theme_extension.dart';

class ScannerHomeScreen extends StatelessWidget {
  const ScannerHomeScreen({super.key});

  Future<void> _pickImage(
    BuildContext context,
    ImageSource source,
    bool isCard,
  ) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile != null && context.mounted) {
      final primaryColor = context.theme.primaryColor;
      final croppedFile = await ImageCropper().cropImage(
        sourcePath: pickedFile.path,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop & Rotate',
            toolbarColor: primaryColor,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.original,
            lockAspectRatio: false,
          ),
          IOSUiSettings(title: 'Crop & Rotate'),
        ],
      );

      if (croppedFile != null && context.mounted) {
        context.push(
          '/result',
          extra: {'imagePath': croppedFile.path, 'isCard': isCard},
        );
      }
    }
  }

  void _showImageSourceDialog(BuildContext context, bool isCard) {
    showModalBottomSheet(
      context: context,
      builder: (dialogContext) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take a photo'),
              onTap: () {
                Navigator.pop(dialogContext);
                _pickImage(context, ImageSource.camera, isCard);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from gallery'),
              onTap: () {
                Navigator.pop(dialogContext);
                _pickImage(context, ImageSource.gallery, isCard);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('OCR Scanner'), centerTitle: true),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Select an option to scan',
                style: context.text.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              _ScannerOptionCard(
                title: 'Scan Card',
                subtitle: 'Credit or Debit Card',
                icon: Icons.credit_card,
                onTap: () => _showImageSourceDialog(context, true),
              ),
              const SizedBox(height: 24),
              _ScannerOptionCard(
                title: 'Scan Passbook',
                subtitle: 'Bank Passbook or Document',
                icon: Icons.account_balance_wallet,
                onTap: () => _showImageSourceDialog(context, false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScannerOptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _ScannerOptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: context.theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.theme.primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 32, color: context.theme.primaryColor),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.text.titleMedium?.bold),
                  const SizedBox(height: 4),
                  Text(subtitle, style: context.text.bodyMedium),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: context.text.bodyMedium?.color,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}
