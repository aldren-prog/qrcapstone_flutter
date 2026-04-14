import 'package:flutter/foundation.dart';

final class PatientProfile {
  const PatientProfile({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.address,
    required this.dateOfBirth,
    required this.priorityLabel,
  });

  final String fullName;
  final String email;
  final String phone;
  final String address;
  final String dateOfBirth;
  final String priorityLabel;
}

/// Prototype-only local profile store (replace with backend later).
final class PatientProfileStore extends ChangeNotifier {
  PatientProfileStore._();

  static final PatientProfileStore instance = PatientProfileStore._();

  PatientProfile _profile = const PatientProfile(
    fullName: 'Juan Dela Cruz',
    email: 'juan@example.com',
    phone: '0917 123 4567',
    address: 'Brgy. Sample, City',
    dateOfBirth: '1998-06-14',
    priorityLabel: 'Priority: PWD',
  );

  PatientProfile get profile => _profile;

  void updateProfile(PatientProfile next) {
    _profile = next;
    notifyListeners();
  }
}
