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
    expect(find.text('Coraspin 100 miligram'), findsOneWidget);
    await bas(tester, telefon, 'Saat: Sabah 09:00');
    expect(find.text('09:00'), findsOneWidget);
    // Hazır saat: 09:00 → 12:00 → 20:00; sonra 15'er dakika.
    await bas(tester, telefon, 'Hazır saat');
    await bas(tester, telefon, 'Hazır saat');
    expect(find.text('20:00'), findsOneWidget);
    await bas(tester, telefon, 'Daha erken');
    await bas(tester, telefon, 'Daha erken');
    await bas(tester, telefon, 'Daha erken');
    await bas(tester, telefon, 'Daha erken');
    await bas(tester, telefon, 'Daha geç');
    expect(find.text('19:15'), findsOneWidget);
    await bas(tester, telefon, 'Tamam');
    expect(find.text('Saat: Akşam 19:15'), findsOneWidget);
    await bas(tester, telefon, 'Kaydet', saniye: 3);

    expect(
      telefon.dokum.soylenenler.last,
      startsWith('Hatırlatma kuruldu. Her gün 19:15'),
    );
    expect(
      await hatirlatmalardaVar(tester, telefon, 'Coraspin 100 miligram'),
      isTrue,
    );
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

  testWidgets('b3: saat seçerken "Geri"', (tester) async {
    await uygulamayiAc(tester, telefon);
    await kutuyuTut(
      tester,
      telefon,
      karekod(majezikGtin, uzakTarih),
      'Majezik kutusunun karekodunu tuttu',
    );
    await bas(tester, telefon, 'Hatırlatma kur');
    await bas(tester, telefon, 'Geri');
    expect(telefon.dokum.soylenenler.last, 'Hatırlatma kurulmadı.');
    expect(
      await hatirlatmalardaVar(tester, telefon, 'Hatırlatmalarım (0)'),
      isTrue,
    );
    telefon.dokum.kaydet('b3', 'b3. Saat seçerken "Geri"');
    await uygulamayiKapat(tester);
  }, variant: android);
}
