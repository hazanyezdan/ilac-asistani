/// Hatırlatma saatini sesle değil tuşlarla seçmek için ekran.
///
/// Yalnızca dört büyük tuş vardır: "Hazır saat" (sırayla sabah, öğle,
/// akşam), "Daha erken" ve "Daha geç" (15'er dakika) ve en altta "Tamam". "Hatırlatma kur" ekranının "Saat" tuşuyla açılır.
/// Seçilen saat ekranda büyük yazılır ve her değişiklikte sesli okunur.
library;

import 'package:flutter/material.dart';

import 'dugmeler.dart';
import 'saat_ayristir.dart';
import 'tema.dart';
import 'turkce.dart';
import 'yardim.dart';

/// Saat seçiminin ekrandan bağımsız mantığı (testlerde de kullanılır).
class SaatSecimi {
  SaatSecimi({this.saat = 9, this.dakika = 0});

  /// Dakika düğmeleri bu kadar adımla ilerler.
  static const int dakikaAdimi = 5;

  /// "Daha erken" / "Daha geç" tuşlarının adımı (dakika).
  static const int kaydirmaAdimi = 15;

  /// Hazır seçenekler.
  static const List<({String ad, int saat, int dakika})> hazirSecenekler = [
    (ad: 'Sabah', saat: 9, dakika: 0),
    (ad: 'Öğle', saat: 12, dakika: 0),
    (ad: 'Akşam', saat: 20, dakika: 0),
  ];

  int saat;
  int dakika;

  void saatArtir() => saat = (saat + 1) % 24;
  void saatAzalt() => saat = (saat + 23) % 24;

  /// Dakikayı bir sonraki 5'in katına götürür (55'ten sonra 00).
  void dakikaArtir() =>
      dakika = ((dakika ~/ dakikaAdimi) + 1) * dakikaAdimi % 60;

  /// Dakikayı bir önceki 5'in katına götürür (00'dan önce 55).
  void dakikaAzalt() {
    final asagi = dakika % dakikaAdimi == 0
        ? dakika - dakikaAdimi
        : dakika - dakika % dakikaAdimi;
    dakika = (asagi + 60) % 60;
  }

  /// Saati [kaydirmaAdimi] dakika ileri ya da geri alır; 15'in katına
  /// yuvarlar (09:05 → "daha geç" → 09:15). Gece yarısından sonra başa döner.
  void kaydir({required bool ileri}) {
    final toplam = saat * 60 + dakika;
    final asagi = toplam - toplam % kaydirmaAdimi;
    final yeni = ileri
        ? asagi + kaydirmaAdimi
        : (toplam % kaydirmaAdimi == 0 ? asagi - kaydirmaAdimi : asagi);
    final gun = 24 * 60;
    final t = (yeni % gun + gun) % gun;
    saat = t ~/ 60;
    dakika = t % 60;
  }

  /// Seçili saatten sonraki ilk hazır saati seçer (sonuncudan sonra başa
  /// döner).
  void sonrakiHazir() {
    final simdiki = saat * 60 + dakika;
    final sonraki = hazirSecenekler.firstWhere(
      (s) => s.saat * 60 + s.dakika > simdiki,
      orElse: () => hazirSecenekler.first,
    );
    sec(sonraki.saat, sonraki.dakika);
  }

  void sec(int yeniSaat, int yeniDakika) {
    saat = yeniSaat;
    dakika = yeniDakika;
  }

  /// Ekranda büyük yazılan saat: "09:00".
  String get yazi => saatMetni(saat, dakika);

  /// Saatin günün hangi bölümünde olduğu: "sabah", "akşam"...
  String get bolum => gununBolumu(saat);

  /// Sesli okunan metin: "Sabah 09:00".
  String get okunacakMetin =>
      '${bolum[0].toUpperCase()}${bolum.substring(1)} $yazi';

  SaatBilgisi get bilgi => SaatBilgisi(saat, dakika, donemBelirtildi: true);
}

/// Saat seçme ekranının sonucu: seçilen saat ve isteğe bağlı not.
typedef HatirlatmaSecimi = ({SaatBilgisi saat, String? not});

/// Saat seçme ekranı. "Kaydet"e basılınca seçilen saati, sol üstteki Geri
/// tuşuna basılınca `null` döner. Not, kurulduktan sonra Hatırlatmalarım
/// ekranından eklenir.
class SaatSeciciSayfasi extends StatefulWidget {
  const SaatSeciciSayfasi({
    super.key,
    required this.ilacAdi,
    required this.soyle,
    this.baslangic,
  });

  /// Hatırlatma kurulacak ilacın okunur adı (bilinmiyorsa `null`).
  final String? ilacAdi;

  /// Seçilen saati sesli okumak için.
  final Future<void> Function(String metin) soyle;

  final SaatBilgisi? baslangic;

  @override
  State<SaatSeciciSayfasi> createState() => _SaatSeciciSayfasiState();
}

class _SaatSeciciSayfasiState extends State<SaatSeciciSayfasi> {
  late final SaatSecimi _secim = SaatSecimi(
    saat: widget.baslangic?.saat ?? 9,
    dakika: widget.baslangic?.dakika ?? 0,
  );

  @override
  void initState() {
    super.initState();
    final ad = widget.ilacAdi;
    widget.soyle(
      'Hatırlatma saati ekranı${ad == null ? '' : ', $ad'}. Seçili saat: '
      '${_secim.okunacakMetin}.',
    );
  }

  void _degistir(void Function() islem) {
    setState(islem);
    widget.soyle(_secim.okunacakMetin);
  }

  @override
  Widget build(BuildContext context) {
    final ad = widget.ilacAdi;
    return EkranIskeleti(
      baslik: 'Hatırlatma saati',
      geriIpucu: 'Saati değiştirmeden Hatırlatma kur ekranına döner',
      yardim: YardimDugmesi(
        ekran: YardimEkrani.hatirlatmaSaati,
        soyle: widget.soyle,
      ),
      altIslem: BuyukDugme(
        yazi: 'Tamam',
        ipucu: 'Seçili saati kullanır ve Hatırlatma kur ekranına döner',
        simge: Icons.check_circle,
        onPressed: () => Navigator.pop<HatirlatmaSecimi>(context, (
          saat: _secim.bilgi,
          not: null,
        )),
      ),
      govde: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (ad != null) ...[
            Text(
              ad,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: YaziBoyutu.normal,
                fontWeight: FontWeight.bold,
                color: Renkler.yazi,
              ),
            ),
            const SizedBox(height: 8),
          ],
          _saatGostergesi(),
          const SizedBox(height: 16),
          BuyukDugme(
            yazi: 'Hazır saat',
            ipucu: 'Sırayla sabah 09:00, öğle 12:00 ve akşam 20:00 seçer',
            simge: Icons.schedule,
            onPressed: () => _degistir(_secim.sonrakiHazir),
          ),
          const SizedBox(height: 12),
          _artirAzalt(
            artirYazi: 'Daha geç',
            artirAnlam: 'Daha geç: ${SaatSecimi.kaydirmaAdimi} dakika ileri',
            azaltYazi: 'Daha erken',
            azaltAnlam: 'Daha erken: ${SaatSecimi.kaydirmaAdimi} dakika geri',
            artir: () => _secim.kaydir(ileri: true),
            azalt: () => _secim.kaydir(ileri: false),
          ),
        ],
      ),
    );
  }

  /// Seçili saat: büyük rakamlar ve altında günün bölümü (yalnızca sayıya
  /// bakmadan da sabah mı akşam mı olduğu anlaşılsın).
  Widget _saatGostergesi() {
    return Semantics(
      label: 'Seçili saat: ${_secim.okunacakMetin}',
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
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  _secim.yazi,
                  style: TextStyle(
                    fontSize: 64,
                    fontWeight: FontWeight.bold,
                    color: Renkler.yazi,
                  ),
                ),
              ),
              Text(
                _secim.bolum,
                style: TextStyle(
                  fontSize: YaziBoyutu.baslik,
                  fontWeight: FontWeight.bold,
                  color: Renkler.uyari,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _artirAzalt({
    required String artirYazi,
    required String artirAnlam,
    required String azaltYazi,
    required String azaltAnlam,
    required VoidCallback artir,
    required VoidCallback azalt,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: BuyukDugme(
            yazi: azaltYazi,
            anlam: azaltAnlam,
            ipucu: 'Yeni saat sesli okunur',
            simge: Icons.remove,
            kompakt: true,
            onPressed: () => _degistir(azalt),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: BuyukDugme(
            yazi: artirYazi,
            anlam: artirAnlam,
            ipucu: 'Yeni saat sesli okunur',
            simge: Icons.add,
            kompakt: true,
            onPressed: () => _degistir(artir),
          ),
        ),
      ],
    );
  }
}
