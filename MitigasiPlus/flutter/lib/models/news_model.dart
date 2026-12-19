import '../services/api_service.dart';

class NewsModel {
  final int id;
  final String title;
  final String content;
  final String location;
  final String? photoPath;
  final NewsAuthor author;
  final DateTime createdAt;
  final String category;
  final int? severity;
  final int? victims;
  final bool fromCommunityReport;
  final String status;

  const NewsModel({
    required this.id,
    required this.title,
    required this.content,
    required this.location,
    this.photoPath,
    required this.author,
    required this.createdAt,
    required this.category,
    this.severity,
    this.victims,
    required this.fromCommunityReport,
    required this.status,
  });

  static int? _number(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  static String? publicPhotoUrl(dynamic raw) {
    if (raw == null || raw.toString().trim().isEmpty) return null;
    var path = raw.toString().trim();
    final uri = Uri.tryParse(path);
    // Foto Laravel lama bisa memiliki host/IP berbeda; gunakan server yang sedang dipilih.
    if (uri != null && uri.hasScheme) {
      if (!uri.path.contains('/storage/')) return path;
      path = uri.path;
    }
    path = path.replaceFirst(RegExp(r'^/?public/'), '');
    if (!path.startsWith('/storage/')) {
      path = '/storage/${path.replaceFirst(RegExp(r'^/?storage/'), '').replaceFirst(RegExp(r'^/'), '')}';
    }
    return '${ApiService.baseUrl}$path';
  }

  factory NewsModel.fromJson(Map<String, dynamic> json) {
    final authorRaw = json['author'];
    final authorData = authorRaw is Map<String, dynamic> ? authorRaw : <String, dynamic>{};
    return NewsModel(
      id: _number(json['id']) ?? 0,
      title: (json['title'] ?? '').toString(),
      content: (json['content'] ?? '').toString(),
      location: (json['location'] ?? 'Tidak disebutkan').toString(),
      photoPath: publicPhotoUrl(json['photo_url'] ?? json['photo_path']),
      author: NewsAuthor.fromJson(authorData, name: json['author_name']?.toString(), role: json['author_role']?.toString()),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      category: (json['jenis_bencana'] ?? json['category'] ?? 'Belum dikategorikan').toString(),
      severity: _number(json['tingkat_keparahan'] ?? json['severity']),
      victims: _number(json['jumlah_korban'] ?? json['victims']),
      fromCommunityReport: json['origin'] == 'laporan_masyarakat' || json['source_report_id'] != null,
      // /api/berita pada backend lama hanya mengirim published, kadang tanpa field status.
      status: (json['status'] ?? 'published').toString().toLowerCase(),
    );
  }

  String get severityLabel {
    switch (severity) {
      case 1: return 'Ringan';
      case 2: return 'Sedang';
      case 3: return 'Berat';
      case 4: return 'Sangat Berat';
      default: return 'Belum dinilai';
    }
  }

  String get formattedDate {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return '${createdAt.day.toString().padLeft(2, '0')} ${months[createdAt.month - 1]} ${createdAt.year}';
  }
}

class NewsAuthor {
  final int id;
  final String name;
  final String role;

  const NewsAuthor({required this.id, required this.name, required this.role});

  factory NewsAuthor.fromJson(Map<String, dynamic> json, {String? name, String? role}) {
    final id = json['id'];
    return NewsAuthor(
      id: id is num ? id.toInt() : int.tryParse(id?.toString() ?? '') ?? 0,
      name: name ?? (json['name'] ?? 'Tidak diketahui').toString(),
      role: role ?? (json['role'] ?? 'Tidak diketahui').toString(),
    );
  }
}
