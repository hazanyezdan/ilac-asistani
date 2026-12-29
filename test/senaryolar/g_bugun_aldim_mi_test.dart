/// Senaryo g: "Bugün ilacımı aldım mı?"
library;

import 'package:flutter_test/flutter_test.dart';

import 'ortak.dart';
import 'sahte_telefon.dart';

String saatYaz(DateTime t) =>
    '${'${t.hour}'.padLeft(2, '0')}:${'${t.minute}'.padLeft(2, '0')}';

void main() {
  setUp(hafizayiTemizle);

  testWidgets('g1: hiç kayıt yokken ve "Aldım"dan sonra', (tester) async {
    final simdi = DateTime.now();
    final id = await tester.runAsync(
      () => hatirlatmaEkle(saat: simdi.hour, dakika: simdi.minute),
    );
    final telefon = SahteTelefon(acilisBildirimi: yuk(id!));
    telefon.dokum.olay('hatırlatma saati geldi, bildirime dokunuldu');
    await uygulamayiAc(tester, telefon);
    await bas(tester, telefon, 'Bugün ilacımı aldım mı?');
    expect(telefon.dokum.soylenenler.last, contains('aldım kaydı yok'));
    await bas(tester, telefon, 'Aldım', saniye: 3);
    await bas(tester, telefon, 'Bugün ilacımı aldım mı?');
    final cevap = telefon.dokum.soylenenler.last;
    expect(cevap, startsWith('Bugünkü kayıtlarınız.'));
    expect(cevap, contains('Coraspin 100 miligram: aldınız, saat'));
    telefon.dokum.kaydet('g1', 'g1. "Bugün ilacımı aldım mı?"');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('g2: sesle sorma ve hatırlatma dışında "aldım"', (tester) async {
    final telefon = SahteTelefon();
    await tester.runAsync(() => hatirlatmaEkle(saat: 23, dakika: 55));
    await uygulamayiAc(tester, telefon);
    telefon.soylenecekler.add('aldım');
    await bas(tester, telefon, 'Sesli komut ver', saniye: 5);
    telefon.soylenecekler.add('bugün ilacımı aldım mı');
    await bas(tester, telefon, 'Sesli komut ver', saniye: 5);
    expect(
      telefon.dokum.soylenenler.last,
      contains('hatırlatma dışında 1 aldım kaydı var'),
    );
    telefon.dokum.kaydet('g2', 'g2. Sesle "aldım" ve "bugün aldım mı"');
    await uygulamayiKapat(tester);
  }, variant: android);
}
