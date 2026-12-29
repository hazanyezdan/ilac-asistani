/// Uygulamanın konuşması ve kullanıcıyı dinlemesi (speech_to_text) burada
/// toplanır. Konuşmanın TTS ile mi TalkBack ile mi yapılacağına [Duyurucu]
/// karar verir.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'ayarlar.dart';
import 'duyurucu.dart';

/// Konuşma tanımanın neden bir şey döndürmediği.
enum DinlemeHatasi {
  /// Bir şey duyulmadı ya da anlaşılmadı (sessizlik, gürültü, zaman aşımı).
  duyulamadi,

  /// Tanıyıcı meşgul ya da mikrofon açılamadı (yeniden denendi).
  mesgul,

  /// İnternet yok (çevrimdışı Türkçe paketi yüklü değilse gerekir).
  internet,

  /// Mikrofon izni yok.
  izin,

  /// Konuşma tanıma hizmeti çalışmıyor.
  hizmet,

  /// Telefonda Türkçe konuşma tanıma yok.
  dil,
}

/// Android'in konuşma tanıma hata kodunu [DinlemeHatasi]'na çevirir.
DinlemeHatasi dinlemeHatasiTuru(String? kod) {
  final k = kod ?? '';
  if (k.contains('language')) return DinlemeHatasi.dil;
  return switch (k) {
    'error_network' || 'error_network_timeout' => DinlemeHatasi.internet,
    'error_insufficient_permissions' ||
    'error_permission' => DinlemeHatasi.izin,
    'error_busy' ||
    'error_recognizer_busy' ||
    'error_client' ||
    'error_audio' ||
    'error_audio_error' ||
    'error_listen_failed' => DinlemeHatasi.mesgul,
    'error_server' ||
    'error_server_disconnected' ||
    'error_too_many_requests' ||
    'error_cannot_check_support' ||
    'error_unknown' => DinlemeHatasi.hizmet,
    _ => DinlemeHatasi.duyulamadi,
  };
}

/// Dinleme hatasında kullanıcıya söylenen kısa cümle.
String dinlemeHatasiCumlesi(DinlemeHatasi hata) => switch (hata) {
  DinlemeHatasi.duyulamadi => 'Sizi duyamadım, tekrar dener misiniz?',
  DinlemeHatasi.mesgul => 'Mikrofon meşgul. Biraz sonra tekrar deneyin.',
  DinlemeHatasi.internet =>
    'İnternet bağlantısı yok. Sesli komut için internet gerekiyor.',
  DinlemeHatasi.izin =>
    'Mikrofon izni yok. Telefonun ayarlarından mikrofonu açın.',
  DinlemeHatasi.hizmet =>
    'Konuşma tanıma şu an çalışmıyor. Biraz sonra tekrar deneyin.',
  DinlemeHatasi.dil =>
    'Telefonda Türkçe konuşma tanıma yok. Google uygulamasının ses '
        'ayarlarından Türkçe dilini ekleyin.',
};

class SesServisi {
  /// TalkBack açıkken dinlemeye başlamadan önce beklenen süre: TalkBack'in
  /// "iki kez dokun" sonrası kendi geri bildirimi mikrofona karışmasın.
  static const Duration ekranOkuyucuSonrasiBekleme = Duration(
    milliseconds: 800,
  );

  final FlutterTts _tts = FlutterTts();
  final SpeechToText _stt = SpeechToText();
  late final Duyurucu duyurucu = Duyurucu.uygulama(_tts);

  /// TalkBack ya da başka bir ekran okuyucu açık mı?
  bool get ekranOkuyucuAcik => duyurucu.yol == DuyuruYolu.ekranOkuyucu;

  /// Android'in konuşma tanıyıcısı bir oturum kapandıktan hemen sonra
  /// yenisi açılınca "meşgul" hatası verebilir; arada bu kadar beklenir.
  static const Duration oturumArasiBekleme = Duration(milliseconds: 400);

  /// Konuşma kesilip hemen mikrofon açılacaksa ses motorunun sesi
  /// bırakması için beklenen kısa süre (yoksa tanıyıcı "meşgul" der).
  static const Duration konusmaSonrasiBekleme = Duration(milliseconds: 250);

  /// Hemen tekrar denenince düzelen geçici tanıyıcı hataları.
  static const Set<String> geciciHatalar = {
    'error_busy',
    'error_client',
    'error_recognizer_busy',
    'error_server_disconnected',
    'error_listen_failed',
  };

  String? _sonHata;

  /// Son dinleme bir şey döndürmediyse nedeni.
  DinlemeHatasi? _sonDinlemeHatasi;
  DinlemeHatasi? get sonDinlemeHatasi => _sonDinlemeHatasi;

  /// Son dinleme hatasının söylenecek cümlesi.
  String get dinlemeHatasiMetni =>
      dinlemeHatasiCumlesi(_sonDinlemeHatasi ?? DinlemeHatasi.duyulamadi);

  /// Mikrofon oturumu açık mı (tanıyıcının "dinliyor" bildirimi gelmeden
  /// önce de kapatılabilsin diye kendimiz tutarız).
  bool _oturumAcik = false;
  DateTime _sonOturumBitisi = DateTime.fromMillisecondsSinceEpoch(0);

  bool _turkceTanimaSorunu = false;

  /// Konuşma tanıyıcı "dil desteklenmiyor" dediyse `true`: telefonda Türkçe
  /// konuşma tanıma yüklü/etkin değildir.
  bool get turkceTanimaSorunu => _turkceTanimaSorunu;

  bool _turkceSesHazir = true;

  /// Telefonda Türkçe metin okuma sesi yüklü mü? [hazirla] sonrası geçerli.
  bool get turkceSesHazir => _turkceSesHazir;

  /// Ekranda "Dinliyorum" göstergesi için.
  final ValueNotifier<bool> dinliyor = ValueNotifier(false);

  bool _sttHazir = false;
  bool get sttHazir => _sttHazir;

  bool _konusuyor = false;
  int _konusmaSirasi = 0;
  bool get konusuyor => _konusuyor;

  Completer<String?>? _dinlemeSonucu;
  String _sonDuyulan = '';
  void Function(String metin, bool son)? _sonucIsleyici;

  /// Konuşma hızı (flutter_tts değeri). Değerler `KonusmaHizi`'ndadır.
  double _hiz = KonusmaHizi.normal.oran;
  double get hiz => _hiz;

  Future<void> hazirla() async {
    await _tts.setLanguage('tr-TR');
    await _tts.setSpeechRate(_hiz);
    // speak() konuşma bitene kadar beklesin; böylece sözler üst üste binmez.
    await _tts.awaitSpeakCompletion(true);
    await turkceSesiDenetle();
  }

  /// Konuşma hızını değiştirir; sonraki bütün konuşmalara uygulanır.
  /// (TalkBack açıkken TalkBack kendi hızıyla okur.)
  Future<void> hizAyarla(double hiz) async {
    _hiz = hiz;
    try {
      await _tts.setSpeechRate(hiz);
    } catch (e) {
      debugPrint('Konuşma hızı ayarlanamadı: $e');
    }
  }

  /// Türkçe sesin yüklü olup olmadığını yeniden kontrol eder (kullanıcı
  /// ayarlardan yükleyip geri dönmüş olabilir).
  Future<void> turkceSesiDenetle() async {
    try {
      _turkceSesHazir = turkceSesHazirMi(
        mevcut: await _tts.isLanguageAvailable('tr-TR'),
        yuklu: await _tts.isLanguageInstalled('tr-TR'),
      );
    } catch (e) {
      debugPrint('Türkçe ses denetlenemedi: $e');
    }
  }

  /// Konuşma tanımayı başlatır. Mikrofon izni verilmiş olmalıdır.
  Future<bool> dinlemeyiHazirla() async {
    if (_sttHazir) return true;
    try {
      _sttHazir = await _stt.initialize(onError: _hata, onStatus: _durum);
      // Tanıyıcı tek örnektir ve ikinci kez başlatılınca dinleyicileri
      // değiştirmez; hataların ve durumun bu nesneye gelmesi garanti edilir.
      _stt
        ..errorListener = _hata
        ..statusListener = _durum;
    } catch (e) {
      debugPrint('Konuşma tanıma başlatılamadı: $e');
      _sttHazir = false;
    }
    return _sttHazir;
  }

  void _hata(SpeechRecognitionError hata) {
    _sonHata = hata.errorMsg;
    debugPrint('[ses] tanıma hatası: ${hata.errorMsg}');
    if (hata.errorMsg.contains('language')) _turkceTanimaSorunu = true;
    _oturumBitti();
  }

  void _durum(String durum) {
    if (durum == SpeechToText.doneStatus) _oturumBitti();
  }

  void _oturumBitti() {
    dinliyor.value = false;
    _tamamla(_sonDuyulan.trim().isEmpty ? null : _sonDuyulan);
  }

  void _tamamla(String? sonuc) {
    final c = _dinlemeSonucu;
    if (c != null && !c.isCompleted) c.complete(sonuc);
  }

  Future<void> _oturumuKapat() async {
    _sonucIsleyici = null;
    if (_oturumAcik || _stt.isListening) {
      _oturumAcik = false;
      try {
        await _stt.cancel();
      } catch (e) {
        debugPrint('[ses] mikrofon kapatılamadı: $e');
      }
      _sonOturumBitisi = DateTime.now();
    }
    _tamamla(null);
    dinliyor.value = false;
  }

  Future<void> _dinlemeyeBasla(Duration sure, Duration sessizlik) async {
    // Önceki oturum az önce kapandıysa tanıyıcıya kısa bir ara ver.
    final gecen = DateTime.now().difference(_sonOturumBitisi);
    if (gecen < oturumArasiBekleme) {
      await Future<void>.delayed(oturumArasiBekleme - gecen);
    }
    _sonHata = null;
    _sonDuyulan = '';
    _dinlemeSonucu = Completer<String?>();
    dinliyor.value = true;
    _oturumAcik = true;
    await _stt.listen(
      onResult: (r) => _sonucIsleyici?.call(r.recognizedWords, r.finalResult),
      listenOptions: SpeechListenOptions(
        localeId: 'tr_TR',
        partialResults: true,
        cancelOnError: true,
        listenMode: ListenMode.confirmation,
        listenFor: sure,
        pauseFor: sessizlik,
      ),
    );
  }

  /// Uygulamayı susturur ve dinlemeyi bırakır.
  Future<void> sustur() async {
    _dinlemeNo++;
    try {
      await duyurucu.sustur();
    } catch (e) {
      debugPrint('[ses] susturulamadı: $e');
    }
    await _oturumuKapat();
  }

  /// [sustur] çağrılınca biten dinleme sayacı: dinlerken susturulursa
  /// (başka bir tuşa basıldıysa) yeniden denenmez.
  int _dinlemeNo = 0;

  /// Kullanıcıyı dinler; söylenen cümleyi döner. Bir şey duyulmazsa `null`
  /// döner ve nedeni [sonDinlemeHatasi]'ndadır. Hiçbir hata dışarı atılmaz:
  /// tanıyıcı meşgulse, internet yoksa, izin yoksa uygulama durmaz.
  Future<String?> dinle({Duration sure = const Duration(seconds: 8)}) async {
    _sonDinlemeHatasi = null;
    if (!_sttHazir) {
      _sonDinlemeHatasi = DinlemeHatasi.izin;
      return null;
    }
    final konusuyordu = _konusuyor;
    await sustur();
    final no = ++_dinlemeNo;
    if (ekranOkuyucuAcik) {
      await Future<void>.delayed(ekranOkuyucuSonrasiBekleme);
    } else if (konusuyordu) {
      await Future<void>.delayed(konusmaSonrasiBekleme);
    }
    // Tanıyıcı hemen "meşgul" gibi geçici bir hata verirse ya da mikrofon
    // açılamazsa bir kez daha dene.
    for (var deneme = 0; deneme < 2; deneme++) {
      if (no != _dinlemeNo) return null;
      _sonucIsleyici = (metin, son) {
        _sonDuyulan = metin;
        if (son) _tamamla(metin);
      };
      final baslangic = DateTime.now();
      try {
        await _dinlemeyeBasla(sure, const Duration(seconds: 3));
      } catch (e) {
        // ListenFailedException, PlatformException...: mikrofon açılamadı.
        debugPrint('[ses] mikrofon açılamadı: $e');
        _sonHata = 'error_listen_failed';
        _oturumAcik = false;
        dinliyor.value = false;
        _tamamla(null);
      }
      final sonuc = await _dinlemeSonucu!.future.timeout(
        sure + const Duration(seconds: 4),
        onTimeout: () => _sonDuyulan.isEmpty ? null : _sonDuyulan,
      );
      await _oturumuKapat();
      if (sonuc != null && sonuc.trim().isNotEmpty) {
        debugPrint('[ses] duyulan: "$sonuc"');
        return sonuc;
      }
      final hizliGeciciHata =
          geciciHatalar.contains(_sonHata) &&
          DateTime.now().difference(baslangic) < const Duration(seconds: 2);
      if (!hizliGeciciHata || no != _dinlemeNo) break;
      debugPrint('[ses] geçici hata ($_sonHata), yeniden dinleniyor');
      await Future<void>.delayed(const Duration(milliseconds: 600));
    }
    _sonDinlemeHatasi = _sonHata == null
        ? DinlemeHatasi.duyulamadi
        : dinlemeHatasiTuru(_sonHata);
    debugPrint('[ses] bir şey duyulmadı (son hata: $_sonHata)');
    return null;
  }

  /// Metni sesli söyler ve bitene kadar bekler.
  ///
  /// TalkBack açıksa duyuru TalkBack'e verilir. Konuşurken mikrofon
  /// açılmaz: mikrofon yalnızca [dinle] çağrılınca (kullanıcı "Sesli komut
  /// ver" düğmesine basınca) açılır.
  Future<void> soyle(String metin) async {
    await sustur();
    // Bu konuşma araya giren yeni bir konuşmayla kesilirse, bittiğinde
    // "konuşmuyor" bilgisini yalnızca en son başlayan konuşma verir; yoksa
    // ikinci konuşma sürerken kamera kod okumaya ve bip çalmaya başlardı.
    final sira = ++_konusmaSirasi;
    _konusuyor = true;
    try {
      await duyurucu.duyur(metin);
    } finally {
      if (sira == _konusmaSirasi) _konusuyor = false;
    }
  }
}
