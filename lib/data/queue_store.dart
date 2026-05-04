import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../firebase/firebase_bootstrap.dart';

/// Prototype-only queue number generator.
/// Replaces static queue IDs like A-023.
final class QueueStore extends ChangeNotifier {
  QueueStore._() {
    _loadCounterFromFirestore();
  }

  static final QueueStore instance = QueueStore._();

  int _nextNumber = 23;

  String issueQueueNumber() {
    _nextNumber += 1;
    notifyListeners();
    _saveCounterToFirestore();
    return 'A-${_nextNumber.toString().padLeft(3, '0')}';
  }

  Future<void> _loadCounterFromFirestore() async {
    if (!FirebaseBootstrap.isReady) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('queue_meta')
          .doc('counter')
          .get();
      final value = doc.data()?['nextNumber'];
      if (value is int && value > _nextNumber) {
        _nextNumber = value;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Queue counter Firestore load skipped: $e');
    }
  }

  Future<void> _saveCounterToFirestore() async {
    if (!FirebaseBootstrap.isReady) return;
    try {
      await FirebaseFirestore.instance
          .collection('queue_meta')
          .doc('counter')
          .set({'nextNumber': _nextNumber}, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Queue counter Firestore save skipped: $e');
    }
  }
}
