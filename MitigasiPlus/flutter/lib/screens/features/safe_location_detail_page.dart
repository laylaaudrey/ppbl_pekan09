import 'package:flutter/material.dart';
import '../../widgets/brand_title.dart';
import '../../theme/app_theme.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/safe_location_model.dart';

/// Detail satu lokasi aman beserta peta (UC: Melihat Informasi Kebencanaan, alt. 7.a).
class SafeLocationDetailPage extends StatelessWidget {
  final SafeLocationModel location;
  final double? userLat;
  final double? userLng;

  const SafeLocationDetailPage({
    super.key,
    required this.location,
    this.userLat,
    this.userLng,
  });

  Future<void> _open(BuildContext context, {required bool navigate}) async {
    final String url = navigate && userLat != null && userLng != null
        ? 'https://www.google.com/maps/dir/?api=1&origin=$userLat,$userLng&destination=${location.lat},${location.lng}'
        : 'https://www.google.com/maps/search/?api=1&query=${location.lat},${location.lng}';

    final uri = Uri.parse(url);
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        messenger.showSnackBar(
          const SnackBar(content: Text('Tidak dapat membuka aplikasi Maps')),
        );
      }
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Gagal membuka Maps: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final point = LatLng(location.lat, location.lng);
    final isIndoor = location.type == 'indoor';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const BrandTitle(),
      ),
      body: ListView(
        children: [
          SizedBox(
            height: 260,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: point,
                initialZoom: 16,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.mitigasiplus.app',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: point,
                      width: 56,
                      height: 56,
                      child: Icon(
                        Icons.location_on,
                        size: 48,
                        color: isIndoor ? AppColors.primary : Colors.green.shade700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  location.name,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    Chip(
                      avatar: Icon(
                        isIndoor ? Icons.home_outlined : Icons.park_outlined,
                        size: 18,
                      ),
                      label: Text(location.typeLabel),
                    ),
                    if (location.distance != null)
                      Chip(
                        avatar: const Icon(Icons.straighten, size: 18),
                        label: Text(location.formattedDistance),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                if (location.address != null && location.address!.isNotEmpty)
                  _InfoRow(icon: Icons.place_outlined, label: 'Alamat', value: location.address!),
                _InfoRow(
                  icon: Icons.my_location,
                  label: 'Koordinat',
                  value: '${location.lat.toStringAsFixed(6)}, ${location.lng.toStringAsFixed(6)}',
                ),
                if (location.note != null && location.note!.isNotEmpty)
                  _InfoRow(icon: Icons.notes, label: 'Catatan', value: location.note!),
                const SizedBox(height: 24),
                if (userLat != null && userLng != null)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _open(context, navigate: true),
                      icon: const Icon(Icons.directions),
                      label: const Text('Navigasi ke Lokasi'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade700,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _open(context, navigate: false),
                    icon: const Icon(Icons.map_outlined),
                    label: const Text('Buka di Maps'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.textMuted),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                Text(value, style: const TextStyle(fontSize: 15)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
