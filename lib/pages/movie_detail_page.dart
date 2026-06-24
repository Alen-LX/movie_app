import 'package:flutter/material.dart';

import '../models/cast_model.dart';
import '../models/movie_model.dart';
import '../models/review_model.dart';
import '../services/api_services.dart';
import '../ui/utils/constants.dart';
import '../ui/widgets/item_cast_widget.dart';
import '../ui/widgets/item_review_widget.dart';
import '../ui/widgets/title_description_widget.dart';

class MovieDetailPage extends StatefulWidget {
  final MovieModel movie;

  const MovieDetailPage({
    super.key,
    required this.movie,
  });

  @override
  State<MovieDetailPage> createState() => _MovieDetailPageState();
}

class _MovieDetailPageState extends State<MovieDetailPage> {
  final ApiServices apiServices = ApiServices();

  late Future<List<CastModel>> movieCast;
  late Future<List<ReviewModel>> movieReviews;

  @override
  void initState() {
    super.initState();
    movieCast = apiServices.getMovieCast(widget.movie.id);
    movieReviews = apiServices.getMovieReviews(widget.movie.id);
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
              Color(0xff111827),
              Color(0xff1E1B4B),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                _buildHeader(context),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 26),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoCards(),
                      const SizedBox(height: 22),
                      TitleDescriptionWidget(
                        title: 'Descripción',
                        description: widget.movie.overview.isNotEmpty
                            ? widget.movie.overview
                            : 'No hay descripción disponible para esta película.',
                      ),
                      const SizedBox(height: 24),
                      _buildCastSection(),
                      const SizedBox(height: 24),
                      _buildReviewSection(),
                      const SizedBox(height: 26),
                      _buildBackButton(context),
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

  Widget _buildHeader(BuildContext context) {
    final String backdropUrl =
        '${Constants.imagePath}${widget.movie.backdropPath}';
    final String posterUrl = '${Constants.imagePath}${widget.movie.posterPath}';

    return SizedBox(
      height: 390,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(34),
            ),
            child: widget.movie.backdropPath.isNotEmpty
                ? Image.network(
              backdropUrl,
              width: double.infinity,
              height: 255,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return _imageError(height: 255);
              },
            )
                : _imageError(height: 255),
          ),
          Container(
            height: 255,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(34),
              ),
              gradient: LinearGradient(
                colors: [
                  Colors.black.withOpacity(0.20),
                  Colors.black.withOpacity(0.70),
                  const Color(0xff070B1A),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          Positioned(
            top: 14,
            left: 14,
            child: _circleButton(
              icon: Icons.arrow_back_ios_new_rounded,
              onTap: () {
                Navigator.pop(context);
              },
            ),
          ),
          Positioned(
            top: 14,
            right: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.42),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: Colors.white.withOpacity(0.18),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.star_rounded,
                    color: Color(0xffFACC15),
                    size: 18,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    widget.movie.voteAverage.toStringAsFixed(1),
                    style: const TextStyle(
                      color: Color(0xffFACC15),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 18,
            right: 18,
            bottom: 0,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Hero(
                  tag: 'poster-${widget.movie.id}',
                  child: Material(
                    color: Colors.transparent,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: widget.movie.posterPath.isNotEmpty
                          ? Image.network(
                        posterUrl,
                        width: 128,
                        height: 190,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _imageError(width: 128, height: 190);
                        },
                      )
                          : _imageError(width: 128, height: 190),
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, child) {
                        return Opacity(
                          opacity: value,
                          child: Transform.translate(
                            offset: Offset(18 * (1 - value), 0),
                            child: child,
                          ),
                        );
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.movie.title,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 23,
                              height: 1.08,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.movie.originalTitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.62),
                              fontSize: 13,
                              height: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCards() {
    return Row(
      children: [
        Expanded(
          child: _infoCard(
            icon: Icons.calendar_month_rounded,
            title: 'Estreno',
            value: widget.movie.releaseDate,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _infoCard(
            icon: Icons.trending_up_rounded,
            title: 'Popularidad',
            value: widget.movie.popularity.toStringAsFixed(1),
          ),
        ),
      ],
    );
  }

  Widget _buildCastSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(
          title: 'Reparto',
          icon: Icons.groups_rounded,
        ),
        const SizedBox(height: 14),
        FutureBuilder<List<CastModel>>(
          future: movieCast,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 140,
                child: Center(
                  child: CircularProgressIndicator(
                    color: Color(0xffFACC15),
                  ),
                ),
              );
            }

            if (snapshot.hasError) {
              return _messageBox('No se pudo cargar el reparto.');
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return _messageBox('No hay reparto disponible.');
            }

            final List<CastModel> cast = snapshot.data!;

            return SizedBox(
              height: 160,
              child: ListView.separated(
                physics: const BouncingScrollPhysics(),
                scrollDirection: Axis.horizontal,
                itemCount: cast.length > 10 ? 10 : cast.length,
                separatorBuilder: (context, index) {
                  return const SizedBox(width: 12);
                },
                itemBuilder: (context, index) {
                  return TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: 1),
                    duration: Duration(milliseconds: 350 + (index * 60)),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) {
                      return Opacity(
                        opacity: value,
                        child: Transform.translate(
                          offset: Offset(0, 18 * (1 - value)),
                          child: child,
                        ),
                      );
                    },
                    child: ItemCastWidget(cast: cast[index]),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildReviewSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(
          title: 'Reseñas',
          icon: Icons.rate_review_rounded,
        ),
        const SizedBox(height: 14),
        FutureBuilder<List<ReviewModel>>(
          future: movieReviews,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(18),
                  child: CircularProgressIndicator(
                    color: Color(0xffFACC15),
                  ),
                ),
              );
            }

            if (snapshot.hasError) {
              return _messageBox('No se pudo cargar las reseñas.');
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return _messageBox('No hay reseñas disponibles.');
            }

            final List<ReviewModel> reviews = snapshot.data!;

            return Column(
              children: reviews.take(3).map((review) {
                return TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 420),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) {
                    return Opacity(
                      opacity: value,
                      child: Transform.translate(
                        offset: Offset(0, 22 * (1 - value)),
                        child: child,
                      ),
                    );
                  },
                  child: ItemReviewWidget(review: review),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _sectionTitle({
    required String title,
    required IconData icon,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          color: const Color(0xffFACC15),
          size: 23,
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.white.withOpacity(0.12),
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: const Color(0xffFACC15),
            size: 25,
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              color: Colors.white.withOpacity(0.58),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _messageBox(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withOpacity(0.10),
        ),
      ),
      child: Text(
        message,
        style: TextStyle(
          color: Colors.white.withOpacity(0.70),
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildBackButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xff7C4DFF),
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
        ),
        onPressed: () {
          Navigator.pop(context);
        },
        icon: const Icon(Icons.arrow_back_rounded),
        label: const Text(
          'Volver a películas',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _circleButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.black.withOpacity(0.38),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: Colors.white.withOpacity(0.16),
            ),
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 20,
          ),
        ),
      ),
    );
  }

  Widget _imageError({
    double width = double.infinity,
    required double height,
  }) {
    return Container(
      width: width,
      height: height,
      color: const Color(0xff1F2937),
      child: const Icon(
        Icons.movie_creation_rounded,
        color: Color(0xff7C4DFF),
        size: 44,
      ),
    );
  }
}