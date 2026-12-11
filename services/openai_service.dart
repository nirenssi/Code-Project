import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/assignment.dart';

class OpenAIService {
  static const _endpoint = 'https://api.openai.com/v1/responses';

  Future<String> generateStudySchedule({
    required List<Assignment> assignments,
    required double dailyHours,
  }) async {
    const apiKey = String.fromEnvironment('OPENAI_API_KEY',
        defaultValue:
            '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');
    const model = String.fromEnvironment(
      'OPENAI_MODEL',
      defaultValue: 'gpt-4.1-mini',
    );

    if (apiKey.isEmpty) {
      throw Exception(
        'OPENAI_API_KEY is missing. Run the app with --dart-define=OPENAI_API_KEY=YOUR_KEY.',
      );
    }

    final assignmentText = assignments.map((a) {
      final difficulty = switch (a.difficulty) {
        1 => 'Easy',
        2 => 'Medium',
        _ => 'Hard',
      };
      return '- ${a.title}; due ${a.dueDate.toLocal().toIso8601String().split('T').first}; '
          '$difficulty; estimated ${a.estimatedHours} hours';
    }).join('\n');

    final prompt = '''
You are a study planning assistant for a college student.
Create a realistic study schedule from the assignments below.
The student has about $dailyHours hours available per day.
Prioritize earlier deadlines and harder work, split large tasks into smaller sessions,
include review time when useful, and do not schedule more than the available daily hours.
Return plain text with day/date headings and short bullet points. Do not claim that the
schedule guarantees academic success.

Assignments:
$assignmentText
''';

    final response = await http.post(
      Uri.parse(_endpoint),
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'model': model,
        'input': prompt,
      }),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'AI request failed (${response.statusCode}). Check your API key and model.',
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final outputText = _extractOutputText(data);
    if (outputText.trim().isEmpty) {
      throw Exception('The AI returned an empty schedule.');
    }
    return outputText.trim();
  }

  String _extractOutputText(Map<String, dynamic> data) {
    final direct = data['output_text'];
    if (direct is String) return direct;

    final output = data['output'];
    if (output is List) {
      final buffer = StringBuffer();
      for (final item in output) {
        if (item is Map<String, dynamic>) {
          final content = item['content'];
          if (content is List) {
            for (final part in content) {
              if (part is Map<String, dynamic> && part['text'] is String) {
                buffer.writeln(part['text']);
              }
            }
          }
        }
      }
      return buffer.toString();
    }
    return '';
  }
}
