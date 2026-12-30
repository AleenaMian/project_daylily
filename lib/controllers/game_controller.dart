import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../core/constants.dart';
import '../models/note.dart';
import '../models/profile.dart';
import '../models/quest.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

/// Holds the signed-in player's live data (profile, quests, notes).
/// Re-binds automatically when the user logs in / out.
class GameController extends ChangeNotifier {
  GameController(this._db);

  final FirestoreService _db;

  String? _uid;
  StreamSubscription<Profile>? _profileSub;
  StreamSubscription<List<Quest>>? _questSub;
  StreamSubscription<List<Note>>? _noteSub;

  Profile profile = const Profile(name: 'Player', xp: 0);
  List<Quest> quests = const [];
  List<Note> notes = const [];
  bool questsLoaded = false;
  bool warned = false; // "due soon" dialog shown this session

  void bindUser(User? user) {
    if (user?.uid == _uid) return;
    _cancel();
    _uid = user?.uid;
    quests = const [];
    notes = const [];
    questsLoaded = false;
    warned = false;
    profile = Profile(name: playerName(user), xp: 0);
    if (user == null) return;

    final uid = user.uid;
    final name = playerName(user);
    _db.ensureProfile(uid, name).catchError(_report);
    _profileSub = _db.profile(uid, name).listen((p) {
      profile = p;
      notifyListeners();
    }, onError: _report);
    _questSub = _db.quests(uid).listen((q) {
      quests = q;
      questsLoaded = true;
      notifyListeners();
    }, onError: _report);
    _noteSub = _db.notes(uid).listen((n) {
      notes = n;
      notifyListeners();
    }, onError: _report);
  }

  /// Returns true if this tick paid out XP (so the UI can celebrate).
  bool toggleQuest(Quest q) {
    final uid = _uid;
    if (uid == null) return false;
    final pays = !q.done && !q.rewarded;
    _db.setQuestDone(uid, q, !q.done).catchError(_report);
    return pays;
  }

  Future<void> addQuest(Quest q) async {
  final uid = _uid;

  if (uid == null) {
    throw Exception('User is not signed in.');
  }

  await _db.addQuest(uid, q);
}

  void deleteQuest(Quest q) {
    final uid = _uid;
    if (uid != null) _db.deleteQuest(uid, q.id).catchError(_report);
  }

  void saveNote(Note n) {
    final uid = _uid;
    if (uid != null) _db.saveNote(uid, n).catchError(_report);
  }

  void deleteNote(Note n) {
    final uid = _uid;
    if (uid != null && n.id != null) _db.deleteNote(uid, n.id!).catchError(_report);
  }

  void awardFocusXp() {
    final uid = _uid;
    if (uid != null) _db.addXp(uid, xpPerFocus).catchError(_report);
  }

  void _report(Object e) => debugPrint('Firestore error: $e');

  void _cancel() {
    _profileSub?.cancel();
    _questSub?.cancel();
    _noteSub?.cancel();
  }

  @override
  void dispose() {
    _cancel();
    super.dispose();
  }
}
