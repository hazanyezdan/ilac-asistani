/// Hatırlatmalarım ekranı ve tek bir hatırlatmanın ekranı.
///
/// Liste açılınca önce özet söylenir ("3 hatırlatmanız var, 1'i bekliyor");
/// ayrıntı en alttaki "Hepsini oku" tuşuyla okunur. Her satır tek bir büyük
/// tuştur; basınca o hatırlatmanın ekranı açılır (Sil, Not). Silmeden önce
/// onay istenir, sildikten sonra kısa süre "Geri al" tuşu çıkar.
library;

import 'package:flutter/material.dart';

import 'ajanda.dart';
import 'dokunarak_dinle.dart';
import 'dugmeler.dart';
import 'tema.dart';
import 'turkce.dart';
import 'yardim.dart';

/// Hatırlatma ekranlarının ana ekrandan istediği işler.
class ListeEylemleri {
  const ListeEylemleri({
    required this.ajanda,
    required this.degisti,
    required this.soyle,
    required this.sil,
    required this.notDuzenle,
    required this.geriAl,
    required this.geriAlinabilir,
  });

  /// Güncel ajanda.
  final Ajanda Function() ajanda;

  /// Ajanda değişince haber verir (ekran yeniden çizilir).
  final Listenable degisti;
  final Future<void> Function(String metin) soyle;

  /// Onay ister, siler ve sonucu söyler. Silindiyse `true`.
  final Future<bool> Function(Hatirlatma h) sil;
  final Future<void> Function(Hatirlatma h) notDuzenle;
  final Future<void> Function() geriAl;

  /// Geri alınabilecek son işlemin adı ("Hatırlatma silme"); yoksa `null`.
  final ValueNotifier<String?> geriAlinabilir;
}

/// Listenin açılış cümlesi.
String hatirlatmalarimCumlesi(Ajanda ajanda, DateTime simdi) {
  final ozet = ajanda.ozetMetni(simdi);
  return 'Hatırlatmalarım ekranı. $ozet'
      '${ajanda.uzunMu ? ' Hepsini duymak için en alttaki Hepsini oku tuşuna '
                'basın.' : ''}';
}

/// Satırın ve hatırlatma ekranının okunan metni.
String hatirlatmaAciklamasi(Hatirlatma h, DateTime simdi) {
  final alindi = Ajanda.bugunAlindiYazisi(h, simdi);
  final notCumlesi = h.notCumlesi;
  return 'Her gün ${gununBolumu(h.saat)} saat ${h.saatYazisi}, '
      '${h.okunacakAd}'
      '${notCumlesi == null ? '' : '. $notCumlesi'}'
      '${alindi == null ? '' : '. $alindi'}';
}

class HatirlatmalarimSayfasi extends StatefulWidget {
  const HatirlatmalarimSayfasi({super.key, required this.eylemler});

  final ListeEylemleri eylemler;

  @override
  State<HatirlatmalarimSayfasi> createState() => _HatirlatmalarimSayfasiState();
}

class _HatirlatmalarimSayfasiState extends State<HatirlatmalarimSayfasi> {
  ListeEylemleri get _e => widget.eylemler;

  @override
  void initState() {
    super.initState();
    _e.soyle(hatirlatmalarimCumlesi(_e.ajanda(), DateTime.now()));
  }

  Future<void> _ac(Hatirlatma h) async {
    final silindi = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => HatirlatmaSayfasi(id: h.id, eylemler: _e),
      ),
    );
    // Silindiyse ana ekran "Silindi, geri almak için…" dedi; üstüne konuşma.
    if (mounted && silindi != true) {
      await _e.soyle('Hatırlatmalarım ekranı.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_e.degisti, _e.geriAlinabilir]),
      builder: (context, _) {
        final ajanda = _e.ajanda();
        final liste = ajanda.sirali;
        final geriAl = _e.geriAlinabilir.value;
        final simdi = DateTime.now();
        return EkranIskeleti(
          baslik: 'Hatırlatmalarım (${liste.length})',
          geriIpucu: 'Önceki ekrana döner',
          yardim: YardimDugmesi(
            ekran: YardimEkrani.hatirlatmalarim,
            soyle: _e.soyle,
          ),
          altIslem: liste.isEmpty
              ? null
              : BuyukDugme(
                  yazi: 'Hepsini oku',
                  ipucu: 'Bütün hatırlatmaları saatleriyle tek tek okur',
                  simge: Icons.volume_up,
                  onPressed: () => _e.soyle(ajanda.okunacakMetin()),
                ),
          govde: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (geriAl != null) ...[
                BuyukDugme(
                  yazi: 'Geri al',
                  ipucu: '$geriAl işlemini geri alır',
                  simge: Icons.undo,
                  onPressed: _e.geriAl,
                ),
                const SizedBox(height: 16),
              ],
              if (liste.isEmpty)
                Text(
                  'Kurulu hatırlatma yok. Bir ilacın karekodunu okutun, sonra '
                  'ana ekrandaki Hatırlatma kur tuşuna basın.',
                  style: TextStyle(
                    fontSize: YaziBoyutu.normal,
                    color: Renkler.yazi,
                  ),
                ),
              for (final h in liste) ...[
                _Satir(
                  h: h,
                  aciklama: hatirlatmaAciklamasi(h, simdi),
                  onPressed: () => _ac(h),
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// Listedeki bir hatırlatma: tek büyük tuş.
class _Satir extends StatelessWidget {
  const _Satir({
    required this.h,
    required this.aciklama,
    required this.onPressed,
  });

  final Hatirlatma h;
  final String aciklama;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final alindi = Ajanda.bugunAlindiYazisi(h, DateTime.now());
    final not = h.not;
    final eylem = dokunmaSar(
      context,
      ad: aciklama,
      aciklama: 'Notu değiştirmek ya da silmek için açar',
      eylem: onPressed,
    );
    return Semantics(
      button: true,
      label: aciklama,
      hint: 'Notu değiştirmek ya da silmek için açar',
      excludeSemantics: true,
      onTap: eylem,
      child: OutlinedButton(
        onPressed: eylem,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(enKucukDugmeYuksekligi),
          foregroundColor: Renkler.yazi,
          backgroundColor: Renkler.yuzey,
          side: BorderSide(color: Renkler.vurgu, width: 3),
          padding: const EdgeInsets.all(12),
          alignment: Alignment.centerLeft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${h.saatYazisi}  ${h.okunacakAd}',
              style: TextStyle(
                fontSize: YaziBoyutu.buyuk,
                fontWeight: FontWeight.bold,
                color: Renkler.yazi,
              ),
            ),
            if (alindi != null)
              Text(
                alindi,
                style: TextStyle(
                  fontSize: YaziBoyutu.normal,
                  fontWeight: FontWeight.bold,
                  color: Renkler.yazi,
                ),
              ),
            if (not != null)
              Text(
                'Not: $not',
                style: TextStyle(
                  fontSize: YaziBoyutu.normal,
                  fontWeight: FontWeight.bold,
                  color: Renkler.uyari,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Tek bir hatırlatmanın ekranı: bilgiler, "Sil" ve en altta not tuşu.
/// Silinince `true` ile kapanır.
class HatirlatmaSayfasi extends StatefulWidget {
  const HatirlatmaSayfasi({
    super.key,
    required this.id,
    required this.eylemler,
  });

  final int id;
  final ListeEylemleri eylemler;

  @override
  State<HatirlatmaSayfasi> createState() => _HatirlatmaSayfasiState();
}

class _HatirlatmaSayfasiState extends State<HatirlatmaSayfasi> {
  ListeEylemleri get _e => widget.eylemler;

  Hatirlatma? get _h => _e.ajanda().bul(widget.id);

  @override
  void initState() {
    super.initState();
    final h = _h;
    if (h != null) {
      _e.soyle(
        'Hatırlatma ekranı. ${hatirlatmaAciklamasi(h, DateTime.now())}.',
      );
    }
  }

  Future<void> _sil(Hatirlatma h) async {
    final silindi = await _e.sil(h);
    if (silindi && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _e.degisti,
      builder: (context, _) {
        final h = _h;
        if (h == null) {
          return const EkranIskeleti(baslik: 'Hatırlatma', govde: SizedBox());
        }
        return EkranIskeleti(
          baslik: 'Hatırlatma ${h.saatYazisi}',
          geriIpucu: 'Hatırlatmalarım ekranına döner',
          yardim: YardimDugmesi(
            ekran: YardimEkrani.hatirlatmaAyrinti,
            soyle: _e.soyle,
          ),
          altIslem: BuyukDugme(
            yazi: h.not == null ? 'Not ekle' : 'Notu değiştir',
            ipucu:
                'Hatırlatmayla birlikte okunacak notu ekler ya da değiştirir',
            simge: Icons.edit_note,
            onPressed: () => _e.notDuzenle(h),
          ),
          govde: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Semantics(
                label: hatirlatmaAciklamasi(h, DateTime.now()),
                child: ExcludeSemantics(
                  child: Text(
                    hatirlatmaAciklamasi(h, DateTime.now()),
                    style: TextStyle(
                      fontSize: YaziBoyutu.cokBuyuk,
                      fontWeight: FontWeight.bold,
                      color: Renkler.yazi,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              BuyukDugme(
                yazi: 'Sil',
                anlam: 'Saat ${h.saatYazisi} hatırlatmasını sil',
                ipucu: 'Sorduktan sonra siler; kısa süre geri alınabilir',
                simge: Icons.delete,
                onPressed: () => _sil(h),
              ),
            ],
          ),
        );
      },
    );
  }
}
