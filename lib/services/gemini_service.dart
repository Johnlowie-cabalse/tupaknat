import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/chat_message.dart';


class GeminiService {
  static const String apiKey = '';
  static const String apiUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';


  static Future<String> sendMessage(
      List<ChatMessage> history, String systemPrompt) async {
    final response = await http.post(
      Uri.parse('$apiUrl?key=$apiKey'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'system_instruction': {
          'parts': [{'text': systemPrompt}]
        },
        'contents': history
            .map((m) => {
          'role': m.role,
          'parts': [{'text': m.text}]
        })
            .toList(),
      }),
    );


    final data = jsonDecode(response.body);
    return data['candidates'][0]['content']['parts'][0]['text'];
  }
}