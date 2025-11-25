import 'package:flutter/material.dart';

class ProgressChart extends StatelessWidget {
  final Map<DateTime, int> activity;
  final String title;

  const ProgressChart({
    super.key,
    required this.activity,
    this.title = 'Активность чтения',
  });

  @override
  Widget build(BuildContext context) {
    final entries = activity.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    
    final maxActivity = activity.values.isNotEmpty 
        ? activity.values.reduce((a, b) => a > b ? a : b)
        : 1;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 120,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: entries.map((entry) {
                  final double height = maxActivity > 0 
                      ? (entry.value / maxActivity * 80)
                      : 0.0;
                  final isToday = _isToday(entry.key);
                  
                  return Expanded(
                    child: Column(
                      children: [
                        Text(
                          entry.value > 0 ? entry.value.toString() : '',
                          style: const TextStyle(fontSize: 10),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          height: height > 0 ? height : 2,
                          decoration: BoxDecoration(
                            color: entry.value > 0 
                                ? (isToday ? Colors.blue : Colors.blue[400])
                                : Colors.grey[300],
                            borderRadius: BorderRadius.circular(4),
                            boxShadow: entry.value > 0 ? [
                              BoxShadow(
                                color: Colors.blue.withAlpha((255 * 0.3).round()),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              )
                            ] : null,
                          ),
                          child: entry.value > 0 
                              ? Center(
                                  child: Text(
                                    entry.value.toString(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                )
                              : null,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${entry.key.day}',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                            color: isToday ? Colors.blue : Colors.grey,
                          ),
                        ),
                        Text(
                          _getMonthAbbreviation(entry.key.month),
                          style: const TextStyle(fontSize: 8, color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            _buildLegend(),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend() => const Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _LegendItem(
          color: Colors.blue,
          text: 'Дни с чтением',
        ),
        _LegendItem(
          color: Colors.grey,
          text: 'Без чтения',
        ),
      ],
    );

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  String _getMonthAbbreviation(int month) {
    const months = ['', 'Янв', 'Фев', 'Мар', 'Апр', 'Май', 'Июн', 'Июл', 'Авг', 'Сен', 'Окт', 'Ноя', 'Дек'];
    return months[month];
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String text;

  const _LegendItem({required this.color, required this.text});

  @override
  Widget build(BuildContext context) => Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
}