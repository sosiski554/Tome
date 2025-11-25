class Achievement {
  final String id;
  final String title;
  final String description;
  final String icon;
  final int target;
  final int current;
  final bool isUnlocked;
  final DateTime? unlockedAt;
  final String type;
  final String category;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.target,
    required this.current,
    this.isUnlocked = false,
    this.unlockedAt,
    required this.type,
    required this.category,
  });

  factory Achievement.fromJson(Map<String, dynamic> json) => Achievement(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      icon: json['icon'],
      target: json['target'],
      current: json['current'] ?? 0,
      isUnlocked: json['isUnlocked'] ?? false,
      unlockedAt: json['unlockedAt'] != null ? DateTime.parse(json['unlockedAt']) : null,
      type: json['type'],
      category: json['category'],
    );

  Map<String, dynamic> toJson() => {
      'id': id,
      'title': title,
      'description': description,
      'icon': icon,
      'target': target,
      'current': current,
      'isUnlocked': isUnlocked,
      'unlockedAt': unlockedAt?.toIso8601String(),
      'type': type,
      'category': category,
    };

  double get progress => target > 0 ? current / target : 0;

  String get progressText => '$current/$target';

  Achievement copyWith({
    int? current,
    bool? isUnlocked,
    DateTime? unlockedAt,
  }) => Achievement(
      id: id,
      title: title,
      description: description,
      icon: icon,
      target: target,
      current: current ?? this.current,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      type: type,
      category: category,
    );
}