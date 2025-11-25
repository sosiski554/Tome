import 'package:flutter/material.dart';
import '../models/achievement.dart';

class AchievementCard extends StatelessWidget {
  final Achievement achievement;
  final VoidCallback? onTap;

  const AchievementCard({super.key, required this.achievement, this.onTap});

  @override
  Widget build(BuildContext context) => Card(
      elevation: achievement.isUnlocked ? 4 : 1,
      color: achievement.isUnlocked ? _getUnlockedColor() : Colors.grey[100],
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // Иконка достижения
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: achievement.isUnlocked ? _getIconColor() : Colors.grey[300],
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: achievement.isUnlocked ? [
                    BoxShadow(
                      color: _getIconColor().withAlpha((255 * 0.1).round()),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    )
                  ] : null,
                ),
                child: Center(
                  child: Text(
                    achievement.icon,
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Информация о достижении
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            achievement.title,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: achievement.isUnlocked ? Colors.black : Colors.grey[700],
                            ),
                          ),
                        ),
                        if (achievement.isUnlocked)
                          Icon(Icons.verified, color: Colors.green[700]),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      achievement.description,
                      style: TextStyle(
                        color: achievement.isUnlocked ? Colors.black87 : Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Прогресс
                    LinearProgressIndicator(
                      value: achievement.progress,
                      backgroundColor: Colors.grey[300],
                      color: achievement.isUnlocked ? Colors.green : Colors.blue,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          achievement.progressText,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (achievement.isUnlocked && achievement.unlockedAt != null)
                          Text(
                            'Получено: ${_formatDate(achievement.unlockedAt!)}',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.green[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

  Color _getUnlockedColor() => Colors.green[50]!;

  Color _getIconColor() {
    switch (achievement.category) {
      case 'reading':
        return Colors.blue;
      case 'progress':
        return Colors.purple;
      case 'consistency':
        return Colors.orange;
      case 'variety':
        return Colors.green;
      case 'speed':
        return Colors.red;
      case 'engagement':
        return Colors.amber;
      default:
        return Colors.blue;
    }
  }

  String _formatDate(DateTime date) => '${date.day}.${date.month}.${date.year}';
}