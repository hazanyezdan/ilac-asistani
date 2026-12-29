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
    // TalkBack tuşu tek parça okusun: adı, ipucu ve durumu tek düğümde.
    // (Önceden ad verilmeyen tuşlarda dış düğüm adsız kalıyor, ad içteki
    // ayrı bir düğümde okunuyordu.)
    final ad = anlam ?? yazi;
    return Semantics(
      label: etkin ? ad : '$ad (kullanılamıyor)',
      excludeSemantics: true,
      button: true,
      enabled: etkin,
      onTap: eylem,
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

/// Uygulama çubuğunun köşesindeki tuş: simge ve kısa yazı ("Geri",
/// "Yardım", "Menü"). Her ekranda aynı köşede durur: Geri (ya da ana
/// ekranda Menü) sol üstte, Yardım sağ üstte. "Dokunarak dinle" kuralına uyar.
class KoseTusu extends StatelessWidget {
  const KoseTusu({
    super.key,
    required this.yazi,
    required this.ipucu,
    required this.simge,
    required this.onPressed,
  });

  final String yazi;
  final String ipucu;
  final IconData simge;
  final VoidCallback onPressed;

  /// Köşe tuşlarının genişliği (yazı büyütülse de çubuğa sığar).
  static const double genislik = 120;

  @override
  Widget build(BuildContext context) {
    final eylem = dokunmaSar(
      context,
      ad: yazi,
      aciklama: ipucu,
      eylem: onPressed,
    );
    return Semantics(
      button: true,
      label: yazi,
      hint: ipucu,
      excludeSemantics: true,
      onTap: eylem,
      // Genişlik sabittir: yazı büyütülünce küçülerek sığar, başlığı itmez.
      child: SizedBox(
        width: genislik,
        height: kToolbarHeight,
        child: TextButton(
          onPressed: eylem,
          style: TextButton.styleFrom(
            foregroundColor: Renkler.yazi,
            minimumSize: const Size(genislik, kToolbarHeight),
            padding: const EdgeInsets.symmetric(horizontal: 4),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SimgeliYazi(
              simge: simge,
              yazi: yazi,
              boyut: YaziBoyutu.normal,
            ),
          ),
        ),
      ),
    );
  }
}

/// Uygulama çubuğunun sol üst köşesindeki geri tuşu.
class GeriTusu extends StatelessWidget {
  const GeriTusu({super.key, this.ipucu = 'Önceki ekrana döner'});

  final String ipucu;

  @override
  Widget build(BuildContext context) {
    return KoseTusu(
      yazi: 'Geri',
      ipucu: ipucu,
      simge: Icons.arrow_back,
      onPressed: () => Navigator.maybePop(context),
    );
  }
}

/// Değeri sırayla değişen ayar tuşu ("Konuşma hızı: Normal"). Her basışta
/// sonraki seçeneğe geçer; yeni değer hem yazıda görünür hem söylenir.
/// Seçenek başına ayrı tuş yerine tek tuş: ekran kalabalıklaşmaz.
class DegerDugmesi extends StatelessWidget {
  const DegerDugmesi({
    super.key,
    required this.ad,
    required this.deger,
    required this.ipucu,
    required this.simge,
    required this.onPressed,
  });

  final String ad;
  final String deger;
  final String ipucu;
  final IconData simge;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return BuyukDugme(
      yazi: '$ad: $deger',
      ipucu: ipucu,
      simge: simge,
      onPressed: onPressed,
    );
  }
}

/// Bütün ekranların ortak iskeleti. Tuşların yeri her ekranda aynıdır:
/// sol üst köşede Geri (ana ekranda Menü), sağ üst köşede Yardım,
/// ekranın ana işlemi en altta, kaydırılmayan sabit bir alanda. Ortadaki
/// içerik gerekirse kaydırılır. Büyük tuş sayısı en fazla dörttür.
class EkranIskeleti extends StatelessWidget {
  const EkranIskeleti({
    super.key,
    required this.baslik,
    required this.govde,
    this.solKose,
    this.yardim,
    this.altIslem,
    this.geriIpucu = 'Önceki ekrana döner',
  });

  final String baslik;
  final Widget govde;

  /// Verilmezse "Geri" tuşu.
  final Widget? solKose;

  /// Sağ üst köşedeki "Yardım" tuşu.
  final Widget? yardim;

  /// En alttaki sabit ana işlem tuşu.
  final Widget? altIslem;
  final String geriIpucu;

  @override
  Widget build(BuildContext context) {
    final alt = altIslem;
    return Scaffold(
      appBar: AppBar(
        leadingWidth: KoseTusu.genislik,
        leading: solKose ?? GeriTusu(ipucu: geriIpucu),
        automaticallyImplyLeading: false,
        actions: [?yardim],
        bottom: EkranBasligi(baslik),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: govde),
            if (alt != null)
              Container(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Renkler.vurgu, width: 3),
                  ),
                ),
                child: alt,
              ),
          ],
        ),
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

/// Bulunduğu ekranın tuşlarını ve yapılabilecekleri kısaca okuyan "Yardım"
/// tuşu. Her ekranda sağ üst köşededir.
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
    return KoseTusu(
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

/// Ekranın adı: Geri ve Yardım tuşlarının altında, tam genişlikte bir
/// satırda yazılır (iki köşe tuşunun arasına sığmayıp kesilmesin).
class EkranBasligi extends StatelessWidget implements PreferredSizeWidget {
  const EkranBasligi(this.baslik, {super.key});

  final String baslik;

  @override
  Size get preferredSize => const Size.fromHeight(44);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Semantics(
        header: true,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            baslik,
            maxLines: 1,
            style: Theme.of(context).appBarTheme.titleTextStyle,
          ),
        ),
      ),
    );
  }
}
