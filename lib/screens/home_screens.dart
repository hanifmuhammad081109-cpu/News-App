import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/articles.dart';
import 'package:flutter_application_1/screens/add_article_screens.dart';
import 'package:flutter_application_1/screens/article_detail_screens.dart';
import 'package:flutter_application_1/screens/search_article.dart';
import 'package:flutter_application_1/services/api_services.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Variabel penampung Future artikel dari Supabase
  late Future<List<Article>> _articlesFuture;

  @override
  void initState() {
    super.initState();
    _loadArticles();
  }

  void _loadArticles() {
    setState(() {
      _articlesFuture = ApiServices.fetchArticles();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Nusantara News',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF0D8ABC),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Cari Berita',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SearchArticleScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat Ulang',
            onPressed: _loadArticles,
          ),
        ],
      ),

      // Tombol Tambah Berita
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddArticleScreen()),
          );

          if (result == true) {
            _loadArticles();
          }
        },
        backgroundColor: const Color(0xFF0D8ABC),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),

      body: Column(
        children: [
          // Search Bar Shortcut ala Portal Berita (tvOne / iNews)
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SearchArticleScreen(),
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.fromLTRB(14, 12, 14, 6),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: Color(0xFF0D8ABC), size: 20),
                  const SizedBox(width: 10),
                  Text(
                    'Cari berita terkini, topik, peristiwa...',
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                  ),
                  const Spacer(),
                  Icon(Icons.tune_rounded, color: Colors.grey.shade400, size: 18),
                ],
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                _loadArticles();
                await _articlesFuture;
              },
              child: FutureBuilder<List<Article>>(
                future: _articlesFuture,
          builder: (context, snapshot) {
            // A. JIKA SEDANG MEMUAT DATA
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            // B. JIKA TERJADI ERROR
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Gagal mengambil data dari Supabase:\n${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: _loadArticles,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
              );
            }

            // C. AMBIL DATA ARTIKEL
            final articles = snapshot.data ?? [];

            if (articles.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.article_outlined, size: 64, color: Colors.grey),
                      const SizedBox(height: 12),
                      const Text(
                        'Belum ada berita di database.',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const AddArticleScreen(),
                            ),
                          );
                          if (result == true) {
                            _loadArticles();
                          }
                        },
                        icon: const Icon(Icons.add),
                        label: const Text('Tambah Berita Sekarang'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0D8ABC),
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            // D. TAMPILKAN SEMUA ARTIKEL KE DALAM LISTVIEW
            return ListView.builder(
              itemCount: articles.length,
              padding: const EdgeInsets.all(12),
              itemBuilder: (context, index) {
                final article = articles[index];

                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ArticleDetailScreen(
                            articleIdOrSlug: article.id.toString(),
                          ),
                        ),
                      );

                      if (result == true) {
                        _loadArticles();
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. Gambar Thumbnail
                          if (article.thumbnailUrl != null)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                article.thumbnailUrl!,
                                width: 90,
                                height: 90,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                  width: 90,
                                  height: 90,
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.image_not_supported),
                                ),
                              ),
                            ),
                          const SizedBox(width: 12),

                          // 2. Teks Info Berita
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    // Badge Kategori
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF0D8ABC).withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        article.category.name,
                                        style: const TextStyle(
                                          color: Color(0xFF0D8ABC),
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    // Tombol Edit Cepat Langsung di Kartu
                                    IconButton(
                                      icon: const Icon(Icons.edit_outlined, size: 18),
                                      tooltip: 'Edit Berita',
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                      onPressed: () async {
                                        final updated = await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => AddArticleScreen(
                                              articleToEdit: article,
                                            ),
                                          ),
                                        );
                                        if (updated == true) {
                                          _loadArticles();
                                        }
                                      },
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),

                                // Judul Berita
                                Text(
                                  article.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 6),

                                // Penulis & Views
                                Row(
                                  children: [
                                    Icon(Icons.person, size: 12, color: Colors.grey[600]),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        article.author.name,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey[600],
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Icon(Icons.remove_red_eye, size: 12, color: Colors.grey[600]),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${article.views}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    ),
  ],
),
);
  }
}