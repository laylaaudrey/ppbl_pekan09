import 'package:flutter/material.dart';
import '../../widgets/brand_title.dart';
import '../../theme/app_theme.dart';
import '../../services/cache_service.dart';
import '../../widgets/offline_banner.dart';
import '../../models/mitigation_model.dart';
import 'mitigation_detail_page.dart';
import 'artikel_favorit_page.dart';
import 'pengaturan_bacaan_page.dart';

class MitigationPage extends StatefulWidget {
  const MitigationPage({super.key});

  @override
  State<MitigationPage> createState() => _MitigationPageState();
}

class _MitigationPageState extends State<MitigationPage> with SingleTickerProviderStateMixin {
  List<MitigationModel> _allArticles = [];
  List<MitigationModel> _allVideos = [];
  List<MitigationModel> _filteredArticles = [];
  List<MitigationModel> _filteredVideos = [];
  
  bool _isLoading = true;
  String? _errorMessage;
  bool _isOffline = false;
  late TabController _tabController;
  
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadMitigation();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadMitigation() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await CacheService.get('/mitigasi', includeAuth: false);
      final response = result.data;
      _isOffline = result.fromCache;
      
      if (response['success'] == true) {
        setState(() {
          _allArticles = (response['articles'] as List<dynamic>?)
                  ?.map((json) => MitigationModel.fromJson(json as Map<String, dynamic>))
                  .toList() ?? [];
          _allVideos = (response['videos'] as List<dynamic>?)
                  ?.map((json) => MitigationModel.fromJson(json as Map<String, dynamic>))
                  .toList() ?? [];
          _isLoading = false;
        });
        _applyFilters();
      } else {
        setState(() {
          _errorMessage = 'Gagal memuat data mitigasi';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = CacheService.errorText(e);
        _isLoading = false;
      });
    }
  }

  void _applyFilters() {
    setState(() {
      // Filter articles
      _filteredArticles = _allArticles.where((article) {
        final matchesSearch = _searchQuery.isEmpty ||
            article.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            (article.content?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);
        final matchesCategory = _selectedCategory == null || article.category == _selectedCategory;
        return matchesSearch && matchesCategory;
      }).toList();

      // Filter videos
      _filteredVideos = _allVideos.where((video) {
        final matchesSearch = _searchQuery.isEmpty ||
            video.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            (video.description?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);
        final matchesCategory = _selectedCategory == null || video.category == _selectedCategory;
        return matchesSearch && matchesCategory;
      }).toList();

    });
  }

  List<String> get _availableCategories {
    final categories = <String>{};
    for (var item in [..._allArticles, ..._allVideos]) {
      if (item.category != null && item.category!.isNotEmpty) {
        categories.add(item.category!);
      }
    }
    return categories.toList()..sort();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const BrandTitle(),
        actions: [
          IconButton(
            tooltip: 'Artikel favorit',
            icon: const Icon(Icons.bookmarks_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => const ArtikelFavoritPage(),
            )),
          ),
          IconButton(
            tooltip: 'Pengaturan bacaan',
            icon: const Icon(Icons.text_fields),
            onPressed: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => const PengaturanBacaanPage(),
            )),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Artikel'),
            Tab(text: 'Video'),
          ],
        ),
      ),
      body: Column(
        children: [
          if (_isOffline) const OfflineBanner(),
          // Search and Filter Bar
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.white,
            child: Column(
              children: [
                // Search Bar
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Cari artikel atau video...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                              _applyFilters();
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: AppColors.surfaceMuted,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                    _applyFilters();
                  },
                ),
                const SizedBox(height: 8),
                // Category Filter
                if (_availableCategories.isNotEmpty)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        FilterChip(
                          label: const Text('Semua'),
                          selected: _selectedCategory == null,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() {
                                _selectedCategory = null;
                              });
                              _applyFilters();
                            }
                          },
                        ),
                        const SizedBox(width: 8),
                        ..._availableCategories.map((category) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text(category),
                              selected: _selectedCategory == category,
                              onSelected: (selected) {
                                setState(() {
                                  _selectedCategory = selected ? category : null;
                                });
                                _applyFilters();
                              },
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          // Content
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadMitigation,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _errorMessage != null
                      ? _buildErrorState()
                      : TabBarView(
                          controller: _tabController,
                          children: [
                            _buildArticlesList(),
                            _buildVideosList(),
                          ],
                        ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              style: TextStyle(color: AppColors.textMuted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadMitigation,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildArticlesList() {
    if (_filteredArticles.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.article_outlined, size: 64, color: AppColors.textSubtle),
              const SizedBox(height: 16),
              Text(
                _searchQuery.isNotEmpty || _selectedCategory != null
                    ? 'Tidak ada artikel yang sesuai'
                    : 'Tidak ada informasi kebencanaan saat ini',
                style: TextStyle(color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _filteredArticles.length,
      itemBuilder: (context, index) {
        final article = _filteredArticles[index];
        return _buildMitigationCard(article);
      },
    );
  }

  Widget _buildVideosList() {
    if (_filteredVideos.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.video_library_outlined, size: 64, color: AppColors.textSubtle),
              const SizedBox(height: 16),
              Text(
                _searchQuery.isNotEmpty || _selectedCategory != null
                    ? 'Tidak ada video yang sesuai'
                    : 'Tidak ada informasi kebencanaan saat ini',
                style: TextStyle(color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _filteredVideos.length,
      itemBuilder: (context, index) {
        final video = _filteredVideos[index];
        return _buildMitigationCard(video);
      },
    );
  }

  Widget _buildMitigationCard(MitigationModel item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MitigationDetailPage(mitigation: item),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: Stack(
                fit: StackFit.passthrough,
                children: [
                // Thumbnail/Placeholder - Full width
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  child: item.thumbnailUrl != null
                      ? Image.network(
                          item.thumbnailUrl!,
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            height: 200,
                            width: double.infinity,
                            color: AppColors.border,
                            child: Icon(
                              item.isArticle ? Icons.article : Icons.video_library,
                              color: AppColors.textSubtle,
                              size: 48,
                            ),
                          ),
                        )
                      : Container(
                          height: 200,
                          width: double.infinity,
                          color: AppColors.border,
                          child: Icon(
                            item.isArticle ? Icons.article : Icons.video_library,
                            color: AppColors.textSubtle,
                            size: 48,
                          ),
                        ),
                ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: item.isArticle ? AppColors.primaryTint : Colors.red.shade100,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          item.isArticle ? 'Artikel' : 'Video',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: item.isArticle ? AppColors.primary : AppColors.danger,
                          ),
                        ),
                      ),
                      if (item.category != null) ...[
                        const SizedBox(width: 8),
                        Text(
                          item.category!,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.text,
                    ),
                  ),
                  if (item.isVideo && item.description != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      item.description!,
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textMuted,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        item.isArticle ? Icons.article : Icons.play_circle_outline,
                        size: 16,
                        color: AppColors.textSubtle,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        item.formattedDate,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSubtle,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
