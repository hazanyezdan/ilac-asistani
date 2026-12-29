/// Uygulamanın genelinde yakalanmamış hata kalmasın diye tek yer.
///
/// - Flutter'ın çizim/olay hataları (`FlutterError.onError`),
/// - eşzamansız kodda yakalanmamış hatalar (`runZonedGuarded`,
///   `PlatformDispatcher.onError`)
/// kullanıcıya kırmızı hata ekranı yerine kısa bir cümleyle söylenir:
/// "Bir sorun oldu, tekrar deneyin." Uygulama çalışmaya devam eder.
/// Bir ekran parçası çizilemezse kırmızı ekran yerine sakin bir kutu
/// gösterilir.
library;

import 'dart:async';
import 'dart:ui';

import 'package:flutter/widgets.dart';

import 'tema.dart';

class HataYakalayici {
  HataYakalayici._();

  static const String mesaj = 'Bir sorun oldu, tekrar deneyin.';

  /// Aynı anda birden çok hata gelirse cümle bu süre içinde bir kez söylenir.
  static const Duration tekrarSuresi = Duration(seconds: 3);

  /// Cümleyi söyleyen fonksiyon; ana ekran açılınca bağlanır.
  static Future<void> Function(String metin)? soyleyici;

  static DateTime _sonBildirim = DateTime.fromMillisecondsSinceEpoch(0);

  /// Test ve kayıt için: kaç hata yakalandı.
  static int yakalananSayisi = 0;

  /// Bir hatayı kaydeder ve kullanıcıya kısa cümleyle söyler.
  static Future<void> bildir(
    Object hata,
    StackTrace? iz, {
    DateTime Function()? saat,
  }) async {
    yakalananSayisi++;
    debugPrint('[hata] $hata\n$iz');
    final simdi = (saat ?? DateTime.now)();
    if (simdi.difference(_sonBildirim) < tekrarSuresi) return;
    _sonBildirim = simdi;
    final s = soyleyici;
    if (s == null) return;
    try {
      await s(mesaj);
    } catch (e) {
      debugPrint('[hata] hata cümlesi söylenemedi: $e');
    }
  }

  /// Testler için: tekrar süresini sıfırlar.
  @visibleForTesting
  static void sifirla() {
    _sonBildirim = DateTime.fromMillisecondsSinceEpoch(0);
    yakalananSayisi = 0;
  }

  /// Uygulama başlarken çağrılır.
  static void kur() {
    FlutterError.onError = (ayrinti) {
      FlutterError.dumpErrorToConsole(ayrinti);
      unawaited(bildir(ayrinti.exception, ayrinti.stack));
    };
    PlatformDispatcher.instance.onError = (hata, iz) {
      unawaited(bildir(hata, iz));
      return true;
    };
    ErrorWidget.builder = sakinHataKutusu;
  }

  /// Kırmızı hata ekranı yerine gösterilen kutu.
  static Widget sakinHataKutusu(FlutterErrorDetails ayrinti) =>
      const _SakinHataKutusu();

  /// Uygulamayı hata yakalayarak başlatır.
  static void baslat(Widget uygulama) {
    runZonedGuarded(() {
      WidgetsFlutterBinding.ensureInitialized();
      kur();
      runApp(uygulama);
    }, (hata, iz) => unawaited(bildir(hata, iz)));
  }
}

class _SakinHataKutusu extends StatelessWidget {
  const _SakinHataKutusu();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Renkler.arkaPlan,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            HataYakalayici.mesaj,
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            style: TextStyle(
              fontSize: YaziBoyutu.normal,
              color: Renkler.yazi,
              decoration: TextDecoration.none,
            ),
          ),
        ),
      ),
    );
  }
}
