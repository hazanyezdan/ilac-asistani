/// Senaryo m: "zorlama" senaryoları. Canlı gösterimde yaşanan sorun ve
/// benzerleri: uygulama konuşurken / dinlerken / soru beklerken araya giren
/// tuşlar, kodlar, bildirimler; konuşma tanıma hataları; izinsiz tuşlar;
/// beklenmedik hatalar.
///
/// Bu senaryolarda telefon "gerçekçi modda" çalışır: her konuşma 2 saniye
/// sürer (susturulursa hemen biter), mikrofon Android'deki gibi "dinliyor /
/// bitti" bildirir ve kapatılana kadar açık kalır.
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilac_asistani/ajanda.dart';

import 'ortak.dart';
import 'sahte_telefon.dart';

void main() {
  setUp(hafizayiTemizle);

  SahteTelefon gercekciTelefon({
    bool kameraIzni = true,
    bool mikrofonIzni = true,
    String? acilisBildirimi,
  }) => SahteTelefon(
    kameraIzni: kameraIzni,
    mikrofonIzni: mikrofonIzni,
    acilisBildirimi: acilisBildirimi,
  )..gercekciModuAc();

  /// Her zorlama senaryosunun sonunda: iki ses üst üste binmedi, mikrofon
  /// açıkken yeniden açılmadı, uygulama hâlâ çalışıyor (yeni bir kod
  /// okunuyor).
  Future<void> uygulamaCalisiyor(
    WidgetTester tester,
    SahteTelefon telefon, {
    bool coraspin = false,
  }) async {
    final (gtin, ad) = coraspin
        ? (coraspinGtin, 'Coraspin')
        : (majezikGtin, 'Majezik');
    expect(telefon.ustUsteKonusma, 0, reason: 'iki ses üst üste bindi');
    expect(telefon.ustUsteDinleme, 0, reason: 'mikrofon iki kez açıldı');
    await bekle(tester, saniye: 6);
    final once = telefon.dokum.soylenenler.length;
    await kutuyuTut(
      tester,
      telefon,
      karekod(gtin, uzakTarih),
      'uygulamanın hâlâ çalıştığını görmek için $ad kutusunu tuttu',
    );
    await bekle(tester, saniye: 3);
    expect(
      telefon.dokum.soylenenler.skip(once),
      contains(startsWith('$ad 100 miligram.')),
      reason: 'uygulama yeni kodu okumadı (takıldı)',
    );
    expect(telefon.mikrofonAcik, isFalse);
  }

  testWidgets('m1: ilaç okunurken araya girip sesli komut verme; tanıyıcı '
      '"meşgul" hatası verir (canlı gösterimdeki sorun)', (tester) async {
    final telefon = gercekciTelefon();
    await uygulamayiAc(tester, telefon);
    await bekle(tester, saniye: 3);
    telefon.dokum.kullanici('Coraspin kutusunu kameraya tuttu');
    expect(telefon.koduGoster(karekod(coraspinGtin, uzakTarih)), isTrue);
    await tester.pump(const Duration(milliseconds: 300));
    expect(telefon.konusuyor, isTrue, reason: 'ilaç okunuyor olmalı');
    // Konuşma bitmeden "Sesli komut ver". Android'in tanıyıcısı, ses
    // motoru sesi bırakmadan açılınca bir kez "meşgul" hatası verir
    // (canlı gösterimde uygulama burada durmuştu).
    telefon.mikrofonAcilamayacak = 1;
    telefon.soylenecekler.addAll(['her gün saat dokuzda hatırlat', 'evet']);
    await hemenBas(tester, telefon, 'Sesli komut ver');
    await bekle(tester, saniye: 12);
    expect(tester.takeException(), isNull);
    expect(telefon.kesilenKonusma, 1, reason: 'okuma hemen kesilmeli');
    expect(telefon.dokum.soylenenler.last, startsWith('Hatırlatma kuruldu.'));
    final ajanda = await tester.runAsync(() => AjandaDeposu().yukle());
    expect(ajanda!.sirali.single.saatYazisi, '09:00');

    // Tanıyıcı iki denemede de meşgulse: kısa bir cümle, mikrofon kapalı,
    // uygulama çalışmaya devam eder; bir sonraki basış çalışır.
    await kutuyuTut(
      tester,
      telefon,
      karekod(majezikGtin, uzakTarih),
      'Majezik kutusunu kameraya tuttu',
    );
    telefon.mikrofonAcilamayacak = 2;
    await hemenBas(tester, telefon, 'Sesli komut ver');
    await bekle(tester, saniye: 4);
    expect(tester.takeException(), isNull);
    expect(
      telefon.dokum.soylenenler.last,
      'Mikrofon meşgul. Biraz sonra tekrar deneyin.',
    );
    expect(telefon.mikrofonAcik, isFalse);
    telefon.soylenecekler.add('ajandamı oku');
    await bas(tester, telefon, 'Sesli komut ver', saniye: 6);
    expect(telefon.dokum.soylenenler.last, startsWith('1 hatırlatmanız var.'));
    await uygulamaCalisiyor(tester, telefon, coraspin: true);
    telefon.dokum.kaydet('m1', 'm1. Okurken araya sesli komut (meşgul hatası)');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('m2: ilaç okunurken araya girip "hatırlatma kur" demek', (
    tester,
  ) async {
    final telefon = gercekciTelefon();
    await uygulamayiAc(tester, telefon);
    await bekle(tester, saniye: 3);
    telefon.dokum.kullanici('Coraspin kutusunu kameraya tuttu');
    telefon.koduGoster(karekod(coraspinGtin, uzakTarih));
    await tester.pump(const Duration(milliseconds: 300));
    telefon.soylenecekler.addAll(['hatırlatma kur', 'sabah dokuzda', 'evet']);
    await hemenBas(tester, telefon, 'Sesli komut ver');
    await bekle(tester, saniye: 20);
    expect(tester.takeException(), isNull);
    expect(
      telefon.dokum.soylenenler,
      contains(startsWith('Hatırlatma kuruldu.')),
    );
    final ajanda = await tester.runAsync(() => AjandaDeposu().yukle());
    expect(ajanda!.sirali.single.saatYazisi, '09:00');
    await uygulamaCalisiyor(tester, telefon);
    telefon.dokum.kaydet('m2', 'm2. Okurken araya "hatırlatma kur"');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('m3: konuşurken tuşa basmak konuşmayı hemen keser', (
    tester,
  ) async {
    await tester.runAsync(() => hatirlatmaEkle(saat: 21, dakika: 0));
    final telefon = gercekciTelefon();
    await uygulamayiAc(tester, telefon);
    await bekle(tester, saniye: 3);
    telefon.dokum.kullanici('Coraspin kutusunu kameraya tuttu');
    telefon.koduGoster(karekod(coraspinGtin, uzakTarih));
    await tester.pump(const Duration(milliseconds: 300));
    final kesilen = telefon.kesilenKonusma;
    await hemenBas(tester, telefon, 'Tekrar söyle');
    expect(telefon.kesilenKonusma, kesilen + 1, reason: 'konuşma kesilmedi');
    await bekle(tester, saniye: 3);
    expect(
      telefon.dokum.soylenenler.last,
      startsWith('Coraspin 100 miligram.'),
    );
    await uygulamaCalisiyor(tester, telefon);
    telefon.dokum.kaydet('m3', 'm3. Konuşurken tuşa basma');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('m4: dinlerken yeni kod okutma', (tester) async {
    final telefon = gercekciTelefon()
      ..cevapGecikmesi = const Duration(seconds: 3);
    await uygulamayiAc(tester, telefon);
    await bekle(tester, saniye: 3);
    telefon.soylenecekler.add('ajandamı oku');
    await hemenBas(tester, telefon, 'Sesli komut ver');
    await bekle(tester, saniye: 1);
    expect(telefon.mikrofonAcik, isTrue);
    telefon.dokum.kullanici('dinlenirken Coraspin kutusunu kameraya tuttu');
    telefon.koduGoster(karekod(coraspinGtin, uzakTarih));
    await bekle(tester, saniye: 6);
    expect(tester.takeException(), isNull);
    expect(telefon.dokum.soylenenler.last, 'Kurulu hatırlatmanız yok.');
    expect(
      telefon.dokum.soylenenler,
      isNot(contains(startsWith('Coraspin'))),
      reason: 'dinlerken okunan kod sözü kesmemeli',
    );
    await uygulamaCalisiyor(tester, telefon);
    telefon.dokum.kaydet('m4', 'm4. Dinlerken yeni kod okutma');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('m5: art arda hızlı dokunma', (tester) async {
    final simdi = DateTime.now();
    await tester.runAsync(
      () => hatirlatmaEkle(saat: simdi.hour, dakika: simdi.minute),
    );
    final telefon = gercekciTelefon();
    await uygulamayiAc(tester, telefon);
    await bekle(tester, saniye: 3);
    for (var i = 0; i < 5; i++) {
      await hemenBas(tester, telefon, 'Tekrar söyle');
    }
    await hemenBas(tester, telefon, 'Aldım');
    await hemenBas(tester, telefon, 'Aldım');
    await hemenBas(tester, telefon, 'Aldım');
    await bekle(tester, saniye: 6);
    expect(tester.takeException(), isNull);
    final kayitlar = await tester.runAsync(
      () => AjandaDeposu().alimKayitlari(),
    );
    expect(kayitlar, hasLength(1), reason: 'Aldım bir kez kaydedilmeli');
    expect(telefon.dokum.soylenenler.last, startsWith('Kaydedildi.'));
    await uygulamaCalisiyor(tester, telefon);
    telefon.dokum.kaydet('m5', 'm5. Art arda hızlı dokunma');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('m6: aynı anda iki farklı kutu okutma', (tester) async {
    final telefon = gercekciTelefon();
    await uygulamayiAc(tester, telefon);
    await bekle(tester, saniye: 3);
    telefon.dokum.kullanici('Coraspin ve Majezik kutularını birlikte tuttu');
    telefon.koduGoster(karekod(coraspinGtin, uzakTarih));
    await tester.pump(const Duration(milliseconds: 30));
    telefon.koduGoster(karekod(majezikGtin, uzakTarih));
    await tester.pump(const Duration(milliseconds: 30));
    telefon.koduGoster(karekod(coraspinGtin, uzakTarih));
    await bekle(tester, saniye: 4);
    expect(tester.takeException(), isNull);
    final soylenen = telefon.dokum.soylenenler
        .where((s) => s.startsWith('Coraspin') || s.startsWith('Majezik'))
        .toList();
    expect(soylenen, hasLength(1), reason: 'yalnızca bir kutu okunmalı');
    expect(telefon.kesilenKonusma, 0, reason: 'okuma yarıda kesilmemeli');
    await uygulamaCalisiyor(tester, telefon);
    telefon.dokum.kaydet('m6', 'm6. Aynı anda iki kutu');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('m7: soru beklerken uygulamayı arka plana atıp geri açma', (
    tester,
  ) async {
    final telefon = gercekciTelefon();
    await uygulamayiAc(tester, telefon);
    await bekle(tester, saniye: 3);
    await kutuyuTut(
      tester,
      telefon,
      karekod(coraspinGtin, uzakTarih),
      'Coraspin kutusunu tuttu',
    );
    await bekle(tester, saniye: 2);
    // "hatırlatma kur" der ama saati söylemez: uygulama saati sorar ve
    // cevabı dinler. Kullanıcı o sırada uygulamadan çıkar.
    telefon
      ..soylenecekler.add('hatırlatma kur')
      ..cevapGecikmesi = const Duration(milliseconds: 500);
    await bas(tester, telefon, 'Sesli komut ver', saniye: 1);
    telefon.soylenecekler.add('dokuzda');
    telefon.cevapGecikmesi = const Duration(seconds: 30);
    await bekle(tester, saniye: 4);
    expect(telefon.mikrofonAcik, isTrue, reason: 'saat sorusu dinleniyor');
    final once = telefon.dokum.soylenenler.length;
    await arkaPlanaAt(tester, telefon);
    expect(telefon.mikrofonAcik, isFalse, reason: 'arka planda mikrofon açık');
    await bekle(tester, saniye: 20);
    await oneGetir(tester, telefon);
    await bekle(tester, saniye: 5);
    expect(tester.takeException(), isNull);
    expect(
      telefon.dokum.soylenenler.skip(once),
      isEmpty,
      reason: 'arka planda ya da geri dönünce kendiliğinden konuşmamalı',
    );
    expect(telefon.mikrofonAcik, isFalse);
    final ajanda = await tester.runAsync(() => AjandaDeposu().yukle());
    expect(ajanda!.bosMu, isTrue);
    telefon.cevapGecikmesi = const Duration(milliseconds: 500);
    await uygulamaCalisiyor(tester, telefon);
    telefon.dokum.kaydet('m7', 'm7. Soru beklerken arka plana atma');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('m8: uygulama açıkken bildirim gelmesi (okurken ve Ayarlar '
      'ekranı açıkken)', (tester) async {
    final simdi = DateTime.now();
    final id = (await tester.runAsync(
      () => hatirlatmaEkle(saat: simdi.hour, dakika: simdi.minute),
    ))!;
    final telefon = gercekciTelefon();
    await uygulamayiAc(tester, telefon);
    await bekle(tester, saniye: 3);
    telefon.dokum.kullanici('Majezik kutusunu kameraya tuttu');
    telefon.koduGoster(karekod(majezikGtin, uzakTarih));
    await tester.pump(const Duration(milliseconds: 300));
    telefon.dokum.olay('ilaç okunurken bildirim geldi, bildirime dokunuldu');
    await telefon.bildirimeDokun(yuk(id));
    await bekle(tester, saniye: 4);
    expect(tester.takeException(), isNull);
    expect(
      telefon.dokum.soylenenler.last,
      startsWith('Saat ${simdi.hour.toString().padLeft(2, '0')}:'),
    );
    expect(find.text('Ertele'), findsOneWidget);
    await bas(tester, telefon, 'Aldım', saniye: 3);

    // Ayarlar ekranı açıkken bildirim: ekran kapanınca okunur.
    await menudenSec(tester, telefon, 'Ayarlar', saniye: 3);
    telefon.dokum.olay('Ayarlar açıkken bildirime dokunuldu');
    await telefon.bildirimeDokun(yuk(id));
    await bekle(tester, saniye: 3);
    expect(find.text('Ses ve dokunma'), findsWidgets);
    await anaEkranaDon(tester, telefon);
    await bekle(tester, saniye: 6);
    expect(tester.takeException(), isNull);
    expect(telefon.dokum.soylenenler.last, startsWith('Saat '));
    await uygulamaCalisiyor(tester, telefon, coraspin: true);
    telefon.dokum.kaydet('m8', 'm8. Uygulama açıkken bildirim');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('m9: mikrofon ve kamera izni olmadan tuşlara basma', (
    tester,
  ) async {
    final telefon = gercekciTelefon(kameraIzni: false, mikrofonIzni: false)
      ..izinleriReddet = true;
    await uygulamayiAc(tester, telefon);
    await bekle(tester, saniye: 3);
    for (final tus in [
      'Sesli komut ver',
      'Kamerayı aç',
      'Hatırlatma kur',
      'Aldım',
      'Tekrar söyle',
    ]) {
      await bas(tester, telefon, tus, saniye: 6);
      expect(tester.takeException(), isNull, reason: tus);
    }
    for (final tus in ['Bugün ilacımı aldım mı?', 'Hatırlatmalarım']) {
      await menudenSec(tester, telefon, tus, saniye: 6);
      expect(tester.takeException(), isNull, reason: tus);
      await anaEkranaDon(tester, telefon);
    }
    expect(telefon.dinlemeSayisi, 0);
    expect(
      telefon.dokum.soylenenler,
      contains(startsWith('Mikrofon izni verilmedi.')),
    );
    expect(
      telefon.dokum.soylenenler,
      contains(startsWith('Kamera izni verilmedi.')),
    );
    expect(telefon.ustUsteKonusma, 0);
    telefon.dokum.kaydet('m9', 'm9. İzin olmadan tuşlar');
    await uygulamayiKapat(tester);
  }, variant: android);

  group('m10: konuşma tanıma hataları uygulamayı durdurmaz', () {
    for (final (hata, cumle) in [
      ('error_no_match', 'Sizi duyamadım, tekrar dener misiniz?'),
      ('error_speech_timeout', 'Sizi duyamadım, tekrar dener misiniz?'),
      (
        'error_network',
        'İnternet bağlantısı yok. Sesli komut için internet gerekiyor.',
      ),
      (
        'error_network_timeout',
        'İnternet bağlantısı yok. Sesli komut için internet gerekiyor.',
      ),
      (
        'error_insufficient_permissions',
        'Mikrofon izni yok. Telefonun ayarlarından mikrofonu açın.',
      ),
      (
        'error_server',
        'Konuşma tanıma şu an çalışmıyor. Biraz sonra tekrar deneyin.',
      ),
      ('error_busy', 'Mikrofon meşgul. Biraz sonra tekrar deneyin.'),
    ]) {
      testWidgets(hata, (tester) async {
        final telefon = gercekciTelefon();
        await uygulamayiAc(tester, telefon);
        await bekle(tester, saniye: 3);
        // Meşgul hatası bir kez yeniden denenir; ikisi de hata verir.
        telefon.tanimaHatalari.addAll([hata, if (hata == 'error_busy') hata]);
        await bas(tester, telefon, 'Sesli komut ver', saniye: 6);
        expect(tester.takeException(), isNull);
        expect(telefon.dokum.soylenenler.last, cumle);
        await uygulamaCalisiyor(tester, telefon);
        await uygulamayiKapat(tester);
      }, variant: android);
    }
  });

  testWidgets('m11: beklenmedik bir hata uygulamayı durdurmaz', (tester) async {
    final telefon = gercekciTelefon()..bildirimIzniHataVersin = true;
    await uygulamayiAc(tester, telefon);
    await bekle(tester, saniye: 3);
    await kutuyuTut(
      tester,
      telefon,
      karekod(coraspinGtin, uzakTarih),
      'Coraspin kutusunu tuttu',
    );
    await bekle(tester, saniye: 2);
    await bas(tester, telefon, 'Hatırlatma kur', saniye: 3);
    telefon.dokum.olay(
      'telefon bildirim izni sorulurken beklenmedik hata '
      'veriyor',
    );
    await bas(tester, telefon, 'Kaydet', saniye: 6);
    expect(tester.takeException(), isNull);
    expect(telefon.dokum.soylenenler.last, 'Bir sorun oldu, tekrar deneyin.');
    expect(find.byType(ErrorWidget), findsNothing);
    // Uygulama çalışmaya devam eder.
    telefon.bildirimIzniHataVersin = false;
    await bas(tester, telefon, 'Hatırlatma kur', saniye: 3);
    await bas(tester, telefon, 'Kaydet', saniye: 6);
    expect(telefon.dokum.soylenenler.last, startsWith('Hatırlatma kuruldu.'));
    await uygulamaCalisiyor(tester, telefon);
    telefon.dokum.kaydet('m11', 'm11. Beklenmedik hata');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('m12: ilk açılış rehberi açıkken kameraya kutu tutmak', (
    tester,
  ) async {
    yeniTelefon();
    final telefon = gercekciTelefon();
    await uygulamayiAc(tester, telefon);
    await bekle(tester, saniye: 3);
    expect(find.text('Adım 1 / 5', skipOffstage: false), findsOneWidget);
    final once = telefon.dokum.soylenenler.length;
    telefon.dokum.kullanici('rehber açıkken Coraspin kutusunu tuttu');
    telefon.koduGoster(karekod(coraspinGtin, uzakTarih));
    await bekle(tester, saniye: 3);
    expect(
      telefon.dokum.soylenenler.skip(once),
      isEmpty,
      reason: 'rehber açıkken arkadaki kamera kutu okumamalı',
    );
    expect(tester.takeException(), isNull);
    telefon.dokum.kaydet('m12', 'm12. Rehber açıkken kutu');
    await uygulamayiKapat(tester);
  }, variant: android);
}
