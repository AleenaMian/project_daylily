import 'package:cloud_firestore/cloud_firestore.dart';

class Quest {
  const Quest({
    required this.id,
    required this.title,
    required this.subject,
    required this.description,
    required this.due,
    required this.priority,
    this.done = false,
    this.rewarded = false,
  });

  final String id;
  final String title;
  final String subject;
  final String description;
  final DateTime due;
  final int priority; // 0 low, 1 medium, 2 high
  final bool done;
  final bool rewarded; // XP already paid out (prevents un/re-tick farming)

  factory Quest.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? {};
    return Quest(
      id: doc.id,
      title: (m['title'] ?? '') as String,
      subject: (m['subject'] ?? 'Other') as String,
      description: (m['description'] ?? '') as String,
      due: (m['due'] as Timestamp?)?.toDate() ?? DateTime.now(),
      priority: (m['priority'] as num?)?.toInt() ?? 1,
      done: m['done'] == true,
      rewarded: m['rewarded'] == true,
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'subject': subject,
        'description': description,
        'due': Timestamp.fromDate(due),
        'priority': priority,
        'done': done,
        'rewarded': rewarded,
      };
}
