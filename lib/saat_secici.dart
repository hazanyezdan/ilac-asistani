/// Hatırlatma saatini sesle değil tuşlarla seçmek için ekran.
///
/// Hazır seçenekler (Sabah 09:00, Öğle 12:00, Akşam 20:00) ve saati/dakikayı
/// artırıp azaltan büyük + / – düğmeleri vardır. Seçilen saat ekranda büyük
/// yazılır ve her değişiklikte sesli okunur; "Kaydet" ile onaylanır.
library;

import 'package:flutter/material.dart';

import 'dugmeler.dart';
import 'saat_ayristir.dart';
import 'tema.dart';
import 'turkce.dart';

/// Saat seçiminin ekrandan bağımsız mantığı (testlerde de kullanılır).
class SaatSecimi {
  SaatSecimi({this.saat = 9, this.dakika = 0});

  /// Dakika düğmeleri bu kadar adımla ilerler.
  static const int dakikaAdimi = 5;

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

/// Saat seçme ekranı. "Kaydet"e basılınca seçilen saati, "Vazgeç"e ya da
/// geri tuşuna basılınca `null` döner.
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
      '${ad == null ? '' : '$ad için '}hatırlatma saati seçin. Seçili saat: '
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
    return Scaffold(
      appBar: AppBar(title: const Text('Hatırlatma saati')),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Seçili saat kaydırılan alanın dışında, hep üstte görünür.
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (ad != null)
                    Text(
                      ad,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: YaziBoyutu.normal,
                        fontWeight: FontWeight.bold,
                        color: Renkler.yazi,
                      ),
                    ),
                  const SizedBox(height: 8),
                  _saatGostergesi(),
                ],
              ),
            ),
            Expanded(child: _dugmeler()),
          ],
        ),
      ),
    );
  }

  Widget _dugmeler() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 16),
        const Text(
          'Hazır saatler',
          style: TextStyle(
            fontSize: YaziBoyutu.baslik,
            fontWeight: FontWeight.bold,
            color: Renkler.uyari,
          ),
        ),
        const SizedBox(height: 8),
        for (final s in SaatSecimi.hazirSecenekler) ...[
          BuyukDugme(
            yazi: '${s.ad} ${saatMetni(s.saat, s.dakika)}',
            ipucu: 'Saati ${saatMetni(s.saat, s.dakika)} yapar',
            simge: Icons.schedule,
            onPressed: () => _degistir(() => _secim.sec(s.saat, s.dakika)),
          ),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 8),
        const Text(
          'Saati değiştir',
          style: TextStyle(
            fontSize: YaziBoyutu.baslik,
            fontWeight: FontWeight.bold,
            color: Renkler.uyari,
          ),
        ),
        const SizedBox(height: 8),
        _artirAzalt(
          artirYazi: 'Saat +',
          artirAnlam: 'Saati bir artır',
          azaltYazi: 'Saat –',
          azaltAnlam: 'Saati bir azalt',
          artir: _secim.saatArtir,
          azalt: _secim.saatAzalt,
        ),
        const SizedBox(height: 12),
        _artirAzalt(
          artirYazi: 'Dakika +',
          artirAnlam: 'Dakikayı ${SaatSecimi.dakikaAdimi} artır',
          azaltYazi: 'Dakika –',
          azaltAnlam: 'Dakikayı ${SaatSecimi.dakikaAdimi} azalt',
          artir: _secim.dakikaArtir,
          azalt: _secim.dakikaAzalt,
        ),
        const SizedBox(height: 24),
        BuyukDugme(
          yazi: 'Kaydet',
          ipucu: 'Seçili saat için her gün hatırlatma kurar',
          simge: Icons.check_circle,
          onPressed: () => Navigator.pop(context, _secim.bilgi),
        ),
        const SizedBox(height: 12),
        BuyukDugme(
          yazi: 'Vazgeç',
          ipucu: 'Hatırlatma kurmadan geri döner',
          simge: Icons.close,
          onPressed: () => Navigator.pop(context),
        ),
      ],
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
                  style: const TextStyle(
                    fontSize: 64,
                    fontWeight: FontWeight.bold,
                    color: Renkler.yazi,
                  ),
                ),
              ),
              Text(
                _secim.bolum,
                style: const TextStyle(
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
