import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mitigasi/helpers/hive_helper.dart';
import 'package:mitigasi/helpers/pengaturan_helper.dart';
import 'package:mitigasi/models/mitigation_model.dart';
import 'package:mitigasi/screens/features/pengaturan_bacaan_page.dart';

MitigationModel contohArtikel(int id) => MitigationModel(
  id: id,
  type: 'article',
  title: 'Artikel uji $id',
  category: 'Edukasi',
  content: 'Teks contoh untuk pengujian penyimpanan lokal.',
  createdAt: DateTime(2026, 1, 1),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Hive: create, read, update, delete dan buka box kembali', () async {
    final direktori = await Directory.systemTemp.createTemp('mitigasi_hive_');
    final helper = HiveHelper.instance;
    try {
      await helper.init(direktoriUji: direktori.path);
      await helper.simpanArtikel(contohArtikel(1));
      await helper.simpanArtikel(contohArtikel(2));
      expect(helper.ambilSemua().length, 2);
      expect(helper.ambilArtikel('1')?.judul, 'Artikel uji 1');

      await helper.simpanArtikel(MitigationModel(
        id: 1,
        type: 'article',
        title: 'Judul diperbarui',
        createdAt: DateTime(2026, 1, 2),
        content: 'Isi artikel uji terbaru.',
      ));
      expect(helper.ambilSemua().length, 2);
      expect(helper.ambilArtikel('1')?.judul, 'Judul diperbarui');

      // Tutup Hive dan buka lagi dari file yang sama.
      await Hive.close();
      await helper.init(direktoriUji: direktori.path);
      expect(helper.ambilSemua().length, 2);
      expect(helper.ambilArtikel('1')?.isiArtikel, 'Isi artikel uji terbaru.');

      await helper.hapusArtikel('1');
      await Hive.close();
      await helper.init(direktoriUji: direktori.path);
      expect(helper.ambilArtikel('1'), isNull);
      expect(helper.ambilArtikel('2'), isNotNull);
    } finally {
      await Hive.close();
      await direktori.delete(recursive: true);
    }
  });

  test('SharedPreferences: simpan, muat ulang dan reset hanya key bacaan', () async {
    SharedPreferences.setMockInitialValues({'key_lain': 'jangan dihapus'});
    final helper = PengaturanHelper.instance;
    await helper.init();
    expect(helper.teksBesar.value, false);
    await helper.simpanTeksBesar(true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    expect(prefs.getBool(PengaturanHelper.keyTeksBesar), true);
    await helper.init();
    expect(helper.teksBesar.value, true);
    await helper.reset();
    expect(helper.teksBesar.value, false);
    expect(prefs.containsKey(PengaturanHelper.keyTeksBesar), false);
    expect(prefs.getString('key_lain'), 'jangan dihapus');
  });

  testWidgets('Pilihan teks besar diterapkan dan disimpan di halaman pengaturan',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final helper = PengaturanHelper.instance;
    await helper.init();
    await tester.pumpWidget(const MaterialApp(home: PengaturanBacaanPage()));
    expect(find.text('Normal — 100%'), findsOneWidget);
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(find.text('Aktif — 125%'), findsOneWidget);
    expect((await SharedPreferences.getInstance()).getBool(PengaturanHelper.keyTeksBesar), true);
  });
}
