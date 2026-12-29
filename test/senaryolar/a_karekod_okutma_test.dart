/// Senaryo a: ilaç karekodu ve barkod okutma.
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

  testWidgets('a1: listede olan ilacın karekodu', (tester) async {
    await uygulamayiAc(tester, telefon);
    await kutuyuTut(
      tester,
      telefon,
      karekod(coraspinGtin, uzakTarih),
      'Coraspin kutusunun karekodunu kameraya tuttu',
    );
    expect(
      telefon.dokum.soylenenler.last,
      'Coraspin 100 miligram. Son kullanma tarihi Mart 2027.',
    );
    // Not: Okuma sonrası titreşim, titreşim eklentisi bilgisayarda "titreşim
    // motoru yok" dediği için testte ölçülemez (raporda belirtildi).
    telefon.dokum.kaydet('a1', 'a1. Listede olan ilacın karekodu');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('a2: listede olmayan ilacın karekodu', (tester) async {
    await uygulamayiAc(tester, telefon);
    await kutuyuTut(
      tester,
      telefon,
      karekod(listedeOlmayanGtin, uzakTarih),
      'listede olmayan bir ilacın karekodunu tuttu',
    );
    expect(
      telefon.dokum.soylenenler.last,
      'İlaç karekodu okundu ama ilacın adı listede yok. Son kullanma '
      'tarihi Mart 2027.',
    );
    telefon.dokum.kaydet('a2', 'a2. Listede olmayan ilacın karekodu');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('a3: son kullanma tarihi geçmiş ilaç', (tester) async {
    await uygulamayiAc(tester, telefon);
    await kutuyuTut(
      tester,
      telefon,
      karekod(majezikGtin, DateTime(2025, 1, 31)),
      'tarihi Ocak 2025\'te geçmiş Majezik kutusunu tuttu',
    );
    expect(
      telefon.dokum.soylenenler.last,
      'Majezik 100 miligram. Dikkat! Bu ilacın son kullanma tarihi geçmiş. '
      'Son kullanma tarihi Ocak 2025.',
    );
    telefon.dokum.kaydet('a3', 'a3. Son kullanma tarihi geçmiş ilaç');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('a4: son kullanma tarihine 30 günden az kalmış ilaç', (
    tester,
  ) async {
    final bugun = DateTime.now();
    final skt = DateTime(bugun.year, bugun.month, bugun.day + 16);
    await uygulamayiAc(tester, telefon);
    await kutuyuTut(
      tester,
      telefon,
      karekod(coraspinGtin, skt),
      'son kullanma tarihine 16 gün kalmış Coraspin kutusunu tuttu',
    );
    final son = telefon.dokum.soylenenler.last;
    expect(son, startsWith('Coraspin 100 miligram. Son kullanma tarihi '));
    expect(son, endsWith('Dikkat, son kullanma tarihine 16 gün kaldı.'));
    telefon.dokum.kaydet('a4', 'a4. Son kullanma tarihine 16 gün kalmış ilaç');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('a5: kutudaki normal barkod', (tester) async {
    await uygulamayiAc(tester, telefon);
    await kutuyuTut(
      tester,
      telefon,
      parolBarkodu,
      'Parol kutusunun normal (çizgili) barkodunu tuttu',
    );
    expect(
      telefon.dokum.soylenenler.last,
      'Parol 500 miligram. Barkod okundu.',
    );
    await kutuyuTut(
      tester,
      telefon,
      '4006381333931',
      'ilaç olmayan bir ürünün barkodunu tuttu',
    );
    expect(
      telefon.dokum.soylenenler.last,
      'Barkod okundu: 4 0 0 6 3 8 1 3 3 3 9 3 1',
    );
    telefon.dokum.kaydet('a5', 'a5. Normal barkod');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('a6: aynı kutu kamerada durunca tekrar tekrar söylenmez', (
    tester,
  ) async {
    await uygulamayiAc(tester, telefon);
    final kod = karekod(coraspinGtin, uzakTarih);
    await kutuyuTut(tester, telefon, kod, 'Coraspin kutusunu tuttu');
    final adet = telefon.dokum.soylenenler.length;
    await kutuyuTut(tester, telefon, kod, 'kutuyu kamerada tutmaya devam etti');
    expect(telefon.dokum.soylenenler.length, adet);
    telefon.dokum.kaydet('a6', 'a6. Aynı kutu 5 saniye içinde tekrar okunursa');
    await uygulamayiKapat(tester);
  }, variant: android);
}
