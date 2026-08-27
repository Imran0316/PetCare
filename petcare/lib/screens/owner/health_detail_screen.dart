import 'package:flutter/material.dart';

import '../../models/pawfectcare_models.dart';
import '../../theme/app_theme.dart';
import 'add_health_record_screen.dart';

class HealthDetailScreen extends StatelessWidget {
  const HealthDetailScreen({
    super.key,
    required this.pet,
    required this.records,
  });
  final Pet pet;
  final List<MedicalRecord> records;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('${pet.name} health')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const AddHealthRecordScreen())),
      icon: const Icon(Icons.add),
      label: const Text('Add record'),
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
      children: [
        _HealthSummary(pet: pet, records: records),
        const SizedBox(height: 24),
        Text(
          'Medical history',
          style: AppTheme.sora(fontSize: 19, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        if (records.isEmpty)
          const Text('No health records yet.')
        else
          ...records.map(
            (record) => Card(
              child: ListTile(
                leading: const Icon(
                  Icons.health_and_safety_outlined,
                  color: AppTheme.primaryDark,
                ),
                title: Text(record.recordType),
                subtitle: Text(
                  '${record.diagnosis}\n${record.treatmentNotes.isEmpty ? record.prescription : record.treatmentNotes}',
                ),
                isThreeLine: true,
                trailing: record.nextDueDate == null
                    ? null
                    : const Icon(Icons.notifications_active_outlined),
              ),
            ),
          ),
      ],
    ),
  );
}

class _HealthSummary extends StatelessWidget {
  const _HealthSummary({required this.pet, required this.records});
  final Pet pet;
  final List<MedicalRecord> records;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: AppTheme.primaryDark,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${pet.name} wellness',
          style: AppTheme.sora(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _SummaryValue(label: 'Records', value: '${records.length}'),
            _SummaryValue(
              label: 'Weight',
              value: pet.weightKg == null ? '--' : '${pet.weightKg} kg',
            ),
            _SummaryValue(
              label: 'Height',
              value: pet.heightCm == null ? '--' : '${pet.heightCm} cm',
            ),
          ],
        ),
      ],
    ),
  );
}

class _SummaryValue extends StatelessWidget {
  const _SummaryValue({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: AppTheme.sora(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: AppTheme.sora(
            fontSize: 11,
            color: Colors.white.withValues(alpha: 0.75),
          ),
        ),
      ],
    ),
  );
}
