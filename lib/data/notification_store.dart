import 'package:flutter/foundation.dart';

enum PatientNotificationKind { queueCalled, appointmentVerified, announcement }

final class PatientNotification {
  PatientNotification({
    required this.id,
    required this.createdAt,
    required this.kind,
    required this.title,
    required this.body,
    this.read = false,
  });

  final String id;
  final DateTime createdAt;
  final PatientNotificationKind kind;
  final String title;
  final String body;
  final bool read;
}

/// Prototype-only in-memory notifications (replace with Firebase later).
final class NotificationStore extends ChangeNotifier {
  NotificationStore._();

  static final NotificationStore instance = NotificationStore._();

  final List<PatientNotification> _items = [];

  List<PatientNotification> get notificationsNewestFirst =>
      List.unmodifiable(_items.reversed);

  void add(PatientNotification n) {
    _items.add(n);
    notifyListeners();
  }

  void seedSampleAnnouncementsIfEmpty() {
    final alreadyHasAnnouncements = _items.any(
      (n) => n.kind == PatientNotificationKind.announcement,
    );
    if (alreadyHasAnnouncements) return;

    _items.addAll([
      PatientNotification(
        id: 'announce_free_consult',
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
        kind: PatientNotificationKind.announcement,
        title: 'Announcement: Free consultation',
        body:
            'Free general consultation is available this week for limited slots. Check the Announcements page for details.',
      ),
      PatientNotification(
        id: 'announce_medicine_drive',
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        kind: PatientNotificationKind.announcement,
        title: 'Announcement: Free medicine assistance',
        body:
            'Medicine assistance for qualified patients is ongoing every Friday while supplies last.',
      ),
    ]);
    notifyListeners();
  }

  void markRead(String id) {
    final i = _items.indexWhere((e) => e.id == id);
    if (i == -1) return;
    final old = _items[i];
    if (old.read) return;
    _items[i] = PatientNotification(
      id: old.id,
      createdAt: old.createdAt,
      kind: old.kind,
      title: old.title,
      body: old.body,
      read: true,
    );
    notifyListeners();
  }

  void markAllRead() {
    var changed = false;
    for (var i = 0; i < _items.length; i++) {
      final old = _items[i];
      if (old.read) continue;
      _items[i] = PatientNotification(
        id: old.id,
        createdAt: old.createdAt,
        kind: old.kind,
        title: old.title,
        body: old.body,
        read: true,
      );
      changed = true;
    }
    if (changed) notifyListeners();
  }
}
