/// Senaryo o: birden fazla ilaca tek seferde, aynı saatte hatırlatma kurma.
///
/// "Başka ilaç ekle" ana ekranda yoktur; yalnızca "Hatırlatma kur"
/// ekranında çıkar.
library;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilac_asistani/dugmeler.dart';

import 'ortak.dart';
import 'sahte_telefon.dart';

void main() {
  late SahteTelefon telefon;
  setUp(() {
    hafizayiTemizle();
    telefon = SahteTelefon(kameraIzni: true);
  });

  /// Görünen (ekranda olan) büyük tuşların yazıları.
  List<String> buyukTuslar(WidgetTester tester) => [
    for (final d in tester.widgetList<BuyukDugme>(find.byType(BuyukDugme)))
      d.anlam ?? d.yazi,
  ];

  Future<void> coraspinOkutVeAc(WidgetTester tester) async {
    await uygulamayiAc(tester, telefon);
    await kutuyuTut(
      tester,
      telefon,
      karekod(coraspinGtin, uzakTarih),
      'Coraspin kutusunu okuttu',
    );
    await bas(tester, telefon, 'Hatırlatma kur');
  }

  testWidgets('o1: iki ilaca tek seferde akşam 20:00 hatırlatması', (
    tester,
  ) async {
    await coraspinOkutVeAc(tester);
    expect(
      telefon.dokum.soylenenler.last,
      'Hatırlatma kur ekranı. Coraspin 100 miligram. Saat: Sabah 09:00.',
    );
    await bas(tester, telefon, 'Başka ilaç ekle');
    expect(
      telefon.dokum.soylenenler.last,
      'Eklenecek ilacın kutusunu kameraya tutun. Vazgeçmek için '
      'Hatırlatmaya dön tuşuna basın.',
    );
    // Ana ekranda hâlâ dört büyük tuş var; sol tuş "Hatırlatmaya dön" oldu.
    expect(find.text('Hatırlatmaya dön'), findsOneWidget);
    expect(find.text('Başka ilaç ekle'), findsNothing);
    expect(buyukTuslar(tester), hasLength(4));

    await kutuyuTut(
      tester,
      telefon,
      karekod(majezikGtin, uzakTarih),
      'Majezik kutusunu okuttu',
    );
    expect(
      telefon.dokum.soylenenler.last,
      allOf(
        startsWith('Majezik 100 miligram'),
        contains(
          'Listeye eklendi. Hatırlatma kur ekranı. 2 ilaç: '
          'Coraspin 100 miligram ve Majezik 100 miligram. '
          'Saat: Sabah 09:00.',
        ),
      ),
    );
    expect(find.text('1. Coraspin 100 miligram'), findsOneWidget);
    expect(find.text('2. Majezik 100 miligram'), findsOneWidget);

    await bas(tester, telefon, 'Saat: Sabah 09:00');
    await bas(tester, telefon, 'Hazır saat');
    await bas(tester, telefon, 'Hazır saat');
    await bas(tester, telefon, 'Tamam');
    expect(
      telefon.dokum.soylenenler.last,
      'Hatırlatma kur ekranı. Saat: Akşam 20:00.',
    );
    await bas(tester, telefon, 'Kaydet', saniye: 3);
    expect(
      telefon.dokum.soylenenler.last,
      startsWith(
        "2 hatırlatma kuruldu. Her gün 20:00'de: Coraspin 100 miligram ve "
        'Majezik 100 miligram.',
      ),
    );
    final anaBildirimler = telefon.bildirimler.values
        .where((b) => b.id % 10 == 0)
        .toList();
    expect(anaBildirimler, hasLength(2));
    expect(anaBildirimler.map((b) => b.saat).toSet(), {'20:00'});
    expect(find.text('Hatırlatma kur'), findsOneWidget);
    expect(find.text('Hatırlatmaya dön'), findsNothing);
    expect(
      await hatirlatmalardaVar(tester, telefon, 'Majezik 100 miligram'),
      isTrue,
    );
    expect(
      await hatirlatmalardaVar(tester, telefon, 'Coraspin 100 miligram'),
      isTrue,
    );
    expect(telefon.dinlemeSayisi, 0, reason: 'mikrofon açılmamalı');
    telefon.dokum.kaydet('o1', 'o1. İki ilaca tek seferde hatırlatma');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('o2: aynı kutu ikinci kez eklenmez; son eklenen çıkarılır; '
      'Geri hiçbir şey kurmaz', (tester) async {
    await coraspinOkutVeAc(tester);
    await bas(tester, telefon, 'Başka ilaç ekle');
    await kutuyuTut(
      tester,
      telefon,
      karekod(coraspinGtin, DateTime(2027, 6, 30)),
      'aynı ilacın başka bir kutusunu okuttu',
    );
    expect(
      telefon.dokum.soylenenler.last,
      contains(
        'Bu ilaç zaten listede. Hatırlatma kur ekranı. '
        'Coraspin 100 miligram.',
      ),
    );
    expect(find.text('Son ekleneni çıkar'), findsNothing);

    await bas(tester, telefon, 'Başka ilaç ekle');
    await kutuyuTut(
      tester,
      telefon,
      karekod(majezikGtin, uzakTarih),
      'Majezik kutusunu okuttu',
    );
    await bas(tester, telefon, 'Son ekleneni çıkar');
    expect(
      telefon.dokum.soylenenler.last,
      'Majezik 100 miligram çıkarıldı. Coraspin 100 miligram.',
    );
    expect(find.text('Son ekleneni çıkar'), findsNothing);
    await bas(tester, telefon, 'Geri');
    expect(telefon.dokum.soylenenler.last, 'Hatırlatma kurulmadı.');
    expect(telefon.bildirimler, isEmpty);
    expect(
      await hatirlatmalardaVar(tester, telefon, 'Hatırlatmalarım (0)'),
      isTrue,
    );
    telefon.dokum.kaydet('o2', 'o2. Aynı kutu, çıkarma ve vazgeçme');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('o3: "Hatırlatmaya dön" kutu eklemeden listeye döner', (
    tester,
  ) async {
    await coraspinOkutVeAc(tester);
    await bas(tester, telefon, 'Başka ilaç ekle');
    await bas(tester, telefon, 'Hatırlatmaya dön');
    expect(
      telefon.dokum.soylenenler.last,
      'Hatırlatma kur ekranı. Coraspin 100 miligram. Saat: Sabah 09:00.',
    );
    await bas(tester, telefon, 'Kaydet', saniye: 3);
    expect(
      telefon.dokum.soylenenler.last,
      startsWith("Hatırlatma kuruldu. Her gün 09:00'da."),
    );
    telefon.dokum.kaydet('o3', 'o3. Eklemeden dönmek');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('o4: Hatırlatma kur ekranında en fazla dört büyük tuş; Geri '
      'sol üstte, Kaydet en altta', (tester) async {
    await coraspinOkutVeAc(tester);
    expect(buyukTuslar(tester), [
      'Saat: Sabah 09:00',
      'Başka ilaç ekle',
      'Kaydet',
    ]);
    await bas(tester, telefon, 'Başka ilaç ekle');
    await kutuyuTut(
      tester,
      telefon,
      karekod(majezikGtin, uzakTarih),
      'Majezik kutusunu okuttu',
    );
    expect(buyukTuslar(tester), hasLength(4));
    final geri = tester.getCenter(find.text('Geri'));
    final kaydet = tester.getCenter(find.text('Kaydet'));
    final ekran = tester.getSize(find.byType(Scaffold).last);
    expect(geri.dx, lessThan(ekran.width / 3));
    expect(geri.dy, lessThan(100));
    expect(kaydet.dy, greaterThan(ekran.height * 0.75));
    // Ekranın adı köşe tuşlarının altında, kesilmeden yazılır.
    final baslik = tester.getRect(find.text('Hatırlatma kur'));
    expect(baslik.top, greaterThan(tester.getRect(find.text('Geri')).bottom));
    expect(baslik.left, greaterThanOrEqualTo(0));
    expect(baslik.right, lessThanOrEqualTo(ekran.width));
    expect(
      tester
          .renderObject<RenderParagraph>(find.text('Hatırlatma kur'))
          .didExceedMaxLines,
      isFalse,
    );
    telefon.dokum
      ..olay('Hatırlatma kur ekranında büyük tuşlar: ${buyukTuslar(tester)}')
      ..kaydet('o4', 'o4. Hatırlatma kur ekranının düzeni');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('o5: sesli komutla "başka ilaç ekle", sonra saati söylemek', (
    tester,
  ) async {
    await uygulamayiAc(tester, telefon);
    await kutuyuTut(
      tester,
      telefon,
      karekod(coraspinGtin, uzakTarih),
      'Coraspin kutusunu okuttu',
    );
    telefon.soylenecekler.add('başka ilaç ekle');
    await bas(tester, telefon, 'Sesli komut ver', saniye: 5);
    expect(
      telefon.dokum.soylenenler.last,
      'Eklenecek ilacın kutusunu kameraya tutun. Bitince Sesli komut ver '
      'tuşuna basıp saati söyleyin.',
    );
    final dinleme = telefon.dinlemeSayisi;
    await kutuyuTut(
      tester,
      telefon,
      karekod(majezikGtin, uzakTarih),
      'Majezik kutusunu okuttu',
    );
    expect(
      telefon.dokum.soylenenler.last,
      contains(
        'Listeye eklendi. 2 ilaç: Coraspin 100 miligram ve Majezik '
        '100 miligram.',
      ),
    );
    expect(telefon.dinlemeSayisi, dinleme, reason: 'mikrofon kendi açılmaz');
    telefon.soylenecekler.addAll(['her gün akşam sekizde hatırlat', 'evet']);
    await bas(tester, telefon, 'Sesli komut ver', saniye: 30);
    expect(
      telefon.dokum.soylenenler,
      contains(
        "Coraspin 100 miligram ve Majezik 100 miligram için her gün akşam "
        "20:00'de hatırlatma kurulsun mu?",
      ),
    );
    expect(telefon.dokum.soylenenler.last, startsWith('2 hatırlatma kuruldu.'));
    telefon.dokum.kaydet('o5', 'o5. Sesli komutla birden fazla ilaç');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('o6: "okuttuğum ilaçların hepsi için akşam sekizde hatırlat"', (
    tester,
  ) async {
    await uygulamayiAc(tester, telefon);
    await kutuyuTut(
      tester,
      telefon,
      karekod(coraspinGtin, uzakTarih),
      'Coraspin kutusunu okuttu',
    );
    await kutuyuTut(
      tester,
      telefon,
      karekod(majezikGtin, uzakTarih),
      'Majezik kutusunu okuttu',
    );
    telefon.soylenecekler.addAll([
      'okuttuğum ilaçların hepsi için akşam sekizde hatırlat',
      'evet',
    ]);
    await bas(tester, telefon, 'Sesli komut ver', saniye: 30);
    expect(
      telefon.dokum.soylenenler.last,
      startsWith(
        "2 hatırlatma kuruldu. Her gün 20:00'de: Coraspin 100 miligram ve "
        'Majezik 100 miligram.',
      ),
    );
    telefon.dokum.kaydet('o6', 'o6. "Hepsi için" sesli komutu');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('o7: listedeki bir ilacın o saatte zaten hatırlatması varsa '
      'söylenir', (tester) async {
    await tester.runAsync(() => hatirlatmaEkle(saat: 9, dakika: 0));
    await coraspinOkutVeAc(tester);
    await bas(tester, telefon, 'Başka ilaç ekle');
    await kutuyuTut(
      tester,
      telefon,
      karekod(majezikGtin, uzakTarih),
      'Majezik kutusunu okuttu',
    );
    await bas(tester, telefon, 'Kaydet', saniye: 3);
    expect(
      telefon.dokum.soylenenler.last,
      startsWith(
        "1 hatırlatma kuruldu. Her gün 09:00'da: Majezik 100 miligram. "
        "Coraspin 100 miligram için 09:00'da zaten bir hatırlatma vardı.",
      ),
    );
    telefon.dokum.kaydet('o7', 'o7. Zaten kurulu olan ilaç');
    await uygulamayiKapat(tester);
  }, variant: android);
}
