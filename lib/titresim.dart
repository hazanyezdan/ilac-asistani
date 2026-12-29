/// Uygulamanın bütün titreşim desenleri tek yerde.
///
/// Desenler Android'in titreşim deseni biçimindedir: sırayla
/// [bekle, titre, bekle, titre, ...] milisaniye.
library;

import 'package:flutter/foundation.dart';
import 'package:vibration/vibration.dart';

import 'karekod.dart';

enum TitresimDeseni {
  /// Kod okundu: tek kısa titreşim (eskiden de böyleydi).
  kodOkundu,

  /// Başarılı işlem (hatırlatma kaydedildi, aldım kaydedildi, doğru ilaç):
  /// iki kısa titreşim.
  basari,

  /// Uyarı (tarihi geçmiş, yanlış kutu, son kullanma yaklaşıyor,
  /// anlaşılamadı): tek uzun titreşim.
  uyari,

  /// Mikrofon açıldı: çok kısa titreşim.
  dinlemeBasladi,
}

/// Desenlerin süreleri (ms).
const Map<TitresimDeseni, List<int>> titresimDesenleri = {
  TitresimDeseni.kodOkundu: [0, 300],
  TitresimDeseni.basari: [0, 120, 150, 120],
  TitresimDeseni.uyari: [0, 900],
  TitresimDeseni.dinlemeBasladi: [0, 100],
};

/// Kod okunduktan sonra gelen sonuç deseni, okuma titreşiminin ardına
/// eklenir: önce kısa "okundu", kısa bir aradan sonra sonuç.
List<int> okumaSonrasiDesen(TitresimDeseni? sonuc) {
  final okundu = titresimDesenleri[TitresimDeseni.kodOkundu]!;
  if (sonuc == null) return okundu;
  final ek = [...titresimDesenleri[sonuc]!];
  ek[0] = 400; // okundu titreşiminden sonraki ara
  return [...okundu, ...ek];
}

/// Okunan kutunun sonucuna göre desen: yanlış kutu ya da son kullanma
/// tarihi geçmiş/yaklaşmışsa uyarı; hatırlatılan ilaçsa başarı; ikisi de
/// değilse yalnızca "okundu".
TitresimDeseni? okumaSonucuDeseni({
  DateTime? sonKullanma,
  bool? dogruIlac,
  DateTime? bugun,
}) {
  if (dogruIlac == false) return TitresimDeseni.uyari;
  if (sonKullanma != null &&
      sktKalanGun(sonKullanma, bugun: bugun) <= sktUyariEsigi) {
    return TitresimDeseni.uyari;
  }
  if (dogruIlac == true) return TitresimDeseni.basari;
  return null;
}

class Titresim {
  Titresim({
    required this.acikMi,
    Future<void> Function(List<int> desen)? motor,
  }) : _motor = motor ?? _gercekMotor;

  /// Titreşim ayarı açık mı? Kapalıysa hiç titreşmez.
  final bool Function() acikMi;
  final Future<void> Function(List<int> desen) _motor;

  static Future<void> _gercekMotor(List<int> desen) =>
      Vibration.vibrate(pattern: desen);

  Future<void> titret(TitresimDeseni d) => desenle(titresimDesenleri[d]!);

  /// Kod okundu; ardından varsa sonucun (başarı ya da uyarı) deseni.
  Future<void> okundu({TitresimDeseni? sonuc}) =>
      desenle(okumaSonrasiDesen(sonuc));

  Future<void> desenle(List<int> desen) async {
    if (!acikMi()) return;
    try {
      await _motor(desen);
    } catch (e) {
      debugPrint('Titreşim çalışmadı: $e');
    }
  }
}
