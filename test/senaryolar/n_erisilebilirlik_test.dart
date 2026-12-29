/// Senaryo n: erişilebilirlik incelemesi. Her ekran açılınca adını söyler;
/// TalkBack açıkken bütün tuşlar adıyla okunur, TalkBack'in iki kez dokunma
/// hareketi tuşu doğrudan çalıştırır ("Dokunarak dinle" araya girmez);
/// konuşma hızı ayarı ses motoruna uygulanır.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilac_asistani/ayarlar.dart';

import '../yardimci/sahte_platform.dart' show eskiTestlerinOnAyari;
import 'ortak.dart';
import 'sahte_telefon.dart';

void main() {
  void talkBackAc(WidgetTester tester, SahteTelefon telefon) {
    telefon.dokum.olay('TalkBack açık');
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(accessibleNavigation: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  /// Ekrandaki her dokunulabilir öğenin TalkBack'te okunacak bir adı var
  /// mı, dokunma alanı Android'in önerdiği 48 pikselden büyük mü ve hiçbir
  /// tuşun adı iki kez okunmuyor mu (ör. "Geri Geri")?
  Future<void> talkBackDenetimi(WidgetTester tester, String ekran) async {
    await expectLater(
      tester,
      meetsGuideline(labeledTapTargetGuideline),
      reason: '$ekran: adı olmayan tuş',
    );
    await expectLater(
      tester,
      meetsGuideline(androidTapTargetGuideline),
      reason: '$ekran: küçük tuş',
    );
    final kok = tester
        .binding
        .renderViews
        .first
        .owner!
        .semanticsOwner!
        .rootSemanticsNode!;
    final tuslar = <SemanticsData>[];
    void gez(SemanticsNode d) {
      final v = d.getSemanticsData();
      if (v.flagsCollection.isButton) tuslar.add(v);
      d.visitChildren((c) {
        gez(c);
        return true;
      });
    }

    gez(kok);
    expect(tuslar, isNotEmpty, reason: ekran);
    for (final t in tuslar) {
      expect(t.label.trim(), isNotEmpty, reason: '$ekran: adsız tuş $t');
      final kelimeler = t.label.split(RegExp(r'\s+'));
      final yarim = kelimeler.length ~/ 2;
      expect(
        kelimeler.length.isEven &&
            yarim > 0 &&
            kelimeler.take(yarim).join(' ') == kelimeler.skip(yarim).join(' '),
        isFalse,
        reason: '$ekran: "${t.label}" iki kez okunuyor',
      );
    }
  }

  testWidgets('n1: her ekran açılınca adını kısa bir cümleyle söyler', (
    tester,
  ) async {
    hafizayiTemizle();
    await tester.runAsync(() => hatirlatmaEkle(saat: 21, dakika: 0));
    final telefon = SahteTelefon(kameraIzni: true);
    await uygulamayiAc(tester, telefon);
    expect(telefon.dokum.soylenenler.last, 'İlaç Asistanı hazır.');

    Future<void> soyler(String tus, String baslangic) async {
      await bas(tester, telefon, tus);
      expect(
        telefon.dokum.soylenenler.last,
        startsWith(baslangic),
        reason: tus,
      );
    }

    await soyler('Menü', 'Menü.');
    await soyler('Hatırlatmalarım', 'Hatırlatmalarım ekranı.');
    telefon.dokum.kullanici('listede 21:00 hatırlatmasına bastı');
    await tester.tap(find.textContaining('21:00').first);
    await bekle(tester);
    expect(telefon.dokum.soylenenler.last, startsWith('Hatırlatma ekranı.'));
    await soyler('Not ekle', 'Not ekranı, Coraspin 100 miligram.');
    // Geri dönülen ekran da adını söyler.
    await soyler('Geri', 'Not değişmedi. Hatırlatma ekranı.');
    await soyler('Geri', 'Hatırlatmalarım ekranı.');
    await soyler('Geri', 'Menü.');
    await soyler('Ayarlar', 'Ayarlar ekranı.');
    await soyler('Ses ve dokunma', 'Ses ve dokunma ayarları.');
    await soyler('Geri', 'Ayarlar ekranı.');
    await soyler('Görünüm', 'Görünüm ayarları.');
    await soyler('Geri', 'Ayarlar ekranı.');
    await soyler('Hatırlatmalar', 'Hatırlatmalar ayarları.');
    await soyler('Geri', 'Ayarlar ekranı.');
    await soyler('İlk kullanım rehberi', 'İlk kullanım rehberi. Adım 1');
    await soyler('Geri', 'Rehber kapatıldı. Ayarlar ekranı.');
    await anaEkranaDon(tester, telefon);
    expect(telefon.dokum.soylenenler.last, 'Ana ekran.');

    await kutuyuTut(
      tester,
      telefon,
      karekod(coraspinGtin, uzakTarih),
      'Coraspin kutusunu tuttu',
    );
    await soyler(
      'Hatırlatma kur',
      'Hatırlatma kur ekranı. Coraspin 100 miligram.',
    );
    await soyler(
      'Saat: Sabah 09:00',
      'Hatırlatma saati ekranı, Coraspin 100 miligram.',
    );
    await soyler('Geri', 'Saat değişmedi. Hatırlatma kur ekranı.');
    expect(telefon.dinlemeSayisi, 0, reason: 'mikrofon kendiliğinden açılmaz');
    telefon.dokum.kaydet('n1', 'n1. Her ekran adını söyler');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('n2: TalkBack açıkken her ekrandaki bütün tuşlar adıyla '
      'okunur ve yeterince büyüktür', (tester) async {
    hafizayiTemizle();
    await tester.runAsync(() => hatirlatmaEkle(saat: 21, dakika: 0));
    final anlam = tester.ensureSemantics();
    final telefon = SahteTelefon(kameraIzni: true);
    talkBackAc(tester, telefon);
    await uygulamayiAc(tester, telefon);

    await talkBackDenetimi(tester, 'ana ekran');
    // Köşe tuşları ve ana ekranın dört büyük tuşu TalkBack'te adıyla bulunur.
    for (final ad in [
      'Menü',
      'Yardım',
      'Hatırlatma kur',
      'Aldım',
      'Tekrar söyle',
      'Sesli komut ver',
    ]) {
      expect(find.bySemanticsLabel(ad), findsOneWidget, reason: ad);
    }
    await bas(tester, telefon, 'Menü');
    await talkBackDenetimi(tester, 'Menü');
    await bas(tester, telefon, 'Hatırlatmalarım');
    await talkBackDenetimi(tester, 'Hatırlatmalarım');
    // Liste satırı tek tuştur; adı saati, ilacı ve dozu söyler.
    expect(
      find.bySemanticsLabel(
        RegExp(r'^Her gün akşam saat 21:00, Coraspin 100 miligram'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.textContaining('21:00').first);
    await bekle(tester);
    await talkBackDenetimi(tester, 'Hatırlatma');
    await bas(tester, telefon, 'Not ekle');
    await talkBackDenetimi(tester, 'Not');
    await anaEkranaDon(tester, telefon);
    await menudenSec(tester, telefon, 'Ayarlar');
    await talkBackDenetimi(tester, 'Ayarlar');
    for (final grup in ['Ses ve dokunma', 'Görünüm', 'Hatırlatmalar']) {
      await bas(tester, telefon, grup);
      await talkBackDenetimi(tester, grup);
      await bas(tester, telefon, 'Geri');
    }
    await bas(tester, telefon, 'İlk kullanım rehberi');
    await talkBackDenetimi(tester, 'Rehber');
    await bas(tester, telefon, 'Geri');
    await anaEkranaDon(tester, telefon);
    await kutuyuTut(
      tester,
      telefon,
      karekod(coraspinGtin, uzakTarih),
      'Coraspin kutusunu tuttu',
    );
    await bas(tester, telefon, 'Hatırlatma kur');
    await talkBackDenetimi(tester, 'Hatırlatma kur');
    expect(find.bySemanticsLabel(RegExp('Başka ilaç ekle')), findsOneWidget);
    await bas(tester, telefon, 'Saat: Sabah 09:00');
    await talkBackDenetimi(tester, 'Hatırlatma saati');
    // "Daha geç" tuşu TalkBack'te ne yaptığını da söyler.
    expect(find.bySemanticsLabel(RegExp('Daha geç')), findsOneWidget);
    telefon.dokum
      ..olay(
        'ana ekran, Menü, Hatırlatmalarım, hatırlatma, not, Ayarlar, üç ayar '
        'grubu, rehber, Hatırlatma kur ve saat seçme ekranlarında her tuşun TalkBack adı var, '
        'hiçbiri iki kez okunmuyor, dokunma alanları 48 pikselden büyük',
      )
      ..kaydet('n2', 'n2. TalkBack ile tuş adları');
    anlam.dispose();
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('n3: "Dokunarak dinle" açıkken TalkBack\'in iki kez dokunma '
      'hareketi tuşu bir kerede çalıştırır', (tester) async {
    // Dokunarak dinle açık (varsayılan); rehber görülmüş.
    yeniTelefon({'rehber_goruldu': true});
    final anlam = tester.ensureSemantics();
    final telefon = SahteTelefon();
    talkBackAc(tester, telefon);
    await uygulamayiAc(tester, telefon);

    // TalkBack'te bir dokunuş yalnızca odağı taşır ve adı TalkBack okur;
    // iki kez dokunma, tuşa "dokun" erişilebilirlik eylemini gönderir.
    Future<void> talkBackIleCalistir(String ad) async {
      telefon.dokum.kullanici('TalkBack ile "$ad" tuşuna iki kez dokundu');
      tester.semantics.tap(find.semantics.byLabel(ad));
      await bekle(tester);
    }

    await talkBackIleCalistir('Hatırlatma kur');
    expect(
      telefon.dokum.soylenenler.last,
      'Önce ilacın karekodunu okutun.',
      reason: 'tuş bir kerede çalışmalı, adını tekrar söylememeli',
    );
    await talkBackIleCalistir('Menü');
    expect(telefon.dokum.soylenenler.last, 'Menü.');
    await talkBackIleCalistir('Geri');
    expect(telefon.dokum.soylenenler.last, 'Ana ekran.');
    expect(
      telefon.dokum.soylenenler,
      isNot(contains(endsWith('Çalıştırmak için iki kez dokunun.'))),
    );
    expect(telefon.sesMotoruKonusmasi, 0, reason: 'cümleleri TalkBack okur');
    expect(telefon.dinlemeSayisi, 0, reason: 'mikrofon kendiliğinden açılmaz');
    telefon.dokum.kaydet('n3', 'n3. TalkBack hareketleriyle çakışma yok');
    anlam.dispose();
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('n4: konuşma hızı açılışta, Ayarlar\'dan ve sesli komutla '
      'ses motoruna uygulanır', (tester) async {
    yeniTelefon({...eskiTestlerinOnAyari, 'konusma_hizi': 'hizli'});
    final telefon = SahteTelefon();
    await uygulamayiAc(tester, telefon);
    expect(telefon.konusmaHizlari.last, KonusmaHizi.hizli.oran);

    telefon.soylenecekler.add('daha yavaş konuş');
    await bas(tester, telefon, 'Sesli komut ver', saniye: 5);
    expect(telefon.konusmaHizlari.last, KonusmaHizi.yavas.oran);
    expect(
      telefon.dokum.soylenenler.last,
      'Konuşma hızı: Yavaş. Bu cümleyi yavaş hızda okuyorum.',
    );

    await menudenSec(tester, telefon, 'Ayarlar');
    await bas(tester, telefon, 'Ses ve dokunma');
    expect(find.text('Konuşma hızı: Yavaş'), findsOneWidget);
    await bas(tester, telefon, 'Konuşma hızı: Yavaş');
    expect(telefon.konusmaHizlari.last, KonusmaHizi.normal.oran);
    // Android ses motoru hızı ikiyle çarptığı için oran, çarpanın yarısıdır.
    expect(KonusmaHizi.normal.oran, KonusmaHizi.normal.carpan / 2);
    telefon.dokum
      ..olay('ses motoruna verilen hızlar: ${telefon.konusmaHizlari}')
      ..kaydet('n4', 'n4. Konuşma hızı uygulanır');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('n5: her işlem sesli komutla da yapılabilir; mikrofon yalnızca '
      'tuşla açılır', (tester) async {
    hafizayiTemizle();
    final id = (await tester.runAsync(
      () => hatirlatmaEkle(saat: 21, dakika: 0),
    ))!;
    final telefon = SahteTelefon();
    await uygulamayiAc(tester, telefon);
    await bekle(tester, saniye: 20);
    expect(telefon.dinlemeSayisi, 0, reason: 'mikrofon kendiliğinden açılmaz');

    Future<void> soyle(String cumle, {int saniye = 5}) async {
      telefon.soylenecekler.add(cumle);
      await bas(tester, telefon, 'Sesli komut ver', saniye: saniye);
    }

    await soyle('tekrar hatırlatmayı kapat');
    expect(telefon.dokum.soylenenler.last, 'Tekrar hatırlatma kapatıldı.');
    expect(telefon.bildirimler[id * 10 + 1], isNull);
    await soyle('tekrar hatırlatmayı aç');
    expect(telefon.bildirimler[id * 10 + 1]?.saat, '21:10');

    await soyle('titreşimi kapat');
    expect(telefon.dokum.soylenenler.last, 'Titreşim kapatıldı.');
    await soyle('erteleme süresini 5 dakika yap');
    expect(telefon.dokum.soylenenler.last, startsWith('Erteleme süresi: 5'));

    // Not: ekran açılır, not klavyeyle ya da "Notu sesle söyle" ile girilir.
    await soyle('dokuzdaki hatırlatmaya not ekle');
    expect(
      telefon.dokum.soylenenler.last,
      startsWith('Not ekranı, Coraspin 100 miligram.'),
    );
    await bas(tester, telefon, 'Geri');
    expect(telefon.dokum.soylenenler.last, 'Not değişmedi.');

    await soyle('menüyü aç');
    expect(telefon.dokum.soylenenler.last, 'Menü.');
    await bas(tester, telefon, 'Geri');
    expect(telefon.dokum.soylenenler.last, 'Ana ekran.');
    await soyle('ayarları aç');
    expect(telefon.dokum.soylenenler.last, 'Ayarlar ekranı.');
    await bas(tester, telefon, 'Geri');
    expect(telefon.dokum.soylenenler.last, 'Ana ekran.');

    // Her sesli komut bir tuşla başladı: dinleme sayısı = komut sayısı.
    expect(telefon.dinlemeSayisi, 7);
    telefon.dokum.kaydet('n5', 'n5. Sesli komutla ayar, not, menü');
    await uygulamayiKapat(tester);
  }, variant: android);
}
