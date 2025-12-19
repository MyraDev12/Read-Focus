import 'dart:convert';

class Book {
  final String id;
  final String title;
  final String author;
  final int totalPages;
  final DateTime createdAt;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.totalPages,
    required this.createdAt,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'] as String,
      title: json['title'] as String,
      author: json['author'] as String,
      totalPages: json['totalPages'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'author': author,
        'totalPages': totalPages,
        'createdAt': createdAt.toIso8601String(),
      };

  @override
  String toString() => jsonEncode(toJson());
}
