class ReviewModel {
  final String id;
  final String author;
  final String content;
  final String createdAt;

  ReviewModel({
    required this.id,
    required this.author,
    required this.content,
    required this.createdAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'] ?? '',
      author: json['author'] ?? 'Usuario',
      content: json['content'] ?? 'Sin reseña disponible',
      createdAt: json['created_at'] ?? '',
    );
  }
}