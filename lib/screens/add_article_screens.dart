import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/articles.dart';
import 'package:flutter_application_1/services/api_services.dart';

class AddArticleScreen extends StatefulWidget {
  final Article? articleToEdit;

  const AddArticleScreen({super.key, this.articleToEdit});

  @override
  State<AddArticleScreen> createState() => _AddArticleScreenState();
}

class _AddArticleScreenState extends State<AddArticleScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controller untuk mengambil teks dari inputan user
  late final TextEditingController _titleController;
  late final TextEditingController _slugController;
  late final TextEditingController _summaryController;
  late final TextEditingController _contentController;
  late final TextEditingController _thumbnailController;

  // Nilai default untuk Foreign key (karena database pakai id)
  final int _categoryId = 1;
  final int _authorId = 1;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final article = widget.articleToEdit;
    _titleController = TextEditingController(text: article?.title ?? '');
    _slugController = TextEditingController(text: article?.slug ?? '');
    _summaryController = TextEditingController(text: article?.summary ?? '');
    _contentController = TextEditingController(text: article?.content ?? '');
    _thumbnailController = TextEditingController(text: article?.thumbnailUrl ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _slugController.dispose();
    _summaryController.dispose();
    _contentController.dispose();
    _thumbnailController.dispose();
    super.dispose();
  }

  void _submitData() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final slug = _slugController.text.trim().isNotEmpty
          ? _slugController.text.trim()
          : _titleController.text
              .trim()
              .toLowerCase()
              .replaceAll(RegExp(r'\s+'), '-');

      final thumbnailUrl = _thumbnailController.text.trim().isNotEmpty
          ? _thumbnailController.text.trim()
          : 'https://picsum.photos/800/400';

      // Siapkan data dalam bentuk Map yang sesuai struktur backend Supabase
      final articleData = {
        "title": _titleController.text.trim(),
        "slug": slug,
        "summary": _summaryController.text.trim(),
        "content": _contentController.text.trim(),
        "thumbnail_url": thumbnailUrl,
        "category_id": _categoryId,
        "author_id": _authorId,
        "status": "published",
        "is_featured": false,
        "is_breaking": false,
      };

      try {
        final bool isEditing = widget.articleToEdit != null;
        bool success;

        if (isEditing) {
          success = await ApiServices.updateArticle(
            widget.articleToEdit!.id,
            articleData,
          );
        } else {
          success = await ApiServices.createArticle(articleData);
        }

        if (!mounted) return;
        setState(() => _isLoading = false);

        if (success) {
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isEditing
                    ? 'Berita berhasil diperbarui!'
                    : 'Berita berhasil ditambahkan!',
              ),
            ),
          );
        } else {
          throw Exception('Gagal menyimpan ke server');
        }
      } catch (e) {
        if (!mounted) return;
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Terjadi kesalahan: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.articleToEdit != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Berita' : 'Tambah Berita Baru'),
        backgroundColor: const Color(0xFF0D8ABC),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Judul Berita',
                  border: OutlineInputBorder(),
                ),
                validator: (val) =>
                    val == null || val.trim().isEmpty ? 'Judul wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _slugController,
                decoration: const InputDecoration(
                  labelText: 'Slug (Opsional, misal: judul-berita)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _summaryController,
                decoration: const InputDecoration(
                  labelText: 'Ringkasan Singkat',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
                validator: (val) =>
                    val == null || val.trim().isEmpty ? 'Ringkasan wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _contentController,
                decoration: const InputDecoration(
                  labelText: 'Isi Konten Berita Lengkap',
                  border: OutlineInputBorder(),
                ),
                maxLines: 5,
                validator: (val) =>
                    val == null || val.trim().isEmpty ? 'Konten wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _thumbnailController,
                decoration: const InputDecoration(
                  labelText: 'URL Gambar Thumbnail (Opsional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0D8ABC),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _isLoading ? null : _submitData,
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          isEditing ? 'Perbarui Berita' : 'Simpan Berita',
                          style: const TextStyle(fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}