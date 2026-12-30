import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants.dart';
import '../models/note.dart';
import '../models/profile.dart';
import '../models/quest.dart';

/// All Firestore access lives here.
///
/// users/{uid}                 -> { name, xp }
/// users/{uid}/quests/{id}     -> Quest
/// users/{uid}/notes/{id}      -> Note
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _user(String uid) =>
      _db.collection('users').doc(uid);

  CollectionReference<Map<String, dynamic>> _quests(String uid) =>
      _user(uid).collection('quests');

  CollectionReference<Map<String, dynamic>> _notes(String uid) =>
      _user(uid).collection('notes');

  // ---- profile ----
  Future<void> ensureProfile(String uid, String name) async {
    final ref = _user(uid);
    final snap = await ref.get();
    if (!snap.exists) {
      await ref.set({'name': name, 'xp': 0, 'createdAt': FieldValue.serverTimestamp()});
    }
  }

  Stream<Profile> profile(String uid, String fallbackName) => _user(uid)
      .snapshots()
      .map((s) => Profile.fromMap(s.data(), fallbackName: fallbackName));

  Future<void> addXp(String uid, int amount) =>
      _user(uid).set({'xp': FieldValue.increment(amount)}, SetOptions(merge: true));

  // ---- quests ----
  Stream<List<Quest>> quests(String uid) => _quests(uid)
      .orderBy('due')
      .snapshots()
      .map((s) => s.docs.map(Quest.fromDoc).toList());

  Future<void> addQuest(String uid, Quest q) async {
    await _quests(uid).add(q.toMap());
  }

  /// Ticks / unticks a quest. XP is paid once per quest (batch = works offline).
  Future<void> setQuestDone(String uid, Quest q, bool done) {
    final batch = _db.batch();
    final updates = <String, Object?>{'done': done};
    if (done && !q.rewarded) {
      updates['rewarded'] = true;
      batch.set(_user(uid), {'xp': FieldValue.increment(xpPerQuest)},
          SetOptions(merge: true));
    }
    batch.update(_quests(uid).doc(q.id), updates);
    return batch.commit();
  }

  Future<void> deleteQuest(String uid, String id) => _quests(uid).doc(id).delete();

  // ---- notes ----
  Stream<List<Note>> notes(String uid) => _notes(uid)
      .orderBy('updatedAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map(Note.fromDoc).toList());

  Future<void> saveNote(String uid, Note n) async {
    if (n.id == null) {
      await _notes(uid).add(n.toMap());
    } else {
      await _notes(uid).doc(n.id).update(n.toMap());
    }
  }

  Future<void> deleteNote(String uid, String id) => _notes(uid).doc(id).delete();
}
