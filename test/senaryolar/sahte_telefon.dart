/// Senaryo testleri için sahte telefon.
///
/// Uygulamanın telefona bağlı bütün parçalarını (ses motoru, TalkBack,
/// mikrofon, kamera, bildirimler, titreşim, izinler) taklit eder ve
/// uygulamanın söylediği her cümleyi sırayla bir "konuşma dökümüne" yazar.
/// Uygulamanın kodu değiştirilmez; yalnızca Android eklentilerinin
/// kanalları sahte cevaplarla doldurulur.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilac_asistani/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../yardimci/sahte_platform.dart' show eskiTestlerinOnAyari;

/// Testler Android'deymiş gibi çalışsın.
final android = TargetPlatformVariant.only(TargetPlatform.android);

// permission_handler'daki izin numaraları ve durum kodları.
const int _kameraIzni = 1;
const int _mikrofonIzni = 7;
const int _izinVerildi = 1;
const int _izinReddedildi = 0;

/// Kurulan bir bildirim.
class PlanlananBildirim {
  PlanlananBildirim(
    this.id,
    this.baslik,
    this.metin,
    this.zaman,
    this.yuk, [
    this.dugmeler = const [],
  ]);

  /// Bildirimdeki düğmelerin yazıları ("Aldım", "Ertele (10 dakika)").
  final List<String> dugmeler;

  final int id;
  final String baslik;
  final String metin;

  /// Yerel saatle "2026-12-29T09:00:00" biçiminde.
  final String zaman;
  final String yuk;

  /// "09:00" gibi saat kısmı.
  String get saat => zaman.substring(11, 16);

  /// "2026-12-29" gibi tarih kısmı.
  String get tarih => zaman.substring(0, 10);

  @override
  String toString() => '#$id $zaman "$baslik"';
}

/// Senaryonun konuşma dökümü: kullanıcının yaptıkları ve uygulamanın
/// sırayla söyledikleri.
class KonusmaDokumu {
  final List<String> satirlar = [];

  /// Yalnızca uygulamanın söyledikleri (sırayla).
  final List<String> soylenenler = [];

  void kullanici(String ne) => satirlar.add('Kullanıcı: $ne');
  void uygulama(String metin) {
    soylenenler.add(metin);
    satirlar.add('Uygulama: "$metin"');
  }

  void olay(String ne) => satirlar.add('  ($ne)');

  /// Dökümü `build/senaryo_dokumleri/` klasörüne yazar; rapor bu
  /// dosyalardan hazırlanır.
  void kaydet(String ad, String baslik) {
    for (final cumle in soylenenler) {
      expect(
        tibbiTavsiyeVarMi(cumle),
        isFalse,
        reason: 'doz önerisi ya da tıbbi tavsiye olmamalı: "$cumle"',
      );
    }
    final klasor = Directory('build/senaryo_dokumleri')
      ..createSync(recursive: true);
    File('${klasor.path}/$ad.txt')
        .writeAsStringSync('$baslik\n${satirlar.join('\n')}\n');
  }
}

/// Bir cümlede doz önerisi ya da tıbbi tavsiye var mı? (Uygulama hiçbir
/// zaman "şu kadar alın", "doktorunuza danışın" gibi öneri vermemeli.)
bool tibbiTavsiyeVarMi(String cumle) => RegExp(
  r'\bdoz|tavsiye|öneri|öneririm|almalısınız|\balın\b|için\b.*\balın|'
  r'içmelisiniz|\bgünde \d|yarım tablet|iki tablet|artırın|azaltın|'
  r'bırakın|doktorunuza|eczacınıza|tedavi',
  caseSensitive: false,
).hasMatch(cumle);

class SahteTelefon {
  SahteTelefon({
    this.kameraIzni = false,
    this.mikrofonIzni = true,
    this.acilisBildirimi,
  });

  /// Kamera izni daha önce verilmiş mi? (Verilmişse kamera açılışta açılır.)
  bool kameraIzni;
  bool mikrofonIzni;

  /// Uygulama bir bildirime dokunularak açıldıysa bildirimin yükü.
  String? acilisBildirimi;

  final KonusmaDokumu dokum = KonusmaDokumu();

  /// Mikrofon her açıldığında sıradaki cevap "söylenir". `null` ise kullanıcı
  /// hiçbir şey söylemez.
  final List<String?> soylenecekler = [];

  /// Mikrofonun kaç kez açıldığı.
  int dinlemeSayisi = 0;
  int titresimSayisi = 0;

  /// Çalınan titreşim desenleri (sırayla).
  final List<List<int>> titresimler = [];

  /// `true` ise her titreşim dökümde "(titreşim: ...)" diye görünür.
  bool titresimleriDokumeYaz = false;

  /// Ses motoruna verilen konuşma hızları (sırayla).
  final List<double> konusmaHizlari = [];

  /// Ses motorunun kaç kez susturulduğu.
  int susturmaSayisi = 0;

  // --- Zorlama senaryoları için gerçekçi mod -------------------------------

  /// `null` değilse her konuşma bu kadar sürer (gerçek telefondaki gibi);
  /// konuşma bitmeden ses motoru susturulursa hemen biter. `null` ise
  /// konuşmalar anında biter (eski testler).
  Duration? konusmaSuresi;
  Completer<int>? _suankiKonusma;

  /// Gerçekçi mod: konuşmalar sürer, mikrofon Android'deki gibi "dinliyor /
  /// bitti" durumlarını bildirir ve kapatılana kadar açık kalır.
  bool gercekci = false;

  void gercekciModuAc({Duration konusma = const Duration(seconds: 2)}) {
    gercekci = true;
    konusmaSuresi = konusma;
  }

  /// Şu an süren bir konuşma var mı?
  bool get konusuyor => _suankiKonusma != null && !_suankiKonusma!.isCompleted;

  /// Önceki konuşma bitmeden ya da susturulmadan yeni konuşma başlatıldıysa
  /// artar (iki ses üst üste binerdi).
  int ustUsteKonusma = 0;

  /// Kesilen konuşma sayısı.
  int kesilenKonusma = 0;

  /// Mikrofon açılınca cevabın gelme süresi (varsayılan yarım saniye).
  Duration cevapGecikmesi = const Duration(milliseconds: 500);

  /// Mikrofon açıkken (kapanmadan) yeniden açılmaya çalışıldıysa artar.
  int ustUsteDinleme = 0;
  bool mikrofonAcik = false;

  /// Sıradaki dinlemelerde konuşma tanımanın vereceği hatalar
  /// (ör. 'error_no_match', 'error_network'). `null` olan sıra normal
  /// dinlemedir.
  final List<String?> tanimaHatalari = [];

  /// `true` ise sıradaki mikrofon açma isteği Android'in "tanıyıcı meşgul"
  /// hatasıyla reddedilir (ListenFailedException).
  int mikrofonAcilamayacak = 0;

  /// `true` ise izin pencerelerinde kullanıcı "İzin verme"ye basar.
  bool izinleriReddet = false;

  /// Bildirim izni sorulurken telefon hata verirse (beklenmedik hata).
  bool bildirimIzniHataVersin = false;

  /// Kaç cümle uygulamanın kendi ses motoruyla, kaçı TalkBack'le söylendi.
  int sesMotoruKonusmasi = 0;
  int talkBackDuyurusu = 0;
  final List<int> istenenIzinler = [];

  /// Şu an kurulu (iptal edilmemiş) bildirimler, numarasına göre.
  final Map<int, PlanlananBildirim> bildirimler = {};

  /// Kurulma sırasıyla bütün bildirim kurma işlemleri.
  final List<PlanlananBildirim> kurmaGecmisi = [];
  final List<int> iptalEdilenler = [];

  MockStreamHandlerEventSink? _kameraOlaylari;

  TestDefaultBinaryMessenger get _m =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  static const _stt = MethodChannel('plugin.csdcorp.com/speech_to_text');

  /// Sahte eklentileri kurar. Her testin başında çağrılır.
  void kur() {
    AndroidFlutterLocalNotificationsPlugin.registerWith();

    // Ses motoru: söylenen her cümle döküme yazılır.
    _m.setMockMethodCallHandler(const MethodChannel('flutter_tts'), (c) async {
      switch (c.method) {
        case 'speak':
          final a = c.arguments;
          sesMotoruKonusmasi++;
          final onceki = _suankiKonusma;
          if (onceki != null && !onceki.isCompleted) ustUsteKonusma++;
          dokum.uygulama(a is Map ? '${a['text']}' : '$a');
          final sure = konusmaSuresi;
          if (sure == null) return 1;
          final bitis = Completer<int>();
          _suankiKonusma = bitis;
          Timer(sure, () {
            if (!bitis.isCompleted) bitis.complete(1);
          });
          return bitis.future;
        case 'setSpeechRate':
          konusmaHizlari.add((c.arguments as num).toDouble());
          return 1;
        case 'stop':
          susturmaSayisi++;
          final k = _suankiKonusma;
          if (k != null && !k.isCompleted) {
            kesilenKonusma++;
            if (gercekci) dokum.olay('konuşma kesildi');
            k.complete(1);
          }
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

    // TalkBack duyuruları da döküme yazılır.
    _m.setMockDecodedMessageHandler<Object?>(SystemChannels.accessibility, (
      mesaj,
    ) async {
      if (mesaj is Map && mesaj['type'] == 'announce') {
        final veri = mesaj['data'] as Map;
        talkBackDuyurusu++;
        dokum.uygulama('${veri['message']}');
      }
      return null;
    });

    // Mikrofon: açılınca sıradaki cevap kısa bir süre sonra "duyulur".
    _m.setMockMethodCallHandler(_stt, (c) async {
      switch (c.method) {
        case 'initialize':
          return mikrofonIzni;
        case 'listen':
          if (mikrofonAcilamayacak > 0) {
            mikrofonAcilamayacak--;
            dokum.olay('mikrofon açılamadı: tanıyıcı meşgul');
            throw PlatformException(code: 'recognizerBusy');
          }
          if (mikrofonAcik) ustUsteDinleme++;
          mikrofonAcik = true;
          dinlemeSayisi++;
          final hata = tanimaHatalari.isEmpty
              ? null
              : tanimaHatalari.removeAt(0);
          dokum.olay('mikrofon açıldı');
          final oturum = dinlemeSayisi;
          if (gercekci) {
            Future<void>.delayed(Duration.zero, () {
              if (mikrofonAcik && oturum == dinlemeSayisi) {
                _platformdanCagir(_stt, 'notifyStatus', 'listening');
              }
            });
          }
          if (hata != null) {
            dokum.olay('konuşma tanıma hatası: $hata');
            Future<void>.delayed(const Duration(milliseconds: 300), () {
              if (!mikrofonAcik || oturum != dinlemeSayisi) return;
              mikrofonAcik = false;
              _platformdanCagir(
                _stt,
                'notifyError',
                jsonEncode({'errorMsg': hata, 'permanent': true}),
              );
            });
            return true;
          }
          final cevap = soylenecekler.isEmpty
              ? null
              : soylenecekler.removeAt(0);
          if (cevap != null) {
            Future<void>.delayed(cevapGecikmesi, () {
              // Mikrofon bu arada kapatıldıysa cevap duyulmaz.
              if (!mikrofonAcik || oturum != dinlemeSayisi) return;
              dokum.kullanici('"$cevap" dedi');
              _platformdanCagir(_stt, 'textRecognition', {
                'alternates': [
                  {'recognizedWords': cevap, 'confidence': 0.9},
                ],
                'resultType': 2,
              });
              if (gercekci) {
                mikrofonAcik = false;
                _platformdanCagir(_stt, 'notifyStatus', 'notListening');
                _platformdanCagir(_stt, 'notifyStatus', 'done');
              }
            });
          } else {
            dokum.kullanici('hiçbir şey söylemedi');
          }
          return true;
        case 'cancel':
        case 'stop':
          if (mikrofonAcik && gercekci) dokum.olay('mikrofon kapandı');
          mikrofonAcik = false;
          return true;
        case 'locales':
          return <Object?>[];
        default:
          return true;
      }
    });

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
              if (izinleriReddet) {
                dokum.olay(
                  'Android izin penceresi açıldı, kullanıcı izin vermedi',
                );
              } else {
                dokum.olay(
                  'Android izin penceresi açıldı, kullanıcı izin verdi',
                );
                if (izin == _kameraIzni) kameraIzni = true;
                if (izin == _mikrofonIzni) mikrofonIzni = true;
              }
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
          case 'areNotificationsEnabled':
            if (bildirimIzniHataVersin) {
              throw PlatformException(code: 'beklenmedik');
            }
            return true;
          case 'initialize':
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
            final a = c.arguments as Map;
            final ozel = a['platformSpecifics'];
            final eylemler = ozel is Map ? ozel['actions'] : null;
            final b = PlanlananBildirim(
              a['id'] as int,
              '${a['title']}',
              '${a['body']}',
              '${a['scheduledDateTime']}',
              '${a['payload']}',
              [
                if (eylemler is List)
                  for (final e in eylemler) '${(e as Map)['title']}',
              ],
            );
            bildirimler[b.id] = b;
            kurmaGecmisi.add(b);
            return null;
          case 'cancel':
            final id = (c.arguments as Map)['id'] as int;
            bildirimler.remove(id);
            iptalEdilenler.add(id);
            return null;
          case 'pendingNotificationRequests':
            return [
              for (final b in bildirimler.values)
                {
                  'id': b.id,
                  'title': b.baslik,
                  'body': b.metin,
                  'payload': b.yuk,
                },
            ];
          case 'getActiveNotifications':
            return <Object?>[];
          default:
            return null;
        }
      },
    );

    // Kamera (karekod tarayıcı). İzin varsa açılır; kodlar [koduGoster]
    // ile tarayıcıdan geliyormuş gibi gönderilir.
    _m.setMockMethodCallHandler(
      const MethodChannel('dev.steenbakker.mobile_scanner/scanner/method'),
      (c) async {
        switch (c.method) {
          case 'state':
            return kameraIzni ? 1 : 2;
          case 'start':
            return {
              'textureId': 1,
              'cameraDirection': 1,
              'handlesCropAndRotation': true,
              'naturalDeviceOrientation': 'PORTRAIT_UP',
              'sensorOrientation': 90,
              'numberOfCameras': 1,
              'currentTorchState': 0,
              'size': {'width': 1280.0, 'height': 720.0},
            };
          default:
            return null;
        }
      },
    );
    _m.setMockStreamHandler(
      const EventChannel('dev.steenbakker.mobile_scanner/scanner/event'),
      MockStreamHandler.inline(
        onListen: (_, sink) {
          _kameraOlaylari = sink;
        },
        onCancel: (_) {
          _kameraOlaylari = null;
        },
      ),
    );
    _m.setMockStreamHandler(
      const EventChannel(
        'dev.steenbakker.mobile_scanner/scanner/deviceOrientation',
      ),
      MockStreamHandler.inline(onListen: (_, _) {}),
    );

    _m.setMockMethodCallHandler(const MethodChannel('vibration'), (c) async {
      if (c.method == 'hasVibrator') return true;
      if (c.method == 'vibrate') {
        titresimSayisi++;
        final desen = [
          for (final v in ((c.arguments as Map)['pattern'] as List? ?? []))
            v as int,
        ];
        titresimler.add(desen);
        if (titresimleriDokumeYaz) {
          dokum.olay('titreşim: ${titresimAdi(desen)}');
        }
      }
      return null;
    });
    // Kutu yazısını okuyan yazı tanıma (ML Kit): kapatılırken çağrılır.
    _m.setMockMethodCallHandler(
      const MethodChannel('google_mlkit_text_recognizer'),
      (c) async => null,
    );
    _m.setMockMethodCallHandler(
      const MethodChannel('ilac_asistani/cihaz'),
      (c) async => true,
    );

    // Gerçek ilaç listesi (assets/ilaclar.tsv) kullanılır. Önceki testin
    // önbelleği başka bir test bölgesine ait olduğu için silinir.
    // Dosya testin sahte saatinde beklemeden okunsun diye hemen okunur.
    rootBundle.evict('assets/ilaclar.tsv');
    final liste = File('assets/ilaclar.tsv').readAsBytesSync();
    _m.setMockMessageHandler('flutter/assets', (mesaj) async {
      final anahtar = utf8.decode(mesaj!.buffer.asUint8List());
      if (anahtar != 'assets/ilaclar.tsv') return null;
      return ByteData.sublistView(liste);
    });
  }

  /// Kamera kodu görmüş gibi tarayıcıdan bir okuma gönderir.
  /// Kamera açık değilse `false` döner.
  bool koduGoster(String ham) {
    final sink = _kameraOlaylari;
    if (sink == null) return false;
    sink.success({
      'name': 'barcode',
      'data': [
        {'rawValue': ham, 'format': 16, 'type': 0},
      ],
      'image': {'width': 1280.0, 'height': 720.0},
    });
    return true;
  }

  /// Uygulama açıkken bildirime (ya da bildirimdeki düğmeye) dokunulmuş
  /// gibi yapar.
  Future<void> bildirimeDokun(String yuk, {String? dugme}) => _platformdanCagir(
    const MethodChannel('dexterous.com/flutter/local_notifications'),
    'didReceiveNotificationResponse',
    {
      'notificationId': 1,
      'notificationResponseType': dugme == null ? 0 : 1,
      'actionId': ?dugme,
      'payload': yuk,
    },
  );

  Future<void> _platformdanCagir(
    MethodChannel kanal,
    String yontem,
    Object? veri,
  ) => _m.handlePlatformMessage(
    kanal.name,
    kanal.codec.encodeMethodCall(
      MethodCall(
        yontem,
        veri is Map && kanal == _stt ? jsonEncode(veri) : veri,
      ),
    ),
    (_) {},
  );

  int _durum(int izin) => switch (izin) {
    _kameraIzni => kameraIzni ? _izinVerildi : _izinReddedildi,
    _mikrofonIzni => mikrofonIzni ? _izinVerildi : _izinReddedildi,
    _ => _izinVerildi,
  };
}

// ---------------------------------------------------------------------------
// Senaryo yardımcıları
// ---------------------------------------------------------------------------

/// Titreşim deseninin okunur adı: "kısa", "iki kısa", "uzun"...
String titresimAdi(List<int> desen) {
  final parcalar = [
    for (var i = 1; i < desen.length; i += 2) desen[i] >= 700 ? 'uzun' : 'kısa',
  ];
  if (parcalar.isEmpty) return 'yok';
  return parcalar.join(' + ');
}

/// Her senaryodan önce: telefon hafızası, ilk kullanım rehberini görmüş ve
/// "Dokunarak dinle"yi kapatmış bir kullanıcınınki gibi (bu senaryolar o
/// özellikler eklenmeden önce yazıldı; bkz. [eskiTestlerinOnAyari]).
void hafizayiTemizle() =>
    SharedPreferences.setMockInitialValues({...eskiTestlerinOnAyari});

/// Yeni senaryolar için: hiç kullanılmamış bir telefon (varsayılan ayarlar,
/// rehber görülmemiş).
void yeniTelefon([Map<String, Object> ayarlar = const {}]) =>
    SharedPreferences.setMockInitialValues({...ayarlar});

/// Uygulamayı açar ve açılışın bitmesini bekler.
Future<void> uygulamayiAc(WidgetTester tester, SahteTelefon telefon) async {
  tester.view.physicalSize = const Size(360, 760) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  telefon.kur();
  telefon.dokum.kullanici('uygulamayı açtı');
  await tester.pumpWidget(const IlacAsistaniApp());
  // Gerçek ilaç listesi (18.241 ilaç) büyük olduğu için Flutter onu ayrı bir
  // iş parçacığında çözer; bu gerçek zamanda biter. Açılış bitene kadar
  // gerçek zamanın da akmasına izin verilir.
  for (var i = 0; i < 100 && telefon.dokum.soylenenler.isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
  await bekle(tester);
}

/// Uygulamayı kapatır (zamanlayıcılar durur).
Future<void> uygulamayiKapat(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

/// Sahte zamanı ilerletir; konuşmalar ve sayfa geçişleri biter.
Future<void> bekle(WidgetTester tester, {int saniye = 2}) async {
  for (var i = 0; i < saniye * 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Görünür olana kadar kaydırıp düğmeye basar.
Future<void> bas(
  WidgetTester tester,
  SahteTelefon telefon,
  String yazi, {
  int saniye = 2,
}) async {
  final bulucu = find.text(yazi);
  if (bulucu.evaluate().isEmpty) {
    expect(await listedeVar(tester, yazi), isTrue, reason: '"$yazi" yok');
  }
  // Aynı yazılı birden çok düğme varsa (ör. her satırdaki "Sil") ilki.
  await tester.ensureVisible(bulucu.first);
  await tester.pump();
  telefon.dokum.kullanici('"$yazi" düğmesine bastı');
  await tester.tap(bulucu.first);
  await bekle(tester, saniye: saniye);
}

/// Sol üst köşedeki Menü'yü açıp içindeki tuşa basar.
Future<void> menudenSec(
  WidgetTester tester,
  SahteTelefon telefon,
  String yazi, {
  int saniye = 2,
}) async {
  await bas(tester, telefon, 'Menü');
  await bas(tester, telefon, yazi, saniye: saniye);
}

/// Menü > Hatırlatmalarım'ı açıp [satir] geçen hatırlatmaya (ör. "09:00")
/// basar; o hatırlatmanın ekranı açılır.
Future<void> hatirlatmayiAc(
  WidgetTester tester,
  SahteTelefon telefon,
  String satir,
) async {
  await menudenSec(tester, telefon, 'Hatırlatmalarım');
  final bulucu = find.textContaining(satir);
  if (bulucu.evaluate().isEmpty) {
    expect(await listedeVar(tester, satir), isTrue, reason: '"$satir" yok');
  }
  await tester.ensureVisible(bulucu.first);
  await tester.pump();
  telefon.dokum.kullanici('listede "$satir" hatırlatmasına bastı');
  await tester.tap(bulucu.first);
  await bekle(tester);
}

/// Menü > Hatırlatmalarım ekranında [yazi] geçen bir satır ya da başlık
/// var mı? Bakıp ana ekrana döner.
Future<bool> hatirlatmalardaVar(
  WidgetTester tester,
  SahteTelefon telefon,
  String yazi,
) async {
  await menudenSec(tester, telefon, 'Hatırlatmalarım');
  final var_ = await listedeVar(tester, yazi);
  await anaEkranaDon(tester, telefon);
  return var_;
}

/// Sol üstteki Geri tuşuyla ana ekrana döner.
Future<void> anaEkranaDon(WidgetTester tester, SahteTelefon telefon) async {
  for (var i = 0; i < 6; i++) {
    final gezgin = tester.state<NavigatorState>(find.byType(Navigator).first);
    if (!gezgin.canPop()) return;
    await bas(tester, telefon, 'Geri');
  }
  fail('ana ekrana dönülemedi');
}

/// Kamerası açık uygulamada kutuyu kameraya tutar. Kamera kapalıysa
/// (izin yoksa) test başarısız olur.
Future<void> kutuyuTut(
  WidgetTester tester,
  SahteTelefon telefon,
  String ham,
  String aciklama,
) async {
  telefon.dokum.kullanici(aciklama);
  expect(telefon.koduGoster(ham), isTrue, reason: 'kamera açık olmalı');
  await bekle(tester, saniye: 3);
}

TaramaEkraniState ekran(WidgetTester tester) =>
    tester.state<TaramaEkraniState>(find.byType(TaramaEkrani));

/// Ekranın altındaki kaydırılan alanda [yazi] geçen bir satır var mı?
/// Liste tembel kurulduğu için baştan sona adım adım kaydırılarak aranır.
Future<bool> listedeVar(WidgetTester tester, String yazi) async {
  final bulucu = find.textContaining(yazi);
  // Yazı alanlarının (not ekranı) kendi iç kaydırıcısı atlanır.
  final kaydirici = find
      .byType(Scrollable)
      .evaluate()
      .where((e) => e.findAncestorWidgetOfExactType<EditableText>() == null)
      .last;
  final konum =
      ((kaydirici as StatefulElement).state as ScrollableState).position;
  for (var kayma = 0.0; ; kayma += 150) {
    konum.jumpTo(kayma.clamp(0, konum.maxScrollExtent));
    await tester.pump();
    if (bulucu.evaluate().isNotEmpty) return true;
    if (kayma >= konum.maxScrollExtent) return false;
  }
}

/// "Dokunarak dinle" açıkken bir tuşa bir kez dokunur.
Future<void> birKezDokun(
  WidgetTester tester,
  SahteTelefon telefon,
  String yazi, {
  int saniye = 2,
}) async {
  final bulucu = find.text(yazi);
  if (bulucu.evaluate().isEmpty) {
    expect(await listedeVar(tester, yazi), isTrue, reason: '"$yazi" yok');
  }
  await tester.ensureVisible(bulucu.first);
  await tester.pump();
  telefon.dokum.kullanici('"$yazi" tuşuna bir kez dokundu');
  await tester.tap(bulucu.first);
  await bekle(tester, saniye: saniye);
}

/// "Dokunarak dinle" açıkken bir tuşa hızlıca iki kez dokunur.
Future<void> ikiKezDokun(
  WidgetTester tester,
  SahteTelefon telefon,
  String yazi, {
  int saniye = 2,
}) async {
  final bulucu = find.text(yazi);
  if (bulucu.evaluate().isEmpty) {
    expect(await listedeVar(tester, yazi), isTrue, reason: '"$yazi" yok');
  }
  await tester.ensureVisible(bulucu.first);
  await tester.pump();
  telefon.dokum.kullanici('"$yazi" tuşuna iki kez dokundu');
  await tester.tap(bulucu.first);
  await tester.pump(const Duration(milliseconds: 150));
  await tester.tap(bulucu.first);
  await bekle(tester, saniye: saniye);
}

/// Uygulamayı arka plana atar (ana ekran tuşu) ya da geri getirir.
Future<void> arkaPlanaAt(WidgetTester tester, SahteTelefon telefon) async {
  telefon.dokum.kullanici('uygulamayı arka plana attı');
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
  await bekle(tester);
}

Future<void> oneGetir(WidgetTester tester, SahteTelefon telefon) async {
  telefon.dokum.kullanici('uygulamayı yeniden açtı');
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await bekle(tester);
}

/// Düğmeye konuşma bitmeden, beklemeden basar (yalnızca bir kare ilerler).
Future<void> hemenBas(
  WidgetTester tester,
  SahteTelefon telefon,
  String yazi,
) async {
  final bulucu = find.text(yazi);
  if (bulucu.evaluate().isEmpty) {
    expect(await listedeVar(tester, yazi), isTrue, reason: '"$yazi" yok');
  }
  await tester.ensureVisible(bulucu.first);
  telefon.dokum.kullanici('"$yazi" düğmesine bastı');
  await tester.tap(bulucu.first);
  await tester.pump(const Duration(milliseconds: 50));
}
