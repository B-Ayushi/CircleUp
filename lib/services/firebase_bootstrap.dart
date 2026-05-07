import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class FirebaseBootstrap {
  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp();
    } catch (error) {
      if (kDebugMode) {
        debugPrint('Firebase init skipped or failed: $error');
      }
    }
  }
}
