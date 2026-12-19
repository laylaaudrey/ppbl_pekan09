import 'package:flutter/material.dart';
import '../../models/community_report_model.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/brand_title.dart';
import 'create_news_page.dart';

/// Laporan Saya: daftar privat milik akun yang login. Tidak menggunakan cache.
class MyReportsPage extends StatefulWidget {
  const MyReportsPage({super.key});

  @override
  State<MyReportsPage> createState() => _MyReportsPageState();
}

class _MyReportsPageState extends State<MyReportsPage> {
  List<CommunityReportModel> _reports = [];
  bool _loading = true;
  String? _error;
  String _filter = 'semua';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final response = await ApiService.get('/reports');
      final rows = response['data'];
      if (!mounted) return;
      setState(() {
        _reports = rows is List
            ? rows.whereType<Map>().map((r) => CommunityReportModel.fromJson(
                Map<String, dynamic>.from(r),
              )).toList()
            : [];
        _reports.sort((a, b) => (b.createdAt ?? DateTime(1970))
            .compareTo(a.createdAt ?? DateTime(1970)));
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = '$e'; _loading = false; });
    }
  }

  Future<void> _revise(CommunityReportModel item) async {
    if (!item.canRevise) return;
    final success = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => CreateNewsPage(
        revisionReportId: item.id,
        initialTitle: item.title,
        initialContent: item.content,
        initialLocation: item.location,
        initialPhotoPath: item.photoPath,
        revisionReason: item.adminNote,
      )),
    );
    if (success == true) _load();
  }

  Color _color(String status) {
    switch (status) {
      case 'approved': return const Color(0xFF047857);
      case 'rejected': return const Color(0xFFB91C1C);
      default: return const Color(0xFF9A6700);
    }
  }

  @override
  Widget build(BuildContext context) {
    final visible = _reports.where((r) => _filter == 'semua' || r.status == _filter).toList();
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FD),
      appBar: AppBar(title: const BrandTitle()),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            const Text('Laporan Saya', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Color(0xFF142343))),
            const SizedBox(height: 5),
            const Text('Pantau proses verifikasi BPBD dan perbaiki laporan yang ditolak.', style: TextStyle(fontSize: 13, color: Color(0xFF64748B))),
            const SizedBox(height: 17),
            SizedBox(
              height: 40,
              child: ListView(scrollDirection: Axis.horizontal, children: [
                _chip('Semua', 'semua'),
                _chip('Menunggu', 'pending'),
                _chip('Disetujui', 'approved'),
                _chip('Ditolak', 'rejected'),
              ]),
            ),
            const SizedBox(height: 12),
            if (_loading)
              const Padding(padding: EdgeInsets.only(top: 85), child: Center(child: CircularProgressIndicator()))
            else if (_error != null)
              _empty(Icons.wifi_off_rounded, 'Gagal memuat laporan', _error!, retry: true)
            else if (visible.isEmpty)
              _empty(Icons.assignment_outlined, 'Tidak ada laporan', 'Belum ada laporan dengan status ini.')
            else
              ...visible.map(_card),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, String key) {
    final active = key == _filter;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        selected: active,
        showCheckmark: false,
        label: Text(label),
        onSelected: (_) => setState(() => _filter = key),
        selectedColor: const Color(0xFFD9E9FF),
        backgroundColor: Colors.white,
        side: BorderSide(color: active ? AppColors.primary : const Color(0xFFDFE7F2)),
        labelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w700,
          color: active ? AppColors.primary : const Color(0xFF4B607F)),
      ),
    );
  }

  Widget _card(CommunityReportModel item) {
    final accent = _color(item.status);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE0E9F5)),
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Color(0x0B1F4695), blurRadius: 14, offset: Offset(0, 5))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(item.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF142343)))),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            decoration: BoxDecoration(color: accent.withValues(alpha: .10), borderRadius: BorderRadius.circular(999)),
            child: Text(item.statusLabel, style: TextStyle(color: accent, fontSize: 10, fontWeight: FontWeight.w800)),
          ),
        ]),
        const SizedBox(height: 8),
        Text(item.content, maxLines: 2, overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, height: 1.4, color: Color(0xFF64748B))),
        const SizedBox(height: 12),
        Wrap(spacing: 10, runSpacing: 6, children: [
          _meta(Icons.place_outlined, item.location),
          if (item.status == 'approved' && item.category != 'Belum diketahui')
            _meta(Icons.category_outlined, item.category),
          if (item.status == 'approved' && item.severity != null)
            _meta(Icons.health_and_safety_outlined, 'Tingkat ${item.severity}'),
          if (item.status == 'approved')
            _meta(Icons.groups_outlined, '${item.victims} korban (terverifikasi)'),
          if (item.revisionCount > 0) _meta(Icons.history_rounded, 'Revisi terbaru #${item.revisionCount}'),
        ]),
        if (item.status == 'pending') ...[
          const SizedBox(height: 8),
          const Text('Jenis bencana, jumlah korban, dan tingkat keparahan akan ditentukan Admin BPBD.',
            style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
        ],
        if (item.status == 'approved') ...[
          const SizedBox(height: 12),
          const Text('Laporan disetujui dan dapat masuk Draft Berita. Berita baru terlihat publik setelah admin menerbitkannya.',
            style: TextStyle(color: Color(0xFF047857), fontSize: 12, height: 1.4)),
        ],
        if (item.canRevise) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFFEF2F2), borderRadius: BorderRadius.circular(12)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Alasan penolakan admin', style: TextStyle(color: Color(0xFF991B1B), fontSize: 12, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(item.adminNote?.trim().isNotEmpty == true ? item.adminNote! : 'Silakan periksa dan lengkapi informasi laporan.',
                  style: const TextStyle(color: Color(0xFF7F1D1D), height: 1.35, fontSize: 12)),
            ]),
          ),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, child: FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(vertical: 12)),
            onPressed: () => _revise(item),
            icon: const Icon(Icons.edit_note_rounded),
            label: const Text('Perbaiki & Ajukan Kembali'),
          )),
        ],
      ]),
    );
  }

  Widget _meta(IconData icon, String text) => Row(mainAxisSize: MainAxisSize.min, children: [
    Icon(icon, color: const Color(0xFF8294AE), size: 14),
    const SizedBox(width: 4),
    ConstrainedBox(constraints: const BoxConstraints(maxWidth: 235),
      child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Color(0xFF71819B), fontSize: 11))),
  ]);

  Widget _empty(IconData icon, String title, String message, {bool retry = false}) => Padding(
    padding: const EdgeInsets.only(top: 75),
    child: Center(child: Column(children: [
      Icon(icon, color: const Color(0xFF94A3B8), size: 50),
      const SizedBox(height: 12),
      Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
      if (retry) TextButton.icon(onPressed: _load, icon: const Icon(Icons.refresh), label: const Text('Coba lagi')),
    ])),
  );
}
