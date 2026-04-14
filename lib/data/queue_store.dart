import 'package:flutter/foundation.dart';

/// Prototype-only queue number generator.
/// Replaces static queue IDs like A-023.
final class QueueStore extends ChangeNotifier {
  QueueStore._();

  static final QueueStore instance = QueueStore._();

  int _nextNumber = 23;

  String issueQueueNumber() {
    _nextNumber += 1;
    notifyListeners();
    return 'A-${_nextNumber.toString().padLeft(3, '0')}';
  }
}
