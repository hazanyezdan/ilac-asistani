/// Ayarlar ekranı: bütün seçenekler büyük tuşlarla, TalkBack ile okunur.
/// Her değişiklik hemen telefona kaydedilir ve sesli onaylanır.
library;

import 'package:flutter/material.dart';

import 'ayarlar.dart';
import 'dokunarak_dinle.dart';
import 'dugmeler.dart';
import 'titresim.dart';
import 'yardim.dart';

/// Ayarlar ekranının ana ekrandan istediği işler.
class AyarEylemleri {
  const AyarEylemleri({
    required this.soyle,
    required this.konusmaHiziUygula,
    required this.bildirimleriYenidenKur,
    required this.rehberiGoster,
    required this.titret,
    required this.bipAcik,
    required this.bipAyarla,
    required this.ikiKezDokunma,
    required this.ikiKezDokunmaAyarla,
  });

  final Future<void> Function(String metin) soyle;
  final Future<void> Function(KonusmaHizi hiz) konusmaHiziUygula;
  final Future<void> Function() bildirimleriYenidenKur;
  final Future<void> Function() rehberiGoster;
  final Future<void> Function(TitresimDeseni desen) titret;
  final bool Function() bipAcik;
  final Future<void> Function(bool acik) bipAyarla;
  final bool Function() ikiKezDokunma;
  final Future<void> Function(bool acik) ikiKezDokunmaAyarla;
}

/// Konuşma hızı seçilince söylenen örnek cümle.
String konusmaHiziOrnegi(KonusmaHizi h) =>
    'Konuşma hızı: ${h.ad}. Bu cümleyi ${h.ad.toLowerCase()} hızda '
    'okuyorum.';

class AyarlarSayfasi extends StatefulWidget {
  const AyarlarSayfasi({super.key, required this.eylemler});

  final AyarEylemleri eylemler;

  @override
  State<AyarlarSayfasi> createState() => _AyarlarSayfasiState();
}

class _AyarlarSayfasiState extends State<AyarlarSayfasi> {
  AyarEylemleri get _e => widget.eylemler;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _e.soyle(
          'Ayarlar ekranı. Seçenekleri duymak için Yardım tuşuna basın.',
        );
      }
    });
  }

  Future<void> _hiz(AyarlarModeli m, KonusmaHizi h) async {
    await m.konusmaHiziSec(h);
    await _e.konusmaHiziUygula(h);
    await _e.soyle(konusmaHiziOrnegi(h));
  }

  Future<void> _yazi(AyarlarModeli m, YaziBoyutuSecimi b) async {
    await m.yaziBoyutuSec(b);
    await _e.soyle('Yazı boyutu: ${b.ad}.');
  }

  Future<void> _renk(AyarlarModeli m, RenkTemasi t) async {
    await m.renkTemasiSec(t);
    await _e.soyle('Renk teması: ${t.ad}.');
  }

  Future<void> _erteleme(AyarlarModeli m, int dakika) async {
    await m.ertelemeSec(dakika);
    // Bildirimdeki "Ertele (… dakika)" düğmesinin yazısı da değişsin.
    await _e.bildirimleriYenidenKur();
    await _e.soyle(
      'Erteleme süresi: $dakika dakika. Ertele tuşu $dakika dakika sonra '
      'yeniden hatırlatır.',
    );
  }

  Future<void> _titresim(AyarlarModeli m, bool acik) async {
    await m.titresimAyarla(acik);
    if (acik) await _e.titret(TitresimDeseni.basari);
    await _e.soyle(acik ? 'Titreşim açıldı.' : 'Titreşim kapatıldı.');
  }

  Future<void> _dokunarak(AyarlarModeli m, bool acik) async {
    final talkBack =
        DokunarakDinleKapsami.oku(context)?.ekranOkuyucuAcik() ?? false;
    await m.dokunarakDinleAyarla(acik);
    await _e.soyle(
      acik
          ? 'Dokunarak dinle açıldı. $dokunarakDinleAciklamasi'
                '${talkBack ? ' TalkBack açıkken TalkBack\'in kendi dokunma '
                          'kuralları geçerlidir.' : ''}'
          : 'Dokunarak dinle kapatıldı. Tuşlar tek dokunuşla çalışır.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = AyarKapsami.of(context);
    final talkBack =
        DokunarakDinleKapsami.oku(context)?.ekranOkuyucuAcik() ?? false;
    const bosluk = SizedBox(height: 12);
    const bolumArasi = SizedBox(height: 24);
    return Scaffold(
      appBar: AppBar(
        leading: const GeriTusu(ipucu: 'Ana ekrana döner'),
        title: const Text('Ayarlar'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            YardimDugmesi(ekran: YardimEkrani.ayarlar, soyle: _e.soyle),
            bolumArasi,
            const BolumBasligi('Konuşma hızı'),
            bosluk,
            for (final h in KonusmaHizi.values) ...[
              SecenekDugmesi(
                yazi: h.ad,
                ipucu: 'Uygulamanın konuşma hızını ${h.ad.toLowerCase()} yapar',
                secili: m.konusmaHizi == h,
                onPressed: () => _hiz(m, h),
              ),
              bosluk,
            ],
            bolumArasi,
            const BolumBasligi('Yazı boyutu'),
            bosluk,
            for (final b in YaziBoyutuSecimi.values) ...[
              SecenekDugmesi(
                yazi: b.ad,
                ipucu: 'Yazıları ${b.ad.toLowerCase()} gösterir',
                secili: m.yaziBoyutu == b,
                onPressed: () => _yazi(m, b),
              ),
              bosluk,
            ],
            bolumArasi,
            const BolumBasligi('Renk teması'),
            bosluk,
            for (final t in RenkTemasi.values) ...[
              SecenekDugmesi(
                yazi: t.ad,
                ipucu: 'Ekran renklerini ${t.ad.toLowerCase()} yapar',
                secili: m.renkTemasi == t,
                onPressed: () => _renk(m, t),
              ),
              bosluk,
            ],
            bolumArasi,
            const BolumBasligi('Erteleme süresi'),
            bosluk,
            for (final d in ertelemeSecenekleri) ...[
              SecenekDugmesi(
                yazi: '$d dakika',
                ipucu: 'Ertele tuşu $d dakika sonra yeniden hatırlatır',
                secili: m.ertelemeDakikasi == d,
                onPressed: () => _erteleme(m, d),
              ),
              bosluk,
            ],
            bolumArasi,
            const BolumBasligi('Diğer ayarlar'),
            bosluk,
            AyarAnahtari(
              baslik: 'Titreşim',
              aciklama:
                  'Kod okununca kısa, işlem başarılı olunca iki kısa, uyarıda '
                  'tek uzun titreşim.',
              acik: m.titresimAcik,
              onChanged: (acik) => _titresim(m, acik),
            ),
            bosluk,
            AyarAnahtari(
              baslik: 'Dokunarak dinle',
              aciklama: talkBack
                  ? 'TalkBack açık olduğu için şu an kullanılmıyor; TalkBack '
                        'aynı işi yapar.'
                  : 'Açıksa tuşa bir kez dokununca adını söyler, iki kez '
                        'dokununca çalışır.',
              acik: m.dokunarakDinle,
              onChanged: (acik) => _dokunarak(m, acik),
            ),
            bosluk,
            AyarAnahtari(
              baslik: 'Bip sesiyle yönlendirme',
              aciklama:
                  'Kod görünüp okunamadığında bip çalar; kod yaklaştıkça '
                  'hızlanır.',
              acik: _e.bipAcik(),
              onChanged: (acik) async {
                await _e.bipAyarla(acik);
                if (mounted) setState(() {});
              },
            ),
            bosluk,
            AyarAnahtari(
              baslik: 'Ekrana iki kez dokununca dinle',
              aciklama:
                  'Açıksa ana ekranın boş bir yerine iki kez dokununca mikrofon '
                  'açılır. Dokunarak dinle açıkken çalışmaz.',
              acik: _e.ikiKezDokunma(),
              onChanged: (acik) async {
                await _e.ikiKezDokunmaAyarla(acik);
                if (mounted) setState(() {});
              },
            ),
            bolumArasi,
            BuyukDugme(
              yazi: 'İlk kullanım rehberini tekrar göster',
              ipucu: 'Tuşları ve temel işlemleri tanıtan rehberi açar',
              simge: Icons.school,
              onPressed: _e.rehberiGoster,
            ),
            bosluk,
            BuyukDugme(
              yazi: 'Geri dön',
              ipucu: 'Ana ekrana döner',
              simge: Icons.arrow_back,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
