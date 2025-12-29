import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/appointment_detail_model.dart';
import '../models/patient_model.dart';
import '../models/therapist_model.dart';
import 'appointment_provider.dart';
import 'patient_provider.dart';
import 'therapist_provider.dart';

final appointmentDetailNotifierProvider =
    Provider<List<AppointmentDetailModel>>((ref) {
  final appointments = ref.watch(appointmentNotifierProvider);
  final patients = ref.watch(patientNotifierProvider);
  final therapists = ref.watch(therapistNotifierProvider);

  final Map<String, PatientModel> patientMap = {
    for (var patient in patients) patient.id: patient,
  };

  final Map<String, TherapistModel> therapistMap = {
    for (var therapist in therapists) therapist.id: therapist,
  };

  final List<AppointmentDetailModel> combined = [];

  for (final appointment in appointments) {
    final patient = patientMap[appointment.pacientId];
    final therapist = therapistMap[appointment.therapistId];

    if (patient != null && therapist != null) {
      combined.add(
        AppointmentDetailModel(
          appointment: appointment,
          patient: patient,
          therapist: therapist,
        ),
      );
    }
  }

  return combined;
});

final appointmentDetailsByTherapistProvider =
    Provider.family<List<AppointmentDetailModel>, String>((ref, therapistId) {
  final allDetails = ref.watch(appointmentDetailNotifierProvider);
  return allDetails
      .where((detail) => detail.therapistId == therapistId)
      .toList();
});

final appointmentDetailsByPatientProvider =
    Provider.family<List<AppointmentDetailModel>, String>((ref, patientId) {
  final allDetails = ref.watch(appointmentDetailNotifierProvider);
  return allDetails
      .where((detail) => detail.pacientId == patientId)
      .toList();
});

final appointmentDetailsByStatusProvider =
    Provider.family<List<AppointmentDetailModel>, String>((ref, status) {
  final allDetails = ref.watch(appointmentDetailNotifierProvider);
  return allDetails
      .where((detail) => detail.status == status)
      .toList();
});

final appointmentDetailByIdProvider =
    Provider.family<AppointmentDetailModel?, String>((ref, id) {
  final allDetails = ref.watch(appointmentDetailNotifierProvider);
  try {
    return allDetails.firstWhere((detail) => detail.id == id);
  } catch (e) {
    return null;
  }
});

