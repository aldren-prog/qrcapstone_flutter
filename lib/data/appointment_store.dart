import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../firebase/firebase_bootstrap.dart';
import 'notification_store.dart';

/// Prototype-only in-memory storage for appointments created in this session.
final class SavedAppointment {
  SavedAppointment({
    required this.id,
    required this.createdAt,
    required this.service,
    required this.department,
    required this.doctor,
    required this.date,
    required this.time,
    required this.note,
    this.verified = false,
    this.patientUid = '',
    this.patientName = '',
    this.patientEmail = '',
  });

  final String id;
  final DateTime createdAt;
  final String service;
  final String department;
  final String doctor;
  final DateTime date;
  final String time;
  final String note;
  final bool verified;

  /// Firebase Auth UID of the patient who booked (for admin + queries).
  final String patientUid;
  final String patientName;
  final String patientEmail;
}

final class AppointmentStore extends ChangeNotifier {
  AppointmentStore._() {
    _loadFromFirestore();
  }

  static final AppointmentStore instance = AppointmentStore._();

  final List<SavedAppointment> _items = [];
  bool _loadedFromFirestore = false;

  bool _belongsToCurrentUser(SavedAppointment a) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return true;
    if (a.patientUid.isEmpty) return false;
    return a.patientUid == uid;
  }

  List<SavedAppointment> get appointments => List.unmodifiable(
        _items.where(_belongsToCurrentUser).toList().reversed,
      );

  List<SavedAppointment> get verifiedAppointmentsNewestFirst => _items
      .where((a) => a.verified && _belongsToCurrentUser(a))
      .toList()
      .reversed
      .toList();

  SavedAppointment? findById(String id) {
    for (final a in _items) {
      if (a.id == id) return a;
    }
    return null;
  }

  void addAppointment(SavedAppointment appointment) {
    _items.add(appointment);
    notifyListeners();
    _saveAppointmentToFirestore(appointment);
  }

  /// Prototype stand-in for "admin verified this booking in the admin panel".
  void verifyAppointment(String id) {
    final i = _items.indexWhere((a) => a.id == id);
    if (i == -1) return;
    final old = _items[i];
    if (old.verified) return;

    _items[i] = SavedAppointment(
      id: old.id,
      createdAt: old.createdAt,
      service: old.service,
      department: old.department,
      doctor: old.doctor,
      date: old.date,
      time: old.time,
      note: old.note,
      verified: true,
      patientUid: old.patientUid,
      patientName: old.patientName,
      patientEmail: old.patientEmail,
    );

    final dateLabel =
        '${old.date.year}-${old.date.month.toString().padLeft(2, '0')}-${old.date.day.toString().padLeft(2, '0')}';

    NotificationStore.instance.add(
      PatientNotification(
        id: '${DateTime.now().millisecondsSinceEpoch}_verify_${old.id.hashCode}',
        createdAt: DateTime.now(),
        kind: PatientNotificationKind.appointmentVerified,
        title: 'Appointment verified',
        body:
            'Your booking for ${old.service} on $dateLabel at ${old.time} has been verified by the clinic.',
      ),
    );

    notifyListeners();
    _updateAppointmentVerificationInFirestore(old.id);
  }

  Future<void> _loadFromFirestore() async {
    if (!FirebaseBootstrap.isReady || _loadedFromFirestore) return;
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('appointments')
          .orderBy('createdAt', descending: false)
          .get();
      _items
        ..clear()
        ..addAll(
          snapshot.docs.map((d) {
            final data = d.data();
            final createdAt = data['createdAt'];
            final date = data['date'];
            Map<String, dynamic>? nestedPatient;
            final rawPatient = data['patient'];
            if (rawPatient is Map) {
              nestedPatient = Map<String, dynamic>.from(rawPatient);
            }
            final patientUid = (data['patientUid'] ??
                    data['userId'] ??
                    data['patientId'] ??
                    nestedPatient?['uid'] ??
                    '') as String;
            final patientName = (data['patientName'] ??
                    data['displayName'] ??
                    data['patientDisplayName'] ??
                    nestedPatient?['name'] ??
                    '') as String;
            final patientEmail = (data['patientEmail'] ??
                    data['email'] ??
                    nestedPatient?['email'] ??
                    '') as String;
            return SavedAppointment(
              id: d.id,
              createdAt: createdAt is Timestamp
                  ? createdAt.toDate()
                  : DateTime.now(),
              service: (data['service'] ?? '') as String,
              department: (data['department'] ?? '') as String,
              doctor: (data['doctor'] ?? '') as String,
              date: date is Timestamp ? date.toDate() : DateTime.now(),
              time: (data['time'] ?? '') as String,
              note: (data['note'] ?? '') as String,
              verified: (data['verified'] ?? false) as bool,
              patientUid: patientUid,
              patientName: patientName,
              patientEmail: patientEmail,
            );
          }),
        );
      _loadedFromFirestore = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Appointments Firestore load skipped: $e');
    }
  }

  Future<void> _saveAppointmentToFirestore(SavedAppointment appointment) async {
    if (!FirebaseBootstrap.isReady) return;
    try {
      await FirebaseFirestore.instance
          .collection('appointments')
          .doc(appointment.id)
          .set({
            'createdAt': Timestamp.fromDate(appointment.createdAt),
            'service': appointment.service,
            'department': appointment.department,
            'doctor': appointment.doctor,
            'date': Timestamp.fromDate(appointment.date),
            'time': appointment.time,
            'note': appointment.note,
            'verified': appointment.verified,
            'patientUid': appointment.patientUid,
            'patientName': appointment.patientName,
            'patientEmail': appointment.patientEmail,
            'userId': appointment.patientUid,
            'displayName': appointment.patientName,
            'patient': {
              'uid': appointment.patientUid,
              'name': appointment.patientName,
              'email': appointment.patientEmail,
            },
          });
    } catch (e) {
      debugPrint('Appointments Firestore save skipped: $e');
    }
  }

  Future<void> _updateAppointmentVerificationInFirestore(String id) async {
    if (!FirebaseBootstrap.isReady) return;
    try {
      await FirebaseFirestore.instance.collection('appointments').doc(id).update({
        'verified': true,
      });
    } catch (e) {
      debugPrint('Appointments Firestore update skipped: $e');
    }
  }
}
