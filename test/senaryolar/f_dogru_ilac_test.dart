/// Senaryo f: hatırlatma saatinde doğru ve yanlış kutu okutma.
library;

import 'package:flutter_test/flutter_test.dart';

import 'ortak.dart';
import 'sahte_telefon.dart';

void main() {
  setUp(hafizayiTemizle);

  testWidgets('f1: bildirime dokunduktan sonra doğru ve yanlış kutu', (
    tester,
  ) async {
    final simdi = DateTime.now();
    final id = await tester.runAsync(
      () => hatirlatmaEkle(saat: simdi.hour, dakika: simdi.minute),
    );
    final telefon = SahteTelefon(kameraIzni: true, acilisBildirimi: yuk(id!));
    telefon.dokum.olay(
      'Coraspin hatırlatmasının saati geldi, bildirime dokunuldu',
    );
    await uygulamayiAc(tester, telefon);
    await kutuyuTut(
      tester,
      telefon,
      karekod(majezikGtin, uzakTarih),
      'yanlışlıkla Majezik kutusunu kameraya tuttu',
    );
    expect(
      telefon.dokum.soylenenler.last,
      'Majezik 100 miligram. Son kullanma tarihi Mart 2027. Dikkat, bu '
      'hatırlatılan ilaç değil. Şu an hatırlatılan: Coraspin 100 miligram.',
    );
    await kutuyuTut(
      tester,
      telefon,
      karekod(coraspinGtin, uzakTarih),
      'Coraspin kutusunu kameraya tuttu',
    );
    expect(
      telefon.dokum.soylenenler.last,
      'Coraspin 100 miligram. Son kullanma tarihi Mart 2027. Evet, doğru '
      'ilaç.',
    );
    telefon.dokum.kaydet('f1', 'f1. Doğru ilaç kontrolü (bildirimden sonra)');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('f2: bildirime dokunmadan, hatırlatma saati civarında', (
    tester,
  ) async {
    final simdi = DateTime.now();
    await tester.runAsync(
      () => hatirlatmaEkle(saat: simdi.hour, dakika: simdi.minute),
    );
    final telefon = SahteTelefon(kameraIzni: true);
    telefon.dokum.olay('Coraspin hatırlatmasının saati şu an');
    await uygulamayiAc(tester, telefon);
    await kutuyuTut(
      tester,
      telefon,
      parolBarkodu,
      'Parol kutusunun barkodunu tuttu',
    );
    expect(
      telefon.dokum.soylenenler.last,
      endsWith(
        'Dikkat, bu hatırlatılan ilaç değil. Şu an hatırlatılan: '
        'Coraspin 100 miligram.',
      ),
    );
    telefon.dokum.kaydet('f2', 'f2. Doğru ilaç kontrolü (saat civarında)');
    await uygulamayiKapat(tester);
  }, variant: android);
}
