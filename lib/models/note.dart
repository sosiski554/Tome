class Note {
  final String id;
  final String bookId;
  final String title;
  final String content;
  final int pageNumber;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? chapter;
  final List<String> tags;

  Note({
    required this.id,
    required this.bookId,
    required this.title,
    required this.content,
    required this.pageNumber,
    required this.createdAt,
    required this.updatedAt,
    this.chapter,
    this.tags = const [],
  });

  factory Note.fromJson(Map<String, dynamic> json) => Note(
      id: json['id'],
      bookId: json['bookId'],
      title: json['title'],
      content: json['content'],
      pageNumber: json['pageNumber'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      chapter: json['chapter'],
      tags: List<String>.from(json['tags'] ?? []),
    );

  Map<String, dynamic> toJson() => {
      'id': id,
      'bookId': bookId,
      'title': title,
      'content': content,
      'pageNumber': pageNumber,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'chapter': chapter,
      'tags': tags,
    };

  String get preview => content.length > 100 ? '${content.substring(0, 100)}...' : content;

  Note copyWith({
    String? title,
    String? content,
    int? pageNumber,
    String? chapter,
    List<String>? tags,
  }) => Note(
      id: id,
      bookId: bookId,
      title: title ?? this.title,
      content: content ?? this.content,
      pageNumber: pageNumber ?? this.pageNumber,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
      chapter: chapter ?? this.chapter,
      tags: tags ?? this.tags,
    );
}