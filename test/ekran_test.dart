import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilac_asistani/ajanda.dart';
import 'package:ilac_asistani/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'yardimci/sahte_platform.dart';

/// Coraspin 100 mg karekodu (son kullanma: Aralık 2027).
const coraspinKarekodu = '0108699546090126172712311010AB12';

/// Uygulamayı açar ve açılışın bitmesini bekler.
Future<void> uygulamayiAc(
  WidgetTester tester,
  SahtePlatform platform, {
  double yaziOlcegi = 1,
  Size ekran = const Size(360, 760),
}) async {
  tester.view.physicalSize = ekran * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  platform.kur();
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(
        size: ekran,
        textScaler: TextScaler.linear(yaziOlcegi),
      ),
      child: const IlacAsistaniApp(),
    ),
  );
  await bekle(tester);
}

/// Sahte zamanı ilerletir; konuşmalar ve sayfa geçişleri biter.
Future<void> bekle(WidgetTester tester, {int adim = 20}) async {
  for (var i = 0; i < adim; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Uygulamayı kapatır (zamanlayıcılar durur).
Future<void> uygulamayiKapat(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

/// Görünür olana kadar kaydırıp düğmeye basar.
Future<void> bas(WidgetTester tester, String yazi) async {
  final bulucu = find.text(yazi);
  if (bulucu.evaluate().isEmpty) {
    // Liste tembel kurulur; ekranın dışındaki düğmeye kaydırarak ulaşılır.
    await tester.scrollUntilVisible(
      bulucu,
      200,
      scrollable: find.byType(Scrollable).last,
    );
  }
  await tester.ensureVisible(bulucu);
  await tester.pump();
  await tester.tap(bulucu);
  await bekle(tester);
}

/// Hatırlatma kaydeder ve numarasını döner.
Future<int> hatirlatmaKaydet() async {
  final ajanda = Ajanda();
  final sonuc = ajanda.ekle(
    saat: 9,
    dakika: 0,
    gtin: '08699546090126',
    ilacAdi: 'CORASPIN 100 MG 30 ENTERIK KAPLI TABLET',
  );
  await AjandaDeposu().kaydet(ajanda);
  return sonuc.hatirlatma.id;
}

void main() {
  late SahtePlatform platform;

  setUp(() {
    SharedPreferences.setMockInitialValues({...eskiTestlerinOnAyari});
    platform = SahtePlatform();
  });

  group('Ekran düzeni', () {
    testWidgets('hatırlatma listesinde ilacın kısa adı görünür', (
      tester,
    ) async {
      await tester.runAsync(hatirlatmaKaydet);
      await uygulamayiAc(tester, platform);
      await tester.scrollUntilVisible(
        find.textContaining('Coraspin 100 miligram'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.textContaining('Coraspin 100 miligram'), findsOneWidget);
      expect(find.textContaining('ENTERIK'), findsNothing);
      await uygulamayiKapat(tester);
    }, variant: android);

    testWidgets('durum yazısı kameranın altında, tamamen görünür', (
      tester,
    ) async {
      await tester.runAsync(hatirlatmaKaydet);
      await uygulamayiAc(tester, platform);
      final kamera = tester.getRect(find.text('Kamerayı aç'));
      final durum = find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.label == 'Son durum',
      );
      final durumAlani = tester.getRect(durum);
      expect(durumAlani.top, greaterThan(kamera.bottom));
      // Alttaki liste kaydırılınca da durum yazısı yerinde kalır.
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pump();
      expect(tester.getRect(durum), durumAlani);
      await uygulamayiKapat(tester);
    }, variant: android);

    for (final olcek in [1.0, 1.5, 2.0]) {
      testWidgets('yazı büyütme $olcek iken ekran taşmaz', (tester) async {
        await tester.runAsync(hatirlatmaKaydet);
        await uygulamayiAc(tester, platform, yaziOlcegi: olcek);
        final baglam = tester.element(find.text('Kamerayı aç'));
        expect(
          MediaQuery.textScalerOf(baglam).scale(10),
          closeTo(10 * olcek, .01),
        );
        expect(tester.takeException(), isNull);
        // Listenin sonuna kadar kaydırınca da taşma olmaz.
        await tester.drag(find.byType(ListView), const Offset(0, -3000));
        await tester.pump();
        expect(tester.takeException(), isNull);
        await uygulamayiKapat(tester);
      }, variant: android);

      testWidgets('saat seçme ekranı yazı büyütme $olcek iken taşmaz', (
        tester,
      ) async {
        await uygulamayiAc(tester, platform, yaziOlcegi: olcek);
        final durum = tester.state<TaramaEkraniState>(
          find.byType(TaramaEkrani),
        );
        durum.karekodOkundu(coraspinKarekodu);
        await bekle(tester);
        await bas(tester, 'Hatırlatma kur');
        expect(find.text('Hatırlatma saati'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.drag(find.byType(ListView), const Offset(0, -3000));
        await tester.pump();
        expect(tester.takeException(), isNull);
        await uygulamayiKapat(tester);
      }, variant: android);
    }

    testWidgets('sık kullanılan tuşlar üstte sabit, düğmeler en az 72 piksel', (
      tester,
    ) async {
      await uygulamayiAc(tester, platform);
      Rect dugme(String yazi) => tester.getRect(
        find.ancestor(
          of: find.text(yazi),
          matching: find.byType(ElevatedButton),
        ),
      );
      final serit = [
        'Hatırlatma kur',
        'Aldım',
        'Tekrar söyle',
      ].map(dugme).toList();
      // Üçü de kaydırılan listenin dışında, durum yazısının hemen altında.
      for (final y in ['Hatırlatma kur', 'Aldım', 'Tekrar söyle']) {
        expect(
          find.descendant(of: find.byType(ListView), matching: find.text(y)),
          findsNothing,
        );
      }
      expect(serit[1].top, serit[2].top);
      expect(serit[1].top, greaterThan(serit[0].bottom));
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pump();
      expect(dugme('Aldım'), serit[1]);
      for (final e in find.byType(ElevatedButton).evaluate()) {
        expect(e.size!.height, greaterThanOrEqualTo(72));
      }
      await uygulamayiKapat(tester);
    }, variant: android);

    testWidgets(
      'yazı çok büyükse sık kullanılan tuşlar listenin başına geçer',
      (tester) async {
        await uygulamayiAc(tester, platform, yaziOlcegi: 2);
        final liste = find.byType(ListView);
        expect(
          find.descendant(of: liste, matching: find.text('Hatırlatma kur')),
          findsOneWidget,
        );
        await uygulamayiKapat(tester);
      },
      variant: android,
    );
  });

  group('Kendiliğinden konuşma ve mikrofon', () {
    testWidgets('açılışta yalnızca "İlaç Asistanı hazır." der, izin istemez', (
      tester,
    ) async {
      platform = SahtePlatform(
        kamera: izinReddedildi,
        mikrofon: izinReddedildi,
      );
      await uygulamayiAc(tester, platform);
      expect(platform.soylenenler, ['İlaç Asistanı hazır.']);
      expect(platform.istenenIzinler, isEmpty);
      expect(platform.dinlemeSayisi, 0);
      expect(find.text('Kamerayı aç'), findsOneWidget);
      await uygulamayiKapat(tester);
    }, variant: android);

    testWidgets('kamera izni yalnızca "Kamerayı aç" düğmesiyle istenir', (
      tester,
    ) async {
      platform = SahtePlatform(
        kamera: izinReddedildi,
        istenincekiKamera: izinReddedildi,
      );
      await uygulamayiAc(tester, platform);
      await bas(tester, 'Kamerayı aç');
      expect(platform.istenenIzinler, [kameraIzni]);
      expect(platform.soylenenler.last, startsWith('Kamera izni verilmedi.'));
      expect(platform.dinlemeSayisi, 0);
      await uygulamayiKapat(tester);
    }, variant: android);

    testWidgets('ilaç okutulunca adı ve tarihi söylenir, soru sorulmaz', (
      tester,
    ) async {
      await uygulamayiAc(tester, platform);
      tester
          .state<TaramaEkraniState>(find.byType(TaramaEkrani))
          .karekodOkundu(coraspinKarekodu);
      await bekle(tester, adim: 50);
      final son = platform.soylenenler.last;
      expect(son, contains('Coraspin 100 miligram'));
      expect(son, contains('2027'));
      expect(
        platform.soylenenler.where((m) => m.contains('ister misiniz')),
        isEmpty,
      );
      expect(platform.dinlemeSayisi, 0);
      await uygulamayiKapat(tester);
    }, variant: android);

    testWidgets('ekrana iki kez dokunma varsayılan olarak dinlemez', (
      tester,
    ) async {
      await uygulamayiAc(tester, platform);
      final durum = find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.label == 'Son durum',
      );
      await tester.tap(durum);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(durum);
      await bekle(tester);
      expect(platform.dinlemeSayisi, 0);
      await tester.scrollUntilVisible(
        find.text('Ekrana iki kez dokununca dinle'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Şu an: Kapalı'), findsWidgets);
      await uygulamayiKapat(tester);
    }, variant: android);

    testWidgets('mikrofon yalnızca "Sesli komut ver" ile açılır', (
      tester,
    ) async {
      await uygulamayiAc(tester, platform);
      expect(platform.dinlemeSayisi, 0);
      await bas(tester, 'Sesli komut ver');
      expect(platform.dinlemeSayisi, 1);
      // Kimse konuşmazsa dinleme kendiliğinden kapanır.
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(
        platform.soylenenler.last,
        'Sizi duyamadım, tekrar dener misiniz?',
      );
      await uygulamayiKapat(tester);
    }, variant: android);

    testWidgets('mikrofon izni ilk "Sesli komut ver"e basışta istenir', (
      tester,
    ) async {
      platform = SahtePlatform(mikrofon: izinReddedildi);
      await uygulamayiAc(tester, platform);
      expect(platform.istenenIzinler, isEmpty);
      await bas(tester, 'Sesli komut ver');
      expect(platform.istenenIzinler, [mikrofonIzni]);
      expect(platform.dinlemeSayisi, 1);
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      await uygulamayiKapat(tester);
    }, variant: android);
  });

  group('Tuşlar', () {
    testWidgets('ilaç okutulmadan "Hatırlatma kur" uyarır', (tester) async {
      await uygulamayiAc(tester, platform);
      await bas(tester, 'Hatırlatma kur');
      expect(platform.soylenenler.last, 'Önce ilacın karekodunu okutun.');
      expect(find.text('Hatırlatma saati'), findsNothing);
      await uygulamayiKapat(tester);
    }, variant: android);

    testWidgets('"Hatırlatma kur" ile saat tuşlarla seçilip kaydedilir', (
      tester,
    ) async {
      await uygulamayiAc(tester, platform);
      tester
          .state<TaramaEkraniState>(find.byType(TaramaEkrani))
          .karekodOkundu(coraspinKarekodu);
      await bekle(tester);
      await bas(tester, 'Hatırlatma kur');
      expect(find.text('09:00'), findsOneWidget);

      await bas(tester, 'Akşam 20:00');
      expect(find.text('20:00'), findsOneWidget);
      expect(platform.soylenenler.last, 'Akşam 20:00');

      await bas(tester, 'Saat +');
      await bas(tester, 'Dakika +');
      expect(find.text('21:05'), findsOneWidget);
      expect(platform.soylenenler.last, 'Akşam 21:05');
      await bas(tester, 'Saat –');
      await bas(tester, 'Dakika –');
      expect(find.text('20:00'), findsOneWidget);

      await bas(tester, 'Kaydet');
      await bekle(tester, adim: 30);
      expect(find.text('Hatırlatma saati'), findsNothing);
      expect(platform.soylenenler.last, startsWith('Hatırlatma kuruldu.'));
      expect(platform.kurulanBildirimler, isNotEmpty);
      expect(platform.dinlemeSayisi, 0);
      final ajanda = await tester.runAsync(() => AjandaDeposu().yukle());
      expect(ajanda!.sirali.single.saatYazisi, '20:00');
      await uygulamayiKapat(tester);
    }, variant: android);

    testWidgets('"Vazgeç" hatırlatma kurmaz', (tester) async {
      await uygulamayiAc(tester, platform);
      tester
          .state<TaramaEkraniState>(find.byType(TaramaEkrani))
          .karekodOkundu(coraspinKarekodu);
      await bekle(tester);
      await bas(tester, 'Hatırlatma kur');
      await bas(tester, 'Vazgeç');
      await bekle(tester);
      expect(platform.soylenenler.last, 'Hatırlatma kurulmadı.');
      final ajanda = await tester.runAsync(() => AjandaDeposu().yukle());
      expect(ajanda!.bosMu, isTrue);
      await uygulamayiKapat(tester);
    }, variant: android);

    testWidgets('"Hatırlatmalarım" ajandayı okur', (tester) async {
      await tester.runAsync(hatirlatmaKaydet);
      await uygulamayiAc(tester, platform);
      await bas(tester, 'Hatırlatmalarım');
      expect(platform.soylenenler.last, contains('Coraspin 100 miligram'));
      expect(platform.dinlemeSayisi, 0);
      await uygulamayiKapat(tester);
    }, variant: android);

    testWidgets('"Aldım" kaydeder, "Bugün ilacımı aldım mı?" okur', (
      tester,
    ) async {
      await tester.runAsync(hatirlatmaKaydet);
      await uygulamayiAc(tester, platform);
      await bas(tester, 'Aldım');
      expect(platform.soylenenler.last, startsWith('Kaydedildi.'));
      final kayitlar = await tester.runAsync(
        () => AjandaDeposu().alimKayitlari(),
      );
      expect(kayitlar, hasLength(1));
      await bas(tester, 'Bugün ilacımı aldım mı?');
      expect(platform.soylenenler.last, isNot(startsWith('Kaydedildi.')));
      expect(platform.dinlemeSayisi, 0);
      await uygulamayiKapat(tester);
    }, variant: android);

    testWidgets('bildirime dokununca Aldım ve Ertele görünür, dinlenmez', (
      tester,
    ) async {
      final id = await tester.runAsync(hatirlatmaKaydet);
      platform = SahtePlatform(acilisBildirimi: '{"id":$id}');
      await uygulamayiAc(tester, platform);
      await bekle(tester, adim: 30);
      expect(platform.soylenenler.last, contains('Coraspin 100 miligram'));
      expect(platform.soylenenler.last, contains('Ertele düğmesine basın'));
      expect(find.text('Aldım'), findsOneWidget);
      expect(find.text('Ertele'), findsOneWidget);
      expect(find.text('Hatırlatma kur'), findsNothing);
      expect(platform.dinlemeSayisi, 0);

      await bas(tester, 'Ertele');
      await bekle(tester, adim: 30);
      expect(platform.soylenenler.last, contains('dakika sonra'));
      expect(find.text('Ertele'), findsNothing);
      expect(find.text('Hatırlatma kur'), findsOneWidget);
      await uygulamayiKapat(tester);
    }, variant: android);

    testWidgets('dinlerken başka tuşa basılınca uygulama meşgul kalmaz', (
      tester,
    ) async {
      await tester.runAsync(hatirlatmaKaydet);
      await uygulamayiAc(tester, platform);
      final durum = tester.state<TaramaEkraniState>(find.byType(TaramaEkrani));
      await bas(tester, 'Sesli komut ver');
      expect(platform.dinlemeSayisi, 1);
      // Dinleme sürerken "Sil"e basılır: sesli akış biter, ama silme
      // penceresi açık kalır. İki iş üst üste biner.
      await bas(tester, 'Sil');
      expect(find.text('Hayır'), findsOneWidget);
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      await tester.tap(find.text('Hayır'));
      await bekle(tester, adim: 30);
      expect(platform.soylenenler.last, 'Tamam, silmedim.');
      // Kamera yeni kodları okumaya devam edebilmeli.
      expect(durum.mesgulMu, isFalse);
      await uygulamayiKapat(tester);
    }, variant: android);

    testWidgets('liste satırındaki "Sil" ekranda Evet/Hayır sorar', (
      tester,
    ) async {
      await tester.runAsync(hatirlatmaKaydet);
      await uygulamayiAc(tester, platform);
      await bas(tester, 'Sil');
      expect(find.text('Evet'), findsOneWidget);
      expect(platform.dinlemeSayisi, 0);
      await tester.tap(find.text('Evet'));
      await bekle(tester, adim: 30);
      expect(platform.soylenenler.last, 'Hatırlatma silindi.');
      await uygulamayiKapat(tester);
    }, variant: android);
  });
}
