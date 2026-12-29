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

/// Ekrandaki listenin kaydırıcısı (yoksa son kaydırılabilir alan).
Finder listeKaydirici() {
  final liste = find.descendant(
    of: find.byType(ListView),
    matching: find.byType(Scrollable),
  );
  return liste.evaluate().isNotEmpty
      ? liste.first
      : find.byType(Scrollable).last;
}

/// Görünür olana kadar kaydırıp düğmeye basar.
Future<void> bas(WidgetTester tester, String yazi) async {
  final bulucu = find.text(yazi);
  if (bulucu.evaluate().isEmpty) {
    // Liste tembel kurulur; ekranın dışındaki düğmeye kaydırarak ulaşılır.
    await tester.scrollUntilVisible(bulucu, 200, scrollable: listeKaydirici());
  }
  await tester.ensureVisible(bulucu);
  await tester.pump();
  await tester.tap(bulucu);
  await bekle(tester);
}

/// Sol üst köşedeki Menü'yü açıp içindeki tuşa basar.
Future<void> menudenAc(WidgetTester tester, String yazi) async {
  await bas(tester, 'Menü');
  await bas(tester, yazi);
}

/// Menü > Hatırlatmalarım > [saat]'teki hatırlatmanın ekranını açar.
Future<void> hatirlatmayiAc(WidgetTester tester, String saat) async {
  await menudenAc(tester, 'Hatırlatmalarım');
  await tester.tap(find.textContaining(saat).first);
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
      await menudenAc(tester, 'Hatırlatmalarım');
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
      // Tuşlar durum yazısının altında; hiçbiri onu örtmez.
      final aldim = tester.getRect(find.text('Aldım'));
      expect(aldim.top, greaterThanOrEqualTo(durumAlani.bottom));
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
        // Yazı çok büyükse tuşlar kaydırılır; sonuna kadar kaydırınca da
        // taşma olmaz.
        if (find.byType(ListView).evaluate().isNotEmpty) {
          await tester.drag(find.byType(ListView), const Offset(0, -3000));
          await tester.pump();
        }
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
        expect(find.text('Hatırlatma kur'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.drag(find.byType(ListView), const Offset(0, -3000));
        await tester.pump();
        expect(tester.takeException(), isNull);
        await tester.drag(find.byType(ListView), const Offset(0, 3000));
        await tester.pump();
        await bas(tester, 'Saat: Sabah 09:00');
        expect(find.text('Hatırlatma saati'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.drag(find.byType(ListView), const Offset(0, -3000));
        await tester.pump();
        expect(tester.takeException(), isNull);
        await uygulamayiKapat(tester);
      }, variant: android);
    }

    testWidgets('ana ekranda dört büyük tuş, hep aynı yerde, en az 72 piksel', (
      tester,
    ) async {
      await uygulamayiAc(tester, platform);
      Rect dugme(String yazi) => tester.getRect(
        find.ancestor(
          of: find.text(yazi),
          matching: find.byType(ElevatedButton),
        ),
      );
      // "Kamerayı aç" kameranın yerinde durur; kamera açılınca kalkar.
      final buyukler = find
          .byType(ElevatedButton)
          .evaluate()
          .where(
            (e) => find
                .descendant(
                  of: find.byWidget(e.widget),
                  matching: find.text('Kamerayı aç'),
                )
                .evaluate()
                .isEmpty,
          )
          .toList();
      expect(buyukler, hasLength(4));
      for (final e in buyukler) {
        expect(e.size!.height, greaterThanOrEqualTo(72));
      }
      final kur = dugme('Hatırlatma kur');
      final aldim = dugme('Aldım');
      final tekrar = dugme('Tekrar söyle');
      final sesli = dugme('Sesli komut ver');
      // [Hatırlatma kur][Aldım] yan yana, altında Tekrar söyle, en altta
      // Sesli komut ver.
      expect(kur.top, aldim.top);
      expect(kur.left, lessThan(aldim.left));
      expect(tekrar.top, greaterThan(aldim.bottom));
      expect(sesli.top, greaterThan(tekrar.bottom));
      expect(sesli.bottom, greaterThan(760 - 120));
      // Köşeler: Menü sol üstte, Yardım sağ üstte.
      final menu = tester.getRect(find.text('Menü'));
      final yardim = tester.getRect(find.text('Yardım'));
      expect(menu.left, lessThan(60));
      expect(menu.top, lessThan(80));
      expect(yardim.right, greaterThan(300));
      expect(yardim.top, lessThan(80));
      await uygulamayiKapat(tester);
    }, variant: android);

    testWidgets('alt ekranlarda da Geri sol üstte, ana işlem en altta', (
      tester,
    ) async {
      await tester.runAsync(hatirlatmaKaydet);
      await uygulamayiAc(tester, platform);
      tester
          .state<TaramaEkraniState>(find.byType(TaramaEkrani))
          .karekodOkundu(coraspinKarekodu);
      await bekle(tester);
      void kontrol(String? anaIslem) {
        final geri = tester.getRect(find.text('Geri'));
        expect(geri.left, lessThan(60));
        expect(geri.top, lessThan(80));
        final yardim = tester.getRect(find.text('Yardım'));
        expect(yardim.right, greaterThan(300));
        expect(yardim.top, lessThan(80));
        final buyukler = find.byType(ElevatedButton).evaluate().toList();
        expect(buyukler.length, lessThanOrEqualTo(4));
        if (anaIslem != null) {
          final alt = tester.getRect(
            find.ancestor(
              of: find.text(anaIslem),
              matching: find.byType(ElevatedButton),
            ),
          );
          for (final e in buyukler) {
            final r = tester.getRect(find.byWidget(e.widget));
            expect(alt.top, greaterThanOrEqualTo(r.top));
          }
          expect(alt.bottom, greaterThan(760 - 120));
        }
      }

      await bas(tester, 'Hatırlatma kur');
      kontrol('Kaydet');
      await bas(tester, 'Geri');
      await bas(tester, 'Menü');
      kontrol(null);
      await bas(tester, 'Hatırlatmalarım');
      kontrol('Hepsini oku');
      await tester.tap(find.textContaining('09:00').first);
      await bekle(tester);
      kontrol('Not ekle');
      await bas(tester, 'Not ekle');
      kontrol('Kaydet');
      await bas(tester, 'Geri');
      await bas(tester, 'Geri');
      await bas(tester, 'Geri');
      await bas(tester, 'Ayarlar');
      kontrol(null);
      await bas(tester, 'Ses ve dokunma');
      kontrol(null);
      await uygulamayiKapat(tester);
    }, variant: android);

    testWidgets(
      'yazı çok büyükse tuşlar aynı sırayla kaydırılır, Sesli komut ver en sonda',
      (tester) async {
        await uygulamayiAc(tester, platform, yaziOlcegi: 2);
        final liste = find.byType(ListView);
        await tester.scrollUntilVisible(
          find.text('Hatırlatma kur'),
          200,
          scrollable: listeKaydirici(),
        );
        expect(
          find.descendant(of: liste, matching: find.text('Hatırlatma kur')),
          findsOneWidget,
        );
        await tester.scrollUntilVisible(
          find.text('Sesli komut ver'),
          200,
          scrollable: listeKaydirici(),
        );
        expect(
          tester.getRect(find.text('Sesli komut ver')).top,
          greaterThan(tester.getRect(find.text('Tekrar söyle')).bottom),
        );
        // Başlık köşe tuşlarının arasında görünür kalır.
        expect(
          tester.getSize(find.text('İlaç Asistanı')).width,
          greaterThan(0),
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
      await menudenAc(tester, 'Ayarlar');
      await bas(tester, 'Ses ve dokunma');
      final ayar = find.ancestor(
        of: find.text('Ekrana iki kez dokununca dinle'),
        matching: find.byType(MergeSemantics),
      );
      expect(
        find.descendant(of: ayar, matching: find.text('Şu an: Kapalı')),
        findsOneWidget,
      );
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
      await bas(tester, 'Saat: Sabah 09:00');
      expect(find.text('09:00'), findsOneWidget);

      // Hazır saat sırayla öğle ve akşam saatini seçer.
      await bas(tester, 'Hazır saat');
      expect(find.text('12:00'), findsOneWidget);
      await bas(tester, 'Hazır saat');
      expect(find.text('20:00'), findsOneWidget);
      expect(platform.soylenenler.last, 'Akşam 20:00');

      await bas(tester, 'Daha geç');
      await bas(tester, 'Daha geç');
      expect(find.text('20:30'), findsOneWidget);
      expect(platform.soylenenler.last, 'Akşam 20:30');
      await bas(tester, 'Daha erken');
      await bas(tester, 'Daha erken');
      expect(find.text('20:00'), findsOneWidget);

      await bas(tester, 'Tamam');
      expect(find.text('Hatırlatma saati'), findsNothing);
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

    testWidgets('"Geri" hatırlatma kurmaz', (tester) async {
      await uygulamayiAc(tester, platform);
      tester
          .state<TaramaEkraniState>(find.byType(TaramaEkrani))
          .karekodOkundu(coraspinKarekodu);
      await bekle(tester);
      await bas(tester, 'Hatırlatma kur');
      await bas(tester, 'Geri');
      await bekle(tester);
      expect(platform.soylenenler.last, 'Hatırlatma kurulmadı.');
      final ajanda = await tester.runAsync(() => AjandaDeposu().yukle());
      expect(ajanda!.bosMu, isTrue);
      await uygulamayiKapat(tester);
    }, variant: android);

    testWidgets('"Hatırlatmalarım" ajandayı okur', (tester) async {
      await tester.runAsync(hatirlatmaKaydet);
      await uygulamayiAc(tester, platform);
      await menudenAc(tester, 'Hatırlatmalarım');
      expect(platform.soylenenler.last, startsWith('Hatırlatmalarım ekranı.'));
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
      await menudenAc(tester, 'Bugün ilacımı aldım mı?');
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
      // Dinleme sürerken Menü > Hatırlatmalarım > satır > "Sil"e basılır:
      // sesli akış biter, ama silme penceresi açık kalır.
      await hatirlatmayiAc(tester, '09:00');
      await bas(tester, 'Sil');
      expect(find.text('Hayır'), findsOneWidget);
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      await tester.tap(find.text('Hayır'));
      await bekle(tester, adim: 30);
      expect(platform.soylenenler.last, 'Tamam, silmedim.');
      for (var i = 0; i < 3; i++) {
        await bas(tester, 'Geri');
      }
      expect(find.text('Sesli komut ver'), findsOneWidget);
      // Kamera yeni kodları okumaya devam edebilmeli.
      expect(durum.mesgulMu, isFalse);
      await uygulamayiKapat(tester);
    }, variant: android);

    testWidgets('"Sil" ekranda Evet/Hayır sorar, sonra "Geri al" sunar', (
      tester,
    ) async {
      await tester.runAsync(hatirlatmaKaydet);
      await uygulamayiAc(tester, platform);
      await hatirlatmayiAc(tester, '09:00');
      await bas(tester, 'Sil');
      expect(find.text('Evet'), findsOneWidget);
      expect(platform.dinlemeSayisi, 0);
      await tester.tap(find.text('Evet'));
      await bekle(tester, adim: 30);
      expect(platform.soylenenler.last, startsWith('Hatırlatma silindi.'));
      expect(platform.soylenenler.last, contains('Geri al tuşuna basın'));
      expect(find.text('Geri al'), findsOneWidget);
      await bas(tester, 'Geri al');
      await bekle(tester, adim: 30);
      expect(platform.soylenenler.last, startsWith('Geri alındı.'));
      expect(find.textContaining('Coraspin 100 miligram'), findsOneWidget);
      final ajanda = await tester.runAsync(() => AjandaDeposu().yukle());
      expect(ajanda!.adet, 1);
      await uygulamayiKapat(tester);
    }, variant: android);
  });
}
