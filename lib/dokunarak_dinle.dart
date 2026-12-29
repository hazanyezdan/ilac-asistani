/// "Dokunarak dinle" modu: TalkBack kapalıyken bir tuşa bir kez dokununca
/// tuş çalışmaz, adını ve ne yaptığını söyler; aynı tuşa yeniden
/// dokununca (iki kez dokununca) çalışır.
///
/// TalkBack açıkken mod kendiliğinden devre dışı kalır: aynı işi TalkBack
/// yapar ve iki kez dokunma hareketi TalkBack'indir. Ayarlar'dan
/// kapatılınca tuşlar tek dokunuşla çalışır.
library;

import 'package:flutter/widgets.dart';

enum DokunmaKarari {
  /// Tuşun adı ve ne yaptığı söylenir; tuş çalışmaz.
  tanit,

  /// Tuş çalışır.
  calistir,
}

/// Hangi tuşun seçili olduğunu tutan, ekrandan bağımsız mantık.
class DokunmaSecici {
  /// İlk dokunuştan sonra bu süre içinde aynı tuşa dokunulursa tuş çalışır.
  /// Tanıtım cümlesini dinleyip sonra dokunmaya yetecek kadar uzundur.
  static const Duration secimSuresi = Duration(seconds: 12);

  Object? _secili;
  DateTime? _secimZamani;

  Object? get secili => _secili;

  DokunmaKarari karar(Object tus, DateTime simdi) {
    final zaman = _secimZamani;
    if (identical(tus, _secili) &&
        zaman != null &&
        simdi.difference(zaman) <= secimSuresi) {
      temizle();
      return DokunmaKarari.calistir;
    }
    _secili = tus;
    _secimZamani = simdi;
    return DokunmaKarari.tanit;
  }

  void temizle() {
    _secili = null;
    _secimZamani = null;
  }
}

/// Tuşa dokununca söylenecek cümle:
/// "Hatırlatma kur. Son okutulan ilaç için hatırlatma kurar. Çalıştırmak
/// için iki kez dokunun."
String tanitimCumlesi(String ad, String aciklama) {
  String noktali(String m) {
    final t = m.trim();
    if (t.isEmpty) return '';
    return RegExp(r'[.!?…]$').hasMatch(t) ? t : '$t.';
  }

  return [
    noktali(ad),
    noktali(aciklama),
    'Çalıştırmak için iki kez dokunun.',
  ].where((p) => p.isNotEmpty).join(' ');
}

class DokunarakDinle {
  DokunarakDinle({
    required this.ayarAcik,
    required this.ekranOkuyucuAcik,
    DateTime Function()? saat,
  }) : _saat = saat ?? DateTime.now;

  /// Ayarlar'daki "Dokunarak dinle" açık mı?
  final bool Function() ayarAcik;

  /// TalkBack (ekran okuyucu) açık mı? Her dokunuşta yeniden sorulur;
  /// böylece TalkBack açılıp kapanınca uygulama hemen fark eder.
  final bool Function() ekranOkuyucuAcik;
  final DateTime Function() _saat;

  /// Tanıtım cümlesini söyler (önceki konuşmayı keserek). Ana ekran
  /// açılınca bağlanır.
  Future<void> Function(String metin)? soyleyici;

  /// Seçili tuş çalıştırılmadan önce süren konuşmayı keser.
  Future<void> Function()? susturucu;

  final DokunmaSecici secici = DokunmaSecici();

  /// Mod şu an çalışıyor mu?
  bool get etkin => ayarAcik() && !ekranOkuyucuAcik();

  /// Bir tuşa dokunuldu. [tus] tuşu ayırt eder (aynı nesne = aynı tuş).
  void dokunuldu({
    required Object tus,
    required String ad,
    required String aciklama,
    required VoidCallback eylem,
  }) {
    if (!etkin) {
      secici.temizle();
      eylem();
      return;
    }
    if (secici.karar(tus, _saat()) == DokunmaKarari.calistir) {
      final sustur = susturucu;
      if (sustur == null) {
        eylem();
      } else {
        sustur().whenComplete(eylem);
      }
      return;
    }
    soyleyici?.call(tanitimCumlesi(ad, aciklama));
  }
}

/// Denetleyiciyi bütün ekranlara (açılan pencereler dahil) ulaştırır.
class DokunarakDinleKapsami extends InheritedWidget {
  const DokunarakDinleKapsami({
    super.key,
    required this.denetleyici,
    required super.child,
  });

  final DokunarakDinle denetleyici;

  static DokunarakDinle? oku(BuildContext context) => context
      .getInheritedWidgetOfExactType<DokunarakDinleKapsami>()
      ?.denetleyici;

  @override
  bool updateShouldNotify(DokunarakDinleKapsami eski) =>
      eski.denetleyici != denetleyici;
}

/// Bir tuşun eylemini "Dokunarak dinle" kuralıyla sarar. Kapsam yoksa ya da
/// eylem `null` ise (tuş kullanılamıyorsa) olduğu gibi döner. [context]
/// tuşun kendi bağlamıdır; tuşu ayırt etmek için kullanılır.
VoidCallback? dokunmaSar(
  BuildContext context, {
  required String ad,
  required String aciklama,
  required VoidCallback? eylem,
}) {
  if (eylem == null) return null;
  final d = DokunarakDinleKapsami.oku(context);
  if (d == null) return eylem;
  return () =>
      d.dokunuldu(tus: context, ad: ad, aciklama: aciklama, eylem: eylem);
}
