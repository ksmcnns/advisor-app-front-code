// lib/screens/detailed_screen.dart
import 'package:flutter/material.dart';
import 'package:advisor_app/consttants.dart'; // Renkler için
import 'package:advisor_app/features/book/services/book_service.dart'; // BookService import'u

class DetailedScreen extends StatefulWidget {
  final Map<String, dynamic> book; // Kitap verilerini tutacak Map

  const DetailedScreen({Key? key, required this.book}) : super(key: key);

  @override
  State<DetailedScreen> createState() => _DetailedScreenState();
}

class _DetailedScreenState extends State<DetailedScreen> {
  late BookService _bookService;
  bool _isFavorite = false;
  List<dynamic> _comments = [];
  final int _currentUserId = 1; // **Geçici Kullanıcı ID'si - Gerçek uygulamada kimlik doğrulama sisteminden gelmeli**

  final TextEditingController _commentController = TextEditingController();
  int _selectedRating = 0; // Yorum eklerken seçilen puan

  @override
  void initState() {
    super.initState();
    _bookService = BookService();
    _checkFavoriteStatus();
    _fetchBookDetailsAndComments(); // Detayları ve yorumları çekmek için
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _checkFavoriteStatus() async {
    if (widget.book['book_id'] == null) {
      return; // book_id yoksa kontrol etmeye gerek yok
    }
    final int bookId = widget.book['book_id'];
    bool isFav = await _bookService.isBookFavorite(_currentUserId, bookId);
    if (mounted) {
      setState(() {
        _isFavorite = isFav;
      });
    }
  }

  Future<void> _toggleFavorite() async {
    if (widget.book['book_id'] == null) {
      _showSnackbar('Kitap ID bulunamadı.');
      return;
    }
    final int bookId = widget.book['book_id'];

    bool success;
    if (_isFavorite) {
      success = await _bookService.removeFavoriteBook(bookId, _currentUserId);
      if (success) {
        _showSnackbar('Favorilerden kaldırıldı.');
      } else {
        _showSnackbar('Favorilerden kaldırılırken hata oluştu.');
      }
    } else {
      success = await _bookService.addFavoriteBook(bookId, _currentUserId);
      if (success) {
        _showSnackbar('Favorilere eklendi.');
      } else {
        _showSnackbar('Favorilere eklenirken hata oluştu.');
      }
    }

    if (success) {
      setState(() {
        _isFavorite = !_isFavorite;
      });
    }
  }

  Future<void> _fetchBookDetailsAndComments() async {
    if (widget.book['book_id'] == null) {
      _showSnackbar('Kitap ID bulunamadı. Detaylar yüklenemedi.');
      return;
    }
    final int bookId = widget.book['book_id'];
    final Map<String, dynamic>? updatedBook = await _bookService.getBookDetailsWithComments(bookId);

    if (updatedBook != null && mounted) {
      setState(() {
        // Gelen yorumları _comments listesine atıyoruz
        _comments = updatedBook['comments'] ?? [];
        // Eğer book objesinin kendisi de güncellenmişse (örn: rating_count), onu da güncelleyebilirsiniz
        // widget.book = updatedBook; // Eğer widget final değilse veya bir ValueNotifier kullanılıyorsa
      });
    }
  }

  Future<void> _addComment() async {
    if (_commentController.text.isEmpty || _selectedRating == 0) {
      _showSnackbar('Lütfen yorumunuzu yazın ve bir puan verin.');
      return;
    }

    if (widget.book['book_id'] == null) {
      _showSnackbar('Kitap ID bulunamadı. Yorum eklenemedi.');
      return;
    }
    final int bookId = widget.book['book_id'];

    final bool success = await _bookService.addBookComment(
      bookId,
      _currentUserId,
      _commentController.text,
      _selectedRating,
    );

    if (mounted) {
      if (success) {
        _showSnackbar('Yorumunuz başarıyla eklendi.');
        _commentController.clear();
        _selectedRating = 0; // Puanı sıfırla
        _fetchBookDetailsAndComments(); // Yorumları yenile
      } else {
        _showSnackbar('Yorum eklenirken hata oluştu.');
      }
    }
  }

  void _showSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    final String bookImageUrl = widget.book['book_img'] ?? 'https://via.placeholder.com/150';
    final String title = widget.book['title'] ?? 'No Title';
    final String author = widget.book['author'] ?? 'No Author';
    final String description = widget.book['description'] ?? 'No description available.';

    final int pagesCount = int.tryParse(widget.book['pages_count']?.toString() ?? '0') ?? 0;
    final String language = widget.book['language'] ?? 'TR';
    final String publisher = widget.book['publisher'] ?? 'N/A';
    final String isbn = widget.book['isbn'] ?? 'N/A';

    // *** BURADA DEĞİŞİKLİK YAPILDI: publication_year alındı ***
    final int publicationYear = int.tryParse(widget.book['publication_year']?.toString() ?? '0') ?? 0;

    // rating_count, yorum sayısı olarak kullanılacak.
    final int totalComments = _comments.length; // Doğrudan çekilen yorumların sayısını kullanıyoruz.

    // Ortalama puanı hesaplayalım (eğer yorumlar varsa)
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
                image: NetworkImage(bookImageUrl),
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
            child: Container(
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
                          image: DecorationImage(
                            image: NetworkImage(bookImageUrl),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // *** BURADA DEĞİŞİKLİK YAPILDI: Fiyatlar kaldırıldı, Yayın Yılı eklendi ***
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.calendar_today, color: kLightBlackColor, size: 20),
                        const SizedBox(width: 5),
                        Text(
                          publicationYear != 0 ? '$publicationYear' : 'N/A', // Yayın Yılı
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: kBlackColor,
                          ),
                        ),
                        const SizedBox(width: 20),
                        // Derecelendirme yıldızları (ortalama puana göre)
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
                          '($totalComments reviews)', // Gerçek yorum sayısını gösterin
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
                      'Author: $author',
                      style: TextStyle(
                        fontSize: 18,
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
                    const SizedBox(height: 30),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildDetailBox('Length', '${pagesCount} Pages'),
                        _buildDetailBox('Language', language),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildDetailBox('Publisher', publisher),
                        _buildDetailBox('isbn', widget.book['isbn'] ?? 'N/A'),
                      ],
                    ),
                    const SizedBox(height: 30),
                    // Favori Butonu
                    Center(
                      child: ElevatedButton.icon(
                        onPressed: _toggleFavorite,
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
                      'Yorumlar (${totalComments})', // Güncel yorum sayısını kullan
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
                                  comment['comment_text'] ?? '',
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
        // Bu Row'da taşma sorununu çözmek için düzenlemeler yapıldı.
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween, // Öğeleri yay
          children: [
            // "Puanınız" ve yıldızlar için bir Row
            Flexible( // Bu grubu esnek hale getir
              child: Row(
                mainAxisSize: MainAxisSize.min, // İçeriği kadar yer kaplasın
                children: [
                  const Text('Puanınız:', style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 5), // Metin ile yıldızlar arasına boşluk
                  // Yıldızları bir Expanded veya Flexible içine almayız çünkü onlar da taşkınlık yapabilir
                  // Her bir Icon'ı kendi başına bırakalım ve Row içindeki boşluğu yönetelim.
                  // Ya da daha iyi bir çözüm olarak, yıldızları tek bir widget gibi davranan bir Row'da tutalım.
                  // Bu kısımda bir Flexible'a ihtiyaç duyabiliriz.
                  Flexible( // Yıldızların olduğu kısmı esnek yaparız
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(5, (index) {
                        return GestureDetector( // IconButton yerine GestureDetector kullanarak padding sorununu aşabiliriz.
                          onTap: () {
                            setState(() {
                              _selectedRating = index + 1;
                            });
                          },
                          child: Icon(
                            index < _selectedRating ? Icons.star : Icons.star_border,
                            color: kIconColor,
                            size: 28, // Yıldız boyutunu biraz büyütelim
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10), // Yıldızlar ile buton arasına boşluk
            // "Yorum Yap" butonu
            ElevatedButton(
              onPressed: _addComment,
              style: ElevatedButton.styleFrom(
                backgroundColor: kBlackColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12), // Padding'i küçült
              ),
              child: const Text(
                'Yorum Yap',
                style: TextStyle(color: Colors.white, fontSize: 16), // Yazı boyutunu küçült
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
      debugPrint('Tarih formatlama hatası: $e');
      return dateString.split('T')[0];
    }
  }
}