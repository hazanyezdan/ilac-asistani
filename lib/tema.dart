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

/// Bir renk teması.
@immutable
class RenkPaleti {
  const RenkPaleti({
    required this.ad,
    required this.arkaPlan,
    required this.yuzey,
    required this.yazi,
    required this.ikincilYazi,
    required this.vurgu,
    required this.vurguUstuYazi,
    required this.uyari,
    required this.pasifCerceve,
    required this.kameraArka,
  });

  final String ad;

  /// Ekranın zemini.
  final Color arkaPlan;

  /// Kartlar, uyarı kutuları ve ikincil düğmelerin zemini.
  final Color yuzey;

  /// Ana yazı rengi.
  final Color yazi;

  /// Açıklama gibi ikincil yazılar.
  final Color ikincilYazi;

  /// Ana düğmelerin zemini ve çerçeveler.
  final Color vurgu;

  /// Ana düğmelerin üzerindeki yazı ve simgeler.
  final Color vurguUstuYazi;

  /// Uyarı çerçevesi, uyarı simgesi ve başlıklar.
  final Color uyari;

  /// Kullanılamayan düğmenin çerçevesi.
  final Color pasifCerceve;

  /// Kamera kapalıyken kamera alanının zemini.
  final Color kameraArka;
}

/// "Siyah üzerine beyaz": beyaz yazı, açık mavi düğmeler, amber başlıklar.
const siyahUzerineBeyazPalet = RenkPaleti(
  ad: 'Siyah üzerine beyaz',
  arkaPlan: Color(0xFF000000),
  yuzey: Color(0xFF1B232C),
  yazi: Color(0xFFFFFFFF),
  ikincilYazi: Color(0xFFD5DEE7),
  vurgu: Color(0xFF8CD2FF),
  vurguUstuYazi: Color(0xFF06121C),
  uyari: Color(0xFFFFCF5C),
  pasifCerceve: Color(0xFF8A98A6),
  kameraArka: Color(0xFF000000),
);

/// "Siyah üzerine sarı": sarı yazı, sarı düğmeler üzerinde siyah yazı,
/// beyaz başlıklar.
const siyahUzerineSariPalet = RenkPaleti(
  ad: 'Siyah üzerine sarı',
  arkaPlan: Color(0xFF000000),
  yuzey: Color(0xFF161616),
  yazi: Color(0xFFFFE14D),
  ikincilYazi: Color(0xFFFFF0A8),
  vurgu: Color(0xFFFFD60A),
  vurguUstuYazi: Color(0xFF000000),
  uyari: Color(0xFFFFFFFF),
  pasifCerceve: Color(0xFF9A9A9A),
  kameraArka: Color(0xFF000000),
);

/// Uygulamanın bütün paletleri.
const List<RenkPaleti> renkPaletleri = [
  siyahUzerineBeyazPalet,
  siyahUzerineSariPalet,
];

/// Şu an kullanılan paletin renkleri. Tema değişince uygulama
/// [Renkler.palet]'i değiştirip ekranın tamamını yeniden çizer.
abstract final class Renkler {
  static RenkPaleti palet = siyahUzerineBeyazPalet;

  static Color get arkaPlan => palet.arkaPlan;
  static Color get yuzey => palet.yuzey;
  static Color get yazi => palet.yazi;
  static Color get ikincilYazi => palet.ikincilYazi;
  static Color get vurgu => palet.vurgu;
  static Color get vurguUstuYazi => palet.vurguUstuYazi;
  static Color get uyari => palet.uyari;
  static Color get pasifCerceve => palet.pasifCerceve;
  static Color get kameraArka => palet.kameraArka;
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

/// Bir palette yan yana kullanılan renk çiftleri ve gereken en düşük oran.
/// Testler her paleti bu listeyle denetler.
List<({String ad, Color on, Color zemin, double enAz})> paletRenkCiftleri(
  RenkPaleti p,
) => [
  (ad: 'Yazı / zemin', on: p.yazi, zemin: p.arkaPlan, enAz: 7),
  (ad: 'İkincil yazı / zemin', on: p.ikincilYazi, zemin: p.arkaPlan, enAz: 7),
  (ad: 'Yazı / kart', on: p.yazi, zemin: p.yuzey, enAz: 7),
  (ad: 'İkincil yazı / kart', on: p.ikincilYazi, zemin: p.yuzey, enAz: 7),
  (
    ad: 'Ana düğme yazısı / ana düğme',
    on: p.vurguUstuYazi,
    zemin: p.vurgu,
    enAz: 7,
  ),
  (ad: 'Uyarı yazısı / zemin', on: p.uyari, zemin: p.arkaPlan, enAz: 7),
  (ad: 'Uyarı yazısı / kart', on: p.uyari, zemin: p.yuzey, enAz: 7),
  (ad: 'Yazı / kamera alanı', on: p.yazi, zemin: p.kameraArka, enAz: 7),
  (ad: 'Ana düğme / zemin', on: p.vurgu, zemin: p.arkaPlan, enAz: 3),
  (ad: 'Çerçeve / kart', on: p.vurgu, zemin: p.yuzey, enAz: 3),
  (
    ad: 'Pasif düğme çerçevesi / zemin',
    on: p.pasifCerceve,
    zemin: p.arkaPlan,
    enAz: 3,
  ),
];

/// Şu anki paletin renk çiftleri.
List<({String ad, Color on, Color zemin, double enAz})> get renkCiftleri =>
    paletRenkCiftleri(Renkler.palet);

/// Uygulamanın teması.
ThemeData uygulamaTemasi() {
  final yazi = TextStyle(fontSize: YaziBoyutu.normal, color: Renkler.yazi);
  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: Renkler.arkaPlan,
    colorScheme: ColorScheme.dark(
      primary: Renkler.vurgu,
      onPrimary: Renkler.vurguUstuYazi,
      secondary: Renkler.uyari,
      onSecondary: Renkler.vurguUstuYazi,
      surface: Renkler.arkaPlan,
      onSurface: Renkler.yazi,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Renkler.arkaPlan,
      foregroundColor: Renkler.yazi,
      titleTextStyle: TextStyle(
        // Android'in sistem yazı tipi (gövde yazılarıyla aynı).
        fontFamily: 'Roboto',
        fontSize: YaziBoyutu.baslik,
        fontWeight: FontWeight.bold,
        color: Renkler.yazi,
      ),
    ),
    textTheme: TextTheme(
      bodyLarge: yazi,
      bodyMedium: yazi,
      titleMedium: yazi,
      labelLarge: yazi,
    ),
    dialogTheme: DialogThemeData(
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
      trackOutlineColor: WidgetStatePropertyAll(Renkler.pasifCerceve),
    ),
  );
}
