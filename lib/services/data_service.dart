import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:portal_berita_app/models/news_model.dart';
import 'package:portal_berita_app/models/comment_model.dart';

class DataService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _newsCollection = 'news';
  final String _commentsCollection = 'comments';

  // ==================== CRUD BERITA (HANYA URL) ====================

  Stream<List<NewsModel>> getNews() {
    return _firestore
        .collection(_newsCollection)
        .orderBy('dateCreated', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return NewsModel.fromFirestore(doc.data(), doc.id);
          }).toList();
        });
  }

  Future<void> addNews(NewsModel news) async {
    await _firestore.collection(_newsCollection).add(news.toMap());
  }

  Future<void> updateNews(NewsModel news) async {
    if (news.id == null) return;

    Map<String, dynamic> updateData = {
      'title': news.title,
      'content': news.content,
      if (news.imageUrl != null) 'imageUrl': news.imageUrl,
    };

    await _firestore
        .collection(_newsCollection)
        .doc(news.id)
        .update(updateData);
  }

  Future<void> deleteNews(String id, {String? imageUrl}) async {
    await _firestore.collection(_newsCollection).doc(id).delete();

    // Logika hapus gambar dari Storage DIHILANGKAN

    // Hapus semua komentar terkait
    final commentSnapshot = await _firestore
        .collection(_commentsCollection)
        .where('newsId', isEqualTo: id)
        .get();
    for (var doc in commentSnapshot.docs) {
      await doc.reference.delete();
    }
  }

  // ==================== CRUD KOMENTAR ====================

  Future<void> addComment(CommentModel comment) async {
    await _firestore.collection(_commentsCollection).add(comment.toMap());

    await _firestore.collection(_newsCollection).doc(comment.newsId).update({
      'commentCount': FieldValue.increment(1),
    });
  }

  Stream<List<CommentModel>> getCommentsForNews(String newsId) {
    return _firestore
        .collection(_commentsCollection)
        .where('newsId', isEqualTo: newsId)
        .orderBy('datePosted', descending: false)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return CommentModel.fromFirestore(doc.data(), doc.id);
          }).toList();
        });
  }

  Future<void> deleteComment(CommentModel comment) async {
    await _firestore.collection(_commentsCollection).doc(comment.id).delete();

    await _firestore.collection(_newsCollection).doc(comment.newsId).update({
      'commentCount': FieldValue.increment(-1),
    });
  }
}
