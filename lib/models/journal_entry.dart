class JournalEntry {
  final String id;
  final String title;
  final String content;
  final String? imagePath;
  final DateTime datetime;

  JournalEntry({
    required this.id,
    required this.title,
    required this.content,
    this.imagePath,
    required this.datetime,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'imagePath': imagePath,
    'datetime': datetime.toIso8601String(),
  };

  factory JournalEntry.fromJson(Map<String, dynamic> json) => JournalEntry(
    id: json['id'],
    title: json['title'],
    content: json['content'],
    imagePath: json['imagePath'],
    datetime: DateTime.parse(json['datetime']),
  );
}
