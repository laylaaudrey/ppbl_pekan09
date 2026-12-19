import 'package:flutter_bloc/flutter_bloc.dart';

import '../database/database_helper.dart';
import '../models/produk.dart';

enum ProdukStatus { initial, loading, success, failure }

class ProdukState {
  final List<Produk> daftarProduk;
  final ProdukStatus status;
  final String? pesanError;

  const ProdukState({
    this.daftarProduk = const [],
    this.status = ProdukStatus.initial,
    this.pesanError,
  });

  ProdukState copyWith({
    List<Produk>? daftarProduk,
    ProdukStatus? status,
    String? pesanError,
    bool hapusError = false,
  }) {
    return ProdukState(
      daftarProduk: daftarProduk ?? this.daftarProduk,
      status: status ?? this.status,
      pesanError: hapusError ? null : (pesanError ?? this.pesanError),
    );
  }
}

class ProdukCubit extends Cubit<ProdukState> {
  final DatabaseHelper _database;

  ProdukCubit(this._database) : super(const ProdukState());

  Future<void> loadProduk() async {
    emit(state.copyWith(
      status: ProdukStatus.loading,
      hapusError: true,
    ));

    try {
      final data = await _database.getAllProduk();
      emit(state.copyWith(
        daftarProduk: data,
        status: ProdukStatus.success,
        hapusError: true,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ProdukStatus.failure,
        pesanError: e.toString(),
      ));
    }
  }

  Future<void> tambahProduk(Produk produk) async {
    try {
      await _database.insertProduk(produk);
      await loadProduk();
    } catch (e) {
      emit(state.copyWith(
        status: ProdukStatus.failure,
        pesanError: e.toString(),
      ));
      rethrow;
    }
  }

  Future<void> ubahProduk(Produk produk) async {
    try {
      await _database.updateProduk(produk);
      await loadProduk();
    } catch (e) {
      emit(state.copyWith(
        status: ProdukStatus.failure,
        pesanError: e.toString(),
      ));
      rethrow;
    }
  }

  Future<void> hapusProduk(int id) async {
    try {
      await _database.deleteProduk(id);
      await loadProduk();
    } catch (e) {
      emit(state.copyWith(
        status: ProdukStatus.failure,
        pesanError: e.toString(),
      ));
      rethrow;
    }
  }
}
