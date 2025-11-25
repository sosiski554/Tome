import 'package:flutter/material.dart';
import '../services/achievement_service.dart';
import '../widgets/achievement_card.dart';
import '../models/achievement.dart';

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  final AchievementService _achievementService = AchievementService();
  List<String> categories = ['all', 'reading', 'progress', 'consistency', 'variety', 'speed', 'engagement'];
  String selectedCategory = 'all';
  List<Achievement> _achievements = [];

  @override
  void initState() {
    super.initState();
    _loadAchievements();
  }

  Future<void> _loadAchievements() async {
    await _achievementService.initialize();
    setState(() {
      _achievements = _achievementService.achievements;
    });
  }

  List<Achievement> _getFilteredAchievements() {
    if (selectedCategory == 'all') {
      return _achievements;
    }
    return _achievements.where((a) => a.category == selectedCategory).toList();
  }

  List<Achievement> _getUnlockedAchievements() => _getFilteredAchievements().where((a) => a.isUnlocked).toList();

  List<Achievement> _getLockedAchievements() => _getFilteredAchievements().where((a) => !a.isUnlocked).toList();

  String _getCategoryName(String category) {
    switch (category) {
      case 'all': return 'Все';
      case 'reading': return 'Чтение';
      case 'progress': return 'Прогресс';
      case 'consistency': return 'Регулярность';
      case 'variety': return 'Разнообразие';
      case 'speed': return 'Скорость';
      case 'engagement': return 'Активность';
      default: return category;
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredAchievements = _getFilteredAchievements();
    final unlocked = _getUnlockedAchievements();
    final locked = _getLockedAchievements();
    final total = filteredAchievements.length;
    final completed = unlocked.length;
    final double percentage = total > 0 ? (completed / total * 100) : 0;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Достижения'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.emoji_events), text: 'Полученные'),
              Tab(icon: Icon(Icons.lock), text: 'Неполученные'),
            ],
          ),
        ),
        body: Column(
          children: [
            // Фильтр по категориям
            _buildCategoryFilter(),
            // Прогресс
            _buildProgressCard(completed, total, percentage),
            const SizedBox(height: 8),
            Expanded(
              child: TabBarView(
                children: [
                  _buildAchievementsList(unlocked, true),
                  _buildAchievementsList(locked, false),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryFilter() => SizedBox(
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = selectedCategory == category;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: FilterChip(
              label: Text(_getCategoryName(category)),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  selectedCategory = category;
                });
              },
              backgroundColor: Colors.grey[200],
              selectedColor: Colors.blue[100],
              checkmarkColor: Colors.blue,
              labelStyle: TextStyle(
                color: isSelected ? Colors.blue : Colors.grey[700],
              ),
            ),
          );
        },
      ),
    );

  Widget _buildProgressCard(int completed, int total, double percentage) => Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildProgressItem(Icons.emoji_events, '$completed', 'Получено'),
                _buildProgressItem(Icons.flag, '$total', 'Всего'),
                _buildProgressItem(Icons.percent, '${percentage.round()}%', 'Прогресс'),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: percentage / 100,
              backgroundColor: Colors.grey[300],
              color: Colors.blue,
              minHeight: 8,
            ),
          ],
        ),
      ),
    );

  Widget _buildProgressItem(IconData icon, String value, String label) => Column(
      children: [
        Icon(icon, color: Colors.blue, size: 24),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );

  Widget _buildAchievementsList(List<Achievement> achievements, bool isUnlocked) {
    if (achievements.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isUnlocked ? Icons.emoji_events_outlined : Icons.lock_outline,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              isUnlocked 
                  ? 'Пока нет полученных достижений'
                  : 'Все достижения получены!',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              isUnlocked
                  ? 'Продолжайте читать, чтобы открыть достижения'
                  : 'Поздравляем! Вы получили все достижения в этой категории',
              style: const TextStyle(fontSize: 14, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: achievements.length,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.only(bottom: 12.0),
        child: AchievementCard(achievement: achievements[index]),
      ),
    );
  }
}