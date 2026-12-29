/// Uygulamanın büyük, yüksek kontrastlı ve TalkBack dostu düğmeleri.
library;

import 'package:flutter/material.dart';

import 'dokunarak_dinle.dart';
import 'tema.dart';
import 'yardim.dart';

/// Simge ve yazı yan yana. Yazı sığmazsa alt satıra kayar, taşmaz.
class SimgeliYazi extends StatelessWidget {
  const SimgeliYazi({
    super.key,
    required this.simge,
    required this.yazi,
    this.renk,
    this.boyut = YaziBoyutu.buyuk,
    this.hizala = true,
  });

  final IconData simge;
  final String yazi;

  /// Verilmezse temanın yazı rengi.
  final Color? renk;
  final double boyut;

  /// true ise ortalanır.
  final bool hizala;

  @override
  Widget build(BuildContext context) {
    final renk = this.renk ?? Renkler.yazi;
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: hizala
          ? MainAxisAlignment.center
          : MainAxisAlignment.start,
      children: [
        Icon(simge, size: boyut + 8, color: renk),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            yazi,
            textAlign: hizala ? TextAlign.center : TextAlign.start,
            style: TextStyle(
              fontSize: boyut,
              fontWeight: FontWeight.bold,
              color: renk,
            ),
          ),
        ),
      ],
    );
  }
}

/// TalkBack ile rahat bulunabilen, büyük ve yüksek kontrastlı düğme.
/// Kullanılamadığında rengi değişir ve yazısına "(kullanılamıyor)" eklenir;
/// bilgi yalnızca renkle verilmez.
class BuyukDugme extends StatelessWidget {
  const BuyukDugme({
    super.key,
    required this.yazi,
    required this.ipucu,
    required this.simge,
    required this.onPressed,
    this.kompakt = false,
    this.anlam,
  });

  final String yazi;
  final String ipucu;
  final IconData simge;
  final VoidCallback? onPressed;

  /// Yan yana dizilen düğmeler için: simge üstte, yazı altta.
  final bool kompakt;

  /// TalkBack'in okuyacağı ad, ekrandaki yazıdan farklıysa
  /// (ör. ekranda "Saat +", TalkBack'te "Saati bir artır").
  final String? anlam;

  @override
  Widget build(BuildContext context) {
    final etkin = onPressed != null;
    final yaziRengi = etkin ? Renkler.vurguUstuYazi : Renkler.ikincilYazi;
    final gorunenYazi = etkin ? yazi : '$yazi (kullanılamıyor)';
    final Widget icerik = kompakt
        ? Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(simge, size: 36, color: yaziRengi),
              const SizedBox(height: 4),
              Text(
                gorunenYazi,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: YaziBoyutu.normal,
                  fontWeight: FontWeight.bold,
                  color: yaziRengi,
                ),
              ),
            ],
          )
        : SimgeliYazi(simge: simge, yazi: gorunenYazi, renk: yaziRengi);
    final anlam = this.anlam;
    // "Dokunarak dinle" açıksa ilk dokunuş tuşun adını söyler.
    final eylem = dokunmaSar(
      context,
      ad: anlam ?? yazi,
      aciklama: ipucu,
      eylem: onPressed,
    );
    return Semantics(
      label: anlam == null ? null : (etkin ? anlam : '$anlam (kullanılamıyor)'),
      excludeSemantics: anlam != null,
      button: true,
      enabled: etkin,
      onTap: anlam == null ? null : eylem,
      hint: ipucu,
      child: ElevatedButton(
        onPressed: eylem,
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(enKucukDugmeYuksekligi),
          padding: kompakt
              ? const EdgeInsets.symmetric(horizontal: 4, vertical: 8)
              : const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          backgroundColor: Renkler.vurgu,
          foregroundColor: Renkler.vurguUstuYazi,
          disabledBackgroundColor: Renkler.yuzey,
          disabledForegroundColor: Renkler.ikincilYazi,
          side: BorderSide(
            color: etkin ? Renkler.vurgu : Renkler.pasifCerceve,
            width: 3,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: icerik,
      ),
    );
  }
}

/// Açık/kapalı ayarı. Durum yalnızca anahtarın renginden değil,
/// "Açık" / "Kapalı" yazısından da anlaşılır.
class AyarAnahtari extends StatelessWidget {
  const AyarAnahtari({
    super.key,
    required this.baslik,
    required this.aciklama,
    required this.acik,
    required this.onChanged,
  });

  final String baslik;
  final String aciklama;
  final bool acik;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final degistir = dokunmaSar(
      context,
      ad: baslik,
      aciklama: '${acik ? 'Şu an açık' : 'Şu an kapalı'}. $aciklama',
      eylem: () => onChanged(!acik),
    )!;
    return Container(
      decoration: BoxDecoration(
        color: Renkler.yuzey,
        border: Border.all(color: Renkler.vurgu, width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: MergeSemantics(
        child: InkWell(
          onTap: degistir,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: enKucukDugmeYuksekligi,
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          baslik,
                          style: TextStyle(
                            fontSize: YaziBoyutu.buyuk,
                            fontWeight: FontWeight.bold,
                            color: Renkler.yazi,
                          ),
                        ),
                        const SizedBox(height: 4),
                        ExcludeSemantics(
                          child: Text(
                            acik ? 'Şu an: Açık' : 'Şu an: Kapalı',
                            style: TextStyle(
                              fontSize: YaziBoyutu.normal,
                              fontWeight: FontWeight.bold,
                              color: Renkler.uyari,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          aciklama,
                          style: TextStyle(
                            fontSize: YaziBoyutu.normal,
                            color: Renkler.ikincilYazi,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Switch(value: acik, onChanged: (_) => degistir()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Birkaç seçenekten biri (ör. konuşma hızı: Yavaş / Normal / Hızlı).
/// Seçili olan yalnızca renkle değil "Seçili" yazısı ve simgesiyle de
/// belirtilir; TalkBack "seçili" diye okur.
class SecenekDugmesi extends StatelessWidget {
  const SecenekDugmesi({
    super.key,
    required this.yazi,
    required this.ipucu,
    required this.secili,
    required this.onPressed,
  });

  final String yazi;
  final String ipucu;
  final bool secili;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final eylem = dokunmaSar(
      context,
      ad: secili ? '$yazi, seçili' : yazi,
      aciklama: ipucu,
      eylem: onPressed,
    );
    final yaziRengi = secili ? Renkler.vurguUstuYazi : Renkler.yazi;
    return Semantics(
      button: true,
      selected: secili,
      inMutuallyExclusiveGroup: true,
      label: secili ? '$yazi, seçili' : yazi,
      hint: ipucu,
      excludeSemantics: true,
      onTap: eylem,
      child: ElevatedButton(
        onPressed: eylem,
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(enKucukDugmeYuksekligi),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          backgroundColor: secili ? Renkler.vurgu : Renkler.yuzey,
          foregroundColor: yaziRengi,
          side: BorderSide(color: Renkler.vurgu, width: 3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: SimgeliYazi(
          simge: secili ? Icons.radio_button_checked : Icons.radio_button_off,
          yazi: secili ? '$yazi (seçili)' : yazi,
          renk: yaziRengi,
        ),
      ),
    );
  }
}

/// Uygulama çubuğundaki geri tuşu; "Dokunarak dinle" kuralına uyar.
class GeriTusu extends StatelessWidget {
  const GeriTusu({super.key, this.ipucu = 'Önceki ekrana döner'});

  final String ipucu;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      iconSize: 32,
      tooltip: 'Geri',
      onPressed: dokunmaSar(
        context,
        ad: 'Geri',
        aciklama: ipucu,
        eylem: () => Navigator.maybePop(context),
      ),
    );
  }
}

/// Bölüm başlığı (TalkBack'te başlık olarak okunur).
class BolumBasligi extends StatelessWidget {
  const BolumBasligi(this.yazi, {super.key});

  final String yazi;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        yazi,
        style: TextStyle(
          fontSize: YaziBoyutu.baslik,
          fontWeight: FontWeight.bold,
          color: Renkler.uyari,
        ),
      ),
    );
  }
}

/// Bulunduğu ekranın tuşlarını ve yapılabilecekleri kısaca okuyan büyük
/// "Yardım" tuşu.
class YardimDugmesi extends StatelessWidget {
  const YardimDugmesi({
    super.key,
    required this.ekran,
    required this.soyle,
    this.yazi = 'Yardım',
  });

  final YardimEkrani ekran;
  final Future<void> Function(String metin) soyle;
  final String yazi;

  @override
  Widget build(BuildContext context) {
    return BuyukDugme(
      yazi: yazi,
      ipucu: 'Bu ekrandaki tuşları ve yapılabilecekleri anlatır',
      simge: Icons.help,
      onPressed: () => soyle(
        yardimMetni(
          ekran,
          dokunarakDinle: DokunarakDinleKapsami.oku(context)?.etkin ?? false,
        ),
      ),
    );
  }
}
