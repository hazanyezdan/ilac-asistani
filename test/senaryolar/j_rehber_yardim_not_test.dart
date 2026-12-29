/// Senaryo j: ilk kullanım rehberi, ekranlardaki "Yardım" tuşları ve
/// hatırlatmaya kişisel not.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilac_asistani/ajanda.dart';
import 'package:ilac_asistani/yardim.dart';

import 'ortak.dart';
import 'sahte_telefon.dart';

void main() {
  testWidgets('j3: ilk açılışta rehber gösterilir, İleri ile biter ve bir '
      'daha kendiliğinden açılmaz', (tester) async {
    yeniTelefon();
    final telefon = SahteTelefon();
    await uygulamayiAc(tester, telefon);
    expect(find.text('Adım 1 / 5', skipOffstage: false), findsOneWidget);
    // Ekran açılınca önce adını söyler.
    expect(
      telefon.dokum.soylenenler.single,
      'İlk kullanım rehberi. ${rehberAdimMetni(0, dokunarakDinle: true)}',
    );
    // "Dokunarak dinle" varsayılan olarak açık: tuşlara iki kez dokunulur.
    for (var i = 1; i < 5; i++) {
      await ikiKezDokun(tester, telefon, 'İleri');
      expect(await listedeVar(tester, 'Adım ${i + 1} / 5'), isTrue);
      expect(
        telefon.dokum.soylenenler.last,
        rehberAdimMetni(i, dokunarakDinle: true),
      );
    }
    expect(find.text('İleri', skipOffstage: false), findsNothing);
    await ikiKezDokun(tester, telefon, 'Bitir');
    expect(
      telefon.dokum.soylenenler.last,
      'Rehber bitti. İlaç Asistanı hazır.',
    );
    expect(telefon.dinlemeSayisi, 0);
    await uygulamayiKapat(tester);

    telefon.dokum.kullanici('uygulamayı kapatıp yeniden açtı');
    final yeni = SahteTelefon();
    await uygulamayiAc(tester, yeni);
    expect(yeni.dokum.soylenenler.single, 'İlaç Asistanı hazır.');
    expect(find.textContaining('Adım'), findsNothing);
    telefon.dokum.olay('rehber yeniden açılmadı; "İlaç Asistanı hazır." dedi');
    telefon.dokum.kaydet('j3', 'j3. İlk kullanım rehberi (İleri ... Bitir)');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('j4: rehber "Geri" ile kapatılınca bir daha açılmaz; '
      'Ayarlar\'dan tekrar açılır', (tester) async {
    yeniTelefon({'dokunarak_dinle': false});
    final telefon = SahteTelefon();
    await uygulamayiAc(tester, telefon);
    expect(
      telefon.dokum.soylenenler.single,
      'İlk kullanım rehberi. ${rehberAdimMetni(0, dokunarakDinle: false)}',
    );
    await bas(tester, telefon, 'Tekrar söyle');
    expect(
      telefon.dokum.soylenenler.last,
      rehberAdimMetni(0, dokunarakDinle: false),
    );
    // "Atla" yerine her ekrandaki gibi sol üstteki "Geri".
    await bas(tester, telefon, 'Geri');
    expect(
      telefon.dokum.soylenenler.last,
      'Rehber kapatıldı. Menüdeki Ayarlar ekranından tekrar açabilirsiniz.',
    );
    await uygulamayiKapat(tester);

    telefon.dokum.kullanici('uygulamayı kapatıp yeniden açtı');
    final yeni = SahteTelefon()..dokum.kullanici('(yeniden açılış)');
    await uygulamayiAc(tester, yeni);
    expect(yeni.dokum.soylenenler.single, 'İlaç Asistanı hazır.');
    await menudenSec(tester, yeni, 'Ayarlar');
    await bas(tester, yeni, 'İlk kullanım rehberi');
    expect(find.text('Adım 1 / 5', skipOffstage: false), findsOneWidget);
    await bas(tester, yeni, 'İleri');
    await bas(tester, yeni, 'Geri');
    expect(yeni.dokum.soylenenler.last, 'Rehber kapatıldı. Ayarlar ekranı.');
    expect(find.text('Ayarlar'), findsWidgets);
    for (final s in yeni.dokum.satirlar) {
      telefon.dokum.satirlar.add(s);
    }
    telefon.dokum.kaydet('j4', 'j4. Rehberi kapatma ve Ayarlar\'dan açma');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('j5: her ekranın Yardım tuşu sağ üstte ve kendi metnini '
      'okur', (tester) async {
    hafizayiTemizle();
    await tester.runAsync(() => hatirlatmaEkle(saat: 21, dakika: 0));
    final telefon = SahteTelefon(kameraIzni: true);
    await uygulamayiAc(tester, telefon);

    Future<void> yardimOkur(YardimEkrani ekran) async {
      await bas(tester, telefon, 'Yardım');
      expect(
        telefon.dokum.soylenenler.last,
        yardimMetni(ekran, dokunarakDinle: false),
      );
    }

    await yardimOkur(YardimEkrani.anaEkran);
    await bas(tester, telefon, 'Menü');
    await yardimOkur(YardimEkrani.menu);
    await bas(tester, telefon, 'Hatırlatmalarım');
    await yardimOkur(YardimEkrani.hatirlatmalarim);
    telefon.dokum.kullanici('listede 21:00 hatırlatmasına bastı');
    await tester.tap(find.textContaining('21:00').first);
    await bekle(tester);
    await yardimOkur(YardimEkrani.hatirlatmaAyrinti);
    await bas(tester, telefon, 'Not ekle');
    await yardimOkur(YardimEkrani.not);
    await anaEkranaDon(tester, telefon);

    await kutuyuTut(
      tester,
      telefon,
      karekod(coraspinGtin, uzakTarih),
      'Coraspin kutusunu tuttu',
    );
    await bas(tester, telefon, 'Hatırlatma kur');
    await yardimOkur(YardimEkrani.hatirlatmaKur);
    await bas(tester, telefon, 'Geri');

    await menudenSec(tester, telefon, 'Ayarlar');
    await yardimOkur(YardimEkrani.ayarlar);
    for (final (grup, ekran) in [
      ('Ses ve dokunma', YardimEkrani.sesAyarlari),
      ('Görünüm', YardimEkrani.gorunumAyarlari),
      ('Hatırlatmalar', YardimEkrani.hatirlatmaAyarlari),
    ]) {
      await bas(tester, telefon, grup);
      await yardimOkur(ekran);
      await bas(tester, telefon, 'Geri');
    }
    expect(telefon.dinlemeSayisi, 0);
    telefon.dokum.kaydet('j5', 'j5. Yardım tuşları');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('j6: hatırlatmaya klavyeyle not eklenir; listede, bildirimde '
      've okunurken ilacın adıyla birlikte söylenir', (tester) async {
    hafizayiTemizle();
    final telefon = SahteTelefon(kameraIzni: true);
    await uygulamayiAc(tester, telefon);
    await kutuyuTut(
      tester,
      telefon,
      karekod(coraspinGtin, uzakTarih),
      'Coraspin kutusunu tuttu',
    );
    await bas(tester, telefon, 'Hatırlatma kur');
    await bas(tester, telefon, 'Kaydet', saniye: 3);
    expect(
      telefon.dokum.soylenenler.last,
      startsWith('Hatırlatma kuruldu. Her gün 09:00\'da.'),
    );
    // Not, saat ekranını kalabalıklaştırmasın diye hatırlatmanın kendi
    // ekranından eklenir.
    await hatirlatmayiAc(tester, telefon, '09:00');
    await bas(tester, telefon, 'Not ekle');
    telefon.dokum.kullanici('klavyeyle "mavi kutudaki" yazdı');
    await tester.enterText(find.byType(TextField), 'mavi kutudaki');
    await tester.pump();
    await bas(tester, telefon, 'Kaydet', saniye: 3);
    expect(
      telefon.dokum.soylenenler.last,
      'Not kaydedildi. Notunuz: mavi kutudaki.',
    );
    // Hatırlatmanın ekranında not da yazar.
    expect(find.textContaining('Notunuz: mavi kutudaki'), findsOneWidget);
    expect(find.text('Notu değiştir'), findsOneWidget);

    // Bildirim metni.
    final bildirim = telefon.bildirimler.values.firstWhere(
      (b) => b.saat == '09:00',
    );
    expect(
      bildirim.metin,
      'Saat 09:00. Coraspin 100 miligram alma zamanı. Notunuz: mavi '
      'kutudaki.',
    );
    telefon.dokum.olay('bildirim kuruldu: "${bildirim.metin}"');

    // Liste.
    await bas(tester, telefon, 'Geri');
    expect(await listedeVar(tester, 'Not: mavi kutudaki'), isTrue);
    await bas(tester, telefon, 'Hepsini oku');
    expect(
      telefon.dokum.soylenenler.last,
      contains("Sabah 09:00'da Coraspin 100 miligram. Notunuz: mavi kutudaki."),
    );
    await uygulamayiKapat(tester);

    // Bildirime dokununca.
    final ajanda = (await tester.runAsync(() => AjandaDeposu().yukle()))!;
    final id = ajanda.sirali.single.id;
    telefon.dokum.olay('saat 09:00 oldu, bildirime dokunuldu');
    final yeni = SahteTelefon(acilisBildirimi: yuk(id));
    await uygulamayiAc(tester, yeni);
    expect(
      yeni.dokum.soylenenler.first,
      startsWith(
        'Saat 09:00. Coraspin 100 miligram alma zamanı. Notunuz: mavi '
        'kutudaki.',
      ),
    );
    for (final s in yeni.dokum.satirlar.skip(1)) {
      telefon.dokum.satirlar.add(s);
    }
    telefon.dokum.kaydet('j6', 'j6. Hatırlatmaya not (klavyeyle)');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('j7: not sesle söylenir; mikrofon yalnızca "Notu sesle söyle" '
      'ile açılır; değiştirilir, onayla silinir ve geri alınır', (
    tester,
  ) async {
    hafizayiTemizle();
    await tester.runAsync(() => hatirlatmaEkle(saat: 21, dakika: 0));
    final telefon = SahteTelefon(mikrofonIzni: true);
    await uygulamayiAc(tester, telefon);
    await hatirlatmayiAc(tester, telefon, '21:00');
    await bas(tester, telefon, 'Not ekle');
    expect(telefon.dinlemeSayisi, 0, reason: 'not ekranı mikrofonu açmaz');
    telefon.soylenecekler.add('tok karnına beyaz kutudaki');
    await bas(tester, telefon, 'Notu sesle söyle', saniye: 3);
    expect(telefon.dinlemeSayisi, 1);
    expect(
      telefon.dokum.soylenenler.last,
      'Notunuz: tok karnına beyaz kutudaki. Saklamak için Kaydet tuşuna '
      'basın.',
    );
    await bas(tester, telefon, 'Kaydet', saniye: 3);
    expect(
      telefon.dokum.soylenenler.last,
      'Not kaydedildi. Notunuz: tok karnına beyaz kutudaki.',
    );
    expect(
      telefon.bildirimler.values.any(
        (b) => b.metin.endsWith('Notunuz: tok karnına beyaz kutudaki.'),
      ),
      isTrue,
    );
    await bas(tester, telefon, 'Notu değiştir');
    await bas(tester, telefon, 'Notu sil', saniye: 3);
    // Geri alınamaz işlemden önce onay istenir.
    expect(
      telefon.dokum.soylenenler.last,
      startsWith('Not silinsin mi? Notunuz: tok karnına beyaz kutudaki.'),
    );
    await bas(tester, telefon, 'Evet', saniye: 3);
    expect(
      telefon.dokum.soylenenler.last,
      'Not silindi. Geri almak için 30 saniye içinde Geri al tuşuna basın.',
    );
    expect(find.textContaining('Not: '), findsNothing);
    expect(
      telefon.bildirimler.values.every((b) => !b.metin.contains('Notunuz')),
      isTrue,
    );
    expect(telefon.dinlemeSayisi, 1);
    // "Geri al" notu geri getirir.
    await anaEkranaDon(tester, telefon);
    await bas(tester, telefon, 'Geri al', saniye: 3);
    expect(telefon.dokum.soylenenler.last, startsWith('Geri alındı.'));
    expect(
      telefon.bildirimler.values.any(
        (b) => b.metin.endsWith('Notunuz: tok karnına beyaz kutudaki.'),
      ),
      isTrue,
    );
    telefon.dokum.kaydet('j7', 'j7. Sesle not, değiştirme ve silme');
    await uygulamayiKapat(tester);
  }, variant: android);
}
