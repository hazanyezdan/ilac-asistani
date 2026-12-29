/// Ana ekranın sol üst köşesindeki "Menü": sık kullanılmayan işler burada
/// durur ki ana ekranda yalnızca dört büyük tuş kalsın.
library;

import 'package:flutter/material.dart';

import 'dugmeler.dart';
import 'yardim.dart';

/// Menünün ana ekrandan istediği işler.
class MenuEylemleri {
  const MenuEylemleri({
    required this.soyle,
    required this.hatirlatmalarim,
    required this.bugunAldimMi,
    required this.fenerAcik,
    required this.ayarlar,
  });

  final Future<void> Function(String metin) soyle;
  final Future<void> Function() hatirlatmalarim;

  /// Bugünkü kayıtları okur. [ayrinti] `false` ise uzun listede önce özet;
  /// özet söylendiyse `true` döner (ikinci basış ayrıntıyı okur).
  final Future<bool> Function({required bool ayrinti}) bugunAldimMi;
  final bool Function() fenerAcik;
  final Future<void> Function() ayarlar;
}

/// Menüden çıkarken ana ekranın yapacağı iş.
enum MenuSecimi { fener }

class MenuSayfasi extends StatefulWidget {
  const MenuSayfasi({super.key, required this.eylemler});

  final MenuEylemleri eylemler;

  @override
  State<MenuSayfasi> createState() => _MenuSayfasiState();
}

class _MenuSayfasiState extends State<MenuSayfasi> {
  MenuEylemleri get _e => widget.eylemler;

  /// "Bugün ilacımı aldım mı?" özeti söylendi mi? (İkinci basış ayrıntı.)
  DateTime? _ozetSoylendi;

  @override
  void initState() {
    super.initState();
    _e.soyle('Menü.');
  }

  Future<void> _bugun() async {
    final once = _ozetSoylendi;
    final ayrinti =
        once != null &&
        DateTime.now().difference(once) < const Duration(minutes: 1);
    final ozet = await _e.bugunAldimMi(ayrinti: ayrinti);
    _ozetSoylendi = ozet ? DateTime.now() : null;
  }

  Future<void> _alt(Future<void> Function() ac) async {
    await ac();
    if (mounted) await _e.soyle('Menü.');
  }

  @override
  Widget build(BuildContext context) {
    const bosluk = SizedBox(height: 12);
    final fenerAcik = _e.fenerAcik();
    return EkranIskeleti(
      baslik: 'Menü',
      geriIpucu: 'Ana ekrana döner',
      yardim: YardimDugmesi(ekran: YardimEkrani.menu, soyle: _e.soyle),
      govde: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          BuyukDugme(
            yazi: 'Hatırlatmalarım',
            ipucu: 'Kurulu hatırlatmaları açar; önce kaç tane olduğunu söyler',
            simge: Icons.list_alt,
            onPressed: () => _alt(_e.hatirlatmalarim),
          ),
          bosluk,
          BuyukDugme(
            yazi: 'Bugün ilacımı aldım mı?',
            ipucu: 'Bugünkü aldım kayıtlarını okur',
            simge: Icons.today,
            onPressed: _bugun,
          ),
          bosluk,
          BuyukDugme(
            yazi: fenerAcik ? 'Feneri kapat' : 'Feneri aç',
            ipucu:
                'Telefonun ışığını açar ya da kapatır ve kameraya, ana ekrana '
                'döner',
            simge: fenerAcik ? Icons.flashlight_off : Icons.flashlight_on,
            onPressed: () => Navigator.pop(context, MenuSecimi.fener),
          ),
          bosluk,
          BuyukDugme(
            yazi: 'Ayarlar',
            ipucu:
                'Konuşma hızı, yazı boyutu, renkler ve hatırlatma ayarlarını '
                'açar',
            simge: Icons.settings,
            onPressed: () => _alt(_e.ayarlar),
          ),
        ],
      ),
    );
  }
}
