import 'package:material_ui/material_ui.dart';
import 'ai_service.dart';

class AskAiScreen extends StatefulWidget {
  const AskAiScreen({super.key});
  @override
  State<AskAiScreen> createState() => _AskAiScreenState();
}

class _AskAiScreenState extends State<AskAiScreen> {
  final _ai = AiService();
  final _controller = TextEditingController();
  Future<String>? _answerFuture; // null until the user presses Send
  String? _lastPrompt; // what Retry sends again
  bool _loading = false; // true while a request is running

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final prompt = _controller.text.trim();
    if (prompt.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Type a question first.')),
      );
      return;
    }
    FocusScope.of(context).unfocus(); // hide the keyboard
    _ask(prompt);
  }

  Future<void> _ask(String prompt) async {
    if (_loading) return; // no double sending
    // Like _refresh in PostListScreen: create the future in an event
    // handler, never inside build.
    final future = _ai.ask(prompt);
    setState(() {
      _loading = true;
      _lastPrompt = prompt;
      _answerFuture = future;
    });
    try {
      await future;
    } catch (_) {
      // The FutureBuilder shows the error; here we only wait for the end.
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ask AI')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!AiService.hasKey)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'No API key found.\n'
                    'Run the app with:\n'
                    'flutter run --dart-define=AI_API_KEY=your_key_here\n'
                    'or put the key in dart_defines.json and press F5.',
                  ),
                ),
              ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    enabled: AiService.hasKey && !_loading,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: const InputDecoration(
                      labelText: 'Your question',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  icon: const Icon(Icons.send),
                  tooltip: 'Send',
                  onPressed: AiService.hasKey && !_loading ? _send : null,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(child: _buildAnswer()),
          ],
        ),
      ),
    );
  }

  Widget _buildAnswer() {
    if (_answerFuture == null) {
      return const Center(child: Text('Ask a question to get an answer.'));
    }
    return FutureBuilder<String>(
      future: _answerFuture,
      builder: (context, snapshot) {
        // 1. Waiting
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        // 2. Error
        if (snapshot.hasError) {
          return Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(
                'Error: ${snapshot.error}',
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                // Retry the last prompt, even if the text field was changed.
                onPressed: _lastPrompt == null ? null : () => _ask(_lastPrompt!),
                child: const Text('Retry'),
              ),
            ]),
          );
        }
        // 3. Data
        return SingleChildScrollView(
          child: SelectableText(snapshot.data!),
        );
      },
    );
  }
}
