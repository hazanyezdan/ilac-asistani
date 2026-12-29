import 'package:flutter_test/flutter_test.dart';
import 'package:ilac_asistani/hatirlatma_kur_sayfasi.dart';
import 'package:ilac_asistani/komutlar.dart';
import 'package:ilac_asistani/saat_ayristir.dart';
import 'package:ilac_asistani/turkce.dart';

void main() {
  const coraspin = (
    gtin: '08699546130238',
    ad: 'CORASPIN 100 MG 30 ENTERIK KAPLI TABLET',
    skt: null,
  );
  const majezik = (
    gtin: '08699536090122',
    ad: 'MAJEZIK 100 MG 30 FILM TABLET',
    skt: null,
  );

  group('listeYaz', () {
    test('Türkçe sayar', () {
      expect(listeYaz([]), '');
      expect(listeYaz(['A']), 'A');
      expect(listeYaz(['A', 'B']), 'A ve B');
      expect(listeYaz(['A', 'B', 'C']), 'A, B ve C');
    });
  });

  group('HatirlatmaTaslagi', () {
    test('ilk ilaçla ve sabah 09:00 ile başlar', () {
      final t = HatirlatmaTaslagi(coraspin);
      expect(t.ilaclar, [coraspin]);
      expect(t.saatYazisi, 'Sabah 09:00');
      expect(
        t.acilisCumlesi,
        'Hatırlatma kur ekranı. Coraspin 100 miligram. Saat: Sabah 09:00.',
      );
    });

    test('ilaçlar dozuyla birlikte sayılır', () {
      final t = HatirlatmaTaslagi(coraspin)..ekle(majezik);
      expect(
        t.ilacCumlesi,
        '2 ilaç: Coraspin 100 miligram ve Majezik 100 miligram',
      );
    });

    test('aynı ilaç iki kez eklenmez', () {
      final t = HatirlatmaTaslagi(coraspin);
      expect(t.ekle(coraspin), isFalse);
      expect(t.ilaclar, hasLength(1));
    });

    test('en fazla ${HatirlatmaTaslagi.enFazla} ilaç', () {
      final t = HatirlatmaTaslagi(coraspin);
      for (var i = 1; i < HatirlatmaTaslagi.enFazla; i++) {
        expect(t.ekle((gtin: 'g$i', ad: null, skt: null)), isTrue);
      }
      expect(t.doluMu, isTrue);
      expect(t.ekle(majezik), isFalse);
    });

    test('son eklenen çıkarılır, ilk ilaç çıkarılmaz', () {
      final t = HatirlatmaTaslagi(coraspin)..ekle(majezik);
      expect(t.sonuncuyuCikar(), majezik);
      expect(t.sonuncuyuCikar(), isNull);
      expect(t.ilaclar, [coraspin]);
    });

    test('adı listede olmayan ilaç da söylenir', () {
      final t = HatirlatmaTaslagi(coraspin)
        ..ekle((gtin: 'x', ad: null, skt: null))
        ..saat = const SaatBilgisi(20, 30);
      expect(t.adlar, 'Coraspin 100 miligram ve adı listede olmayan ilaç');
      expect(t.saatYazisi, 'Akşam 20:30');
    });
  });

  group('Sesli komutlar', () {
    test('"başka ilaç ekle"', () {
      for (final c in ['başka ilaç ekle', 'ilaç ekle', 'bir kutu daha ekle']) {
        expect(komutuTani(c).tur, KomutTuru.ilacEkle, reason: c);
      }
    });

    test('"not ekle" ilaç eklemeyle karışmaz', () {
      expect(
        komutuTani('dokuzdaki hatırlatmaya not ekle').tur,
        KomutTuru.notEkle,
      );
    });

    test('"hepsi için hatırlat" çoklu hatırlatmadır', () {
      final k = komutuTani(
        'okuttuğum ilaçların hepsi için akşam sekizde hatırlat',
      );
      expect(k.tur, KomutTuru.hatirlatmaKur);
      expect(k.coklu, isTrue);
      expect(k.saat?.saat, 20);
      final tek = komutuTani('her gün saat dokuzda hatırlat');
      expect(tek.tur, KomutTuru.hatirlatmaKur);
      expect(tek.coklu, isFalse);
    });

    test('"hatırlatmaların hepsini oku" ayrıntı okumadır', () {
      expect(
        komutuTani('hatırlatmaların hepsini oku').tur,
        KomutTuru.ayrintiOku,
      );
    });
  });
}
