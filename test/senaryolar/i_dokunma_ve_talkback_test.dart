/// Senaryo i: ekrana iki kez dokunma ve TalkBack.
///
/// "Tek dokunuşta tuşun adını söyleme, çift dokunuşta çalıştırma" diye ayrı
/// bir "dokunarak dinle" modu uygulamada yok; bu davranışı telefonun kendi
/// TalkBack'i sağlar. Uygulamada olan: "Ekrana iki kez dokununca dinle"
/// ayarı ve TalkBack açıkken konuşmanın TalkBack'e verilmesi.
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sahte_telefon.dart';

void main() {
  setUp(hafizayiTemizle);

  /// Durum kutusunun ortasına iki kez dokunur.
  Future<void> ikiKezDokun(WidgetTester tester, SahteTelefon telefon) async {
    final yer = tester.getCenter(
      find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.label == 'Son durum',
      ),
    );
    telefon.dokum.kullanici('ekrana (durum yazısına) iki kez dokundu');
    await tester.tapAt(yer);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tapAt(yer);
    await bekle(tester, saniye: 15);
  }

  testWidgets('i1: iki kez dokunma kapalıyken dinlemez, açınca dinler', (
    tester,
  ) async {
    final telefon = SahteTelefon();
    await uygulamayiAc(tester, telefon);
    await ikiKezDokun(tester, telefon);
    expect(telefon.dinlemeSayisi, 0);
    telefon.dokum.olay('ayar kapalı: mikrofon açılmadı');

    await bas(tester, telefon, 'Ekrana iki kez dokununca dinle');
    await tester
        .state<ScrollableState>(find.byType(Scrollable).last)
        .position
        .moveTo(0);
    await tester.pump();
    telefon.soylenecekler.add('yardım');
    await ikiKezDokun(tester, telefon);
    expect(telefon.dinlemeSayisi, 1);
    expect(
      telefon.dokum.soylenenler.last,
      startsWith('Şunları söyleyebilirsiniz'),
    );
    telefon.dokum.kaydet('i1', 'i1. Ekrana iki kez dokununca dinle');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('i2: TalkBack açıkken uygulama kendi sesiyle konuşmaz', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(accessibleNavigation: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final telefon = SahteTelefon();
    telefon.dokum.olay('TalkBack açık');
    await uygulamayiAc(tester, telefon);
    await bas(tester, telefon, 'Hatırlatmalarım', saniye: 5);
    expect(telefon.sesMotoruKonusmasi, 0);
    expect(telefon.talkBackDuyurusu, greaterThanOrEqualTo(2));
    expect(telefon.dokum.soylenenler.last, 'Kurulu hatırlatmanız yok.');
    telefon.dokum
      ..olay(
        'cümlelerin hepsi TalkBack duyurusu olarak gitti, ses motoru '
        'hiç kullanılmadı',
      )
      ..kaydet('i2', 'i2. TalkBack açıkken konuşma');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('i3: TalkBack açıkken iki kez dokunma ayarı ne yapar', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(accessibleNavigation: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final telefon = SahteTelefon();
    telefon.dokum.olay('TalkBack açık');
    await uygulamayiAc(tester, telefon);
    await ikiKezDokun(tester, telefon);
    // Ayar varsayılan olarak kapalı olduğu için dinlemez.
    expect(telefon.dinlemeSayisi, 0);
    telefon.dokum
      ..olay(
        'ayar kapalı olduğu için mikrofon açılmadı. Uygulamanın TalkBack '
        'açılınca bu ayarı kendisi kapatan bir kodu yok; gerçek telefonda '
        'TalkBack iki kez dokunmayı kendisi kullanır.',
      )
      ..kaydet('i3', 'i3. TalkBack açıkken iki kez dokunma');
    await uygulamayiKapat(tester);
  }, variant: android);
}
