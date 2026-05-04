import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../firebase/firebase_bootstrap.dart';

/// Firestore collection `announcements` — same documents the admin web publishes
/// (`title`, `description`, `startDate`, `endDate`, `isActive`, `isFeatured`, `createdAt`).
/// The patient app lists only **active** rows whose **date range includes today** (local).

/// One row from Firestore `announcements` (already filtered for active window).
final class AnnouncementRecord {
  const AnnouncementRecord({
    required this.id,
    required this.title,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.isFeatured,
  });

  final String id;
  final String title;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final bool isFeatured;

  String get dateRangeLabel => _formatDateRange(startDate, endDate);
}

String _formatDateRange(DateTime start, DateTime end) {
  final sameDay =
      start.year == end.year && start.month == end.month && start.day == end.day;
  if (sameDay) {
    return DateFormat('MMM d, y').format(start);
  }
  if (start.year == end.year) {
    return '${DateFormat('MMM d').format(start)} — ${DateFormat('MMM d, y').format(end)}';
  }
  return '${DateFormat('MMM d, y').format(start)} — ${DateFormat('MMM d, y').format(end)}';
}

/// Admin web stores [startDate]/[endDate] as `YYYY-MM-DD` strings.
/// Parse as **local** calendar dates so the in-window check matches the clinic day.
DateTime? _parseDate(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) {
    final s = value.trim();
    final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(s);
    if (m != null) {
      final y = int.tryParse(m.group(1)!);
      final mo = int.tryParse(m.group(2)!);
      final d = int.tryParse(m.group(3)!);
      if (y != null && mo != null && d != null) {
        return DateTime(y, mo, d);
      }
    }
    return DateTime.tryParse(s);
  }
  return null;
}

bool _asBool(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final v = value.toLowerCase().trim();
    return v == 'true' || v == '1' || v == 'yes';
  }
  return false;
}

/// True when the admin has “published” this row for the patient app.
/// Supports common dashboard field names.
bool _isPublishedForPatientApp(Map<String, dynamic> data) {
  if (_asBool(data['isActive'])) return true;
  if (_asBool(data['published'])) return true;
  final status = data['status']?.toString().toLowerCase().trim() ?? '';
  return status == 'published' ||
      status == 'active' ||
      status == 'live' ||
      status == 'enabled';
}

/// Calendar-day inclusive: today is within [startDate .. endDate] (local).
bool isAnnouncementInDateWindow(DateTime start, DateTime end) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final s = DateTime(start.year, start.month, start.day);
  final e = DateTime(end.year, end.month, end.day);
  return !today.isBefore(s) && !today.isAfter(e);
}

AnnouncementRecord? _tryParseDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
  final data = doc.data();
  if (data == null) return null;
  if (!_isPublishedForPatientApp(data)) return null;

  final start = _parseDate(data['startDate'] ?? data['start']);
  final end = _parseDate(data['endDate'] ?? data['end']);
  if (start == null || end == null) return null;

  final title = (data['title'] ?? '').toString().trim();
  final description = (data['description'] ?? data['body'] ?? '').toString().trim();

  return AnnouncementRecord(
    id: doc.id,
    title: title.isEmpty ? 'Announcement' : title,
    description: description,
    startDate: start,
    endDate: end,
    isFeatured: _asBool(data['isFeatured']) || _asBool(data['featured']),
  );
}

List<AnnouncementRecord> _mapAndSortAnnouncements(
  QuerySnapshot<Map<String, dynamic>> snapshot,
) {
  final out = <AnnouncementRecord>[];
  for (final doc in snapshot.docs) {
    final parsed = _tryParseDoc(doc);
    if (parsed == null) continue;
    if (!isAnnouncementInDateWindow(parsed.startDate, parsed.endDate)) {
      continue;
    }
    out.add(parsed);
  }
  out.sort((a, b) {
    if (a.isFeatured != b.isFeatured) {
      return a.isFeatured ? -1 : 1;
    }
    return b.startDate.compareTo(a.startDate);
  });
  return List<AnnouncementRecord>.unmodifiable(out);
}

/// Single Firestore subscription + in-memory list. UI uses [AnimatedBuilder]
/// or [ListenableBuilder] with [instance], not [StreamBuilder].
final class LiveAnnouncements extends ChangeNotifier {
  LiveAnnouncements._();

  static final LiveAnnouncements instance = LiveAnnouncements._();

  List<AnnouncementRecord> _items = const [];
  String? _listenError;
  bool _listeningStarted = false;
  bool _receivedFirstSnapshot = false;

  List<AnnouncementRecord> get items => _items;

  String? get listenError => _listenError;

  /// False until the first snapshot (or error) arrives from Firestore.
  bool get receivedFirstSnapshot => _receivedFirstSnapshot;

  /// Idempotent: starts at most one listener to `announcements`.
  void ensureListening() {
    if (_listeningStarted) return;
    if (!FirebaseBootstrap.isReady) return;

    _listeningStarted = true;
    FirebaseFirestore.instance
        .collection('announcements')
        .snapshots()
        .listen(
          (snapshot) {
            _receivedFirstSnapshot = true;
            _listenError = null;
            _items = _mapAndSortAnnouncements(snapshot);
            notifyListeners();
          },
          onError: (Object e, StackTrace stackTrace) {
            _receivedFirstSnapshot = true;
            _listenError = e.toString();
            debugPrint('Announcements Firestore error: $e\n$stackTrace');
            notifyListeners();
          },
        );
  }
}
