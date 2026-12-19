import '../services/api_service.dart';

class MitigationModel {
  final int id;
  final String type;
  final String title;
  final String? category;
  final String? thumbnailUrl;
  final DateTime createdAt;
  final String? content;
  final String? videoUrl;
  final String? description;
  final List<String> photoUrls;
  final List<String> videoUrls;

  const MitigationModel({
    required this.id,
    required this.type,
    required this.title,
    this.category,
    this.thumbnailUrl,
    required this.createdAt,
    this.content,
    this.videoUrl,
    this.description,
    this.photoUrls = const [],
    this.videoUrls = const [],
  });

  factory MitigationModel.fromJson(Map<String, dynamic> json) {
    final rawPhotos = json['photos'];
    final photos = <String>[];
    if (rawPhotos is List) {
      for (final item in rawPhotos) {
        if (item is Map) {
          final rawUrl = (item['url'] ?? item['path'] ?? '').toString();
          final resolved = ApiService.resolveImageUrl(rawUrl);
          if (resolved != null && !photos.contains(resolved)) photos.add(resolved);
        }
      }
    }

    final rawVideos = json['videos'];
    final videos = <String>[];
    if (rawVideos is List) {
      for (final item in rawVideos) {
        if (item is Map) {
          final url = (item['youtube_url'] ?? item['url'] ?? '').toString().trim();
          if (url.isNotEmpty && !videos.contains(url)) videos.add(url);
        }
      }
    }

    final rawThumbnail = json['thumbnail_url']?.toString();
    final thumbnail = rawThumbnail == null
        ? null
        : (rawThumbnail.startsWith('http')
            ? rawThumbnail
            : ApiService.resolveImageUrl(rawThumbnail));

    final rawVideoUrl = json['video_url']?.toString();
    final primaryVideo = (rawVideoUrl != null && rawVideoUrl.isNotEmpty)
        ? rawVideoUrl
        : (videos.isNotEmpty ? videos.first : null);

    return MitigationModel(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}') ?? 0,
      type: (json['type'] ?? 'article').toString(),
      title: (json['title'] ?? '').toString(),
      category: json['category']?.toString() ??
          (json['mitigation_category'] is Map
              ? json['mitigation_category']['name']?.toString()
              : null),
      thumbnailUrl: thumbnail,
      createdAt: DateTime.tryParse((json['created_at'] ?? '').toString()) ?? DateTime.now(),
      content: json['content']?.toString(),
      videoUrl: primaryVideo,
      description: json['description']?.toString(),
      photoUrls: photos,
      videoUrls: videos,
    );
  }

  bool get isArticle => type == 'article';
  bool get isVideo => type == 'video';

  String get formattedDate {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return '${createdAt.day.toString().padLeft(2, '0')} ${months[createdAt.month - 1]} ${createdAt.year}';
  }
}
