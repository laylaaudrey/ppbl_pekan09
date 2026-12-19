import 'package:flutter/material.dart';
import '../../widgets/brand_title.dart';
import '../../theme/app_theme.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/mitigation_model.dart';
import '../../utils/youtube_helper.dart';
import '../../widgets/article_body.dart';
import '../../widgets/isi_artikel_pengaturan.dart';
import '../../widgets/tombol_simpan_artikel.dart';

class MitigationDetailPage extends StatefulWidget {
  final MitigationModel mitigation;

  const MitigationDetailPage({super.key, required this.mitigation});

  @override
  State<MitigationDetailPage> createState() => _MitigationDetailPageState();
}

class _MitigationDetailPageState extends State<MitigationDetailPage> {
  YoutubePlayerController? _youtubeController;
  int _photoIndex = 0;

  @override
  void initState() {
    super.initState();
    _initializeVideoPlayer();
  }

  @override
  void dispose() {
    _youtubeController?.dispose();
    super.dispose();
  }

  void _initializeVideoPlayer() {
    if (widget.mitigation.isVideo && widget.mitigation.videoUrl != null) {
      final videoId = YoutubeHelper.extractVideoId(widget.mitigation.videoUrl!);
      if (videoId != null) {
        _youtubeController = YoutubePlayerController(
          initialVideoId: videoId,
          flags: const YoutubePlayerFlags(
            autoPlay: false,
            mute: false,
            enableCaption: true,
          ),
        );
      }
    }
  }

  Future<void> _openVideoInBrowser() async {
    if (widget.mitigation.videoUrl == null) return;
    
    final url = Uri.parse(widget.mitigation.videoUrl!);
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tidak dapat membuka video')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  int? get _readMinutes {
    final c = widget.mitigation.content;
    if (!widget.mitigation.isArticle || c == null || c.trim().isEmpty) return null;
    final words = c.trim().split(RegExp(r'\s+')).length;
    return (words / 180).ceil().clamp(1, 60);
  }

  Widget _buildPhotoGallery() {
    final photos = widget.mitigation.photoUrls.isNotEmpty
        ? widget.mitigation.photoUrls
        : (widget.mitigation.thumbnailUrl != null
            ? [widget.mitigation.thumbnailUrl!]
            : <String>[]);

    if (photos.isEmpty) return _placeholderHeader();

    return Column(
      children: [
        SizedBox(
          height: 230,
          width: double.infinity,
          child: PageView.builder(
            itemCount: photos.length,
            onPageChanged: (index) => setState(() => _photoIndex = index),
            itemBuilder: (context, index) => Image.network(
              photos[index],
              fit: BoxFit.cover,
              width: double.infinity,
              errorBuilder: (_, __, ___) => _placeholderHeader(),
            ),
          ),
        ),
        if (photos.length > 1)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                photos.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: _photoIndex == index ? 18 : 7,
                  height: 7,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: _photoIndex == index
                        ? AppColors.primary
                        : AppColors.borderStrong,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _placeholderHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32),
      color: AppColors.primarySoft,
      child: Center(
        child: Icon(
          widget.mitigation.isArticle ? Icons.menu_book_outlined : Icons.play_circle_outline,
          size: 56,
          color: AppColors.primary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const BrandTitle(),
        actions: [
          if (widget.mitigation.isArticle)
            TombolSimpanArtikel(artikel: widget.mitigation),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Video Player (for YouTube videos)
            if (widget.mitigation.isVideo && _youtubeController != null) ...[
              Container(
                height: 250,
                color: Colors.black,
                child: YoutubePlayer(
                  controller: _youtubeController!,
                  showVideoProgressIndicator: true,
                  progressIndicatorColor: AppColors.primary,
                  onReady: () {
                    setState(() {});
                  },
                ),
              ),
            ] else if (widget.mitigation.isArticle) ...[
              _buildPhotoGallery(),
            ] else if (widget.mitigation.thumbnailUrl != null) ...[
              AspectRatio(
                aspectRatio: 16 / 10,
                child: Image.network(
                  widget.mitigation.thumbnailUrl!,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => _placeholderHeader(),
                ),
              ),
            ] else ...[
              _placeholderHeader(),
            ],

            // Konten
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: widget.mitigation.isArticle
                              ? AppColors.primarySoft
                              : Colors.red.shade50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          widget.mitigation.isArticle ? 'Artikel' : 'Video',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: widget.mitigation.isArticle
                                ? AppColors.primary
                                : AppColors.danger,
                          ),
                        ),
                      ),
                      if (widget.mitigation.category != null) ...[
                        const SizedBox(width: 10),
                        Text(
                          widget.mitigation.category!,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),

                  Text(
                    widget.mitigation.title,
                    style: const TextStyle(
                      fontSize: 26,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined,
                          size: 15, color: AppColors.textMuted),
                      const SizedBox(width: 6),
                      Text(
                        widget.mitigation.formattedDate,
                        style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                      ),
                      if (_readMinutes != null) ...[
                        const SizedBox(width: 14),
                        const Icon(Icons.schedule, size: 15, color: AppColors.textMuted),
                        const SizedBox(width: 6),
                        Text(
                          '$_readMinutes menit baca',
                          style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                        ),
                      ],
                    ],
                  ),

                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Divider(height: 1),
                  ),

                  if (widget.mitigation.isArticle && widget.mitigation.content != null)
                    IsiArtikelPengaturan(text: widget.mitigation.content!)
                  else if (widget.mitigation.isVideo) ...[
                    if (widget.mitigation.description != null)
                      ArticleBody(text: widget.mitigation.description!),
                    if (widget.mitigation.videoUrl != null && _youtubeController == null) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: _openVideoInBrowser,
                          icon: const Icon(Icons.play_circle_outline),
                          label: const Text('Buka Video di Browser'),
                        ),
                      ),
                    ],
                    if (widget.mitigation.videoUrls.length > 1) ...[
                      const SizedBox(height: 18),
                      const Text(
                        'Video terkait',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      ...widget.mitigation.videoUrls.skip(1).toList().asMap().entries.map((entry) {
                        final url = Uri.tryParse(entry.value);
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.play_circle_outline, color: AppColors.primary),
                          title: Text('Video ${entry.key + 2}'),
                          subtitle: Text(entry.value, maxLines: 1, overflow: TextOverflow.ellipsis),
                          onTap: url == null ? null : () => launchUrl(url, mode: LaunchMode.externalApplication),
                        );
                      }),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
