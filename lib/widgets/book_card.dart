import 'package:flutter/material.dart';
import '../models/book.dart';
import '../screens/book_detail_screen.dart';
import '../utils/helpers.dart';

class BookCard extends StatelessWidget {
  final Book book;
  final VoidCallback? onTap;

  const BookCard({super.key, required this.book, this.onTap});

  @override
  Widget build(BuildContext context) => Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: InkWell(
        onTap: onTap ?? () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => BookDetailScreen(book: book),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Обложка книги
              _buildBookCover(),
              const SizedBox(width: 16),
              // Информация о книге
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      book.author,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      book.genre,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Прогресс чтения
                    _buildProgressIndicator(),
                    const SizedBox(height: 8),
                    _buildBookStats(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

  Widget _buildBookCover() => Container(
      width: 60,
      height: 80,
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue[100]!),
      ),
      child: Icon(
        Icons.book,
        size: 30,
        color: Colors.blue[300],
      ),
    );

  Widget _buildProgressIndicator() => Column(
      children: [
        LinearProgressIndicator(
          value: book.progress,
          backgroundColor: Colors.grey[300],
          color: _getProgressColor(),
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              book.progressText,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: _getStatusColor(),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                book.status,
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ],
    );

  Widget _buildBookStats() => Row(
      children: [
        const Icon(Icons.star, size: 16, color: Colors.amber),
        const SizedBox(width: 4),
        Text(
          book.rating.toStringAsFixed(1),
          style: const TextStyle(fontSize: 12),
        ),
        const SizedBox(width: 16),
        const Icon(Icons.timer, size: 16, color: Colors.grey),
        const SizedBox(width: 4),
        Text(
          FormatHelper.formatTime(book.readingTime),
          style: const TextStyle(fontSize: 12),
        ),
        if (book.lastRead != null) ...[
          const Spacer(),
          Text(
            'Читал: ${FormatHelper.formatDate(book.lastRead!)}',
            style: const TextStyle(fontSize: 10, color: Colors.grey),
          ),
        ],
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
}