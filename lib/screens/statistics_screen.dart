import 'package:flutter/material.dart';
import '../services/statistics_service.dart';
import '../services/database_service.dart';
import '../widgets/progress_chart.dart';
import '../widgets/reading_stats_card.dart';
import '../widgets/genre_stats_widget.dart';
import '../widgets/reading_goal_widget.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  final StatisticsService _statistics = StatisticsService();
  final DatabaseService _database = DatabaseService();
  
  late Map<String, dynamic> _readingStats;
  late Map<String, dynamic> _monthlyStats;
  late Map<DateTime, int> _readingActivity;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    await _database.initialize();
    setState(() {
      _readingStats = _statistics.getReadingStatistics();
      _monthlyStats = _statistics.getMonthlyStatistics();
      _readingActivity = _database.getReadingActivity();
    });
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
      onRefresh: _loadStatistics,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Статистика чтения',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // Основная статистика
            _buildMainStats(),
            const SizedBox(height: 20),

            // Активность чтения
            ProgressChart(activity: _readingActivity),
            const SizedBox(height: 20),

            // Статистика за месяц
            _buildMonthlyStats(),
            const SizedBox(height: 20),

            // Статистика по жанрам
            GenreStatsWidget(genreStats: _readingStats['genre_stats']),
            const SizedBox(height: 20),

            // Цели
            _buildGoalsSection(),
          ],
        ),
      ),
    );

  Widget _buildMainStats() => GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      children: [
        ReadingStatsCard(
          title: 'Всего книг',
          value: _readingStats['total_books'] ?? 0,
          unit: 'книг',
          icon: Icons.library_books,
          color: Colors.blue,
        ),
        ReadingStatsCard(
          title: 'Прочитано',
          value: _readingStats['finished_books'] ?? 0,
          unit: 'книг',
          icon: Icons.check_circle,
          color: Colors.green,
        ),
        ReadingStatsCard(
          title: 'Страниц прочитано',
          value: _readingStats['total_pages'] ?? 0,
          unit: 'страниц',
          icon: Icons.menu_book,
          color: Colors.orange,
        ),
        ReadingStatsCard(
          title: 'Время чтения',
          value: _readingStats['total_reading_time'] ?? 0,
          unit: 'минут',
          icon: Icons.timer,
          color: Colors.purple,
        ),
      ],
    );

  Widget _buildMonthlyStats() => Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Статистика за месяц',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMonthlyStatItem(
                  '📚',
                  '${_monthlyStats['books_finished_this_month'] ?? 0}',
                  'Книг прочитано',
                ),
                _buildMonthlyStatItem(
                  '📖',
                  '${_monthlyStats['monthly_pages'] ?? 0}',
                  'Страниц прочитано',
                ),
                _buildMonthlyStatItem(
                  '⏱️',
                  '${_monthlyStats['monthly_time'] ?? 0}',
                  'Минут чтения',
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMonthlyStatItem(
                  '📊',
                  '${_monthlyStats['average_daily_pages']?.round() ?? 0}',
                  'Страниц в день',
                ),
                _buildMonthlyStatItem(
                  '⚡',
                  '${_monthlyStats['average_daily_time']?.round() ?? 0}',
                  'Минут в день',
                ),
              ],
            ),
          ],
        ),
      ),
    );

  Widget _buildMonthlyStatItem(String icon, String value, String label) => Column(
      children: [
        Text(icon, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
          textAlign: TextAlign.center,
        ),
      ],
    );

  Widget _buildGoalsSection() {
    final goals = _statistics.getReadingGoalsProgress();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Мои цели',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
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
}