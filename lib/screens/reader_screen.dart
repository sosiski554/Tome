import 'package:flutter/material.dart';
import '../models/book.dart';
import '../services/database_service.dart';
import 'add_note_screen.dart';

class ReaderScreen extends StatefulWidget {
  final Book book;

  const ReaderScreen({super.key, required this.book});

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  final DatabaseService _database = DatabaseService();
  final PageController _pageController = PageController();
  int _currentPage = 0;
  double _fontSize = 18.0;
  Color _backgroundColor = Colors.white;
  Color _textColor = Colors.black87;
  bool _showControls = false;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.book.currentPage;
    _pageController.addListener(_onPageChanged);
  }

  void _onPageChanged() {
    final newPage = _pageController.page?.round() ?? 0;
    if (newPage != _currentPage) {
      setState(() {
        _currentPage = newPage;
      });
      _database.updateReadingProgress(widget.book.id, newPage);
    }
  }

  void _changeFontSize(double delta) {
    setState(() {
      _fontSize = (_fontSize + delta).clamp(14.0, 24.0);
    });
  }

  void _changeTheme(String theme) {
    setState(() {
      switch (theme) {
        case 'light':
          _backgroundColor = Colors.white;
          _textColor = Colors.black87;
          break;
        case 'dark':
          _backgroundColor = Colors.grey[850]!;
          _textColor = Colors.white;
          break;
        case 'sepia':
          _backgroundColor = const Color(0xFFF7F0E0);
          _textColor = const Color(0xFF5C4B37);
          break;
      }
    });
  }

  void _showSettings() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Настройки чтения',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            // Размер шрифта
            _buildFontSizeControls(),
            const SizedBox(height: 20),
            // Тема
            _buildThemeSelector(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildFontSizeControls() => Column(
      children: [
        const Text('Размер шрифта:'),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.text_decrease),
              onPressed: () => _changeFontSize(-1),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${_fontSize.toInt()}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.text_increase),
              onPressed: () => _changeFontSize(1),
            ),
          ],
        ),
      ],
    );

  Widget _buildThemeSelector() => Column(
      children: [
        const Text('Тема:'),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildThemeButton('Светлая', Icons.light_mode, 'light'),
            _buildThemeButton('Темная', Icons.dark_mode, 'dark'),
            _buildThemeButton('Сепия', Icons.invert_colors, 'sepia'),
          ],
        ),
      ],
    );

  Widget _buildThemeButton(String text, IconData icon, String theme) {
    final isActive = _getThemeName() == theme;
    return Column(
      children: [
        IconButton(
          icon: Icon(icon),
          color: isActive ? Colors.blue : Colors.grey,
          onPressed: () => _changeTheme(theme),
        ),
        Text(
          text,
          style: TextStyle(
            color: isActive ? Colors.blue : Colors.grey,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  void _showAddNoteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Добавить заметку'),
        content: const Text('Хотите добавить заметку к этой странице?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _addNote();
            },
            child: const Text('Добавить'),
          ),
        ],
      ),
    );
  }

  void _addNote() {

    if (!mounted) return;
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddNoteScreen(
          book: widget.book,
          pageNumber: _currentPage,
          onSave: (note) async {
            await _database.addNote(note);
            if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Заметка добавлена')),
            );
            }
          },
        ),
      ),
    );
  }

  String _getThemeName() {
    if (_backgroundColor == Colors.white) return 'light';
    if (_backgroundColor == Colors.grey[850]) return 'dark';
    return 'sepia';
  }

  @override
  void dispose() {
    _pageController.removeListener(_onPageChanged);
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      backgroundColor: _backgroundColor,
      body: SafeArea(
        child: GestureDetector(
          onTap: () {
            setState(() {
              _showControls = !_showControls;
            });
          },
          child: Stack(
            children: [
              // Контент книги
              Column(
                children: [
                  // Прогресс-бар
                  AnimatedOpacity(
                    opacity: _showControls ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 300),
                    child: LinearProgressIndicator(
                      value: widget.book.totalPages > 0 
                          ? _currentPage / widget.book.totalPages 
                          : 0,
                      backgroundColor: Colors.grey[300],
                      color: Colors.blue,
                    ),
                  ),
                  // Информация о странице
                  AnimatedOpacity(
                    opacity: _showControls ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 300),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Страница $_currentPage из ${widget.book.totalPages}',
                            style: TextStyle(
                              color: _textColor.withAlpha((255 * 0.7).round()),
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            '${((_currentPage / widget.book.totalPages) * 100).toStringAsFixed(1)}%',
                            style: TextStyle(
                              color: _textColor.withAlpha((255 * 0.7).round()),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Читалка
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: widget.book.totalPages,
                      onPageChanged: (page) => setState(() => _currentPage = page),
                      itemBuilder: (context, index) => Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: SingleChildScrollView(
                            child: Text(
                              _generatePageContent(index),
                              style: TextStyle(
                                fontSize: _fontSize,
                                color: _textColor,
                                height: 1.8,
                              ),
                              textAlign: TextAlign.justify,
                            ),
                          ),
                        ),
                    ),
                  ),
                ],
              ),
              // Плавающие кнопки управления
              if (_showControls) ...[
                Positioned(
                  top: 16,
                  left: 16,
                  child: FloatingActionButton(
                    onPressed: () => Navigator.pop(context),
                    mini: true,
                    child: const Icon(Icons.arrow_back),
                  ),
                ),
                Positioned(
                  top: 16,
                  right: 16,
                  child: FloatingActionButton(
                    onPressed: _showSettings,
                    mini: true,
                    child: const Icon(Icons.settings),
                  ),
                ),
                Positioned(
                  bottom: 16,
                  right: 16,
                  child: Column(
                    children: [
                      FloatingActionButton(
                        onPressed: _showAddNoteDialog,
                        mini: true,
                        child: const Icon(Icons.note_add),
                      ),
                      const SizedBox(height: 8),
                      FloatingActionButton(
                        onPressed: () {
                          if (_currentPage < widget.book.totalPages - 1) {
                            _pageController.nextPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          }
                        },
                        child: const Icon(Icons.arrow_forward),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

  String _generatePageContent(int pageIndex) {
    // Генерация демо-контента для страницы
    const lorem = 'Lorem ipsum dolor sit amet, consectetur adipiscing elit. '
        'Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. '
        'Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris. '
        'Duis aute irure dolor in reprehenderit in voluptate velit esse cillum. ';
    
    final chapter = (pageIndex ~/ 50) + 1;
    final content = 'Глава $chapter\n\nСтраница ${pageIndex + 1}\n\n${lorem * 15}';
    return content;
  }
}