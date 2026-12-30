import 'package:firebase_auth/firebase_auth.dart';

/// Thin wrapper over Firebase Auth.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<User?> get changes => _auth.authStateChanges();

  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
  }

  Future<void> register(String name, String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(), password: password);
    await cred.user?.updateDisplayName(name.trim());
  }

  Future<void> signInAsGuest() async {
    await _auth.signInAnonymously();
  }

  Future<void> resetPassword(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  Future<void> signOut() => _auth.signOut();
}

String playerName(User? u) {
  if (u == null) return 'Player';
  if (u.displayName != null && u.displayName!.trim().isNotEmpty) {
    return u.displayName!.trim();
  }
  if (u.isAnonymous) return 'Guest';
  return (u.email ?? 'Player').split('@').first;
}
