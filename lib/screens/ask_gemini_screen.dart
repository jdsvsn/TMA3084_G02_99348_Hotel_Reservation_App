import 'package:flutter/material.dart';

import '../services/app_scope.dart';
import '../theme.dart';

/// Ask Gemini a question about your stay.
class AskGeminiScreen extends StatefulWidget {
  const AskGeminiScreen({super.key});

  @override
  State<AskGeminiScreen> createState() => _AskGeminiScreenState();
}

class _AskGeminiScreenState extends State<AskGeminiScreen> {
  final _question = TextEditingController();
  String? _asked;
  String? _answer;
  bool _loading = false;

  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    final q = _question.text.trim();
    if (q.isEmpty) return;
    FocusScope.of(context).unfocus();
    _question.clear();
    setState(() {
      _asked = q;
      _answer = null;
      _loading = true;
    });
    String answer;
    try {
      answer = await AppScope.of(context).ai.ask(q);
    } catch (e) {
      answer = 'Gemini is not available right now. Please try again.';
      debugPrint('Gemini error: $e');
    }
    if (!mounted) return;
    setState(() {
      _answer = answer;
      _loading = false;
    });
  }

  Widget _bubble(String text, {required bool mine, Key? key}) => Align(
    alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
    child: Container(
      key: key,
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(14),
      constraints: const BoxConstraints(maxWidth: 320),
      decoration: BoxDecoration(
        color: mine ? AppColors.navy : Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: TextStyle(color: mine ? Colors.white : AppColors.navy),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ask Gemini')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_asked == null)
                  const Text(
                    'Ask anything about your stay, for example: '
                    '"What should I pack for 3 nights in Kuching?"',
                    style: TextStyle(color: AppColors.indigo),
                  ),
                if (_asked != null)
                  _bubble(_asked!, mine: true, key: const Key('askedBubble')),
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                if (_answer != null)
                  _bubble(
                    _answer!,
                    mine: false,
                    key: const Key('answerBubble'),
                  ),
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('questionField'),
                      controller: _question,
                      decoration: const InputDecoration(
                        hintText: 'Type your question',
                      ),
                      onSubmitted: (_) => _ask(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    key: const Key('askButton'),
                    tooltip: 'Send to Gemini',
                    onPressed: _loading ? null : _ask,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
