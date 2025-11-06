import 'package:design_system/design_system.dart';
import 'package:supabase_client/supabase_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart' as sf;
import '../providers/dashboard_providers.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  late sf.CalendarController _calendarController;

  @override
  void initState() {
    super.initState();
    _calendarController = sf.CalendarController();
  }

  @override
  void dispose() {
    _calendarController.dispose();
    super.dispose();
  }

  sf.CalendarDataSource _getCalendarDataSource(List<AppointmentModel> appointments) {
    final List<sf.Appointment> sfAppointments = appointments.map((appointment) {
      final endTime = appointment.dateTime.add(const Duration(hours: 1));
      return sf.Appointment(
        startTime: appointment.dateTime,
        endTime: endTime,
        subject: appointment.specialty,
        color: _getStatusColor(appointment.status),
      );
    }).toList();

    return _AppointmentDataSource(sfAppointments);
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmada':
        return Colors.green;
      case 'pendiente':
        return Colors.orange;
      case 'cancelada':
        return Colors.red;
      case 'realizada':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final todayAppointments = ref.watch(todayAppointmentsProvider);
    final weekAppointments = ref.watch(weekAppointmentsProvider);
    final allAppointmentsAsync = ref.watch(therapistAppointmentsProvider);

    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppText('Dashboard',
                  style: AppTextStyle.titleLarge,
                  fontWeight: AppFontWeight.bold),
              const SizedBox(height: AppSpacing.lg),

              // Tarjetas de estadísticas
              Row(
                children: [
                  Expanded(
                    child: AppCard(
                      backgroundColor: colorScheme.surfaceContainerLowest,
                      borderRadius: AppSpacing.borderRadiusMd,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      borderColor: colorScheme.outlineVariant,
                      child: Column(
                        children: [
                          AppText('${todayAppointments.length}',
                              style: AppTextStyle.titleMedium,
                              color: colorScheme.primary,
                              fontWeight: AppFontWeight.bold),
                          const SizedBox(height: AppSpacing.xs),
                          AppText('Citas hoy',
                              style: AppTextStyle.bodyLarge,
                              fontWeight: AppFontWeight.bold,
                              textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: AppCard(
                      backgroundColor: colorScheme.surfaceContainerLowest,
                      borderRadius: AppSpacing.borderRadiusMd,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      borderColor: colorScheme.outlineVariant,
                      child: Column(
                        children: [
                          AppText('${weekAppointments.length}',
                              style: AppTextStyle.titleMedium,
                              color: colorScheme.primary,
                              fontWeight: AppFontWeight.bold),
                          const SizedBox(height: AppSpacing.xs),
                          AppText('Citas esta semana',
                              style: AppTextStyle.bodyLarge,
                              fontWeight: AppFontWeight.bold,
                              textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: AppCard(
                      backgroundColor: colorScheme.surfaceContainerLowest,
                      borderRadius: AppSpacing.borderRadiusMd,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      borderColor: colorScheme.outlineVariant,
                      child: Column(
                        children: [
                          AppText('0 €',
                              style: AppTextStyle.titleMedium,
                              color: colorScheme.primary,
                              fontWeight: AppFontWeight.bold),
                          const SizedBox(height: AppSpacing.xs),
                          AppText('Ingresados este mes',
                              style: AppTextStyle.bodyLarge,
                              fontWeight: AppFontWeight.bold,
                              textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: AppCard(
                      backgroundColor: colorScheme.surfaceContainerLowest,
                      borderRadius: AppSpacing.borderRadiusMd,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      borderColor: colorScheme.outlineVariant,
                      child: Column(
                        children: [
                          AppText('0 €',
                              style: AppTextStyle.titleMedium,
                              color: colorScheme.primary,
                              fontWeight: AppFontWeight.bold),
                          const SizedBox(height: AppSpacing.xs),
                          AppText('Pendientes',
                              style: AppTextStyle.bodyLarge,
                              fontWeight: AppFontWeight.bold,
                              textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              const AppText('Citas de hoy',
                  style: AppTextStyle.titleLarge,
                  fontWeight: AppFontWeight.bold),
              const SizedBox(height: AppSpacing.lg),
              // Tabla de citas de hoy
              allAppointmentsAsync.when(
                data: (appointments) {
                  final patients = ref.watch(therapistPatientsProvider);
                  return _buildAppointmentsTable(
                    context,
                    todayAppointments,
                    patients,
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => AppText(
                  'Error cargando citas: $error',
                  style: AppTextStyle.bodyMedium,
                  color: colorScheme.error,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const AppText('Vista semanal',
                  style: AppTextStyle.titleLarge,
                  fontWeight: AppFontWeight.bold),
              const SizedBox(height: AppSpacing.lg),
              // Calendario semanal
              allAppointmentsAsync.when(
                data: (appointments) {
                  // Usar todos los appointments para mostrar la semana completa
                  return AppCard(
                    backgroundColor: colorScheme.surfaceContainerLowest,
                    borderRadius: AppSpacing.borderRadiusMd,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    borderColor: colorScheme.outlineVariant,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            height: 500,
                            child: sf.SfCalendar(
                              controller: _calendarController,
                              view: sf.CalendarView.week,
                              dataSource: _getCalendarDataSource(appointments),
                              firstDayOfWeek: 1,
                              cellBorderColor: colorScheme.outlineVariant,
                              todayHighlightColor: colorScheme.primary,
                              todayTextStyle: TextStyle(
                                color: colorScheme.onPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                              showWeekNumber: true,
                              allowDragAndDrop: false,
                              allowViewNavigation: true,
                              allowAppointmentResize: false,
                              timeSlotViewSettings: sf.TimeSlotViewSettings(
                                timeIntervalHeight: 60,
                                timeFormat: 'HH:mm',
                                dayFormat: 'EEE',
                                timeInterval: const Duration(minutes: 30),
                                startHour: 8,
                                endHour: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => AppText(
                  'Error cargando calendario: $error',
                  style: AppTextStyle.bodyMedium,
                  color: colorScheme.error,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppointmentsTable(
    BuildContext context,
    List<AppointmentModel> appointments,
    List<PatientModel> patients,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    if (appointments.isEmpty) {
      return AppCard(
        backgroundColor: colorScheme.surfaceContainerLowest,
        borderRadius: AppSpacing.borderRadiusMd,
        padding: const EdgeInsets.all(AppSpacing.md),
        borderColor: colorScheme.outlineVariant,
        child: Center(
          child: AppText(
            'No hay citas para hoy',
            style: AppTextStyle.bodyLarge,
            color: colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
      );
    }

    return AppCard(
      backgroundColor: colorScheme.surfaceContainerLowest,
      borderRadius: AppSpacing.borderRadiusMd,
      padding: const EdgeInsets.all(AppSpacing.md),
      borderColor: colorScheme.outlineVariant,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  border: TableBorder.all(color: colorScheme.outlineVariant),
                  headingRowColor: MaterialStateProperty.all(colorScheme.primary),
                  columns: [
                    DataColumn(
                      label: AppText('Hora',
                          style: AppTextStyle.bodyMedium,
                          color: colorScheme.onPrimary),
                    ),
                    DataColumn(
                      label: AppText('Paciente',
                          style: AppTextStyle.bodyMedium,
                          color: colorScheme.onPrimary),
                    ),
                    DataColumn(
                      label: AppText('Especialidad',
                          style: AppTextStyle.bodyMedium,
                          color: colorScheme.onPrimary),
                    ),
                    DataColumn(
                      label: AppText('Estado',
                          style: AppTextStyle.bodyMedium,
                          color: colorScheme.onPrimary),
                    ),
                  ],
                  rows: appointments.map((appointment) {
                    final patient = patients.firstWhere(
                      (p) => p.id == appointment.pacientId,
                      orElse: () => PatientModel(
                        id: '',
                        name: 'N/A',
                        lastName: '',
                        email: '',
                        phone: '',
                        createdAt: DateTime.now(),
                        updatedAt: DateTime.now(),
                      ),
                    );
                    final timeStr =
                        '${appointment.dateTime.hour.toString().padLeft(2, '0')}:${appointment.dateTime.minute.toString().padLeft(2, '0')}';
                    final isEven = appointments.indexOf(appointment) % 2 == 0;

                    return DataRow(
                      color: MaterialStateProperty.all(
                        isEven
                            ? colorScheme.surfaceContainerLowest
                            : colorScheme.surfaceContainerLow,
                      ),
                      cells: [
                        DataCell(AppText(timeStr,
                            style: AppTextStyle.bodySmall)),
                        DataCell(AppText(
                            '${patient.name} ${patient.lastName}',
                            style: AppTextStyle.bodySmall)),
                        DataCell(AppText(appointment.specialty,
                            style: AppTextStyle.bodySmall)),
                        DataCell(AppText(appointment.status,
                            style: AppTextStyle.bodySmall)),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppointmentDataSource extends sf.CalendarDataSource {
  _AppointmentDataSource(List<sf.Appointment> source) {
    appointments = source;
  }
}
