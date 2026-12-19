import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/notification_model.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/brand_title.dart';
import 'create_news_page.dart';
import 'my_reports_page.dart';
import '../../models/community_report_model.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});
  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List<NotificationModel> _items = [];
  bool _busy = true;
  String? _error;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() { _busy = true; _error = null; });
    try {
      // Tidak menggunakan cache: notifikasi bersifat privat untuk akun yang sedang login.
      final json = await ApiService.get('/notifications');
      final raw = json['data'];
      if (!mounted) return;
      setState(() {
        _items = raw is List ? raw.whereType<Map<String, dynamic>>().map(NotificationModel.fromJson).toList() : [];
        _busy = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString(); _busy = false; });
    }
  }

  Future<void> _markAll() async {
    try { await ApiService.post('/notifications/read-all', {}); await _load(); }
    catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal memperbarui: $e'))); }
  }

  Future<void> _openNotification(NotificationModel item) async {
    if (!item.isRead) {
      try { await ApiService.post('/notifications/${item.id}/read', {}); }
      catch (_) { /* notifikasi tetap dapat dilihat jika update status gagal */ }
    }
    if (item.type == 'laporan_ditolak' && item.communityReportId != null) {
      try {
        // Ambil data terbaru dari Laravel, bukan data cache atau isi notifikasi lama.
        final response = await ApiService.get('/reports');
        final raw = response['data'];
        final rows = raw is List ? raw.whereType<Map>().toList() : <Map>[];
        final match = rows.where((r) => '${r['id']}' == '${item.communityReportId}').toList();
        if (match.isNotEmpty) {
          final report = CommunityReportModel.fromJson(Map<String, dynamic>.from(match.first));
          if (!mounted) return;
          if (report.canRevise) {
            await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => CreateNewsPage(
              revisionReportId: report.id,
              initialTitle: report.title,
              initialContent: report.content,
              initialLocation: report.location,
              initialPhotoPath: report.photoPath,
              revisionReason: report.adminNote,
            )));
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Laporan sudah diajukan kembali atau sudah diverifikasi.')),
            );
            await Navigator.push(context, MaterialPageRoute(builder: (_) => const MyReportsPage()));
          }
        } else if (mounted) {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => const MyReportsPage()));
        }
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Tidak dapat membuka revisi: $e')),
        );
      }
    } else if (item.communityReportId != null) {
      await Navigator.push(context, MaterialPageRoute(builder: (_) => const MyReportsPage()));
    }
    if (mounted) _load();
  }

  (IconData, Color) _visual(String type) {
    switch (type) {
      case 'laporan_ditolak': return (Icons.report_gmailerrorred_rounded, const Color(0xFFDC2626));
      case 'laporan_diverifikasi': return (Icons.verified_rounded, const Color(0xFF059669));
      case 'laporan_dipublikasi': return (Icons.campaign_rounded, const Color(0xFF2563EB));
      default: return (Icons.notifications_active_outlined, AppColors.primary);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const BrandTitle(), actions: [
        IconButton(
          tooltip: 'Laporan Saya',
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyReportsPage())),
          icon: const Icon(Icons.assignment_outlined),
        ),
        if (_items.any((n) => !n.isRead))
          TextButton(onPressed: _markAll, child: const Text('Baca semua')),
      ]),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _busy ? const Center(child: CircularProgressIndicator())
            : _error != null ? ListView(children: [
                const SizedBox(height: 90),
                Center(child: Text('Gagal memuat notifikasi\n$_error', textAlign: TextAlign.center)),
                Center(child: TextButton(onPressed: _load, child: const Text('Coba lagi'))),
              ])
            : ListView(padding: const EdgeInsets.all(16), children: [
                const Text('Notifikasi Saya', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: Color(0xFF14213D))),
                const SizedBox(height: 5),
                const Text('Status verifikasi dan publikasi laporan Anda.', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
                const SizedBox(height: 13),
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyReportsPage())),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft, borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFD3E5FF)),
                    ),
                    child: const Row(children: [
                      Icon(Icons.fact_check_rounded, color: AppColors.primary),
                      SizedBox(width: 9),
                      Expanded(child: Text('Lihat status semua laporan saya',
                          style: TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.w700))),
                      Icon(Icons.chevron_right_rounded, color: AppColors.primary),
                    ]),
                  ),
                ),
                const SizedBox(height: 18),
                if (_items.isEmpty)
                  const Padding(padding: EdgeInsets.only(top: 70), child: Center(child: Column(children: [
                    Icon(Icons.notifications_none_rounded, color: Color(0xFF94A3B8), size: 60),
                    SizedBox(height: 12), Text('Belum ada notifikasi'),
                  ]))),
                ..._items.map((n) {
                  final (icon, color) = _visual(n.type);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: n.isRead ? Colors.white : const Color(0xFFEDF4FF),
                      border: Border.all(color: const Color(0xFFDBE5F1)),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(14),
                      leading: Container(
                        height: 42, width: 42,
                        decoration: BoxDecoration(color: color.withValues(alpha: .1), borderRadius: BorderRadius.circular(12)),
                        child: Icon(icon, color: color),
                      ),
                      title: Text(n.title, style: TextStyle(fontWeight: n.isRead ? FontWeight.w600 : FontWeight.w800, fontSize: 14)),
                      subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        if (n.body != null && n.body!.isNotEmpty) ...[const SizedBox(height: 5), Text(n.body!, style: const TextStyle(fontSize: 12, height: 1.5))],
                        const SizedBox(height: 9),
                        Text(DateFormat('dd MMM yyyy, HH:mm').format(n.createdAt.toLocal()), style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                        if (n.type == 'laporan_ditolak') ...[
                          const SizedBox(height: 8),
                          Text(n.communityReportId != null ? 'Ketuk untuk memperbaiki laporan dan kirim Revisi Terbaru' : 'Silakan perbaiki laporan sesuai alasan admin.', style: const TextStyle(fontSize: 11, color: Color(0xFFB91C1C), fontWeight: FontWeight.w600)),
                        ],
                      ]),
                      trailing: !n.isRead ? const Icon(Icons.circle, color: AppColors.primary, size: 10) : null,
                      onTap: () => _openNotification(n),
                    ),
                  );
                }),
              ]),
      ),
    );
  }
}
