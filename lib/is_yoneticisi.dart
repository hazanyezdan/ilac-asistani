/// Uygulamanın durumunu (tarıyor, konuşuyor, dinliyor, soru bekliyor,
/// ekran açık) ve sürmekte olan işi tek bir yerden yöneten sınıf.
///
/// Kural: aynı anda yalnızca bir iş çalışır.
/// - Kamera okuması, ipucu gibi **arka plan** işleri, başka bir iş sürerken
///   gelirse yok sayılır (kullanıcının sözü kesilmez).
/// - Tuşa basma ya da bildirime dokunma gibi **kullanıcı** işleri, süren iş
///   kesilebiliyorsa (konuşuyor, dinliyor, soru bekliyor) onu düzgünce iptal
///   eder: konuşma hemen susar, mikrofon kapanır, açık soru penceresi
///   kapanır; yeni iş, eskisi toparlanınca başlar.
/// - Bir ekran (saat seçme, Ayarlar, rehber) ya da telefonun izin/ayar
///   ekranı açıkken iş iptal edilmez; yeni kullanıcı işi sıraya girer ve
///   ekran kapanınca çalışır.
/// - Aynı tuşa art arda hızlıca basılırsa ikinci basış yok sayılır.
/// - Bir işte beklenmedik bir hata olursa yakalanır, [hataBildir] çağrılır ve
///   sıradaki işler çalışmaya devam eder.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';

/// Uygulamanın o anki durumu.
enum UygulamaDurumu {
  /// Açılış sürüyor.
  hazirlaniyor,

  /// Boşta; kamera kod arıyor.
  tariyor,

  /// Bir şey söylüyor.
  konusuyor,

  /// Sesli komut dinliyor.
  dinliyor,

  /// Bir soru sordu, cevabı (sesle ya da Evet/Hayır penceresiyle) bekliyor.
  soruBekliyor,

  /// Bir ekran ya da telefonun izin/ayar ekranı açık.
  ekranAcik,
}

enum IsTuru {
  /// Kamera okuması, ipucu, açılış cümlesi: meşgulken yok sayılır.
  arkaPlan,

  /// Tuşa basma, bildirime dokunma: süren işi keser ya da sıraya girer.
  kullanici,
}

/// Çalışan ya da sırada bekleyen bir iş.
class Is {
  Is._(this.ad, this.tur, this.kayit, {required this.silinebilir});

  final String ad;
  final IsTuru tur;

  /// Ne zaman istendi.
  final DateTime kayit;

  /// Daha yeni bir kullanıcı işi gelince (başlamadan) silinebilir mi?
  /// Bildirimler silinmez.
  final bool silinebilir;

  bool _iptal = false;

  /// İş iptal edildi mi? İptal edilen iş konuşmaz, soru sormaz; elindeki
  /// adımı bitirip sessizce sonlanır.
  bool get iptal => _iptal;

  bool _basladi = false;
  bool _bitti = false;

  UygulamaDurumu _durum = UygulamaDurumu.konusuyor;
  int _ekranSayisi = 0;

  /// Ekran açıkken iş kesilemez.
  bool get kesilebilir => _ekranSayisi == 0;

  UygulamaDurumu get durum =>
      _ekranSayisi > 0 ? UygulamaDurumu.ekranAcik : _durum;

  @override
  String toString() => 'Is($ad)';
}

class IsYoneticisi {
  IsYoneticisi({
    required this.kes,
    required this.hataBildir,
    DateTime Function()? saat,
  }) : _saat = saat ?? DateTime.now;

  /// Süren işi durdurur: konuşmayı keser, mikrofonu kapatır, açık soru
  /// penceresini kapatır.
  final Future<void> Function() kes;

  /// Bir işte yakalanan beklenmedik hata.
  final Future<void> Function(Object hata, StackTrace iz) hataBildir;

  final DateTime Function() _saat;

  /// Aynı tuşa bu süre içinde yeniden basılırsa yok sayılır.
  static const Duration ciftBasmaSuresi = Duration(milliseconds: 800);

  static final Object _bolgeAnahtari = Object();

  /// Uygulamanın durumu. Ekrandaki "Dinliyorum" göstergesi gibi yerler ve
  /// testler buradan okur.
  final ValueNotifier<UygulamaDurumu> durum = ValueNotifier(
    UygulamaDurumu.hazirlaniyor,
  );

  bool _hazir = false;

  /// Sırada bekleyen ve çalışan işler (istenme sırasıyla).
  final List<Is> _isler = [];
  Future<void> _kuyruk = Future<void>.value();

  /// Bir iş sürüyor ya da sırada bekliyor mu?
  bool get mesgul => _isler.isNotEmpty;

  /// Şu an çalışan iş.
  Is? get aktif {
    for (final i in _isler) {
      if (i._basladi && !i._bitti) return i;
    }
    return null;
  }

  /// Bu kodu çalıştıran iş (iş dışındaki kodda `null`).
  Is? get buIs => Zone.current[_bolgeAnahtari] as Is?;

  /// Bu kodu çalıştıran iş iptal edildi mi?
  bool get iptalEdildi => buIs?.iptal ?? false;

  /// Açılış bitti; boştayken durum "tarıyor" olur.
  void hazirlandi() {
    _hazir = true;
    _guncelle();
  }

  /// Çalışan işin durumunu bildirir (konuşuyor, dinliyor, soru bekliyor).
  void durumBildir(UygulamaDurumu yeni) {
    final i = buIs ?? aktif;
    if (i == null) return;
    i._durum = yeni;
    _guncelle();
  }

  /// [islem] süresince iş kesilemez ve durum "ekran açık"tır: uygulamanın
  /// kendi ekranları ve telefonun izin/ayar ekranları için.
  Future<T> ekranda<T>(Future<T> Function() islem) async {
    final i = buIs;
    if (i != null) {
      i._ekranSayisi++;
      _guncelle();
    }
    try {
      return await islem();
    } finally {
      if (i != null) {
        i._ekranSayisi--;
        _guncelle();
      }
    }
  }

  /// Bu kodu çalıştıran işi iptal eder (ör. konuşma tanıma "internet yok"
  /// dediyse akışın geri kalanı sessizce biter).
  void buIsiBitir() {
    buIs?._iptal = true;
  }

  /// Bir işi çalıştırır. İş bittiğinde (ya da yok sayıldığında) tamamlanır.
  Future<void> calistir(
    String ad,
    Future<void> Function() islem, {
    IsTuru tur = IsTuru.kullanici,
    bool silinebilir = true,
  }) async {
    // Bir işin içinden çağrıldıysa (ör. açılışta bildirim okunurken) hemen
    // çalışır; yoksa iş kendini bekler ve kilitlenirdi.
    final icindeki = buIs;
    if (icindeki != null && !icindeki._bitti) {
      await islem();
      return;
    }

    final simdi = _saat();
    if (tur == IsTuru.arkaPlan) {
      if (_isler.isNotEmpty) return;
    } else {
      // Aynı tuşa hızlıca yeniden basıldı: yok say.
      final ayni = _isler.any(
        (i) =>
            i.ad == ad &&
            !i._iptal &&
            simdi.difference(i.kayit) < ciftBasmaSuresi,
      );
      if (ayni) return;
    }

    final yeni = Is._(ad, tur, simdi, silinebilir: silinebilir);
    if (tur == IsTuru.kullanici) {
      // Başlamamış eski kullanıcı işleri yenisine yer açar.
      for (final i in _isler) {
        if (!i._basladi && i.silinebilir) i._iptal = true;
      }
    }
    // Sıraya yazılış eşzamanlıdır: hemen ardından gelen bir kamera okuması
    // uygulamayı meşgul görür.
    _isler.add(yeni);
    final onceki = _kuyruk;
    final bitti = Completer<void>();
    _kuyruk = bitti.future;

    if (tur == IsTuru.kullanici) {
      final a = aktif;
      if (a != null && a.kesilebilir && !a._iptal) {
        a._iptal = true;
        // Konuşma hemen susar (önceki iş toparlanmayı beklemeden).
        await _guvenle(kes);
      }
    }

    try {
      await onceki;
      if (yeni._iptal) return;
      yeni._basladi = true;
      _guncelle();
      await runZoned(() async {
        try {
          await islem();
        } catch (hata, iz) {
          debugPrint('[iş] "$ad" hata verdi: $hata');
          await _guvenle(() => hataBildir(hata, iz));
        }
      }, zoneValues: {_bolgeAnahtari: yeni});
    } finally {
      yeni._bitti = true;
      _isler.remove(yeni);
      _guncelle();
      bitti.complete();
    }
  }

  /// Uygulama arka plana geçti: kesilebilen iş iptal edilir (mikrofon ve
  /// konuşma kapanır), sırada bekleyen silinebilir işler silinir. Uygulama
  /// geri açılınca kendiliğinden konuşmaz.
  Future<void> arkaPlanaGecti() async {
    final a = aktif;
    if (a != null && !a.kesilebilir) return;
    for (final i in _isler) {
      if (!i._basladi && i.silinebilir) i._iptal = true;
    }
    if (a == null || a._iptal) return;
    a._iptal = true;
    await _guvenle(kes);
  }

  Future<void> _guvenle(Future<void> Function() f) async {
    try {
      await f();
    } catch (e) {
      debugPrint('[iş] durdurulurken hata: $e');
    }
  }

  void _guncelle() {
    final a = aktif;
    durum.value = !_hazir && a == null
        ? UygulamaDurumu.hazirlaniyor
        : a == null
        ? UygulamaDurumu.tariyor
        : a.durum;
  }
}
