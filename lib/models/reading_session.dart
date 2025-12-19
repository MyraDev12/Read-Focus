import 'dart:convert';

class ReadingSession {
  final String id;
  final String bookId;
  final int durationMinutes;
  final DateTime dateTime;
  final String notes;

  ReadingSession({
    required this.id,
    required this.bookId,
    required this.durationMinutes,
    required this.dateTime,
    required this.notes,
  });

  factory ReadingSession.fromJson(Map<String, dynamic> json) {
    return ReadingSession(
      id: json['id'] as String,
      bookId: json['bookId'] as String,
      durationMinutes: json['durationMinutes'] as int,
      dateTime: DateTime.parse(json['dateTime'] as String),
      notes: json['notes'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'bookId': bookId,
        'durationMinutes': durationMinutes,
        'dateTime': dateTime.toIso8601String(),
        'notes': notes,
      };

  @override
  String toString() => jsonEncode(toJson());
}
