import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../firebase/firebase_bootstrap.dart';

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
  NotificationStore._() {
    _loadFromFirestore();
  }

  static final NotificationStore instance = NotificationStore._();

  final List<PatientNotification> _items = [];
  bool _loadedFromFirestore = false;

  List<PatientNotification> get notificationsNewestFirst =>
      List.unmodifiable(_items.reversed);

  void add(PatientNotification n) {
    _items.add(n);
    notifyListeners();
    _saveNotificationToFirestore(n);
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
    _updateReadStatusInFirestore(old.id, read: true);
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
      _updateReadStatusInFirestore(old.id, read: true);
    }
    if (changed) notifyListeners();
  }

  Future<void> _loadFromFirestore() async {
    if (!FirebaseBootstrap.isReady || _loadedFromFirestore) return;
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('notifications')
          .orderBy('createdAt', descending: false)
          .get();
      _items
        ..clear()
        ..addAll(snapshot.docs.map((d) {
          final data = d.data();
          final createdAt = data['createdAt'];
          final kindRaw = (data['kind'] ?? 'queueCalled') as String;
          return PatientNotification(
            id: d.id,
            createdAt: createdAt is Timestamp
                ? createdAt.toDate()
                : DateTime.now(),
            kind: _kindFromString(kindRaw),
            title: (data['title'] ?? '') as String,
            body: (data['body'] ?? '') as String,
            read: (data['read'] ?? false) as bool,
          );
        }));
      _loadedFromFirestore = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Notifications Firestore load skipped: $e');
    }
  }

  Future<void> _saveNotificationToFirestore(PatientNotification n) async {
    if (!FirebaseBootstrap.isReady) return;
    try {
      await FirebaseFirestore.instance.collection('notifications').doc(n.id).set({
        'createdAt': Timestamp.fromDate(n.createdAt),
        'kind': _kindToString(n.kind),
        'title': n.title,
        'body': n.body,
        'read': n.read,
      });
    } catch (e) {
      debugPrint('Notifications Firestore save skipped: $e');
    }
  }

  Future<void> _updateReadStatusInFirestore(
    String id, {
    required bool read,
  }) async {
    if (!FirebaseBootstrap.isReady) return;
    try {
      await FirebaseFirestore.instance.collection('notifications').doc(id).set({
        'read': read,
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Notifications Firestore update skipped: $e');
    }
  }

  static String _kindToString(PatientNotificationKind kind) {
    return switch (kind) {
      PatientNotificationKind.queueCalled => 'queueCalled',
      PatientNotificationKind.appointmentVerified => 'appointmentVerified',
      PatientNotificationKind.announcement => 'announcement',
    };
  }

  static PatientNotificationKind _kindFromString(String raw) {
    return switch (raw) {
      'appointmentVerified' => PatientNotificationKind.appointmentVerified,
      'announcement' => PatientNotificationKind.announcement,
      _ => PatientNotificationKind.queueCalled,
    };
  }
}
