import 'package:flutter/material.dart';
import '../models/book.dart';
import '../services/database_service.dart';
import 'reader_screen.dart';

class BookDetailScreen extends StatelessWidget {
  final Book book;

  const BookDetailScreen({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    final database = DatabaseService();
    
    return Scaffold(
      appBar: AppBar(
        title: Text(book.title),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Заголовок и основная информация
            _buildBookHeader(),
            const SizedBox(height: 24),
            
            // Прогресс чтения
            _buildProgressSection(),
            const SizedBox(height: 24),
            
            // Статистика книги
            _buildBookStats(),
            const SizedBox(height: 24),
            
            // Описание
            _buildDescriptionSection(),
            const SizedBox(height: 24),
            
            // Теги
            _buildTagsSection(),
            const SizedBox(height: 32),
            
            // Кнопки действий
            _buildActionButtons(context, database),
          ],
        ),
      ),
    );
  }

  Widget _buildBookHeader() => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Обложка
        Container(
          width: 120,
          height: 160,
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.blue[100]!),
          ),
          child: Icon(
            Icons.book,
            size: 50,
            color: Colors.blue[300],
          ),
        ),
        const SizedBox(width: 16),
        // Информация
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                book.title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                book.author,
                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getStatusColor().withAlpha((255 * 0.1).round()),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _getStatusColor()),
                ),
                child: Text(
                  book.status,
                  style: TextStyle(
                    color: _getStatusColor(),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );

  Widget _buildProgressSection() => Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Прогресс чтения',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: book.progress,
              backgroundColor: Colors.grey[300],
              color: _getProgressColor(),
              minHeight: 12,
              borderRadius: BorderRadius.circular(6),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  book.progressText,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${(book.progress * 100).toStringAsFixed(1)}%',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            if (book.isReading && book.remainingPages > 0) ...[
              const SizedBox(height: 8),
              Text(
                'Осталось прочитать: ${book.remainingPages} страниц',
                style: const TextStyle(color: Colors.grey),
              ),
              Text(
                'Примерное время: ${book.estimatedRemainingTime} минут',
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ],
        ),
      ),
    );

  Widget _buildBookStats() => Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Информация о книге',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Жанр', book.genre),
            _buildInfoRow('Страниц', book.totalPages.toString()),
            _buildInfoRow('Время чтения', '${book.readingTime} минут'),
            _buildInfoRow('Рейтинг', '${book.rating}/5.0'),
            _buildInfoRow('Добавлена', _formatDate(book.dateAdded)),
            if (book.lastRead != null)
              _buildInfoRow('Последнее чтение', _formatDate(book.lastRead!)),
          ],
        ),
      ),
    );

  Widget _buildInfoRow(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );

  Widget _buildDescriptionSection() => Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Описание',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              book.description,
              style: const TextStyle(
                fontSize: 16,
                height: 1.5,
              ),
              textAlign: TextAlign.justify,
            ),
          ],
        ),
      ),
    );

  Widget _buildTagsSection() {
    if (book.tags.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Теги',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: book.tags.map((tag) => Chip(
            label: Text(tag),
            backgroundColor: Colors.blue[50],
          )).toList(),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, DatabaseService database) => Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ReaderScreen(book: book),
                ),
              );
            },
            icon: const Icon(Icons.chrome_reader_mode),
            label: Text(
              book.currentPage > 0 ? 'ПРОДОЛЖИТЬ ЧТЕНИЕ' : 'НАЧАТЬ ЧТЕНИЕ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 12),
        if (!book.isFinished)
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: () {
              database.finishReading(book.id);
              
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Книга "${book.title}" отмечена как прочитанная')),
              );
              Navigator.pop(context);
            },
            style: IconButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.all(16),
            ),
            tooltip: 'Отметить как прочитанную',
          ),
      ],
    );

  Color _getProgressColor() {
    if (book.isFinished) return Colors.green;
    if (book.isReading) return Colors.blue;
    return Colors.grey;
  }

  Color _getStatusColor() {
    switch (book.status) {
      case 'Прочитано':
        return Colors.green;
      case 'Читаю':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(DateTime date) => '${date.day}.${date.month}.${date.year}';
}