class Produk {
  final int? id;
  final String nama;
  final int harga;
  final String deskripsi;

  const Produk({
    this.id,
    required this.nama,
    required this.harga,
    this.deskripsi = '',
  });

  factory Produk.fromMap(Map<String, Object?> map) {
    return Produk(
      id: map['id'] as int?,
      nama: map['nama'] as String,
      harga: map['harga'] as int,
      deskripsi: (map['deskripsi'] as String?) ?? '',
    );
  }

  Map<String, Object?> toMap() {
    final map = <String, Object?>{
      'nama': nama,
      'harga': harga,
      'deskripsi': deskripsi,
    };
    if (id != null) map['id'] = id;
    return map;
  }
}
