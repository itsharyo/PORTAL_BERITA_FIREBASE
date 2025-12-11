import 'package:flutter/material.dart';
import 'package:portal_berita_app/models/news_model.dart';
import 'package:portal_berita_app/services/data_service.dart';
import 'package:portal_berita_app/services/auth_service.dart';

class NewsCrudForm extends StatefulWidget {
  final NewsModel? newsToEdit;
  const NewsCrudForm({super.key, this.newsToEdit});

  @override
  State<NewsCrudForm> createState() => _NewsCrudFormState();
}

class _NewsCrudFormState extends State<NewsCrudForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _dataService = DataService();
  final _authService = AuthService();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.newsToEdit != null) {
      _titleController.text = widget.newsToEdit!.title;
      _contentController.text = widget.newsToEdit!.content;
      _imageUrlController.text = widget.newsToEdit!.imageUrl ?? '';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  // Validasi URL sederhana
  String? _validateUrl(String? value) {
    if (value == null || value.isEmpty) return null;
    final urlRegex = RegExp(r'^(http|https):\/\/[^ "]+$');
    if (!urlRegex.hasMatch(value)) {
      return 'Masukkan URL yang valid (diawali http/https).';
    }
    return null;
  }

  void _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (!mounted) return;

    setState(() => _isLoading = true);

    final currentUser = _authService.getCurrentUser();
    if (currentUser == null) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Anda harus login!')));
      setState(() => _isLoading = false);
      return;
    }

    final String? finalImageUrl = _imageUrlController.text.trim().isEmpty
        ? null
        : _imageUrlController.text.trim();

    try {
      final newsData = NewsModel(
        title: _titleController.text.trim(),
        content: _contentController.text.trim(),
        authorId: currentUser.uid,
        dateCreated: widget.newsToEdit?.dateCreated ?? DateTime.now(),
        id: widget.newsToEdit?.id,
        imageUrl: finalImageUrl,
      );

      if (widget.newsToEdit == null) {
        await _dataService.addNews(newsData);
      } else {
        await _dataService.updateNews(newsData);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Berita berhasil ${widget.newsToEdit == null ? 'diterbitkan' : 'diperbarui'}!',
            ),
          ),
        );
        Navigator.pop(context);
        if (widget.newsToEdit != null) Navigator.pop(context);
      }
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.newsToEdit != null;
    final currentImageUrl = _imageUrlController.text;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Berita' : 'Buat Berita Baru'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Input Gambar URL
              TextFormField(
                controller: _imageUrlController,
                decoration: const InputDecoration(
                  labelText: 'URL Gambar Berita (Opsional)',
                  hintText: 'Misal: https://example.com/image.jpg',
                  prefixIcon: Icon(Icons.link),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.url,
                validator: _validateUrl,
                onChanged: (value) {
                  setState(() {});
                },
              ),

              const SizedBox(height: 10),

              // Pratinjau Gambar dari URL
              if (currentImageUrl.isNotEmpty &&
                  currentImageUrl.startsWith('http'))
                Container(
                  height: 150,
                  margin: const EdgeInsets.only(bottom: 20),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      currentImageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: Colors.red[100],
                        child: const Center(
                          child: Text(
                            'Gagal memuat gambar dari URL',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ),
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          height: 150,
                          color: Colors.grey[200],
                          child: const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        );
                      },
                    ),
                  ),
                )
              else
                Container(
                  height: 100,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Text('Masukkan URL gambar di atas'),
                  ),
                ),

              const SizedBox(height: 20),

              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Judul Berita',
                  border: OutlineInputBorder(),
                ),
                validator: (val) =>
                    val!.isEmpty ? 'Judul tidak boleh kosong.' : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _contentController,
                decoration: const InputDecoration(
                  labelText: 'Isi Berita (Konten)',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
                maxLines: 10,
                keyboardType: TextInputType.multiline,
                validator: (val) =>
                    val!.isEmpty ? 'Konten berita tidak boleh kosong.' : null,
              ),
              const SizedBox(height: 30),

              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _submitForm,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      child: Text(
                        isEditing ? 'SIMPAN PERUBAHAN' : 'TERBITKAN BERITA',
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
