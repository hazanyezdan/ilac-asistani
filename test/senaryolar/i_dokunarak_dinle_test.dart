/// Senaryo i: "Dokunarak dinle" modu ve TalkBack.
///
/// Mod açıkken (varsayılan) TalkBack kapalıysa bir tuşa bir kez dokunmak
/// tuşu çalıştırmaz, adını ve ne yaptığını söyler; aynı tuşa ikinci dokunuş
/// çalıştırır. TalkBack açılınca mod kendiliğinden devre dışı kalır.
library;

import 'package:flutter_test/flutter_test.dart';

import 'sahte_telefon.dart';

void main() {
  // Rehber görülmüş, diğer bütün ayarlar varsayılan (dokunarak dinle açık).
  setUp(() => yeniTelefon({'rehber_goruldu': true}));

  void talkBack(WidgetTester tester, SahteTelefon telefon, bool acik) {
    telefon.dokum.olay('TalkBack ${acik ? 'açıldı' : 'kapatıldı'}');
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(accessibleNavigation: acik);
  }

  testWidgets('i4: bir dokunuş tanıtır, ikinci dokunuş çalıştırır; mikrofon '
      'kendiliğinden açılmaz', (tester) async {
    final telefon = SahteTelefon();
    await uygulamayiAc(tester, telefon);
    expect(telefon.dokum.soylenenler.single, 'İlaç Asistanı hazır.');

    await birKezDokun(tester, telefon, 'Sesli komut ver');
    expect(
      telefon.dokum.soylenenler.last,
      startsWith('Sesli komut ver. Mikrofonu açar'),
    );
    expect(
      telefon.dokum.soylenenler.last,
      endsWith('Çalıştırmak için iki kez dokunun.'),
    );
    expect(telefon.dinlemeSayisi, 0, reason: 'tek dokunuş mikrofonu açmaz');

    // Başka bir tuşa geçince önceki konuşma kesilir ve yeni tuş tanıtılır.
    final susturma = telefon.susturmaSayisi;
    await birKezDokun(tester, telefon, 'Hatırlatma kur');
    expect(telefon.susturmaSayisi, greaterThan(susturma));
    expect(
      telefon.dokum.soylenenler.last,
      'Hatırlatma kur. Son okutulan ilaç için saat seçip her gün hatırlatma '
      'kurar. Çalıştırmak için iki kez dokunun.',
    );
    // Seçili tuşa ikinci dokunuş çalıştırır.
    await birKezDokun(tester, telefon, 'Hatırlatma kur');
    expect(telefon.dokum.soylenenler.last, 'Önce ilacın karekodunu okutun.');

    await ikiKezDokun(tester, telefon, 'Menü');
    expect(telefon.dokum.soylenenler.last, 'Menü.');
    await ikiKezDokun(tester, telefon, 'Hatırlatmalarım');
    expect(
      telefon.dokum.soylenenler.last,
      startsWith('Hatırlatmalarım ekranı. Kurulu hatırlatma'),
    );
    await ikiKezDokun(tester, telefon, 'Geri');
    expect(telefon.dokum.soylenenler.last, 'Menü.');
    await ikiKezDokun(tester, telefon, 'Geri');
    expect(telefon.dokum.soylenenler.last, 'Ana ekran.');

    await birKezDokun(tester, telefon, 'Yardım');
    expect(telefon.dokum.soylenenler.last, startsWith('Yardım.'));
    await birKezDokun(tester, telefon, 'Yardım');
    expect(telefon.dokum.soylenenler.last, startsWith('Ana ekran.'));
    expect(
      telefon.dokum.soylenenler.last,
      endsWith(
        'Tuşlara bir kez dokununca adlarını söylerim, iki kez dokununca '
        'çalışırlar.',
      ),
    );
    expect(telefon.dinlemeSayisi, 0);
    telefon.dokum.olay('mikrofon hiç açılmadı');
    telefon.dokum.kaydet('i4', 'i4. Dokunarak dinle');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('i5: TalkBack açıkken mod devre dışı; kapanınca geri gelir', (
    tester,
  ) async {
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final telefon = SahteTelefon();
    await uygulamayiAc(tester, telefon);

    talkBack(tester, telefon, true);
    await tester.pump();
    await birKezDokun(tester, telefon, 'Hatırlatma kur');
    expect(
      telefon.dokum.soylenenler.last,
      'Önce ilacın karekodunu okutun.',
      reason: 'TalkBack açıkken tek dokunuş tuşu çalıştırır',
    );

    talkBack(tester, telefon, false);
    await tester.pump();
    await birKezDokun(tester, telefon, 'Hatırlatma kur');
    expect(
      telefon.dokum.soylenenler.last,
      endsWith('Çalıştırmak için iki kez dokunun.'),
    );
    // TalkBack açılıp kapanınca yarım kalan seçim unutulur.
    talkBack(tester, telefon, true);
    await tester.pump();
    talkBack(tester, telefon, false);
    await tester.pump();
    await birKezDokun(tester, telefon, 'Hatırlatma kur');
    expect(
      telefon.dokum.soylenenler.last,
      endsWith('Çalıştırmak için iki kez dokunun.'),
    );
    telefon.dokum.kaydet('i5', 'i5. TalkBack açılıp kapanınca');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('i6: Ayarlar\'dan kapatılınca tuşlar tek dokunuşla çalışır', (
    tester,
  ) async {
    final telefon = SahteTelefon();
    await uygulamayiAc(tester, telefon);
    await ikiKezDokun(tester, telefon, 'Menü');
    await ikiKezDokun(tester, telefon, 'Ayarlar');
    expect(telefon.dokum.soylenenler.last, 'Ayarlar ekranı.');
    await ikiKezDokun(tester, telefon, 'Ses ve dokunma');
    await birKezDokun(tester, telefon, 'Dokunarak dinle');
    expect(
      telefon.dokum.soylenenler.last,
      startsWith('Dokunarak dinle. Şu an açık.'),
    );
    await birKezDokun(tester, telefon, 'Dokunarak dinle');
    expect(
      telefon.dokum.soylenenler.last,
      'Dokunarak dinle kapatıldı. Tuşlar tek dokunuşla çalışır.',
    );
    await anaEkranaDon(tester, telefon);
    expect(telefon.dokum.soylenenler.last, 'Ana ekran.');
    await bas(tester, telefon, 'Hatırlatma kur');
    expect(telefon.dokum.soylenenler.last, 'Önce ilacın karekodunu okutun.');
    telefon.dokum.kaydet('i6', 'i6. Dokunarak dinleyi kapatma');
    await uygulamayiKapat(tester);
  }, variant: android);
}
