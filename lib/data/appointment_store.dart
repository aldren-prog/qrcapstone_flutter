import 'package:flutter/foundation.dart';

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
}

final class AppointmentStore extends ChangeNotifier {
  AppointmentStore._();

  static final AppointmentStore instance = AppointmentStore._();

  final List<SavedAppointment> _items = [];

  List<SavedAppointment> get appointments =>
      List.unmodifiable(_items.reversed);

  List<SavedAppointment> get verifiedAppointmentsNewestFirst => _items
      .where((a) => a.verified)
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
  }
}
