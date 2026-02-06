
class NotificationModel {
  final String id;
  final String title;
  final String body;
  final String dateTime;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.dateTime,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: json['title'] ?? 'Notification',
      body: json['body'] ?? '',
      dateTime: json['dateTime'] ?? DateTime.now().toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'dateTime': dateTime,
    };
  }
}