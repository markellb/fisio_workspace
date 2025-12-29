import 'appointment_model.dart';
import 'patient_model.dart';
import 'therapist_model.dart';

class AppointmentDetailModel {
  final AppointmentModel appointment;
  final PatientModel patient;
  final TherapistModel therapist;

  const AppointmentDetailModel({
    required this.appointment,
    required this.patient,
    required this.therapist,
  });

  String get id => appointment.id;
  String get therapistId => appointment.therapistId;
  String get pacientId => appointment.pacientId;
  String get specialty => appointment.specialty;
  DateTime get dateTime => appointment.dateTime;
  String get status => appointment.status;
  DateTime get createdAt => appointment.createdAt;
  DateTime get updatedAt => appointment.updatedAt;

  String get patientFullName => '${patient.name} ${patient.lastName}';
  String get therapistFullName => '${therapist.name} ${therapist.lastName}';

  AppointmentDetailModel copyWith({
    AppointmentModel? appointment,
    PatientModel? patient,
    TherapistModel? therapist,
  }) {
    return AppointmentDetailModel(
      appointment: appointment ?? this.appointment,
      patient: patient ?? this.patient,
      therapist: therapist ?? this.therapist,
    );
  }
}

