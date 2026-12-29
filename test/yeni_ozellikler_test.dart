/// Ayarlar, renk temaları, titreşim desenleri, dokunarak dinle, yardım
/// metinleri, rehber ve hatırlatma notu için birim testleri.
library;

import 'dart:convert';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilac_asistani/ajanda.dart';
import 'package:ilac_asistani/ayarlar.dart';
import 'package:ilac_asistani/ayarlar_sayfasi.dart';
import 'package:ilac_asistani/dokunarak_dinle.dart';
import 'package:ilac_asistani/hatirlatma_servisi.dart';
import 'package:ilac_asistani/tema.dart';
import 'package:ilac_asistani/titresim.dart';
import 'package:ilac_asistani/yardim.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Ayarlar', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('varsayılanlar', () async {
      final m = AyarlarModeli();
      await m.yukle();
      expect(m.konusmaHizi, KonusmaHizi.normal);
      expect(m.yaziBoyutu, YaziBoyutuSecimi.buyuk);
      expect(m.renkTemasi, RenkTemasi.siyahUzerineBeyaz);
      expect(m.ertelemeDakikasi, 10);
      expect(m.titresimAcik, isTrue);
      expect(m.dokunarakDinle, isTrue);
      expect(m.rehberGoruldu, isFalse);
    });

    test('her ayar kaydedilir ve yeni açılışta korunur', () async {
      final m = AyarlarModeli();
      await m.yukle();
      await m.konusmaHiziSec(KonusmaHizi.yavas);
      await m.yaziBoyutuSec(YaziBoyutuSecimi.cokBuyuk);
      await m.renkTemasiSec(RenkTemasi.siyahUzerineSari);
      await m.ertelemeSec(15);
      await m.titresimAyarla(false);
      await m.dokunarakDinleAyarla(false);
      await m.rehberGorulduAyarla(true);

      final yeni = AyarlarModeli();
      await yeni.yukle();
      expect(yeni.konusmaHizi, KonusmaHizi.yavas);
      expect(yeni.yaziBoyutu, YaziBoyutuSecimi.cokBuyuk);
      expect(yeni.renkTemasi, RenkTemasi.siyahUzerineSari);
      expect(yeni.ertelemeDakikasi, 15);
      expect(yeni.titresimAcik, isFalse);
      expect(yeni.dokunarakDinle, isFalse);
      expect(yeni.rehberGoruldu, isTrue);
    });

    test('bozuk ya da geçersiz kayıtlarda varsayılan kullanılır', () async {
      SharedPreferences.setMockInitialValues({
        'konusma_hizi': 'cokHizli',
        'erteleme_dakikasi': 7,
      });
      final m = AyarlarModeli();
      await m.yukle();
      expect(m.konusmaHizi, KonusmaHizi.normal);
      expect(m.ertelemeDakikasi, 10);
      expect(() => m.ertelemeSec(7), throwsArgumentError);
    });

    test('değişiklik dinleyenlere bildirilir', () async {
      final m = AyarlarModeli();
      var sayi = 0;
      m.addListener(() => sayi++);
      await m.renkTemasiSec(RenkTemasi.siyahUzerineSari);
      expect(sayi, 1);
    });

    test('konuşma hızları sıralı ve örnek cümle hızı söyler', () {
      expect(
        KonusmaHizi.yavas.oran < KonusmaHizi.normal.oran &&
            KonusmaHizi.normal.oran < KonusmaHizi.hizli.oran,
        isTrue,
      );
      // "Normal" doğal hızdır: ses motorunun kendi hızından yavaş değildir
      // (eski "normalden yavaş" ayar kaldırıldı). Android eklentisi oranı 2
      // ile çarpar.
      expect(KonusmaHizi.normal.carpan, greaterThanOrEqualTo(1.0));
      expect(KonusmaHizi.normal.oran, KonusmaHizi.normal.carpan / 2);
      expect(
        konusmaHiziOrnegi(KonusmaHizi.yavas),
        'Konuşma hızı: Yavaş. Bu cümleyi yavaş hızda okuyorum.',
      );
    });

    test('yazı boyutu telefonun ayarının üzerine çarpılır', () {
      const olcek = CarpanliYaziOlcegi(TextScaler.linear(1.5), 1.3);
      expect(olcek.scale(20), closeTo(39, 0.001));
      expect(const CarpanliYaziOlcegi(TextScaler.noScaling, 1.0).scale(22), 22);
    });
  });

  group('Renk temaları', () {
    for (final palet in renkPaletleri) {
      for (final cift in paletRenkCiftleri(palet)) {
        test('${palet.ad} – ${cift.ad}: en az ${cift.enAz}:1', () {
          expect(
            kontrastOrani(cift.on, cift.zemin),
            greaterThanOrEqualTo(cift.enAz),
          );
        });
      }
    }

    test('iki tema da siyah zeminli ve yazı/zemin kontrastı 7:1 üstü', () {
      expect(siyahUzerineSariPalet.arkaPlan, const Color(0xFF000000));
      expect(siyahUzerineBeyazPalet.arkaPlan, const Color(0xFF000000));
      expect(siyahUzerineBeyazPalet.yazi, const Color(0xFFFFFFFF));
      // Sarı tema gerçekten sarı: kırmızı ve yeşil yüksek, mavi düşük.
      final sari = siyahUzerineSariPalet.yazi;
      expect(sari.r > 0.9 && sari.g > 0.8 && sari.b < 0.5, isTrue);
    });
  });

  group('Titreşim desenleri', () {
    test('başarı iki kısa, uyarı tek uzun, okundu tek kısa', () {
      List<int> titresimler(List<int> d) => [
        for (var i = 1; i < d.length; i += 2) d[i],
      ];
      final basari = titresimler(titresimDesenleri[TitresimDeseni.basari]!);
      final uyari = titresimler(titresimDesenleri[TitresimDeseni.uyari]!);
      final okundu = titresimler(titresimDesenleri[TitresimDeseni.kodOkundu]!);
      expect(basari.length, 2);
      expect(basari.every((t) => t <= 200), isTrue);
      expect(uyari.length, 1);
      expect(uyari.single, greaterThanOrEqualTo(700));
      expect(okundu, [300]);
    });

    test('okumadan sonra sonucun deseni eklenir', () {
      expect(okumaSonrasiDesen(null), [0, 300]);
      expect(okumaSonrasiDesen(TitresimDeseni.uyari), [0, 300, 400, 900]);
      expect(okumaSonrasiDesen(TitresimDeseni.basari), [
        0,
        300,
        400,
        120,
        150,
        120,
      ]);
    });

    test('okunan kutuya göre sonuç', () {
      final bugun = DateTime(2026, 12, 29);
      expect(okumaSonucuDeseni(bugun: bugun), isNull);
      expect(
        okumaSonucuDeseni(sonKullanma: DateTime(2028, 1, 31), bugun: bugun),
        isNull,
      );
      expect(
        okumaSonucuDeseni(sonKullanma: DateTime(2025, 1, 31), bugun: bugun),
        TitresimDeseni.uyari,
      );
      expect(
        okumaSonucuDeseni(sonKullanma: DateTime(2027, 1, 15), bugun: bugun),
        TitresimDeseni.uyari,
      );
      expect(
        okumaSonucuDeseni(dogruIlac: false, bugun: bugun),
        TitresimDeseni.uyari,
      );
      expect(
        okumaSonucuDeseni(dogruIlac: true, bugun: bugun),
        TitresimDeseni.basari,
      );
      // Doğru ilaç ama tarihi geçmiş: uyarı önce gelir.
      expect(
        okumaSonucuDeseni(
          dogruIlac: true,
          sonKullanma: DateTime(2025, 1, 31),
          bugun: bugun,
        ),
        TitresimDeseni.uyari,
      );
    });

    test('titreşim kapalıysa hiç titreşmez', () async {
      final calinan = <List<int>>[];
      var acik = true;
      final t = Titresim(
        acikMi: () => acik,
        motor: (d) async => calinan.add(d),
      );
      await t.titret(TitresimDeseni.basari);
      acik = false;
      await t.titret(TitresimDeseni.uyari);
      await t.okundu(sonuc: TitresimDeseni.uyari);
      expect(calinan, [titresimDesenleri[TitresimDeseni.basari]]);
    });
  });

  group('Dokunarak dinle', () {
    test('ilk dokunuş tanıtır, aynı tuşa ikinci dokunuş çalıştırır', () {
      final s = DokunmaSecici();
      final a = Object(), b = Object();
      final t0 = DateTime(2026, 1, 1, 9);
      expect(s.karar(a, t0), DokunmaKarari.tanit);
      expect(
        s.karar(a, t0.add(const Duration(milliseconds: 250))),
        DokunmaKarari.calistir,
      );
      // Çalıştıktan sonra seçim sıfırlanır.
      expect(
        s.karar(a, t0.add(const Duration(seconds: 1))),
        DokunmaKarari.tanit,
      );
      // Başka bir tuşa dokunmak seçimi o tuşa taşır.
      expect(
        s.karar(b, t0.add(const Duration(seconds: 2))),
        DokunmaKarari.tanit,
      );
      expect(
        s.karar(a, t0.add(const Duration(seconds: 3))),
        DokunmaKarari.tanit,
      );
    });

    test('seçim süresi geçince yeniden tanıtır', () {
      final s = DokunmaSecici();
      final a = Object();
      final t0 = DateTime(2026, 1, 1, 9);
      s.karar(a, t0);
      expect(
        s.karar(
          a,
          t0.add(DokunmaSecici.secimSuresi + const Duration(seconds: 1)),
        ),
        DokunmaKarari.tanit,
      );
    });

    test('tanıtım cümlesi', () {
      expect(
        tanitimCumlesi(
          'Hatırlatma kur',
          'Son okutulan ilaç için hatırlatma kurar',
        ),
        'Hatırlatma kur. Son okutulan ilaç için hatırlatma kurar. '
        'Çalıştırmak için iki kez dokunun.',
      );
      expect(
        tanitimCumlesi('Yardım?', ''),
        'Yardım? Çalıştırmak için iki kez dokunun.',
      );
    });

    test('ayar açık ve TalkBack kapalıyken tanıtır; değilse çalıştırır', () {
      var ayar = true, talkBack = false;
      final soylenen = <String>[];
      var calisma = 0;
      final d = DokunarakDinle(
        ayarAcik: () => ayar,
        ekranOkuyucuAcik: () => talkBack,
      )..soyleyici = (m) async => soylenen.add(m);
      final tus = Object();
      void dokun() => d.dokunuldu(
        tus: tus,
        ad: 'Aldım',
        aciklama: 'İlacınızı aldığınızı kaydeder',
        eylem: () => calisma++,
      );

      dokun();
      expect(calisma, 0);
      expect(soylenen.single, startsWith('Aldım. İlacınızı aldığınızı'));
      dokun();
      expect(calisma, 1);

      // TalkBack açılınca mod devre dışı: tek dokunuş çalıştırır.
      talkBack = true;
      expect(d.etkin, isFalse);
      dokun();
      expect(calisma, 2);

      // Ayar kapalıyken de tek dokunuş çalıştırır.
      talkBack = false;
      ayar = false;
      dokun();
      expect(calisma, 3);
      expect(soylenen.length, 1);
    });
  });

  group('Yardım ve rehber', () {
    test('dört ekranın ayrı yardım metni var', () {
      final metinler = {
        for (final e in [
          YardimEkrani.anaEkran,
          YardimEkrani.ayarlar,
          YardimEkrani.hatirlatmaKur,
          YardimEkrani.hatirlatmalarim,
        ])
          yardimMetni(e, dokunarakDinle: false),
      };
      expect(metinler.length, 4);
      expect(
        yardimMetni(YardimEkrani.anaEkran, dokunarakDinle: true),
        endsWith(dokunarakDinleAciklamasi),
      );
      expect(
        yardimMetni(YardimEkrani.anaEkran, dokunarakDinle: false),
        isNot(contains('iki kez dokununca')),
      );
    });

    test('rehber 4-5 adımda istenen konuları anlatır', () {
      expect(rehberAdimlari.length, inInclusiveRange(4, 5));
      expect(rehberAdimlari.map((a) => a.baslik), [
        'İlaç okutma',
        'Hatırlatma kur',
        'Aldım',
        'Hatırlatmalarım',
        'Yardım',
      ]);
      expect(rehberAdimMetni(0), startsWith('Adım 1, toplam 5. İlaç okutma.'));
      // "Atla" tuşu kaldırıldı; rehber de her ekran gibi sol üstteki Geri
      // ile kapanır.
      expect(
        rehberAdimMetni(0),
        endsWith('Rehberi kapatmak için sol üstteki Geri tuşuna basın.'),
      );
      expect(rehberAdimMetni(4), endsWith('Bitir tuşuna basın.'));
      expect(
        rehberAdimMetni(0, dokunarakDinle: true),
        contains(dokunarakDinleAciklamasi),
      );
      expect(
        rehberAdimMetni(1, dokunarakDinle: true),
        isNot(contains(dokunarakDinleAciklamasi)),
      );
    });
  });

  group('Hatırlatma notu', () {
    Hatirlatma coraspin({String? not}) => Hatirlatma(
      id: 1,
      saat: 9,
      dakika: 0,
      gtin: '08699546130238',
      ilacAdi: 'CORASPIN 100 MG 30 ENTERIK KAPLI TABLET',
      not: not,
    );

    test('not, ilacın adından sonra olduğu gibi okunur', () {
      expect(
        coraspin(not: 'mavi kutudaki').almaZamaniCumlesi,
        'Saat 09:00. Coraspin 100 miligram alma zamanı. Notunuz: mavi '
        'kutudaki.',
      );
      expect(
        coraspin().almaZamaniCumlesi,
        'Saat 09:00. Coraspin 100 miligram alma zamanı.',
      );
      // Notun kendi noktalaması korunur, yenisi eklenmez.
      expect(coraspin(not: 'tok karnına!').notCumlesi, 'Notunuz: tok karnına!');
    });

    test('bildirim metninde de not var', () {
      expect(
        HatirlatmaServisi.bildirimMetni(coraspin(not: 'mavi kutudaki')),
        endsWith('Notunuz: mavi kutudaki.'),
      );
    });

    test('ajanda okunurken not söylenir', () {
      final a = Ajanda([
        coraspin(not: 'mavi kutudaki'),
        const Hatirlatma(id: 2, saat: 21, dakika: 0, ilacAdi: 'PAROL 500 MG'),
      ]);
      expect(
        a.okunacakMetin(),
        "2 hatırlatmanız var. Sabah 09:00'da Coraspin 100 miligram. Notunuz: "
        "mavi kutudaki. Akşam 21:00'de Parol 500 miligram.",
      );
    });

    test('not temizlenir ama değiştirilmez; boş not yok sayılır', () {
      expect(Hatirlatma.notuTemizle('  mavi\n kutudaki  '), 'mavi kutudaki');
      expect(Hatirlatma.notuTemizle('   '), isNull);
      expect(Hatirlatma.notuTemizle(null), isNull);
      expect(Hatirlatma.notuTemizle('a' * 300)!.length, Hatirlatma.notSiniri);
    });

    test('eski kayıtlar (not alanı olmadan) okunur', () {
      final eski = jsonEncode([
        {
          'id': 1,
          'saat': 9,
          'dakika': 0,
          'gtin': '08699546130238',
          'ilacAdi': 'CORASPIN 100 MG 30 ENTERIK KAPLI TABLET',
          'sonAlim': null,
          'sonErteleme': null,
          'sonKullanma': null,
        },
      ]);
      final h = Ajanda.jsondan(eski).sirali.single;
      expect(h.not, isNull);
      expect(h.jsona().containsKey('not'), isFalse);
      final notlu = h.kopyala(not: 'mavi kutudaki');
      final geri = Hatirlatma.jsondan(
        jsonDecode(jsonEncode(notlu.jsona())) as Map<String, dynamic>,
      );
      expect(geri.not, 'mavi kutudaki');
      expect(geri.kopyala(notuSil: true).not, isNull);
      // Başka bir alan değişince not korunur.
      expect(notlu.kopyala(sonAlim: DateTime(2026)).not, 'mavi kutudaki');
    });

    test('aynı saat ve ilaç yeniden eklenince not güncellenir', () {
      final a = Ajanda();
      a.ekle(saat: 9, dakika: 0, gtin: 'x', ilacAdi: 'PAROL 500 MG');
      final ikinci = a.ekle(
        saat: 9,
        dakika: 0,
        gtin: 'x',
        ilacAdi: 'PAROL 500 MG',
        not: 'beyaz kutu',
      );
      expect(ikinci.yeni, isFalse);
      expect(a.sirali.single.not, 'beyaz kutu');
    });

    test('nota tıbbi bir şey eklenmez: söylenen not aynen okunur', () {
      const not = 'mavi kutudaki';
      final cumle = coraspin(not: not).almaZamaniCumlesi;
      expect(cumle.substring(cumle.indexOf('Notunuz: ')), 'Notunuz: $not.');
    });
  });

  test('bildirimdeki erteleme düğmesi süreyi gösterir', () {
    expect(HatirlatmaServisi.erteleDugmesiYazisi(5), 'Ertele (5 dakika)');
    expect(HatirlatmaServisi.erteleDugmesiYazisi(15), 'Ertele (15 dakika)');
  });
}
