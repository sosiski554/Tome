class AppConstants {
  static const String appName = 'Tome';
  static const String appVersion = '1.0.0';
  
  // Цвета
  static const int primaryColor = 0xFF2196F3;
  static const int secondaryColor = 0xFFFF9800;
  static const int backgroundColor = 0xFFF5F5F5;
  static const int textColor = 0xFF333333;
  
  // Настройки по умолчанию
  static const double defaultFontSize = 16.0;
  static const double minFontSize = 12.0;
  static const double maxFontSize = 24.0;
  static const int readingGoalPages = 50;
  static const int readingGoalMinutes = 30;
  
  // Ключи для SharedPreferences
  static const String keyFontSize = 'font_size';
  static const String keyTheme = 'theme';
  static const String keyReadingGoals = 'reading_goals';
  
  // Тексты
  static const String welcomeMessage = 'Добро пожаловать в книжную читалку!';
  static const String noBooksMessage = 'В вашей библиотеке пока нет книг';
  static const String noNotesMessage = 'Заметок пока нет';
  static const String searchHint = 'Поиск книг...';
}

class ReadingThemes {
  static const Map<String, Map<String, int>> themes = {
    'light': {
      'background': 0xFFFFFFFF,
      'text': 0xFF000000,
      'primary': 0xFF2196F3,
    },
    'dark': {
      'background': 0xFF121212,
      'text': 0xFFFFFFFF,
      'primary': 0xFFBB86FC,
    },
    'sepia': {
      'background': 0xFFF7F0E0,
      'text': 0xFF5C4B37,
      'primary': 0xFF8B4513,
    },
  };
}