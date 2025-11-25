class ReadingSession {
  final String id;
  final String bookId;
  final DateTime startTime;
  final DateTime endTime;
  final int startPage;
  final int endPage;
  final int pagesRead;

  ReadingSession({
    required this.id,
    required this.bookId,
    required this.startTime,
    required this.endTime,
    required this.startPage,
    required this.endPage,
  }) : pagesRead = endPage - startPage;

  factory ReadingSession.fromJson(Map<String, dynamic> json) => ReadingSession(
      id: json['id'],
      bookId: json['bookId'],
      startTime: DateTime.parse(json['startTime']),
      endTime: DateTime.parse(json['endTime']),
      startPage: json['startPage'],
      endPage: json['endPage'],
    );

  Map<String, dynamic> toJson() => {
      'id': id,
      'bookId': bookId,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'startPage': startPage,
      'endPage': endPage,
    };

  Duration get duration => endTime.difference(startTime);

  int get minutesRead => duration.inMinutes;

  double get pagesPerMinute => minutesRead > 0 ? pagesRead / minutesRead : 0;
}