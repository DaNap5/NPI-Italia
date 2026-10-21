// Domain model of events
enum EventCategory {
  technology,
  sports,
  music,
  culture,
  education,
  socialevents,
  other;

  // TODO: UPDATE LATER TO ALLOW ENGLISH AND SPANISH
  String get label {
    return this.name;
  }

  String get emoji {
    switch (this) {
      case EventCategory.technology:
        return '💻';
      case EventCategory.sports:
        return '⚽';
      case EventCategory.music:
        return '🎵';
      case EventCategory.culture:
        return '🎨';
      case EventCategory.education:
        return '📚';
      case EventCategory.socialevents:
        return '🤝';
      case EventCategory.other:
        return '📌';
    }
  }
}

class Event {
  const Event({
    required this.id,
    required this.title,
    required this.emoji,
    required this.category,
    required this.description,
    required this.location,
    required this.date,
    this.url,
  });

  final String id;
  final String title;
  final String emoji;
  final EventCategory category;
  final String description;
  final String location;
  final DateTime date;
  final Uri? url;
}