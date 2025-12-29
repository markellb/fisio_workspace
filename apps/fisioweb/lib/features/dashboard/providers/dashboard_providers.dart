import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_client/supabase_client.dart';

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
// Usa el notifier para tener actualizaciones en tiempo real
final therapistAppointmentsProvider = Provider<List<AppointmentModel>>((ref) {
  final therapistAsync = ref.watch(currentTherapistProvider);
  final allAppointments = ref.watch(appointmentNotifierProvider);
  
  return therapistAsync.when(
    data: (therapist) {
      if (therapist == null) return [];
      
      // Filtrar appointments del therapist desde el notifier (tiempo real)
      return allAppointments
          .where((appointment) => appointment.therapistId == therapist.id)
          .toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

// Provider para obtener los appointments de hoy del therapist
final todayAppointmentsProvider = Provider<List<AppointmentModel>>((ref) {
  final appointments = ref.watch(therapistAppointmentsProvider);
  
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final tomorrow = today.add(const Duration(days: 1));
  
  return appointments.where((appointment) {
    final appointmentDate = appointment.dateTime;
    return appointmentDate.isAfter(today.subtract(const Duration(seconds: 1))) &&
           appointmentDate.isBefore(tomorrow);
  }).toList()
    ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
});

// Provider para obtener los appointments de esta semana
final weekAppointmentsProvider = Provider<List<AppointmentModel>>((ref) {
  final appointments = ref.watch(therapistAppointmentsProvider);
  
  final now = DateTime.now();
  final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
  final endOfWeek = startOfWeek.add(const Duration(days: 7));
  
  return appointments.where((appointment) {
    final appointmentDate = appointment.dateTime;
    return appointmentDate.isAfter(startOfWeek.subtract(const Duration(seconds: 1))) &&
           appointmentDate.isBefore(endOfWeek);
  }).toList()
    ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
});

// Provider para obtener los patients únicos de los appointments del therapist
// Retorna solo los pacientes que existen (puede haber appointments con pacientes que no existen)
final therapistPatientsProvider = Provider<List<PatientModel>>((ref) {
  final appointments = ref.watch(therapistAppointmentsProvider);
  final patientNotifier = ref.watch(patientNotifierProvider);
  
  if (appointments.isEmpty) {
    return [];
  }
  
  // Obtener IDs únicos de patients
  final patientIds = appointments
      .map((appointment) => appointment.pacientId)
      .toSet()
      .toList();
  
  // Filtrar pacientes del notifier que están en los appointments
  // Solo retornar los que existen (puede haber appointments con pacientes que no existen)
  return patientNotifier
      .where((patient) => patientIds.contains(patient.id))
      .toList();
});

// Provider para obtener los appointment details del therapist actual
// Combina appointments, patients y therapists en un solo modelo
final therapistAppointmentDetailsProvider = Provider<List<AppointmentDetailModel>>((ref) {
  final therapistAsync = ref.watch(currentTherapistProvider);
  final allAppointmentDetails = ref.watch(appointmentDetailNotifierProvider);
  
  return therapistAsync.when(
    data: (therapist) {
      if (therapist == null) return [];
      
      return allAppointmentDetails
          .where((detail) => detail.therapistId == therapist.id)
          .toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

// Provider para obtener los appointment details de hoy del therapist
final todayAppointmentDetailsProvider = Provider<List<AppointmentDetailModel>>((ref) {
  final appointmentDetails = ref.watch(therapistAppointmentDetailsProvider);
  
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final tomorrow = today.add(const Duration(days: 1));
  
  return appointmentDetails.where((detail) {
    final appointmentDate = detail.dateTime;
    return appointmentDate.isAfter(today.subtract(const Duration(seconds: 1))) &&
           appointmentDate.isBefore(tomorrow);
  }).toList()
    ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
});

// Provider para obtener los appointment details de esta semana del therapist
final weekAppointmentDetailsProvider = Provider<List<AppointmentDetailModel>>((ref) {
  final appointmentDetails = ref.watch(therapistAppointmentDetailsProvider);
  
  final now = DateTime.now();
  final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
  final endOfWeek = startOfWeek.add(const Duration(days: 7));
  
  return appointmentDetails.where((detail) {
    final appointmentDate = detail.dateTime;
    return appointmentDate.isAfter(startOfWeek.subtract(const Duration(seconds: 1))) &&
           appointmentDate.isBefore(endOfWeek);
  }).toList()
    ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
});

