import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/pawfectcare_models.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';

class RescheduleAppointmentScreen extends StatefulWidget {
  const RescheduleAppointmentScreen({super.key, required this.appointment});
  final Appointment appointment;

  @override
  State<RescheduleAppointmentScreen> createState() =>
      _RescheduleAppointmentScreenState();
}

class _RescheduleAppointmentScreenState
    extends State<RescheduleAppointmentScreen> {
  late DateTime _date;
  late TimeOfDay _time;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _date = widget.appointment.dateTime;
    _time = TimeOfDay.fromDateTime(widget.appointment.dateTime);
  }

  Future<void> _save() async {
    final date = DateTime(
      _date.year,
      _date.month,
      _date.day,
      _time.hour,
      _time.minute,
    );
    setState(() => _saving = true);
    try {
      await FirestoreService().saveAppointment(
        Appointment(
          appId: widget.appointment.appId,
          ownerId: widget.appointment.ownerId,
          vetId: widget.appointment.vetId,
          petId: widget.appointment.petId,
          dateTime: date,
          reason: widget.appointment.reason,
          status: 'pending',
          notes: widget.appointment.notes,
        ),
      );
      await FirestoreService().addNotification(
        userId: widget.appointment.vetId,
        sourceId: context.read<AuthService>().currentUser?.uid,
        title: 'Appointment rescheduled',
        body: 'An appointment needs your confirmation at the new time.',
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
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Reschedule appointment')),
    body: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.calendar_today_outlined),
            title: const Text('Date'),
            subtitle: Text('${_date.day}/${_date.month}/${_date.year}'),
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 365)),
                initialDate: _date.isBefore(DateTime.now())
                    ? DateTime.now()
                    : _date,
              );
              if (date != null && mounted) setState(() => _date = date);
            },
          ),
          ListTile(
            leading: const Icon(Icons.schedule_outlined),
            title: const Text('Time'),
            subtitle: Text(_time.format(context)),
            onTap: () async {
              final time = await showTimePicker(
                context: context,
                initialTime: _time,
              );
              if (time != null && mounted) setState(() => _time = time);
            },
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: const Icon(Icons.update),
            label: Text(_saving ? 'Saving...' : 'Request new time'),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.primaryDark,
            ),
          ),
        ],
      ),
    ),
  );
}
