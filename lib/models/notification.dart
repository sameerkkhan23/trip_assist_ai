class Notification {
  final String id;
  final String itineraryId;
  final String title;
  final String message;
  final String travelerName; // Assuming a single traveler for now
  final String type; // e.g., 'flight', 'hotel', 'cab'
  final DateTime scheduledAt;
  final String status; // e.g., 'scheduled', 'sent', 'failed'

  Notification({
    required this.id,
    required this.itineraryId,
    required this.title,
    required this.message,
    required this.travelerName,
    required this.type,
    required this.scheduledAt,
    required this.status,
  });

  factory Notification.fromJson(Map<String, dynamic> json) {
    return Notification(
      id: json['_id'] as String,
      itineraryId: json['itineraryId'] as String,
      title: json['title'] as String,
      message: json['message'] as String,
      travelerName: json['travelerName'] as String,
      type: json['type'] as String,
      scheduledAt: DateTime.parse(json['scheduledAt'] as String),
      status: json['status'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'itineraryId': itineraryId,
    'title': title,
    'message': message,
    'travelerName': travelerName,
    'type': type,
    'scheduledAt': scheduledAt.toIso8601String(),
    'status': status,
  };
}
