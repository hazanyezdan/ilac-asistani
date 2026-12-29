/// Günlük ilaç bildirimlerini kuran, iptal eden ve bildirim düğmelerini
/// ("Aldım", "Ertele") işleyen kod.
library;

import 'dart:convert';
import 'dart:ui' show DartPluginRegistrant;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzveri;
import 'package:timezone/timezone.dart' as tz;

import 'ajanda.dart';
import 'ayarlar.dart';
import 'zamanlama.dart';

const String aldimEylemi = 'aldim';
const String erteleEylemi = 'ertele';

/// Her hatırlatma için bildirim numaraları: id*10 + tür.
const int _anaBildirim = 0;
const int _ertelemeBildirimi = 5;

/// Son kullanma uyarıları: 30 gün önce, 7 gün önce, tarih geçince.
const List<int> _sktBildirimleri = [6, 7, 8];

/// Son kullanma uyarı bildirimini hatırlatma bildiriminden ayıran yük türü.
const String sktBildirimTuru = 'skt';
int _bildirimNo(Hatirlatma h, int tur) => h.id * 10 + tur;

/// Bildirim düğmesine uygulama kapalıyken basılınca Android bu fonksiyonu
/// ayrı bir arka plan sürecinde çalıştırır.
@pragma('vm:entry-point')
Future<void> bildirimArkaPlanYaniti(NotificationResponse yanit) async {
  DartPluginRegistrant.ensureInitialized();
  HatirlatmaServisi.saatDilimiHazirla();
  final servis = HatirlatmaServisi();
  await servis.baslat();
  await servis.eylemIsle(yanit.actionId, yanit.payload);
}

class HatirlatmaServisi {
  HatirlatmaServisi({AjandaDeposu? depo, AyarDeposu? ayarlar})
    : depo = depo ?? AjandaDeposu(),
      ayarlar = ayarlar ?? AyarDeposu();

  final AjandaDeposu depo;

  /// Erteleme süresi buradan okunur; bildirim düğmesine uygulama kapalıyken
  /// basıldığında da kullanıcının seçtiği süre geçerli olsun.
  final AyarDeposu ayarlar;
  final FlutterLocalNotificationsPlugin _eklenti =
      FlutterLocalNotificationsPlugin();

  AndroidFlutterLocalNotificationsPlugin? get _android => _eklenti
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  static bool _saatDilimiHazir = false;

  /// Bildirim saatleri telefonun saatine göre hesaplanır; böylece
  /// uygulamanın içindeki kontroller ("şu anki hatırlatma", "bugün aldım
  /// mı") ile bildirimler aynı saate bakar.
  static void saatDilimiHazirla() {
    if (!_saatDilimiHazir) {
      tzveri.initializeTimeZones();
      _saatDilimiHazir = true;
    }
    // Her çağrıda yeniden seçilir: telefonun saat dilimi ya da yaz/kış
    // saati değişmiş olabilir.
    tz.setLocalLocation(saatDilimiSec(DateTime.now().timeZoneOffset));
  }

  /// Telefonun saat farkına uyan saat dilimi. Türkiye (UTC+3) için
  /// "Europe/Istanbul"; başka bir farkta o farkı taşıyan sabit bir dilim
  /// (ör. UTC+1 → "Etc/GMT-1"). Uygulama her açılışta ve uygulamaya her
  /// geri dönüşte bildirimleri yeniden kurduğu için yaz/kış saati değişince
  /// saatler o sırada düzelir.
  static tz.Location saatDilimiSec(Duration fark) {
    final istanbul = tz.getLocation('Europe/Istanbul');
    if (tz.TZDateTime.now(istanbul).timeZoneOffset == fark) return istanbul;
    final dakika = fark.inMinutes;
    if (dakika % 60 == 0) {
      // "Etc/GMT" adlarında işaret terstir: UTC+1 → "Etc/GMT-1".
      final saat = dakika ~/ 60;
      final ad = saat == 0
          ? 'Etc/UTC'
          : 'Etc/GMT${saat > 0 ? '-' : '+'}${saat.abs()}';
      try {
        return tz.getLocation(ad);
      } catch (_) {}
    }
    // Yarım saatlik farklar (ör. Hindistan, UTC+5:30): bu farkı şu an
    // taşıyan ilk gerçek bölge.
    for (final yer in tz.timeZoneDatabase.locations.values) {
      if (tz.TZDateTime.now(yer).timeZoneOffset == fark) return yer;
    }
    return istanbul;
  }

  static tz.TZDateTime get _simdi => tz.TZDateTime.now(tz.local);

  /// [bildirimeDokunuldu]: uygulama açıkken bildirime ya da düğmesine
  /// basılınca çağrılır.
  Future<void> baslat({
    void Function(NotificationResponse)? bildirimeDokunuldu,
  }) async {
    saatDilimiHazirla();
    await _eklenti.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_bildirim'),
      ),
      onDidReceiveNotificationResponse: bildirimeDokunuldu,
      onDidReceiveBackgroundNotificationResponse: bildirimArkaPlanYaniti,
    );
  }

  /// Uygulama bir bildirime dokunularak açıldıysa o bildirimin bilgisi.
  Future<NotificationResponse?> acilisBildirimi() async {
    final ayrinti = await _eklenti.getNotificationAppLaunchDetails();
    if (ayrinti == null || !ayrinti.didNotificationLaunchApp) return null;
    return ayrinti.notificationResponse;
  }

  // ---- İzinler ----

  Future<bool> bildirimIzniVarMi() async =>
      await _android?.areNotificationsEnabled() ?? false;

  /// Android 13+ bildirim izni penceresini açar.
  Future<bool> bildirimIzniIste() async =>
      await _android?.requestNotificationsPermission() ?? false;

  Future<bool> tamZamanliIzinVarMi() async =>
      await _android?.canScheduleExactNotifications() ?? false;

  /// Android 12+ "Alarmlar ve hatırlatıcılar" ayar ekranını açar.
  Future<bool> tamZamanliIzinIste() async =>
      await _android?.requestExactAlarmsPermission() ?? false;

  // ---- Kurma / iptal ----

  Future<AndroidScheduleMode> _zamanlamaKipi() async =>
      await tamZamanliIzinVarMi()
      ? AndroidScheduleMode.exactAllowWhileIdle
      : AndroidScheduleMode.inexactAllowWhileIdle;

  /// Bildirimdeki erteleme düğmesinin yazısı: "Ertele (10 dakika)".
  static String erteleDugmesiYazisi(int dakika) => 'Ertele ($dakika dakika)';

  NotificationDetails _ayrinti(int ertelemeDakikasi) => NotificationDetails(
    android: AndroidNotificationDetails(
      'ilac_hatirlatma',
      'İlaç hatırlatmaları',
      channelDescription: 'Her gün ilaç alma zamanını hatırlatır.',
      importance: Importance.max,
      priority: Priority.high,
      category: AndroidNotificationCategory.reminder,
      visibility: NotificationVisibility.public,
      icon: 'ic_bildirim',
      enableVibration: true,
      playSound: true,
      actions: [
        AndroidNotificationAction(aldimEylemi, 'Aldım'),
        AndroidNotificationAction(
          erteleEylemi,
          erteleDugmesiYazisi(ertelemeDakikasi),
        ),
      ],
    ),
  );

  static String _yuk(Hatirlatma h, {String? tur}) =>
      jsonEncode({'id': h.id, 'tur': ?tur});

  /// Bildirim bir son kullanma uyarısı mı?
  static bool sktBildirimiMi(String? yuk) {
    if (yuk == null || yuk.isEmpty) return false;
    try {
      return (jsonDecode(yuk) as Map<String, dynamic>)['tur'] ==
          sktBildirimTuru;
    } catch (_) {
      return false;
    }
  }

  /// Son kullanma uyarıları ayrı bir kanalda, düğmesiz gönderilir.
  NotificationDetails _sktAyrinti() => const NotificationDetails(
    android: AndroidNotificationDetails(
      'son_kullanma',
      'Son kullanma uyarıları',
      channelDescription:
          'Hatırlatması kurulu ilacın son kullanma tarihi yaklaşınca ya da '
          'geçince haber verir.',
      importance: Importance.high,
      priority: Priority.high,
      visibility: NotificationVisibility.public,
      icon: 'ic_bildirim',
    ),
  );

  /// Bildirimden gelen yükten hatırlatma numarasını okur.
  static int? yuktenId(String? yuk) {
    if (yuk == null || yuk.isEmpty) return null;
    try {
      return (jsonDecode(yuk) as Map<String, dynamic>)['id'] as int?;
    } catch (_) {
      return null;
    }
  }

  static String bildirimMetni(Hatirlatma h) => h.almaZamaniCumlesi;

  /// Hatırlatmanın günlük bildirimini ve "aldım denmezse" 10 dakika sonraki
  /// tek tekrarını (ayar açıksa) kurar.
  Future<void> kur(Hatirlatma h) async {
    final simdi = _simdi;
    final kip = await _zamanlamaKipi();
    final ayrinti = _ayrinti(await ayarlar.ertelemeDakikasi());
    final alindi = bugunYapildiMi(h.sonAlim, h, simdi);
    final ertelendi = bugunYapildiMi(h.sonErteleme, h, simdi);

    await _eklenti.zonedSchedule(
      id: _bildirimNo(h, _anaBildirim),
      title: 'İlaç zamanı',
      body: bildirimMetni(h),
      scheduledDate: sonrakiZaman(simdi, h.saat, h.dakika, bugunuAtla: alindi),
      notificationDetails: ayrinti,
      androidScheduleMode: kip,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: _yuk(h),
    );
    // Eski sürümün 20. dakika tekrarı kalmasın.
    for (var i = 2; i <= eskiTekrarSayisi; i++) {
      await _eklenti.cancel(id: _bildirimNo(h, i));
    }
    if (await ayarlar.tekrarHatirlatmaAcikMi()) {
      await _eklenti.zonedSchedule(
        id: _bildirimNo(h, 1),
        title: 'İlacınızı aldınız mı?',
        body: '${bildirimMetni(h)} Aldıysanız "Aldım" düğmesine basın.',
        scheduledDate: sonrakiZaman(
          simdi,
          h.saat,
          h.dakika,
          ekDakika: tekrarDakikasi,
          bugunuAtla: alindi || ertelendi,
        ),
        notificationDetails: ayrinti,
        androidScheduleMode: kip,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: _yuk(h),
      );
    } else {
      await _eklenti.cancel(id: _bildirimNo(h, 1));
    }
    await _sktUyarilariniKur(h, simdi, kip);
  }

  /// Kayıtlı kutunun son kullanma tarihinden 30 ve 7 gün önce ve tarih
  /// geçince birer kez bildirim kurar. Uygulama kapalı olsa da gelir.
  Future<void> _sktUyarilariniKur(
    Hatirlatma h,
    tz.TZDateTime simdi,
    AndroidScheduleMode kip,
  ) async {
    for (final tur in _sktBildirimleri) {
      await _eklenti.cancel(id: _bildirimNo(h, tur));
    }
    final skt = h.sonKullanma;
    if (skt == null) return;
    final zamanlar = sktUyariZamanlari(simdi, skt);
    for (final z in zamanlar) {
      final metin = h.sktCumlesi(bugun: z.zaman);
      if (metin == null) continue;
      await _eklenti.zonedSchedule(
        id: _bildirimNo(h, _sktBildirimleri[_sktSirasi(z.kalanGun)]),
        title: z.kalanGun < 0
            ? 'Son kullanma tarihi geçti'
            : 'Son kullanma tarihi yaklaşıyor',
        body: '$metin Yeni kutu aldıysanız karekodunu okutun.',
        scheduledDate: z.zaman,
        notificationDetails: _sktAyrinti(),
        androidScheduleMode: kip,
        payload: _yuk(h, tur: sktBildirimTuru),
      );
    }
  }

  /// Uyarı gününe göre bildirim numarası sırası (30 → 0, 7 → 1, geçti → 2).
  static int _sktSirasi(int kalanGun) {
    final i = sktOncesiUyariGunleri.indexOf(kalanGun);
    return i >= 0 ? i : _sktBildirimleri.length - 1;
  }

  Future<void> iptal(Hatirlatma h) async {
    for (final tur in [
      _anaBildirim,
      for (var i = 1; i <= eskiTekrarSayisi; i++) i,
      _ertelemeBildirimi,
      ..._sktBildirimleri,
    ]) {
      await _eklenti.cancel(id: _bildirimNo(h, tur));
    }
  }

  /// Uygulama açılışında ajandadaki tüm hatırlatmaları yeniden kurar,
  /// ajandada olmayan eski bildirimleri temizler.
  Future<void> hepsiniYenidenKur(Ajanda ajanda) async {
    saatDilimiHazirla();
    try {
      final bekleyenler = await _eklenti.pendingNotificationRequests();
      for (final b in bekleyenler) {
        if (ajanda.bul(b.id ~/ 10) == null) await _eklenti.cancel(id: b.id);
      }
      for (final h in ajanda.sirali) {
        await kur(h);
      }
    } catch (e) {
      debugPrint('Hatırlatmalar yeniden kurulamadı: $e');
    }
  }

  // ---- Aldım / Ertele ----

  /// "Aldım": kaydeder, bugünün bekleyen tekrarlarını iptal eder.
  Future<Hatirlatma?> aldim(int? hatirlatmaId) async {
    final simdi = DateTime.now();
    await depo.alimKaydet(simdi, hatirlatmaId: hatirlatmaId);
    if (hatirlatmaId == null) return null;
    final ajanda = await depo.yukle();
    final h = ajanda.bul(hatirlatmaId)?.kopyala(sonAlim: simdi);
    if (h == null) return null;
    ajanda.guncelle(h);
    await depo.kaydet(ajanda);
    await _eklenti.cancel(id: _bildirimNo(h, _ertelemeBildirimi));
    // Tekrarlar bugünü atlayacak şekilde yeniden kurulur.
    await kur(h);
    return h;
  }

  /// "Ertele": ayarlardaki süre (5, 10 ya da 15 dakika) sonra yeniden
  /// hatırlatır; bugünün diğer
  /// tekrarlarını iptal eder ki bildirimler üst üste binmesin.
  Future<Hatirlatma?> ertele(int? hatirlatmaId) async {
    if (hatirlatmaId == null) return null;
    final ajanda = await depo.yukle();
    final simdi = DateTime.now();
    final h = ajanda.bul(hatirlatmaId)?.kopyala(sonErteleme: simdi);
    if (h == null) return null;
    ajanda.guncelle(h);
    await depo.kaydet(ajanda);
    await kur(h);
    final dakika = await ayarlar.ertelemeDakikasi();
    await _eklenti.zonedSchedule(
      id: _bildirimNo(h, _ertelemeBildirimi),
      title: 'Ertelenen ilaç hatırlatması',
      body: bildirimMetni(h),
      scheduledDate: _simdi.add(Duration(minutes: dakika)),
      notificationDetails: _ayrinti(dakika),
      androidScheduleMode: await _zamanlamaKipi(),
      payload: _yuk(h),
    );
    return h;
  }

  /// Bildirimdeki düğmeye basılınca çağrılır.
  Future<Hatirlatma?> eylemIsle(String? eylem, String? yuk) async {
    final id = yuktenId(yuk);
    switch (eylem) {
      case aldimEylemi:
        return aldim(id);
      case erteleEylemi:
        return ertele(id);
    }
    return null;
  }
}
