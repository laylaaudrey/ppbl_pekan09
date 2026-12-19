/// Data laporan milik pengguna, sesuai respons GET /api/reports Laravel.
/// Status asli di server tetap: pending / approved / rejected.
class CommunityReportModel {
  final int id;
  final String title;
  final String content;
  final String location;
  final String category;
  final int victims;
  final int? severity;
  final String status;
  final String? adminNote;
  final String? photoPath;
  final int revisionCount;
  final DateTime? createdAt;

  const CommunityReportModel({
    required this.id,
    required this.title,
    required this.content,
    required this.location,
    required this.category,
    required this.victims,
    this.severity,
    required this.status,
    this.adminNote,
    this.photoPath,
    required this.revisionCount,
    this.createdAt,
  });

  static int? _intOrNull(Object? value) =>
      value is num ? value.toInt() : int.tryParse(value?.toString() ?? '');

  factory CommunityReportModel.fromJson(Map<String, dynamic> json) {
    final rawSeverity = _intOrNull(json['tingkat_keparahan']);
    return CommunityReportModel(
      id: _intOrNull(json['id']) ?? 0,
      title: (json['title'] ?? '').toString(),
      content: (json['content'] ?? '').toString(),
      location: (json['location'] ?? '').toString(),
      category: (json['jenis_bencana'] ?? 'Belum diketahui').toString(),
      victims: _intOrNull(json['jumlah_korban']) ?? 0,
      severity: rawSeverity != null && rawSeverity >= 1 && rawSeverity <= 4
          ? rawSeverity : null,
      status: (json['status'] ?? 'pending').toString().toLowerCase(),
      adminNote: (json['admin_note'] ?? json['rejection_reason'])?.toString(),
      photoPath: json['photo_path']?.toString(),
      revisionCount: _intOrNull(json['revision_count']) ?? 0,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
    );
  }

  bool get canRevise => status == 'rejected';

  String get statusLabel {
    switch (status) {
      case 'approved': return 'Disetujui';
      case 'rejected': return 'Ditolak';
      case 'pending': return 'Menunggu Verifikasi';
      default: return status;
    }
  }
}
