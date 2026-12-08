import 'package:flutter/material.dart';

import 'services/gemini_service.dart';

class GeminiQaPage extends StatefulWidget {
  const GeminiQaPage({super.key});

  @override
  State<GeminiQaPage> createState() => _GeminiQaPageState();
}

class _GeminiQaPageState extends State<GeminiQaPage> {
  final GeminiService _geminiService = GeminiService();
  final TextEditingController _questionController = TextEditingController();

  String _answer = '';
  bool _isLoading = false;

  Future<void> _askQuestion() async {
    final question = _questionController.text.trim();

    if (question.isEmpty || _isLoading) {
      return;
    }

    setState(() {
      _isLoading = true;
      _answer = '';
    });

    try {
      final answer = await _geminiService.askQuestion(question);

      if (!mounted) return;

      setState(() {
        _answer = answer;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _answer = 'Error: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gemini Q&A')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _questionController,
              decoration: const InputDecoration(
                labelText: 'Ask Gemini a question',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _isLoading ? null : _askQuestion,
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Ask Gemini'),
            ),
            const SizedBox(height: 20),
            const Text(
              'Gemini Response',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  _answer.isEmpty ? 'Your answer will appear here.' : _answer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
