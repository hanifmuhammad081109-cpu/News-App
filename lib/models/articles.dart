class Category {
  final int id;
  final String name;
  final String slug;

  Category({
    required this.id,
    required this.name,
    required this.slug,
  });

  //Fungsi untuk mengubah JSon dari supabase menjadi objek category
  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      name: json['name'],
      slug: json['slug'],
    );
  }
}

class Author {
  final int id;
  final String name;
  final String slug;
  final String? bio;
  final String? avatarUrl;

  Author({
    required this.id,
    required this.name,
    required this.slug,
    this.bio,
    this.avatarUrl,
  });
  
  // Fungsi untuk mengubah JSON dari Supabase menjadi objek author Dart
  factory Author.fromJson(Map<String, dynamic> json) {
    return Author(
      id: json['id'],
      name: json['name'],
      slug: json['slug'],
      bio: json['bio'],
      avatarUrl: json['avatar_url'],
    );
  }
}

class Article{
  final int id;
  final String title;
  final String slug;
  final String? summary;
  final String? content;
  final String? thumbnailUrl;
  final List<String> tags;
  final bool isFeatured;
  final bool isBreaking;
  final int views;
  final String status;
  final String? publishedAt;
  final Category category;
  final Author author;

  Article({
    required this.id,
    required this.title,
    required this.slug,
    this.summary,
    this.content,
    this.thumbnailUrl,
    required this.tags,
    required this.isFeatured,
    required this.isBreaking,
    required this.views,
    required this.status,
    this.publishedAt,
    required this.category,
    required this.author,
  });

  //fungsi untuk mengubah JSON dari Supabse menjadi objek Article dart
factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      id: json['id'],
      title: json['title'],
      slug: json['slug'],
      summary: json['summary'],
      content: json['content'],
      thumbnailUrl: json['thumbnail_url'],
      // Mengubah array tags dari database menjadi List<String> di Dart
      tags: List<String>.from(json['tags'] ?? []),
      isFeatured: json['is_featured'] ?? false,
      isBreaking: json['is_breaking'] ?? false,
      views: json['views'] ?? 0,
      status: json['status'] ?? 'published',
      publishedAt: json['published_at'],
      // Memanggil fromJson Category & Author karena berelasi
      category: Category.fromJson(json['category'] ?? {}),
      author: Author.fromJson(json['author'] ?? {}),
    );
  }
}