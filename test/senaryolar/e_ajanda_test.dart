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

  testWidgets('e1: Menü > Hatırlatmalarım listeyi gösterir ve okur', (
    tester,
  ) async {
    await ikiHatirlatma(tester);
    await uygulamayiAc(tester, telefon);
    await menudenSec(tester, telefon, 'Hatırlatmalarım');
    // Kısa listede (2 hatırlatma) hepsi hemen okunur.
    expect(
      telefon.dokum.soylenenler.last,
      "Hatırlatmalarım ekranı. 2 hatırlatmanız var. Sabah 09:00'da Coraspin "
      "100 miligram. Akşam 21:00'de Majezik 100 miligram.",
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
    await hatirlatmayiAc(tester, telefon, '09:00');
    await bas(tester, telefon, 'Sil');
    expect(find.text('Evet'), findsOneWidget);
    await bas(tester, telefon, 'Evet', saniye: 3);
    expect(
      telefon.dokum.soylenenler.last,
      'Hatırlatma silindi. Geri almak için 30 saniye içinde Geri al tuşuna '
      'basın.',
    );
    // Liste ekranına dönülür; en üstte "Geri al" tuşu çıkar.
    expect(find.text('Hatırlatmalarım (1)'), findsOneWidget);
    expect(find.text('Geri al'), findsOneWidget);
    // Süre dolunca "Geri al" kalkar.
    await bekle(tester, saniye: 31);
    expect(find.text('Geri al'), findsNothing);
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
    expect(
      s.last,
      'Hatırlatma silindi. Geri almak için 30 saniye içinde Sesli komut ver '
      'tuşuna basıp geri al deyin.',
    );
    expect(
      await hatirlatmalardaVar(tester, telefon, '21:00  Majezik'),
      isFalse,
    );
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
      'majezik olanı',
      'evet',
    ]);
    await bas(tester, telefon, 'Sesli komut ver', saniye: 40);
    // Aynı saatte iki ilaç olduğu için uygulama hangisinin silineceğini
    // ilacın adıyla soruyor.
    final s = telefon.dokum.soylenenler;
    expect(
      s,
      contains(
        'Saat 09:00 için 2 hatırlatma var: Coraspin 100 miligram ve '
        'Majezik 100 miligram. Hangisini silmek istiyorsunuz? İlacın adını '
        'söyleyin.',
      ),
    );
    expect(
      s,
      contains('Sabah 09:00 Majezik 100 miligram hatırlatması silinsin mi?'),
    );
    expect(
      s.last,
      'Hatırlatma silindi. Geri almak için 30 saniye içinde Sesli komut ver '
      'tuşuna basıp geri al deyin.',
    );
    expect(
      await hatirlatmalardaVar(tester, telefon, 'Hatırlatmalarım (1)'),
      isTrue,
    );
    expect(await hatirlatmalardaVar(tester, telefon, 'Coraspin'), isTrue);
    telefon.dokum.kaydet('e5', 'e5. Aynı saatte iki ilaç varken sesle silme');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('e6: aynı saatte iki ilaç varken adı anlaşılmazsa', (
    tester,
  ) async {
    await ikiHatirlatma(tester, ayniSaat: true);
    await uygulamayiAc(tester, telefon);
    telefon.soylenecekler.addAll([
      'dokuzdaki hatırlatmayı sil',
      'bilmiyorum',
      'şey',
    ]);
    await bas(tester, telefon, 'Sesli komut ver', saniye: 40);
    // Yanlış bir şey silinmez.
    expect(telefon.dokum.soylenenler.last, 'Silinecek hatırlatmayı bulamadım.');
    expect(
      await hatirlatmalardaVar(tester, telefon, 'Hatırlatmalarım (2)'),
      isTrue,
    );
    telefon.dokum.kaydet(
      'e6',
      'e6. Aynı saatte iki ilaç varken adı anlaşılmazsa',
    );
    await uygulamayiKapat(tester);
  }, variant: android);

  Future<void> ucHatirlatma(WidgetTester tester) => tester.runAsync(() async {
    // 00:00 (saati geçmiş, alınmamış): bekliyor. Diğer ikisi gece.
    await hatirlatmaEkle(saat: 0, dakika: 0);
    await hatirlatmaEkle(
      saat: 23,
      dakika: 58,
      gtin: majezikGtin,
      ad: 'MAJEZIK 100 MG 30 FILM TABLET',
    );
    await hatirlatmaEkle(saat: 23, dakika: 59, gtin: '08699999999999');
  });

  testWidgets('e7: uzun listede önce özet, "Hepsini oku" ile ayrıntı', (
    tester,
  ) async {
    await ucHatirlatma(tester);
    await uygulamayiAc(tester, telefon);
    await menudenSec(tester, telefon, 'Hatırlatmalarım');
    // 00:00'daki hatırlatmanın saati geçti ve alınmadı: 1'i bekliyor.
    // (Test gece 23:58'den sonra çalışırsa diğerleri de bekler.)
    final ozet = telefon.dokum.soylenenler.last;
    expect(ozet, startsWith('Hatırlatmalarım ekranı. 3 hatırlatmanız var, '));
    expect(ozet, matches(RegExp(r"var, [1-3]'(i|si|ü) bekliyor\.")));
    expect(
      ozet,
      endsWith('Hepsini duymak için en alttaki Hepsini oku tuşuna basın.'),
    );
    expect(ozet, isNot(contains('Majezik')), reason: 'özette ayrıntı yok');
    await bas(tester, telefon, 'Hepsini oku', saniye: 3);
    final ayrinti = telefon.dokum.soylenenler.last;
    expect(ayrinti, startsWith('3 hatırlatmanız var. '));
    expect(ayrinti, contains('Coraspin 100 miligram'));
    expect(ayrinti, contains('Majezik 100 miligram'));
    telefon.dokum.kaydet('e7', 'e7. Uzun listede önce özet');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('e8: uzun listede sesle: önce özet, "hepsini oku" deyince '
      'ayrıntı', (tester) async {
    await ucHatirlatma(tester);
    await uygulamayiAc(tester, telefon);
    telefon.soylenecekler.add('hatırlatmalarımı oku');
    await bas(tester, telefon, 'Sesli komut ver', saniye: 5);
    expect(
      telefon.dokum.soylenenler.last,
      allOf(
        startsWith('3 hatırlatmanız var, '),
        endsWith(
          'Hepsini duymak için Sesli komut ver tuşuna basıp hepsini oku '
          'deyin.',
        ),
      ),
    );
    telefon.soylenecekler.add('hepsini oku');
    await bas(tester, telefon, 'Sesli komut ver', saniye: 5);
    expect(telefon.dokum.soylenenler.last, startsWith('3 hatırlatmanız var. '));
    expect(telefon.dokum.soylenenler.last, contains('Majezik 100 miligram'));
    telefon.dokum.kaydet('e8', 'e8. Uzun listeyi sesle okuma');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('e9: sesle silip sesle "geri al"; süre geçince geri alınamaz', (
    tester,
  ) async {
    await ikiHatirlatma(tester);
    await uygulamayiAc(tester, telefon);
    telefon.soylenecekler.addAll(['akşam dokuzdaki hatırlatmayı sil', 'evet']);
    await bas(tester, telefon, 'Sesli komut ver', saniye: 15);
    expect(telefon.dokum.soylenenler.last, startsWith('Hatırlatma silindi.'));
    // Ana ekranın sol tuşu kısa süre "Geri al" olur.
    expect(find.text('Geri al'), findsOneWidget);
    expect(find.text('Hatırlatma kur'), findsNothing);
    telefon.soylenecekler.add('geri al');
    await bas(tester, telefon, 'Sesli komut ver', saniye: 5);
    expect(
      telefon.dokum.soylenenler.last,
      "Geri alındı. Akşam 21:00 Majezik 100 miligram hatırlatması yeniden "
      'kuruldu.',
    );
    expect(find.text('Hatırlatma kur'), findsOneWidget);
    expect(await hatirlatmalardaVar(tester, telefon, '21:00  Majezik'), isTrue);
    expect(
      telefon.bildirimler.values.where((b) => b.saat == '21:00'),
      isNotEmpty,
      reason: 'bildirim yeniden kurulmalı',
    );

    // Yeniden silinir; 30 saniye geçince geri alınamaz.
    telefon.soylenecekler.addAll(['akşam dokuzdaki hatırlatmayı sil', 'evet']);
    await bas(tester, telefon, 'Sesli komut ver', saniye: 15);
    await bekle(tester, saniye: 31);
    expect(find.text('Geri al'), findsNothing);
    telefon.soylenecekler.add('geri al');
    await bas(tester, telefon, 'Sesli komut ver', saniye: 5);
    expect(telefon.dokum.soylenenler.last, 'Geri alınacak bir işlem yok.');
    telefon.dokum.kaydet('e9', 'e9. Silmeyi geri alma');
    await uygulamayiKapat(tester);
  }, variant: android);
}
