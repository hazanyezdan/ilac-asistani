/// Senaryo h: ayarlar ve uygulama yeniden açılınca korunması.
///
/// Bu dosya "Bip sesiyle yönlendirme" ve "Ekrana iki kez dokununca dinle"
/// ayarlarını dener. Sonradan eklenen Ayarlar ekranı (konuşma hızı, yazı
/// boyutu, renk teması, erteleme süresi, titreşim, dokunarak dinle)
/// h_ayarlar_ekrani_test.dart dosyasında denenir.
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sahte_telefon.dart';

void main() {
  setUp(hafizayiTemizle);

  /// Ayar anahtarının "Şu an: Açık/Kapalı" yazısı.
  Future<String> durumu(WidgetTester tester, String baslik) async {
    expect(await listedeVar(tester, baslik), isTrue);
    // Ayarın tamamı ekrana gelsin diye biraz daha aşağı kaydırılır.
    await tester.ensureVisible(find.textContaining(baslik).first);
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -150));
    await tester.pump();
    final baslikY = tester.getCenter(find.textContaining(baslik).first).dy;
    // Başlığın hemen altındaki "Şu an: ..." yazısı.
    final adaylar = find
        .textContaining('Şu an:')
        .evaluate()
        .where(
          (e) =>
              tester.getCenter(find.byElementPredicate((x) => x == e)).dy >
              baslikY,
        );
    final en = adaylar.reduce(
      (a, b) =>
          tester.getCenter(find.byElementPredicate((x) => x == a)).dy <
              tester.getCenter(find.byElementPredicate((x) => x == b)).dy
          ? a
          : b,
    );
    return (en.widget as Text).data!;
  }

  testWidgets('h1: bip ve iki kez dokunma ayarları yeniden açılışta korunur', (
    tester,
  ) async {
    var telefon = SahteTelefon();
    await uygulamayiAc(tester, telefon);
    // Bu ayarlar Menü > Ayarlar > Ses ve dokunma ekranındadır.
    await menudenSec(tester, telefon, 'Ayarlar');
    await bas(tester, telefon, 'Ses ve dokunma');
    expect(await durumu(tester, 'Bip sesiyle yönlendirme'), 'Şu an: Açık');
    expect(
      await durumu(tester, 'Ekrana iki kez dokununca dinle'),
      'Şu an: Kapalı',
    );
    await bas(tester, telefon, 'Bip sesiyle yönlendirme');
    expect(telefon.dokum.soylenenler.last, 'Bip sesi kapatıldı.');
    await bas(tester, telefon, 'Ekrana iki kez dokununca dinle');
    expect(
      telefon.dokum.soylenenler.last,
      'Ekrana iki kez dokununca dinleme açıldı.',
    );
    final ilkDokum = telefon.dokum;
    await uygulamayiKapat(tester);

    // Uygulama kapatılıp yeniden açılır.
    telefon = SahteTelefon();
    await uygulamayiAc(tester, telefon);
    await menudenSec(tester, telefon, 'Ayarlar');
    await bas(tester, telefon, 'Ses ve dokunma');
    expect(await durumu(tester, 'Bip sesiyle yönlendirme'), 'Şu an: Kapalı');
    expect(
      await durumu(tester, 'Ekrana iki kez dokununca dinle'),
      'Şu an: Açık',
    );
    ilkDokum
      ..kullanici('uygulamayı kapatıp yeniden açtı')
      ..olay('ekranda: Bip "Şu an: Kapalı", İki kez dokunma "Şu an: Açık"')
      ..kaydet('h1', 'h1. Ayarlar yeniden açılışta korunur');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('h2: bip sesini sesli komutla kapatıp açma', (tester) async {
    final telefon = SahteTelefon();
    await uygulamayiAc(tester, telefon);
    telefon.soylenecekler.add('bip sesini kapat');
    await bas(tester, telefon, 'Sesli komut ver', saniye: 5);
    expect(telefon.dokum.soylenenler.last, startsWith('Bip sesi kapatıldı.'));
    telefon.soylenecekler.add('bip sesini aç');
    await bas(tester, telefon, 'Sesli komut ver', saniye: 5);
    expect(telefon.dokum.soylenenler.last, startsWith('Bip sesi açıldı.'));
    telefon.dokum.kaydet('h2', 'h2. Bip sesini sesle açıp kapatma');
    await uygulamayiKapat(tester);
  }, variant: android);
}
