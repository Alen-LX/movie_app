import 'package:flutter/material.dart';

import '../../models/movie_model.dart';
import '../utils/constants.dart';

class ItemMovieListWidget extends StatelessWidget {
  final MovieModel movie;
  final VoidCallback onTap;

  const ItemMovieListWidget({
    super.key,
    required this.movie,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 214,
      margin: const EdgeInsets.only(bottom: 18),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(26),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(26),
          child: Ink(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xff111827).withOpacity(0.92),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: Colors.white.withOpacity(0.10),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.28),
                  blurRadius: 18,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: [
                _buildPoster(),
                const SizedBox(width: 14),
                Expanded(
                  child: _buildMovieInfo(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPoster() {
    return Hero(
      tag: 'poster-${movie.id}',
      child: Material(
        color: Colors.transparent,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: movie.posterPath.isNotEmpty
              ? Image.network(
            '${Constants.imagePath}${movie.posterPath}',
            width: 118,
            height: 188,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return _imageError();
            },
          )
              : _imageError(),
        ),
      ),
    );
  }

  Widget _buildMovieInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          movie.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            height: 1.15,
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 8),

        Row(
          children: [
            _ratingBadge(),
            const SizedBox(width: 8),
            Expanded(
              child: _dateBadge(),
            ),
          ],
        ),

        const SizedBox(height: 8),

        _voteCountBadge(),

        const SizedBox(height: 9),

        Expanded(
          child: Text(
            movie.overview.isNotEmpty
                ? movie.overview
                : 'Sin descripción disponible.',
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withOpacity(0.70),
              fontSize: 12.6,
              height: 1.32,
            ),
          ),
        ),

        const SizedBox(height: 8),

        const Row(
          children: [
            Text(
              'Ver detalle',
              style: TextStyle(
                color: Color(0xffFACC15),
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(width: 4),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: Color(0xffFACC15),
              size: 13,
            ),
          ],
        ),
      ],
    );
  }

  Widget _ratingBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xffFACC15).withOpacity(0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xffFACC15).withOpacity(0.35),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.star_rounded,
            color: Color(0xffFACC15),
            size: 15,
          ),
          const SizedBox(width: 3),
          Text(
            movie.voteAverage.toStringAsFixed(1),
            style: const TextStyle(
              color: Color(0xffFACC15),
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _dateBadge() {
    return Row(
      children: [
        Icon(
          Icons.calendar_month_rounded,
          color: Colors.white.withOpacity(0.58),
          size: 15,
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            movie.releaseDate,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withOpacity(0.62),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _voteCountBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withOpacity(0.10),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.how_to_vote_rounded,
            color: Color(0xff38BDF8),
            size: 15,
          ),
          const SizedBox(width: 5),
          Text(
            '${_formatVoteCount(movie.voteCount)} votos',
            style: TextStyle(
              color: Colors.white.withOpacity(0.78),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  String _formatVoteCount(int value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    }

    if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}K';
    }

    return value.toString();
  }

  Widget _imageError() {
    return Container(
      width: 118,
      height: 188,
      color: const Color(0xff1F2937),
      child: const Icon(
        Icons.movie_creation_rounded,
        color: Color(0xff7C4DFF),
        size: 38,
      ),
    );
  }
}