import 'package:flutter_bloc/flutter_bloc.dart';

import '../helpers/pengaturan_helper.dart';

class PengaturanState {
  final bool temaGelap;
  final String namaPelanggan;

  const PengaturanState({
    required this.temaGelap,
    required this.namaPelanggan,
  });

  PengaturanState copyWith({
    bool? temaGelap,
    String? namaPelanggan,
  }) {
    return PengaturanState(
      temaGelap: temaGelap ?? this.temaGelap,
      namaPelanggan: namaPelanggan ?? this.namaPelanggan,
    );
  }
}

class PengaturanCubit extends Cubit<PengaturanState> {
  final PengaturanHelper _helper;

  PengaturanCubit(this._helper)
      : super(PengaturanState(
          temaGelap: _helper.temaGelap,
          namaPelanggan: _helper.namaPelanggan,
        ));

  Future<void> ubahTema(bool nilai) async {
    await _helper.simpanTema(nilai);
    emit(state.copyWith(temaGelap: nilai));
  }

  Future<void> simpanNamaPelanggan(String nama) async {
    final namaBersih = nama.trim();
    await _helper.simpanNamaPelanggan(namaBersih);
    emit(state.copyWith(namaPelanggan: namaBersih));
  }

  Future<void> resetSemua() async {
    await _helper.resetSemua();
    emit(state.copyWith(temaGelap: false, namaPelanggan: ''));
  }
}
