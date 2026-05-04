import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../firebase/firebase_bootstrap.dart';

final class QueueVisit {
  QueueVisit({
    required this.id,
    required this.queueNumber,
    required this.name,
    required this.serviceType,
    required this.checkedInAt,
  });

  final String id;
  final String queueNumber;
  final String name;
  final String serviceType;
  final DateTime checkedInAt;
}

/// Prototype-only queue history storage.
final class QueueHistoryStore extends ChangeNotifier {
  QueueHistoryStore._() {
    _loadFromFirestore();
  }

  static final QueueHistoryStore instance = QueueHistoryStore._();

  final List<QueueVisit> _items = [];
  bool _loadedFromFirestore = false;

  List<QueueVisit> get visitsNewestFirst => List.unmodifiable(_items.reversed);

  void addVisit(QueueVisit visit) {
    _items.add(visit);
    notifyListeners();
    _saveVisitToFirestore(visit);
  }

  Future<void> _loadFromFirestore() async {
    if (!FirebaseBootstrap.isReady || _loadedFromFirestore) return;
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('queue_entries')
          .orderBy('checkedInAt', descending: false)
          .get();
      _items
        ..clear()
        ..addAll(snapshot.docs.map((d) {
          final data = d.data();
          final checkedInAt = data['checkedInAt'];
          return QueueVisit(
            id: d.id,
            queueNumber: (data['queueNumber'] ?? '') as String,
            name: (data['name'] ?? '') as String,
            serviceType: (data['serviceType'] ?? '') as String,
            checkedInAt: checkedInAt is Timestamp
                ? checkedInAt.toDate()
                : DateTime.now(),
          );
        }));
      _loadedFromFirestore = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Queue entries Firestore load skipped: $e');
    }
  }

  Future<void> _saveVisitToFirestore(QueueVisit visit) async {
    if (!FirebaseBootstrap.isReady) return;
    try {
      await FirebaseFirestore.instance
          .collection('queue_entries')
          .doc(visit.id)
          .set({
            'queueNumber': visit.queueNumber,
            'name': visit.name,
            'serviceType': visit.serviceType,
            'checkedInAt': Timestamp.fromDate(visit.checkedInAt),
          });
    } catch (e) {
      debugPrint('Queue entries Firestore save skipped: $e');
    }
  }
}
