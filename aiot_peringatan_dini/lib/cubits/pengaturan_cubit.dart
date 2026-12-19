import 'package:flutter_bloc/flutter_bloc.dart';

import '../helpers/pengaturan_helper.dart';
import '../models/ambang_batas.dart';

class PengaturanCubit extends Cubit<Map<String, AmbangBatas>> {
  final PengaturanHelper _helper;

  PengaturanCubit(
    this._helper,
    Map<String, AmbangBatas> nilaiAwal,
  ) : super(nilaiAwal);

  Future<void> simpanAmbang({
    required String jenisSensor,
    required double waspada,
    required double siaga,
  }) async {
    await _helper.simpanAmbang(
      jenisSensor: jenisSensor,
      waspada: waspada,
      siaga: siaga,
    );

    final stateBaru = Map<String, AmbangBatas>.from(state);
    stateBaru[jenisSensor] = AmbangBatas(
      waspada: waspada,
      siaga: siaga,
    );
    emit(stateBaru);
  }
}
