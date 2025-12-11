import 'package:cloud_firestore/cloud_firestore.dart';

class NewsModel {
  final String? id;
  final String title;
  final String content;
  final String authorId;
  final String? imageUrl;
  final DateTime dateCreated;
  final int commentCount;

  NewsModel({
    this.id,
    required this.title,
    required this.content,
    required this.authorId,
    this.imageUrl,
    required this.dateCreated,
    this.commentCount = 0,
  });

  factory NewsModel.fromFirestore(Map<String, dynamic> data, String id) {
    return NewsModel(
      id: id,
      title: data['title'] ?? '',
      content: data['content'] ?? '',
      authorId: data['authorId'] ?? '',
      imageUrl: data['imageUrl'],
      dateCreated: (data['dateCreated'] as Timestamp).toDate(),
      commentCount: data['commentCount'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'content': content,
      'authorId': authorId,
      'imageUrl': imageUrl,
      'dateCreated': dateCreated,
      'commentCount': commentCount,
    };
  }
}
