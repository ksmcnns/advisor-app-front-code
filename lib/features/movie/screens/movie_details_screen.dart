import 'package:flutter/material.dart';
import 'package:advisor_app/consttants.dart';
import 'package:advisor_app/features/movie/services/movie_service.dart';

class MovieDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> movie;

  const MovieDetailsScreen({Key? key, required this.movie}) : super(key: key);

  @override
  State<MovieDetailsScreen> createState() => _MovieDetailsScreenState();
}

class _MovieDetailsScreenState extends State<MovieDetailsScreen> {
  late MovieService _movieService;
  bool _isFavorite = false;
  List<dynamic> _comments = [];
  final int _currentUserId = 1;
  final TextEditingController _commentController = TextEditingController();
  int _selectedRating = 0;
  Map<String, dynamic>? _movieDetails;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _movieService = MovieService();
    _movieDetails = widget.movie;
    _isLoading = true;
    _checkFavoriteStatus();
    _fetchMovieDetailsAndComments();
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _checkFavoriteStatus() async {
    if (widget.movie['movie_id'] == null) {
      _showSnackbar('Film ID bulunamadı.');
      return;
    }
    final int movieId = widget.movie['movie_id'];
    try {
      bool isFav = await _movieService.isMovieFavorite(_currentUserId, movieId);
      if (mounted) {
        setState(() {
          _isFavorite = isFav;
        });
      }
    } catch (e) {
      _showSnackbar('Favori durumu kontrol edilirken hata: $e');
    }
  }

  Future<void> _toggleFavorite() async {
    if (widget.movie['movie_id'] == null) {
      _showSnackbar('Film ID bulunamadı.');
      return;
    }
    final int movieId = widget.movie['movie_id'];

    try {
      bool success;
      if (_isFavorite) {
        success = await _movieService.removeFavoriteMovie(movieId, _currentUserId);
        if (success) {
          _showSnackbar('Favorilerden kaldırıldı.');
        } else {
          _showSnackbar('Favorilerden kaldırılırken hata oluştu.');
        }
      } else {
        success = await _movieService.addFavoriteMovie(movieId, _currentUserId);
        if (success) {
          _showSnackbar('Favorilere eklendi.');
        } else {
          _showSnackbar('Favorilere eklenirken hata oluştu.');
        }
      }

      if (success && mounted) {
        setState(() {
          _isFavorite = !_isFavorite;
        });
      }
    } catch (e) {
      _showSnackbar('Favori işlemi sırasında hata: $e');
    }
  }

  Future<void> _fetchMovieDetailsAndComments() async {
    if (widget.movie['movie_id'] == null) {
      _showSnackbar('Film ID bulunamadı. Detaylar yüklenemedi.');
      setState(() {
        _isLoading = false;
      });
      return;
    }
    final int movieId = widget.movie['movie_id'];
    try {
      final Map<String, dynamic>? updatedMovie = await _movieService.getMovieDetailsWithComments(movieId);
      if (updatedMovie != null && mounted) {
        setState(() {
          _movieDetails = updatedMovie;
          _comments = updatedMovie['comments']?.cast<Map<String, dynamic>>() ?? [];
          _isLoading = false;
        });
      } else {
        _showSnackbar('Film detayları yüklenemedi.');
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      _showSnackbar('Detaylar yüklenirken hata: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _addComment() async {
    if (_commentController.text.isEmpty || _selectedRating == 0) {
      _showSnackbar('Lütfen yorumunuzu yazın ve bir puan verin.');
      return;
    }
    if (_selectedRating < 1 || _selectedRating > 5) {
      _showSnackbar('Puan 1 ile 5 arasında olmalıdır.');
      return;
    }
    if (widget.movie['movie_id'] == null) {
      _showSnackbar('Film ID bulunamadı. Yorum eklenemedi.');
      return;
    }
    final int movieId = widget.movie['movie_id'];

    try {
      final bool success = await _movieService.addMovieComment(
        movieId,
        _currentUserId,
        _commentController.text,
        _selectedRating,
      );
      if (mounted) {
        if (success) {
          _showSnackbar('Yorumunuz başarıyla eklendi.');
          _commentController.clear();
          setState(() {
            _selectedRating = 0;
          });
          _fetchMovieDetailsAndComments();
        } else {
          _showSnackbar('Yorum eklenirken hata oluştu.');
        }
      }
    } catch (e) {
      _showSnackbar('Yorum eklenirken hata: $e');
    }
  }

  void _showSnackbar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    // Handle relative image URLs
    String? rawImageUrl = _movieDetails?['movie_img'] ?? _movieDetails?['poster_url'];
    String movieImageUrl;
    if (rawImageUrl != null && rawImageUrl.isNotEmpty && !rawImageUrl.startsWith('http')) {
      // Prepend TMDB base URL (adjust size as needed, e.g., w500)
      movieImageUrl = 'https://image.tmdb.org/t/p/w500$rawImageUrl';
    } else {
      movieImageUrl = rawImageUrl ?? 'https://via.placeholder.com/150/0000FF/FFFFFF?text=Film+Yok';
    }

    final String title = _movieDetails?['title'] ?? 'No Title';
    final String director = _movieDetails?['director'] ?? 'No Director';
    final String description = _movieDetails?['overview'] ?? 'No description available.';
    final int releaseYear = int.tryParse(_movieDetails?['release_year']?.toString() ?? '0') ?? 0;
    final String language = _movieDetails?['movie_language'] ?? 'N/A';
    final List<String> genres = _movieDetails?['genres']?.cast<String>() ?? [];
    final String homepage = (_movieDetails?['homepage']?.isNotEmpty == true && Uri.parse(_movieDetails!['homepage']).isAbsolute)
        ? _movieDetails!['homepage']
        : 'N/A';

    final int totalComments = _comments.length;
    double averageRating = 0.0;
    if (totalComments > 0) {
      int totalScore = 0;
      for (var comment in _comments) {
        totalScore += (comment['rating_score'] as int?) ?? 0;
      }
      averageRating = totalScore / totalComments;
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
          children: [
      Container(
      decoration: BoxDecoration(
      image: DecorationImage(
          image: NetworkImage(movieImageUrl),
      fit: BoxFit.cover,
      colorFilter: ColorFilter.mode(
        Colors.black.withOpacity(0.3),
        BlendMode.darken,
      ),
    ),
    ),
    ),
    Positioned(
    top: MediaQuery.of(context).padding.top + 10,
    left: 10,
    right: 10,
    child: Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
    IconButton(
    icon: const Icon(Icons.close, color: Colors.white, size: 30),
    onPressed: () {
    Navigator.pop(context);
    },
    ),
    Stack(
    children: [
    IconButton(
    icon: const Icon(Icons.shopping_bag_outlined, color: Colors.white, size: 30),
    onPressed: () {
    // Sepet ikonuna tıklama
    },
    ),
    Positioned(
    right: 0,
    top: 0,
    child: Container(
    padding: const EdgeInsets.all(2),
    decoration: BoxDecoration(
    color: kIconColor,
    borderRadius: BorderRadius.circular(6),
    ),
    constraints: const BoxConstraints(
    minWidth: 16,
    minHeight: 16,
    ),
    child: const Text(
    '1', // Sepetteki ürün sayısı
    style: TextStyle(
    color: Colors.white,
    fontSize: 10,
    ),
    textAlign: TextAlign.center,
    ),
    ),
    ),
    ],
    ),
    ],
    ),
    ),
    Positioned(
    top: screenHeight * 0.4,
    left: 0,
    right: 0,
    bottom: 0,
    child: _isLoading
    ? const Center(
    child: CircularProgressIndicator(
    valueColor: AlwaysStoppedAnimation<Color>(kIconColor),
    ),
    )
        : Container(
    decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: const BorderRadius.only(
    topLeft: Radius.circular(50),
    topRight: Radius.circular(50),
    ),
    boxShadow: [
    BoxShadow(
    color: Colors.black.withOpacity(0.1),
    blurRadius: 10,
    offset: const Offset(0, -5),
    ),
    ],
    ),
    child: SingleChildScrollView(
    padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
    child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
    Center(
    child: Container(
    height: screenHeight * 0.25,
    width: screenWidth * 0.4,
    decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(15),
    boxShadow: [
    BoxShadow(
    color: kShadowColor,
    offset: const Offset(0, 10),
    blurRadius: 30,
    ),
    ],
    ),
    child: ClipRRect(
    borderRadius: BorderRadius.circular(15),
    child: Image.network(
    movieImageUrl,
    fit: BoxFit.cover,
    loadingBuilder: (BuildContext context, Widget child, ImageChunkEvent? loadingProgress) {
    if (loadingProgress == null) return child;
    return Center(
    child: CircularProgressIndicator(
    value: loadingProgress.expectedTotalBytes != null
    ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
        : null,
    color: kIconColor,
    ),
    );
    },
    errorBuilder: (BuildContext context, Object exception, StackTrace? stackTrace) {
    return Container(
    color: Colors.grey[300],
    child: Icon(
    Icons.broken_image,
    size: screenWidth * 0.2,
    color: Colors.grey[600],
    ),
    );
    },
    ),
    ),
    ),
    ),
    const SizedBox(height: 20),
    Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
    Icon(Icons.calendar_today, color: kLightBlackColor, size: 20),
    const SizedBox(width: 5),
    Text(
    releaseYear != 0 ? '$releaseYear' : 'N/A',
    style: TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: kBlackColor,
    ),
    ),
    const SizedBox(width: 20),
    Row(
    children: List.generate(5, (index) {
    return Icon(
    index < averageRating.round() ? Icons.star : Icons.star_border,
    color: kIconColor,
    size: 20,
    );
    }),
    ),
    const SizedBox(width: 5),
    Text(
    '($totalComments reviews)',
    style: TextStyle(
    fontSize: 14,
    color: kLightBlackColor,
    ),
    ),
    ],
    ),
    const SizedBox(height: 20),
    Text(
    title,
    style: TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: kBlackColor,
    ),
    ),
    const SizedBox(height: 5),
    Text(
    'Director: $director',
    style: TextStyle(
    fontSize: 18,
    color: kLightBlackColor,
    ),
    ),
    const SizedBox(height: 10),
    Text(
    'Genres: ${genres.isNotEmpty ? genres.join(', ') : 'N/A'}',
    style: TextStyle(
    fontSize: 16,
    color: kLightBlackColor,
    ),
    ),
    const SizedBox(height: 10),
    Text(
    'Website: $homepage',
    style: TextStyle(
    fontSize: 16,
    color: kLightBlackColor,
    ),
    ),
    const SizedBox(height: 20),
    Text(
    description,
    style: TextStyle(
    fontSize: 16,
    color: kLightBlackColor,
    height: 1.5,
    ),
    ),
    const SizedBox(height: 20),
    Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
    _buildDetailBox('Language', language),
    ],
    ),
    const SizedBox(height: 20),
    Center(
    child: ElevatedButton.icon(
    onPressed: widget.movie['movie_id'] == null ? null : _toggleFavorite,
    icon: Icon(
    _isFavorite ? Icons.favorite : Icons.favorite_border,
    color: Colors.white,
    ),
    label: Text(
    _isFavorite ? 'Favorilerimde' : 'Favorilere Ekle',
    style: const TextStyle(
    color: Colors.white,
    fontSize: 18,
    fontWeight: FontWeight.bold,
    ),
    ),
    style: ElevatedButton.styleFrom(
    backgroundColor: _isFavorite ? kIconColor : kBlackColor,
    shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(10),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
    ),
    ),
    ),
    const SizedBox(height: 30),
    Text(
    'Yorumlar ($totalComments)',
    style: TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: kBlackColor,
    ),
    ),
    const SizedBox(height: 15),
    _buildCommentInputSection(),
    const SizedBox(height: 15),
    _comments.isEmpty
    ? const Center(child: Text('Henüz yorum bulunmamaktadır.'))
        : ListView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    itemCount: _comments.length,
    itemBuilder: (context, index) {
    final comment = _comments[index];
    return Card(
    margin: const EdgeInsets.only(bottom: 10),
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    child: Padding(
    padding: const EdgeInsets.all(15.0),
    child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
    Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
    Text(
    '${comment['user_name'] ?? 'Anonim'} ${comment['user_surname'] ?? ''}',
    style: TextStyle(
    fontWeight: FontWeight.bold,
    fontSize: 16,
    color: kBlackColor,
    ),
    ),
    Row(
    children: List.generate(5, (starIndex) {
    return Icon(
    starIndex < (comment['rating_score'] ?? 0) ? Icons.star : Icons.star_border,
    color: kIconColor,
    size: 18,
    );
    }),
    ),
    ],
    ),
    const SizedBox(height: 5),
    Text(
    comment['comment_text'] ?? 'Yorum yok',
    style: TextStyle(fontSize: 14, color: kLightBlackColor),
    ),
    const SizedBox(height: 5),
    Text(
    _formatDate(comment['created_at']),
    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
    ),
    ],
    ),
    ),
    );
    },
    ),
    ],
    ),
    ),
    ),
    ),
    ],
    ),
    );
  }

  Widget _buildDetailBox(String title, String value) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 5),
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                color: kLightBlackColor,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: kBlackColor,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommentInputSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _commentController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Yorumunuzu buraya yazın...',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: kLightBlackColor!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: kBlackColor!, width: 2),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Puanınız:', style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(5, (index) {
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedRating = index + 1;
                            });
                          },
                          child: Icon(
                            index < _selectedRating ? Icons.star : Icons.star_border,
                            color: kIconColor,
                            size: 28,
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              onPressed: widget.movie['movie_id'] == null ? null : _addComment,
              style: ElevatedButton.styleFrom(
                backgroundColor: kBlackColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: const Text(
                'Yorum Yap',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'N/A';
    try {
      final dateTime = DateTime.parse(dateString);
      return "${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}";
    } catch (e) {
      return dateString.split('T')[0];
    }
  }
}