// Adapter ditulis manual agar praktikum tidak bergantung pada build_runner.
part of 'artikel_favorit.dart';

class ArtikelFavoritAdapter extends TypeAdapter<ArtikelFavorit> {
  @override
  final int typeId = 21;

  @override
  ArtikelFavorit read(BinaryReader reader) {
    final jumlah = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < jumlah; i++) reader.readByte(): reader.read(),
    };
    return ArtikelFavorit(
      idArtikel: fields[0] as String,
      judul: fields[1] as String,
      kategori: fields[2] as String,
      isiArtikel: fields[3] as String,
      tanggalArtikel: fields[4] as DateTime,
      disimpanPada: fields[5] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, ArtikelFavorit obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.idArtikel)
      ..writeByte(1)
      ..write(obj.judul)
      ..writeByte(2)
      ..write(obj.kategori)
      ..writeByte(3)
      ..write(obj.isiArtikel)
      ..writeByte(4)
      ..write(obj.tanggalArtikel)
      ..writeByte(5)
      ..write(obj.disimpanPada);
  }
}
