/// Senaryo j: yardım.
///
/// Bu dosya "yardım" sesli komutunu dener. Sonradan eklenen ekrandaki
/// "Yardım" tuşları, ilk kullanım rehberi ve hatırlatma notu
/// j_rehber_yardim_not_test.dart dosyasında denenir.
library;

import 'package:flutter_test/flutter_test.dart';

import 'sahte_telefon.dart';

void main() {
  setUp(hafizayiTemizle);

  testWidgets('j1: "yardım" sesli komutu komutları sayar', (tester) async {
    final telefon = SahteTelefon();
    await uygulamayiAc(tester, telefon);
    telefon.soylenecekler.add('yardım');
    await bas(tester, telefon, 'Sesli komut ver', saniye: 5);
    final cevap = telefon.dokum.soylenenler.last;
    expect(cevap, startsWith('Şunları söyleyebilirsiniz: tekrar söyle.'));
    for (final komut in [
      'Feneri aç',
      'Ajandamı oku',
      'Aldım',
      'Ertele',
      'Bugün ilacımı aldım mı',
      'her gün saat dokuzda hatırlat',
    ]) {
      expect(cevap, contains(komut));
    }
    telefon.dokum.kaydet('j1', 'j1. "Yardım" sesli komutu');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('j2: ilk açılışta rehber yerine kısa karşılama', (tester) async {
    final telefon = SahteTelefon();
    await uygulamayiAc(tester, telefon);
    expect(telefon.dokum.soylenenler, ['İlaç Asistanı hazır.']);
    telefon.dokum.kaydet('j2', 'j2. İlk açılış');
    await uygulamayiKapat(tester);
  }, variant: android);
}
