import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/pawfectcare_models.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';

class AddHealthRecordScreen extends StatefulWidget {
  const AddHealthRecordScreen({super.key});

  @override
  State<AddHealthRecordScreen> createState() => _AddHealthRecordScreenState();
}

class _AddHealthRecordScreenState extends State<AddHealthRecordScreen> {
  final _diagnosis = TextEditingController();
  final _prescription = TextEditingController();
  final _notes = TextEditingController();
  String? _petId;
  String _type = 'Vaccination';
  DateTime? _dueDate;
  bool _saving = false;

  @override
  void dispose() {
    _diagnosis.dispose();
    _prescription.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_petId == null || _diagnosis.text.trim().isEmpty) return;
    setState(() => _saving = true);
    try {
      await FirestoreService().saveMedicalRecord(
        MedicalRecord(
          recordId: '',
          petId: _petId!,
          vetId: '',
          visitDate: DateTime.now(),
          diagnosis: _diagnosis.text.trim(),
          prescription: _prescription.text.trim(),
          recordType: _type,
          nextDueDate: _dueDate,
          treatmentNotes: _notes.text.trim(),
        ),
      );
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ownerId = context.read<AuthService>().currentUser?.uid ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('Add health record')),
      body: StreamBuilder<List<Pet>>(
        stream: FirestoreService().watchPetsForUser(ownerId),
        builder: (context, snapshot) {
          final pets = snapshot.data ?? [];
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              DropdownButtonFormField<String>(
                initialValue: _petId,
                decoration: const InputDecoration(labelText: 'Pet'),
                items: pets
                    .map(
                      (pet) => DropdownMenuItem(
                        value: pet.petId,
                        child: Text(pet.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _petId = value),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _type,
                decoration: const InputDecoration(labelText: 'Record type'),
                items: const [
                  DropdownMenuItem(
                    value: 'Vaccination',
                    child: Text('Vaccination'),
                  ),
                  DropdownMenuItem(
                    value: 'Deworming',
                    child: Text('Deworming'),
                  ),
                  DropdownMenuItem(value: 'Allergy', child: Text('Allergy')),
                  DropdownMenuItem(value: 'General', child: Text('General')),
                ],
                onChanged: (value) => setState(() => _type = value ?? _type),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _diagnosis,
                decoration: const InputDecoration(labelText: 'Record details'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _prescription,
                decoration: const InputDecoration(
                  labelText: 'Medication or care plan',
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _notes,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Notes'),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () async {
                  final date = await showDatePicker(
                    context: context,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 730)),
                    initialDate: _dueDate ?? DateTime.now(),
                  );
                  if (date != null && mounted) setState(() => _dueDate = date);
                },
                icon: const Icon(Icons.notifications_active_outlined),
                label: Text(
                  _dueDate == null
                      ? 'Add next due date'
                      : 'Due ${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}',
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primaryDark,
                ),
                child: Text(_saving ? 'Saving...' : 'Save record'),
              ),
            ],
          );
        },
      ),
    );
  }
}
