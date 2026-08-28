import 'package:flutter/material.dart';

import '../../models/pawfectcare_models.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';

class AppointmentDetailScreen extends StatelessWidget {
  const AppointmentDetailScreen({super.key, required this.appointment});
  final Appointment appointment;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Visit details')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.primaryDark,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                appointment.reason.isEmpty
                    ? 'Veterinary visit'
                    : appointment.reason,
                style: AppTheme.sora(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                appointment.status.toUpperCase(),
                style: AppTheme.sora(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _DetailRow(
          icon: Icons.calendar_today_outlined,
          label: 'Date',
          value:
              '${appointment.dateTime.day}/${appointment.dateTime.month}/${appointment.dateTime.year}',
        ),
        _DetailRow(
          icon: Icons.schedule_outlined,
          label: 'Time',
          value:
              '${appointment.dateTime.hour.toString().padLeft(2, '0')}:${appointment.dateTime.minute.toString().padLeft(2, '0')}',
        ),
        // Resolve pet name
        _ResolvedNameRow(
          icon: Icons.pets_outlined,
          label: 'Pet',
          future: FirestoreService().watchPet(appointment.petId).first.then(
            (pet) => pet?.name ?? 'Unknown pet',
          ),
        ),
        // Resolve vet name
        _ResolvedNameRow(
          icon: Icons.medical_services_outlined,
          label: 'Veterinarian',
          future: _resolveVetName(appointment.vetId),
        ),
        _DetailRow(
          icon: Icons.notes_outlined,
          label: 'Medical concerns',
          value: appointment.notes.isEmpty ? 'None added' : appointment.notes,
        ),
      ],
    ),
  );

  Future<String> _resolveVetName(String vetId) async {
    try {
      final firestore = FirestoreService();
      final users = await firestore.watchVeterinarians().first;
      final vet = users.where((u) => u.uid == vetId).firstOrNull;
      return vet?.name ?? 'Unknown veterinarian';
    } catch (_) {
      return 'Unknown veterinarian';
    }
  }
}

class _ResolvedNameRow extends StatelessWidget {
  const _ResolvedNameRow({
    required this.icon,
    required this.label,
    required this.future,
  });

  final IconData icon;
  final String label;
  final Future<String> future;

  @override
  Widget build(BuildContext context) => FutureBuilder<String>(
    future: future,
    builder: (context, snapshot) {
      final name = snapshot.data ?? 'Loading...';
      return Card(
        child: ListTile(
          leading: Icon(icon, color: AppTheme.primaryDark),
          title: Text(
            label,
            style: AppTheme.sora(fontSize: 11, color: AppTheme.textLight),
          ),
          subtitle: Text(name, style: AppTheme.sora(fontWeight: FontWeight.w600)),
        ),
      );
    },
  );
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: Icon(icon, color: AppTheme.primaryDark),
      title: Text(
        label,
        style: AppTheme.sora(fontSize: 11, color: AppTheme.textLight),
      ),
      subtitle: Text(value, style: AppTheme.sora(fontWeight: FontWeight.w600)),
    ),
  );
}
