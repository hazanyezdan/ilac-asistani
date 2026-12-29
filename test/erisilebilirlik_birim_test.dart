/// Erişilebilirlik incelemesinde eklenen davranışların birim testleri:
/// yeni sesli komutlar, uzun listede önce özet, saat seçicinin sade
/// tuşları, Türkçe iyelik eki ve tekrar hatırlatma ayarı.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:ilac_asistani/ajanda.dart';
import 'package:ilac_asistani/ayarlar.dart';
import 'package:ilac_asistani/ayarlar_sayfasi.dart';
import 'package:ilac_asistani/komutlar.dart';
import 'package:ilac_asistani/saat_secici.dart';
import 'package:ilac_asistani/turkce.dart';
import 'package:ilac_asistani/zamanlama.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Yeni sesli komutlar (her işlem sesle de yapılabilir)', () {
    test('geri al, hepsini oku, not ekle, menü, ayarlar, rehber', () {
      expect(komutuTani('geri al').tur, KomutTuru.geriAl);
      expect(komutuTani('silmeyi geri al').tur, KomutTuru.geriAl);
      expect(komutuTani('hepsini oku').tur, KomutTuru.ayrintiOku);
      expect(komutuTani('ayrıntıları oku').tur, KomutTuru.ayrintiOku);
      final not = komutuTani('dokuzdaki hatırlatmaya not ekle');
      expect(not.tur, KomutTuru.notEkle);
      expect(not.saat?.saat, 9);
      expect(komutuTani('menüyü aç').tur, KomutTuru.menuAc);
      expect(komutuTani('ayarları aç').tur, KomutTuru.ayarlariAc);
      expect(komutuTani('rehberi aç').tur, KomutTuru.rehber);
    });

    test('ayar komutları', () {
      final yavas = komutuTani('daha yavaş konuş');
      expect(yavas.tur, KomutTuru.ayar);
      expect(yavas.ayar, SesliAyar.konusmaHizi);
      expect(yavas.secenek, 'yavaş');
      final tekrar = komutuTani('tekrar hatırlatmayı kapat');
      expect(tekrar.ayar, SesliAyar.tekrarHatirlatma);
      expect(tekrar.acik, isFalse);
      final titresim = komutuTani('titreşimi kapat');
      expect(titresim.ayar, SesliAyar.titresim);
      expect(titresim.acik, isFalse);
      final erteleme = komutuTani('erteleme süresini 15 dakika yap');
      expect(erteleme.ayar, SesliAyar.ertelemeSuresi);
      expect(erteleme.secenek, '15');
      expect(komutuTani('yazıları büyüt').ayar, SesliAyar.yaziBoyutu);
      expect(komutuTani('sarı renk temasına geç').secenek, 'sarı');
    });

    test('eski komutlar değişmedi', () {
      expect(komutuTani('tekrar söyle').tur, KomutTuru.tekrar);
      expect(
        komutuTani('dokuzdaki hatırlatmayı sil').tur,
        KomutTuru.hatirlatmaSil,
      );
      expect(komutuTani('ajandamı oku').tur, KomutTuru.ajandaOku);
      expect(komutuTani('aldım').tur, KomutTuru.aldim);
      expect(komutuTani('bugün ilacımı aldım mı').tur, KomutTuru.alimSorgula);
    });
  });

  group('Türkçe iyelik eki', () {
    test('sayıya uygun ek', () {
      expect(iyelikliSayi(1), "1'i");
      expect(iyelikliSayi(2), "2'si");
      expect(iyelikliSayi(3), "3'ü");
      expect(iyelikliSayi(4), "4'ü");
      expect(iyelikliSayi(5), "5'i");
      expect(iyelikliSayi(6), "6'sı");
      expect(iyelikliSayi(9), "9'u");
      expect(iyelikliSayi(10), "10'u");
    });
  });

  group('Uzun listede önce özet', () {
    Ajanda ucHatirlatma() => Ajanda()
      ..ekle(saat: 8, dakika: 0, gtin: 'A', ilacAdi: 'ORNEKSPIRIN 100 MG')
      ..ekle(saat: 13, dakika: 0, gtin: 'B', ilacAdi: 'DENEMOL 500 MG')
      ..ekle(saat: 21, dakika: 0, gtin: 'C', ilacAdi: 'UYDURAMIN 30 MG');

    test('3 hatırlatma, 1\'i bekliyor (istenen örnek)', () {
      final a = ucHatirlatma();
      expect(a.uzunMu, isTrue);
      expect(
        a.ozetMetni(DateTime(2026, 1, 1, 10)),
        "3 hatırlatmanız var, 1'i bekliyor.",
      );
      expect(
        a.ozetMetni(DateTime(2026, 1, 1, 7)),
        '3 hatırlatmanız var, şu an bekleyen yok.',
      );
    });

    test('alınan hatırlatma beklemez', () {
      final a = ucHatirlatma();
      a.guncelle(a.bul(1)!.kopyala(sonAlim: DateTime(2026, 1, 1, 8, 5)));
      expect(
        a.ozetMetni(DateTime(2026, 1, 1, 14)),
        "3 hatırlatmanız var, 1'i bekliyor.",
      );
    });

    test('kısa listede ayrıntı hemen okunur', () {
      final a = Ajanda()
        ..ekle(saat: 9, dakika: 0, gtin: 'A', ilacAdi: 'ORNEKSPIRIN 100 MG');
      expect(a.uzunMu, isFalse);
      expect(a.ozetMetni(DateTime(2026, 1, 1, 10)), a.okunacakMetin());
    });

    test('"Bugün aldım mı?" önce sayıları söyler', () {
      final a = ucHatirlatma();
      final simdi = DateTime(2026, 1, 1, 14);
      final kayit = '${DateTime(2026, 1, 1, 8, 5).toIso8601String()}|1';
      expect(
        a.bugunkuAlimOzeti([kayit], simdi, ayrinti: false),
        startsWith(
          'Bugün 3 hatırlatmanız var. Aldınız: 1. Aldım kaydı olmayan: 1. '
          'Saati gelmeyen: 1.',
        ),
      );
      expect(
        a.bugunkuAlimOzeti([kayit], simdi),
        startsWith('Bugünkü kayıtlarınız.'),
      );
    });

    test('silinen hatırlatma geri eklenir (Geri al)', () {
      final a = ucHatirlatma();
      final silinen = a.bul(2)!;
      a.sil(2);
      expect(a.adet, 2);
      a.geriEkle(silinen);
      expect(a.adet, 3);
      expect(a.bul(2)?.ilacAdi, 'DENEMOL 500 MG');
    });
  });

  group('Saat seçicinin sade tuşları', () {
    test('"Hazır saat" sabah, öğle, akşam arasında döner', () {
      final s = SaatSecimi();
      s.sonrakiHazir();
      expect(s.bilgi.saat, 12);
      s.sonrakiHazir();
      expect(s.bilgi.saat, 20);
      s.sonrakiHazir();
      expect(s.bilgi.saat, 9);
    });

    test('"Daha erken" / "Daha geç" 15 dakika kaydırır', () {
      final s = SaatSecimi(saat: 9, dakika: 5);
      s.kaydir(ileri: true);
      expect((s.saat, s.dakika), (9, 15));
      s.kaydir(ileri: false);
      expect((s.saat, s.dakika), (9, 0));
      s.kaydir(ileri: false);
      expect((s.saat, s.dakika), (8, 45));
      final gece = SaatSecimi(saat: 23, dakika: 45)..kaydir(ileri: true);
      expect((gece.saat, gece.dakika), (0, 0));
    });
  });

  group('Tekrar hatırlatma', () {
    test('yalnızca bir kez, 10 dakika sonra', () {
      expect(tekrarDakikasi, 10);
    });

    test('ayar varsayılan olarak açık, kapatılınca saklanır', () async {
      SharedPreferences.setMockInitialValues({});
      final depo = AyarDeposu();
      expect(await depo.tekrarHatirlatmaAcikMi(), isTrue);
      final m = AyarlarModeli(depo: depo);
      await m.yukle();
      expect(m.tekrarHatirlatma, isTrue);
      await m.tekrarHatirlatmaAyarla(false);
      expect(await AyarDeposu().tekrarHatirlatmaAcikMi(), isFalse);
      expect(tekrarHatirlatmaCumlesi(false), 'Tekrar hatırlatma kapatıldı.');
      expect(
        tekrarHatirlatmaCumlesi(true),
        'Tekrar hatırlatma açıldı. Aldım denmezse 10 dakika sonra bir kez '
        'daha hatırlatırım.',
      );
    });
  });
}
