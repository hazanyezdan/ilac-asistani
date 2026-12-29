/// İlk kullanım rehberi: tuşları ve temel işlemleri beş kısa adımda
/// tanıtır. Her adım büyük yazıyla gösterilir ve okunur.
library;

import 'package:flutter/material.dart';

import 'dokunarak_dinle.dart';
import 'dugmeler.dart';
import 'tema.dart';
import 'yardim.dart';

/// Rehber bitince `true` ("Bitir"), atlanınca `false` döner. Geri tuşuyla
/// çıkılırsa `null` döner; bu da atlanmış sayılır.
class RehberSayfasi extends StatefulWidget {
  const RehberSayfasi({super.key, required this.soyle});

  /// Adımları okumak için (önceki konuşmayı keser).
  final Future<void> Function(String metin) soyle;

  @override
  State<RehberSayfasi> createState() => _RehberSayfasiState();
}

class _RehberSayfasiState extends State<RehberSayfasi> {
  int _sira = 0;

  bool get _sonAdim => _sira == rehberAdimlari.length - 1;

  String get _metin => rehberAdimMetni(
    _sira,
    dokunarakDinle: DokunarakDinleKapsami.oku(context)?.etkin ?? false,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.soyle(_metin);
    });
  }

  void _ileri() {
    if (_sonAdim) {
      Navigator.pop(context, true);
      return;
    }
    setState(() => _sira++);
    widget.soyle(_metin);
  }

  @override
  Widget build(BuildContext context) {
    final adim = rehberAdimlari[_sira];
    return Scaffold(
      appBar: AppBar(
        title: const Text('İlk kullanım rehberi'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Adım ${_sira + 1} / ${rehberAdimlari.length}',
              style: TextStyle(
                fontSize: YaziBoyutu.buyuk,
                fontWeight: FontWeight.bold,
                color: Renkler.ikincilYazi,
              ),
            ),
            const SizedBox(height: 8),
            BolumBasligi(adim.baslik),
            const SizedBox(height: 12),
            Semantics(
              liveRegion: true,
              child: Text(
                adim.metin,
                style: TextStyle(
                  fontSize: YaziBoyutu.cokBuyuk,
                  fontWeight: FontWeight.bold,
                  color: Renkler.yazi,
                ),
              ),
            ),
            const SizedBox(height: 24),
            BuyukDugme(
              yazi: _sonAdim ? 'Bitir' : 'İleri',
              ipucu: _sonAdim
                  ? 'Rehberi bitirir ve ana ekrana döner'
                  : 'Sonraki adıma geçer',
              simge: _sonAdim ? Icons.check_circle : Icons.arrow_forward,
              onPressed: _ileri,
            ),
            const SizedBox(height: 12),
            BuyukDugme(
              yazi: 'Tekrar söyle',
              ipucu: 'Bu adımı yeniden okur',
              simge: Icons.volume_up,
              onPressed: () => widget.soyle(_metin),
            ),
            const SizedBox(height: 12),
            BuyukDugme(
              yazi: 'Atla',
              ipucu: 'Rehberi kapatır. Ayarlar ekranından tekrar açılabilir',
              simge: Icons.skip_next,
              onPressed: () => Navigator.pop(context, false),
            ),
          ],
        ),
      ),
    );
  }
}
