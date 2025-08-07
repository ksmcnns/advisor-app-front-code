import 'package:advisor_app/auth/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:advisor_app/features/movie/services/movie_service.dart';
import 'package:advisor_app/features/movie/screens/movie_details_screen.dart';
import 'package:advisor_app/features/profile/screens/profile_screen.dart'; // Profil ekranını import et
import 'package:advisor_app/auth/screens/login_screen.dart';     // Login sayfasını import et

const kBlackColor = Color(0xFF393939);
const kLightBlackColor = Color(0xFF8F8F8F);
const kIconColor = Color(0xFFF48A37);
const kProgressIndicator = Color(0xFFBE7066);

final kShadowColor = const Color(0xFFD3D3D3).withOpacity(.84);

class MovieHomeScreen extends StatefulWidget {
  const MovieHomeScreen({super.key});

  @override
  _MovieHomeScreenState createState() => _MovieHomeScreenState();
}

class _MovieHomeScreenState extends State<MovieHomeScreen> {
  String _selectedTab = 'new';
  int _selectedIndex = 0;
  bool _isFabMenuOpen = false;

  final MovieService _movieService = MovieService();
  List<dynamic> _movies = [];
  bool _isLoading = false;

  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _autocompleteSuggestions = [];

  @override
  void initState() {
    super.initState();
    _fetchMovies('new');
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _searchMoviesForAutocomplete(_searchController.text);
  }

  Future<void> _searchMoviesForAutocomplete(String query) async {
    if (query.isEmpty) {
      setState(() {
        _autocompleteSuggestions = [];
      });
      return;
    }
    try {
      final results = await _movieService.searchMovieTitles(query);
      setState(() {
        _autocompleteSuggestions = results;
      });
    } catch (e) {
      debugPrint('Autocomplete search error: $e');
      setState(() {
        _autocompleteSuggestions = [];
      });
    }
  }

  Future<void> _fetchMovies(String type, {String? searchTerm}) async {
    setState(() {
      _isLoading = true;
      _movies = [];
      _autocompleteSuggestions = [];
    });

    try {
      List<dynamic> fetchedMovies = [];
      if (type == 'new') {
        fetchedMovies = await _movieService.getNewMovies();
        _selectedTab = 'new';
      } else if (type == 'popular') {
        fetchedMovies = await _movieService.getPopularMovies();
        _selectedTab = 'popular';
      } else if (type == 'recommend' && searchTerm != null && searchTerm.isNotEmpty) {
        fetchedMovies = await _movieService.getRecommendedMovies(searchTerm);
        _selectedTab = 'recommend';
      }

      setState(() {
        _movies = fetchedMovies;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching movies: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      _searchController.clear();
      _autocompleteSuggestions = [];

      if (index == 0) {
        _fetchMovies('new');
      } else if (index == 1) {
        _fetchMovies('popular');
      }
    });
  }

  void _toggleFabMenu() {
    setState(() {
      _isFabMenuOpen = !_isFabMenuOpen;
    });
  }

  Widget _buildMovieListItem(BuildContext context, dynamic movie) {
    // Try multiple image keys for all tabs
    String? movieImg = movie['movie_img'] ?? movie['poster_url'] ?? movie['image_url'] ?? movie['thumbnail'];

    // Handle relative URLs
    if (movieImg != null && movieImg.isNotEmpty && !movieImg.startsWith('http')) {
      // Prepend TMDB base URL (adjust size as needed, e.g., w500)
      movieImg = 'https://image.tmdb.org/t/p/w500$movieImg';
    }

    // Validate the URL
    if (movieImg != null && (movieImg.isEmpty || !Uri.parse(movieImg).isAbsolute || movieImg.contains('via.placeholder.com'))) {
      movieImg = null;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        color: Colors.grey[100],
        child: ListTile(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => MovieDetailsScreen(movie: movie),
              ),
            );
          },
          leading: Container(
            width: 70,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(10),
              image: movieImg != null && movieImg.isNotEmpty
                  ? DecorationImage(
                image: NetworkImage(movieImg),
                fit: BoxFit.cover,
              )
                  : null,
            ),
            child: movieImg == null || movieImg.isEmpty
                ? const Icon(Icons.movie, size: 40, color: kLightBlackColor)
                : null,
          ),
          title: Text(
            movie['title'] ?? 'No Title',
            style: const TextStyle(fontWeight: FontWeight.bold, color: kBlackColor),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                movie['director'] ?? 'No Director',
                style: const TextStyle(color: kLightBlackColor),
              ),
              const SizedBox(height: 5),
              Text(
                'Year: ${movie['release_year'] ?? 'N/A'}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: kBlackColor,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Genre: ${movie['movie_genre'] ?? 'N/A'}',
                style: const TextStyle(
                  color: kLightBlackColor,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.purple.shade50,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        // AppBar'ın solundaki menü ikonunu Builder ile değiştiriyoruz
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: kBlackColor),
            onPressed: () {
              Scaffold.of(context).openDrawer(); // Drawer'ı aç
            },
          ),
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart, color: kBlackColor),
                onPressed: () {},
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
                    minWidth: 12,
                    minHeight: 12,
                  ),
                  child: const Text(
                    '1',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            ],
          ),
          const SizedBox(width: 10),
        ],
      ),
      // Yeni Drawer (yan menü) ekleniyor
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.purple.shade100, // Temanıza uygun bir renk
              ),
              child: const Text(
                'Menü',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Profil'),
              onTap: () {
                Navigator.pop(context); // Drawer'ı kapat
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProfileScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Çıkış Yap'),
              onTap: () {
                Navigator.pop(context); // Drawer'ı kapat
                // Mevcut tüm rotaları temizle ve Login sayfasına git
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                      (Route<dynamic> route) => false, // Tüm önceki rotaları kaldır
                );
              },
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          Positioned(
            top: screenHeight * 0.15,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(50),
                  topRight: Radius.circular(50),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20.0, 30.0, 20.0, 10.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Autocomplete<Map<String, dynamic>>(
                          fieldViewBuilder: (context, textEditingController, focusNode, onFieldSubmitted) {
                            _searchController.text = textEditingController.text;
                            return TextField(
                              controller: textEditingController,
                              focusNode: focusNode,
                              onSubmitted: (value) {
                                onFieldSubmitted();
                                if (value.isNotEmpty) {
                                  _fetchMovies('recommend', searchTerm: value);
                                }
                              },
                              decoration: InputDecoration(
                                hintText: 'Enter a movie name to make recommendation',
                                hintStyle: TextStyle(color: kLightBlackColor),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide.none,
                                ),
                                filled: true,
                                fillColor: Colors.grey[200],
                                contentPadding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 15.0),
                              ),
                            );
                          },
                          optionsBuilder: (TextEditingValue textEditingValue) async {
                            if (textEditingValue.text.isEmpty) {
                              return const Iterable<Map<String, dynamic>>.empty();
                            }
                            return await _movieService.searchMovieTitles(textEditingValue.text);
                          },
                          displayStringForOption: (option) => option['title'] ?? 'Unknown Movie',
                          onSelected: (Map<String, dynamic> selection) {
                            debugPrint('You selected: ${selection['title']}');
                            _searchController.text = selection['title'] ?? '';
                            _fetchMovies('recommend', searchTerm: selection['title']);
                          },
                          optionsViewBuilder: (context, onSelected, options) {
                            return Align(
                              alignment: Alignment.topLeft,
                              child: Material(
                                elevation: 4.0,
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(maxHeight: 200, maxWidth: MediaQuery.of(context).size.width * 0.9),
                                  child: ListView.builder(
                                    padding: EdgeInsets.zero,
                                    shrinkWrap: true,
                                    itemCount: options.length,
                                    itemBuilder: (BuildContext context, int index) {
                                      final option = options.elementAt(index);
                                      return ListTile(
                                        title: Text(option['title'] ?? 'Unknown Title', style: TextStyle(color: kBlackColor)),
                                        onTap: () {
                                          onSelected(option);
                                        },
                                      );
                                    },
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 10),
                        ElevatedButton(
                          onPressed: () {
                            if (_searchController.text.isNotEmpty) {
                              _fetchMovies('recommend', searchTerm: _searchController.text);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please enter a movie name to get recommendations.')),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kIconColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 15),
                          ),
                          child: const Text(
                            'Recommend Movies',
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: _selectedTab == 'new' ? kBlackColor : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: TextButton(
                              onPressed: () {
                                setState(() {
                                  _selectedTab = 'new';
                                });
                                _fetchMovies('new');
                              },
                              child: Text(
                                'New Movies',
                                style: TextStyle(
                                  color: _selectedTab == 'new' ? Colors.white : kLightBlackColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: _selectedTab == 'popular' ? kBlackColor : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: TextButton(
                              onPressed: () {
                                setState(() {
                                  _selectedTab = 'popular';
                                });
                                _fetchMovies('popular');
                              },
                              child: Text(
                                'Popular Movies',
                                style: TextStyle(
                                  color: _selectedTab == 'popular' ? Colors.white : kLightBlackColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _isLoading
                      ? const Expanded(
                    child: Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(kIconColor),
                      ),
                    ),
                  )
                      : _movies.isEmpty
                      ? const Expanded(
                    child: Center(
                      child: Text('No movies found.', style: TextStyle(color: kLightBlackColor)),
                    ),
                  )
                      : Expanded(
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                      itemCount: _movies.length,
                      itemBuilder: (context, index) {
                        final movie = _movies[index];
                        return _buildMovieListItem(context, movie);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_isFabMenuOpen)
            Positioned(
              left: 20,
              top: screenHeight * 0.35,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FloatingActionButton(
                    heroTag: "fab1",
                    mini: true,
                    backgroundColor: Colors.white,
                    onPressed: () {},
                    child: const Icon(Icons.mic, color: kBlackColor),
                  ),
                  const SizedBox(height: 10),
                  FloatingActionButton(
                    heroTag: "fab2",
                    mini: true,
                    backgroundColor: Colors.white,
                    onPressed: () {},
                    child: const Icon(Icons.close, color: kBlackColor),
                  ),
                  const SizedBox(height: 10),
                  FloatingActionButton(
                    heroTag: "fab3",
                    mini: true,
                    backgroundColor: Colors.white,
                    onPressed: () {},
                    child: const Icon(Icons.check, color: kIconColor),
                  ),
                  const SizedBox(height: 10),
                  FloatingActionButton(
                    heroTag: "fab4",
                    mini: true,
                    backgroundColor: Colors.white,
                    onPressed: () {},
                    child: const Icon(Icons.sentiment_satisfied_alt, color: kBlackColor),
                  ),
                  const SizedBox(height: 10),
                  FloatingActionButton(
                    heroTag: "fab5",
                    mini: true,
                    backgroundColor: Colors.white,
                    onPressed: _toggleFabMenu,
                    child: const Icon(Icons.menu, color: kBlackColor),
                  ),
                ],
              ),
            ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: kBlackColor,
        unselectedItemColor: kLightBlackColor,
        backgroundColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'New',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.star),
            label: 'Popular',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
      extendBody: true,
      floatingActionButtonLocation: FloatingActionButtonLocation.miniStartFloat,
      floatingActionButton: FloatingActionButton(
        onPressed: _toggleFabMenu,
        backgroundColor: Colors.white,
        elevation: 4,
        child: Icon(
          _isFabMenuOpen ? Icons.close : Icons.menu,
          color: kBlackColor,
        ),
      ),
    );
  }
}