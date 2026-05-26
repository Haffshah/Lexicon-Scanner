import 'package:contact_scanner/framework/repository/scanner/model/scanned_contact_model.dart';
import 'package:contact_scanner/framework/repository/scanner/scanner_repository.dart';
import 'package:contact_scanner/framework/utility/api_result.dart';
import 'package:contact_scanner/framework/utility/app_logger.dart';
import 'package:contact_scanner/framework/utility/ui_state.dart';
import 'package:flutter/material.dart';

class ScannerController extends ChangeNotifier {
  final ScannerRepository _repository;

  ScannerController({required ScannerRepository repository})
      : _repository = repository;

  // ─── State ────────────────────────────────────────────────────────────────────
  UIState<ScannedContactModel> _scanState = const UIState();
  UIState<ScannedContactModel> get scanState => _scanState;

  bool _isProcessing = false;
  bool get isProcessing => _isProcessing;

  String _statusMessage = 'Align card inside frame & shoot';
  String get statusMessage => _statusMessage;

  // ─── Actions ──────────────────────────────────────────────────────────────────

  /// Sends a captured image (as bytes) to Gemini for contact extraction.
  Future<void> analyzeBusinessCard(List<int> imageBytes) async {
    _setProcessing(true, 'Extracting fields with Gemini...');
    _scanState = _scanState.loading;
    notifyListeners();

    final ApiResult<ScannedContactModel> result =
        await _repository.analyzeCard(imageBytes);

    result.when(
      success: (data) {
        _scanState = _scanState.success(data);
        _statusMessage = 'Extraction complete';
      },
      failure: (message, _) {
        _scanState = _scanState.failure(message);
        _statusMessage = 'Error: $message';
        AppLogger.e('analyzeBusinessCard failed', error: message);
      },
    );

    _setProcessing(false, _statusMessage);
  }

  /// Clears the current scan result and resets to idle.
  void resetScan() {
    _scanState = const UIState();
    _statusMessage = 'Align card inside frame & shoot';
    notifyListeners();
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────────
  void _setProcessing(bool value, String message) {
    _isProcessing = value;
    _statusMessage = message;
    notifyListeners();
  }
}
