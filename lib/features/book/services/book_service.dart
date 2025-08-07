// lib/services/book_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';

class BookService {
  static const String _baseUrl = 'https://172.20.10.2:8002';

  static Future<http.Client> _getClient() async {
    var ioClient = HttpClient();
    ioClient.badCertificateCallback = (X509Certificate cert, String host, int port) => true;
    return IOClient(ioClient);
  }

  // Kitap detaylarını ve yorumlarını getirir
  Future<Map<String, dynamic>?> getBookDetailsWithComments(int bookId) async {
    try {
      // DİKKAT: /book/ yerine /books/ kullanıldı
      final response = await (await _getClient()).get(Uri.parse('$_baseUrl/books/details/$bookId'));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else if (response.statusCode == 404) {
        debugPrint('Kitap bulunamadı: $bookId');
        return null;
      } else {
        debugPrint('Kitap detayları ve yorumları alma hatası: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      debugPrint('Ağ hatası (kitap detayları): $e');
      return null;
    }
  }

  // Yeni kitapları getirir
  Future<List<dynamic>> getNewBooks() async {
    try {
      // DİKKAT: /book/ yerine /books/ kullanıldı
      final response = await (await _getClient()).get(Uri.parse('$_baseUrl/books/new_books'));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        debugPrint('Yeni kitapları alma hatası: ${response.statusCode} - ${response.body}');
        return [];
      }
    } catch (e) {
      debugPrint('Ağ hatası (yeni kitaplar): $e');
      return [];
    }
  }

  // Popüler kitapları getirir
  Future<List<dynamic>> getPopularBooks() async {
    try {
      // DİKKAT: /book/ yerine /books/ kullanıldı
      final response = await (await _getClient()).get(Uri.parse('$_baseUrl/books/popular_books'));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        debugPrint('Popüler kitapları alma hatası: ${response.statusCode} - ${response.body}');
        return [];
      }
    } catch (e) {
      debugPrint('Ağ hatası (popüler kitaplar): $e');
      return [];
    }
  }

  // Tavsiye kitapları getirir
  Future<List<dynamic>> getRecommendedBooks(String searchTerm) async {
    try {
      // DİKKAT: /book/ yerine /books/ kullanıldı
      final uri = Uri.parse(_baseUrl).replace(
        path: '/book_recommendations/get_recommendations',
        queryParameters: {'book_title': searchTerm},
      );

      final response = await (await _getClient()).get(uri);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        debugPrint('Tavsiye kitapları alma hatası: ${response.statusCode}');
        debugPrint('Yanıt gövdesi: ${response.body}');
        return [];
      }
    } catch (e) {
      debugPrint('Ağ hatası (tavsiye kitaplar): $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> searchBookTitles(String query) async {
    try {
      final response = await (await _getClient()).get(
        Uri.parse('$_baseUrl/book_recommendations/search_books?query=$query'),
      );

      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(json.decode(utf8.decode(response.bodyBytes)));
      } else {
        debugPrint('Kitap başlığı arama hatası: ${response.statusCode} - ${utf8.decode(response.bodyBytes)}');
        return [];
      }
    } catch (e) {
      debugPrint('Ağ hatası (kitap başlığı arama): $e');
      return [];
    }
  }

  // Kitaba yorum ekler
  Future<bool> addBookComment(int bookId, int userId, String commentText, int ratingScore) async {
    try {
      // DİKKAT: /book/ yerine /books/ kullanıldı
      final response = await (await _getClient()).post(
        Uri.parse('$_baseUrl/books/$bookId/comment'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'user_id': userId,
          'comment_text': commentText,
          'rating_score': ratingScore,
        }),
      );
      if (response.statusCode == 201) {
        return true;
      } else {
        debugPrint('Yorum ekleme hatası: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('Ağ hatası (yorum ekleme): $e');
      return false;
    }
  }

  // Kitabı favorilere ekler (Bu zaten /books/ kullanıyordu, değişmedi)
  Future<bool> addFavoriteBook(int bookId, int userId) async {
    try {
      final response = await (await _getClient()).post(
        Uri.parse('$_baseUrl/books/$bookId/favorite'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'user_id': userId}),
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        return true;
      } else {
        debugPrint('Favori kitap ekleme hatası: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('Ağ hatası (favori ekleme): $e');
      return false;
    }
  }

  // Kitabı favorilerden kaldırır
  Future<bool> removeFavoriteBook(int bookId, int userId) async {
    try {
      // DİKKAT: /book/ yerine /books/ kullanıldı
      final response = await (await _getClient()).delete(
        Uri.parse('$_baseUrl/books/$bookId/favorite'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'user_id': userId}),
      );
      if (response.statusCode == 200) {
        return true;
      } else if (response.statusCode == 404) {
        debugPrint('Favori kitap bulunamadı veya zaten silinmiş.');
        return true; // Zaten yoksa başarılı sayabiliriz.
      } else {
        debugPrint('Favori kitap silme hatası: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('Ağ hatası (favori silme): $e');
      return false;
    }
  }

  // Kullanıcının bir kitabı favorilerinde olup olmadığını kontrol etmek için
  Future<bool> isBookFavorite(int userId, int bookId) async {
    try {
      final response = await (await _getClient()).get(Uri.parse('$_baseUrl/users/$userId/favorite_books'));
      if (response.statusCode == 200) {
        final List<dynamic> favoriteBookIds = json.decode(response.body);
        return favoriteBookIds.contains(bookId);
      } else {
        debugPrint('Favori kitapları kontrol etme hatası: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('Ağ hatası (favori kontrolü): $e');
      return false;
    }
  }

  Future<List<dynamic>> getRecommendedMovies(String searchTerm) async {
    try {
      final uri = Uri.parse(_baseUrl).replace(
        path: '/movie_recommendations/get_recommendations', // Backend'deki doğru endpoint yolu
        queryParameters: {'movie_title': searchTerm}, // Sorgu parametresi: film başlığı
      );

      final response = await (await _getClient()).get(uri);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        debugPrint('Tavsiye filmleri alma hatası: ${response.statusCode}');
        debugPrint('Yanıt gövdesi: ${response.body}');
        return [];
      }
    } catch (e) {
      debugPrint('Ağ hatası (tavsiye filmler): $e');
      return [];
    }
  }
}