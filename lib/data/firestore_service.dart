import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/notice_model.dart';
import '../domain/announcement_with_id.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // -----------------------------
  // NOTICE OPERATIONS
  // -----------------------------
  CollectionReference get noticesRef => _db.collection('notices');

  Stream<List<NoticeModel>> streamNotices() {
    return noticesRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => NoticeModel.fromDoc(doc)).toList(),
        );
  }

  Future<void> addNotice({
    required String title,
    required String description,
    required String postedBy,
  }) async {
    await noticesRef.add({
      'title': title,
      'description': description,
      'postedBy': postedBy,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateNotice({
    required String id,
    required String title,
    required String description,
  }) async {
    await noticesRef.doc(id).update({
      'title': title,
      'description': description,
    });
  }

  Future<void> deleteNotice(String id) async {
    await noticesRef.doc(id).delete();
  }

  // -----------------------------
  // ANNOUNCEMENT OPERATIONS
  // -----------------------------
  CollectionReference get announcementsRef => _db.collection('announcements');

  Stream<List<Announcement>> streamAnnouncements() {
    return announcementsRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Announcement.fromDoc(doc)).toList(),
        );
  }

  Future<void> addAnnouncement({
    required String title,
    required String content,
    required String postedBy,
  }) async {
    await announcementsRef.add({
      'title': title,
      'content': content,
      'postedBy': postedBy,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateAnnouncement({
    required String id,
    required String title,
    required String content,
  }) async {
    await announcementsRef.doc(id).update({'title': title, 'content': content});
  }

  Future<void> deleteAnnouncement(String id) async {
    await announcementsRef.doc(id).delete();
  }
}
