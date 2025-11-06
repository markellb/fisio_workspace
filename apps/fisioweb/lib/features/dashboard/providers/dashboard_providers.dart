import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_client/supabase_client.dart';
import '../../auth/presentation/controllers/auth_controller.dart';

// Provider para obtener el therapist actual autenticado
final currentTherapistProvider = FutureProvider<TherapistModel?>((ref) async {
  final authState = ref.watch(authControllerProvider);
  final therapistRepository = ref.watch(therapistRepositoryProvider);
  
  final user = authState.valueOrNull;
  if (user == null) return null;
  
  try {
    final therapist = await therapistRepository.getByAuthId(user.id);
    return therapist;
  } catch (e) {
    print('Error obteniendo therapist: $e');
    return null;
  }
});

// Provider para obtener los appointments del therapist actual
final therapistAppointmentsProvider = FutureProvider<List<AppointmentModel>>((ref) async {
  final therapistAsync = ref.watch(currentTherapistProvider);
  final appointmentRepository = ref.watch(appointmentRepositoryProvider);
  
  final therapist = await therapistAsync.when(
    data: (therapist) => therapist,
    loading: () => null,
    error: (_, __) => null,
  );
  
  if (therapist == null) return [];
  
  try {
    final appointments = await appointmentRepository.getByTherapistId(therapist.id);
    return appointments;
  } catch (e) {
    print('Error obteniendo appointments: $e');
    return [];
  }
});

// Provider para obtener los appointments de hoy del therapist
final todayAppointmentsProvider = Provider<List<AppointmentModel>>((ref) {
  final appointmentsAsync = ref.watch(therapistAppointmentsProvider);
  
  return appointmentsAsync.when(
    data: (appointments) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final tomorrow = today.add(const Duration(days: 1));
      
      return appointments.where((appointment) {
        final appointmentDate = appointment.dateTime;
        return appointmentDate.isAfter(today.subtract(const Duration(seconds: 1))) &&
               appointmentDate.isBefore(tomorrow);
      }).toList()
        ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

// Provider para obtener los appointments de esta semana
final weekAppointmentsProvider = Provider<List<AppointmentModel>>((ref) {
  final appointmentsAsync = ref.watch(therapistAppointmentsProvider);
  
  return appointmentsAsync.when(
    data: (appointments) {
      final now = DateTime.now();
      final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
      final endOfWeek = startOfWeek.add(const Duration(days: 7));
      
      return appointments.where((appointment) {
        final appointmentDate = appointment.dateTime;
        return appointmentDate.isAfter(startOfWeek.subtract(const Duration(seconds: 1))) &&
               appointmentDate.isBefore(endOfWeek);
      }).toList()
        ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

// Provider para obtener los patients únicos de los appointments del therapist
final therapistPatientsProvider = Provider<List<PatientModel>>((ref) {
  final appointmentsAsync = ref.watch(therapistAppointmentsProvider);
  final patientNotifier = ref.watch(patientNotifierProvider);
  
  return appointmentsAsync.when(
    data: (appointments) {
      if (appointments.isEmpty) return [];
      
      // Obtener IDs únicos de patients
      final patientIds = appointments
          .map((appointment) => appointment.pacientId)
          .toSet()
          .toList();
      
      // Filtrar patients del notifier que están en los appointments
      final patients = patientNotifier.where((patient) => patientIds.contains(patient.id)).toList();
      
      return patients;
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

