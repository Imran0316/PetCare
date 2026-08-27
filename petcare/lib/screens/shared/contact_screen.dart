import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final _message = TextEditingController();
  String _type = 'Inquiry';
  bool _saving = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_message.text.trim().isEmpty) return;
    setState(() => _saving = true);
    await FirestoreService().submitContactRequest(
      userId: context.read<AuthService>().currentUser?.uid ?? '',
      type: _type,
      message: _message.text.trim(),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    _message.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Your request has been sent.')),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Contact PawfectCare')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'How can we help?',
          style: AppTheme.sora(fontSize: 24, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: _type,
          decoration: const InputDecoration(labelText: 'Request type'),
          items: const [
            DropdownMenuItem(value: 'Inquiry', child: Text('General inquiry')),
            DropdownMenuItem(
              value: 'Volunteer',
              child: Text('Volunteer sign-up'),
            ),
            DropdownMenuItem(value: 'Donation', child: Text('Donation intent')),
          ],
          onChanged: (value) => setState(() => _type = value ?? _type),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _message,
          maxLines: 6,
          decoration: const InputDecoration(
            labelText: 'Message',
            hintText: 'Tell us what you need or how you would like to help.',
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: _saving ? null : _submit,
          icon: const Icon(Icons.send_outlined),
          label: Text(_saving ? 'Sending...' : 'Send request'),
          style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryDark),
        ),
      ],
    ),
  );
}
