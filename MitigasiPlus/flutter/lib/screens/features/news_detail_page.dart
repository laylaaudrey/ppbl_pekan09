import 'package:flutter/material.dart';
import '../../widgets/brand_title.dart';
import '../../theme/app_theme.dart';
import '../../models/news_model.dart';
import '../../widgets/article_body.dart';

class NewsDetailPage extends StatelessWidget {
  final NewsModel news;
  const NewsDetailPage({super.key, required this.news});

  String _initials(String name) => name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();

  Widget _tag(String label, {Color background = AppColors.primarySoft, Color textColor = AppColors.primary}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(999)),
      child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: textColor)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const BrandTitle()),
      body: SingleChildScrollView(
        child: Center(child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 740),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (news.photoPath != null)
              AspectRatio(
                aspectRatio: 16 / 10,
                child: Image.network(
                  news.photoPath!,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                  errorBuilder: (_, __, ___) => _placeholder(),
                ),
              )
            else SizedBox(height: 200, child: _placeholder()),
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 34),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Wrap(spacing: 7, runSpacing: 7, children: [
                  _tag(news.category),
                  if (news.severity != null) _tag('Tingkat ${news.severity} · ${news.severityLabel}', background: const Color(0xFFFFF3E6), textColor: const Color(0xFFB45309)),
                  if (news.fromCommunityReport) _tag('Dari laporan masyarakat', background: const Color(0xFFE8F7ED), textColor: const Color(0xFF15803D)),
                ]),
                const SizedBox(height: 16),
                Text(news.title, style: const TextStyle(fontSize: 26, height: 1.22, fontWeight: FontWeight.w800, color: Color(0xFF16233C))),
                const SizedBox(height: 12),
                Text(news.formattedDate, style: const TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                const SizedBox(height: 14),
                Row(children: [
                  const Icon(Icons.location_on_outlined, size: 17, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Expanded(child: Text(news.location, style: const TextStyle(color: Color(0xFF475569), fontSize: 13))),
                ]),
                const SizedBox(height: 18),
                const Divider(color: Color(0xFFE2E8F0)),
                const SizedBox(height: 14),
                Row(children: [
                  Container(
                    height: 42, width: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: const Color(0xFFE6EFFF), borderRadius: BorderRadius.circular(13)),
                    child: Text(_initials(news.author.name), style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(news.author.name, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF17253F))),
                    Text(news.author.role, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                  ])),
                  const Icon(Icons.verified_outlined, color: AppColors.primary, size: 22),
                ]),
                const SizedBox(height: 24),
                ArticleBody(text: news.content),
                if (news.victims != null && news.fromCommunityReport) ...[
                  const SizedBox(height: 24),
                  const Divider(),
                  Text('Jumlah korban berdasarkan verifikasi: ${news.victims}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                ],
                const SizedBox(height: 24),
                const Text('Informasi telah dipublikasikan melalui Mitigasi+.', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
              ]),
            ),
          ]),
        )),
      ),
    );
  }

  Widget _placeholder() => Container(
    color: AppColors.primarySoft,
    alignment: Alignment.center,
    child: const Icon(Icons.image_not_supported_outlined, color: AppColors.primary, size: 52),
  );
}
