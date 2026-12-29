/// Senaryo b: "Hatırlatma kur" tuşu ile saat seçip hatırlatma kurma.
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

  testWidgets('b1: ilaç okutup tuşlarla saat seçerek hatırlatma kurma', (
    tester,
  ) async {
    await uygulamayiAc(tester, telefon);
    await kutuyuTut(
      tester,
      telefon,
      karekod(coraspinGtin, uzakTarih),
      'Coraspin kutusunun karekodunu kameraya tuttu',
    );
    await bas(tester, telefon, 'Hatırlatma kur');
    expect(find.text('09:00'), findsOneWidget);
    await bas(tester, telefon, 'Akşam 20:00');
    await bas(tester, telefon, 'Dakika +');
    await bas(tester, telefon, 'Dakika +');
    await bas(tester, telefon, 'Saat –');
    expect(find.text('19:10'), findsOneWidget);
    await bas(tester, telefon, 'Kaydet', saniye: 3);

    expect(
      telefon.dokum.soylenenler.last,
      startsWith('Hatırlatma kuruldu. Her gün 19:10'),
    );
    expect(await listedeVar(tester, 'Coraspin 100 miligram'), isTrue);
    expect(telefon.dinlemeSayisi, 0, reason: 'mikrofon açılmamalı');
    telefon.dokum.kaydet('b1', 'b1. "Hatırlatma kur" tuşuyla saat seçme');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('b2: hiç ilaç okutulmadan "Hatırlatma kur"', (tester) async {
    await uygulamayiAc(tester, telefon);
    await bas(tester, telefon, 'Hatırlatma kur');
    expect(telefon.dokum.soylenenler.last, 'Önce ilacın karekodunu okutun.');
    expect(find.text('Kaydet'), findsNothing);
    telefon.dokum.kaydet('b2', 'b2. İlaç okutulmadan "Hatırlatma kur"');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('b3: saat seçerken "Vazgeç"', (tester) async {
    await uygulamayiAc(tester, telefon);
    await kutuyuTut(
      tester,
      telefon,
      karekod(majezikGtin, uzakTarih),
      'Majezik kutusunun karekodunu tuttu',
    );
    await bas(tester, telefon, 'Hatırlatma kur');
    await bas(tester, telefon, 'Vazgeç');
    expect(telefon.dokum.soylenenler.last, 'Hatırlatma kurulmadı.');
    expect(await listedeVar(tester, 'Hatırlatmalarım (0)'), isTrue);
    telefon.dokum.kaydet('b3', 'b3. Saat seçerken "Vazgeç"');
    await uygulamayiKapat(tester);
  }, variant: android);
}
