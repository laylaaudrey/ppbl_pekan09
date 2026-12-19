import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../helpers/hive_helper.dart';
import '../models/pembacaan_sensor.dart';

class SensorCubit extends Cubit<List<PembacaanSensor>> {
  final HiveHelper _helper;
  late final ValueListenable<Box<PembacaanSensor>> _boxListenable;

  SensorCubit(this._helper) : super(const []) {
    _boxListenable = _helper.box.listenable();
    _boxListenable.addListener(_perbaruiDariHive);
    _perbaruiDariHive();
  }

  void _perbaruiDariHive() {
    emit(_helper.ambilSemua());
  }

  Future<void> tambahPembacaan(PembacaanSensor pembacaan) async {
    await _helper.simpanPembacaan(pembacaan);
  }

  Future<void> koreksiNilai(String id, double nilaiBaru) async {
    await _helper.koreksiNilai(id, nilaiBaru);
  }

  Future<void> hapusPembacaan(String id) async {
    await _helper.hapusPembacaan(id);
  }

  @override
  Future<void> close() {
    _boxListenable.removeListener(_perbaruiDariHive);
    return super.close();
  }
}
