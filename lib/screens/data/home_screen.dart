import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:portal_berita_app/models/news_model.dart';
import 'package:portal_berita_app/models/user_profile_model.dart';
import 'package:portal_berita_app/screens/data/news_crud_form.dart';
import 'package:portal_berita_app/screens/data/news_detail_screen.dart';
import 'package:portal_berita_app/screens/profile/profile_screen.dart';
import 'package:portal_berita_app/services/auth_service.dart';
import 'package:portal_berita_app/services/data_service.dart';
import 'package:timeago/timeago.dart' as timeago;

class HomeScreen extends StatelessWidget {
  final String uid;
  const HomeScreen({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    final dataService = DataService();

    return MultiProvider(
      providers: [
        StreamProvider<List<NewsModel>>.value(
          value: dataService.getNews(),
          initialData: const [],
        ),
        StreamProvider<UserProfileModel?>.value(
          value: AuthService().getUserProfile(uid),
          initialData: null,
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Portal Berita'),
          actions: [
            IconButton(
              icon: const Icon(Icons.person),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProfileScreen(uid: uid),
                  ),
                );
              },
            ),
          ],
        ),
        body: Consumer<List<NewsModel>>(
          builder: (context, newsList, child) {
            if (newsList.isEmpty) {
              return const Center(
                child: Text('Belum ada berita yang diterbitkan.'),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: newsList.length,
              itemBuilder: (context, index) {
                final news = newsList[index];
                return NewsCard(news: news, currentUid: uid);
              },
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const NewsCrudForm()),
            );
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}

class NewsCard extends StatelessWidget {
  final NewsModel news;
  final String currentUid;
  const NewsCard({super.key, required this.news, required this.currentUid});

  @override
  Widget build(BuildContext context) {
    final isAuthor = news.authorId == currentUid;
    final dataService = DataService();

    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NewsDetailScreen(news: news),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar Berita (Menggunakan URL)
            if (news.imageUrl != null && news.imageUrl!.startsWith('http'))
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
                child: Image.network(
                  news.imageUrl!,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 200,
                    color: Colors.grey[200],
                    child: const Center(child: Text('Gagal memuat gambar')),
                  ),
                ),
              ),

            Padding(
              padding: const EdgeInsets.all(15.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    news.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    news.content,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        timeago.format(news.dateCreated),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.blue,
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.comment,
                            size: 16,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 4),
                          Text('${news.commentCount}'),
                        ],
                      ),
                    ],
                  ),

                  if (isAuthor) ...[
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Tombol Edit
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    NewsCrudForm(newsToEdit: news),
                              ),
                            );
                          },
                          child: const Text('Edit'),
                        ),
                        // Tombol Hapus
                        TextButton(
                          onPressed: () async {
                            final confirm =
                                await showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Hapus Berita'),
                                    content: const Text(
                                      'Anda yakin ingin menghapus berita ini?',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context, false),
                                        child: const Text('Batal'),
                                      ),
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context, true),
                                        child: const Text(
                                          'Hapus',
                                          style: TextStyle(color: Colors.red),
                                        ),
                                      ),
                                    ],
                                  ),
                                ) ??
                                false;

                            if (confirm) {
                              await dataService.deleteNews(
                                news.id!,
                                imageUrl: news.imageUrl,
                              );
                            }
                          },
                          child: const Text(
                            'Hapus',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
