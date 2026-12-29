/// Uygulamanın bütün renkleri ve yazı boyutları burada toplanır.
///
/// Kurallar (görme engelli ve az gören kullanıcılar için):
/// - Yazı ile arka planı arasındaki kontrast en az 7:1 (WCAG AAA).
/// - Düğme ve çerçevelerin arka plana kontrastı en az 3:1.
/// - Bilgi hiçbir zaman yalnızca renkle verilmez; her uyarıda simge ve yazı
///   da vardır.
/// - Yazılar en az 22 punto, düğmeler en az 72 piksel yüksekliğindedir.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Sade, koyu zeminli renk paleti.
abstract final class Renkler {
  /// Ekranın zemini (koyu antrasit).
  static const arkaPlan = Color(0xFF0F1419);

  /// Kartlar, uyarı kutuları ve ikincil düğmelerin zemini.
  static const yuzey = Color(0xFF1B232C);

  /// Ana yazı rengi.
  static const yazi = Color(0xFFFFFFFF);

  /// Açıklama gibi ikincil yazılar.
  static const ikincilYazi = Color(0xFFD5DEE7);

  /// Ana düğmelerin zemini ve çerçeveler (açık mavi).
  static const vurgu = Color(0xFF8CD2FF);

  /// Ana düğmelerin üzerindeki yazı ve simgeler.
  static const vurguUstuYazi = Color(0xFF06121C);

  /// Uyarı çerçevesi, uyarı simgesi ve başlıklar (amber).
  static const uyari = Color(0xFFFFCF5C);

  /// Kullanılamayan düğmenin çerçevesi.
  static const pasifCerceve = Color(0xFF8A98A6);

  /// Kamera kapalıyken kamera alanının zemini.
  static const kameraArka = Color(0xFF000000);
}

/// Yazı boyutları (punto). En küçüğü 22'dir.
abstract final class YaziBoyutu {
  static const normal = 22.0;
  static const buyuk = 26.0;
  static const baslik = 28.0;
  static const cokBuyuk = 30.0;
}

/// Düğmelerin en küçük yüksekliği (piksel).
const double enKucukDugmeYuksekligi = 72;

/// İki rengin WCAG kontrast oranı (1 ile 21 arası).
double kontrastOrani(Color a, Color b) {
  double parlaklik(Color c) {
    double kanal(double v) => v <= 0.03928
        ? v / 12.92
        : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
    return 0.2126 * kanal(c.r) + 0.7152 * kanal(c.g) + 0.0722 * kanal(c.b);
  }

  final la = parlaklik(a);
  final lb = parlaklik(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// Uygulamada yan yana kullanılan renk çiftleri ve gereken en düşük oran.
/// Testler bu listeyi denetler; README'deki tablo da buradan üretilmiştir.
const List<({String ad, Color on, Color zemin, double enAz})> renkCiftleri = [
  (ad: 'Yazı / zemin', on: Renkler.yazi, zemin: Renkler.arkaPlan, enAz: 7),
  (
    ad: 'İkincil yazı / zemin',
    on: Renkler.ikincilYazi,
    zemin: Renkler.arkaPlan,
    enAz: 7,
  ),
  (ad: 'Yazı / kart', on: Renkler.yazi, zemin: Renkler.yuzey, enAz: 7),
  (
    ad: 'İkincil yazı / kart',
    on: Renkler.ikincilYazi,
    zemin: Renkler.yuzey,
    enAz: 7,
  ),
  (
    ad: 'Ana düğme yazısı / ana düğme',
    on: Renkler.vurguUstuYazi,
    zemin: Renkler.vurgu,
    enAz: 7,
  ),
  (
    ad: 'Uyarı yazısı / zemin',
    on: Renkler.uyari,
    zemin: Renkler.arkaPlan,
    enAz: 7,
  ),
  (ad: 'Uyarı yazısı / kart', on: Renkler.uyari, zemin: Renkler.yuzey, enAz: 7),
  (
    ad: 'Yazı / kamera alanı',
    on: Renkler.yazi,
    zemin: Renkler.kameraArka,
    enAz: 7,
  ),
  (
    ad: 'Ana düğme / zemin',
    on: Renkler.vurgu,
    zemin: Renkler.arkaPlan,
    enAz: 3,
  ),
  (ad: 'Çerçeve / kart', on: Renkler.vurgu, zemin: Renkler.yuzey, enAz: 3),
  (
    ad: 'Pasif düğme çerçevesi / zemin',
    on: Renkler.pasifCerceve,
    zemin: Renkler.arkaPlan,
    enAz: 3,
  ),
];

/// Uygulamanın teması.
ThemeData uygulamaTemasi() {
  const yazi = TextStyle(fontSize: YaziBoyutu.normal, color: Renkler.yazi);
  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: Renkler.arkaPlan,
    colorScheme: const ColorScheme.dark(
      primary: Renkler.vurgu,
      onPrimary: Renkler.vurguUstuYazi,
      secondary: Renkler.uyari,
      onSecondary: Renkler.vurguUstuYazi,
      surface: Renkler.arkaPlan,
      onSurface: Renkler.yazi,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Renkler.arkaPlan,
      foregroundColor: Renkler.yazi,
      titleTextStyle: TextStyle(
        fontSize: YaziBoyutu.baslik,
        fontWeight: FontWeight.bold,
        color: Renkler.yazi,
      ),
    ),
    textTheme: const TextTheme(
      bodyLarge: yazi,
      bodyMedium: yazi,
      titleMedium: yazi,
      labelLarge: yazi,
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: Renkler.yuzey,
      contentTextStyle: yazi,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (d) => d.contains(WidgetState.selected)
            ? Renkler.vurguUstuYazi
            : Renkler.ikincilYazi,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (d) => d.contains(WidgetState.selected) ? Renkler.vurgu : Renkler.yuzey,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Renkler.pasifCerceve),
    ),
  );
}
