/// Senaryo l: uygulama hiçbir cümlede doz önerisi ya da tıbbi tavsiye
/// vermez.
///
/// Her senaryonun dökümü kaydedilirken de aynı kontrol yapılır
/// ([KonusmaDokumu.kaydet]). Burada ayrıca uygulama kodundaki bütün
/// yazılar ve kutu yazısından tahmin cümleleri taranır.
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ilac_asistani/ilac_veritabani.dart';
import 'package:ilac_asistani/yazi_eslestirme.dart';

import 'sahte_telefon.dart';

void main() {
  test('l1: denetim kuralı doz önerisini yakalar', () {
    expect(tibbiTavsiyeVarMi('Günde 2 tablet alın.'), isTrue);
    expect(tibbiTavsiyeVarMi('Dozu artırın.'), isTrue);
    expect(tibbiTavsiyeVarMi('Doktorunuza danışın.'), isTrue);
    expect(
      tibbiTavsiyeVarMi(
        'Coraspin 100 miligram. Son kullanma tarihi Mart 2027.',
      ),
      isFalse,
    );
  });

  test('l2: uygulama kodundaki hiçbir cümle tıbbi tavsiye içermez', () {
    final bulunanlar = <String>[];
    final yazi = RegExp(r"'((?:[^'\\]|\\.)*)'");
    for (final dosya in Directory('lib').listSync().whereType<File>()) {
      for (final satir in dosya.readAsLinesSync()) {
        final kod = satir.trimLeft();
        if (kod.startsWith('//')) continue;
        for (final m in yazi.allMatches(kod)) {
          final metin = m.group(1)!;
          if (tibbiTavsiyeVarMi(metin)) {
            bulunanlar.add('${dosya.path}: $metin');
          }
        }
      }
    }
    expect(bulunanlar, isEmpty);
  });

  test('l3: kutu yazısından tahmin "muhtemelen" der, öneri vermez', () {
    final db = IlacVeritabani.metindenOlustur(
      File('assets/ilaclar.tsv').readAsStringSync(),
    );
    for (final kutu in [
      'CORASPIN 100 mg\n30 enterik kaplı tablet\nGünde 1 tablet',
      'Majezik\n100 mg film tablet',
      'PAROL 500 mg tablet parasetamol',
    ]) {
      final e = yazidanIlacBul(kutu, db.markaIndeksi);
      expect(e, isNotNull, reason: kutu);
      expect(e!.cumle, contains('muhtemelen'));
      expect(tibbiTavsiyeVarMi(e.cumle), isFalse, reason: e.cumle);
    }
    final dokum = KonusmaDokumu()
      ..kullanici(
        'kutunun ön yüzünü (CORASPIN 100 mg) 10 saniye kameraya tuttu',
      )
      ..uygulama(yazidanIlacBul('CORASPIN 100 mg', db.markaIndeksi)!.cumle)
      ..olay('karekod okunamayınca kutu yazısından tahmin');
    dokum.kaydet('l3', 'l3. Kutu yazısından tahmin cümlesi');
  });
}
