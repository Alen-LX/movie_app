import 'dart:async';

import 'package:flutter/material.dart';

import '../models/movie_model.dart';
import '../services/api_services.dart';
import '../ui/widgets/item_movie_list_widget.dart';
import 'movie_detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ApiServices apiServices = ApiServices();
  final TextEditingController searchController = TextEditingController();

  final List<MovieModel> movies = [];

  MovieCategory selectedCategory = MovieCategory.popular;

  int currentPage = 1;

  bool isInitialLoading = false;
  bool isLoadingMore = false;
  bool hasMoreMovies = true;

  String searchQuery = '';
  String? errorMessage;

  Timer? searchDebounce;

  @override
  void initState() {
    super.initState();
    _loadMovies(reset: true);
  }

  @override
  void dispose() {
    searchDebounce?.cancel();
    searchController.dispose();
    super.dispose();
  }

  Future<void> _loadMovies({
    required bool reset,
  }) async {
    if (isInitialLoading || isLoadingMore) {
      return;
    }

    if (reset) {
      setState(() {
        currentPage = 1;
        hasMoreMovies = true;
        errorMessage = null;
        isInitialLoading = true;
        movies.clear();
      });
    } else {
      if (!hasMoreMovies) {
        return;
      }

      setState(() {
        errorMessage = null;
        isLoadingMore = true;
      });
    }

    try {
      final int pageToLoad = reset ? 1 : currentPage + 1;

      final List<MovieModel> newMovies;

      if (searchQuery.trim().isNotEmpty) {
        newMovies = await apiServices.searchMovies(
          query: searchQuery,
          page: pageToLoad,
        );
      } else {
        newMovies = await apiServices.getMoviesByCategory(
          category: selectedCategory,
          page: pageToLoad,
        );
      }

      setState(() {
        if (reset) {
          movies.clear();
        }

        movies.addAll(newMovies);
        currentPage = pageToLoad;
        hasMoreMovies = newMovies.isNotEmpty;
        isInitialLoading = false;
        isLoadingMore = false;
      });
    } catch (error) {
      setState(() {
        errorMessage = error.toString();
        isInitialLoading = false;
        isLoadingMore = false;
      });
    }
  }

  Future<void> _refreshMovies() async {
    await _loadMovies(reset: true);
  }

  void _onSearchChanged(String value) {
    searchDebounce?.cancel();

    searchDebounce = Timer(
      const Duration(milliseconds: 600),
          () {
        searchQuery = value.trim();
        _loadMovies(reset: true);
      },
    );
  }

  void _clearSearch() {
    searchController.clear();
    searchQuery = '';
    _loadMovies(reset: true);
  }

  void _selectCategory(MovieCategory category) {
    if (selectedCategory == category && searchQuery.isEmpty) {
      return;
    }

    searchController.clear();
    searchQuery = '';

    setState(() {
      selectedCategory = category;
    });

    _loadMovies(reset: true);
  }

  void _openMovieDetail(MovieModel movie) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 450),
        reverseTransitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (context, animation, secondaryAnimation) {
          return MovieDetailPage(movie: movie);
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final Animation<Offset> slideAnimation = Tween<Offset>(
            begin: const Offset(0.18, 0),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
          );

          final Animation<double> fadeAnimation = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOut,
          );

          return FadeTransition(
            opacity: fadeAnimation,
            child: SlideTransition(
              position: slideAnimation,
              child: child,
            ),
          );
        },
      ),
    );
  }

  void _goBackToLanding() {
    Navigator.pop(context);
  }

  String _getCategoryLabel(MovieCategory category) {
    switch (category) {
      case MovieCategory.popular:
        return 'Populares';
      case MovieCategory.topRated:
        return 'Mejor valoradas';
      case MovieCategory.nowPlaying:
        return 'En cartelera';
      case MovieCategory.upcoming:
        return 'Próximamente';
    }
  }

  String _getHeaderDescription() {
    if (searchQuery.isNotEmpty) {
      return 'Resultados para "$searchQuery"';
    }

    switch (selectedCategory) {
      case MovieCategory.popular:
        return 'Películas populares del momento.';
      case MovieCategory.topRated:
        return 'Películas con mejor valoración.';
      case MovieCategory.nowPlaying:
        return 'Películas actualmente en cartelera.';
      case MovieCategory.upcoming:
        return 'Próximos estrenos disponibles.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff070B1A),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xff070B1A),
              Color(0xff121936),
              Color(0xff1E1B4B),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: _buildBody(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (isInitialLoading) {
      return _buildLoading();
    }

    if (errorMessage != null && movies.isEmpty) {
      return _buildError(errorMessage!);
    }

    if (movies.isEmpty) {
      return _buildEmpty();
    }

    return RefreshIndicator(
      color: const Color(0xffFACC15),
      backgroundColor: const Color(0xff111827),
      onRefresh: _refreshMovies,
      child: ListView.builder(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: movies.length + 1,
        itemBuilder: (context, index) {
          if (index == movies.length) {
            return _buildLoadMoreButton();
          }

          final MovieModel movie = movies[index];

          return TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: 1),
            duration: Duration(
              milliseconds: 300 + ((index % 8) * 45),
            ),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 24 * (1 - value)),
                  child: child,
                ),
              );
            },
            child: ItemMovieListWidget(
              movie: movie,
              onTap: () {
                _openMovieDetail(movie);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _headerIconButton(
                icon: Icons.arrow_back_ios_new_rounded,
                onPressed: _goBackToLanding,
              ),

              const SizedBox(width: 10),

              const Expanded(
                child: Text(
                  'TMDB API',
                  style: TextStyle(
                    color: Color(0xffFACC15),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ),

              _headerIconButton(
                icon: Icons.refresh_rounded,
                onPressed: _refreshMovies,
              ),
            ],
          ),

          const SizedBox(height: 12),

          const Text(
            'Movie App',
            style: TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.8,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            _getHeaderDescription(),
            style: TextStyle(
              color: Colors.white.withOpacity(0.70),
              fontSize: 14,
              height: 1.3,
            ),
          ),

          const SizedBox(height: 16),

          _buildSearchBox(),

          const SizedBox(height: 14),

          _buildCategoryList(),
        ],
      ),
    );
  }

  Widget _buildSearchBox() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.09),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.white.withOpacity(0.13),
        ),
      ),
      child: TextField(
        controller: searchController,
        onChanged: _onSearchChanged,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        cursorColor: const Color(0xffFACC15),
        decoration: InputDecoration(
          hintText: 'Buscar película...',
          hintStyle: TextStyle(
            color: Colors.white.withOpacity(0.45),
            fontSize: 14,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: Color(0xffFACC15),
          ),
          suffixIcon: searchController.text.isNotEmpty
              ? IconButton(
            onPressed: _clearSearch,
            icon: const Icon(
              Icons.close_rounded,
              color: Colors.white70,
            ),
          )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 15,
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryList() {
    final List<MovieCategory> categories = [
      MovieCategory.popular,
      MovieCategory.topRated,
      MovieCategory.nowPlaying,
      MovieCategory.upcoming,
    ];

    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: categories.length,
        separatorBuilder: (context, index) {
          return const SizedBox(width: 10);
        },
        itemBuilder: (context, index) {
          final MovieCategory category = categories[index];
          final bool isSelected =
              selectedCategory == category && searchQuery.isEmpty;

          return ChoiceChip(
            selected: isSelected,
            onSelected: (_) {
              _selectCategory(category);
            },
            showCheckmark: false,
            label: Text(
              _getCategoryLabel(category),
              style: TextStyle(
                color: isSelected ? const Color(0xff111827) : Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            selectedColor: const Color(0xffFACC15),
            backgroundColor: Colors.white.withOpacity(0.09),
            side: BorderSide(
              color: isSelected
                  ? const Color(0xffFACC15)
                  : Colors.white.withOpacity(0.13),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoadMoreButton() {
    if (!hasMoreMovies) {
      return Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 8),
        child: Center(
          child: Text(
            'No hay más películas por mostrar.',
            style: TextStyle(
              color: Colors.white.withOpacity(0.55),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 4, 0, 10),
      child: SizedBox(
        width: double.infinity,
        height: 54,
        child: ElevatedButton.icon(
          onPressed: isLoadingMore
              ? null
              : () {
            _loadMovies(reset: false);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xff7C4DFF),
            disabledBackgroundColor: Colors.white.withOpacity(0.12),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
          ),
          icon: isLoadingMore
              ? const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: Color(0xffFACC15),
            ),
          )
              : const Icon(Icons.add_rounded),
          label: Text(
            isLoadingMore ? 'Cargando más películas...' : 'Cargar más películas',
            style: const TextStyle(
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }

  Widget _headerIconButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.12),
        ),
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(
          icon,
          color: Colors.white,
          size: 20,
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return const Center(
      child: CircularProgressIndicator(
        color: Color(0xffFACC15),
      ),
    );
  }

  Widget _buildError(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: const Color(0xff111827),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.redAccent.withOpacity(0.35),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.wifi_off_rounded,
                color: Colors.redAccent,
                size: 42,
              ),
              const SizedBox(height: 14),
              const Text(
                'No se pudo cargar la información',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                error,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.65),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: _refreshMovies,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff7C4DFF),
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.movie_filter_rounded,
              color: Color(0xffFACC15),
              size: 48,
            ),
            const SizedBox(height: 14),
            Text(
              searchQuery.isNotEmpty
                  ? 'No se encontraron resultados para "$searchQuery".'
                  : 'No se encontraron películas.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(0.78),
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}