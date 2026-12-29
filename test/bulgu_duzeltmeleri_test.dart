/// Test raporundaki bulguların düzeltmeleri: aynı saatte iki ilaç varken
/// ada göre seçme, cümle başlarının büyük harfle yazılması ve bildirim
/// saat diliminin telefonun saatine göre seçilmesi.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:ilac_asistani/ajanda.dart';
import 'package:ilac_asistani/hatirlatma_servisi.dart';
import 'package:ilac_asistani/turkce.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  group('Aynı saatteki hatırlatmalardan ada göre seçme', () {
    final ajanda = Ajanda();
    final coraspin = ajanda
        .ekle(
          saat: 9,
          dakika: 0,
          gtin: '08699546130238',
          ilacAdi: 'CORASPIN 100 MG 30 ENTERIK KAPLI TABLET',
        )
        .hatirlatma;
    final majezik = ajanda
        .ekle(
          saat: 9,
          dakika: 0,
          gtin: '08699536090122',
          ilacAdi: 'MAJEZIK 100 MG 30 FILM TABLET',
        )
        .hatirlatma;
    final ikisi = [coraspin, majezik];

    test('söylenen ilacın adı seçilir', () {
      expect(Ajanda.adaGoreSec(ikisi, 'majezik olanı'), [majezik]);
      expect(Ajanda.adaGoreSec(ikisi, 'Coraspini sil'), [coraspin]);
      expect(Ajanda.adaGoreSec(ikisi, 'CORASPIN'), [coraspin]);
    });

    test('ad geçmezse ya da yalnızca birim söylenirse hiçbiri seçilmez', () {
      expect(Ajanda.adaGoreSec(ikisi, 'bilmiyorum'), isEmpty);
      expect(Ajanda.adaGoreSec(ikisi, '100 miligram olan'), isEmpty);
    });

    test('aynı saatte olup olmadığı', () {
      expect(Ajanda.ayniSaatte(ikisi), isTrue);
      final aksam = ajanda
          .ekle(saat: 21, dakika: 0, ilacAdi: 'PAROL')
          .hatirlatma;
      expect(Ajanda.ayniSaatte([coraspin, aksam]), isFalse);
    });
  });

  test('cümle başı Türkçeye uygun büyük harfle başlar', () {
    expect(buyukHarfleBasla('sabah'), 'Sabah');
    expect(buyukHarfleBasla('öğlen'), 'Öğlen');
    expect(buyukHarfleBasla('ilaç'), 'İlaç');
    expect(buyukHarfleBasla('ılık'), 'Ilık');
    expect(buyukHarfleBasla(''), '');
  });

  group('Bildirim saat dilimi telefonun saat farkına göre seçilir', () {
    setUpAll(HatirlatmaServisi.saatDilimiHazirla);

    test('Türkiye (UTC+3) → Europe/Istanbul', () {
      expect(
        HatirlatmaServisi.saatDilimiSec(const Duration(hours: 3)).name,
        'Europe/Istanbul',
      );
    });

    test('tam saatlik başka farklar → o farkı taşıyan dilim', () {
      for (final saat in [-5, 0, 1, 9]) {
        final yer = HatirlatmaServisi.saatDilimiSec(Duration(hours: saat));
        expect(
          tz.TZDateTime.now(yer).timeZoneOffset,
          Duration(hours: saat),
          reason: yer.name,
        );
      }
    });

    test('yarım saatlik fark (UTC+5:30)', () {
      final yer = HatirlatmaServisi.saatDilimiSec(
        const Duration(hours: 5, minutes: 30),
      );
      expect(
        tz.TZDateTime.now(yer).timeZoneOffset,
        const Duration(hours: 5, minutes: 30),
      );
    });
  });
}
