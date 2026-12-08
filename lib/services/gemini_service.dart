import 'package:firebase_ai/firebase_ai.dart';

class GeminiService {
  final GenerativeModel _model = FirebaseAI.googleAI().generativeModel(
    model: 'gemini-3.5-flash-lite',
  );

  Future<String> askQuestion(String question) async {
    final response = await _model.generateContent([Content.text(question)]);

    return response.text ?? 'Gemini did not return a response.';
  }
}
