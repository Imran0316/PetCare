import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';

class VetAvailabilityScreen extends StatefulWidget {
  const VetAvailabilityScreen({super.key});

  @override
  State<VetAvailabilityScreen> createState() => _VetAvailabilityScreenState();
}

class _VetAvailabilityScreenState extends State<VetAvailabilityScreen> {
  // Default availability: Mon-Fri 9AM-5PM
  final Map<String, bool> _dayEnabled = {
    'Monday': true,
    'Tuesday': true,
    'Wednesday': true,
    'Thursday': true,
    'Friday': true,
    'Saturday': false,
    'Sunday': false,
  };

  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 17, minute: 0);
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final vetId = context.read<AuthService>().currentUser?.uid ?? '';
    final firestore = FirestoreService();

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Availability')),
      body: StreamBuilder<Map<String, dynamic>?>(
        stream: firestore.watchVetAvailability(vetId),
        builder: (context, snapshot) {
          final data = snapshot.data;

          // Load saved data on first build
          if (data != null && !_isLoading) {
            final days = data['availableDays'] as Map<String, dynamic>?;
            if (days != null) {
              for (final entry in days.entries) {
                _dayEnabled[entry.key] = entry.value as bool;
              }
            }
            final start = data['startTime'] as String?;
            final end = data['endTime'] as String?;
            if (start != null) {
              final parts = start.split(':');
              _startTime = TimeOfDay(
                hour: int.parse(parts[0]),
                minute: int.parse(parts[1]),
              );
            }
            if (end != null) {
              final parts = end.split(':');
              _endTime = TimeOfDay(
                hour: int.parse(parts[0]),
                minute: int.parse(parts[1]),
              );
            }
          }

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                'Your availability',
                style: AppTheme.sora(fontSize: 24, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                'Set the days and times when you are available for appointments.',
                style: AppTheme.sora(fontSize: 13, color: AppTheme.textLight),
              ),
              const SizedBox(height: 28),

              // Days of the week
              Text(
                'Available Days',
                style: AppTheme.sora(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _dayEnabled.keys.map((day) {
                  final enabled = _dayEnabled[day]!;
                  return FilterChip(
                    label: Text(day.substring(0, 3)),
                    selected: enabled,
                    onSelected: (selected) {
                      setState(() => _dayEnabled[day] = selected);
                    },
                    selectedColor: AppTheme.primaryDark,
                    checkmarkColor: Colors.white,
                    labelStyle: AppTheme.sora(
                      color: enabled ? Colors.white : AppTheme.textDark,
                      fontWeight: FontWeight.w500,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 28),

              // Time range
              Text(
                'Available Hours',
                style: AppTheme.sora(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _TimePickerButton(
                      label: 'Start',
                      time: _startTime,
                      onTap: () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: _startTime,
                        );
                        if (time != null && mounted) {
                          setState(() => _startTime = time);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'to',
                    style: AppTheme.sora(
                      fontSize: 14,
                      color: AppTheme.textLight,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _TimePickerButton(
                      label: 'End',
                      time: _endTime,
                      onTap: () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: _endTime,
                        );
                        if (time != null && mounted) {
                          setState(() => _endTime = time);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Save button
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveAvailability,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryDark,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Text(
                          'Save Availability',
                          style: AppTheme.sora(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _saveAvailability() async {
    setState(() => _isLoading = true);
    final vetId = context.read<AuthService>().currentUser?.uid ?? '';
    final firestore = FirestoreService();

    final startTimeStr =
        '${_startTime.hour.toString().padLeft(2, '0')}:${_startTime.minute.toString().padLeft(2, '0')}';
    final endTimeStr =
        '${_endTime.hour.toString().padLeft(2, '0')}:${_endTime.minute.toString().padLeft(2, '0')}';

    await firestore.saveVetAvailability(
      vetId: vetId,
      availableDays: _dayEnabled,
      startTime: startTimeStr,
      endTime: endTimeStr,
    );

    if (mounted) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Availability saved successfully.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}

class _TimePickerButton extends StatelessWidget {
  const _TimePickerButton({
    required this.label,
    required this.time,
    required this.onTap,
  });

  final String label;
  final TimeOfDay time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final timeStr = time.format(context);
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: const Icon(Icons.schedule_outlined, size: 18),
      label: Text('$label: $timeStr'),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        foregroundColor: AppTheme.primaryDark,
        textStyle: AppTheme.sora(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    );
  }
}
