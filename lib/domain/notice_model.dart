import 'package:cloud_firestore/cloud_firestore.dart';

class NoticeModel {
  final String id;
  final String title;
  final String description;
  final String postedBy;
  final DateTime createdAt;

  NoticeModel({
    required this.id,
    required this.title,
    required this.description,
    required this.postedBy,
    required this.createdAt,
  });

  factory NoticeModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    final ts = data['createdAt'] as Timestamp?;
    return NoticeModel(
      id: doc.id,
      title: data['title']?.toString() ?? '',
      description: data['description']?.toString() ?? '',
      postedBy: data['postedBy']?.toString() ?? '',
      createdAt: ts?.toDate() ?? DateTime.now(),
    );
  }
}
