import 'package:geolocator/geolocator.dart';

class DistanceHelper {
  /// Mode prototype: posisi pengguna dibuat seolah-olah berada di Kota Palu
  /// (dipakai untuk jarak, penanda di peta, dan titik awal navigasi).
  /// Ubah ke false bila aplikasi dipakai sungguhan agar memakai posisi GPS asli.
  /// Fitur SOS tidak terpengaruh: SOS selalu memakai posisi GPS asli.
  static const bool useDummyLocation = false;
  static const double dummyLat = -0.8917; // pusat Kota Palu
  static const double dummyLng = 119.8707;

  // Calculate distance between two coordinates in kilometers
  static double calculateDistance(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    return Geolocator.distanceBetween(lat1, lng1, lat2, lng2) /
        1000; // Convert meters to kilometers
  }

  // Format distance for display
  static String formatDistance(double distanceInKm) {
    if (distanceInKm < 1) {
      return '${(distanceInKm * 1000).toStringAsFixed(0)} m';
    }
    return '${distanceInKm.toStringAsFixed(2)} km';
  }
}
