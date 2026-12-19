import 'package:flutter/material.dart';
import '../../widgets/brand_title.dart';
import '../../theme/app_theme.dart';
import '../../services/cache_service.dart';
import '../../models/news_model.dart';
import '../../widgets/offline_banner.dart';
import 'news_detail_page.dart';
import 'create_news_page.dart';
import 'my_reports_page.dart';
import '../../widgets/notification_bell.dart';

class NewsListPage extends StatefulWidget {
  const NewsListPage({super.key});

  @override
  State<NewsListPage> createState() => _NewsListPageState();
}

class _NewsListPageState extends State<NewsListPage> {
  final _searchController = TextEditingController();
  final List<String> _categories = const [
    'Semua', 'Banjir', 'Gempa Bumi', 'Longsor', 'Kebakaran', 'Tsunami'
  ];
  List<NewsModel> _newsList = [];
  bool _isLoading = true;
  bool _isOffline = false;
  String? _error;
  String _category = 'Semua';
  String _severityFilter = 'Semua Tingkat';
  String _sort = 'Terbaru';
  String _search = '';

  @override
  void initState() {
    super.initState();
    _loadNews();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadNews() async {
    if (!mounted) return;
    setState(() { _isLoading = true; _error = null; });
    try {
      final response = await CacheService.get('/berita', includeAuth: false);
      final raw = response.data['data'];
      final items = raw is List
          ? raw.whereType<Map<String, dynamic>>().map(NewsModel.fromJson)
              .where((news) => news.status == 'published').toList()
          : <NewsModel>[];
      if (!mounted) return;
      setState(() {
        _newsList = items;
        _isOffline = response.fromCache;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = CacheService.errorText(e); _isLoading = false; });
    }
  }

  List<NewsModel> get _filtered {
    final keyword = _search.toLowerCase().trim();
    final result = _newsList.where((n) {
      final matchCategory = _category == 'Semua' || n.category.toLowerCase() == _category.toLowerCase();
      final matchSeverity = _severityFilter == 'Semua Tingkat' || n.severity?.toString() == _severityFilter;
      final matchSearch = keyword.isEmpty || '${n.title} ${n.location} ${n.category} ${n.author.name}'.toLowerCase().contains(keyword);
      return matchCategory && matchSeverity && matchSearch;
    }).toList();
    result.sort((a, b) {
      if (_sort == 'Keparahan Tertinggi') {
        final compare = (b.severity ?? 0).compareTo(a.severity ?? 0);
        if (compare != 0) return compare;
      } else if (_sort == 'Terlama') {
        return a.createdAt.compareTo(b.createdAt);
      }
      return b.createdAt.compareTo(a.createdAt);
    });
    return result;
  }

  Future<void> _openReport() async {
    final changed = await Navigator.push<bool>(
      context, MaterialPageRoute(builder: (_) => const CreateNewsPage()),
    );
    if (changed == true && mounted) {
      // Laporan belum menjadi berita: arahkan pengguna ke status verifikasinya.
      await Navigator.push(context,
        MaterialPageRoute(builder: (_) => const MyReportsPage()));
      if (mounted) _loadNews();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const BrandTitle(),
        actions: [
          const NotificationBell(),
        ],
      ),
      // Filter ikut bergulir agar ruang daftar berita lebih luas.
      // Tombol Tambah Laporan berada pada Scaffold, jadi posisinya tetap.
      body: RefreshIndicator(
        onRefresh: _loadNews,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            if (_isOffline) const SliverToBoxAdapter(child: OfflineBanner()),
            SliverToBoxAdapter(child: _filters()),
            if (_isLoading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.wifi_off_rounded, size: 44, color: Color(0xFF94A3B8)),
                      const SizedBox(height: 12),
                      Text(_error!, textAlign: TextAlign.center),
                      const SizedBox(height: 10),
                      TextButton.icon(
                        onPressed: _loadNews,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Coba lagi'),
                      ),
                    ],
                  ),
                ),
              )
            else if (_filtered.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search_off_rounded, size: 48, color: Color(0xFF94A3B8)),
                      SizedBox(height: 10),
                      Text('Belum ada berita yang sesuai filter.'),
                      SizedBox(height: 5),
                      Text('Tarik ke bawah untuk memuat ulang.',
                        style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 108),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _newsTile(_filtered[index]),
                    childCount: _filtered.length,
                  ),
                ),
              ),
          ],
        ),
      ),
      // Posisi tombol tetap di kanan bawah, di atas navigasi utama.
      // FloatingActionButton berada di luar ListView sehingga tidak ikut scroll.
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'mitigasi_tambah_laporan',
        tooltip: 'Buat laporan kejadian bencana',
        onPressed: _openReport,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Laporan'),
      ),
    );
  }

  Widget _filters() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: const BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: Color(0xFFE7EDF5)))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        TextField(
          controller: _searchController,
          onChanged: (v) => setState(() => _search = v),
          decoration: InputDecoration(
            isDense: true,
            hintText: 'Cari berita atau lokasi...',
            prefixIcon: const Icon(Icons.search_rounded),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFD7E2F0))),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 7),
            itemBuilder: (_, i) {
              final value = _categories[i];
              final selected = value == _category;
              return ChoiceChip(
                label: Text(value),
                selected: selected,
                onSelected: (_) => setState(() => _category = value),
                showCheckmark: false,
                backgroundColor: const Color(0xFFF1F5F9),
                selectedColor: const Color(0xFFDCEBFF),
                side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
                labelStyle: TextStyle(fontSize: 12, color: selected ? AppColors.primary : const Color(0xFF475569), fontWeight: FontWeight.w600),
                visualDensity: VisualDensity.compact,
              );
            },
          ),
        ),
        const SizedBox(height: 9),
        Row(children: [
          Expanded(child: _select(
            _severityFilter,
            ['Semua Tingkat', '1', '2', '3', '4'],
            (v) => setState(() => _severityFilter = v),
            labelFor: (v) {
              switch (v) {
                case '1': return '1 - Ringan';
                case '2': return '2 - Sedang';
                case '3': return '3 - Berat';
                case '4': return '4 - Sangat Berat';
                default: return 'Semua Tingkat';
              }
            },
          )),
          const SizedBox(width: 8),
          Expanded(child: _select(
            _sort,
            ['Terbaru', 'Terlama', 'Keparahan Tertinggi'],
            (v) => setState(() => _sort = v),
          )),
        ]),
        const SizedBox(height: 11),
        Row(children: [
          const Icon(Icons.tune_rounded, color: Color(0xFF64748B), size: 15),
          const SizedBox(width: 6),
          Text('Menampilkan ${_filtered.length} berita sesuai pilihan',
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
          const Spacer(),
          GestureDetector(
            onTap: () => setState(() {
              _category = 'Semua'; _sort = 'Terbaru'; _severityFilter = 'Semua Tingkat';
              _search = ''; _searchController.clear();
            }),
            child: const Text('Reset', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.primary)),
          ),
        ]),
      ]),
    );
  }

  Widget _select(String value, List<String> values, ValueChanged<String> onChange, {String Function(String)? labelFor}) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(border: Border.all(color: const Color(0xFFD7E2F0)), borderRadius: BorderRadius.circular(10)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          iconSize: 18,
          style: const TextStyle(fontSize: 12, color: Color(0xFF334155)),
          items: values.map((v) => DropdownMenuItem(value: v, child: Text(labelFor?.call(v) ?? v, overflow: TextOverflow.ellipsis))).toList(),
          onChanged: (v) { if (v != null) onChange(v); },
        ),
      ),
    );
  }

  Color _severityColor(int? severity) {
    switch (severity) {
      case 1: return const Color(0xFF15803D);
      case 2: return const Color(0xFFA16207);
      case 3: return const Color(0xFFC2410C);
      case 4: return const Color(0xFFB91C1C);
      default: return const Color(0xFF64748B);
    }
  }

  Widget _newsTile(NewsModel news) {
    final size = MediaQuery.sizeOf(context).width;
    final photoWidth = size < 380 ? 98.0 : 122.0;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE6ECF4)),
        boxShadow: const [BoxShadow(color: Color(0x0D1E3A69), blurRadius: 15, offset: Offset(0, 5))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NewsDetailPage(news: news))),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(width: photoWidth, height: 123, child: _newsImage(news.photoPath)),
              ),
              const SizedBox(width: 12),
              Expanded(child: SizedBox(
                height: 123,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(news.category.toUpperCase(), style: const TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: .5), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 5),
                  Text(news.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFF17253F), fontSize: 15, height: 1.2, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 5),
                  Text(news.content, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFF64748B), fontSize: 11.5, height: 1.25)),
                  const SizedBox(height: 3),
                  Text('${news.author.name} · ${news.author.role}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFF64748B), fontSize: 10.5)),
                  const Spacer(),
                  Row(children: [
                    Flexible(
                      flex: 3,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: _severityColor(news.severity).withOpacity(0.10),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          news.severityLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: _severityColor(news.severity), fontSize: 10, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(flex: 2, child: Text(news.formattedDate, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8)), textAlign: TextAlign.end)),
                  ]),
                ]),
              )),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _newsImage(String? imageUrl) {
    if (imageUrl == null) {
      return Container(color: AppColors.primarySoft, child: const Icon(Icons.newspaper_rounded, color: AppColors.primary, size: 36));
    }
    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      // Flutter Web: gunakan elemen HTML untuk gambar publik Laravel jika CORS gambar dibatasi.
      webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
      errorBuilder: (_, __, ___) => Container(color: AppColors.primarySoft, child: const Icon(Icons.broken_image_outlined, color: AppColors.primary, size: 32)),
    );
  }
}
