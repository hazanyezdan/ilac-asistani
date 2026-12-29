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

  testWidgets('f3: "Aldım" dedikten sonra başka ilaç okutma (canlı '
      'gösterimdeki sorun)', (tester) async {
    final simdi = DateTime.now();
    final id = await tester.runAsync(
      () => hatirlatmaEkle(saat: simdi.hour, dakika: simdi.minute),
    );
    final telefon = SahteTelefon(kameraIzni: true, acilisBildirimi: yuk(id!));
    telefon.dokum.olay(
      'Coraspin hatırlatmasının saati geldi, bildirime dokunuldu',
    );
    await uygulamayiAc(tester, telefon);
    await bas(tester, telefon, 'Aldım');
    expect(telefon.dokum.soylenenler.last, startsWith('Kaydedildi.'));
    await kutuyuTut(
      tester,
      telefon,
      karekod(majezikGtin, uzakTarih),
      'Aldım dedikten sonra Majezik kutusunu kameraya tuttu',
    );
    expect(
      telefon.dokum.soylenenler.last,
      'Majezik 100 miligram. Son kullanma tarihi Mart 2027.',
      reason: 'alınmış hatırlatma için uyarı verilmemeli',
    );
    // Hatırlatma silinmedi; listede bugün alındığı yazıyor ve okunuyor.
    final saat =
        '${simdi.hour.toString().padLeft(2, '0')}:'
        '${simdi.minute.toString().padLeft(2, '0')}';
    await menudenSec(tester, telefon, 'Hatırlatmalarım');
    expect(await listedeVar(tester, 'Bugün alındı, saat '), isTrue);
    expect(
      find.bySemanticsLabel(RegExp('Bugün alındı, saat $saat')),
      findsOneWidget,
    );
    telefon.dokum.olay('listede "Bugün alındı, saat $saat" yazıyor');
    // Hatırlatmalarım ekranı açılınca liste okunur.
    expect(
      telefon.dokum.soylenenler.last,
      contains('Coraspin 100 miligram. Bugün alındı, saat $saat.'),
    );
    telefon.dokum.kaydet('f3', 'f3. Aldım sonrası başka ilaç okutma');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('f4: iki bekleyen hatırlatma; ikisi de doğru, alınan '
      'beklenmez', (tester) async {
    final simdi = DateTime.now();
    final id = await tester.runAsync(
      () => hatirlatmaEkle(saat: simdi.hour, dakika: simdi.minute),
    );
    await tester.runAsync(
      () => hatirlatmaEkle(
        saat: simdi.hour,
        dakika: simdi.minute,
        gtin: majezikGtin,
        ad: 'MAJEZIK 100 MG 15 FILM TABLET',
      ),
    );
    final telefon = SahteTelefon(kameraIzni: true, acilisBildirimi: yuk(id!));
    telefon.dokum.olay(
      'aynı saatte Coraspin ve Majezik hatırlatması var; Coraspin '
      'bildirimine dokunuldu',
    );
    await uygulamayiAc(tester, telefon);
    await kutuyuTut(
      tester,
      telefon,
      karekod(majezikGtin, uzakTarih),
      'önce Majezik kutusunu tuttu',
    );
    expect(telefon.dokum.soylenenler.last, endsWith('Evet, doğru ilaç.'));
    await bas(tester, telefon, 'Aldım');
    await kutuyuTut(
      tester,
      telefon,
      karekod(majezikGtin, DateTime(2028, 1, 31)),
      'Coraspin için Aldım dedi, sonra yine Majezik kutusunu tuttu',
    );
    expect(telefon.dokum.soylenenler.last, endsWith('Evet, doğru ilaç.'));
    telefon.dokum.kaydet('f4', 'f4. İki bekleyen hatırlatma');
    await uygulamayiKapat(tester);
  }, variant: android);
}
