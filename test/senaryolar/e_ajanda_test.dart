/// Senaryo e: ajanda — listeleme, sesli okuma, silme.
library;

import 'package:flutter_test/flutter_test.dart';

import 'ortak.dart';
import 'sahte_telefon.dart';

void main() {
  late SahteTelefon telefon;
  setUp(() {
    hafizayiTemizle();
    telefon = SahteTelefon();
  });

  Future<void> ikiHatirlatma(WidgetTester tester, {bool ayniSaat = false}) =>
      tester.runAsync(() async {
        await hatirlatmaEkle(saat: 9, dakika: 0);
        await hatirlatmaEkle(
          saat: ayniSaat ? 9 : 21,
          dakika: 0,
          gtin: majezikGtin,
          ad: 'MAJEZIK 100 MG 30 FILM TABLET',
        );
      });

  testWidgets('e1: liste ekranda görünür ve "Hatırlatmalarım" okur', (
    tester,
  ) async {
    await ikiHatirlatma(tester);
    await uygulamayiAc(tester, telefon);
    await bas(tester, telefon, 'Hatırlatmalarım');
    expect(
      telefon.dokum.soylenenler.last,
      "2 hatırlatmanız var. sabah 09:00'da Coraspin 100 miligram. "
      "akşam 21:00'de Majezik 100 miligram.",
    );
    expect(await listedeVar(tester, 'Hatırlatmalarım (2)'), isTrue);
    expect(await listedeVar(tester, '09:00  Coraspin 100 miligram'), isTrue);
    expect(await listedeVar(tester, '21:00  Majezik 100 miligram'), isTrue);
    telefon.dokum.kaydet('e1', 'e1. Ajandayı listeleme ve okuma');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('e2: "ajandamı oku" sesli komutu', (tester) async {
    await ikiHatirlatma(tester);
    await uygulamayiAc(tester, telefon);
    telefon.soylenecekler.add('ajandamı oku');
    await bas(tester, telefon, 'Sesli komut ver', saniye: 5);
    expect(telefon.dokum.soylenenler.last, startsWith('2 hatırlatmanız var.'));
    telefon.dokum.kaydet('e2', 'e2. "Ajandamı oku" sesli komutu');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('e3: listedeki "Sil" düğmesiyle silme', (tester) async {
    await ikiHatirlatma(tester);
    await uygulamayiAc(tester, telefon);
    await bas(tester, telefon, 'Sil');
    expect(find.text('Evet'), findsOneWidget);
    await bas(tester, telefon, 'Evet', saniye: 3);
    expect(telefon.dokum.soylenenler.last, 'Hatırlatma silindi.');
    expect(await listedeVar(tester, 'Hatırlatmalarım (1)'), isTrue);
    expect(telefon.dinlemeSayisi, 0, reason: 'mikrofon açılmamalı');
    telefon.dokum.kaydet('e3', 'e3. "Sil" düğmesiyle silme');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('e4: 09:00 ve 21:00 varken "dokuzdaki hatırlatmayı sil"', (
    tester,
  ) async {
    await ikiHatirlatma(tester);
    await uygulamayiAc(tester, telefon);
    telefon.soylenecekler.addAll([
      'dokuzdaki hatırlatmayı sil',
      'akşam dokuz',
      'evet',
    ]);
    await bas(tester, telefon, 'Sesli komut ver', saniye: 30);
    final s = telefon.dokum.soylenenler;
    expect(
      s,
      contains(
        'Bu saatte birden fazla hatırlatma var. Sabah ya da akşam diyerek '
        'saati tekrar söyler misiniz?',
      ),
    );
    expect(s.last, 'Hatırlatma silindi.');
    expect(await listedeVar(tester, '21:00  Majezik'), isFalse);
    telefon.dokum.kaydet('e4', 'e4. Sesle silme: sabah mı akşam mı');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('e5: aynı saatte (09:00) iki ilaç varken sesle silme', (
    tester,
  ) async {
    await ikiHatirlatma(tester, ayniSaat: true);
    await uygulamayiAc(tester, telefon);
    telefon.soylenecekler.addAll([
      'dokuzdaki hatırlatmayı sil',
      'sabah dokuz',
      'majezik olanı',
    ]);
    await bas(tester, telefon, 'Sesli komut ver', saniye: 40);
    // Uygulama hangisinin silineceğini ilacın adıyla soramıyor; iki
    // denemeden sonra hiçbir şey silmeden vazgeçiyor (raporda bulgu).
    expect(
      telefon.dokum.soylenenler.last,
      'Silinecek hatırlatmayı bulamadım, hiçbir şey silmedim.',
    );
    expect(await listedeVar(tester, 'Hatırlatmalarım (2)'), isTrue);
    telefon.dokum.kaydet('e5', 'e5. Aynı saatte iki ilaç varken sesle silme');
    await uygulamayiKapat(tester);
  }, variant: android);
}
