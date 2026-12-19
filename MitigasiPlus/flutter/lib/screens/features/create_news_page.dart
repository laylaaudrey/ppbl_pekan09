import 'dart:typed_data';
import 'package:geolocator/geolocator.dart';
import 'package:flutter/material.dart';
import '../../widgets/brand_title.dart';
import '../../theme/app_theme.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/api_service.dart';
import '../../models/news_model.dart';

class CreateNewsPage extends StatefulWidget {
  final int? revisionReportId;
  final String? initialTitle;
  final String? initialContent;
  final String? initialLocation;
  final String? initialPhotoPath;
  final String? revisionReason;

  const CreateNewsPage({
    super.key,
    this.revisionReportId,
    this.initialTitle,
    this.initialContent,
    this.initialLocation,
    this.initialPhotoPath,
    this.revisionReason,
  });

  @override
  State<CreateNewsPage> createState() => _CreateNewsPageState();
}

class _CreateNewsPageState extends State<CreateNewsPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _locationController = TextEditingController();

  XFile? _selectedImage;
  Uint8List? _imageBytes;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;
  String? _errorMessage;
  Position? _reportPosition;
  bool _gettingPosition = false;

  @override
  void initState() {
    super.initState();
    _titleController.text = widget.initialTitle ?? '';
    _contentController.text = widget.initialContent ?? '';
    _locationController.text = widget.initialLocation ?? '';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        // Read bytes for web compatibility
        final bytes = await image.readAsBytes();
        if (bytes.length > 5 * 1024 * 1024) {
          if (mounted)
            setState(
              () => _errorMessage =
                  'Ukuran foto maksimal 5 MB. Silakan pilih gambar lain.',
            );
          return;
        }
        if (!mounted) return;
        setState(() {
          _selectedImage = image;
          _imageBytes = bytes;
          _errorMessage = null;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal mengambil gambar: ${e.toString()}';
      });
    }
  }

  // Preview aman untuk Flutter Web dan Android: bytes langsung dari image_picker.
  Widget _buildImagePreview() {
    if (_imageBytes == null) {
      return const Center(child: Icon(Icons.add_photo_alternate_outlined));
    }
    return Image.memory(
      _imageBytes!,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
    );
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Ambil dari Kamera'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Pilih dari Galeri'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            if (_selectedImage != null)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text(
                  'Hapus Foto',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    _selectedImage = null;
                    _imageBytes = null;
                  });
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _getReportPosition() async {
    if (_gettingPosition || _isLoading) return;
    setState(() => _gettingPosition = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw StateError('Layanan lokasi belum aktif.');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw StateError('Izin lokasi tidak tersedia.');
      }
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );
      if (mounted) setState(() => _reportPosition = position);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('GPS belum tersedia. Laporan tetap dapat dikirim tanpa GPS.')),
      );
    } finally {
      if (mounted) setState(() => _gettingPosition = false);
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Prepare data
      final data = <String, dynamic>{
        if (_reportPosition != null) 'lat': _reportPosition!.latitude,
        if (_reportPosition != null) 'lng': _reportPosition!.longitude,
        'title': _titleController.text.trim(),
        'content': _contentController.text.trim(),
        'location': _locationController.text.trim(),
      };

      dynamic response;

      if (_selectedImage != null && _imageBytes != null) {
        // Upload with image
        final fileName = _selectedImage!.name;

        response = await ApiService.postMultipart(
          widget.revisionReportId == null
              ? '/reports'
              : '/reports/${widget.revisionReportId}/revision',
          data,
          'photo',
          _imageBytes!,
          fileName,
        );
      } else {
        // Upload without image
        response = await ApiService.post(
          widget.revisionReportId == null
              ? '/reports'
              : '/reports/${widget.revisionReportId}/revision',
          data,
        );
      }

      if (response['success'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                widget.revisionReportId == null
                    ? 'Laporan berhasil dikirim, menunggu verifikasi admin'
                    : 'Revisi Terbaru berhasil dikirim ke admin',
              ),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true); // Return true to indicate success
        }
      } else {
        if (!mounted) return;
        setState(() {
          _errorMessage = response['message'] ?? 'Gagal mengirim laporan';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceAll('ApiException: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const BrandTitle()),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Pengantar
              Text(
                widget.revisionReportId == null
                    ? 'Laporkan kondisi di sekitar Anda'
                    : 'Perbaiki Laporan — Revisi Terbaru',
                style: TextStyle(
                  fontSize: 22,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                widget.revisionReportId == null
                    ? 'Ceritakan kejadian yang Anda lihat. Jenis bencana, jumlah korban, dan tingkat keparahan ditentukan Admin BPBD setelah verifikasi.'
                    : 'Perbaiki judul, kronologi, lokasi, atau foto sesuai catatan admin. Klasifikasi akan ditentukan Admin BPBD setelah verifikasi ulang.',
                style: TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 20),
              if (widget.revisionReportId != null) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4ED),
                    border: Border.all(color: const Color(0xFFFBCAB0)),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            color: Color(0xFFB45309),
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Alasan penolakan dari Admin BPBD',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF92400E),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      Text(
                        widget.revisionReason?.trim().isNotEmpty == true
                            ? widget.revisionReason!
                            : 'Silakan lengkapi informasi yang belum jelas.',
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.45,
                          color: Color(0xFF92400E),
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        'Revisi laporan #${widget.revisionReportId} · ID laporan tidak berubah',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF9A3412),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Error message
              if (_errorMessage != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: AppColors.danger),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(color: AppColors.danger),
                        ),
                      ),
                    ],
                  ),
                ),

              // Title field
              TextFormField(
                autovalidateMode: AutovalidateMode.onUserInteraction,
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Judul Laporan *',
                  hintText: 'Contoh: Banjir di Jalan Sudirman',
                ),
                maxLength: 150,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Judul wajib diisi';
                  }
                  if (value.trim().length < 5) {
                    return 'Judul minimal 5 karakter';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Content field
              TextFormField(
                autovalidateMode: AutovalidateMode.onUserInteraction,
                controller: _contentController,
                decoration: InputDecoration(
                  labelText: 'Deskripsi Kondisi *',
                  hintText: 'Jelaskan kondisi yang terjadi secara detail...',
                  alignLabelWithHint: true,
                ),
                maxLines: 6,
                maxLength: 2000,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Deskripsi wajib diisi';
                  }
                  if (value.trim().length < 10) {
                    return 'Deskripsi minimal 10 karakter';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Location field
              TextFormField(
                autovalidateMode: AutovalidateMode.onUserInteraction,
                controller: _locationController,
                decoration: InputDecoration(
                  labelText: 'Lokasi *',
                  hintText: 'Contoh: Jalan Sudirman, Kelurahan Palu',
                ),
                maxLength: 150,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Lokasi wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              OutlinedButton.icon(
                onPressed: _gettingPosition || _isLoading ? null : _getReportPosition,
                icon: const Icon(Icons.my_location),
                label: Text(_gettingPosition ? 'Mengambil GPS...' :
                    _reportPosition == null ? 'Tambahkan GPS kejadian (opsional)' : 'Perbarui GPS kejadian'),
              ),
              if (_reportPosition != null)
                Row(children: [
                  Expanded(child: Text(
                    '${_reportPosition!.latitude.toStringAsFixed(6)}, ${_reportPosition!.longitude.toStringAsFixed(6)}',
                    style: const TextStyle(color: AppColors.textMuted),
                  )),
                  IconButton(
                    tooltip: 'Batalkan koordinat baru',
                    onPressed: _isLoading ? null : () => setState(() => _reportPosition = null),
                    icon: const Icon(Icons.close),
                  ),
                ]),
              const SizedBox(height: 6),
              Text(
                widget.revisionReportId == null
                    ? 'Gunakan GPS hanya jika Anda berada di lokasi kejadian.'
                    : 'GPS sebelumnya dipertahankan jika lokasi teks tidak berubah.',
                style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
              const SizedBox(height: 16),

              // Photo section
              const Text(
                'Foto (opsional)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 8),
              if (widget.revisionReportId != null &&
                  widget.initialPhotoPath != null &&
                  widget.initialPhotoPath!.isNotEmpty &&
                  _selectedImage == null) ...[
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F6FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFD1E3FF)),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: 52,
                          height: 52,
                          child: Image.network(
                            NewsModel.publicPhotoUrl(widget.initialPhotoPath) ??
                                '',
                            fit: BoxFit.cover,
                            webHtmlElementStrategy:
                                WebHtmlElementStrategy.prefer,
                            errorBuilder: (_, __, ___) => Container(
                              color: const Color(0xFFDCEAFF),
                              child: const Icon(
                                Icons.image_outlined,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Foto laporan sebelumnya tetap digunakan jika tidak diganti.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF2656A7),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              GestureDetector(
                onTap: _showImageSourceDialog,
                child: Container(
                  height: 200,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.borderStrong),
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.white,
                  ),
                  child: _selectedImage != null && _imageBytes != null
                      ? Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: _buildImagePreview(),
                            ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.6),
                                  shape: BoxShape.circle,
                                ),
                                child: IconButton(
                                  icon: const Icon(
                                    Icons.close,
                                    color: Colors.white,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _selectedImage = null;
                                      _imageBytes = null;
                                    });
                                  },
                                ),
                              ),
                            ),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: AppColors.primarySoft,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.add_photo_alternate_outlined,
                                size: 28,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Tambah foto',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.text,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'JPG, PNG, atau WebP · Maksimal 5 MB',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 24),

              // Submit button
              ElevatedButton(
                onPressed: _isLoading ? null : _submitForm,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : Text(
                        widget.revisionReportId == null
                            ? 'Kirim Laporan'
                            : 'Kirim Revisi Terbaru',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
