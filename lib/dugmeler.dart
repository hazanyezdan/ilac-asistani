/// Uygulamanın büyük, yüksek kontrastlı ve TalkBack dostu düğmeleri.
library;

import 'package:flutter/material.dart';

import 'tema.dart';

/// Simge ve yazı yan yana. Yazı sığmazsa alt satıra kayar, taşmaz.
class SimgeliYazi extends StatelessWidget {
  const SimgeliYazi({
    super.key,
    required this.simge,
    required this.yazi,
    this.renk = Renkler.yazi,
    this.boyut = YaziBoyutu.buyuk,
    this.hizala = true,
  });

  final IconData simge;
  final String yazi;
  final Color renk;
  final double boyut;

  /// true ise ortalanır.
  final bool hizala;

  @override
  Widget build(BuildContext context) {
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
    return Semantics(
      label: anlam == null ? null : (etkin ? anlam : '$anlam (kullanılamıyor)'),
      excludeSemantics: anlam != null,
      button: true,
      enabled: etkin,
      onTap: anlam == null ? null : onPressed,
      hint: ipucu,
      child: ElevatedButton(
        onPressed: onPressed,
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
    return Container(
      decoration: BoxDecoration(
        color: Renkler.yuzey,
        border: Border.all(color: Renkler.vurgu, width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: MergeSemantics(
        child: InkWell(
          onTap: () => onChanged(!acik),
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
                          style: const TextStyle(
                            fontSize: YaziBoyutu.buyuk,
                            fontWeight: FontWeight.bold,
                            color: Renkler.yazi,
                          ),
                        ),
                        const SizedBox(height: 4),
                        ExcludeSemantics(
                          child: Text(
                            acik ? 'Şu an: Açık' : 'Şu an: Kapalı',
                            style: const TextStyle(
                              fontSize: YaziBoyutu.normal,
                              fontWeight: FontWeight.bold,
                              color: Renkler.uyari,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          aciklama,
                          style: const TextStyle(
                            fontSize: YaziBoyutu.normal,
                            color: Renkler.ikincilYazi,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Switch(value: acik, onChanged: onChanged),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
