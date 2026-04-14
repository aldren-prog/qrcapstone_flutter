import 'package:flutter/foundation.dart';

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
  QueueHistoryStore._();

  static final QueueHistoryStore instance = QueueHistoryStore._();

  final List<QueueVisit> _items = [];

  List<QueueVisit> get visitsNewestFirst => List.unmodifiable(_items.reversed);

  void addVisit(QueueVisit visit) {
    _items.add(visit);
    notifyListeners();
  }
}
