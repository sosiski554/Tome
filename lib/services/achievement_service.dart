import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import '../models/achievement.dart';
import 'database_service.dart';

class AchievementService {
  static final AchievementService _instance = AchievementService._internal();
  factory AchievementService() => _instance;
  AchievementService._internal();

  List<Achievement> _achievements = [];

  List<Achievement> get achievements => List.unmodifiable(_achievements);

  Future<void> initialize() async {
    await _loadAchievements();
    await _updateAchievementsProgress();
  }

  Future<void> _loadAchievements() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/data/achievements.json');
      final List<dynamic> jsonList = json.decode(jsonString);
      _achievements = jsonList.map((json) => Achievement.fromJson(json)).toList();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error loading achievements: $e');
      }
      _achievements = _createSampleAchievements();
    }
  }

  List<Achievement> _createSampleAchievements() => [
      Achievement(
        id: 'first_book',
        title: 'Начинающий читатель',
        description: 'Прочитайте свою первую книгу',
        icon: '📖',
        target: 1,
        current: 0,
        type: 'books_finished',
        category: 'reading',
      ),
      Achievement(
        id: 'bookworm',
        title: 'Книжный червь',
        description: 'Прочитайте 10 книг',
        icon: '📚',
        target: 10,
        current: 0,
        type: 'books_finished',
        category: 'reading',
      ),
    ];

  Future<void> _updateAchievementsProgress() async {
    final stats = _getCurrentStats();
    
    for (int i = 0; i < _achievements.length; i++) {
      final achievement = _achievements[i];
      final current = stats[achievement.type] ?? 0;
      
      _achievements[i] = achievement.copyWith(
        current: current,
        isUnlocked: current >= achievement.target,
        unlockedAt: current >= achievement.target ? DateTime.now() : null,
      );
    }
  }

  Map<String, int> _getCurrentStats() {
    final db = DatabaseService();
    return {
      'books_finished': db.finishedBooksCount,
      'pages_read': db.totalPagesRead,
      'reading_days': _getUniqueReadingDays(),
      'different_genres': db.getReadingStatsByGenre().length,
    };
  }

  int _getUniqueReadingDays() {
    final db = DatabaseService();
    final readingDays = <DateTime>{};
    
    for (final book in db.books) {
      if (book.lastRead != null) {
        final date = DateTime(book.lastRead!.year, book.lastRead!.month, book.lastRead!.day);
        readingDays.add(date);
      }
    }
    
    return readingDays.length;
  }

  List<Achievement> getUnlockedAchievements() => _achievements.where((a) => a.isUnlocked).toList();

  List<Achievement> getLockedAchievements() => _achievements.where((a) => !a.isUnlocked).toList();

  List<Achievement> getAchievementsByCategory(String category) => _achievements.where((a) => a.category == category).toList();

  int get totalAchievements => _achievements.length;
  int get unlockedAchievements => _achievements.where((a) => a.isUnlocked).length;

  double get completionPercentage => totalAchievements > 0 ? unlockedAchievements / totalAchievements : 0;
}