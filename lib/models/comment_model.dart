import 'package:cloud_firestore/cloud_firestore.dart';

class CommentModel {
  final String? id;
  final String newsId;
  final String authorId;
  final String authorName;
  final String content;
  final DateTime datePosted;

  CommentModel({
    this.id,
    required this.newsId,
    required this.authorId,
    required this.authorName,
    required this.content,
    required this.datePosted,
  });

  factory CommentModel.fromFirestore(Map<String, dynamic> data, String id) {
    return CommentModel(
      id: id,
      newsId: data['newsId'] ?? '',
      authorId: data['authorId'] ?? '',
      authorName: data['authorName'] ?? 'Anonim',
      content: data['content'] ?? '',
      datePosted: (data['datePosted'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'newsId': newsId,
      'authorId': authorId,
      'authorName': authorName,
      'content': content,
      'datePosted': datePosted,
    };
  }
}
