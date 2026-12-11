import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

// The key is passed in at run time, never written in the code:
//   flutter run --dart-define=AI_API_KEY=your_key_here
// or (VS Code F5) from the git-ignored file dart_defines.json.
const _apiKey = String.fromEnvironment('AI_API_KEY');

// Gemini model name. Can be changed without editing code:
//   flutter run --dart-define=AI_MODEL=gemini-3.5-flash-lite
const _model =
    String.fromEnvironment('AI_MODEL', defaultValue: 'gemini-3.8-flash');

class AiService {
  static const _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models';

  /// True when an API key was passed in with --dart-define.
  static bool get hasKey => _apiKey.isNotEmpty;

  Future<String> ask(String prompt) async {
    if (!hasKey) {
      throw Exception('No API key. Run the app with '
          '--dart-define=AI_API_KEY=your_key_here');
    }

    final http.Response response;
    try {
      response = await http
          .post(
            Uri.parse('$_baseUrl/$_model:generateContent'),
            headers: {
              'Content-Type': 'application/json',
              'x-goog-api-key': _apiKey,
            },
            body: jsonEncode({
              'contents': [
                {
                  'parts': [
                    {'text': prompt}
                  ]
                }
              ],
            }),
          )
          .timeout(const Duration(seconds: 30)); // LLMs are slower than /posts
    } on TimeoutException {
      throw Exception('The AI did not answer in 30 seconds. Try again.');
    } on http.ClientException {
      // No network (airplane mode, no Wi-Fi) or the host could not be reached.
      throw Exception('No internet connection. Check your network and retry.');
    }

    if (response.statusCode != 200) {
      throw Exception(_errorMessage(response));
    }

    // Answer path: candidates[0].content.parts[*].text
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = data['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) {
      final blockReason = data['promptFeedback']?['blockReason'];
      throw Exception(blockReason != null
          ? 'The prompt was blocked ($blockReason).'
          : 'The AI returned no answer.');
    }

    final candidate = candidates[0] as Map<String, dynamic>;
    final parts = candidate['content']?['parts'] as List<dynamic>? ?? [];
    // The answer may be split over several parts: join all text parts.
    final text = parts
        .map((p) => (p as Map<String, dynamic>)['text'])
        .whereType<String>()
        .join();

    if (text.trim().isEmpty) {
      final reason = candidate['finishReason'] ?? 'unknown';
      throw Exception('The AI returned no text (finish reason: $reason).');
    }
    return text;
  }

  String _errorMessage(http.Response response) {
    // Gemini errors look like {"error": {"message": "..."}}.
    String? detail;
    try {
      detail = jsonDecode(response.body)['error']?['message'] as String?;
    } catch (_) {
      // Body was not JSON; fall back to the status code only.
    }

    final hint = switch (response.statusCode) {
      400 => 'Bad request. Check the API key and the model name ($_model).',
      401 => 'API key not accepted. Check the key in dart_defines.json.',
      403 => 'Access denied. The API key is invalid or not allowed.',
      404 => 'Model "$_model" was not found.',
      429 => 'Too many requests or free-tier quota used up. Wait and retry.',
      500 || 503 => 'Gemini is busy right now. Try again in a minute, '
          'or run with another AI_MODEL.',
      _ => 'Request failed.',
    };
    return '$hint (${response.statusCode})'
        '${detail != null ? '\n$detail' : ''}';
  }
}
