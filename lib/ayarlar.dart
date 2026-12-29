/// Kullanıcı ayarlarının telefonda saklanması (shared_preferences) ve
/// uygulamanın her yerinden okunan ayar modeli.
library;

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Konuşma hızı. Uygulamanın bütün konuşma hızı değerleri yalnızca
/// buradadır.
///
/// [carpan], telefonun ses motorunun kendi normal hızına göre çarpandır
/// (1,0 = ses motorunun varsayılan hızı). "Normal", doğal konuşma hızı
/// olarak motorun hızının biraz üstündedir; eski "normalden yavaş" ayar
/// kaldırıldı.
enum KonusmaHizi {
  yavas('Yavaş', 0.9),
  normal('Normal', 1.1),
  hizli('Hızlı', 1.4);

  const KonusmaHizi(this.ad, this.carpan);
  final String ad;
  final double carpan;

  /// flutter_tts'in setSpeechRate değeri. Android eklentisi bu değeri 2 ile
  /// çarparak ses motoruna verir (0,5 = motorun normal hızı).
  double get oran => carpan / 2;
}

/// Uygulamanın kendi yazı boyutu. [carpan], telefonun yazı boyutu ayarının
/// üzerine uygulanır.
enum YaziBoyutuSecimi {
  buyuk('Büyük', 1.0),
  cokBuyuk('Çok büyük', 1.3);

  const YaziBoyutuSecimi(this.ad, this.carpan);
  final String ad;
  final double carpan;
}

/// Renk teması.
enum RenkTemasi {
  siyahUzerineBeyaz('Siyah üzerine beyaz'),
  siyahUzerineSari('Siyah üzerine sarı');

  const RenkTemasi(this.ad);
  final String ad;
}

/// Seçilebilen erteleme süreleri (dakika).
const List<int> ertelemeSecenekleri = [5, 10, 15];

/// Varsayılan erteleme süresi (dakika).
const int varsayilanErtelemeDakikasi = 10;

T _sec<T extends Enum>(List<T> degerler, String? ad, T varsayilan) {
  for (final d in degerler) {
    if (d.name == ad) return d;
  }
  return varsayilan;
}

class AyarDeposu {
  static const _bipAnahtari = 'bip_acik';
  static const _ikiKezDokunmaAnahtari = 'iki_kez_dokunma_dinlesin';
  static const konusmaHiziAnahtari = 'konusma_hizi';
  static const yaziBoyutuAnahtari = 'yazi_boyutu';
  static const renkTemasiAnahtari = 'renk_temasi';
  static const ertelemeAnahtari = 'erteleme_dakikasi';
  static const titresimAnahtari = 'titresim_acik';
  static const dokunarakDinleAnahtari = 'dokunarak_dinle';
  static const rehberAnahtari = 'rehber_goruldu';
  static const tekrarHatirlatmaAnahtari = 'tekrar_hatirlat';

  Future<SharedPreferences> get _p => SharedPreferences.getInstance();

  /// Bip sesiyle yönlendirme açık mı? Varsayılan: açık.
  Future<bool> bipAcikMi() async => (await _p).getBool(_bipAnahtari) ?? true;

  Future<void> bipAyarla(bool acik) async =>
      (await _p).setBool(_bipAnahtari, acik);

  /// Ekranın her yerine iki kez dokununca dinlemeye başlansın mı?
  /// Varsayılan: kapalı. Mikrofon yalnızca "Sesli komut ver" düğmesiyle
  /// açılır; isteyen kullanıcı bu hareketi ayarlardan açabilir.
  Future<bool> ikiKezDokunmaAcikMi() async =>
      (await _p).getBool(_ikiKezDokunmaAnahtari) ?? false;

  Future<void> ikiKezDokunmaAyarla(bool acik) async =>
      (await _p).setBool(_ikiKezDokunmaAnahtari, acik);

  Future<KonusmaHizi> konusmaHizi() async => _sec(
    KonusmaHizi.values,
    (await _p).getString(konusmaHiziAnahtari),
    KonusmaHizi.normal,
  );

  Future<YaziBoyutuSecimi> yaziBoyutu() async => _sec(
    YaziBoyutuSecimi.values,
    (await _p).getString(yaziBoyutuAnahtari),
    YaziBoyutuSecimi.buyuk,
  );

  Future<RenkTemasi> renkTemasi() async => _sec(
    RenkTemasi.values,
    (await _p).getString(renkTemasiAnahtari),
    RenkTemasi.siyahUzerineBeyaz,
  );

  /// Erteleme süresi (dakika). Arka planda çalışan bildirim kodu da buradan
  /// okur. Geçersiz bir değer saklanmışsa varsayılan kullanılır.
  Future<int> ertelemeDakikasi() async {
    final d = (await _p).getInt(ertelemeAnahtari);
    return ertelemeSecenekleri.contains(d) ? d! : varsayilanErtelemeDakikasi;
  }

  Future<bool> titresimAcikMi() async =>
      (await _p).getBool(titresimAnahtari) ?? true;

  /// "Dokunarak dinle" açık mı? Varsayılan: açık.
  Future<bool> dokunarakDinleAcikMi() async =>
      (await _p).getBool(dokunarakDinleAnahtari) ?? true;

  /// "Aldım" denmezse 10 dakika sonra bir kez daha hatırlatılsın mı?
  /// Arka plandaki bildirim kodu da buradan okur. Varsayılan: açık.
  Future<bool> tekrarHatirlatmaAcikMi() async =>
      (await _p).getBool(tekrarHatirlatmaAnahtari) ?? true;

  Future<bool> rehberGorulduMu() async =>
      (await _p).getBool(rehberAnahtari) ?? false;

  Future<void> yaz(String anahtar, Object deger) async {
    final p = await _p;
    switch (deger) {
      case bool b:
        await p.setBool(anahtar, b);
      case int i:
        await p.setInt(anahtar, i);
      case Enum e:
        await p.setString(anahtar, e.name);
      case String s:
        await p.setString(anahtar, s);
    }
  }
}

/// Uygulamanın görünüşünü ve davranışını değiştiren ayarlar. Değişince
/// dinleyenler (tema, yazı boyutu, ekranlar) yeniden çizilir; her değişiklik
/// hemen telefona kaydedilir.
class AyarlarModeli extends ChangeNotifier {
  AyarlarModeli({AyarDeposu? depo}) : depo = depo ?? AyarDeposu();

  final AyarDeposu depo;

  KonusmaHizi konusmaHizi = KonusmaHizi.normal;
  YaziBoyutuSecimi yaziBoyutu = YaziBoyutuSecimi.buyuk;
  RenkTemasi renkTemasi = RenkTemasi.siyahUzerineBeyaz;
  int ertelemeDakikasi = varsayilanErtelemeDakikasi;
  bool titresimAcik = true;
  bool dokunarakDinle = true;
  bool rehberGoruldu = false;
  bool tekrarHatirlatma = true;

  bool _yuklendi = false;
  bool get yuklendi => _yuklendi;
  Future<void>? _yukleme;

  /// Ayarları telefondan okur (bir kez).
  Future<void> yukle() => _yukleme ??= () async {
    konusmaHizi = await depo.konusmaHizi();
    yaziBoyutu = await depo.yaziBoyutu();
    renkTemasi = await depo.renkTemasi();
    ertelemeDakikasi = await depo.ertelemeDakikasi();
    titresimAcik = await depo.titresimAcikMi();
    dokunarakDinle = await depo.dokunarakDinleAcikMi();
    rehberGoruldu = await depo.rehberGorulduMu();
    tekrarHatirlatma = await depo.tekrarHatirlatmaAcikMi();
    _yuklendi = true;
    notifyListeners();
  }();

  Future<void> _degistir(String anahtar, Object deger, VoidCallback ata) async {
    ata();
    notifyListeners();
    await depo.yaz(anahtar, deger);
  }

  Future<void> konusmaHiziSec(KonusmaHizi h) =>
      _degistir(AyarDeposu.konusmaHiziAnahtari, h, () => konusmaHizi = h);

  Future<void> yaziBoyutuSec(YaziBoyutuSecimi b) =>
      _degistir(AyarDeposu.yaziBoyutuAnahtari, b, () => yaziBoyutu = b);

  Future<void> renkTemasiSec(RenkTemasi t) =>
      _degistir(AyarDeposu.renkTemasiAnahtari, t, () => renkTemasi = t);

  Future<void> ertelemeSec(int dakika) {
    if (!ertelemeSecenekleri.contains(dakika)) {
      throw ArgumentError.value(dakika, 'dakika');
    }
    return _degistir(
      AyarDeposu.ertelemeAnahtari,
      dakika,
      () => ertelemeDakikasi = dakika,
    );
  }

  Future<void> titresimAyarla(bool acik) =>
      _degistir(AyarDeposu.titresimAnahtari, acik, () => titresimAcik = acik);

  Future<void> dokunarakDinleAyarla(bool acik) => _degistir(
    AyarDeposu.dokunarakDinleAnahtari,
    acik,
    () => dokunarakDinle = acik,
  );

  Future<void> tekrarHatirlatmaAyarla(bool acik) => _degistir(
    AyarDeposu.tekrarHatirlatmaAnahtari,
    acik,
    () => tekrarHatirlatma = acik,
  );

  Future<void> rehberGorulduAyarla(bool goruldu) => _degistir(
    AyarDeposu.rehberAnahtari,
    goruldu,
    () => rehberGoruldu = goruldu,
  );
}

/// Ayar modelini ekranlara ulaştırır; ayar değişince bağlı ekranlar
/// yeniden çizilir.
class AyarKapsami extends InheritedNotifier<AyarlarModeli> {
  const AyarKapsami({
    super.key,
    required AyarlarModeli super.notifier,
    required super.child,
  });

  static final AyarlarModeli _yedek = AyarlarModeli();

  /// Kapsam yoksa (ör. bir ekran tek başına denenirken) varsayılan ayarlar.
  static AyarlarModeli of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AyarKapsami>()?.notifier ??
      _yedek;

  /// Yeniden çizime bağlanmadan okur (düğmeye basılınca okumak için).
  static AyarlarModeli oku(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AyarKapsami>()?.notifier ?? _yedek;
}

/// Telefonun yazı boyutunun üzerine uygulamanın kendi çarpanını uygular.
@immutable
class CarpanliYaziOlcegi extends TextScaler {
  const CarpanliYaziOlcegi(this.temel, this.carpan);

  final TextScaler temel;
  final double carpan;

  @override
  double scale(double fontSize) => temel.scale(fontSize) * carpan;

  @override
  // ignore: deprecated_member_use
  double get textScaleFactor => temel.textScaleFactor * carpan;

  @override
  bool operator ==(Object other) =>
      other is CarpanliYaziOlcegi &&
      other.temel == temel &&
      other.carpan == carpan;

  @override
  int get hashCode => Object.hash(temel, carpan);
}
