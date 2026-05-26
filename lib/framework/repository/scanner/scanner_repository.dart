import 'package:contact_scanner/framework/repository/scanner/model/scanned_contact_model.dart';
import 'package:contact_scanner/framework/utility/api_result.dart';

/// Abstract interface for the scanner data source.
/// Concrete implementation (e.g. GeminiScannerRepository) can be swapped easily.
abstract class ScannerRepository {
  /// Sends [imageBytes] to the AI backend and returns extracted contact data.
  Future<ApiResult<ScannedContactModel>> analyzeCard(List<int> imageBytes);
}
