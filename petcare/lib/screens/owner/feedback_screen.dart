import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final _controller = TextEditingController();
  String _type = 'Suggestion';
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_controller.text.trim().isEmpty) return;
    setState(() => _saving = true);
    await FirestoreService().submitFeedback(
      userId: context.read<AuthService>().currentUser?.uid ?? '',
      type: _type,
      message: _controller.text.trim(),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    _controller.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Thanks. Your feedback was submitted.')),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Feedback')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        DropdownButtonFormField<String>(
          initialValue: _type,
          decoration: const InputDecoration(labelText: 'Feedback type'),
          items: const [
            DropdownMenuItem(value: 'Suggestion', child: Text('Suggestion')),
            DropdownMenuItem(value: 'Bug report', child: Text('Bug report')),
          ],
          onChanged: (value) => setState(() => _type = value ?? _type),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _controller,
          maxLines: 6,
          decoration: const InputDecoration(
            labelText: 'Your message',
            hintText: 'Tell us what would make PawfectCare better.',
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: _saving ? null : _submit,
          icon: const Icon(Icons.send_outlined),
          label: Text(_saving ? 'Submitting...' : 'Submit feedback'),
          style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryDark),
        ),
      ],
    ),
  );
}
