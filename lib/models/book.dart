class Book {
  final String id;
  final String title;
  final String author;
  final String genre;
  final String description;
  final String coverUrl;
  final int totalPages;
  final int readingTime; // в минутах
  final double rating;
  final DateTime dateAdded;
  int currentPage;
  bool isReading;
  bool isFinished;
  DateTime? lastRead;
  List<String> tags;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.genre,
    required this.description,
    required this.coverUrl,
    required this.totalPages,
    required this.readingTime,
    required this.rating,
    required this.dateAdded,
    this.currentPage = 0,
    this.isReading = false,
    this.isFinished = false,
    this.lastRead,
    this.tags = const [],
  });

  factory Book.fromJson(Map<String, dynamic> json) => Book(
      id: json['id'],
      title: json['title'],
      author: json['author'],
      genre: json['genre'],
      description: json['description'],
      coverUrl: json['coverUrl'],
      totalPages: json['totalPages'],
      readingTime: json['readingTime'],
      rating: json['rating']?.toDouble() ?? 0.0,
      dateAdded: DateTime.parse(json['dateAdded']),
      currentPage: json['currentPage'] ?? 0,
      isReading: json['isReading'] ?? false,
      isFinished: json['isFinished'] ?? false,
      lastRead: json['lastRead'] != null ? DateTime.parse(json['lastRead']) : null,
      tags: List<String>.from(json['tags'] ?? []),
    );

  Map<String, dynamic> toJson() => {
      'id': id,
      'title': title,
      'author': author,
      'genre': genre,
      'description': description,
      'coverUrl': coverUrl,
      'totalPages': totalPages,
      'readingTime': readingTime,
      'rating': rating,
      'dateAdded': dateAdded.toIso8601String(),
      'currentPage': currentPage,
      'isReading': isReading,
      'isFinished': isFinished,
      'lastRead': lastRead?.toIso8601String(),
      'tags': tags,
    };

  double get progress => totalPages > 0 ? currentPage / totalPages : 0;

  String get progressText => '$currentPage/$totalPages';

  int get remainingPages => totalPages - currentPage;

  String get status {
    if (isFinished) return 'Прочитано';
    if (isReading) return 'Читаю';
    return 'В планах';
  }

  int get estimatedRemainingTime {
    if (totalPages == 0) return 0;
    final pagesPerMinute = totalPages / readingTime;
    return (remainingPages / pagesPerMinute).round();
  }
}