import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart';
import '../models/book.dart';
import '../models/note.dart';
import '../models/reading_session.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  List<Book> _books = [];
  List<Note> _notes = [];
  List<ReadingSession> _sessions = [];
  
  final String _booksFileName = 'user_books.json';
  final String _notesFileName = 'user_notes.json';
  final String _sessionsFileName = 'reading_sessions.json';

  List<Book> get books => List.unmodifiable(_books);
  List<Note> get notes => List.unmodifiable(_notes);
  List<ReadingSession> get sessions => List.unmodifiable(_sessions);

  

  Future<void> initialize() async {
    await _loadBooks();
    await _loadNotes();
    await _loadSessions();
    
    if (_books.isEmpty) {
      await _loadSampleBooks();
    }
  }

  Future<void> _loadSampleBooks() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/data/books.json');
      final List<dynamic> jsonList = json.decode(jsonString);
      _books = jsonList.map((json) => Book.fromJson(json)).toList();
      await _saveBooks();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error loading sample books: $e');
      }
      _books = _createSampleBooks();
      await _saveBooks();
    }
  }

  List<Book> _createSampleBooks() => [
      Book(
        id: '1',
        title: 'Мастер и Маргарита',
        author: 'Михаил Булгаков',
        genre: 'Классика',
        description: 'Великий роман о добре и зле, любви и предательстве, происходящий в Москве 1930-х годов.',
        coverUrl: '',
        totalPages: 480,
        readingTime: 1200,
        rating: 4.8,
        dateAdded: DateTime.now().subtract(const Duration(days: 30)),
        currentPage: 150,
        isReading: true,
        lastRead: DateTime.now().subtract(const Duration(hours: 2)),
        tags: ['мистика', 'сатира', 'любовь'],
      ),
      Book(
        id: '2',
        title: '1984',
        author: 'Джордж Оруэлл',
        genre: 'Антиутопия',
        description: 'Классическая антиутопия о тоталитарном обществе и борьбе за свободу мысли.',
        coverUrl: '',
        totalPages: 328,
        readingTime: 900,
        rating: 4.7,
        dateAdded: DateTime.now().subtract(const Duration(days: 25)),
        currentPage: 328,
        isFinished: true,
        lastRead: DateTime.now().subtract(const Duration(days: 5)),
        tags: ['антиутопия', 'политика', 'философия'],
      ),
    ];

  Future<void> _loadBooks() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$_booksFileName');
      
      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final List<dynamic> jsonList = json.decode(jsonString);
        _books = jsonList.map((json) => Book.fromJson(json)).toList();
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error loading books: $e');
      }
      _books = [];
    }
  }

  Future<void> _loadNotes() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$_notesFileName');
      
      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final List<dynamic> jsonList = json.decode(jsonString);
        _notes = jsonList.map((json) => Note.fromJson(json)).toList();
      } else {
        await _loadSampleNotes();
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error loading notes: $e');
      }
      _notes = [];
    }
  }

  Future<void> _loadSessions() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$_sessionsFileName');
      
      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final List<dynamic> jsonList = json.decode(jsonString);
        _sessions = jsonList.map((json) => ReadingSession.fromJson(json)).toList();
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error loading sessions: $e');
      }
      _sessions = [];
    }
  }

  Future<void> _loadSampleNotes() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/data/sample_notes.json');
      final List<dynamic> jsonList = json.decode(jsonString);
      _notes = jsonList.map((json) => Note.fromJson(json)).toList();
      await _saveNotes();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error loading sample notes: $e');
      }
      _notes = [];
    }
  }

  Future<void> _saveBooks() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$_booksFileName');
      final jsonList = _books.map((book) => book.toJson()).toList();
      await file.writeAsString(json.encode(jsonList));
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error saving books: $e');
      }
    }
  }

  Future<void> _saveNotes() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$_notesFileName');
      final jsonList = _notes.map((note) => note.toJson()).toList();
      await file.writeAsString(json.encode(jsonList));
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error saving notes: $e');
      }
    }
  }

  Future<void> _saveSessions() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$_sessionsFileName');
      final jsonList = _sessions.map((session) => session.toJson()).toList();
      await file.writeAsString(json.encode(jsonList));
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error saving sessions: $e');
      }
    }
  }

  // Books methods
  Book? getBookById(String id) {
    try {
      return _books.firstWhere((book) => book.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Book> getReadingBooks() => _books.where((book) => book.isReading && !book.isFinished).toList();

  List<Book> getFinishedBooks() => _books.where((book) => book.isFinished).toList();

  List<Book> getPlannedBooks() => _books.where((book) => !book.isReading && !book.isFinished).toList();

  Future<void> updateReadingProgress(String bookId, int currentPage) async {
    final book = getBookById(bookId);
    if (book != null) {
      book.currentPage = currentPage;
      book.isReading = true;
      book.lastRead = DateTime.now();
      
      if (currentPage >= book.totalPages) {
        book.isFinished = true;
        book.isReading = false;
      }
      
      await _saveBooks();
    }
  }

  Future<void> startReading(String bookId) async {
    final book = getBookById(bookId);
    if (book != null) {
      book.isReading = true;
      book.lastRead = DateTime.now();
      await _saveBooks();
    }
  }

  Future<void> finishReading(String bookId) async {
    final book = getBookById(bookId);
    if (book != null) {
      book.isFinished = true;
      book.isReading = false;
      book.currentPage = book.totalPages;
      await _saveBooks();
    }
  }

  // Notes methods
  List<Note> getNotesForBook(String bookId) => _notes.where((note) => note.bookId == bookId).toList();

  Future<void> addNote(Note note) async {
    _notes.add(note);
    await _saveNotes();
  }

  Future<void> updateNote(String noteId, String title, String content) async {
    final index = _notes.indexWhere((n) => n.id == noteId);
    if (index != -1) {
      final note = _notes[index];
      final updatedNote = Note(
        id: note.id,
        bookId: note.bookId,
        title: title,
        content: content,
        pageNumber: note.pageNumber,
        createdAt: note.createdAt,
        updatedAt: DateTime.now(),
        chapter: note.chapter,
        tags: note.tags,
      );
      _notes[index] = updatedNote;
      await _saveNotes();
    }
  }

  Future<void> deleteNote(String noteId) async {
    _notes.removeWhere((note) => note.id == noteId);
    await _saveNotes();
  }

  // Sessions methods
  Future<void> addReadingSession(ReadingSession session) async {
    _sessions.add(session);
    await _saveSessions();
  }

  List<ReadingSession> getSessionsForBook(String bookId) => _sessions.where((session) => session.bookId == bookId).toList();

  // Search
  List<Book> searchBooks(String query) {
    if (query.isEmpty) return _books;
    
    final lowercaseQuery = query.toLowerCase();
    return _books.where((book) =>
      book.title.toLowerCase().contains(lowercaseQuery) ||
      book.author.toLowerCase().contains(lowercaseQuery) ||
      book.genre.toLowerCase().contains(lowercaseQuery) ||
      book.description.toLowerCase().contains(lowercaseQuery) ||
      book.tags.any((tag) => tag.toLowerCase().contains(lowercaseQuery))
    ).toList();
  }

  // Statistics
  int get totalBooksCount => _books.length;
  int get finishedBooksCount => _books.where((book) => book.isFinished).length;
  int get readingBooksCount => _books.where((book) => book.isReading).length;
  int get totalPagesRead => _books.fold(0, (sum, book) => sum + book.currentPage);
  int get totalReadingTime => _books.fold(0, (sum, book) => sum + (book.isFinished ? book.readingTime : 0));

  Map<String, int> getReadingStatsByGenre() {
    final Map<String, int> stats = {};
    for (final book in _books.where((book) => book.isFinished)) {
      stats[book.genre] = (stats[book.genre] ?? 0) + 1;
    }
    return stats;
  }

  Map<DateTime, int> getReadingActivity() {
    final Map<DateTime, int> activity = {};
    final now = DateTime.now();
    
    for (int i = 30; i >= 0; i--) {
      final date = DateTime(now.year, now.month, now.day - i);
      activity[date] = 0;
    }
    
    for (final book in _books) {
      if (book.lastRead != null) {
        final date = DateTime(book.lastRead!.year, book.lastRead!.month, book.lastRead!.day);
        if (activity.containsKey(date)) {
          activity[date] = activity[date]! + 1;
        }
      }
    }
    
    return activity;
  }
}