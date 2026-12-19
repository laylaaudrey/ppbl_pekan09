class NotificationModel {
  final int id;
  final int? communityReportId;
  final String type;
  final String title;
  final String? body;
  final bool isRead;
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    this.communityReportId,
    required this.type,
    required this.title,
    this.body,
    required this.isRead,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final reportId = json['community_report_id'];
    return NotificationModel(
      id: id is num ? id.toInt() : int.tryParse('$id') ?? 0,
      communityReportId: reportId is num ? reportId.toInt() : int.tryParse('${reportId ?? ''}'),
      type: (json['type'] ?? '').toString(),
      title: (json['title'] ?? 'Informasi laporan').toString(),
      body: json['body']?.toString(),
      isRead: json['is_read'] == true || json['is_read'] == 1 || json['read_at'] != null,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}
