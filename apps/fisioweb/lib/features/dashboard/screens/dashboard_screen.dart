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

  sf.CalendarDataSource _getCalendarDataSource(List<AppointmentDetailModel> appointmentDetails) {
    final List<sf.Appointment> sfAppointments = appointmentDetails.map((detail) {
      final endTime = detail.dateTime.add(const Duration(hours: 1));
      final textToShow = '${detail.dateTime.hour.toString().padLeft(2, '0')}:${detail.dateTime.minute.toString().padLeft(2, '0')} - ${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}\n${detail.therapistFullName}\n${detail.patientFullName}\n${detail.specialty}';
      return sf.Appointment(
        startTime: detail.dateTime,
        endTime: endTime,
        subject: textToShow,
        color: _getStatusColor(detail.status),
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
    final todayAppointmentDetails = ref.watch(todayAppointmentDetailsProvider);
    final weekAppointmentDetails = ref.watch(weekAppointmentDetailsProvider);

    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AppText('Dashboard',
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
                          AppText('${todayAppointmentDetails.length}',
                              style: AppTextStyle.titleMedium,
                              color: colorScheme.primary,
                              fontWeight: AppFontWeight.bold),
                          const SizedBox(height: AppSpacing.xs),
                          const AppText('Citas hoy',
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
                          AppText('${weekAppointmentDetails.length}',
                              style: AppTextStyle.titleMedium,
                              color: colorScheme.primary,
                              fontWeight: AppFontWeight.bold),
                          const SizedBox(height: AppSpacing.xs),
                          const AppText('Citas esta semana',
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
                          const AppText('Ingresados este mes',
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
                          const AppText('Pendientes',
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
              _buildAppointmentsTable(
                context,
                todayAppointmentDetails,
              ),
              const SizedBox(height: AppSpacing.lg),
              const AppText('Vista semanal',
                  style: AppTextStyle.titleLarge,
                  fontWeight: AppFontWeight.bold),
              const SizedBox(height: AppSpacing.lg),
              // Calendario semanal
              Builder(
                builder: (context) {
                  final appointmentDetails = ref.watch(therapistAppointmentDetailsProvider);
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
                              dataSource: _getCalendarDataSource(appointmentDetails),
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
                              timeSlotViewSettings: const sf.TimeSlotViewSettings(
                                timeIntervalHeight: 60,
                                timeFormat: 'HH:mm',
                                dayFormat: 'EEE',
                                timeInterval: Duration(minutes: 30),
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
    List<AppointmentDetailModel> appointmentDetails,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    if (appointmentDetails.isEmpty) {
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
                  rows: appointmentDetails.map((detail) {
                    final timeStr =
                        '${detail.dateTime.hour.toString().padLeft(2, '0')}:${detail.dateTime.minute.toString().padLeft(2, '0')}';
                    final isEven = appointmentDetails.indexOf(detail) % 2 == 0;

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
                            detail.patientFullName,
                            style: AppTextStyle.bodySmall)),
                        DataCell(AppText(detail.specialty,
                            style: AppTextStyle.bodySmall)),
                        DataCell(AppText(detail.status,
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
