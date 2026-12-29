/// "Hatırlatma kur" ekranı: bir ya da birden fazla ilaca aynı saatte tek
/// seferde hatırlatma kurmak için.
///
/// Ana ekran kalabalıklaşmasın diye "Başka ilaç ekle" yalnızca bu ekranda
/// vardır. Büyük tuşlar: "Saat: Sabah 09:00" (saat seçme ekranını açar),
/// "Başka ilaç ekle" (kameraya döner; okutulan kutu listeye eklenir),
/// iki ve daha fazla ilaçta "Son ekleneni çıkar" ve en altta "Kaydet".
library;

import 'package:flutter/material.dart';

import 'dugmeler.dart';
import 'ilac_veritabani.dart';
import 'saat_ayristir.dart';
import 'saat_secici.dart';
import 'tema.dart';
import 'turkce.dart';
import 'yardim.dart';

/// Okutulan, hatırlatma kurulabilecek ilaç.
typedef OkunanIlac = ({String gtin, String? ad, DateTime? skt});

/// İlacın söylenecek adı (dozuyla birlikte: "Coraspin 100 miligram").
String ilacinOkunurAdi(OkunanIlac ilac) =>
    ilac.ad == null ? 'adı listede olmayan ilaç' : kisaAd(ilac.ad!);

/// Kurulmayı bekleyen hatırlatmalar: ilaçlar ve ortak saat.
class HatirlatmaTaslagi {
  HatirlatmaTaslagi(OkunanIlac ilk, {SaatBilgisi? saat})
    : ilaclar = [ilk],
      saat = saat ?? const SaatBilgisi(9, 0, donemBelirtildi: true);

  /// Bir seferde en fazla bu kadar ilaç eklenebilir (liste uzun ve
  /// karışık olmasın).
  static const int enFazla = 5;

  final List<OkunanIlac> ilaclar;
  SaatBilgisi saat;

  bool get doluMu => ilaclar.length >= enFazla;
  bool iceriyor(String gtin) => ilaclar.any((i) => i.gtin == gtin);

  /// İlacı ekler. Zaten listedeyse ya da liste doluysa `false`.
  bool ekle(OkunanIlac ilac) {
    if (doluMu || iceriyor(ilac.gtin)) return false;
    ilaclar.add(ilac);
    return true;
  }

  /// Son ekleneni çıkarır (ilk ilaç çıkarılmaz).
  OkunanIlac? sonuncuyuCikar() =>
      ilaclar.length < 2 ? null : ilaclar.removeLast();

  /// "Coraspin 100 miligram ve Majezik 100 miligram"
  String get adlar => listeYaz([for (final i in ilaclar) ilacinOkunurAdi(i)]);

  /// "Sabah 09:00"
  String get saatYazisi =>
      SaatSecimi(saat: saat.saat, dakika: saat.dakika).okunacakMetin;

  /// "Coraspin 100 miligram" ya da "2 ilaç: Coraspin … ve Majezik …"
  String get ilacCumlesi =>
      ilaclar.length == 1 ? adlar : '${ilaclar.length} ilaç: $adlar';

  /// Ekran açılınca söylenen cümle.
  String get acilisCumlesi =>
      'Hatırlatma kur ekranı. $ilacCumlesi. Saat: $saatYazisi.';
}

/// Ekrandan dönüş: hatırlatmaları kur ya da başka ilaç ekle. `null`: Geri.
enum TaslakSecimi { kaydet, baskaIlacEkle }

class HatirlatmaKurSayfasi extends StatefulWidget {
  const HatirlatmaKurSayfasi({
    super.key,
    required this.taslak,
    required this.soyle,
    this.acilisEki,
  });

  final HatirlatmaTaslagi taslak;
  final Future<void> Function(String metin) soyle;

  /// Açılış cümlesinden önce söylenecek kısa sonuç (ör. "Majezik 100
  /// miligram eklendi.").
  final String? acilisEki;

  @override
  State<HatirlatmaKurSayfasi> createState() => _HatirlatmaKurSayfasiState();
}

class _HatirlatmaKurSayfasiState extends State<HatirlatmaKurSayfasi> {
  HatirlatmaTaslagi get _t => widget.taslak;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ek = widget.acilisEki;
      if (!mounted) return;
      widget.soyle('${ek == null ? '' : '$ek '}${_t.acilisCumlesi}');
    });
  }

  Future<void> _saatSec() async {
    final secim = await Navigator.of(context).push<HatirlatmaSecimi>(
      MaterialPageRoute(
        builder: (_) => SaatSeciciSayfasi(
          ilacAdi: _t.ilaclar.length == 1
              ? _t.adlar
              : '${_t.ilaclar.length} ilaç',
          soyle: widget.soyle,
          baslangic: _t.saat,
        ),
      ),
    );
    if (!mounted) return;
    if (secim == null) {
      await widget.soyle('Saat değişmedi. Hatırlatma kur ekranı.');
      return;
    }
    setState(() => _t.saat = secim.saat);
    await widget.soyle('Hatırlatma kur ekranı. Saat: ${_t.saatYazisi}.');
  }

  Future<void> _cikar() async {
    final cikan = _t.sonuncuyuCikar();
    if (cikan == null) return;
    setState(() {});
    await widget.soyle(
      '${ilacinOkunurAdi(cikan)} çıkarıldı. ${_t.ilacCumlesi}.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final cok = _t.ilaclar.length > 1;
    return EkranIskeleti(
      baslik: 'Hatırlatma kur',
      geriIpucu: 'Hatırlatma kurmadan ana ekrana döner',
      yardim: YardimDugmesi(
        ekran: YardimEkrani.hatirlatmaKur,
        soyle: widget.soyle,
      ),
      altIslem: BuyukDugme(
        yazi: 'Kaydet',
        ipucu: cok
            ? '${_t.ilaclar.length} ilacın hepsine her gün ${_t.saatYazisi} '
                  'hatırlatma kurar'
            : 'Her gün ${_t.saatYazisi} hatırlatma kurar',
        simge: Icons.check_circle,
        onPressed: () => Navigator.pop(context, TaslakSecimi.kaydet),
      ),
      govde: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ilacListesi(),
          const SizedBox(height: 16),
          DegerDugmesi(
            ad: 'Saat',
            deger: _t.saatYazisi,
            ipucu: 'Saat seçme ekranını açar',
            simge: Icons.schedule,
            onPressed: _saatSec,
          ),
          const SizedBox(height: 12),
          BuyukDugme(
            yazi: 'Başka ilaç ekle',
            ipucu: _t.doluMu
                ? 'En fazla ${HatirlatmaTaslagi.enFazla} ilaç eklenebilir'
                : 'Kameraya döner; okuttuğunuz kutu bu listeye eklenir',
            simge: Icons.add_circle,
            onPressed: _t.doluMu
                ? null
                : () => Navigator.pop(context, TaslakSecimi.baskaIlacEkle),
          ),
          if (cok) ...[
            const SizedBox(height: 12),
            BuyukDugme(
              yazi: 'Son ekleneni çıkar',
              ipucu:
                  '${ilacinOkunurAdi(_t.ilaclar.last)} ilacını listeden '
                  'çıkarır',
              simge: Icons.remove_circle,
              onPressed: _cikar,
            ),
          ],
        ],
      ),
    );
  }

  /// İlaçlar ve saat: büyük yazıyla, TalkBack'te tek parça okunur.
  Widget _ilacListesi() {
    final stil = TextStyle(
      fontSize: YaziBoyutu.normal,
      fontWeight: FontWeight.bold,
      color: Renkler.yazi,
    );
    return Semantics(
      label: '${_t.ilacCumlesi}. Saat: ${_t.saatYazisi}.',
      liveRegion: true,
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Renkler.yuzey,
            border: Border.all(color: Renkler.vurgu, width: 3),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, ilac) in _t.ilaclar.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    _t.ilaclar.length == 1
                        ? ilacinOkunurAdi(ilac)
                        : '${i + 1}. ${ilacinOkunurAdi(ilac)}',
                    style: stil,
                  ),
                ),
              const SizedBox(height: 4),
              Text(
                'Her gün ${_t.saatYazisi}',
                style: stil.copyWith(color: Renkler.uyari),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
