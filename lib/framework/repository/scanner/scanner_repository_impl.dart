import 'dart:convert';
import 'dart:typed_data';
import 'package:contact_scanner/framework/repository/scanner/model/scanned_contact_model.dart';
import 'package:contact_scanner/framework/repository/scanner/scanner_repository.dart';
import 'package:contact_scanner/framework/utility/api_result.dart';
import 'package:contact_scanner/framework/utility/app_logger.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:http/http.dart' as http;

class ScannerRepositoryImpl implements ScannerRepository {
  final bool _useSecureProxyBackend;
  final String _backendUrl;

  ScannerRepositoryImpl({
    bool useSecureProxyBackend = false,
    String backendUrl = 'https://YOUR_BACKEND_URL/api/scan-card',
  })  : _useSecureProxyBackend = useSecureProxyBackend,
        _backendUrl = backendUrl;

  @override
  Future<ApiResult<ScannedContactModel>> analyzeCard(List<int> imageBytes) async {
    try {
      if (_useSecureProxyBackend) {
        AppLogger.i('Analyzing card via Secure Backend Proxy');
        final String base64Image = base64Encode(imageBytes);
        final response = await http.post(
          Uri.parse(_backendUrl),
          headers: {'Content-Type': 'application/json'},
          body: json.encode({
            'image': 'data:image/jpeg;base64,$base64Image',
            'mimeType': 'image/jpeg'
          }),
        );

        if (response.statusCode == 200) {
          final resJson = json.decode(response.body);
          if (resJson['success'] == true && resJson['contact'] != null) {
            return ApiResult.success(
              ScannedContactModel.fromJson(resJson['contact']),
            );
          }
        }
        return ApiResult.failure(
          "Server Proxy returned code ${response.statusCode}: ${response.body}",
        );
      } else {
        AppLogger.i('Analyzing card via Direct Client Vertex AI');
        final model = FirebaseAI.googleAI().generativeModel(
          model: 'gemini-3.1-flash-lite',
          generationConfig: GenerationConfig(
            responseMimeType: 'application/json',
          ),
        );

        final content = [
          Content.multi([
            InlineDataPart('image/jpeg', Uint8List.fromList(imageBytes)),
            const TextPart(
              "You are an expert OCR and metadata extraction system. "
              "Analyze the physical business card shown in the image. "
              "Extract all available contact details and structure them into valid JSON: "
              "{\"name\": \"Full Name\", \"jobTitle\": \"Title\", \"company\": \"Company\", "
              "\"emails\": [\"email\"], \"phones\": [\"phone\"], \"websites\": [\"url\"], "
              "\"addresses\": [\"address\"], \"notes\": \"notes\"}",
            ),
          ])
        ];

        final response = await model.generateContent(content);
        final responseText = response.text;

        if (responseText != null) {
          String cleanedJson = responseText.trim();

          // Strip markdown code block wrapping if present
          if (cleanedJson.startsWith('```')) {
            final int firstLineEnd = cleanedJson.indexOf('\n');
            if (firstLineEnd != -1) {
              cleanedJson = cleanedJson.substring(firstLineEnd + 1);
            }
            if (cleanedJson.endsWith('```')) {
              cleanedJson = cleanedJson.substring(0, cleanedJson.length - 3);
            }
            cleanedJson = cleanedJson.trim();
          }

          // Clean substring between first { and last } as fallback
          final int jsonStartIndex = cleanedJson.indexOf('{');
          final int jsonEndIndex = cleanedJson.lastIndexOf('}');
          if (jsonStartIndex != -1 && jsonEndIndex != -1) {
            cleanedJson = cleanedJson.substring(jsonStartIndex, jsonEndIndex + 1);
          }

          // Clean trailing commas which cause Dart JSON decoder exceptions
          cleanedJson = cleanedJson.replaceAll(RegExp(r',\s*([\}\]])'), r'$1');

          try {
            final Map<String, dynamic> parsedJson = json.decode(cleanedJson.trim());
            return ApiResult.success(ScannedContactModel.fromJson(parsedJson));
          } catch (jsonError) {
            AppLogger.e('Failed to decode raw response: $responseText', error: jsonError);
            return ApiResult.failure('Extracted data structure was invalid: $jsonError');
          }
        } else {
          return const ApiResult.failure("Empty response from Vertex AI engine");
        }
      }
    } catch (e, stackTrace) {
      AppLogger.e('Error during card analysis', error: e, stackTrace: stackTrace);
      return ApiResult.failure(e.toString());
    }
  }
}
