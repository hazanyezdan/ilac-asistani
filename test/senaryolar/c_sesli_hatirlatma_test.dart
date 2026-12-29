/// Senaryo c: sesli komutla hatırlatma kurma.
library;

import 'package:flutter_test/flutter_test.dart';

import 'ortak.dart';
import 'sahte_telefon.dart';

void main() {
  late SahteTelefon telefon;
  setUp(() {
    hafizayiTemizle();
    telefon = SahteTelefon(kameraIzni: true);
  });

  Future<void> sesliKur(
    WidgetTester tester,
    List<String?> soylenecekler,
  ) async {
    await uygulamayiAc(tester, telefon);
    await kutuyuTut(
      tester,
      telefon,
      karekod(coraspinGtin, uzakTarih),
      'Coraspin kutusunun karekodunu kameraya tuttu',
    );
    telefon.soylenecekler.addAll(soylenecekler);
    await bas(tester, telefon, 'Sesli komut ver', saniye: 30);
  }

  final ornekler = {
    'c1': ('her gün saat dokuzda hatırlat', 'sabah 09:00', '09:00'),
    'c2': ('her gün akşam sekizde hatırlat', 'akşam 20:00', '20:00'),
    'c3': ('dokuz buçukta hatırlat', 'sabah 09:30', '09:30'),
  };
  for (final MapEntry(key: ad, value: (komut, onay, saat))
      in ornekler.entries) {
    testWidgets('$ad: "$komut"', (tester) async {
      await sesliKur(tester, [komut, 'evet']);
      final s = telefon.dokum.soylenenler;
      expect(
        s,
        contains(
          'Coraspin 100 miligram için her gün $onay\'da hatırlatma '
                  'kurulsun mu?'
              .replaceAll("20:00'da", "20:00'de"),
        ),
      );
      expect(s.last, startsWith('Hatırlatma kuruldu. Her gün $saat'));
      expect(
        await hatirlatmalardaVar(tester, telefon, '$saat  Coraspin'),
        isTrue,
      );
      telefon.dokum.kaydet(ad, '$ad. Sesli komut: "$komut"');
      await uygulamayiKapat(tester);
    }, variant: android);
  }

  testWidgets('c4: anlaşılmayan bir cümle', (tester) async {
    await sesliKur(tester, ['bugün hava çok güzel']);
    expect(
      telefon.dokum.soylenenler.last,
      'Anlayamadım. Komutları duymak için yardım deyin.',
    );
    telefon.dokum.kaydet('c4', 'c4. Anlaşılmayan bir cümle');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets(
    'c5: "hatırlatma kur" deyip saati anlaşılmayan bir şey söylemek',
    (tester) async {
      await sesliKur(tester, ['hatırlatma kur', 'bilmiyorum', 'şey']);
      expect(
        telefon.dokum.soylenenler.last,
        startsWith('Saati anlayamadım, hatırlatma kurmadım.'),
      );
      expect(
        await hatirlatmalardaVar(tester, telefon, 'Hatırlatmalarım (0)'),
        isTrue,
      );
      telefon.dokum.kaydet('c5', 'c5. Saat anlaşılmazsa');
      await uygulamayiKapat(tester);
    },
    variant: android,
  );

  testWidgets('c6: onaya "hayır, akşam dokuzda" demek', (tester) async {
    await sesliKur(tester, [
      'her gün saat dokuzda hatırlat',
      'hayır akşam dokuzda',
      'evet',
    ]);
    expect(
      telefon.dokum.soylenenler.last,
      startsWith('Hatırlatma kuruldu. Her gün 21:00'),
    );
    telefon.dokum.kaydet('c6', 'c6. Onayda saati değiştirmek');
    await uygulamayiKapat(tester);
  }, variant: android);
}
