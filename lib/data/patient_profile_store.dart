import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../firebase/firebase_bootstrap.dart';

final class PatientProfile {
  const PatientProfile({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.address,
    required this.dateOfBirth,
    required this.isPWD,
    required this.isSeniorCitizen,
    this.profileImageUrl = '',
  });

  final String fullName;
  final String email;
  final String phone;
  final String address;
  final String dateOfBirth;
  final bool isPWD;
  final bool isSeniorCitizen;
  final String profileImageUrl;
}

/// Prototype-only local profile store (replace with backend later).
final class PatientProfileStore extends ChangeNotifier {
  PatientProfileStore._() {
    loadForCurrentUser();
  }

  static final PatientProfileStore instance = PatientProfileStore._();
  String? _currentUid;

  PatientProfile _profile = const PatientProfile(
    fullName: 'Juan Dela Cruz',
    email: 'juan@example.com',
    phone: '0917 123 4567',
    address: 'Brgy. Sample, City',
    dateOfBirth: '1998-06-14',
    isPWD: true,
    isSeniorCitizen: false,
    profileImageUrl: '',
  );

  PatientProfile get profile => _profile;

  void updateProfile(PatientProfile next) {
    _profile = next;
    notifyListeners();
    _saveToFirestore(next);
  }

  Future<void> loadForCurrentUser() async {
    if (!FirebaseBootstrap.isReady) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    _currentUid = user.uid;
    await _loadFromFirestore(user.uid);
  }

  Future<void> setSignedInProfile(PatientProfile next) async {
    _profile = next;
    _currentUid = FirebaseAuth.instance.currentUser?.uid;
    notifyListeners();
    await _saveToFirestore(next);
  }

  Future<void> clearSession() async {
    _currentUid = null;
  }

  Future<void> _loadFromFirestore(String uid) async {
    if (!FirebaseBootstrap.isReady) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      final data = doc.data();
      if (data == null) return;
      _profile = PatientProfile(
        fullName: (data['fullName'] ?? _profile.fullName) as String,
        email: (data['email'] ?? _profile.email) as String,
        phone: (data['phone'] ?? _profile.phone) as String,
        address: (data['address'] ?? _profile.address) as String,
        dateOfBirth: (data['dateOfBirth'] ?? _profile.dateOfBirth) as String,
        isPWD: (data['isPWD'] ?? _profile.isPWD) as bool,
        isSeniorCitizen:
            (data['isSeniorCitizen'] ?? _profile.isSeniorCitizen) as bool,
        profileImageUrl:
            (data['profileImageUrl'] ?? _profile.profileImageUrl) as String,
      );
      notifyListeners();
    } catch (e) {
      debugPrint('Profile Firestore load skipped: $e');
    }
  }

  Future<void> _saveToFirestore(PatientProfile next) async {
    if (!FirebaseBootstrap.isReady) return;
    final uid = _currentUid ?? FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'fullName': next.fullName,
        'email': next.email,
        'phone': next.phone,
        'address': next.address,
        'dateOfBirth': next.dateOfBirth,
        'isPWD': next.isPWD,
        'isSeniorCitizen': next.isSeniorCitizen,
        'profileImageUrl': next.profileImageUrl,
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Profile Firestore save skipped: $e');
    }
  }
}
