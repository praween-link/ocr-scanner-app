import 'package:equatable/equatable.dart';
import '../domain/entities/card_details.dart';
import '../domain/entities/bank_details.dart';

abstract class ScannerState extends Equatable {
  const ScannerState();

  @override
  List<Object?> get props => [];
}

class ScannerInitialState extends ScannerState {}

class ScannerLoadingState extends ScannerState {}

class ScannerSuccessState extends ScannerState {
  final CardDetails? cardDetails;
  final BankDetails? bankDetails;
  final String imagePath;
  final bool isCard;
  final String rawText;

  const ScannerSuccessState({
    this.cardDetails,
    this.bankDetails,
    required this.imagePath,
    required this.isCard,
    required this.rawText,
  });

  @override
  List<Object?> get props => [cardDetails, bankDetails, imagePath, isCard, rawText];
}

class ScannerFailureState extends ScannerState {
  final String message;
  final String? rawText;

  const ScannerFailureState(this.message, {this.rawText});

  @override
  List<Object?> get props => [message, rawText];
}
