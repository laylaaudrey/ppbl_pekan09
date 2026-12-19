import 'package:hive/hive.dart';

part 'pembacaan_sensor.g.dart';

@HiveType(typeId: 0)
class PembacaanSensor extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String jenisSensor;

  @HiveField(2)
  double nilai;

  @HiveField(3)
  String lokasiPos;

  @HiveField(4)
  DateTime waktu;

  PembacaanSensor({
    required this.id,
    required this.jenisSensor,
    required this.nilai,
    required this.lokasiPos,
    required this.waktu,
  });
}
