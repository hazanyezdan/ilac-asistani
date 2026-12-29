/// Senaryo k: uygulama kendiliğinden soru sormaz, mikrofonu açmaz.
library;

import 'package:flutter_test/flutter_test.dart';

import 'ortak.dart';
import 'sahte_telefon.dart';

void main() {
  setUp(hafizayiTemizle);

  testWidgets('k1: ilaç okutulduktan sonra 1 dakika beklenince', (
    tester,
  ) async {
    final telefon = SahteTelefon(kameraIzni: true);
    await uygulamayiAc(tester, telefon);
    await kutuyuTut(
      tester,
      telefon,
      karekod(coraspinGtin, uzakTarih),
      'Coraspin kutusunu okuttu',
    );
    final okumadan = telefon.dokum.soylenenler.length;
    telefon.dokum.kullanici('1 dakika hiçbir şey yapmadı');
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    final sonra = telefon.dokum.soylenenler.sublist(okumadan);
    expect(sonra.where((c) => c.contains('?')), isEmpty);
    expect(telefon.dinlemeSayisi, 0);
    telefon.dokum
      ..olay('soru sorulmadı, mikrofon açılmadı (${sonra.length} yeni cümle)')
      ..kaydet('k1', 'k1. Okuttuktan sonra kendiliğinden konuşmama');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('k2: açılış ve bildirime dokunma soru sormaz, dinlemez', (
    tester,
  ) async {
    final id = await tester.runAsync(() => hatirlatmaEkle(saat: 9, dakika: 0));
    final telefon = SahteTelefon(acilisBildirimi: yuk(id!));
    telefon.dokum.olay('bildirime dokunarak uygulamayı açtı');
    await uygulamayiAc(tester, telefon);
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(telefon.dokum.soylenenler.where((c) => c.contains('?')), isEmpty);
    expect(telefon.dinlemeSayisi, 0);
    expect(telefon.istenenIzinler, isEmpty);
    telefon.dokum.kaydet(
      'k2',
      'k2. Bildirimle açılışta kendiliğinden konuşmama',
    );
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('k3: kamera izni yokken açılış izin istemez', (tester) async {
    final telefon = SahteTelefon(kameraIzni: false, mikrofonIzni: false);
    await uygulamayiAc(tester, telefon);
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(telefon.istenenIzinler, isEmpty);
    expect(telefon.dokum.soylenenler, ['İlaç Asistanı hazır.']);
    expect(find.text('Kamerayı aç'), findsOneWidget);
    await bas(tester, telefon, 'Kamerayı aç', saniye: 3);
    expect(telefon.istenenIzinler, [1]);
    expect(
      telefon.dokum.soylenenler.last,
      'Kamera açıldı. İlacın karekodunu kameraya tutun.',
    );
    telefon.dokum.kaydet('k3', 'k3. İzinler yalnızca düğmeyle istenir');
    await uygulamayiKapat(tester);
  }, variant: android);
}
