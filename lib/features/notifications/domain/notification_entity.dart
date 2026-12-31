class NotificationEntity {
  const NotificationEntity({
    required this.id,
    required this.eventType,
    required this.title,
    required this.body,
    required this.isRead,
    this.linkUrl,
    this.createdAt,
  });

  final String id;
  final String eventType;
  final String title;
  final String body;
  final bool isRead;
  final String? linkUrl;
  final String? createdAt;

  factory NotificationEntity.fromJson(Map<String, dynamic> json) {
    return NotificationEntity(
      id: json['id']?.toString() ?? '',
      eventType: json['event_type']?.toString() ?? 'system',
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      isRead: json['is_read'] == true,
      linkUrl: json['link_url']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }
}
