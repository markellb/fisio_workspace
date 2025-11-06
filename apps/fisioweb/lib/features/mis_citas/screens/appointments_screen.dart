import 'package:design_system/design_system.dart';
import 'package:supabase_client/supabase_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppointmentsScreen extends ConsumerStatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  ConsumerState<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends ConsumerState<AppointmentsScreen> {
  bool showUpcoming = true;


  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmada':
        return Colors.green;
      case 'pendiente':
        return Colors.orange;
      case 'cancelada':
        return Colors.red;
      case 'libre':
        return Colors.blue;
      case 'realizada':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final now = DateTime.now();

    PatientModel patient = ref.watch(patientNotifierProvider).first;
    String myID = patient.id;
    print('myID: $myID, ${patient.name}, ${patient.lastName}');

    List<AppointmentModel> appointments = ref
        .read(appointmentNotifierProvider.notifier)
        .getAppointmentsByPacient(myID);

    print('appointments length: ${appointments.length}');

    appointments = appointments.where((a) {
      return showUpcoming ? a.dateTime.isAfter(now) : a.dateTime.isBefore(now);
    }).toList();

    print('appointments length: ${appointments.length}');

    return Scaffold(
      appBar: AppBar(
        title: const AppText(
          'Mis Citas',
          style: AppTextStyle.titleLarge,
          fontWeight: AppFontWeight.bold,
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppChip(
                  label: 'Próximas',
                  backgroundColor: colorScheme.primary,
                  isSelected: showUpcoming,
                  isEnabled: true,
                  onSelected: (_) => setState(() => showUpcoming = true),
                  isFullyRounded: true,
                ),
                const SizedBox(width: AppSpacing.md),
                AppChip(
                  label: 'Pasadas',
                  isSelected: !showUpcoming,
                  onSelected: (_) => setState(() => showUpcoming = false),
                  isFullyRounded: true,
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: appointments.length,
              itemBuilder: (context, index) {
                final appt = appointments[index];

                final therapist = ref.read(therapistNotifierProvider.notifier).getTherapistById(appt.therapistId);
                
                if (therapist == null) {
                  return const SizedBox.shrink();
                }
                
                return AppCard(
                  variant: AppCardVariant.elevated,
                  borderWidth: 0,
                  borderColor: colorScheme.surfaceContainerLowest,
                  shadowColor: Colors.grey.withOpacity(
                    0.2,
                  ), // Custom shadow color
                  shadowBlurRadius: 5, // More blurry shadow
                  shadowOffset: const Offset(
                    0,
                    4,
                  ), // Shadow offset down by 4 pixels
                  elevation: 2.0, // More intense shadow
                  backgroundColor: colorScheme.surfaceContainerLowest,
                  borderRadius: 10,
                  margin: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      spacing: AppSpacing.lg,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            AppAvatar(
                              size: AppAvatarSize.md,
                              imageUrl: ref.read(therapistNotifierProvider.notifier).getProfileImageUrl(therapist),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AppText(
                                    '${therapist.name} ${therapist.lastName}',
                                    style: AppTextStyle.bodyMedium,
                                    fontWeight: AppFontWeight.semiBold,
                                  ),
                                  AppText(
                                    appt.specialty,
                                    style: AppTextStyle.bodyMedium,
                                    fontWeight: AppFontWeight.extraLight,
                                  ),
                                  //const SizedBox(height: AppSpacing.xs),
                                ],
                              ),
                            ),
                            AppChip(
                              backgroundColor: _statusColor(appt.status).withOpacity(0.1),
                              isFullyRounded: true,
                              showBorder: false,
                              child: AppText(
                                appt.status,
                                style: AppTextStyle.bodyMedium,
                                fontWeight: AppFontWeight.bold,
                                color: _statusColor(appt.status),
                              ),
                            ),
                          ],
                        ),
                        AppDivider(),
                        Column(
                          spacing: AppSpacing.xs,
                          children: [
                            Row(
                              children: [
                                AppIcon(
                                  icon: Icons.calendar_today,
                                  size: AppIconSize.sm,
                                  color: colorScheme.primary,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                AppText(
                                  _formatDateTime(appt.dateTime),
                                  style: AppTextStyle.bodyMedium,
                                  fontWeight: AppFontWeight.bold,
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                AppIcon(
                                  icon: Icons.location_on_outlined,
                                  size: AppIconSize.sm,
                                  color: colorScheme.primary,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                AppText(
                                  therapist.address ?? 'Dirección no disponible',
                                  style: AppTextStyle.bodyMedium,
                                  fontWeight: AppFontWeight.extraLight,
                                ),
                              ],
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: AppSpacing.md,
                          children: [
                            AppButton(
                              label: 'Reprogramar',
                              variant: AppButtonVariant.primary,
                              backgroundColor: colorScheme.primary.withOpacity(
                                0.3,
                              ),
                              foregroundColor: colorScheme.onPrimary,
                              size: AppButtonSize.md,
                              onPressed: () {},
                            ),
                            AppButton(
                              label: 'Cancelar',
                              variant: AppButtonVariant.error,
                              backgroundColor: colorScheme.error.withOpacity(
                                0.3,
                              ),
                              foregroundColor: colorScheme.onError,
                              size: AppButtonSize.md,
                              onPressed: () {},
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
