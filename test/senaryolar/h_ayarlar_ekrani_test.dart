/// Senaryo h (devam): Ayarlar ekranı. Konuşma hızı, yazı boyutu, renk
/// teması, erteleme süresi, titreşim ve dokunarak dinle; yeniden açılınca
/// korunmaları; titreşim desenleri; çok büyük yazıda taşma olmaması.
///
/// Bu senaryolarda "Dokunarak dinle" kapalı başlar (tuşlar tek dokunuşla
/// çalışır); o mod ayrıca i senaryolarında denenir.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilac_asistani/ayarlar.dart';
import 'package:ilac_asistani/main.dart';
import 'package:ilac_asistani/tema.dart';
import 'package:ilac_asistani/titresim.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../yardimci/sahte_platform.dart' show eskiTestlerinOnAyari;

import 'ortak.dart';
import 'sahte_telefon.dart';

void main() {
  setUp(hafizayiTemizle);

  Element anaEkran(WidgetTester tester) =>
      tester.element(find.byType(TaramaEkrani, skipOffstage: false));

  testWidgets('h3: Ayarlar ekranında her ayar değişir ve yeniden açılışta '
      'korunur', (tester) async {
    final id = (await tester.runAsync(
      () => hatirlatmaEkle(saat: 9, dakika: 0),
    ))!;
    var telefon = SahteTelefon();
    await uygulamayiAc(tester, telefon);
    expect(telefon.konusmaHizlari.last, KonusmaHizi.normal.oran);

    await menudenSec(tester, telefon, 'Ayarlar');
    expect(telefon.dokum.soylenenler.last, 'Ayarlar ekranı.');
    // Ayarlar üç gruba ayrıldı; her ekranda en fazla dört büyük tuş.
    await bas(tester, telefon, 'Ses ve dokunma');
    expect(telefon.dokum.soylenenler.last, 'Ses ve dokunma ayarları.');
    expect(find.text('Konuşma hızı: Normal'), findsOneWidget);

    // Her basış sonraki seçeneğe geçer: normal → hızlı → yavaş.
    await bas(tester, telefon, 'Konuşma hızı: Normal');
    expect(telefon.konusmaHizlari.last, KonusmaHizi.hizli.oran);
    await bas(tester, telefon, 'Konuşma hızı: Hızlı');
    expect(telefon.konusmaHizlari.last, KonusmaHizi.yavas.oran);
    expect(
      telefon.dokum.soylenenler.last,
      'Konuşma hızı: Yavaş. Bu cümleyi yavaş hızda okuyorum.',
    );
    await bas(tester, telefon, 'Geri');
    expect(telefon.dokum.soylenenler.last, 'Ayarlar ekranı.');

    await bas(tester, telefon, 'Görünüm');
    await bas(tester, telefon, 'Yazı boyutu: Büyük');
    expect(telefon.dokum.soylenenler.last, 'Yazı boyutu: Çok büyük.');
    expect(MediaQuery.textScalerOf(anaEkran(tester)).scale(10), 13);

    await bas(tester, telefon, 'Renk teması: Siyah üzerine beyaz');
    expect(telefon.dokum.soylenenler.last, 'Renk teması: Siyah üzerine sarı.');
    expect(Renkler.palet, same(siyahUzerineSariPalet));
    expect(
      Theme.of(anaEkran(tester)).scaffoldBackgroundColor,
      siyahUzerineSariPalet.arkaPlan,
    );
    await bas(tester, telefon, 'Geri');

    await bas(tester, telefon, 'Hatırlatmalar');
    final onceki = telefon.kurmaGecmisi.length;
    await bas(tester, telefon, 'Erteleme süresi: 10 dakika');
    expect(
      telefon.dokum.soylenenler.last,
      'Erteleme süresi: 15 dakika. Ertele tuşu 15 dakika sonra yeniden '
      'hatırlatır.',
    );
    // Bildirimler yeni düğme yazısıyla yeniden kuruldu.
    final yeniKurulan = telefon.kurmaGecmisi.sublist(onceki);
    final ana = yeniKurulan.lastWhere((b) => b.id == id * 10);
    expect(ana.dugmeler, ['Aldım', 'Ertele (15 dakika)']);
    telefon.dokum.olay(
      'bildirim yeniden kuruldu, düğmeler: ${ana.dugmeler.join(', ')}',
    );

    await bas(tester, telefon, 'Titreşim');
    expect(telefon.dokum.soylenenler.last, 'Titreşim kapatıldı.');
    await bas(tester, telefon, 'Geri');

    await bas(tester, telefon, 'Ses ve dokunma');
    await bas(tester, telefon, 'Dokunarak dinle');
    expect(
      telefon.dokum.soylenenler.last,
      startsWith('Dokunarak dinle açıldı.'),
    );
    await bas(tester, telefon, 'Geri');
    // Dokunarak dinle artık açık: "Geri" ilk dokunuşta yalnızca adını
    // söyler, ikincide çalışır.
    expect(
      telefon.dokum.soylenenler.last,
      'Geri. Ayarlar ekranına döner. Çalıştırmak için iki kez dokunun.',
    );
    // Seçili tuşa bir kez daha dokunmak onu çalıştırır.
    await birKezDokun(tester, telefon, 'Geri');
    expect(telefon.dokum.soylenenler.last, 'Ayarlar ekranı.');
    await uygulamayiKapat(tester);

    telefon.dokum.kullanici('uygulamayı kapatıp yeniden açtı');
    final yeni = SahteTelefon();
    await uygulamayiAc(tester, yeni);
    // Kaydedilen konuşma hızı açılışta ses motoruna verilir.
    expect(yeni.konusmaHizlari.last, KonusmaHizi.yavas.oran);
    expect(Renkler.palet, same(siyahUzerineSariPalet));
    expect(MediaQuery.textScalerOf(anaEkran(tester)).scale(10), 13);
    await ikiKezDokun(tester, yeni, 'Menü');
    await ikiKezDokun(tester, yeni, 'Ayarlar');
    await ikiKezDokun(tester, yeni, 'Ses ve dokunma');
    expect(find.text('Konuşma hızı: Yavaş'), findsOneWidget);
    await ikiKezDokun(tester, yeni, 'Geri');
    await ikiKezDokun(tester, yeni, 'Görünüm');
    expect(find.text('Yazı boyutu: Çok büyük'), findsOneWidget);
    expect(find.text('Renk teması: Siyah üzerine sarı'), findsOneWidget);
    await ikiKezDokun(tester, yeni, 'Geri');
    await ikiKezDokun(tester, yeni, 'Hatırlatmalar');
    expect(find.text('Erteleme süresi: 15 dakika'), findsOneWidget);
    telefon.dokum.olay(
      'Ayarlarda: Konuşma hızı Yavaş, Yazı boyutu Çok büyük, Renk teması '
      'Siyah üzerine sarı, Erteleme süresi 15 dakika; konuşma hızı açılışta '
      '${yeni.konusmaHizlari.last}',
    );
    telefon.dokum.kaydet('h3', 'h3. Ayarlar ekranı ve yeniden açılış');
    await uygulamayiKapat(tester);
    Renkler.palet = siyahUzerineBeyazPalet;
  }, variant: android);

  testWidgets('h4: seçilen erteleme süresi (15 dakika) kullanılır', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      ...eskiTestlerinOnAyari,
      'erteleme_dakikasi': 15,
    });
    final id = (await tester.runAsync(() {
      final simdi = DateTime.now();
      return hatirlatmaEkle(saat: simdi.hour, dakika: simdi.minute);
    }))!;
    final telefon = SahteTelefon(acilisBildirimi: yuk(id));
    telefon.dokum.olay('erteleme süresi Ayarlar\'da 15 dakika seçili');
    telefon.dokum.olay('hatırlatma saati geldi, bildirime dokunuldu');
    await uygulamayiAc(tester, telefon);
    await bas(tester, telefon, 'Ertele');
    expect(
      telefon.dokum.soylenenler.last,
      '15 dakika sonra tekrar hatırlatacağım.',
    );
    final ertelenen = telefon.bildirimler[id * 10 + 5]!;
    final fark = DateTime.parse(ertelenen.zaman)
        .difference(DateTime.now())
        .inSeconds;
    expect(fark, inInclusiveRange(14 * 60, 15 * 60 + 5));
    expect(ertelenen.dugmeler, ['Aldım', 'Ertele (15 dakika)']);
    telefon.dokum.olay(
      'ertelenen bildirim kurulu: ${ertelenen.zaman} '
      '"${ertelenen.baslik}", düğmeler: ${ertelenen.dugmeler.join(', ')}',
    );
    telefon.dokum.kaydet('h4', 'h4. Erteleme süresi 15 dakika');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('h5: titreşim desenleri ve titreşimin kapatılması', (
    tester,
  ) async {
    final telefon = SahteTelefon(kameraIzni: true)
      ..titresimleriDokumeYaz = true;
    await uygulamayiAc(tester, telefon);
    final basari = titresimDesenleri[TitresimDeseni.basari]!;

    await kutuyuTut(
      tester,
      telefon,
      karekod(majezikGtin, DateTime(2025, 1, 31)),
      'tarihi geçmiş Majezik kutusunu tuttu',
    );
    expect(telefon.titresimler.last, okumaSonrasiDesen(TitresimDeseni.uyari));

    await kutuyuTut(
      tester,
      telefon,
      karekod(coraspinGtin, uzakTarih),
      'Coraspin kutusunu tuttu',
    );
    expect(telefon.titresimler.last, okumaSonrasiDesen(null));

    await bas(tester, telefon, 'Hatırlatma kur');
    await bas(tester, telefon, 'Kaydet', saniye: 3);
    expect(telefon.titresimler.last, basari);

    await bas(tester, telefon, 'Aldım');
    expect(telefon.titresimler.last, basari);

    telefon.dokum.olay('sesli komutta anlaşılmayan bir cümle söylendi');
    telefon.soylenecekler.add('bugün hava çok güzel');
    await bas(tester, telefon, 'Sesli komut ver', saniye: 4);
    expect(telefon.titresimler.last, titresimDesenleri[TitresimDeseni.uyari]);

    await menudenSec(tester, telefon, 'Ayarlar');
    await bas(tester, telefon, 'Hatırlatmalar');
    await bas(tester, telefon, 'Titreşim');
    await anaEkranaDon(tester, telefon);
    final sayi = telefon.titresimler.length;
    await kutuyuTut(
      tester,
      telefon,
      karekod(majezikGtin, DateTime(2025, 1, 31)),
      'titreşim kapalıyken tarihi geçmiş kutuyu tuttu',
    );
    expect(telefon.titresimler.length, sayi);
    telefon.dokum.olay('titreşim kapalı: hiç titreşmedi');
    telefon.dokum.kaydet('h5', 'h5. Titreşim desenleri');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('h6: çok büyük yazıda (telefonda da büyük yazı) hiçbir ekran '
      'taşmaz', (tester) async {
    SharedPreferences.setMockInitialValues({
      ...eskiTestlerinOnAyari,
      'yazi_boyutu': 'cokBuyuk',
    });
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final telefon = SahteTelefon(kameraIzni: true);
    await uygulamayiAc(tester, telefon);
    expect(
      MediaQuery.textScalerOf(anaEkran(tester)).scale(10),
      closeTo(19.5, 0.01),
    );
    // Taşma olursa Flutter hata verir ve test başarısız olur; her ekran
    // baştan sona kaydırılarak çizdirilir.
    Future<void> sonunaKadar() => listedeVar(tester, '\u0000yok');
    await sonunaKadar();
    await kutuyuTut(
      tester,
      telefon,
      karekod(coraspinGtin, uzakTarih),
      'Coraspin kutusunu tuttu',
    );
    await bas(tester, telefon, 'Hatırlatma kur');
    await sonunaKadar();
    await bas(tester, telefon, 'Kaydet', saniye: 3);
    await hatirlatmayiAc(tester, telefon, '09:00');
    await sonunaKadar();
    await bas(tester, telefon, 'Not ekle');
    await sonunaKadar();
    await anaEkranaDon(tester, telefon);
    await menudenSec(tester, telefon, 'Ayarlar');
    await sonunaKadar();
    for (final grup in ['Ses ve dokunma', 'Görünüm', 'Hatırlatmalar']) {
      await bas(tester, telefon, grup);
      await sonunaKadar();
      await bas(tester, telefon, 'Geri');
    }
    await bas(tester, telefon, 'İlk kullanım rehberi');
    for (var i = 0; i < 4; i++) {
      await bas(tester, telefon, 'İleri');
    }
    await sonunaKadar();
    await bas(tester, telefon, 'Bitir');
    expect(tester.takeException(), isNull);
    telefon.dokum.olay(
      'yazı boyutu Çok büyük, telefonun yazısı 1,5 kat: ana ekran, saat '
      'seçme, Menü, Hatırlatmalarım, hatırlatma, not, Ayarlar (üç grup) ve '
      'rehber ekranlarında taşma yok',
    );
    telefon.dokum.kaydet('h6', 'h6. Çok büyük yazı');
    await uygulamayiKapat(tester);
  }, variant: android);
}
