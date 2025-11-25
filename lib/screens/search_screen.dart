import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../widgets/book_card.dart';
import '../models/book.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final DatabaseService _database = DatabaseService();
  List<Book> _searchResults = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _database.initialize();
  }

  void _performSearch(String query) {
    setState(() {
      _isSearching = query.isNotEmpty;
      _searchResults = _database.searchBooks(query);
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _performSearch('');
  }

  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Поле поиска
          TextField(
            controller: _searchController,
            onChanged: _performSearch,
            decoration: InputDecoration(
              hintText: 'Поиск книг, авторов, жанров...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _isSearching
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: _clearSearch,
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.0),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Результаты поиска
          Expanded(
            child: _isSearching
                ? _buildSearchResults()
                : _buildRecentBooks(),
          ),
        ],
      ),
    );

  Widget _buildSearchResults() {
    if (_searchResults.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Книги не найдены',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            Text(
              'Попробуйте изменить запрос',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _searchResults.length,
      itemBuilder: (context, index) => BookCard(book: _searchResults[index]),
    );
  }

  Widget _buildRecentBooks() {
    final recentBooks = _database.books
        .where((book) => book.lastRead != null)
        .toList()
      ..sort((a, b) => b.lastRead!.compareTo(a.lastRead!));

    if (recentBooks.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Здесь появятся недавно\nпросмотренные книги',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Недавно просмотренные',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.builder(
            itemCount: recentBooks.length,
            itemBuilder: (context, index) => BookCard(book: recentBooks[index]),
          ),
        ),
      ],
    );
  }
}