import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/cast_model.dart';
import '../models/movie_model.dart';
import '../models/review_model.dart';
import '../ui/utils/constants.dart';

enum MovieCategory {
  popular,
  topRated,
  nowPlaying,
  upcoming,
}

class ApiServices {
  Future<List<MovieModel>> getPopularMovies({int page = 1}) async {
    return getMoviesByCategory(
      category: MovieCategory.popular,
      page: page,
    );
  }

  Future<List<MovieModel>> getMoviesByCategory({
    required MovieCategory category,
    int page = 1,
  }) async {
    final String endpoint = _getCategoryEndpoint(category);

    final Uri url = Uri.parse(
      '${Constants.baseUrl}$endpoint?api_key=${Constants.apiKey}&language=es-ES&page=$page',
    );

    return _getMoviesFromUrl(url);
  }

  Future<List<MovieModel>> searchMovies({
    required String query,
    int page = 1,
  }) async {
    final String cleanQuery = query.trim();

    if (cleanQuery.isEmpty) {
      return [];
    }

    final Uri url = Uri.parse(
      '${Constants.baseUrl}/search/movie?api_key=${Constants.apiKey}&language=es-ES&query=${Uri.encodeQueryComponent(cleanQuery)}&page=$page&include_adult=false',
    );

    return _getMoviesFromUrl(url);
  }

  Future<List<MovieModel>> _getMoviesFromUrl(Uri url) async {
    final http.Response response = await http.get(url);

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final List<dynamic> results = data['results'] ?? [];

      return results
          .map((movieJson) => MovieModel.fromJson(movieJson))
          .toList();
    } else {
      throw Exception('Error al obtener películas');
    }
  }

  String _getCategoryEndpoint(MovieCategory category) {
    switch (category) {
      case MovieCategory.popular:
        return '/movie/popular';
      case MovieCategory.topRated:
        return '/movie/top_rated';
      case MovieCategory.nowPlaying:
        return '/movie/now_playing';
      case MovieCategory.upcoming:
        return '/movie/upcoming';
    }
  }

  Future<List<CastModel>> getMovieCast(int movieId) async {
    final Uri url = Uri.parse(
      '${Constants.baseUrl}/movie/$movieId/credits?api_key=${Constants.apiKey}&language=es-ES',
    );

    final http.Response response = await http.get(url);

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final List<dynamic> cast = data['cast'] ?? [];

      return cast.map((castJson) => CastModel.fromJson(castJson)).toList();
    } else {
      throw Exception('Error al obtener el reparto de la película');
    }
  }

  Future<List<ReviewModel>> getMovieReviews(int movieId) async {
    final Uri url = Uri.parse(
      '${Constants.baseUrl}/movie/$movieId/reviews?api_key=${Constants.apiKey}&language=es-ES&page=1',
    );

    final http.Response response = await http.get(url);

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final List<dynamic> results = data['results'] ?? [];

      return results
          .map((reviewJson) => ReviewModel.fromJson(reviewJson))
          .toList();
    } else {
      throw Exception('Error al obtener reseñas de la película');
    }
  }
}