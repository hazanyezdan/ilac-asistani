/// Ekran görüntülerini üretir: `ekran_goruntuleri/` klasörüne PNG yazar.
///
/// Çalıştırmak için:
///   flutter test tool/ekran_goruntuleri_test.dart
///
/// Testlerdeki sahte telefon kullanılır (kamera görüntüsü yerine siyah
/// alan çıkar). Yazıların okunur çıkması için Flutter'ın Roboto ve Material
/// simge yazı tipleri yüklenir.
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test/senaryolar/ortak.dart';
import '../test/senaryolar/sahte_telefon.dart';

/// Flutter SDK'daki yazı tipi dosyalarını yükler.
Future<void> yaziTipleriniYukle() async {
  final flutterKoku = File(Platform.resolvedExecutable)
      .parent
      .parent
      .parent
      .parent
      .parent
      .parent
      .path;
  final klasor = '$flutterKoku/bin/cache/artifacts/material_fonts';
  Future<ByteData> oku(String ad) async =>
      ByteData.sublistView(await File('$klasor/$ad').readAsBytes());
  final roboto = FontLoader('Roboto')
    ..addFont(oku('Roboto-Regular.ttf'))
    ..addFont(oku('Roboto-Medium.ttf'))
    ..addFont(oku('Roboto-Bold.ttf'));
  await roboto.load();
  final simgeler = FontLoader('MaterialIcons')
    ..addFont(oku('MaterialIcons-Regular.otf'));
  await simgeler.load();
}

/// En üstteki ekranın görüntüsünü `ekran_goruntuleri/<ad>.png` olarak
/// kaydeder.
Future<void> kaydet(WidgetTester tester, String ad) async {
  await tester.pump();
  RenderObject ro = tester.renderObject(find.byType(Scaffold).last);
  while (!ro.isRepaintBoundary) {
    ro = ro.parent!;
  }
  await tester.runAsync(() async {
    final resim = await (ro as RenderRepaintBoundary).toImage(pixelRatio: 2);
    final veri = await resim.toByteData(format: ui.ImageByteFormat.png);
    final dosya = File('ekran_goruntuleri/$ad.png');
    await dosya.create(recursive: true);
    await dosya.writeAsBytes(veri!.buffer.asUint8List());
  });
}

void main() {
  testWidgets('ekran görüntüleri', (tester) async {
    await tester.runAsync(yaziTipleriniYukle);
    hafizayiTemizle();
    final telefon = SahteTelefon(kameraIzni: true);
    await uygulamayiAc(tester, telefon);
    await kutuyuTut(
      tester,
      telefon,
      karekod(coraspinGtin, uzakTarih),
      'Coraspin kutusunu okuttu',
    );
    await kaydet(tester, '01_ana_ekran');

    await bas(tester, telefon, 'Hatırlatma kur');
    await kaydet(tester, '02_hatirlatma_kur');

    await bas(tester, telefon, 'Başka ilaç ekle');
    await kaydet(tester, '03_baska_ilac_bekleniyor');

    await kutuyuTut(
      tester,
      telefon,
      karekod(majezikGtin, uzakTarih),
      'Majezik kutusunu okuttu',
    );
    await kaydet(tester, '04_hatirlatma_kur_iki_ilac');

    await bas(tester, telefon, 'Saat: Sabah 09:00');
    await bas(tester, telefon, 'Hazır saat');
    await bas(tester, telefon, 'Hazır saat');
    await kaydet(tester, '05_hatirlatma_saati');

    await bas(tester, telefon, 'Tamam');
    await kaydet(tester, '06_hatirlatma_kur_aksam');

    await bas(tester, telefon, 'Kaydet', saniye: 3);
    await kaydet(tester, '07_kuruldu');

    await bas(tester, telefon, 'Menü');
    await bas(tester, telefon, 'Hatırlatmalarım');
    await kaydet(tester, '08_hatirlatmalarim');
    await uygulamayiKapat(tester);
  }, variant: android);
}
