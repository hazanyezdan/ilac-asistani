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
    expect(
      telefon.dokum.soylenenler.single,
      rehberAdimMetni(0, dokunarakDinle: true),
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

  testWidgets('j4: rehber atlanınca bir daha açılmaz; Ayarlar\'dan tekrar '
      'açılır', (tester) async {
    yeniTelefon({'dokunarak_dinle': false});
    final telefon = SahteTelefon();
    await uygulamayiAc(tester, telefon);
    expect(
      telefon.dokum.soylenenler.single,
      rehberAdimMetni(0, dokunarakDinle: false),
    );
    await bas(tester, telefon, 'Tekrar söyle');
    expect(
      telefon.dokum.soylenenler.last,
      rehberAdimMetni(0, dokunarakDinle: false),
    );
    await bas(tester, telefon, 'Atla');
    expect(
      telefon.dokum.soylenenler.last,
      'Rehber kapatıldı. İlaç Asistanı hazır. Rehberi Ayarlar ekranından '
      'tekrar açabilirsiniz.',
    );
    await uygulamayiKapat(tester);

    telefon.dokum.kullanici('uygulamayı kapatıp yeniden açtı');
    final yeni = SahteTelefon()..dokum.kullanici('(yeniden açılış)');
    await uygulamayiAc(tester, yeni);
    expect(yeni.dokum.soylenenler.single, 'İlaç Asistanı hazır.');
    await bas(tester, yeni, 'Ayarlar');
    await bas(tester, yeni, 'İlk kullanım rehberini tekrar göster');
    expect(find.text('Adım 1 / 5', skipOffstage: false), findsOneWidget);
    await bas(tester, yeni, 'İleri');
    await bas(tester, yeni, 'Atla');
    expect(yeni.dokum.soylenenler.last, 'Rehber kapatıldı.');
    expect(find.text('Ayarlar'), findsWidgets);
    for (final s in yeni.dokum.satirlar) {
      telefon.dokum.satirlar.add(s);
    }
    telefon.dokum.kaydet('j4', 'j4. Rehberi atlama ve Ayarlar\'dan açma');
    await uygulamayiKapat(tester);
  }, variant: android);

  testWidgets('j5: dört ekranın Yardım tuşu kendi metnini okur', (
    tester,
  ) async {
    hafizayiTemizle();
    final telefon = SahteTelefon(kameraIzni: true);
    await uygulamayiAc(tester, telefon);

    await bas(tester, telefon, 'Yardım');
    expect(
      telefon.dokum.soylenenler.last,
      yardimMetni(YardimEkrani.anaEkran, dokunarakDinle: false),
    );
    await bas(tester, telefon, 'Hatırlatmalarım yardımı');
    expect(
      telefon.dokum.soylenenler.last,
      yardimMetni(YardimEkrani.hatirlatmalarim, dokunarakDinle: false),
    );

    await kutuyuTut(
      tester,
      telefon,
      karekod(coraspinGtin, uzakTarih),
      'Coraspin kutusunu tuttu',
    );
    await bas(tester, telefon, 'Hatırlatma kur');
    await bas(tester, telefon, 'Yardım');
    expect(
      telefon.dokum.soylenenler.last,
      yardimMetni(YardimEkrani.hatirlatmaKur, dokunarakDinle: false),
    );
    await bas(tester, telefon, 'Vazgeç');

    await bas(tester, telefon, 'Ayarlar');
    await bas(tester, telefon, 'Yardım');
    expect(
      telefon.dokum.soylenenler.last,
      yardimMetni(YardimEkrani.ayarlar, dokunarakDinle: false),
    );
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
    await bas(tester, telefon, 'Not ekle');
    telefon.dokum.kullanici('klavyeyle "mavi kutudaki" yazdı');
    await tester.enterText(find.byType(TextField), 'mavi kutudaki');
    await tester.pump();
    await bas(tester, telefon, 'Kaydet');
    expect(
      telefon.dokum.soylenenler.last,
      'Not eklendi: mavi kutudaki. Kaydetmek için Kaydet tuşuna basın.',
    );
    expect(find.text('Not: mavi kutudaki'), findsOneWidget);
    expect(find.text('Notu değiştir'), findsOneWidget);
    await bas(tester, telefon, 'Kaydet', saniye: 3);
    expect(
      telefon.dokum.soylenenler.last,
      startsWith(
        'Hatırlatma kuruldu. Her gün 09:00\'da size haber vereceğim. '
        'Notunuz: mavi kutudaki.',
      ),
    );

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
    expect(await listedeVar(tester, 'Not: mavi kutudaki'), isTrue);
    await bas(tester, telefon, 'Hatırlatmalarım');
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
      'ile açılır; listeden değiştirilir ve silinir', (tester) async {
    hafizayiTemizle();
    await tester.runAsync(() => hatirlatmaEkle(saat: 21, dakika: 0));
    final telefon = SahteTelefon(mikrofonIzni: true);
    await uygulamayiAc(tester, telefon);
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
    expect(telefon.dokum.soylenenler.last, 'Not silindi.');
    expect(find.textContaining('Not: '), findsNothing);
    expect(
      telefon.bildirimler.values.every((b) => !b.metin.contains('Notunuz')),
      isTrue,
    );
    expect(telefon.dinlemeSayisi, 1);
    telefon.dokum.kaydet('j7', 'j7. Sesle not, değiştirme ve silme');
    await uygulamayiKapat(tester);
  }, variant: android);
}
