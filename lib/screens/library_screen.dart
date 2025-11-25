import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../widgets/book_card.dart';
import '../models/book.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final DatabaseService _database = DatabaseService();
  late List<Book> _readingBooks;
  late List<Book> _finishedBooks;
  late List<Book> _plannedBooks;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    await _database.initialize();
    setState(() {
      _readingBooks = _database.getReadingBooks();
      _finishedBooks = _database.getFinishedBooks();
      _plannedBooks = _database.getPlannedBooks();
    });
  }

  @override
  Widget build(BuildContext context) => DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Библиотека'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.play_arrow), text: 'Читаю'),
              Tab(icon: Icon(Icons.check), text: 'Прочитано'),
              Tab(icon: Icon(Icons.schedule), text: 'В планах'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildBookList(_readingBooks, 'Читаю'),
            _buildBookList(_finishedBooks, 'Прочитано'),
            _buildBookList(_plannedBooks, 'В планах'),
          ],
        ),
      ),
    );

  Widget _buildBookList(List<Book> books, String category) {
    if (books.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getCategoryIcon(category),
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              _getEmptyMessage(category),
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadBooks,
      child: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: books.length,
        itemBuilder: (context, index) => BookCard(book: books[index]),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Читаю':
        return Icons.play_arrow;
      case 'Прочитано':
        return Icons.check;
      case 'В планах':
        return Icons.schedule;
      default:
        return Icons.book;
    }
  }

  String _getEmptyMessage(String category) {
    switch (category) {
      case 'Читаю':
        return 'Нет книг в чтении';
      case 'Прочитано':
        return 'Нет прочитанных книг';
      case 'В планах':
        return 'Нет книг в планах';
      default:
        return 'Нет книг';
    }
  }
}