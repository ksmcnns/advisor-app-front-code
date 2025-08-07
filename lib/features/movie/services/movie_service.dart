// lib/services/movie_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';

class MovieService {
  static const String _baseUrl = 'https://172.20.10.2:8002';

  static Future<http.Client> _getClient() async {
    var ioClient = HttpClient();
    ioClient.badCertificateCallback =
        (X509Certificate cert, String host, int port) => true;
    return IOClient(ioClient);
  }

  // Film detaylarını ve yorumlarını getirir
  Future<Map<String, dynamic>?> getMovieDetailsWithComments(int movieId) async {
    try {
      // DİKKAT: /movie/ yerine /movies/ kullanıldı
      final response = await (await _getClient()).get(
          Uri.parse('$_baseUrl/movies/details/$movieId'));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else if (response.statusCode == 404) {
        debugPrint('Film bulunamadı: $movieId');
        return null;
      } else {
        debugPrint('Film detayları ve yorumları alma hatası: ${response
            .statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      debugPrint('Ağ hatası (film detayları): $e');
      return null;
    }
  }

  // Yeni filmleri getirir
  Future<List<dynamic>> getNewMovies() async {
    try {
      // DİKKAT: /movie/ yerine /movies/ kullanıldı
      final response = await (await _getClient()).get(
          Uri.parse('$_baseUrl/movies/new_movies'));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        debugPrint(
            'Yeni filmleri alma hatası: ${response.statusCode} - ${response
                .body}');
        return [];
      }
    } catch (e) {
      debugPrint('Ağ hatası (yeni filmler): $e');
      return [];
    }
  }

  // Popüler filmleri getirir
  Future<List<dynamic>> getPopularMovies() async {
    try {
      // DİKKAT: /movie/ yerine /movies/ kullanıldı
      final response = await (await _getClient()).get(
          Uri.parse('$_baseUrl/movies/popular_movies'));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        debugPrint(
            'Popüler filmleri alma hatası: ${response.statusCode} - ${response
                .body}');
        return [];
      }
    } catch (e) {
      debugPrint('Ağ hatası (popüler filmler): $e');
      return [];
    }
  }

  // Tavsiye filmleri getirir
  Future<List<dynamic>> getRecommendedMovies(String searchTerm) async {
    try {
      final uri = Uri.parse(_baseUrl).replace(
        path: '/movie_recommendations/get_recommendations',
        queryParameters: {'movie_title': searchTerm},
      );

      debugPrint('GET Recommended Movies Request URL: $uri');

      final response = await (await _getClient()).get(uri);

      if (response.statusCode == 200) {
        debugPrint('Tavsiye filmleri başarıyla alındı.');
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

  // Filme yorum ekler
  Future<bool> addMovieComment(int movieId, int userId, String commentText,
      int ratingScore) async {
    try {
      // DİKKAT: /movie/ yerine /movies/ kullanıldı
      final response = await (await _getClient()).post(
        Uri.parse('$_baseUrl/movies/$movieId/comment'),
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
        debugPrint(
            'Yorum ekleme hatası: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('Ağ hatası (yorum ekleme): $e');
      return false;
    }
  }

  // Filmi favorilere ekler (Bu zaten /movies/ kullanıyordu, değişmedi)
  Future<bool> addFavoriteMovie(int movieId, int userId) async {
    try {
      final response = await (await _getClient()).post(
        Uri.parse('$_baseUrl/movies/$movieId/favorite'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'user_id': userId}),
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        return true;
      } else {
        debugPrint(
            'Favori film ekleme hatası: ${response.statusCode} - ${response
                .body}');
        return false;
      }
    } catch (e) {
      debugPrint('Ağ hatası (favori ekleme): $e');
      return false;
    }
  }

  // Filmi favorilerden kaldırır
  Future<bool> removeFavoriteMovie(int movieId, int userId) async {
    try {
      // DİKKAT: /movie/ yerine /movies/ kullanıldı
      final response = await (await _getClient()).delete(
        Uri.parse('$_baseUrl/movies/$movieId/favorite'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'user_id': userId}),
      );
      if (response.statusCode == 200) {
        return true;
      } else if (response.statusCode == 404) {
        debugPrint('Favori film bulunamadı veya zaten silinmiş.');
        return true; // Zaten yoksa başarılı sayabiliriz.
      } else {
        debugPrint(
            'Favori film silme hatası: ${response.statusCode} - ${response
                .body}');
        return false;
      }
    } catch (e) {
      debugPrint('Ağ hatası (favori silme): $e');
      return false;
    }
  }

  // Kullanıcının bir filmi favorilerinde olup olmadığını kontrol etmek için
  Future<bool> isMovieFavorite(int userId, int movieId) async {
    try {
      final response = await (await _getClient()).get(
          Uri.parse('$_baseUrl/users/$userId/favorite_movies'));
      if (response.statusCode == 200) {
        final List<dynamic> favoriteMovieIds = json.decode(response.body);
        return favoriteMovieIds.contains(movieId);
      } else {
        debugPrint('Favori filmleri kontrol etme hatası: ${response
            .statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('Ağ hatası (favori kontrolü): $e');
      return false;
    }
  }


  Future<List<Map<String, dynamic>>> searchMovieTitles(String query) async {
    try {
      final response = await (await _getClient()).get(
        Uri.parse('$_baseUrl/movie_recommendations/search_movies?query=$query'),
      );

      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(
            json.decode(utf8.decode(response.bodyBytes)));
      } else {
        debugPrint(
            'Film başlığı arama hatası: ${response.statusCode} - ${utf8.decode(
                response.bodyBytes)}');
        return [];
      }
    } catch (e) {
      debugPrint('Ağ hatası (film başlığı arama): $e');
      return [];
    }
  }

}