import 'database_service.dart';

class StatisticsService {
  final DatabaseService _database = DatabaseService();

  Map<String, dynamic> getReadingStatistics() {
    final books = _database.books;
    final sessions = _database.sessions;

    final totalBooks = books.length;
    final finishedBooks = books.where((b) => b.isFinished).length;
    final readingBooks = books.where((b) => b.isReading).length;
    final totalPages = books.fold(0, (sum, book) => sum + book.currentPage);
    final totalReadingTime = books.fold(0, (sum, book) => sum + (book.isFinished ? book.readingTime : 0));

    // Статистика по жанрам
    final genreStats = <String, int>{};
    for (final book in books.where((b) => b.isFinished)) {
      genreStats[book.genre] = (genreStats[book.genre] ?? 0) + 1;
    }

    // Ежедневная активность
    final dailyActivity = <DateTime, int>{};
    final now = DateTime.now();
    for (int i = 29; i >= 0; i--) {
      final date = DateTime(now.year, now.month, now.day - i);
      dailyActivity[date] = 0;
    }

    for (final session in sessions) {
      final date = DateTime(session.startTime.year, session.startTime.month, session.startTime.day);
      if (dailyActivity.containsKey(date)) {
        dailyActivity[date] = dailyActivity[date]! + session.pagesRead;
      }
    }

    // Средние показатели
    final averageReadingTime = finishedBooks > 0 ? totalReadingTime / finishedBooks : 0;
    final averagePagesPerBook = finishedBooks > 0 ? totalPages / finishedBooks : 0;

    return {
      'total_books': totalBooks,
      'finished_books': finishedBooks,
      'reading_books': readingBooks,
      'total_pages': totalPages,
      'total_reading_time': totalReadingTime,
      'genre_stats': genreStats,
      'daily_activity': dailyActivity,
      'average_reading_time': averageReadingTime.round(),
      'average_pages_per_book': averagePagesPerBook.round(),
      'completion_rate': totalBooks > 0 ? finishedBooks / totalBooks : 0,
    };
  }

  Map<String, dynamic> getMonthlyStatistics() {
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    
    final monthlySessions = _database.sessions.where(
      (session) => session.startTime.isAfter(firstDayOfMonth)
    ).toList();

    final monthlyPages = monthlySessions.fold(0, (sum, session) => sum + session.pagesRead);
    final monthlyTime = monthlySessions.fold(0, (sum, session) => sum + session.minutesRead);
    final booksFinishedThisMonth = _database.books.where(
      (book) => book.isFinished && book.lastRead != null && book.lastRead!.isAfter(firstDayOfMonth)
    ).length;

    return {
      'monthly_pages': monthlyPages,
      'monthly_time': monthlyTime,
      'books_finished_this_month': booksFinishedThisMonth,
      'average_daily_pages': monthlyPages / now.day,
      'average_daily_time': monthlyTime / now.day,
    };
  }

  List<Map<String, dynamic>> getReadingGoalsProgress() => [
      {
        'title': 'Книги в месяц',
        'current': 3,
        'target': 5,
        'unit': 'книг',
        'icon': '📚',
      },
      {
        'title': 'Страницы в день',
        'current': 25,
        'target': 50,
        'unit': 'страниц',
        'icon': '📖',
      },
      {
        'title': 'Минуты чтения',
        'current': 120,
        'target': 300,
        'unit': 'минут',
        'icon': '⏱️',
      },
    ];
}