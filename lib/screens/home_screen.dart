import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../services/achievement_service.dart';
import '../services/statistics_service.dart';
import '../widgets/book_card.dart';
import '../models/book.dart';
import '../widgets/reading_stats_card.dart';
import '../widgets/reading_goal_widget.dart';
import 'library_screen.dart';
import 'search_screen.dart';
import 'statistics_screen.dart';
import 'achievements_screen.dart';
import 'notes_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseService _database = DatabaseService();
  final AchievementService _achievements = AchievementService();
  
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await _database.initialize();
    await _achievements.initialize();
    setState(() {});
  }

  final List<Widget> _screens = [
    const HomeContentScreen(),
    const LibraryScreen(),
    const SearchScreen(),
    const StatisticsScreen(),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(
        title: const Text('Книжная читалка'),
        actions: [
          IconButton(
            icon: const Icon(Icons.emoji_events),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AchievementsScreen()),
              ).then((_) {
                if (mounted) _loadData();
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.note),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const NotesScreen()),
              ).then((_) => _loadData());
            },
            tooltip: 'Заметки',
          ),
        ],
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Главная',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.library_books),
            label: 'Библиотека',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Поиск',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics),
            label: 'Статистика',
          ),
        ],
      ),
    );
}

class HomeContentScreen extends StatefulWidget {
  const HomeContentScreen({super.key});

  @override
  State<HomeContentScreen> createState() => _HomeContentScreenState();
}

class _HomeContentScreenState extends State<HomeContentScreen> {
  final DatabaseService _database = DatabaseService();
  final AchievementService _achievements = AchievementService();
  final StatisticsService _statistics = StatisticsService();
  
  List<Book> _readingBooks = [];
  List<Book> _recentBooks = [];
  Map<String, dynamic> _stats = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await _database.initialize();
    await _achievements.initialize();
    
    setState(() {
      _readingBooks = _database.getReadingBooks();
      _recentBooks = _database.books
        .where((book) => book.lastRead != null)
        .toList()
        ..sort((a, b) => b.lastRead!.compareTo(a.lastRead!));
      
      _stats = _statistics.getReadingStatistics();
    });
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
      onRefresh: _loadData,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Приветствие
            _buildWelcomeCard(),
            const SizedBox(height: 20),

            // Основная статистика
            _buildStatsGrid(),
            const SizedBox(height: 20),

            // Цели чтения
            _buildReadingGoals(),
            const SizedBox(height: 20),

            // Текущее чтение
            if (_readingBooks.isNotEmpty) ...[
              _buildSectionTitle('Сейчас читаю'),
              const SizedBox(height: 10),
              ..._readingBooks.take(3).map((book) => BookCard(book: book)),
              const SizedBox(height: 20),
            ],

            // Недавно читал
            if (_recentBooks.isNotEmpty) ...[
              _buildSectionTitle('Недавно читал'),
              const SizedBox(height: 10),
              ..._recentBooks.take(3).map((book) => BookCard(book: book)),
            ],
          ],
        ),
      ),
    );

  Widget _buildWelcomeCard() => Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 30,
              backgroundColor: Colors.blue,
              child: Icon(Icons.person, color: Colors.white, size: 30),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Добро пожаловать!',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Вы прочитали ${_stats['finished_books']} книг',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: ((_stats['completion_rate'] as double?) ?? 0.0).clamp(0.0, 1.0),
                    backgroundColor: Colors.grey[200],
                    color: Colors.blue,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

  Widget _buildStatsGrid() => GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      children: [
        ReadingStatsCard(
          title: 'Прочитано книг',
          value: _stats['finished_books'] ?? 0,
          unit: 'книг',
          icon: Icons.library_books,
          color: Colors.blue,
          target: 10,
        ),
        ReadingStatsCard(
          title: 'Страниц прочитано',
          value: _stats['total_pages'] ?? 0,
          unit: 'страниц',
          icon: Icons.menu_book,
          color: Colors.green,
          target: 1000,
        ),
        ReadingStatsCard(
          title: 'Время чтения',
          value: _stats['total_reading_time'] ?? 0,
          unit: 'минут',
          icon: Icons.timer,
          color: Colors.orange,
          target: 3000,
        ),
        ReadingStatsCard(
          title: 'Достижений',
          value: _achievements.unlockedAchievements,
          unit: 'шт',
          icon: Icons.emoji_events,
          color: Colors.purple,
          target: _achievements.totalAchievements,
        ),
      ],
    );

  Widget _buildReadingGoals() {
    final goals = _statistics.getReadingGoalsProgress();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Цели чтения'),
        const SizedBox(height: 10),
        ...goals.map((goal) => Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: ReadingGoalWidget(
            title: goal['title'],
            current: goal['current'],
            target: goal['target'],
            unit: goal['unit'],
            icon: goal['icon'],
          ),
        )),
      ],
    );
  }

  Widget _buildSectionTitle(String title) => Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    );
}