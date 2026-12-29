/// Senaryo d: bildirimlerin hangi saatlere kurulduğu, "Aldım" ve "Ertele".
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:ilac_asistani/hatirlatma_servisi.dart';
import 'package:timezone/timezone.dart' as tz;

import 'ortak.dart';
import 'sahte_telefon.dart';

/// Türkiye saatiyle şu an.
tz.TZDateTime simdiTr() {
  HatirlatmaServisi.saatDilimiHazirla();
  return tz.TZDateTime.now(tz.getLocation('Europe/Istanbul'));
}

String tarihYaz(DateTime t) =>
    '${t.year}-${'${t.month}'.padLeft(2, '0')}-${'${t.day}'.padLeft(2, '0')}';

void main() {
  late SahteTelefon telefon;
  setUp(hafizayiTemizle);

  void bildirimleriYaz(SahteTelefon t, int id) {
    for (final tur in [0, 1, 2, 5]) {
      final b = t.bildirimler[id * 10 + tur];
      if (b != null) t.dokum.olay('bildirim kurulu: ${b.zaman} "${b.baslik}"');
    }
  }

  testWidgets('d1: kurulan saatte ve 10 dakika sonra (bir kez) bildirim', (
    tester,
  ) async {
    telefon = SahteTelefon(kameraIzni: true);
    await uygulamayiAc(tester, telefon);
    await kutuyuTut(
      tester,
      telefon,
      karekod(coraspinGtin, uzakTarih),
      'Coraspin kutusunu okuttu',
    );
    await bas(tester, telefon, 'Hatırlatma kur');
    await bas(tester, telefon, 'Saat: Sabah 09:00');
    await bas(tester, telefon, 'Hazır saat');
    await bas(tester, telefon, 'Hazır saat');
    await bas(tester, telefon, 'Tamam');
    await bas(tester, telefon, 'Kaydet', saniye: 3);

    final ana = telefon.bildirimler.values.firstWhere((b) => b.id % 10 == 0);
    final id = ana.id ~/ 10;
    final tekrar1 = telefon.bildirimler[id * 10 + 1]!;
    bildirimleriYaz(telefon, id);
    expect(ana.saat, '20:00');
    expect(ana.baslik, 'İlaç zamanı');
    expect(ana.metin, 'Saat 20:00. Coraspin 100 miligram alma zamanı.');
    expect(tekrar1.saat, '20:10');
    // "Aldım" denmezse yalnızca bir kez, 10 dakika sonra tekrar hatırlatılır.
    expect(telefon.bildirimler[id * 10 + 2], isNull);
    expect(tekrar1.baslik, 'İlacınızı aldınız mı?');
    // Bugün 20:00 geçmediyse bugüne, geçtiyse yarına kurulur.
    final simdi = simdiTr();
    final beklenen = simdi.hour < 20
        ? simdi
        : simdi.add(const Duration(days: 1));
    expect(ana.tarih, tarihYaz(beklenen));
    // Son kullanma tarihi uyarıları da kurulur (30 gün, 7 gün önce, geçince).
    expect(telefon.bildirimler[id * 10 + 6]?.tarih, '2027-03-01');
    expect(telefon.bildirimler[id * 10 + 7]?.tarih, '2027-03-24');
    expect(telefon.bildirimler[id * 10 + 8]?.tarih, '2027-04-01');
    for (final tur in [6, 7, 8]) {
      final b = telefon.bildirimler[id * 10 + tur]!;
      telefon.dokum.olay(
        'son kullanma uyarısı kurulu: ${b.zaman} "${b.metin}"',
      );
    }
    telefon.dokum.kaydet('d1', 'd1. Bildirimlerin kurulduğu saatler');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('d2: "Aldım" sonrası bugünün tekrarları iptal edilir', (
    tester,
  ) async {
    final simdi = simdiTr();
    final id = await tester.runAsync(
      () => hatirlatmaEkle(saat: simdi.hour, dakika: simdi.minute),
    );
    telefon = SahteTelefon(acilisBildirimi: yuk(id!));
    telefon.dokum.olay('hatırlatma saati geldi, bildirime dokunuldu');
    await uygulamayiAc(tester, telefon);
    expect(find.text('Ertele'), findsOneWidget);
    await bas(tester, telefon, 'Aldım', saniye: 3);
    bildirimleriYaz(telefon, id);

    final yarin = tarihYaz(simdi.add(const Duration(days: 1)));
    expect(telefon.bildirimler[id * 10 + 1]!.tarih, yarin);
    expect(telefon.bildirimler[id * 10 + 2], isNull);
    expect(telefon.dokum.soylenenler.last, startsWith('Kaydedildi.'));
    expect(find.text('Ertele'), findsNothing);
    telefon.dokum.kaydet('d2', 'd2. "Aldım" sonrası tekrarların iptali');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('d5: "10 dakika sonra tekrar hatırlat" kapatılınca tekrar '
      'bildirimi kurulmaz, açılınca geri gelir', (tester) async {
    final id = await tester.runAsync(() => hatirlatmaEkle(saat: 20, dakika: 0));
    telefon = SahteTelefon();
    await uygulamayiAc(tester, telefon);
    expect(telefon.bildirimler[id! * 10 + 1]?.saat, '20:10');
    await menudenSec(tester, telefon, 'Ayarlar');
    await bas(tester, telefon, 'Hatırlatmalar');
    await bas(tester, telefon, '10 dakika sonra tekrar hatırlat', saniye: 3);
    expect(telefon.dokum.soylenenler.last, 'Tekrar hatırlatma kapatıldı.');
    expect(telefon.bildirimler[id * 10 + 1], isNull);
    expect(telefon.bildirimler[id * 10]?.saat, '20:00');
    bildirimleriYaz(telefon, id);
    await bas(tester, telefon, '10 dakika sonra tekrar hatırlat', saniye: 3);
    expect(
      telefon.dokum.soylenenler.last,
      startsWith('Tekrar hatırlatma açıldı.'),
    );
    expect(telefon.bildirimler[id * 10 + 1]?.saat, '20:10');
    telefon.dokum.kaydet('d5', 'd5. Tekrar hatırlatma ayarı');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('d3: "Ertele" 10 dakika sonrasına bildirim kurar', (
    tester,
  ) async {
    final simdi = simdiTr();
    final id = await tester.runAsync(
      () => hatirlatmaEkle(saat: simdi.hour, dakika: simdi.minute),
    );
    telefon = SahteTelefon(acilisBildirimi: yuk(id!));
    telefon.dokum.olay('hatırlatma saati geldi, bildirime dokunuldu');
    await uygulamayiAc(tester, telefon);
    await bas(tester, telefon, 'Ertele', saniye: 3);
    bildirimleriYaz(telefon, id);

    final ertelenen = telefon.bildirimler[id * 10 + 5]!;
    final zaman = DateTime.parse(ertelenen.zaman);
    final fark = zaman.difference(
      DateTime(simdi.year, simdi.month, simdi.day, simdi.hour, simdi.minute),
    );
    expect(fark.inMinutes, inInclusiveRange(9, 12));
    expect(ertelenen.baslik, 'Ertelenen ilaç hatırlatması');
    expect(
      telefon.dokum.soylenenler.last,
      '10 dakika sonra tekrar hatırlatacağım.',
    );
    telefon.dokum.kaydet('d3', 'd3. "Ertele"');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('d4: uygulama açıkken bildirimdeki "Aldım" düğmesi', (
    tester,
  ) async {
    final simdi = simdiTr();
    final id = await tester.runAsync(
      () => hatirlatmaEkle(saat: simdi.hour, dakika: simdi.minute),
    );
    telefon = SahteTelefon();
    await uygulamayiAc(tester, telefon);
    telefon.dokum.kullanici('bildirime dokundu');
    await telefon.bildirimeDokun(yuk(id!));
    await bekle(tester, saniye: 3);
    expect(find.text('Ertele'), findsOneWidget);
    telefon.dokum.kullanici('bildirimdeki "Aldım" düğmesine bastı');
    await telefon.bildirimeDokun(yuk(id), dugme: 'aldim');
    await bekle(tester, saniye: 3);
    expect(
      telefon.dokum.soylenenler.last,
      'Kaydedildi. Coraspin 100 miligram bugün tekrar hatırlatılmayacak.',
    );
    expect(find.text('Ertele'), findsNothing);
    telefon.dokum.kaydet('d4', 'd4. Bildirimdeki "Aldım" düğmesi');
    await uygulamayiKapat(tester);
  }, variant: android);
}
