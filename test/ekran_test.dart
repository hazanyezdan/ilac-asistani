import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilac_asistani/ajanda.dart';
import 'package:ilac_asistani/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'yardimci/sahte_platform.dart';

/// Uygulamayı açar ve açılış konuşmalarının bitmesini bekler.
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
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Uygulamayı kapatır (zamanlayıcılar durur).
Future<void> uygulamayiKapat(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  late SahtePlatform platform;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    platform = SahtePlatform(
      kamera: kaliciReddedildi,
      mikrofon: kaliciReddedildi,
    )..kur();
  });

  Future<void> hatirlatmaKaydet() async {
    final ajanda = Ajanda()
      ..ekle(
        saat: 9,
        dakika: 0,
        gtin: '08699546090126',
        ilacAdi: 'CORASPIN 100 MG 30 ENTERIK KAPLI TABLET',
      );
    await AjandaDeposu().kaydet(ajanda);
  }

  testWidgets('hatırlatma listesinde ilacın kısa adı görünür', (tester) async {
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
    final kamera = tester.getRect(find.text('Kamera kapalı'));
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
      final baglam = tester.element(find.text('Kamera kapalı'));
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
  }

  testWidgets('düğmeler en az 72 piksel yüksekliğinde', (tester) async {
    await uygulamayiAc(tester, platform);
    expect(platform.soylenenler, isNotEmpty);
    for (final e in find.byType(ElevatedButton).evaluate()) {
      expect(e.size!.height, greaterThanOrEqualTo(72));
    }
    await uygulamayiKapat(tester);
  }, variant: android);
}
