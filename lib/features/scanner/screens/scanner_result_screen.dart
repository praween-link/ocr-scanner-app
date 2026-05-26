import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/extensions/theme_extension.dart';
import '../cubit/scanner_cubit.dart';
import '../cubit/scanner_state.dart';
import '../../../widgets/primary_button.dart';
import 'package:go_router/go_router.dart';

class ScannerResultScreen extends StatelessWidget {
  final String? imagePath;
  final bool isCard;

  const ScannerResultScreen({super.key, this.imagePath, required this.isCard});

  @override
  Widget build(BuildContext context) {
    if (imagePath == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('No image provided')),
      );
    }

    return BlocProvider(
      create: (context) {
        final cubit = ScannerCubit();
        if (isCard) {
          cubit.processCard(imagePath!);
        } else {
          cubit.processPassbook(imagePath!);
        }
        return cubit;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(isCard ? 'Card Details' : 'Passbook Details'),
          centerTitle: true,
        ),
        body: BlocBuilder<ScannerCubit, ScannerState>(
          builder: (context, state) {
            final isLoading = state is ScannerLoadingState || state is ScannerInitialState;
            return SingleChildScrollView(
              child: Column(
                children: [
                  _ImagePreview(imagePath: imagePath!, isScanning: isLoading),
                  const SizedBox(height: 24),
                  if (isLoading)
                    const Center(
                      child: Column(
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16),
                          Text('Extracting data...'),
                        ],
                      ),
                    )
                  else if (state is ScannerFailureState)
                    _ErrorView(message: state.message, rawText: state.rawText)
                  else if (state is ScannerSuccessState)
                    _DataView(state: state),
                  const SizedBox(height: 48),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ImagePreview extends StatefulWidget {
  final String imagePath;
  final bool isScanning;

  const _ImagePreview({required this.imagePath, this.isScanning = false});

  @override
  State<_ImagePreview> createState() => _ImagePreviewState();
}

class _ImagePreviewState extends State<_ImagePreview> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    if (widget.isScanning) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant _ImagePreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isScanning && !oldWidget.isScanning) {
      _controller.repeat(reverse: true);
    } else if (!widget.isScanning && oldWidget.isScanning) {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 250,
      decoration: BoxDecoration(
        color: Colors.black12,
        image: DecorationImage(
          image: FileImage(File(widget.imagePath)),
          fit: BoxFit.cover,
        ),
      ),
      child: widget.isScanning
          ? AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Stack(
                  children: [
                    Positioned(
                      top: _controller.value * 248, // 250 - 2 for line height
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 2,
                        decoration: BoxDecoration(
                          color: context.theme.primaryColor,
                          boxShadow: [
                            BoxShadow(
                              color: context.theme.primaryColor.withOpacity(0.8),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            )
          : null,
    );
  }
}

void _showRawDataDialog(BuildContext context, String? rawText) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Raw Scanned Text'),
      content: SingleChildScrollView(
        child: Text(rawText ?? 'No text was extracted by the OCR.'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}

class _ErrorView extends StatelessWidget {
  final String message;
  final String? rawText;

  const _ErrorView({required this.message, this.rawText});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 48),
          const SizedBox(height: 16),
          Text(
            'Scanning Failed',
            style: context.text.titleLarge?.copyWith(color: Colors.red),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: context.text.bodyMedium,
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Try Again',
            onPressed: () => context.pop(),
          ),
          if (rawText != null) ...[
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => _showRawDataDialog(context, rawText),
              child: const Text('View Raw Scanned Text'),
            ),
          ],
        ],
      ),
    );
  }
}

class _DataView extends StatelessWidget {
  final ScannerSuccessState state;

  const _DataView({required this.state});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 48),
          const SizedBox(height: 16),
          Text(
            'Scanning Successful',
            style: context.text.titleLarge?.copyWith(color: Colors.green),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'The document has been successfully processed.',
            style: context.text.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          Text('Extracted Information', style: context.text.titleLarge?.bold),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: context.theme.dividerColor.withOpacity(0.2)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (state.isCard && state.cardDetails != null) ...[
                  _InfoRow(label: 'Card Number', value: state.cardDetails!.maskedCardNumber),
                  const Divider(),
                  _InfoRow(label: 'Expiry Date', value: state.cardDetails!.expiryDate ?? 'Not found'),
                  const Divider(),
                  _InfoRow(label: 'Card Holder', value: state.cardDetails!.cardHolderName ?? 'Not found'),
                ] else if (!state.isCard && state.bankDetails != null) ...[
                  _InfoRow(label: 'Account Number', value: state.bankDetails!.maskedAccountNumber),
                  const Divider(),
                  _InfoRow(label: 'IFSC Code', value: state.bankDetails!.maskedIfscCode),
                  const Divider(),
                  _InfoRow(label: 'Account Holder', value: state.bankDetails!.accountHolderName ?? 'Not found'),
                ]
              ],
            ),
          ),
          const SizedBox(height: 32),
          PrimaryButton(
            label: 'Done',
            onPressed: () => context.pop(),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => _showRawDataDialog(context, state.rawText),
            child: const Text('View Raw Scanned Text'),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: context.text.bodyMedium),
          const SizedBox(height: 4),
          Text(value, style: context.text.titleMedium?.w600),
        ],
      ),
    );
  }
}
