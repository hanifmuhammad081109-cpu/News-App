import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/articles.dart';
import 'package:flutter_application_1/screens/article_detail_screens.dart';
import 'package:flutter_application_1/services/api_services.dart';

/// Model Kategori Berita ala iNews & tvOne
class NewsCategory {
  final String name;
  final String slug;
  final IconData icon;

  const NewsCategory({
    required this.name,
    required this.slug,
    required this.icon,
  });
}

class SearchArticleScreen extends StatefulWidget {
  const SearchArticleScreen({super.key});

  @override
  State<SearchArticleScreen> createState() => _SearchArticleScreenState();
}

class _SearchArticleScreenState extends State<SearchArticleScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  // Daftar Kategori Berita khas tvOne & iNews
  static const List<NewsCategory> _categories = [
    NewsCategory(name: 'Semua', slug: 'semua', icon: Icons.grid_view_rounded),
    NewsCategory(name: 'Nasional', slug: 'nasional', icon: Icons.flag_rounded),
    NewsCategory(name: 'Politik', slug: 'politik', icon: Icons.account_balance_rounded),
    NewsCategory(name: 'Hukum & Kriminal', slug: 'hukum', icon: Icons.gavel_rounded),
    NewsCategory(name: 'Ekonomi & Bisnis', slug: 'ekonomi', icon: Icons.trending_up_rounded),
    NewsCategory(name: 'Internasional', slug: 'internasional', icon: Icons.public_rounded),
    NewsCategory(name: 'Bola & Sport', slug: 'sport', icon: Icons.sports_soccer_rounded),
    NewsCategory(name: 'Daerah', slug: 'daerah', icon: Icons.location_city_rounded),
    NewsCategory(name: 'Teknologi', slug: 'teknologi', icon: Icons.devices_other_rounded),
    NewsCategory(name: 'Otomotif', slug: 'otomotif', icon: Icons.directions_car_rounded),
    NewsCategory(name: 'Lifestyle', slug: 'lifestyle', icon: Icons.favorite_rounded),
    NewsCategory(name: 'Hiburan', slug: 'hiburan', icon: Icons.movie_filter_rounded),
    NewsCategory(name: 'Religi', slug: 'religi', icon: Icons.menu_book_rounded),
  ];

  // Topik Hangat / Trending ala tvOne & iNews
  static const List<String> _trendingTopics = [
    '#TimnasIndonesia',
    '#Pilpres',
    '#HukumKPK',
    '#IbuKotaNusantara',
    '#EkonomiBisnis',
    '#BencanaAlam',
    '#OtomotifEV',
    '#TeknologiAI',
  ];

  // Riwayat Pencarian Terakhir
  final List<String> _recentSearches = [
    'Timnas Indonesia',
    'KPK',
    'Harga Beras',
  ];

  List<Article> _allArticles = [];
  List<Article> _filteredArticles = [];
  bool _isLoading = true;
  String? _errorMessage;

  // Filter & Urutan
  NewsCategory _selectedCategory = _categories[0]; // Default: 'Semua'
  String _sortBy = 'terbaru'; // 'terbaru' atau 'populer'

  @override
  void initState() {
    super.initState();
    _fetchArticles();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  // Mengambil artikel dari server
  Future<void> _fetchArticles() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final articles = await ApiServices.fetchArticles();
      if (!mounted) return;
      setState(() {
        _allArticles = articles;
        _isLoading = false;
      });
      _applyFilter();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Gagal memuat berita: $e';
      });
    }
  }

  // Logika pencarian & penyaringan kategori
  void _applyFilter() {
    final query = _searchController.text.trim().toLowerCase();

    List<Article> results = _allArticles.where((article) {
      // 1. Filter Kata Kunci
      final titleMatch = article.title.toLowerCase().contains(query);
      final summaryMatch = article.summary?.toLowerCase().contains(query) ?? false;
      final contentMatch = article.content?.toLowerCase().contains(query) ?? false;
      final tagMatch = article.tags.any((tag) => tag.toLowerCase().contains(query));

      final matchesQuery = query.isEmpty || titleMatch || summaryMatch || contentMatch || tagMatch;

      // 2. Filter Kategori ala tvOne / iNews
      final matchesCategory = _matchesCategory(article, _selectedCategory);

      return matchesQuery && matchesCategory;
    }).toList();

    // 3. Pengurutan (Sorting)
    if (_sortBy == 'terbaru') {
      results.sort((a, b) {
        if (a.publishedAt != null && b.publishedAt != null) {
          return b.publishedAt!.compareTo(a.publishedAt!);
        }
        return b.id.compareTo(a.id);
      });
    } else if (_sortBy == 'populer') {
      results.sort((a, b) => b.views.compareTo(a.views));
    }

    setState(() {
      _filteredArticles = results;
    });
  }

  // Pencocokan kategori dinamis & cerdas
  bool _matchesCategory(Article article, NewsCategory cat) {
    if (cat.slug == 'semua') return true;

    final catName = article.category.name.toLowerCase();
    final catSlug = article.category.slug.toLowerCase();
    final target = cat.slug.toLowerCase();

    // Cek kesamaan kategori dari database
    if (catName.contains(target) || catSlug.contains(target)) return true;

    // Pemetaan kategori cerdas sesuai berita tvOne / iNews
    switch (target) {
      case 'hukum':
        if (catName.contains('hukum') || catName.contains('kriminal') || catName.contains('polisi') || catName.contains('sidang')) return true;
        break;
      case 'ekonomi':
        if (catName.contains('ekonomi') || catName.contains('bisnis') || catName.contains('uang') || catName.contains('pasar') || catName.contains('saham')) return true;
        break;
      case 'sport':
        if (catName.contains('sport') || catName.contains('olahraga') || catName.contains('bola') || catName.contains('sepakbola')) return true;
        break;
      case 'politik':
        if (catName.contains('politik') || catName.contains('pemilu') || catName.contains('dpr') || catName.contains('parpol')) return true;
        break;
      case 'hiburan':
        if (catName.contains('hiburan') || catName.contains('seleb') || catName.contains('artis') || catName.contains('film')) return true;
        break;
      case 'teknologi':
        if (catName.contains('tekno') || catName.contains('gadget') || catName.contains('it')) return true;
        break;
      case 'religi':
        if (catName.contains('religi') || catName.contains('islam') || catName.contains('agama')) return true;
        break;
    }

    // Cek jika kategori muncul di tags berita
    for (final tag in article.tags) {
      if (tag.toLowerCase().contains(target)) return true;
    }

    // Pencocokan kata kunci kontekstual di isi/judul
    final text = '${article.title} ${article.summary ?? ''}'.toLowerCase();
    if (target == 'sport' && (text.contains('timnas') || text.contains('liga') || text.contains('skor') || text.contains('pertandingan') || text.contains('juara'))) return true;
    if (target == 'politik' && (text.contains('menteri') || text.contains('presiden') || text.contains('dpr') || text.contains('partai') || text.contains('pemilu'))) return true;
    if (target == 'hukum' && (text.contains('kpk') || text.contains('kasus') || text.contains('polisi') || text.contains('tersangka') || text.contains('sidang') || text.contains('kejaksaan'))) return true;
    if (target == 'ekonomi' && (text.contains('rupiah') || text.contains('ihsg') || text.contains('saham') || text.contains('inflasi') || text.contains('anggaran') || text.contains('ekonomi') || text.contains('harga'))) return true;
    if (target == 'otomotif' && (text.contains('mobil') || text.contains('motor') || text.contains('kendaraan') || text.contains('honda') || text.contains('toyota'))) return true;

    return false;
  }

  // Pilih topik trending / riwayat
  void _selectSearchTerm(String term) {
    final cleanTerm = term.startsWith('#') ? term.substring(1) : term;
    _searchController.text = cleanTerm;
    _searchController.selection = TextSelection.fromPosition(
      TextPosition(offset: cleanTerm.length),
    );

    _addRecentSearch(cleanTerm);
    _applyFilter();
  }

  // Menambahkan riwayat pencarian
  void _addRecentSearch(String term) {
    if (term.isEmpty) return;
    setState(() {
      _recentSearches.remove(term);
      _recentSearches.insert(0, term);
      if (_recentSearches.length > 8) {
        _recentSearches.removeLast();
      }
    });
  }

  // Format tanggal & waktu ala portal berita
  String _formatNewsTime(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'Baru saja';
    try {
      final dt = DateTime.parse(dateStr).toLocal();
      final now = DateTime.now();
      final diff = now.difference(dt);

      if (diff.inMinutes < 1) {
        return 'Baru saja';
      } else if (diff.inMinutes < 60) {
        return '${diff.inMinutes} mnt lalu';
      } else if (diff.inHours < 24) {
        return '${diff.inHours} jam lalu';
      } else if (diff.inDays < 7) {
        return '${diff.inDays} hari lalu';
      } else {
        const months = [
          'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
          'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
        ];
        final monthName = (dt.month >= 1 && dt.month <= 12) ? months[dt.month - 1] : '';
        return '${dt.day} $monthName ${dt.year}';
      }
    } catch (_) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF0D8ABC); // Warna Brand Aplikasi
    const accentRed = Color(0xFFD32F2F);   // Aksen Merah Khas Berita tvOne / iNews

    final isSearching = _searchController.text.isNotEmpty || _selectedCategory.slug != 'semua';

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0.5,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        // Search Bar Utama ala App Berita TV
        title: Container(
          height: 42,
          margin: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFEEF2F6),
            borderRadius: BorderRadius.circular(24),
          ),
          child: TextField(
            controller: _searchController,
            focusNode: _searchFocusNode,
            textInputAction: TextInputAction.search,
            onSubmitted: (value) {
              if (value.trim().isNotEmpty) {
                _addRecentSearch(value.trim());
              }
              _applyFilter();
            },
            onChanged: (_) => _applyFilter(),
            decoration: InputDecoration(
              hintText: 'Cari berita terkini, topik, peristiwa...',
              hintStyle: TextStyle(fontSize: 13, color: Colors.grey[500]),
              prefixIcon: const Icon(Icons.search_rounded, color: primaryColor, size: 22),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.cancel_rounded, color: Colors.grey, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        _applyFilter();
                      },
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              border: InputBorder.none,
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // 1. KATEGORI BERITA HORIZONTAL (Identik dengan iNews & tvOne)
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: SizedBox(
              height: 38,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = _selectedCategory.slug == cat.slug;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {
                        setState(() {
                          _selectedCategory = cat;
                        });
                        _applyFilter();
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? accentRed : const Color(0xFFF0F2F5),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: accentRed.withValues(alpha: 0.3),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  )
                                ]
                              : null,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              cat.icon,
                              size: 15,
                              color: isSelected ? Colors.white : Colors.grey[700],
                            ),
                            const SizedBox(width: 6),
                            Text(
                              cat.name,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                color: isSelected ? Colors.white : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          const Divider(height: 1, thickness: 1, color: Color(0xFFE8ECEF)),

          // 2. KONTEN (Hasil Pencarian / Halaman Awal dengan Topik Hangat)
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: primaryColor),
                  )
                : _errorMessage != null
                    ? _buildErrorView()
                    : !isSearching && _searchController.text.isEmpty
                        ? _buildDiscoveryView()
                        : _buildSearchResultsView(),
          ),
        ],
      ),
    );
  }

  // Tampilan Halaman Awal: Topik Hangat & Riwayat Pencarian
  Widget _buildDiscoveryView() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // A. Topik Hangat / Trending (Ala tvOne & iNews)
        Row(
          children: const [
            Icon(Icons.local_fire_department_rounded, color: Color(0xFFD32F2F), size: 20),
            SizedBox(width: 6),
            Text(
              'Topik Hangat Hari Ini',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _trendingTopics.map((topic) {
            return ActionChip(
              label: Text(topic),
              labelStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF0D8ABC),
              ),
              backgroundColor: const Color(0xFFE3F2FD),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: const Color(0xFF0D8ABC).withValues(alpha: 0.2)),
              ),
              onPressed: () => _selectSearchTerm(topic),
            );
          }).toList(),
        ),

        const SizedBox(height: 24),

        // B. Riwayat Pencarian Terakhir
        if (_recentSearches.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(Icons.history_rounded, color: Colors.grey, size: 20),
                  SizedBox(width: 6),
                  Text(
                    'Pencarian Terakhir',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () {
                  setState(() => _recentSearches.clear());
                },
                child: const Text(
                  'Hapus Semua',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
            ],
          ),
          ..._recentSearches.map((term) {
            return ListTile(
              dense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              leading: const Icon(Icons.search_rounded, size: 18, color: Colors.grey),
              title: Text(term, style: const TextStyle(fontSize: 13.5)),
              trailing: IconButton(
                icon: const Icon(Icons.close_rounded, size: 16, color: Colors.grey),
                onPressed: () {
                  setState(() => _recentSearches.remove(term));
                },
              ),
              onTap: () => _selectSearchTerm(term),
            );
          }),
          const SizedBox(height: 16),
        ],

        // C. Berita Pilihan / Terkini (Headline Feed saat belum mencari)
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Berita Terbaru',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            Text(
              '${_allArticles.length} Berita',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ..._allArticles.take(6).map((article) => _buildArticleCard(article)),
      ],
    );
  }

  // Tampilan Hasil Pencarian
  Widget _buildSearchResultsView() {
    return Column(
      children: [
        // Sub-bar info hasil & sorting
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: const Color(0xFFF8FAFC),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Ditemukan ${_filteredArticles.length} berita',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
              Row(
                children: [
                  _buildSortChip('Terbaru', 'terbaru'),
                  const SizedBox(width: 6),
                  _buildSortChip('Terpopuler', 'populer'),
                ],
              ),
            ],
          ),
        ),

        // List Hasil
        Expanded(
          child: _filteredArticles.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _fetchArticles,
                  color: const Color(0xFF0D8ABC),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    itemCount: _filteredArticles.length,
                    itemBuilder: (context, index) {
                      return _buildArticleCard(_filteredArticles[index]);
                    },
                  ),
                ),
        ),
      ],
    );
  }

  // Chip Pengurutan (Terbaru / Terpopuler)
  Widget _buildSortChip(String label, String value) {
    final isSelected = _sortBy == value;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        setState(() => _sortBy = value);
        _applyFilter();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0D8ABC) : Colors.grey[200],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }

  // Desain Kartu Berita Modern ala tvOne & iNews
  Widget _buildArticleCard(Article article) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ArticleDetailScreen(
                  articleIdOrSlug: article.id.toString(),
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Gambar Thumbnail Berita
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    article.thumbnailUrl ?? 'https://picsum.photos/300/200',
                    width: 95,
                    height: 85,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 95,
                      height: 85,
                      color: Colors.grey[200],
                      child: const Icon(Icons.newspaper_rounded, color: Colors.grey, size: 36),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // 2. Info Detail Berita
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Badge Kategori & Waktu
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD32F2F).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              article.category.name.toUpperCase(),
                              style: const TextStyle(
                                color: Color(0xFFD32F2F),
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                          if (article.isBreaking) ...[
                            const SizedBox(width: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFD32F2F),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'BREAKING',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                          const Spacer(),
                          Text(
                            _formatNewsTime(article.publishedAt),
                            style: TextStyle(fontSize: 10.5, color: Colors.grey[500]),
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
                          fontSize: 13.5,
                          height: 1.3,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Penulis & Jumlah Pembaca (Views)
                      Row(
                        children: [
                          Icon(Icons.person_outline_rounded, size: 13, color: Colors.grey[600]),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              article.author.name,
                              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Icon(Icons.remove_red_eye_outlined, size: 13, color: Colors.grey[600]),
                          const SizedBox(width: 3),
                          Text(
                            '${article.views}',
                            style: TextStyle(fontSize: 11, color: Colors.grey[600]),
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
      ),
    );
  }

  // Tampilan ketika hasil pencarian kosong
  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Icon(
                Icons.search_off_rounded,
                size: 56,
                color: Colors.grey[400],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Berita Tidak Ditemukan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tidak ada berita yang cocok untuk "${_searchController.text.trim()}" dalam kategori ${_selectedCategory.name}.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey[600]),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _selectedCategory = _categories[0];
                });
                _applyFilter();
              },
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Reset Pencarian'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0D8ABC),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Tampilan ketika terjadi error jaringan
  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 64, color: Colors.grey),
            const SizedBox(height: 14),
            Text(
              _errorMessage ?? 'Terjadi kesalahan jaringan',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red, fontSize: 13),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _fetchArticles,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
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
}
