import 'package:firebase_ai/firebase_ai.dart';

/// Sends a guest's question to a cloud AI model.
abstract class AiService {
  Future<String> ask(String question);
}

/// Gemini through Firebase AI Logic (Gemini Developer API).
///
/// No API key lives in the app: requests go through Firebase, and
/// App Check proves they come from this app.
class GeminiAiService implements AiService {
  static const modelName = 'gemini-3.8-flash';

  final GenerativeModel _model = FirebaseAI.googleAI().generativeModel(
    model: modelName,
    systemInstruction: Content.system(
      'You are the friendly assistant of Borneo Stays, a hotel booking app '
      'for guests near UNIMAS in Kota Samarahan, Sarawak. Answer in at most '
      '4 short sentences. Prices are in Malaysian Ringgit (RM).',
    ),
  );

  @override
  Future<String> ask(String question) async {
    final response = await _model.generateContent([Content.text(question)]);
    return response.text?.trim() ?? 'Sorry, I have no answer for that.';
  }
}
