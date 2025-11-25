import 'package:flutter/material.dart';

class GenreStatsWidget extends StatelessWidget {
  final Map<String, int> genreStats;

  const GenreStatsWidget({super.key, required this.genreStats});

  @override
  Widget build(BuildContext context) {
    final totalBooks = genreStats.values.fold(0, (sum, count) => sum + count);
    final sortedGenres = genreStats.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Статистика по жанрам',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (sortedGenres.isEmpty)
              const Center(
                child: Text(
                  'Нет данных по жанрам',
                  style: TextStyle(color: Colors.grey),
                ),
              )
            else
              Column(
                children: sortedGenres.map((entry) {
                  final percentage = totalBooks > 0 
                      ? (entry.value / totalBooks * 100)
                      : 0;
                  
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Text(
                            entry.key,
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: LinearProgressIndicator(
                            value: percentage / 100,
                            backgroundColor: Colors.grey[200],
                            color: _getGenreColor(entry.key),
                            minHeight: 8,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 1,
                          child: Text(
                            '${entry.value} (${percentage.toStringAsFixed(1)}%)',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Color _getGenreColor(String genre) {
    final colors = {
      'Классика': Colors.blue,
      'Фэнтези': Colors.purple,
      'Антиутопия': Colors.red,
      'Роман': Colors.pink,
      'Детектив': Colors.orange,
      'Научная фантастика': Colors.green,
      'Исторический': Colors.brown,
      'Биография': Colors.teal,
      'Поэзия': Colors.indigo,
      'Драма': Colors.deepOrange,
    };
    
    return colors[genre] ?? Colors.grey;
  }
}