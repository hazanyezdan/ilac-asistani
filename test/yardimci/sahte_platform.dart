/// Uygulamanın tamamını widget testinde çalıştırabilmek için Android
/// eklentilerinin (ses, mikrofon, izinler, bildirimler, kamera) sahteleri.
library;

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

/// permission_handler'daki izin numaraları ve durum kodları.
const int kameraIzni = 1;
const int mikrofonIzni = 7;
const int izinVerildi = 1;
const int izinReddedildi = 0;
const int kaliciReddedildi = 4;

/// Bu testler "Dokunarak dinle" ve ilk kullanım rehberi eklenmeden önce
/// yazıldı: tuşlara tek dokunuşla basar ve uygulamanın ilk cümlesinin
/// "İlaç Asistanı hazır." olmasını bekler. Bu yüzden telefon hafızası,
/// rehberi görmüş ve dokunarak dinleyi kapatmış bir kullanıcınınki gibi
/// başlatılır. Yeni davranışlar (varsayılan ayarlar, rehber) ayrı testlerde
/// denenir.
const Map<String, Object> eskiTestlerinOnAyari = {
  'rehber_goruldu': true,
  'dokunarak_dinle': false,
};

/// Testte kullanılan küçük ilaç listesi.
const String ornekIlacListesi =
    '8699546090126\tCORASPIN 100 MG 30 ENTERIK KAPLI TABLET\n';

/// Testler Android'deymiş gibi çalışsın.
final android = TargetPlatformVariant.only(TargetPlatform.android);

class SahtePlatform {
  SahtePlatform({
    this.kamera = izinReddedildi,
    this.mikrofon = izinVerildi,
    this.istenincekiKamera = izinVerildi,
    this.istenincekiMikrofon = izinVerildi,
    this.acilisBildirimi,
  });

  /// Şu anki izin durumları.
  int kamera;
  int mikrofon;

  /// İzin penceresinde kullanıcının vereceği cevap.
  int istenincekiKamera;
  int istenincekiMikrofon;

  /// Uygulama bir bildirime dokunularak açıldıysa bildirimin yükü.
  String? acilisBildirimi;

  /// Uygulamanın söylediği cümleler, sırasıyla.
  final List<String> soylenenler = [];

  /// Mikrofonun kaç kez açıldığı (dinleme oturumu).
  int dinlemeSayisi = 0;

  /// İzin penceresi açılan izinler.
  final List<int> istenenIzinler = [];

  /// Kurulan bildirimlerin numaraları.
  final List<int> kurulanBildirimler = [];

  TestDefaultBinaryMessenger get _m =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  void kur() {
    AndroidFlutterLocalNotificationsPlugin.registerWith();

    _m.setMockMethodCallHandler(const MethodChannel('flutter_tts'), (c) async {
      switch (c.method) {
        case 'speak':
          final a = c.arguments;
          soylenenler.add(a is Map ? '${a['text']}' : '$a');
          return 1;
        case 'isLanguageAvailable':
        case 'isLanguageInstalled':
          return true;
        case 'getVoices':
        case 'getLanguages':
          return <Object?>[];
        default:
          return 1;
      }
    });

    _m.setMockMethodCallHandler(
      const MethodChannel('plugin.csdcorp.com/speech_to_text'),
      (c) async {
        switch (c.method) {
          case 'listen':
            dinlemeSayisi++;
            return true;
          case 'locales':
            return <Object?>[];
          default:
            return true;
        }
      },
    );

    _m.setMockMethodCallHandler(
      const MethodChannel('flutter.baseflow.com/permissions/methods'),
      (c) async {
        switch (c.method) {
          case 'checkPermissionStatus':
            return _durum(c.arguments as int);
          case 'requestPermissions':
            final sonuc = <int, int>{};
            for (final izin in (c.arguments as List).cast<int>()) {
              istenenIzinler.add(izin);
              if (izin == kameraIzni) kamera = istenincekiKamera;
              if (izin == mikrofonIzni) mikrofon = istenincekiMikrofon;
              sonuc[izin] = _durum(izin);
            }
            return sonuc;
          case 'shouldShowRequestPermissionRationale':
            return false;
          default:
            return true;
        }
      },
    );

    _m.setMockMethodCallHandler(
      const MethodChannel('dexterous.com/flutter/local_notifications'),
      (c) async {
        switch (c.method) {
          case 'initialize':
          case 'areNotificationsEnabled':
          case 'canScheduleExactNotifications':
          case 'requestNotificationsPermission':
          case 'requestExactAlarmsPermission':
            return true;
          case 'getNotificationAppLaunchDetails':
            final yuk = acilisBildirimi;
            if (yuk == null) return null;
            return {
              'notificationLaunchedApp': true,
              'notificationResponse': {
                'notificationResponseType': 0,
                'notificationId': 1,
                'payload': yuk,
              },
            };
          case 'zonedSchedule':
          case 'show':
            final a = c.arguments as Map;
            kurulanBildirimler.add(a['id'] as int);
            return null;
          case 'pendingNotificationRequests':
          case 'getActiveNotifications':
            return <Object?>[];
          default:
            return null;
        }
      },
    );

    _m.setMockMethodCallHandler(
      const MethodChannel('dev.steenbakker.mobile_scanner/scanner/method'),
      (c) async => null,
    );
    _m.setMockMethodCallHandler(
      const MethodChannel('vibration'),
      (c) async => c.method == 'hasVibrator' ? false : null,
    );
    _m.setMockMethodCallHandler(
      const MethodChannel('ilac_asistani/cihaz'),
      (c) async => true,
    );

    // Gerçek ilaç listesi çok büyük; testte küçük bir liste verilir.
    // Önceki testin önbelleğe aldığı sonuç başka bir test bölgesine ait
    // olduğu için silinir.
    rootBundle.evict('assets/ilaclar.tsv');
    _m.setMockMessageHandler('flutter/assets', (mesaj) async {
      final anahtar = utf8.decode(mesaj!.buffer.asUint8List());
      if (anahtar != 'assets/ilaclar.tsv') return null;
      return ByteData.sublistView(utf8.encode(ornekIlacListesi));
    });
  }

  int _durum(int izin) => switch (izin) {
    kameraIzni => kamera,
    mikrofonIzni => mikrofon,
    _ => izinVerildi,
  };
}
