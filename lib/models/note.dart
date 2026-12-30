import 'package:cloud_firestore/cloud_firestore.dart';

class Note {
  const Note({
    this.id,
    required this.title,
    required this.category,
    required this.content,
    required this.updatedAt,
  });

  final String? id;
  final String title;
  final String category;
  final String content;
  final DateTime updatedAt;

  factory Note.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? {};
    return Note(
      id: doc.id,
      title: (m['title'] ?? '') as String,
      category: (m['category'] ?? 'Other') as String,
      content: (m['content'] ?? '') as String,
      updatedAt: (m['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'category': category,
        'content': content,
        'updatedAt': FieldValue.serverTimestamp(),
      };
}
