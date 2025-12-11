import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:portal_berita_app/models/comment_model.dart';
import 'package:portal_berita_app/models/news_model.dart';
import 'package:portal_berita_app/services/auth_service.dart';
import 'package:portal_berita_app/services/data_service.dart';
import 'package:timeago/timeago.dart' as timeago;

final _globalDataService = DataService();

class NewsDetailScreen extends StatelessWidget {
  final NewsModel news;
  const NewsDetailScreen({super.key, required this.news});

  @override
  Widget build(BuildContext context) {
    // 1. Menyediakan NewsModel untuk CommentInput
    return Provider<NewsModel>.value(
      value: news,
      // 2. Menyediakan Stream Komentar (List<CommentModel>) untuk CommentList
      child: StreamProvider<List<CommentModel>>.value(
        value: _globalDataService.getCommentsForNews(news.id!),
        initialData: const [],
        child: Scaffold(
          appBar: AppBar(title: const Text('Detail Berita')),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Gambar Berita
                if (news.imageUrl != null && news.imageUrl!.startsWith('http'))
                  Image.network(
                    news.imageUrl!,
                    height: 250,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 250,
                      color: Colors.grey[200],
                      child: const Center(child: Text('Gagal memuat gambar')),
                    ),
                  ),

                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        news.title,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Diterbitkan ${timeago.format(news.dateCreated)}',
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                      ),
                      const Divider(height: 30),
                      Text(
                        news.content,
                        style: const TextStyle(fontSize: 16, height: 1.5),
                      ),
                      const Divider(height: 30),

                      // Komentar Section
                      const Text(
                        'Komentar',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Widget Input Komentar
                      const CommentInput(),
                      const SizedBox(height: 10),
                      // Widget Daftar Komentar
                      const CommentList(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CommentInput extends StatefulWidget {
  const CommentInput({super.key});

  @override
  State<CommentInput> createState() => _CommentInputState();
}

class _CommentInputState extends State<CommentInput> {
  final _commentController = TextEditingController();
  // Service diinisialisasi di State (OK)
  final _dataService = DataService();
  final _authService = AuthService();
  bool _isLoading = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _submitComment(NewsModel news) async {
    if (_commentController.text.trim().isEmpty) return;
    final user = _authService.getCurrentUser();

    if (user == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Anda harus login untuk berkomentar.')),
        );
      }
      return;
    }

    if (!mounted) return;

    setState(() => _isLoading = true);

    final comment = CommentModel(
      newsId: news.id!,
      authorId: user.uid,
      authorName: user.displayName ?? user.email!.split('@')[0],
      content: _commentController.text.trim(),
      datePosted: DateTime.now(),
    );

    try {
      await _dataService.addComment(comment);
      _commentController.clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menambahkan komentar: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Mengakses NewsModel dari Provider (yang disediakan di NewsDetailScreen)
    final news = Provider.of<NewsModel>(context, listen: false);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _commentController,
              decoration: InputDecoration(
                hintText: 'Tulis komentar...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 10,
                ),
              ),
              maxLines: null,
            ),
          ),
          const SizedBox(width: 8),
          _isLoading
              ? const CircularProgressIndicator()
              : IconButton(
                  icon: const Icon(Icons.send, color: Colors.blue),
                  onPressed: () => _submitComment(news),
                ),
        ],
      ),
    );
  }
}

class CommentList extends StatelessWidget {
  const CommentList({super.key});

  // Inisialisasi services di luar build untuk efisiensi
  static final _authService = AuthService();
  static final _dataService = DataService();

  @override
  Widget build(BuildContext context) {
    // Mengakses daftar komentar dari StreamProvider
    final comments = Provider.of<List<CommentModel>>(context);
    final currentUserId = _authService.getCurrentUser()?.uid;

    if (comments.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(8.0),
        child: Text('Belum ada komentar.'),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: comments.length,
      itemBuilder: (context, index) {
        final comment = comments[index];
        final isAuthor = comment.authorId == currentUserId;

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: ListTile(
            title: Text(
              comment.authorName,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(comment.content),
                const SizedBox(height: 4),
                Text(
                  timeago.format(comment.datePosted),
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                ),
              ],
            ),
            trailing: isAuthor
                ? IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                    // Menggunakan _dataService yang diinisialisasi static
                    onPressed: () async {
                      await _dataService.deleteComment(comment);
                    },
                  )
                : null,
          ),
        );
      },
    );
  }
}
