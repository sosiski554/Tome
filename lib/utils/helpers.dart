import 'package:intl/intl.dart';

class FormatHelper {
  static String formatDate(DateTime date) => DateFormat('dd.MM.yyyy').format(date);
  
  static String formatDateTime(DateTime date) => DateFormat('dd.MM.yyyy HH:mm').format(date);
  
  static String formatTime(int minutes) {
    if (minutes < 60) {
      return '$minutes мин';
    } else {
      final hours = minutes ~/ 60;
      final remainingMinutes = minutes % 60;
      return '$hours ч $remainingMinutes мин';
    }
  }
  
  static String formatPages(int pages) => '$pages ${_getPagesWord(pages)}';
  
  static String _getPagesWord(int number) {
    if (number % 10 == 1 && number % 100 != 11) {
      return 'страница';
    } else if (number % 10 >= 2 && number % 10 <= 4 && (number % 100 < 10 || number % 100 >= 20)) {
      return 'страницы';
    } else {
      return 'страниц';
    }
  }
  
  static String formatBooks(int books) => '$books ${_getBooksWord(books)}';
  
  static String _getBooksWord(int number) {
    if (number % 10 == 1 && number % 100 != 11) {
      return 'книга';
    } else if (number % 10 >= 2 && number % 10 <= 4 && (number % 100 < 10 || number % 100 >= 20)) {
      return 'книги';
    } else {
      return 'книг';
    }
  }
}

class ValidationHelper {
  static bool isValidEmail(String email) {
    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    return emailRegex.hasMatch(email);
  }
  
  static bool isValidPageNumber(String input, int maxPages) {
    try {
      final page = int.parse(input);
      return page >= 0 && page <= maxPages;
    } catch (e) {
      return false;
    }
  }
}