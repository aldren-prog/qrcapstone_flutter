import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Initializes Firebase if config exists on this machine.
/// If config is missing, app keeps running with in-memory fallback.
final class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool _ready = false;

  static bool get isReady => _ready;

  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp();
      _ready = true;
    } catch (e) {
      _ready = false;
      debugPrint(
        'Firebase not initialized yet (missing config). '
        'Using in-memory mode. Error: $e',
      );
    }
  }
}
