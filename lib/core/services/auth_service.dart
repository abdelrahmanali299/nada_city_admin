import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../fire_store_collections.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Sign in admin with email and password
  Future<UserCredential> signInAdmin({
    required String email,
    required String password,
  }) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    // Update last seen
    await _updateLastSeen(cred.user!.uid);
    return cred;
  }

  /// Sign out
  Future<void> signOut() async {
    if (currentUser != null) {
      await _updateLastSeen(currentUser!.uid);
    }
    await _auth.signOut();
  }

  /// Get current admin display name
  String get adminName =>
      currentUser?.displayName ?? currentUser?.email ?? 'Admin';

  String get adminId => currentUser?.uid ?? '';

  Future<void> _updateLastSeen(String uid) async {
    await _firestore.collection(FireStoreCollections.admins).doc(uid).set({
      FireStoreCollections.userLastSeen: FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
