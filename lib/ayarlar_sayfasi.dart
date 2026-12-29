/// Ayarlar ekranı. Seçenekler üç gruba ayrılmıştır; her ekranda en fazla
/// dört büyük tuş vardır. Birkaç seçenekli ayarlar (konuşma hızı gibi) tek
/// tuştur: her basış sonraki seçeneğe geçer ve yeni değeri söyler. Her
/// değişiklik hemen telefona kaydedilir.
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

/// Ayar grupları.
enum AyarGrubu {
  sesVeDokunma('Ses ve dokunma', Icons.record_voice_over),
  gorunum('Görünüm', Icons.text_fields),
  hatirlatmalar('Hatırlatmalar', Icons.alarm);

  const AyarGrubu(this.ad, this.simge);
  final String ad;
  final IconData simge;
}

/// Listede [simdiki]'den sonra gelen seçenek (sondan sonra başa döner).
T sonraki<T>(List<T> secenekler, T simdiki) =>
    secenekler[(secenekler.indexOf(simdiki) + 1) % secenekler.length];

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
      if (mounted) _e.soyle('Ayarlar ekranı.');
    });
  }

  Future<void> _grubuAc(AyarGrubu g) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AyarGrubuSayfasi(grup: g, eylemler: _e),
      ),
    );
    if (mounted) await _e.soyle('Ayarlar ekranı.');
  }

  @override
  Widget build(BuildContext context) {
    const bosluk = SizedBox(height: 12);
    return EkranIskeleti(
      baslik: 'Ayarlar',
      geriIpucu: 'Ana ekrana döner',
      yardim: YardimDugmesi(ekran: YardimEkrani.ayarlar, soyle: _e.soyle),
      govde: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final g in AyarGrubu.values) ...[
            BuyukDugme(
              yazi: g.ad,
              ipucu: '${g.ad} ayarlarını açar',
              simge: g.simge,
              onPressed: () => _grubuAc(g),
            ),
            bosluk,
          ],
          BuyukDugme(
            yazi: 'İlk kullanım rehberi',
            ipucu: 'Tuşları ve temel işlemleri tanıtan rehberi açar',
            simge: Icons.school,
            onPressed: _e.rehberiGoster,
          ),
        ],
      ),
    );
  }
}

/// Bir ayar grubunun ekranı (en fazla dört ayar).
class AyarGrubuSayfasi extends StatefulWidget {
  const AyarGrubuSayfasi({
    super.key,
    required this.grup,
    required this.eylemler,
  });

  final AyarGrubu grup;
  final AyarEylemleri eylemler;

  @override
  State<AyarGrubuSayfasi> createState() => _AyarGrubuSayfasiState();
}

class _AyarGrubuSayfasiState extends State<AyarGrubuSayfasi> {
  AyarEylemleri get _e => widget.eylemler;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _e.soyle('${widget.grup.ad} ayarları.');
    });
  }

  Future<void> _hiz(AyarlarModeli m) async {
    final h = sonraki(KonusmaHizi.values, m.konusmaHizi);
    await m.konusmaHiziSec(h);
    await _e.konusmaHiziUygula(h);
    await _e.soyle(konusmaHiziOrnegi(h));
  }

  Future<void> _yazi(AyarlarModeli m) async {
    final b = sonraki(YaziBoyutuSecimi.values, m.yaziBoyutu);
    await m.yaziBoyutuSec(b);
    await _e.soyle('Yazı boyutu: ${b.ad}.');
  }

  Future<void> _renk(AyarlarModeli m) async {
    final t = sonraki(RenkTemasi.values, m.renkTemasi);
    await m.renkTemasiSec(t);
    await _e.soyle('Renk teması: ${t.ad}.');
  }

  Future<void> _erteleme(AyarlarModeli m) async {
    final dakika = sonraki(ertelemeSecenekleri, m.ertelemeDakikasi);
    await m.ertelemeSec(dakika);
    // Bildirimdeki "Ertele (… dakika)" düğmesinin yazısı da değişsin.
    await _e.bildirimleriYenidenKur();
    await _e.soyle(
      'Erteleme süresi: $dakika dakika. Ertele tuşu $dakika dakika sonra '
      'yeniden hatırlatır.',
    );
  }

  Future<void> _tekrar(AyarlarModeli m, bool acik) async {
    await m.tekrarHatirlatmaAyarla(acik);
    await _e.bildirimleriYenidenKur();
    await _e.soyle(tekrarHatirlatmaCumlesi(acik));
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

  List<Widget> _ayarlar(AyarlarModeli m) {
    final talkBack =
        DokunarakDinleKapsami.oku(context)?.ekranOkuyucuAcik() ?? false;
    switch (widget.grup) {
      case AyarGrubu.sesVeDokunma:
        return [
          DegerDugmesi(
            ad: 'Konuşma hızı',
            deger: m.konusmaHizi.ad,
            ipucu: 'Basınca sonraki hıza geçer: yavaş, normal, hızlı',
            simge: Icons.speed,
            onPressed: () => _hiz(m),
          ),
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
          AyarAnahtari(
            baslik: 'Bip sesiyle yönlendirme',
            aciklama:
                'Kod kamerada görünüp okunamadığında bip çalar; kod ortaya ve '
                'yakına geldikçe bip hızlanır.',
            acik: _e.bipAcik(),
            onChanged: (acik) async {
              await _e.bipAyarla(acik);
              if (mounted) setState(() {});
            },
          ),
        ];
      case AyarGrubu.gorunum:
        return [
          DegerDugmesi(
            ad: 'Yazı boyutu',
            deger: m.yaziBoyutu.ad,
            ipucu: 'Basınca sonraki yazı boyutuna geçer',
            simge: Icons.format_size,
            onPressed: () => _yazi(m),
          ),
          DegerDugmesi(
            ad: 'Renk teması',
            deger: m.renkTemasi.ad,
            ipucu: 'Basınca sonraki renk temasına geçer',
            simge: Icons.palette,
            onPressed: () => _renk(m),
          ),
        ];
      case AyarGrubu.hatirlatmalar:
        return [
          DegerDugmesi(
            ad: 'Erteleme süresi',
            deger: '${m.ertelemeDakikasi} dakika',
            ipucu: 'Basınca sonraki süreye geçer: 5, 10 ya da 15 dakika',
            simge: Icons.snooze,
            onPressed: () => _erteleme(m),
          ),
          AyarAnahtari(
            baslik: '10 dakika sonra tekrar hatırlat',
            aciklama:
                'Açıksa, Aldım denmezse 10 dakika sonra bir kez daha '
                'hatırlatır.',
            acik: m.tekrarHatirlatma,
            onChanged: (acik) => _tekrar(m, acik),
          ),
          AyarAnahtari(
            baslik: 'Titreşim',
            aciklama:
                'Kod okununca kısa, işlem başarılı olunca iki kısa, uyarıda '
                'tek uzun titreşim.',
            acik: m.titresimAcik,
            onChanged: (acik) => _titresim(m, acik),
          ),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = AyarKapsami.of(context);
    return EkranIskeleti(
      baslik: widget.grup.ad,
      geriIpucu: 'Ayarlar ekranına döner',
      yardim: YardimDugmesi(
        ekran: switch (widget.grup) {
          AyarGrubu.sesVeDokunma => YardimEkrani.sesAyarlari,
          AyarGrubu.gorunum => YardimEkrani.gorunumAyarlari,
          AyarGrubu.hatirlatmalar => YardimEkrani.hatirlatmaAyarlari,
        },
        soyle: _e.soyle,
      ),
      govde: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final a in _ayarlar(m)) ...[a, const SizedBox(height: 12)],
        ],
      ),
    );
  }
}

/// "10 dakika sonra tekrar hatırlat" ayarı değişince söylenen cümle.
String tekrarHatirlatmaCumlesi(bool acik) => acik
    ? 'Tekrar hatırlatma açıldı. Aldım denmezse 10 dakika sonra bir kez daha '
          'hatırlatırım.'
    : 'Tekrar hatırlatma kapatıldı.';
