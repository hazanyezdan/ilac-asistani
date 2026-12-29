/// Hatırlatmaya kişisel not ekleme ekranı ("mavi kutudaki").
///
/// Not klavyeyle yazılır ya da "Notu sesle söyle" tuşuna basılıp söylenir.
/// Mikrofon yalnızca bu tuşa basılınca açılır. Uygulama nota hiçbir şey
/// eklemez ve notu yorumlamaz; hatırlatma okunurken olduğu gibi okunur.
library;

import 'package:flutter/material.dart';

import 'ajanda.dart';
import 'dugmeler.dart';
import 'tema.dart';
import 'yardim.dart';

/// Not ekranının sonucu: [kaydedildi] `false` ise (Vazgeç ya da geri)
/// hiçbir şey değişmez; `true` ise [not] yeni nottur (`null` = not silindi).
typedef NotSonucu = ({bool kaydedildi, String? not});

class NotSayfasi extends StatefulWidget {
  const NotSayfasi({
    super.key,
    required this.soyle,
    required this.dinle,
    this.ilacAdi,
    this.baslangic,
  });

  final Future<void> Function(String metin) soyle;

  /// Mikrofonu açıp söyleneni döner (duyulmazsa `null`).
  final Future<String?> Function() dinle;
  final String? ilacAdi;
  final String? baslangic;

  @override
  State<NotSayfasi> createState() => _NotSayfasiState();
}

class _NotSayfasiState extends State<NotSayfasi> {
  late final TextEditingController _yazi = TextEditingController(
    text: widget.baslangic ?? '',
  );
  bool _dinleniyor = false;

  @override
  void initState() {
    super.initState();
    final ad = widget.ilacAdi;
    final mevcut = widget.baslangic;
    widget.soyle(
      '${ad == null ? '' : '$ad için '}not ekranı. '
      '${mevcut == null ? '' : 'Şu anki notunuz: $mevcut. '}'
      'Notu yazabilir ya da Notu sesle söyle tuşuna basabilirsiniz.',
    );
  }

  @override
  void dispose() {
    _yazi.dispose();
    super.dispose();
  }

  Future<void> _sesle() async {
    if (_dinleniyor) return;
    setState(() => _dinleniyor = true);
    try {
      final duyulan = await widget.dinle();
      if (!mounted) return;
      final not = Hatirlatma.notuTemizle(duyulan);
      if (not == null) {
        await widget.soyle(
          'Bir şey duyamadım. Tekrar denemek için Notu sesle söyle tuşuna '
          'basın.',
        );
        return;
      }
      setState(() => _yazi.text = not);
      await widget.soyle('Notunuz: $not. Saklamak için Kaydet tuşuna basın.');
    } finally {
      if (mounted) setState(() => _dinleniyor = false);
    }
  }

  void _kaydet() {
    final not = Hatirlatma.notuTemizle(_yazi.text);
    Navigator.pop<NotSonucu>(context, (kaydedildi: true, not: not));
  }

  @override
  Widget build(BuildContext context) {
    const bosluk = SizedBox(height: 12);
    return Scaffold(
      appBar: AppBar(leading: const GeriTusu(), title: const Text('Not')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (widget.ilacAdi != null) ...[
              Text(
                widget.ilacAdi!,
                style: TextStyle(
                  fontSize: YaziBoyutu.buyuk,
                  fontWeight: FontWeight.bold,
                  color: Renkler.yazi,
                ),
              ),
              bosluk,
            ],
            TextField(
              controller: _yazi,
              maxLength: Hatirlatma.notSiniri,
              minLines: 2,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              style: TextStyle(fontSize: YaziBoyutu.buyuk, color: Renkler.yazi),
              decoration: InputDecoration(
                labelText: 'Notunuz',
                hintText: 'Örneğin: mavi kutudaki',
                labelStyle: TextStyle(
                  fontSize: YaziBoyutu.normal,
                  color: Renkler.uyari,
                ),
                hintStyle: TextStyle(
                  fontSize: YaziBoyutu.normal,
                  color: Renkler.ikincilYazi,
                ),
                counterStyle: TextStyle(
                  fontSize: YaziBoyutu.normal,
                  color: Renkler.ikincilYazi,
                ),
                filled: true,
                fillColor: Renkler.yuzey,
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Renkler.vurgu, width: 3),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Renkler.uyari, width: 3),
                ),
              ),
            ),
            bosluk,
            BuyukDugme(
              yazi: _dinleniyor ? 'Dinliyorum...' : 'Notu sesle söyle',
              ipucu: 'Mikrofonu açar; söylediğiniz not kutuya yazılır',
              simge: Icons.mic,
              onPressed: _dinleniyor ? null : _sesle,
            ),
            bosluk,
            BuyukDugme(
              yazi: 'Kaydet',
              ipucu: 'Notu saklar ve geri döner',
              simge: Icons.check_circle,
              onPressed: _kaydet,
            ),
            bosluk,
            if (widget.baslangic != null) ...[
              BuyukDugme(
                yazi: 'Notu sil',
                ipucu: 'Notu kaldırır ve geri döner',
                simge: Icons.delete,
                onPressed: () => Navigator.pop<NotSonucu>(context, (
                  kaydedildi: true,
                  not: null,
                )),
              ),
              bosluk,
            ],
            BuyukDugme(
              yazi: 'Vazgeç',
              ipucu: 'Notu değiştirmeden geri döner',
              simge: Icons.close,
              onPressed: () => Navigator.pop(context),
            ),
            bosluk,
            YardimDugmesi(ekran: YardimEkrani.not, soyle: widget.soyle),
          ],
        ),
      ),
    );
  }
}
