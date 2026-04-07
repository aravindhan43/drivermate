import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

enum AccountRole { owner, driver }

extension AccountRoleX on AccountRole {
  String get label => switch (this) {
    AccountRole.owner => 'Owner',
    AccountRole.driver => 'Driver',
  };
}

class AppUserProfile {
  const AppUserProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
  });

  final String uid;
  final String name;
  final String email;
  final AccountRole role;

  factory AppUserProfile.fromMap(Map<String, dynamic> map) {
    final roleName = map['role'] as String? ?? AccountRole.owner.name;
    return AppUserProfile(
      uid: map['uid'] as String? ?? '',
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      role: roleName == AccountRole.driver.name
          ? AccountRole.driver
          : AccountRole.owner,
    );
  }
}

class AuthRepository {
  AuthRepository({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
  }) : _auth = auth,
       _firestore = firestore;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  Future<void> signIn({required String email, required String password}) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    required AccountRole role,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-not-created',
        message: 'Firebase did not return a user after sign-up.',
      );
    }

    await user.updateDisplayName(name);

    final batch = _firestore.batch();
    final now = FieldValue.serverTimestamp();
    final userRef = _firestore.collection('users').doc(user.uid);

    batch.set(userRef, {
      'uid': user.uid,
      'name': name,
      'email': email,
      'role': role.name,
      'createdAt': now,
      'updatedAt': now,
    });

    if (role == AccountRole.owner) {
      batch.set(_firestore.collection('owners').doc(user.uid), {
        'uid': user.uid,
        'name': name,
        'email': email,
        'phone': user.phoneNumber ?? '',
        'selectedVehicleId': '',
        'vehicles': const <Map<String, dynamic>>[],
        'createdAt': now,
        'updatedAt': now,
      });
    } else {
      batch.set(_firestore.collection('drivers').doc(user.uid), {
        'uid': user.uid,
        'name': name,
        'email': email,
        'isReadyToWork': false,
        'averageRating': 0,
        'distanceKm': 0,
        'etaMinutes': 0,
        'verificationStatus': 'pending',
        'completedTrips': 0,
        'supportedTransmissions': const ['manual', 'automatic'],
        'supportedCategories': const ['hatchback', 'sedan', 'suv'],
        'licenseDetails': {
          'licenseNumber': '',
          'expiryDate': '',
          'hasFrontImage': false,
          'hasBackImage': false,
        },
        'createdAt': now,
        'updatedAt': now,
      });
    }

    try {
      await batch.commit();
    } on Object {
      await user.delete();
      rethrow;
    }
  }

  Future<AppUserProfile?> loadProfile(String uid) async {
    final snapshot = await _firestore.collection('users').doc(uid).get();
    if (!snapshot.exists) {
      return null;
    }
    final data = snapshot.data();
    if (data == null) {
      return null;
    }
    return AppUserProfile.fromMap(data);
  }
}
