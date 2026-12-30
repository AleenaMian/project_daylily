import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

class AuthController extends ChangeNotifier {
  AuthController(this._service) {
    _sub = _service.changes.listen((u) {
      _user = u;
      _ready = true;
      notifyListeners();
    });
  }

  final AuthService _service;
  StreamSubscription<User?>? _sub;

  User? _user;
  bool _ready = false;
  bool busy = false;
  String? error;
  String? info;

  User? get user => _user;
  bool get ready => _ready;

  Future<bool> signIn(String email, String password) =>
      _run(() => _service.signIn(email, password));

  Future<bool> register(String name, String email, String password) =>
      _run(() => _service.register(name, email, password));

  Future<bool> guest() => _run(_service.signInAsGuest);

  Future<bool> resetPassword(String email) async {
    final ok = await _run(() => _service.resetPassword(email));
    if (ok) {
      info = 'Reset link sent! Check your inbox.';
      notifyListeners();
    }
    return ok;
  }

  Future<void> signOut() => _service.signOut();

  void clearMessages() {
    error = null;
    info = null;
    notifyListeners();
  }

  Future<bool> _run(Future<void> Function() action) async {
    busy = true;
    error = null;
    info = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on FirebaseAuthException catch (e) {
      error = _message(e);
      return false;
    } catch (_) {
      error = 'Something went wrong. Please try again.';
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  String _message(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'That email looks wrong.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Wrong email or password.';
      case 'email-already-in-use':
        return 'That email already has a save file.';
      case 'weak-password':
        return 'Password needs 6+ characters.';
      case 'network-request-failed':
        return 'No internet connection.';
      case 'too-many-requests':
        return 'Too many tries. Wait a bit.';
      case 'operation-not-allowed':
        return 'Enable this sign-in method in Firebase console.';
      default:
        return e.message ?? 'Login failed.';
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
