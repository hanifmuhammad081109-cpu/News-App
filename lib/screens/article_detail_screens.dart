import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/articles.dart';
import 'package:flutter_application_1/services/api_services.dart';

class ArticleDetailScreen extends StatefulWidget {
  final String articleIdOrSlug;

  const ArticleDetailScreen({super.key, required this.articleIdOrSlug});

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  late Future<Article> _articleDetailFuture;

  @override
  void initState() {
    super.initState();
    _loadArticleDetail();
  }

  void _loadArticleDetail() {
    setState(() {
      _articleDetailFuture = ApiServices.fetchArticleDetail(widget.articleIdOrSlug);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Berita'),
        backgroundColor: const Color(0xFF0D8ABC),
        foregroundColor: Colors.white,
        actions: [
          // FutureBuilder untuk mengecek hak akses tombol Edit & Hapus
          FutureBuilder<Article>(
            future: _articleDetailFuture,
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const SizedBox();
              final article = snapshot.data!;

              // SIMULASI HAK AKSES:
              // Misalkan user yang sedang login saat ini memiliki ID = 1.
              // Tombol Edit & Delete hanya muncul jika penulis artikel ini adalah ID 1.
              const int currentLoggedInUserId = 1;

              if (article.author.id != currentLoggedInUserId) {
                return const SizedBox(); // Sembunyikan tombol jika bukan pembuatnya!
              }

              return Row(
                children: [
                  // Tombol Edit
                  IconButton(
                    icon: const Icon(Icons.edit),
                    tooltip: 'Edit Berita',
                    onPressed: () {
                      // Nanti kita arahkan ke form edit di sini
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Fitur Edit akan segera dibuat!')),
                      );
                    },
                  ),
                  // Tombol Hapus (Delete)
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.white),
                    tooltip: 'Hapus Berita',
                    onPressed: () async {
                      // Munculkan dialog konfirmasi sebelum menghapus
                      bool? confirm = await showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Hapus Berita'),
                          content: const Text('Yakin ingin menghapus artikel ini?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Batal'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Hapus', style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        bool success = await ApiServices.deleteArticle(article.id);
                        if (success) {
                          // Kembali ke halaman sebelumnya dan bawa tanda true untuk refresh
                          Navigator.pop(context, true); 
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Berita berhasil dihapus!')),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Gagal menghapus berita.')),
                          );
                        }
                      }
                    },
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<Article>(
        future: _articleDetailFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Gagal memuat artikel: ${snapshot.error}'),
            );
          }

          final article = snapshot.data;
          if (article == null) {
            return const Center(child: Text('Artikel tidak ditemukan.'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Kategori & Views
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D8ABC).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        article.category.name,
                        style: const TextStyle(
                          color: Color(0xFF0D8ABC),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Text(
                      'Views: ${article.views}',
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Judul Berita
                Text(
                  article.title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),

                // Info Penulis
                Text(
                  'Oleh: ${article.author.name}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 16),

                // Gambar Thumbnail Utama
                if (article.thumbnailUrl != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      article.thumbnailUrl!,
                      width: double.infinity,
                      height: 200,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 200,
                        color: Colors.grey[300],
                        child: const Icon(Icons.image_not_supported),
                      ),
                    ),
                  ),
                const SizedBox(height: 16),

                // Isi Konten Lengkap Berita
                Text(
                  article.content ?? article.summary ?? 'Tidak ada konten.',
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}