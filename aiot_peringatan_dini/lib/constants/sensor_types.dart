class SensorTypes {
  SensorTypes._();

  static const String ketinggianAir = 'Ketinggian Air';
  static const String pergeseranTanah = 'Pergeseran Tanah';
  static const String curahHujan = 'Curah Hujan';

  static const List<String> semua = [
    ketinggianAir,
    pergeseranTanah,
    curahHujan,
  ];

  static String satuan(String jenisSensor) {
    switch (jenisSensor) {
      case ketinggianAir:
        return 'cm';
      case pergeseranTanah:
        return 'mm';
      case curahHujan:
        return 'mm/jam';
      default:
        return '';
    }
  }
}
