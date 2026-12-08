class Activity {
  final int id;
  final String name;
  final String description;
  final String startAt;
  final String location;
  final String responsiblePerson;
  final bool isPublished;

  Activity({
    required this.id,
    required this.name,
    required this.description,
    required this.startAt,
    required this.location,
    required this.responsiblePerson,
    required this.isPublished,
  });

  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      id: json['id'],
      name: json['name'],
      description: json['description'] ?? '',
      startAt: json['start_at'],
      location: json['location'] ?? '',
      responsiblePerson: json['responsible_person'] ?? '',
      isPublished: json['is_published'] ?? true,
    );
  }
}