import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../models/pawfectcare_models.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';

class VetAppointmentCalendarScreen extends StatefulWidget {
  const VetAppointmentCalendarScreen({super.key});

  @override
  State<VetAppointmentCalendarScreen> createState() =>
      _VetAppointmentCalendarScreenState();
}

class _VetAppointmentCalendarScreenState
    extends State<VetAppointmentCalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
  }

  List<Appointment> _getAppointmentsForDay(
    DateTime day,
    List<Appointment> all,
  ) {
    return all.where((appt) => isSameDay(appt.dateTime, day)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final vetId = context.read<AuthService>().currentUser?.uid ?? '';
    final firestore = FirestoreService();

    return Scaffold(
      appBar: AppBar(title: const Text('Schedule Calendar')),
      body: StreamBuilder<List<Appointment>>(
        stream: firestore.watchAppointmentsForVet(vetId),
        builder: (context, snapshot) {
          final appointments = snapshot.data ?? [];
          final selectedAppointments = _getAppointmentsForDay(
            _selectedDay ?? DateTime.now(),
            appointments,
          );

          return Column(
            children: [
              TableCalendar(
                firstDay: DateTime.now().subtract(const Duration(days: 365)),
                lastDay: DateTime.now().add(const Duration(days: 365)),
                focusedDay: _focusedDay,
                calendarFormat: _calendarFormat,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                },
                onFormatChanged: (format) {
                  setState(() => _calendarFormat = format);
                },
                onPageChanged: (focusedDay) {
                  _focusedDay = focusedDay;
                },
                eventLoader: (day) => _getAppointmentsForDay(day, appointments),
                calendarStyle: CalendarStyle(
                  todayDecoration: BoxDecoration(
                    color: AppTheme.primaryDark.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  selectedDecoration: const BoxDecoration(
                    color: AppTheme.primaryDark,
                    shape: BoxShape.circle,
                  ),
                  markerDecoration: const BoxDecoration(
                    color: AppTheme.primaryDark,
                    shape: BoxShape.circle,
                  ),
                  markerSize: 8,
                  markersMaxCount: 3,
                  outsideDaysVisible: false,
                ),
                headerStyle: const HeaderStyle(
                  formatButtonVisible: true,
                  titleCentered: true,
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: selectedAppointments.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.event_busy,
                              size: 48,
                              color: AppTheme.textLight.withValues(alpha: 0.4),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No appointments on this day',
                              style: AppTheme.sora(
                                fontSize: 14,
                                color: AppTheme.textLight,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: selectedAppointments.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final appt = selectedAppointments[index];
                          final time = appt.dateTime;
                          final timeStr =
                              '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
                          final color = appt.status.toLowerCase() == 'confirmed' ||
                                  appt.status.toLowerCase() == 'completed'
                              ? AppTheme.primaryDark
                              : const Color(0xFFC07800);

                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: color.withValues(alpha: 0.1),
                                child: Icon(Icons.pets, color: color, size: 20),
                              ),
                              title: Text(
                                '$timeStr — ${appt.reason.isEmpty ? 'Vet Visit' : appt.reason}',
                                style: AppTheme.sora(fontWeight: FontWeight.w600),
                              ),
                              subtitle: Text(
                                'Status: ${appt.status}',
                                style: AppTheme.sora(
                                  fontSize: 12,
                                  color: color,
                                ),
                              ),
                              trailing: Icon(
                                Icons.chevron_right,
                                color: AppTheme.textLight.withValues(alpha: 0.5),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
