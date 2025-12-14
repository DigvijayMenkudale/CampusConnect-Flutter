import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  /// 🔥 SIGN UP with role
  Future<UserCredential> signUp({
    required String email,
    required String password,
    required String role, // admin OR student
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    // Save role in Firestore
    await FirebaseFirestore.instance
        .collection("users")
        .doc(cred.user!.uid)
        .set({"email": email, "role": role});

    return cred;
  }

  /// 🔥 SIGN IN
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  /// 🔥 SIGN OUT
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// 🔥 GET USER ROLE
  Future<String> getUserRole() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return "unknown";

    final snap = await FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .get();

    return snap.data()?["role"] ?? "unknown";
  }

  /// 🔥 CHECK ADMIN
  Future<bool> isAdmin() async {
    return await getUserRole() == "admin";
  }
}
