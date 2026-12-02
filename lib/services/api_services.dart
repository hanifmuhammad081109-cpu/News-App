import 'dart:convert';
import 'package:flutter_application_1/models/articles.dart';
import 'package:http/http.dart' as http;

class ApiServices {
  static const String baseurl = 'https://ejdhdbpkkpzhxhcmpbax.supabase.co/functions/v1/api';

  // 1. Mengambil daftar artikel
  static Future<List<Article>> fetchArticles({String? category, String? search}) async {
    String url = '$baseurl/articles?limit=20';
    if (category != null && category.isNotEmpty) url += '&category=$category';
    if (search != null && search.isNotEmpty) url += '&search=$search';

    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      final List<dynamic> dataList = body['data'] ?? [];
      return dataList
          .map((articleJson) => Article.fromJson(articleJson))
          .toList();
    } else {
      throw Exception('Gagal memuat berita dari server');
    }
  }

  // 2. Mengambil berita pilihan (featured)
  static Future<List<Article>> fetchFeatured() async {
    final response = await http.get(Uri.parse('$baseurl/articles/featured?limit=5'));
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      final List data = body['data'] ?? [];
      return data.map((articleJson) => Article.fromJson(articleJson)).toList();
    } else {
      throw Exception('Gagal memuat berita yang dipilih');
    }
  }

  // 3. Mengambil detail artikel
  static Future<Article> fetchArticleDetail(String idOrSlug) async {
    final response = await http.get(Uri.parse('$baseurl/articles/$idOrSlug'));
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return Article.fromJson(body['data']);
    } else {
      throw Exception('Gagal memuat detail artikel');
    }
  }

  // 4. Menambah artikel baru (POST)
  static Future<bool> createArticle(Map<String, dynamic> articleData) async {
    final response = await http.post(
      Uri.parse('$baseurl/articles'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(articleData),
    );
    return response.statusCode == 200 || response.statusCode == 201;
  }

  // 5. Mengedit artikel berdasarkan id (PUT)
  static Future<bool> updateArticle(int id, Map<String, dynamic> articleData) async {
    final response = await http.put(
      Uri.parse('$baseurl/articles/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(articleData),
    );
    return response.statusCode == 200;
  }

  // 6. Menghapus artikel berdasarkan id (DELETE)
  static Future<bool> deleteArticle(int id) async {
    final response = await http.delete(
      Uri.parse('$baseurl/articles/$id'),
    );
    return response.statusCode == 200;
  }

  // 7. Mengambil daftar kategori
  static Future<List<Category>> fetchCategories() async {
    try {
      final response = await http.get(Uri.parse('$baseurl/categories'));
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final List<dynamic> dataList = body['data'] ?? [];
        return dataList
            .map((catJson) => Category.fromJson(catJson))
            .toList();
      }
    } catch (_) {
      // Fallback jika endpoint categories belum disiapkan di backend
    }
    return [];
  }
}