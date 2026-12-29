import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

import 'ajanda.dart';
import 'ayarlar.dart';
import 'ayarlar_sayfasi.dart';
import 'bip.dart';
import 'cihaz.dart';
import 'dokunarak_dinle.dart';
import 'dugmeler.dart';
import 'hatirlatma_kur_sayfasi.dart';
import 'hatirlatma_servisi.dart';
import 'hatirlatmalarim_sayfasi.dart';
import 'ilac_veritabani.dart';
import 'karekod.dart';
import 'menu_sayfasi.dart';
import 'not_sayfasi.dart';
import 'rehber.dart';
import 'komutlar.dart';
import 'saat_ayristir.dart';
import 'ses.dart';
import 'tema.dart';
import 'hata_yakalayici.dart';
import 'is_yoneticisi.dart';
import 'titresim.dart';
import 'turkce.dart';
import 'yazi_eslestirme.dart';
import 'yardim.dart';
import 'yazi_okuyucu.dart';

void main() {
  // Yakalanmamış hiçbir hata uygulamayı durdurmaz ve kırmızı hata ekranı
  // göstermez; kullanıcıya "Bir sorun oldu, tekrar deneyin." denir.
  HataYakalayici.baslat(const IlacAsistaniApp());
}

class IlacAsistaniApp extends StatefulWidget {
  const IlacAsistaniApp({super.key});

  @override
  State<IlacAsistaniApp> createState() => _IlacAsistaniAppState();
}

class _IlacAsistaniAppState extends State<IlacAsistaniApp>
    with WidgetsBindingObserver {
  final AyarlarModeli _ayarlar = AyarlarModeli();
  late final DokunarakDinle _dokunma = DokunarakDinle(
    ayarAcik: () => _ayarlar.dokunarakDinle,
    ekranOkuyucuAcik: () => WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .accessibleNavigation,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Renkler.palet = _paletSec(_ayarlar.renkTemasi);
    _ayarlar.addListener(_ayarDegisti);
    unawaited(_ayarlar.yukle());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ayarlar.removeListener(_ayarDegisti);
    super.dispose();
  }

  static RenkPaleti _paletSec(RenkTemasi t) => switch (t) {
    RenkTemasi.siyahUzerineBeyaz => siyahUzerineBeyazPalet,
    RenkTemasi.siyahUzerineSari => siyahUzerineSariPalet,
  };

  void _ayarDegisti() {
    final palet = _paletSec(_ayarlar.renkTemasi);
    if (!identical(palet, Renkler.palet)) {
      Renkler.palet = palet;
      _hepsiniYenidenCiz();
    }
    if (mounted) setState(() {});
  }

  /// TalkBack açılıp kapanınca "Dokunarak dinle" kendiliğinden devre dışı
  /// kalır ya da yeniden çalışır; seçili tuş unutulur.
  @override
  void didChangeAccessibilityFeatures() {
    _dokunma.secici.temizle();
    _hepsiniYenidenCiz();
    if (mounted) setState(() {});
  }

  /// Renkler sabit (const) olarak kurulmuş parçalarda da değişsin diye bütün
  /// ekran yeniden çizilir.
  void _hepsiniYenidenCiz() {
    void isaretle(Element e) {
      e.markNeedsBuild();
      e.visitChildren(isaretle);
    }

    WidgetsBinding.instance.rootElement?.visitChildren(isaretle);
  }

  @override
  Widget build(BuildContext context) {
    return AyarKapsami(
      notifier: _ayarlar,
      child: DokunarakDinleKapsami(
        denetleyici: _dokunma,
        child: MaterialApp(
          title: 'İlaç Asistanı',
          debugShowCheckedModeBanner: false,
          // Az gören kullanıcılar için yüksek kontrastlı koyu tema
          // (lib/tema.dart); renkler Ayarlar'dan seçilir.
          theme: uygulamaTemasi(),
          // Uygulamanın kendi yazı boyutu, telefonun ayarının üzerine eklenir.
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            return MediaQuery(
              data: mq.copyWith(
                textScaler: CarpanliYaziOlcegi(
                  mq.textScaler,
                  _ayarlar.yaziBoyutu.carpan,
                ),
              ),
              child: child!,
            );
          },
          home: const TaramaEkrani(),
        ),
      ),
    );
  }
}

/// Son okunan ilaç: hatırlatma kurarken kullanılır.
/// [skt]: karekoddaki son kullanma tarihi (varsa).
class TaramaEkrani extends StatefulWidget {
  const TaramaEkrani({super.key});

  @override
  State<TaramaEkrani> createState() => TaramaEkraniState();
}

class TaramaEkraniState extends State<TaramaEkrani>
    with WidgetsBindingObserver {
  /// Aynı kod bu süre içinde tekrar okunursa yeniden söylenmez.
  static const _tekrarBeklemeSuresi = Duration(seconds: 5);

  static const _mikrofonAyarAnlatimi =
      'Sesli komutları kullanmak için telefonun Ayarlar, Uygulamalar, '
      'İlaç Asistanı, İzinler bölümünden mikrofonu açabilirsiniz.';
  static const _kameraAyarAnlatimi =
      'Telefonun Ayarlar, Uygulamalar, İlaç Asistanı, İzinler bölümünden '
      'kamerayı açabilirsiniz.';
  static const _yardimMetni =
      'Şunları söyleyebilirsiniz: tekrar söyle. Aldım. Ertele. '
      'Ajandamı oku. Hepsini oku. Dokuzdaki hatırlatmayı sil. Geri al. '
      'Dokuzdaki hatırlatmaya not ekle. Başka ilaç ekle. Okuttuğum '
      'ilaçların hepsi için dokuzda hatırlat. Bugün ilacımı aldım mı. '
      'Feneri aç. Feneri kapat. Daha yavaş konuş. Titreşimi kapat. '
      'Tekrar hatırlatmayı kapat. Ayarları aç. Menüyü aç. Sus. '
      'Bip sesini kapat. Bip sesini aç. '
      'Bir ilaç okuttuktan sonra, her gün saat dokuzda hatırlat da '
      'diyebilirsiniz.';

  // Kamera, izin verildikten sonra elle başlatılır.
  final MobileScannerController _kamera = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    autoStart: false,
  );
  final SesServisi _ses = SesServisi();
  final AjandaDeposu _depo = AjandaDeposu();
  late final HatirlatmaServisi _servis = HatirlatmaServisi(depo: _depo);
  final AyarDeposu _ayarlar = AyarDeposu();

  /// Kullanıcının ayarları (konuşma hızı, titreşim, erteleme süresi...).
  late AyarlarModeli _model;
  DokunarakDinle? _dokunma;
  late final Titresim _titresim = Titresim(acikMi: () => _model.titresimAcik);

  // Bip ile yönlendirme ve "kod bulunamadı" ipucu.
  bool _bipAcik = true;

  /// Ekranın her yerine iki kez dokununca dinlensin mi? (Varsayılan kapalı.)
  bool _ikiKezDokunma = false;
  Duration? _bipAraligi;
  DateTime _sonAlgilama = DateTime.fromMillisecondsSinceEpoch(0);
  Timer? _bipZamanlayici;
  final AramaIpucu _aramaIpucu = AramaIpucu();
  Timer? _ipucuZamanlayici;

  bool _onPlanda = true;

  // Karekod bulunamazsa kutu yazısından okuma (10 saniye sonra).
  final KutuYazisiOkuyucu _yaziOkuyucu = KutuYazisiOkuyucu();
  final AramaIpucu _yaziOkumaZamani = AramaIpucu(
    ilkBekleme: const Duration(seconds: 10),
    sonrakiBekleme: const Duration(seconds: 20),
  );

  /// Bildirime dokunulma zamanı: doğru ilaç kontrolü 2 saat geçerlidir.
  DateTime _sonBildirimZamani = DateTime.fromMillisecondsSinceEpoch(0);

  IlacVeritabani _ilaclar = IlacVeritabani({});
  Ajanda _ajanda = Ajanda();

  String _durum = 'İlacın karekodunu kameraya tutun.';
  String? _sonKod;
  DateTime _sonOkumaZamani = DateTime.fromMillisecondsSinceEpoch(0);
  OkunanIlac? _sonOkunanIlac;

  /// Son okutulan ilaçlar ("okuttuğum ilaçların hepsi için dokuzda
  /// hatırlat" sesli komutu için). Hatırlatma kurulunca boşaltılır.
  final List<({OkunanIlac ilac, DateTime zaman})> _sonOkunanlar = [];
  static const Duration _sonOkunanSuresi = Duration(minutes: 10);

  /// Birden fazla ilaca tek seferde hatırlatma kurarken bekleyen liste.
  HatirlatmaTaslagi? _taslak;

  /// "Başka ilaç ekle"den sonra kameradan yeni kutu bekleniyor mu?
  bool _eklemeBekleniyor = false;

  /// Ekleme sesli komutla başladıysa okutulan kutu eklenince Hatırlatma kur
  /// ekranı açılmaz; saat yine sesle söylenebilir.
  bool _eklemeSesle = false;

  /// Bildirime dokunularak açılan hatırlatmanın numarası ("aldım" için).
  int? _sonBildirimId;

  /// Bildirime dokunulduysa ekranda büyük "Aldım" ve "Ertele" düğmeleri
  /// gösterilir; bu, o hatırlatmadır.
  Hatirlatma? _bekleyenHatirlatma;

  /// Durum kutusu, yazı sığmazsa kendi içinde kaydırılır.
  final ScrollController _durumKaydirma = ScrollController();

  /// Ana ekranın durumu (ajanda, bekleyen hatırlatma...) her değiştiğinde
  /// artar; üstte açık olan Hatırlatmalarım ekranları buna göre yenilenir.
  final ValueNotifier<int> _degisti = ValueNotifier(0);

  /// Silme gibi bir işlemden sonra kısa süre "Geri al" sunulur.
  static const geriAlmaSuresi = Duration(seconds: 30);
  final ValueNotifier<String?> _geriAlinabilir = ValueNotifier(null);
  Future<void> Function()? _geriAlmaIslemi;
  Timer? _geriAlmaZamanlayici;

  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    _degisti.value++;
  }

  /// Uygulamanın durumu (tarıyor, konuşuyor, dinliyor, soru bekliyor,
  /// ekran açık) ve süren iş tek yerden yönetilir: aynı anda tek iş çalışır.
  /// Tuşa basılınca süren konuşma/dinleme/soru düzgünce kesilir; ekran
  /// açıkken gelen istek sıraya girer; kamera okuması meşgulken yok sayılır.
  late final IsYoneticisi _isler = IsYoneticisi(
    kes: _kes,
    hataBildir: HataYakalayici.bildir,
  );

  /// Açılış bitmediyse ya da bir iş sürüyorsa kamera yeni kodları yok sayar.
  bool get _mesgul => !_acilisBitti || _isler.mesgul;

  /// Ekrandaki Evet/Hayır penceresi açıksa, onu kapatmak için.
  NavigatorState? _onayPenceresi;

  /// "Sesli komut ver" ile başlatılan sesli akış sürüyor mu?
  bool _sesliAkis = false;
  bool _kameraIzniVar = false;
  bool _mikrofonVar = false;

  /// Kamera izni ya da kameranın açılması kullanıcı "Kamerayı aç" düğmesine
  /// basınca istenir.
  bool _kameraAciliyor = false;
  bool _izinUyarisiSoylendi = false;

  /// Açılış bitti mi? İzin pencereleri de uygulamayı "geri dönmüş" gibi
  /// gösterdiği için o sırada yeniden kontrol yapılmaz.
  bool _acilisBitti = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    HataYakalayici.soyleyici = _hataSoyle;
    unawaited(() async {
      await _isler.calistir('açılış', _baslat, tur: IsTuru.arkaPlan);
      // İlk açılış rehberi açılıştan sonra kendi işi olarak açılır; rehber
      // açıkken uygulama meşgul sayılır.
      if (_rehberAcilacak && mounted) {
        _rehberAcilacak = false;
        await _isler.calistir('rehber', _rehberiGoster);
      }
    }());
  }

  bool _rehberAcilacak = false;

  /// Beklenmedik bir hata kısa bir cümleyle söylenir. Bir iş sırasında
  /// olduysa o işin içinde söylenir; değilse uygulama boştaysa söylenir.
  Future<void> _hataSoyle(String metin) async {
    if (!mounted) return;
    await _isler.calistir('hata', () async {
      _titret(TitresimDeseni.uyari);
      await _konus(metin);
    }, tur: IsTuru.arkaPlan);
  }

  /// Süren işi durdurur: konuşma susar, mikrofon kapanır, açık Evet/Hayır
  /// penceresi kapanır.
  Future<void> _kes() async {
    _bipleriDurdur();
    final pencere = _onayPenceresi;
    _onayPenceresi = null;
    if (pencere != null && pencere.mounted) pencere.pop(false);
    await _ses.sustur();
  }

  /// İş iptal edildiyse titreşmez.
  void _titret(TitresimDeseni desen) {
    if (_isler.iptalEdildi) return;
    unawaited(_titresim.titret(desen));
  }

  /// Ekrandaki bir tuşun işi.
  VoidCallback _tus(String ad, Future<void> Function() is_) =>
      () => unawaited(_isler.calistir(ad, is_));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _model = AyarKapsami.of(context);
    final d = DokunarakDinleKapsami.oku(context);
    if (d != null && !identical(d, _dokunma)) {
      _dokunma = d
        ..soyleyici = _ses.soyle
        ..susturucu = _ses.sustur;
    }
  }

  @override
  void dispose() {
    final d = _dokunma;
    if (d != null) {
      d.soyleyici = null;
      d.susturucu = null;
    }
    WidgetsBinding.instance.removeObserver(this);
    if (HataYakalayici.soyleyici == _hataSoyle) {
      HataYakalayici.soyleyici = null;
    }
    _bipleriDurdur();
    _ipucuZamanlayici?.cancel();
    _geriAlmaZamanlayici?.cancel();
    unawaited(_yaziOkuyucu.kapat());
    unawaited(_ses.sustur());
    unawaited(_kamera.dispose());
    _durumKaydirma.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final durum = state;
    _onPlanda = durum == AppLifecycleState.resumed;
    if (!_onPlanda) _bipleriDurdur();
    // Uygulama arka plana atıldı: süren konuşma, dinleme ya da soru iptal
    // edilir (mikrofon kapanır). Geri açılınca kendiliğinden konuşmaz.
    // İzin pencereleri ve ayar ekranları açıkken iş iptal edilmez.
    if (durum == AppLifecycleState.paused) {
      unawaited(_isler.arkaPlanaGecti());
    }
    if (durum != AppLifecycleState.resumed || !_acilisBitti) return;
    // Kullanıcı ses ayarlarından Türkçe sesi yüklemiş olabilir.
    unawaited(() async {
      await _ses.turkceSesiDenetle();
      if (mounted) setState(() {});
    }());
    // Kullanıcı ayarlardan izin vermiş ya da bildirim düğmesine basmış olabilir.
    // Tam zamanlı alarm izni yeni verildiyse bildirimler tam saate göre
    // yeniden kurulur.
    unawaited(() async {
      await _ajandayiTazele();
      await _servis.hepsiniYenidenKur(_ajanda);
    }());
    if (!_kameraIzniVar) {
      unawaited(() async {
        if (await Permission.camera.isGranted) await _kamerayiAc();
      }());
    }
    if (!_mikrofonVar) {
      unawaited(() async {
        if (await Permission.microphone.isGranted) {
          _mikrofonVar = await _ses.dinlemeyiHazirla();
        }
      }());
    }
  }

  // ---------------------------------------------------------------------
  // Açılış ve izinler
  // ---------------------------------------------------------------------

  /// Açılış: uygulama soru sormaz, izin istemez ve mikrofonu açmaz.
  /// İzinler daha önce verildiyse kamera ve konuşma tanıma sessizce
  /// hazırlanır; verilmediyse ekranda "Kamerayı aç" düğmesi durur, mikrofon
  /// izni de "Sesli komut ver"e ilk basışta istenir.
  Future<void> _baslat() async {
    await _ses.hazirla();
    await _model.yukle();
    await _ses.hizAyarla(_model.konusmaHizi.oran);
    _bipAcik = await _ayarlar.bipAcikMi();
    _ikiKezDokunma = await _ayarlar.ikiKezDokunmaAcikMi();
    _ilaclar = await IlacVeritabani.yukle();
    _ajanda = await _depo.yukle();
    try {
      await _servis.baslat(bildirimeDokunuldu: _bildirimeDokunuldu);
      await _servis.hepsiniYenidenKur(_ajanda);
    } catch (e) {
      debugPrint('Bildirimler başlatılamadı: $e');
    }
    if (mounted) setState(() {});

    if (await Permission.camera.isGranted) await _kamerayiAc();
    if (await Permission.microphone.isGranted) {
      _mikrofonVar = await _ses.dinlemeyiHazirla();
    }

    final acilis = await _servis.acilisBildirimi();
    _acilisBitti = true;
    _isler.hazirlandi();
    _aramaIpucu.sifirla(DateTime.now());
    _yaziOkumaZamani.sifirla(DateTime.now());
    _ipucuZamanlayici = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _ipucuKontrol(),
    );
    if (acilis != null) {
      // Bildirimle açıldıysa önce hatırlatma okunur; rehber bir sonraki
      // açılışa kalır.
      await _bildirimYaniti(acilis);
    } else if (!_model.rehberGoruldu) {
      _rehberAcilacak = true;
    } else {
      await _konus('İlaç Asistanı hazır.');
    }
  }

  /// İlk kullanım rehberi. İlk açılışta bir kez kendiliğinden açılır;
  /// bitirilince ya da atlanınca bir daha kendiliğinden açılmaz. Ayarlar
  /// ekranından tekrar açılabilir.
  Future<void> _rehberiGoster() async {
    if (!mounted) return;
    await _mesgulken(() async {
      final bitti = await _ekranAc<bool>(
        (_) => RehberSayfasi(soyle: _ses.soyle),
      );
      await _model.rehberGorulduAyarla(true);
      await _konus(
        bitti == true
            ? 'Rehber bitti. İlaç Asistanı hazır.'
            : 'Rehber kapatıldı. Menüdeki Ayarlar ekranından tekrar '
                  'açabilirsiniz.',
      );
    });
  }

  /// Mikrofon iznini ister. Yalnızca kullanıcı "Sesli komut ver" düğmesine
  /// bastığında çağrılır.
  Future<void> _mikrofonIzniniAl() async {
    var durum = await Permission.microphone.status;
    if (!durum.isGranted && !durum.isPermanentlyDenied) {
      await _konus(
        'Mikrofon izni gerekiyor. Açılan pencerede Uygulamayı kullanırken '
        'düğmesine dokunun.',
      );
      durum = await _isler.ekranda(Permission.microphone.request);
    }
    if (!durum.isGranted) {
      await _konus('Mikrofon izni verilmedi. $_mikrofonAyarAnlatimi');
      return;
    }
    _mikrofonVar = await _ses.dinlemeyiHazirla();
    if (!_mikrofonVar) {
      await _konus(
        'Bu telefonda konuşma tanıma hizmeti bulunamadı. Google uygulamasının '
        'yüklü ve güncel olduğundan emin olun.',
      );
    }
  }

  /// "Kamerayı aç" düğmesine (ya da "kamera izni" komutuna) basılınca:
  /// izin yoksa izin penceresini açar, varsa kamerayı başlatır.
  Future<void> _kameraIzniniAl() async {
    if (_kameraAciliyor) return;
    _kameraAciliyor = true;
    try {
      var durum = await Permission.camera.status;
      if (durum.isGranted) {
        await _kamerayiAc();
        await _konus('Kamera açıldı. Karekodu kameraya tutun.');
        return;
      }
      if (durum.isPermanentlyDenied) {
        await _konus(
          'Kamera izni kapalı. Telefon ayarlarını açıyorum: İzinler '
          'bölümünden kamerayı açıp geri dönün.',
        );
        await _isler.ekranda(openAppSettings);
        return;
      }
      await _konus(
        'Açılan pencerede Uygulamayı kullanırken düğmesine dokunun.',
      );
      durum = await _isler.ekranda(Permission.camera.request);
      if (durum.isGranted) {
        await _kamerayiAc();
        await _konus('Kamera açıldı. Karekodu kameraya tutun.');
      } else {
        await _konus('Kamera izni verilmedi. $_kameraAyarAnlatimi');
      }
    } finally {
      _kameraAciliyor = false;
    }
  }

  Future<void> _kamerayiAc() async {
    if (_kameraIzniVar) return;
    // Denetleyici ancak MobileScanner ekrana konduktan (ona bağlandıktan)
    // sonra başlatılabilir; bu yüzden önce kamera alanı gösterilir.
    if (mounted) setState(() => _kameraIzniVar = true);
    try {
      await _kamera.start();
    } catch (e) {
      debugPrint('Kamera açılamadı: $e');
      if (mounted) setState(() => _kameraIzniVar = false);
    }
  }

  /// Hatırlatma kurmadan önce bildirim ve tam zamanlı alarm izinlerini
  /// sesli açıklayarak ister. Tam zamanlı izin yoksa uyarı metni döner.
  Future<String> _bildirimIzinleriniAl() async {
    if (!await _servis.bildirimIzniVarMi()) {
      await _konus(
        'Bildirim izni gerekiyor. Açılan pencerede İzin ver düğmesine '
        'dokunun.',
      );
      await _isler.ekranda(_servis.bildirimIzniIste);
      if (!await _servis.bildirimIzniVarMi()) {
        return ' Ancak bildirim izni verilmediği için hatırlatma gelmeyecek. '
            'Telefonun Ayarlar, Uygulamalar, İlaç Asistanı, Bildirimler '
            'bölümünden izni açabilirsiniz.';
      }
    }
    if (!await _servis.tamZamanliIzinVarMi()) {
      await _konus(
        'Tam saatinde hatırlatmak için alarm izni gerekiyor. Açılan ekranda '
        'anahtarı açıp geri dönün.',
      );
      await _isler.ekranda(_servis.tamZamanliIzinIste);
      if (!await _servis.tamZamanliIzinVarMi()) {
        return ' Tam saat izni olmadığı için hatırlatma birkaç dakika '
            'gecikebilir.';
      }
    }
    return '';
  }

  // ---------------------------------------------------------------------
  // Konuşma yardımcıları
  // ---------------------------------------------------------------------

  /// Metni ekrana yazar ve söyler. Konuşurken mikrofon açılmaz.
  Future<void> _konus(String metin) async {
    // İptal edilen iş (ör. araya tuş girdi) artık konuşmaz.
    if (_isler.iptalEdildi) return;
    _isler.durumBildir(UygulamaDurumu.konusuyor);
    if (mounted) setState(() => _durum = metin);
    await _ses.soyle(metin);
  }

  /// Uygulamanın kendi ekranlarından birini açar. Ekran açıkken süren iş
  /// kesilmez; gelen istekler ekran kapanınca çalışır.
  Future<T?> _ekranAc<T>(WidgetBuilder ekran) async {
    if (!mounted) return null;
    final gezgin = Navigator.of(context);
    return _isler.ekranda(
      () => gezgin.push<T>(MaterialPageRoute(builder: ekran)),
    );
  }

  /// Dinleme bir şey döndürmediyse nedeni kısa bir cümleyle söylenir.
  /// Sessizlik ya da anlaşılmayan cevap dışındaki hatalarda (internet, izin,
  /// meşgul...) akışın geri kalanı sessizce biter.
  Future<void> _dinlemeHatasiniSoyle({bool sessizlikteSoyle = true}) async {
    final hata = _ses.sonDinlemeHatasi ?? DinlemeHatasi.duyulamadi;
    if (hata == DinlemeHatasi.duyulamadi && !sessizlikteSoyle) return;
    _titret(TitresimDeseni.uyari);
    await _konus(dinlemeHatasiCumlesi(hata));
    if (hata != DinlemeHatasi.duyulamadi) _isler.buIsiBitir();
  }

  /// Soruyu sorar ve cevabı dinler. Yalnızca kullanıcının "Sesli komut ver"
  /// ile başlattığı sesli akışlarda (ör. "hatırlatma kur" deyip saati
  /// söylemeyince) kullanılır; uygulama kendiliğinden soru sormaz.
  Future<String?> _sorVeDinle(String soru) async {
    if (_isler.iptalEdildi) return null;
    await _konus(soru);
    if (!_mikrofonVar || _isler.iptalEdildi) return null;
    _isler.durumBildir(UygulamaDurumu.soruBekliyor);
    final cevap = await _ses.dinle();
    if (_isler.iptalEdildi) return null;
    if (cevap == null) {
      // Sessizlikte akış kendi sorusunu tekrarlar; internet, izin gibi
      // hatalarda nedeni söylenir ve akış biter.
      await _dinlemeHatasiniSoyle(sessizlikteSoyle: false);
    }
    return cevap;
  }

  /// Evet/hayır sorusu. Anlaşılmazsa bir kez daha sorar.
  Future<({Yanit yanit, String metin})> _evetHayirSor(String soru) async {
    var metin = '';
    for (var deneme = 0; deneme < 2; deneme++) {
      metin =
          await _sorVeDinle(
            deneme == 0 ? soru : 'Anlayamadım. Lütfen evet ya da hayır deyin.',
          ) ??
          '';
      final yanit = yanitiAnla(metin);
      if (yanit != Yanit.belirsiz) return (yanit: yanit, metin: metin);
      // Cevapta saat varsa (ör. "akşam dokuzda") bu da bir cevaptır.
      if (saatiAyikla(metin) != null) {
        return (yanit: Yanit.belirsiz, metin: metin);
      }
    }
    return (yanit: Yanit.belirsiz, metin: metin);
  }

  /// Onay alır. [sesle] `true` ise (kullanıcı sesli komutla başlattıysa)
  /// sesle sorar; değilse ekranda büyük "Evet / Hayır" penceresi açar ve
  /// mikrofonu açmaz.
  Future<bool> _onayAl(String soru, {bool sesle = false}) async {
    if (sesle && _mikrofonVar) {
      return (await _evetHayirSor(soru)).yanit == Yanit.evet;
    }
    if (!mounted || _isler.iptalEdildi) return false;
    unawaited(_konus(soru));
    _isler.durumBildir(UygulamaDurumu.soruBekliyor);
    _onayPenceresi = Navigator.of(context, rootNavigator: true);
    final sonuc = await showDialog<bool>(
      context: context,
      // İki büyük tuş: Hayır solda, Evet sağda (her onayda aynı yerde).
      builder: (context) => AlertDialog(
        content: Text(
          soru,
          style: TextStyle(
            fontSize: YaziBoyutu.buyuk,
            fontWeight: FontWeight.bold,
            color: Renkler.yazi,
          ),
        ),
        actions: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (yazi, deger, simge) in [
                  ('Hayır', false, Icons.close),
                  ('Evet', true, Icons.check),
                ]) ...[
                  if (deger) const SizedBox(width: 12),
                  Expanded(
                    child: BuyukDugme(
                      yazi: yazi,
                      ipucu: soru,
                      simge: simge,
                      kompakt: true,
                      onPressed: () => Navigator.pop(context, deger),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
    _onayPenceresi = null;
    await _ses.sustur();
    // Pencere araya giren bir tuşla kapandıysa "hayır" sayılır ve iş
    // sessizce biter.
    return sonuc ?? false;
  }

  /// Bir akışı iş olarak çalıştırır (bir işin içinden çağrılırsa hemen
  /// çalışır).
  Future<void> _mesgulken(Future<void> Function() is_, {String ad = 'iş'}) =>
      _isler.calistir(ad, is_);

  // ---------------------------------------------------------------------
  // Karekod okuma
  // ---------------------------------------------------------------------

  Future<void> _kodOkundu(BarcodeCapture yakalama) async {
    if (yakalama.barcodes.isEmpty) return;
    final simdi = DateTime.now();
    _aramaIpucu.sifirla(simdi);
    final okunanlar = yakalama.barcodes
        .where((b) => (b.rawValue ?? '').isNotEmpty)
        .toList();
    if (okunanlar.isEmpty) {
      // Kod görüldü ama çözülemedi: bip sesleriyle yönlendir.
      _yonlendir(yakalama.barcodes.first, yakalama.size, simdi);
      return;
    }
    _bipleriDurdur();

    // Konuşurken, dinlerken, soru beklerken ya da bir ekran açıkken
    // okunan kod yok sayılır: kullanıcının sözü kesilmez.
    if (_mesgul || _ses.konusuyor || _ses.dinliyor.value) return;
    final ham = okunanlar.first.rawValue!;
    if (ham == _sonKod &&
        simdi.difference(_sonOkumaZamani) < _tekrarBeklemeSuresi) {
      return;
    }
    _yaziOkumaZamani.sifirla(simdi);
    await _isler.calistir(
      'kod okundu',
      () => _ilaciTanit(ham),
      tur: IsTuru.arkaPlan,
    );
  }

  /// Bildirime dokunulduktan sonraki 2 saat içinde o hatırlatma geçerlidir.
  int? get _gecerliBildirimId =>
      DateTime.now().difference(_sonBildirimZamani) < const Duration(hours: 2)
      ? _sonBildirimId
      : null;

  /// Okunan kodu tanıtır: ilacın adı, son kullanma tarihi ve hatırlatma
  /// saatindeyse doğru ilaç mı.
  Future<void> _ilaciTanit(String ham) async {
    _sonKod = ham;
    _sonOkumaZamani = DateTime.now();

    final ilac = karekoduCoz(ham);
    final barkod = ilac?.gtin ?? rakamliBarkod(ham);
    final ad = _ilaclar.ad(barkod);
    OkunanIlac? okunan;
    if (barkod != null && (ilac != null || ad != null)) {
      okunan = (gtin: barkod, ad: ad, skt: ilac?.sonKullanma);
      _sonOkunanIlac = okunan;
      _sonOkunanlar
        ..removeWhere((o) => o.ilac.gtin == barkod)
        ..add((ilac: okunan, zaman: DateTime.now()));
      if (_sonOkunanlar.length > HatirlatmaTaslagi.enFazla) {
        _sonOkunanlar.removeAt(0);
      }
    }
    // Hatırlatması kurulu bir ilacın yeni kutusu okutulduysa, son kullanma
    // uyarıları yeni kutunun tarihine göre kurulsun.
    final skt = ilac?.sonKullanma;
    if (barkod != null && skt != null) {
      final degisenler = _ajanda.sktGuncelle(barkod, skt);
      if (degisenler.isNotEmpty) {
        await _depo.kaydet(_ajanda);
        for (final h in degisenler) {
          try {
            await _servis.kur(h);
          } catch (e) {
            debugPrint('Son kullanma uyarısı kurulamadı: $e');
          }
        }
      }
    }

    var metin = sesliMetinHazirla(
      ham,
      ilacAdi: ad == null ? null : kisaAd(ad),
      adListedeYok: ad == null,
    );
    // "Başka ilaç ekle" bekleniyorsa okutulan kutu listeye eklenir.
    final taslak = _taslak;
    if (_eklemeBekleniyor && taslak != null) {
      await _taslagaEkle(taslak, okunan, metin, ilac?.sonKullanma);
      return;
    }
    final kontrol = _ajanda.ilacKontrolu(
      barkod,
      DateTime.now(),
      bildirimId: _gecerliBildirimId,
    );
    if (kontrol != null) metin += ' ${Ajanda.ilacKontrolCumlesi(kontrol)}';

    // Kısa "okundu" titreşimi; ardından uyarı (yanlış kutu, son kullanma)
    // ya da başarı (doğru ilaç) deseni.
    if (_isler.iptalEdildi) return;
    unawaited(
      _titresim.okundu(
        sonuc: okumaSonucuDeseni(
          sonKullanma: ilac?.sonKullanma,
          dogruIlac: kontrol?.dogru,
        ),
      ),
    );
    // Yalnızca ilacın adı ve son kullanma tarihi okunur; ardından soru
    // sorulmaz ve mikrofon açılmaz. Hatırlatma "Hatırlatma kur" düğmesiyle
    // kurulur.
    await _konus(metin);
  }

  // ---------------------------------------------------------------------
  // Bip ile yönlendirme ve "kod bulunamadı" ipucu
  // ---------------------------------------------------------------------

  bool get _bosta =>
      _onPlanda && !_mesgul && !_ses.konusuyor && !_ses.dinliyor.value;

  void _yonlendir(Barcode kod, Size goruntu, DateTime simdi) {
    _bipAraligi =
        bipAraligi(kod.corners, goruntu) ?? const Duration(milliseconds: 600);
    _sonAlgilama = simdi;
    if (_bipZamanlayici == null) _bipCal();
  }

  /// Kod görülmeye devam ettiği sürece, hesaplanan aralıkla bip çalar.
  /// Konuşurken ya da dinlerken çalmaz (mikrofon bip sesini duymasın).
  void _bipCal() {
    final aralik = _bipAraligi;
    final guncel =
        DateTime.now().difference(_sonAlgilama) <
        const Duration(milliseconds: 800);
    if (!_bipAcik || aralik == null || !guncel || !_bosta) {
      _bipZamanlayici = null;
      return;
    }
    unawaited(Cihaz.bip());
    _bipZamanlayici = Timer(aralik, _bipCal);
  }

  void _bipleriDurdur() {
    _bipZamanlayici?.cancel();
    _bipZamanlayici = null;
    _bipAraligi = null;
  }

  Future<void> _bipAyarla(bool acik) async {
    await _ayarlar.bipAyarla(acik);
    if (!acik) _bipleriDurdur();
    if (mounted) setState(() => _bipAcik = acik);
    await _konus(acik ? 'Bip sesi açıldı.' : 'Bip sesi kapatıldı.');
  }

  /// Saniyede bir çalışır: 10 saniye karekod okunamazsa kutu yazısını
  /// okumayı dener; 15 saniye kod bulunamazsa "Kutuyu biraz uzaklaştırın",
  /// 30 saniye sonra da "Kutuyu çevirin, kod diğer yüzde olabilir" der.
  void _ipucuKontrol() {
    final simdi = DateTime.now();
    if (!_kameraIzniVar || !_bosta) {
      _aramaIpucu.mesgulOldu(simdi);
      _yaziOkumaZamani.mesgulOldu(simdi);
      return;
    }
    if (_yaziOkumaZamani.ipucuVerilsinMi(simdi)) {
      unawaited(_yazidanOku());
      return;
    }
    if (_aramaIpucu.ipucuVerilsinMi(simdi)) {
      final metin = _aramaIpucu.metin;
      unawaited(
        _isler.calistir('ipucu', () => _konus(metin), tur: IsTuru.arkaPlan),
      );
    }
  }

  // ---------------------------------------------------------------------
  // Karekod okunamazsa kutu yazısından tahmin
  // ---------------------------------------------------------------------

  /// Tarayıcıyı kısa süre durdurup fotoğraf çeker, yazıyı okur ve ilaç
  /// listesindeki adlarla eşleştirmeye çalışır. Eşleşme yoksa sessiz kalır.
  /// Sonuç kesin olmadığı için hep "muhtemelen" denir; doz önerisi verilmez.
  Future<void> _yazidanOku() async {
    await _isler.calistir('yazıdan oku', tur: IsTuru.arkaPlan, () async {
      final fenerAcik = _kamera.value.torchState == TorchState.on;
      String? yazi;
      try {
        await _kamera.stop();
        yazi = await _yaziOkuyucu.fotografCekVeOku(fenerAcik: fenerAcik);
      } finally {
        try {
          await _kamera.start();
          if (fenerAcik && _kamera.value.torchState != TorchState.on) {
            await _kamera.toggleTorch();
          }
        } catch (e) {
          debugPrint('Kamera yeniden açılamadı: $e');
        }
      }
      if (yazi == null || yazi.trim().isEmpty) return;
      final eslesme = yazidanIlacBul(yazi, _ilaclar.markaIndeksi);
      if (eslesme == null) return;
      _titret(TitresimDeseni.kodOkundu);
      await _konus(eslesme.cumle);
    });
  }

  // ---------------------------------------------------------------------
  // Hatırlatma kurma
  // ---------------------------------------------------------------------

  static const _onceKarekod = 'Önce ilacın karekodunu okutun.';

  /// Sesli komutla hatırlatma kurma ("her gün saat dokuzda hatırlat").
  /// Yalnızca kullanıcı "Sesli komut ver" ile başlattığında çalışır.
  Future<void> _hatirlatmaAkisi({SaatBilgisi? saat, bool coklu = false}) async {
    final ilaclar = _hatirlatilacakIlaclar(coklu: coklu);
    if (ilaclar.isEmpty) {
      await _konus(_onceKarekod);
      return;
    }
    final ilac = ilaclar.first;

    if (saat == null) {
      for (var deneme = 0; deneme < 2 && saat == null; deneme++) {
        final cevap = await _sorVeDinle(
          deneme == 0
              ? 'Saat kaçta hatırlatayım? Örneğin sabah dokuzda.'
              : 'Anlayamadım, saati tekrar söyler misiniz?',
        );
        if (cevap != null && yanitiAnla(cevap) == Yanit.hayir) {
          await _konus('Tamam, hatırlatma kurmadım.');
          return;
        }
        saat = cevap == null ? null : saatiAyikla(cevap);
      }
      if (saat == null) {
        _titret(TitresimDeseni.uyari);
        await _konus('Saati anlayamadım, hatırlatma kurmadım.');
        return;
      }
    }

    // Onay: saat, sabah/akşam bilgisiyle açıkça söylenir.
    for (var deneme = 0; deneme < 2; deneme++) {
      final s = saat!;
      final adKismi = ilaclar.length > 1
          ? '${listeYaz([for (final i in ilaclar) ilacinOkunurAdi(i)])} için '
          : ilac.ad == null
          ? ''
          : '${kisaAd(ilac.ad!)} için ';
      final cevap = await _evetHayirSor(
        '${adKismi}her gün ${gununBolumu(s.saat)} '
        '${ekliSaatMetni(s.saat, s.dakika)} hatırlatma kurulsun mu?',
      );
      if (cevap.yanit == Yanit.evet) {
        if (mounted) {
          setState(() {
            _taslak = null;
            _eklemeBekleniyor = false;
          });
        }
        await _hepsiniKaydet(ilaclar, s);
        return;
      }
      // "Hayır, akşam dokuzda" denirse yeni saati onaya sun.
      final yeniSaat = saatiAyikla(cevap.metin);
      if (yeniSaat != null && yeniSaat != s) {
        saat = yeniSaat;
        continue;
      }
      if (cevap.yanit != Yanit.hayir) {
        _titret(TitresimDeseni.uyari);
      }
      await _konus(
        cevap.yanit == Yanit.hayir
            ? 'Hatırlatma iptal edildi.'
            : 'Onay alamadım, hatırlatma kurmadım.',
      );
      return;
    }
    await _konus('Hatırlatma kurmadım.');
  }

  /// Sesli komutla hatırlatma kurulacak ilaçlar: "Başka ilaç ekle" ile
  /// toplanan liste, "hepsi" denirse son 10 dakikada okutulanlar, yoksa son
  /// okutulan ilaç.
  List<OkunanIlac> _hatirlatilacakIlaclar({required bool coklu}) {
    final taslak = _taslak;
    if (taslak != null) return List.of(taslak.ilaclar);
    if (coklu) {
      final sinir = DateTime.now().subtract(_sonOkunanSuresi);
      final sonlar = [
        for (final o in _sonOkunanlar)
          if (o.zaman.isAfter(sinir)) o.ilac,
      ];
      if (sonlar.isNotEmpty) return sonlar;
    }
    final ilac = _sonOkunanIlac;
    return ilac == null ? const [] : [ilac];
  }

  Future<void> _hatirlatmaKaydet(
    OkunanIlac ilac,
    SaatBilgisi saat, {
    String? not,
  }) async {
    final uyari = await _bildirimIzinleriniAl();
    final sonuc = _ajanda.ekle(
      saat: saat.saat,
      dakika: saat.dakika,
      gtin: ilac.gtin,
      ilacAdi: ilac.ad,
      sonKullanma: ilac.skt,
      not: not,
    );
    await _depo.kaydet(_ajanda);
    try {
      await _servis.kur(sonuc.hatirlatma);
    } catch (e) {
      debugPrint('Bildirim kurulamadı: $e');
    }
    if (mounted) setState(() {});
    _titret(TitresimDeseni.basari);
    final saatYazisi = ekliSaatMetni(saat.saat, saat.dakika);
    final notKismi = sonuc.hatirlatma.notCumlesi == null || not == null
        ? ''
        : ' ${sonuc.hatirlatma.notCumlesi}';
    await _konus(
      sonuc.yeni
          ? 'Hatırlatma kuruldu. Her gün $saatYazisi.$notKismi$uyari'
          : 'Bu ilaç için $saatYazisi zaten bir hatırlatma vardı.'
                '$notKismi$uyari',
    );
  }

  // ---------------------------------------------------------------------
  // Ajanda, silme, aldım, ertele
  // ---------------------------------------------------------------------

  Future<void> _ajandayiTazele() async {
    final yeni = await _depo.yukle();
    if (mounted) setState(() => _ajanda = yeni);
  }

  Future<void> _silAkisi(SaatBilgisi? saat) async {
    await _ajandayiTazele();
    if (_ajanda.bosMu) {
      await _konus('Kurulu hatırlatmanız yok.');
      return;
    }
    List<Hatirlatma> eslesenler = saat == null
        ? (_ajanda.adet == 1 ? _ajanda.sirali : [])
        : _ajanda.saateGoreBul(saat);

    for (var deneme = 0; deneme < 2 && eslesenler.length != 1; deneme++) {
      // Aynı saatte birden fazla ilaç varsa saat sormak işe yaramaz:
      // hangisinin silineceği ilacın adıyla sorulur.
      if (eslesenler.length > 1 && Ajanda.ayniSaatte(eslesenler)) {
        final ilk = eslesenler.first;
        final adlar = eslesenler.map((h) => h.okunacakAd).toList();
        final cevap = await _sorVeDinle(
          'Saat ${ilk.saatYazisi} için ${adlar.length} hatırlatma var: '
          '${adlar.sublist(0, adlar.length - 1).join(', ')} ve ${adlar.last}. '
          'Hangisini silmek istiyorsunuz? İlacın adını söyleyin.',
        );
        if (cevap == null) break;
        final secilen = Ajanda.adaGoreSec(eslesenler, cevap);
        if (secilen.isNotEmpty) eslesenler = secilen;
        continue;
      }
      final soru = eslesenler.length > 1
          ? 'Bu saatte birden fazla hatırlatma var. Sabah ya da akşam '
                'diyerek saati tekrar söyler misiniz?'
          : saat == null
          ? 'Hangi saatteki hatırlatmayı silmek istiyorsunuz? '
                '${_ajanda.okunacakMetin()}'
          : 'Saat ${saat.metin} için hatırlatma bulamadım. Hangi saattekini '
                'silmek istiyorsunuz?';
      final cevap = await _sorVeDinle(soru);
      final yeniSaat = cevap == null ? null : saatiAyikla(cevap);
      if (yeniSaat == null) break;
      saat = yeniSaat;
      eslesenler = _ajanda.saateGoreBul(yeniSaat);
    }
    if (eslesenler.length != 1) {
      _titret(TitresimDeseni.uyari);
      await _konus('Silinecek hatırlatmayı bulamadım.');
      return;
    }
    await _silOnayla(eslesenler.single, sesle: true);
  }

  /// [sesle]: sesli komutla başlatıldıysa onay da sesle alınır; ekrandaki
  /// "Sil" düğmesiyle başlatıldıysa ekranda Evet/Hayır penceresi açılır.
  /// Silindikten sonra [geriAlmaSuresi] boyunca geri alınabilir.
  Future<bool> _silOnayla(Hatirlatma h, {bool sesle = false}) async {
    final onay = await _onayAl(
      '${buyukHarfleBasla(gununBolumu(h.saat))} ${h.saatYazisi} '
      '${h.okunacakAd} hatırlatması '
      'silinsin mi?',
      sesle: sesle,
    );
    if (!onay) {
      await _konus('Tamam, silmedim.');
      return false;
    }
    await _servis.iptal(h);
    _ajanda.sil(h.id);
    await _depo.kaydet(_ajanda);
    _geriAlmaSun('Hatırlatma silme', () async {
      await _ajandayiTazele();
      final geri = _ajanda.geriEkle(h);
      await _depo.kaydet(_ajanda);
      try {
        await _servis.kur(geri);
      } catch (e) {
        debugPrint('Bildirim yeniden kurulamadı: $e');
      }
      if (mounted) setState(() {});
      await _konus(
        'Geri alındı. ${buyukHarfleBasla(gununBolumu(geri.saat))} '
        '${geri.saatYazisi} ${geri.okunacakAd} hatırlatması yeniden kuruldu.',
      );
    });
    if (mounted) setState(() {});
    await _konus('Hatırlatma silindi. ${_geriAlCumlesi(sesle: sesle)}');
    return true;
  }

  /// Silmeden sonra söylenen "nasıl geri alınır" cümlesi.
  String _geriAlCumlesi({required bool sesle}) => sesle
      ? 'Geri almak için ${geriAlmaSuresi.inSeconds} saniye içinde Sesli '
            'komut ver tuşuna basıp geri al deyin.'
      : 'Geri almak için ${geriAlmaSuresi.inSeconds} saniye içinde Geri al '
            'tuşuna basın.';

  /// Geri alınamayan bir işlemden sonra kısa süre "Geri al" sunar.
  void _geriAlmaSun(String ad, Future<void> Function() islem) {
    _geriAlmaZamanlayici?.cancel();
    _geriAlmaIslemi = islem;
    _geriAlinabilir.value = ad;
    _geriAlmaZamanlayici = Timer(geriAlmaSuresi, _geriAlmayiKaldir);
    if (mounted) setState(() {});
  }

  void _geriAlmayiKaldir() {
    _geriAlmaZamanlayici?.cancel();
    _geriAlmaZamanlayici = null;
    _geriAlmaIslemi = null;
    _geriAlinabilir.value = null;
    if (mounted) setState(() {});
  }

  /// "Geri al" tuşu ya da sesli komutu.
  Future<void> _geriAl() async {
    final islem = _geriAlmaIslemi;
    _geriAlmayiKaldir();
    if (islem == null) {
      await _konus('Geri alınacak bir işlem yok.');
      return;
    }
    _titret(TitresimDeseni.basari);
    await islem();
  }

  /// Saati şu an civarında olan ve bugün henüz "Aldım" denmemiş ilk
  /// hatırlatma; hepsi alındıysa şu ana en yakın olan.
  Hatirlatma? _simdikiBekleyen() {
    final simdi = DateTime.now();
    final bekleyenler = _ajanda.bekleyenHatirlatmalar(simdi);
    return bekleyenler.isNotEmpty
        ? bekleyenler.first
        : _ajanda.simdikiHatirlatma(simdi);
  }

  /// "Aldım" düğmesi ya da sesli komutu: alındığını kaydeder.
  Future<void> _aldim() async {
    await _ajandayiTazele();
    final id = _sonBildirimId ?? _simdikiBekleyen()?.id;
    final h = await _servis.aldim(id);
    _sonBildirimId = null;
    if (mounted) setState(() => _bekleyenHatirlatma = null);
    await _ajandayiTazele();
    _titret(TitresimDeseni.basari);
    await _konus(h == null ? 'Kaydedildi.' : _aldimCumlesi(h));
  }

  /// Ekrandaki ve bildirimdeki "Aldım" düğmesi aynı cümleyi söyler.
  static String _aldimCumlesi(Hatirlatma h) =>
      'Kaydedildi. ${h.okunacakAd} bugün tekrar hatırlatılmayacak.';

  /// "Ertele" düğmesi ya da sesli komutu.
  Future<void> _ertele() async {
    await _ajandayiTazele();
    final id = _sonBildirimId ?? _simdikiBekleyen()?.id;
    final h = await _servis.ertele(id);
    if (mounted) setState(() => _bekleyenHatirlatma = null);
    await _ajandayiTazele();
    await _konus(
      h == null
          ? 'Ertelenecek bir hatırlatma bulamadım.'
          : '${_model.ertelemeDakikasi} dakika sonra tekrar hatırlatacağım.',
    );
  }

  /// Uygulama açıkken bildirime dokunuldu: süren konuşma/dinleme kesilir;
  /// bir ekran açıksa ekran kapanınca okunur. Bildirim, sonra gelen tuşlarla
  /// silinmez.
  void _bildirimeDokunuldu(NotificationResponse yanit) {
    unawaited(
      _isler.calistir(
        'bildirim ${yanit.payload} ${yanit.actionId}',
        () => _bildirimYaniti(yanit),
        silinebilir: false,
      ),
    );
  }

  /// Bildirime ya da bildirimdeki düğmeye dokunulunca (uygulama açıkken).
  Future<void> _bildirimYaniti(NotificationResponse yanit) async {
    final id = HatirlatmaServisi.yuktenId(yanit.payload);
    if (yanit.actionId != null) {
      final h = await _servis.eylemIsle(yanit.actionId, yanit.payload);
      await _ajandayiTazele();
      // Bildirimdeki düğmeyle cevaplandıysa ekrandaki Aldım/Ertele kalkar.
      if (h != null && _bekleyenHatirlatma?.id == h.id) {
        if (yanit.actionId == aldimEylemi) _sonBildirimId = null;
        if (mounted) setState(() => _bekleyenHatirlatma = null);
      }
      if (h != null) {
        if (yanit.actionId == aldimEylemi) {
          _titret(TitresimDeseni.basari);
        }
        await _konus(
          yanit.actionId == aldimEylemi
              ? _aldimCumlesi(h)
              : '${_model.ertelemeDakikasi} dakika sonra tekrar '
                    'hatırlatacağım.',
        );
      }
      return;
    }
    await _ajandayiTazele();
    final h = id == null ? null : _ajanda.bul(id);
    if (h == null) return;
    // Son kullanma uyarısına dokunulduysa yalnızca uyarıyı söyle.
    if (HatirlatmaServisi.sktBildirimiMi(yanit.payload)) {
      await _mesgulken(
        () => _konus(
          h.sktCumlesi() ??
              '${h.okunacakAd} için kayıtlı kutunun son kullanma tarihi '
                  'artık yakın değil.',
        ),
      );
      return;
    }
    // Hatırlatma okunur ve ekranda büyük "Aldım" ve "Ertele" düğmeleri
    // gösterilir. Mikrofon açılmaz.
    _sonBildirimId = h.id;
    _sonBildirimZamani = DateTime.now();
    if (mounted) setState(() => _bekleyenHatirlatma = h);
    await _mesgulken(() async {
      final skt = h.sktCumlesi();
      await _konus(
        [
          h.almaZamaniCumlesi,
          ?skt,
          'Aldım ya da Ertele düğmesine basın.',
        ].join(' '),
      );
    });
  }

  // ---------------------------------------------------------------------
  // Sesli komutlar
  // ---------------------------------------------------------------------

  /// "Sesli komut ver" düğmesine basılınca (ya da ayarlardan açıldıysa
  /// ekrana iki kez dokununca) dinlemeye başlar. Mikrofon yalnızca burada
  /// açılır.
  Future<void> _dinlemeyiBaslat() async {
    if (_sesliAkis) {
      // Sesli bir akış zaten sürüyorsa (dinliyor ya da soru soruyorsa) ikinci
      // basış onu susturur; akış kendisi dinlemeye geçer ya da biter.
      await _ses.sustur();
      return;
    }
    // Uygulama o sırada bir şey okuyorsa (ör. ilacın adı) tek basış yeter:
    // okuma kesilir ve hemen dinlemeye geçilir.
    await _isler.calistir('sesli komut', () async {
      _sesliAkis = true;
      try {
        await _sesliKomutAl();
      } finally {
        _sesliAkis = false;
      }
    });
  }

  Future<void> _sesliKomutAl() async {
    if (!_mikrofonVar) {
      await _mikrofonIzniniAl();
      if (!_mikrofonVar) return;
    }
    _titret(TitresimDeseni.dinlemeBasladi);
    if (_isler.iptalEdildi) return;
    _isler.durumBildir(UygulamaDurumu.dinliyor);
    if (mounted) setState(() => _durum = 'Dinliyorum...');
    final cevap = await _ses.dinle();
    if (_isler.iptalEdildi) return;
    if (cevap == null) {
      // Meşgul, anlaşılamadı, zaman aşımı, internet yok, izin yok: hepsi
      // kısa bir cümleyle söylenir; uygulama durmaz.
      await _dinlemeHatasiniSoyle();
    } else {
      await _komutIsle(cevap);
    }
  }

  Future<void> _komutIsle(String metin) async {
    final komut = komutuTani(metin);
    switch (komut.tur) {
      case KomutTuru.tekrar:
        await _tekrarSoyle();
      case KomutTuru.fenerAc:
        await _fener(acilsin: true);
      case KomutTuru.fenerKapat:
        await _fener(acilsin: false);
      case KomutTuru.ajandaOku:
        await _ajandayiOku();
      case KomutTuru.hatirlatmaKur:
        await _hatirlatmaAkisi(saat: komut.saat, coklu: komut.coklu);
      case KomutTuru.ilacEkle:
        await _sesliIlacEkle();
      case KomutTuru.hatirlatmaSil:
        await _silAkisi(komut.saat);
      case KomutTuru.aldim:
        await _aldim();
      case KomutTuru.alimSorgula:
        await _bugunAldimMi(ayrinti: komut.ayrinti, sesle: true);
      case KomutTuru.ertele:
        await _ertele();
      case KomutTuru.kameraIzni:
        if (_kameraIzniVar) {
          await _konus('Kamera zaten açık.');
        } else {
          await _kameraIzniniAl();
        }
      case KomutTuru.yardim:
        await _konus(_yardimMetni);
      case KomutTuru.sus:
        await _ses.sustur();
      case KomutTuru.bipAc:
        await _bipAyarla(true);
      case KomutTuru.bipKapat:
        await _bipAyarla(false);
      case KomutTuru.geriAl:
        await _geriAl();
      case KomutTuru.ayrintiOku:
        await _ayrintiyiOku();
      case KomutTuru.notEkle:
        await _sesliNot(komut.saat);
      case KomutTuru.ayar:
        await _sesliAyar(komut);
      case KomutTuru.ayarlariAc:
        await _ayarlariAc();
      case KomutTuru.menuAc:
        await _menuyuAc();
      case KomutTuru.rehber:
        await _rehberiTekrarGoster();
      case KomutTuru.bilinmiyor:
        _titret(TitresimDeseni.uyari);
        await _konus('Anlayamadım. Komutları duymak için yardım deyin.');
    }
  }

  Future<void> _tekrarSoyle() => _konus(_durum);

  // ---------------------------------------------------------------------
  // Ekrandaki tuşlar
  // ---------------------------------------------------------------------

  /// "Hatırlatma kur" düğmesi: son okutulan ilaç için "Hatırlatma kur"
  /// ekranını açar. Saat tuşlarla seçilir; "Başka ilaç ekle" ile aynı saate
  /// başka ilaçlar da eklenir; "Kaydet" hepsini kurar.
  Future<void> _hatirlatmaKurDugmesi() async {
    final ilac = _sonOkunanIlac;
    if (ilac == null) {
      await _konus(_onceKarekod);
      return;
    }
    _taslak = HatirlatmaTaslagi(ilac);
    await _taslagiAc();
  }

  /// "Hatırlatma kur" ekranını açar ve dönüşe göre hatırlatmaları kurar ya
  /// da yeni kutu beklemeye geçer.
  Future<void> _taslagiAc({String? ek}) async {
    final taslak = _taslak;
    if (taslak == null) return;
    _bipleriDurdur();
    await _mesgulken(() async {
      await _ses.sustur();
      if (mounted) {
        setState(() {
          _eklemeBekleniyor = false;
          _eklemeSesle = false;
        });
      }
      final secim = await _ekranAc<TaslakSecimi>(
        (_) => HatirlatmaKurSayfasi(
          taslak: taslak,
          soyle: _ses.soyle,
          acilisEki: ek,
        ),
      );
      if (_isler.iptalEdildi || !mounted) return;
      switch (secim) {
        case null:
          setState(() => _taslak = null);
          await _konus('Hatırlatma kurulmadı.');
        case TaslakSecimi.kaydet:
          setState(() => _taslak = null);
          await _hepsiniKaydet(taslak.ilaclar, taslak.saat);
        case TaslakSecimi.baskaIlacEkle:
          await _eklemeyiBaslat(sesle: false);
      }
    });
  }

  /// Ana ekranda yeni kutu beklemeye geçer. Sol tuş "Hatırlatmaya dön" olur.
  Future<void> _eklemeyiBaslat({required bool sesle}) async {
    setState(() {
      _eklemeBekleniyor = true;
      _eklemeSesle = sesle;
    });
    final kamera = _kameraIzniVar ? '' : ' Önce Kamerayı aç tuşuna basın.';
    await _konus(
      'Eklenecek ilacın kutusunu kameraya tutun.$kamera '
      '${sesle ? 'Bitince Sesli komut ver tuşuna basıp saati söyleyin.' : 'Vazgeçmek için Hatırlatmaya dön tuşuna basın.'}',
    );
  }

  /// Sesli komut: "başka ilaç ekle".
  Future<void> _sesliIlacEkle() async {
    final ilac = _sonOkunanIlac;
    if (_taslak == null) {
      if (ilac == null) {
        await _konus(_onceKarekod);
        return;
      }
      _taslak = HatirlatmaTaslagi(ilac);
    }
    if (_taslak!.doluMu) {
      await _konus(
        'En fazla ${HatirlatmaTaslagi.enFazla} ilaç eklenebilir. '
        '${_taslak!.ilacCumlesi}.',
      );
      return;
    }
    await _eklemeyiBaslat(sesle: true);
  }

  /// "Hatırlatmaya dön" tuşu: kutu eklemeden Hatırlatma kur ekranına döner.
  Future<void> _hatirlatmayaDon() => _taslagiAc();

  /// "Başka ilaç ekle"den sonra okutulan kutu listeye eklenir.
  Future<void> _taslagaEkle(
    HatirlatmaTaslagi taslak,
    OkunanIlac? okunan,
    String metin,
    DateTime? skt,
  ) async {
    if (_isler.iptalEdildi) return;
    if (okunan == null) {
      _titret(TitresimDeseni.uyari);
      await _konus(
        '$metin Bu kutu için hatırlatma kurulamaz. Başka bir kutu okutun.',
      );
      return;
    }
    final String sonuc;
    if (taslak.iceriyor(okunan.gtin)) {
      sonuc = '$metin Bu ilaç zaten listede.';
    } else {
      taslak.ekle(okunan);
      sonuc = '$metin Listeye eklendi.';
    }
    unawaited(_titresim.okundu(sonuc: okumaSonucuDeseni(sonKullanma: skt)));
    if (_eklemeSesle) {
      final devam = taslak.doluMu
          ? 'Liste doldu.'
          : 'Başka ilaç için kutuyu okutun ya da';
      await _konus(
        '$sonuc ${taslak.ilacCumlesi}. $devam Sesli komut ver tuşuna basıp '
        'saati söyleyin.',
      );
      if (taslak.doluMu && mounted) {
        setState(() => _eklemeBekleniyor = false);
      }
      return;
    }
    // Okutma işinin içinde Hatırlatma kur ekranı yeniden açılır.
    await _taslagiAc(ek: sonuc);
  }

  /// Aynı saate birden fazla ilaç için hatırlatma kurar.
  Future<void> _hepsiniKaydet(
    List<OkunanIlac> ilaclar,
    SaatBilgisi saat,
  ) async {
    _sonOkunanlar.clear();
    if (ilaclar.length == 1) {
      await _hatirlatmaKaydet(ilaclar.single, saat);
      return;
    }
    final uyari = await _bildirimIzinleriniAl();
    final yeniler = <String>[];
    final varolanlar = <String>[];
    for (final ilac in ilaclar) {
      final sonuc = _ajanda.ekle(
        saat: saat.saat,
        dakika: saat.dakika,
        gtin: ilac.gtin,
        ilacAdi: ilac.ad,
        sonKullanma: ilac.skt,
      );
      (sonuc.yeni ? yeniler : varolanlar).add(ilacinOkunurAdi(ilac));
      try {
        await _servis.kur(sonuc.hatirlatma);
      } catch (e) {
        debugPrint('Bildirim kurulamadı: $e');
      }
    }
    await _depo.kaydet(_ajanda);
    if (mounted) setState(() {});
    _titret(TitresimDeseni.basari);
    final saatYazisi = ekliSaatMetni(saat.saat, saat.dakika);
    final kurulan = yeniler.isEmpty
        ? ''
        : '${yeniler.length} hatırlatma kuruldu. Her gün $saatYazisi: '
              '${listeYaz(yeniler)}.';
    final vardi = varolanlar.isEmpty
        ? ''
        : '${listeYaz(varolanlar)} için $saatYazisi zaten bir hatırlatma '
              'vardı.';
    await _konus(
      '${[kurulan, vardi].where((c) => c.isNotEmpty).join(' ')}'
      '$uyari',
    );
  }

  /// Not ekranındaki "Notu sesle söyle" tuşu: mikrofon yalnızca bu tuşa
  /// basılınca açılır.
  Future<String?> _notIcinDinle() async {
    if (!_mikrofonVar) {
      await _mikrofonIzniniAl();
      if (!_mikrofonVar) return null;
    }
    _titret(TitresimDeseni.dinlemeBasladi);
    return _ses.dinle();
  }

  /// Listedeki "Not" tuşu: kurulu bir hatırlatmanın notunu ekler, değiştirir
  /// ya da siler. Not bildirimde de görünsün diye bildirim yeniden kurulur.
  ///
  /// Not ekranından "Geri" ile çıkılınca dönülen ekranın adı
  /// ([donulenEkran]) söylenir.
  Future<void> _notDuzenle(Hatirlatma h, {String? donulenEkran}) async {
    _bipleriDurdur();
    await _ses.sustur();
    final sonuc = await _ekranAc<NotSonucu>(
      (_) => NotSayfasi(
        soyle: _ses.soyle,
        dinle: _notIcinDinle,
        ilacAdi: h.okunacakAd,
        baslangic: h.not,
      ),
    );
    if (!mounted) return;
    if (sonuc == null || !sonuc.kaydedildi) {
      await _konus(
        donulenEkran == null
            ? 'Not değişmedi.'
            : 'Not değişmedi. $donulenEkran',
      );
      return;
    }
    await _ajandayiTazele();
    final eski = _ajanda.bul(h.id)?.not;
    // Not silinmeden önce onay istenir; sonra kısa süre geri alınabilir.
    if (sonuc.not == null && eski != null) {
      final onay = await _onayAl('Not silinsin mi? Notunuz: $eski.');
      if (!onay) {
        await _konus('Tamam, not silinmedi.');
        return;
      }
    }
    if (!await _notuYaz(h.id, sonuc.not)) return;
    _titret(TitresimDeseni.basari);
    if (sonuc.not == null) {
      if (eski != null) {
        _geriAlmaSun('Not silme', () async {
          if (await _notuYaz(h.id, eski)) {
            await _konus('Geri alındı. Notunuz: $eski.');
          }
        });
      }
      await _konus(
        eski == null
            ? 'Not silindi.'
            : 'Not silindi. ${_geriAlCumlesi(sesle: false)}',
      );
      return;
    }
    await _konus('Not kaydedildi. ${_ajanda.bul(h.id)?.notCumlesi ?? ''}');
  }

  /// Hatırlatmanın notunu değiştirir ve bildirimi yeniden kurar.
  Future<bool> _notuYaz(int id, String? not) async {
    await _ajandayiTazele();
    final guncel = _ajanda.bul(id)?.kopyala(not: not, notuSil: not == null);
    if (guncel == null) return false;
    _ajanda.guncelle(guncel);
    await _depo.kaydet(_ajanda);
    try {
      await _servis.kur(guncel);
    } catch (e) {
      debugPrint('Bildirim yeniden kurulamadı: $e');
    }
    if (mounted) setState(() {});
    return true;
  }

  /// Ayarlar ekranını açar (Menü'den ya da sesli komutla).
  Future<void> _ayarlarEkrani() => _ekranAc<void>(
    (_) => AyarlarSayfasi(
      eylemler: AyarEylemleri(
        soyle: _konus,
        konusmaHiziUygula: (h) => _ses.hizAyarla(h.oran),
        bildirimleriYenidenKur: _bildirimleriYenidenKur,
        rehberiGoster: _rehberiTekrarGoster,
        titret: _titresim.titret,
        bipAcik: () => _bipAcik,
        bipAyarla: _bipAyarla,
        ikiKezDokunma: () => _ikiKezDokunma,
        ikiKezDokunmaAyarla: _ikiKezDokunmaAyarla,
      ),
    ),
  );

  Future<void> _bildirimleriYenidenKur() async {
    await _ajandayiTazele();
    await _servis.hepsiniYenidenKur(_ajanda);
  }

  /// Rehberi Ayarlar'dan ya da sesli komutla yeniden açar.
  Future<void> _rehberiTekrarGoster() async {
    final bitti = await _ekranAc<bool>((_) => RehberSayfasi(soyle: _ses.soyle));
    await _model.rehberGorulduAyarla(true);
    // Rehber Ayarlar ekranından açılır; dönülen ekranın adı da söylenir.
    await _konus(
      bitti == true
          ? 'Rehber bitti. Ayarlar ekranı.'
          : 'Rehber kapatıldı. Ayarlar ekranı.',
    );
  }

  /// "Ayarları aç" sesli komutu.
  Future<void> _ayarlariAc() async {
    _bipleriDurdur();
    await _mesgulken(() async {
      await _ses.sustur();
      await _ayarlarEkrani();
      await _konus('Ana ekran.');
    });
  }

  /// Sol üst köşedeki "Menü" tuşu ya da "menüyü aç" sesli komutu.
  Future<void> _menuyuAc() async {
    _bipleriDurdur();
    await _ses.sustur();
    final secim = await _ekranAc<MenuSecimi>(
      (_) => MenuSayfasi(
        eylemler: MenuEylemleri(
          soyle: _ses.soyle,
          hatirlatmalarim: _hatirlatmalarimEkrani,
          bugunAldimMi: ({required bool ayrinti}) =>
              _bugunAldimMi(ayrinti: ayrinti),
          fenerAcik: () => _kamera.value.torchState == TorchState.on,
          ayarlar: _ayarlarEkrani,
        ),
      ),
    );
    if (!mounted || _isler.iptalEdildi) return;
    if (secim == MenuSecimi.fener) {
      await _fener(sonra: ' Ana ekran.');
    } else {
      await _konus('Ana ekran.');
    }
  }

  /// Hatırlatma ekranlarının istediği işler.
  ListeEylemleri get _listeEylemleri => ListeEylemleri(
    ajanda: () => _ajanda,
    degisti: _degisti,
    soyle: _ses.soyle,
    sil: (h) => _silOnayla(h),
    notDuzenle: (h) => _notDuzenle(h, donulenEkran: 'Hatırlatma ekranı.'),
    geriAl: _geriAl,
    geriAlinabilir: _geriAlinabilir,
  );

  /// Menüdeki "Hatırlatmalarım": listeyi açar, önce özeti söyler.
  Future<void> _hatirlatmalarimEkrani() async {
    await _ajandayiTazele();
    await _ekranAc<void>(
      (_) => HatirlatmalarimSayfasi(eylemler: _listeEylemleri),
    );
  }

  /// "Hatırlatmalarımı oku" sesli komutu. Uzun listede önce özet söylenir.
  Future<void> _ajandayiOku() async {
    await _ajandayiTazele();
    await _konus(
      _ajanda.uzunMu
          ? '${_ajanda.ozetMetni(DateTime.now())} Hepsini duymak için Sesli '
                'komut ver tuşuna basıp hepsini oku deyin.'
          : _ajanda.okunacakMetin(),
    );
  }

  /// "Hepsini oku" sesli komutu: bütün hatırlatmalar tek tek.
  Future<void> _ayrintiyiOku() async {
    await _ajandayiTazele();
    await _konus(_ajanda.okunacakMetin());
  }

  /// "Bugün ilacımı aldım mı?" (Menü'deki tuş ya da sesli komut). Uzun
  /// listede önce sayılar söylenir; özet söylendiyse `true` döner.
  Future<bool> _bugunAldimMi({bool ayrinti = false, bool sesle = false}) async {
    await _ajandayiTazele();
    final kayitlar = await _depo.alimKayitlari();
    final ozet = !ayrinti && _ajanda.uzunMu;
    final metin = _ajanda.bugunkuAlimOzeti(
      kayitlar,
      DateTime.now(),
      ayrinti: !ozet,
    );
    await _konus(
      !ozet
          ? metin
          : sesle
          ? '$metin Hepsini duymak için Sesli komut ver tuşuna basıp bugün '
                'aldım mı ayrıntılı deyin.'
          : '$metin Hepsini duymak için bu tuşa bir kez daha basın.',
    );
    return ozet;
  }

  /// "Dokuzdaki hatırlatmaya not ekle" sesli komutu.
  Future<void> _sesliNot(SaatBilgisi? saat) async {
    await _ajandayiTazele();
    if (_ajanda.bosMu) {
      await _konus('Kurulu hatırlatmanız yok.');
      return;
    }
    final eslesenler = saat == null
        ? (_ajanda.adet == 1 ? _ajanda.sirali : <Hatirlatma>[])
        : _ajanda.saateGoreBul(saat);
    if (eslesenler.length != 1) {
      await _konus(
        'Hangi hatırlatmaya not ekleneceğini anlayamadım. Saatiyle söyleyin, '
        'örneğin dokuzdaki hatırlatmaya not ekle.',
      );
      return;
    }
    await _notDuzenle(eslesenler.single);
  }

  /// Sesle ayar değiştirme ("daha yavaş konuş", "titreşimi kapat").
  Future<void> _sesliAyar(Komut k) async {
    final m = _model;
    switch (k.ayar!) {
      case SesliAyar.konusmaHizi:
        final h = switch (k.secenek) {
          'yavaş' => KonusmaHizi.yavas,
          'hızlı' => KonusmaHizi.hizli,
          'normal' => KonusmaHizi.normal,
          _ => sonraki(KonusmaHizi.values, m.konusmaHizi),
        };
        await m.konusmaHiziSec(h);
        await _ses.hizAyarla(h.oran);
        await _konus(konusmaHiziOrnegi(h));
      case SesliAyar.yaziBoyutu:
        final b = switch (k.secenek) {
          'büyük' => YaziBoyutuSecimi.buyuk,
          'çok büyük' => YaziBoyutuSecimi.cokBuyuk,
          _ => sonraki(YaziBoyutuSecimi.values, m.yaziBoyutu),
        };
        await m.yaziBoyutuSec(b);
        await _konus('Yazı boyutu: ${b.ad}.');
      case SesliAyar.renkTemasi:
        final t = switch (k.secenek) {
          'sarı' => RenkTemasi.siyahUzerineSari,
          'beyaz' => RenkTemasi.siyahUzerineBeyaz,
          _ => sonraki(RenkTemasi.values, m.renkTemasi),
        };
        await m.renkTemasiSec(t);
        await _konus('Renk teması: ${t.ad}.');
      case SesliAyar.ertelemeSuresi:
        final istenen = int.tryParse(k.secenek ?? '');
        final dakika = ertelemeSecenekleri.contains(istenen)
            ? istenen!
            : sonraki(ertelemeSecenekleri, m.ertelemeDakikasi);
        await m.ertelemeSec(dakika);
        await _bildirimleriYenidenKur();
        await _konus(
          'Erteleme süresi: $dakika dakika. Ertele tuşu $dakika dakika sonra '
          'yeniden hatırlatır.',
        );
      case SesliAyar.tekrarHatirlatma:
        final acik = k.acik ?? true;
        await m.tekrarHatirlatmaAyarla(acik);
        await _bildirimleriYenidenKur();
        await _konus(tekrarHatirlatmaCumlesi(acik));
      case SesliAyar.titresim:
        final acik = k.acik ?? true;
        await m.titresimAyarla(acik);
        if (acik) _titret(TitresimDeseni.basari);
        await _konus(acik ? 'Titreşim açıldı.' : 'Titreşim kapatıldı.');
      case SesliAyar.dokunarakDinle:
        final acik = k.acik ?? true;
        await m.dokunarakDinleAyarla(acik);
        await _konus(
          acik
              ? 'Dokunarak dinle açıldı. $dokunarakDinleAciklamasi'
              : 'Dokunarak dinle kapatıldı. Tuşlar tek dokunuşla çalışır.',
        );
      case SesliAyar.ikiKezDokunma:
        await _ikiKezDokunmaAyarla(k.acik ?? true);
    }
  }

  Future<void> _ikiKezDokunmaAyarla(bool acik) async {
    await _ayarlar.ikiKezDokunmaAyarla(acik);
    if (mounted) setState(() => _ikiKezDokunma = acik);
    await _konus(
      acik
          ? 'Ekrana iki kez dokununca dinleme açıldı.'
          : 'Ekrana iki kez dokununca dinleme kapatıldı.',
    );
  }

  /// Testlerde kamerasız karekod okutmak için.
  @visibleForTesting
  Future<void> karekodOkundu(String ham) => _ilaciTanit(ham);

  @visibleForTesting
  bool get mesgulMu => _mesgul;

  Future<void> _fener({bool? acilsin, String sonra = ''}) async {
    final durum = _kamera.value.torchState;
    if (!_kameraIzniVar || durum == TorchState.unavailable) {
      await _konus('Fener kullanılamıyor.$sonra');
      return;
    }
    final acik = durum == TorchState.on;
    if (acilsin == null || acilsin != acik) await _kamera.toggleTorch();
    final simdiAcik = acilsin ?? !acik;
    await _konus('${simdiAcik ? 'Fener açıldı.' : 'Fener kapandı.'}$sonra');
  }

  // ---------------------------------------------------------------------
  // Ekran
  // ---------------------------------------------------------------------

  /// Kamera alanı ekran yüksekliğinin bu oranını kaplar.
  static const _kameraOrani = 0.25;

  /// Ekran yeterince büyükse ve yazı çok büyütülmemişse tuşlar kaydırılmayan
  /// sabit bir alanda durur. Sığmazsa durum kutusu ile tuşlar aynı sırayla
  /// birlikte kaydırılır; "Sesli komut ver" yine en sondadır.
  bool _tuslarSigarMi(BuildContext context, BoxConstraints alan) {
    final olcek = MediaQuery.textScalerOf(context).scale(10) / 10;
    // Büyütülmüş yazıda tuşlar da büyür; sabit alan için daha uzun ekran
    // gerekir.
    return olcek <= 1.3 && alan.maxHeight >= (olcek > 1.05 ? 700 : 600);
  }

  /// Ana ekran: en fazla dört büyük tuş, her biri hep aynı yerde.
  ///  * Sol üst köşe: Menü (Hatırlatmalarım, Bugün aldım mı, Fener, Ayarlar)
  ///  * Sağ üst köşe: Yardım
  ///  * Kameranın altında durum kutusu, onun altında yan yana
  ///    [Hatırlatma kur / Ertele / Geri al] ve [Aldım], altında
  ///    [Tekrar söyle]
  ///  * En altta, sabit: [Sesli komut ver]
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: KoseTusu.genislik,
        leading: KoseTusu(
          yazi: 'Menü',
          ipucu: 'Hatırlatmalarım, Bugün ilacımı aldım mı, Fener ve Ayarlar',
          simge: Icons.menu,
          onPressed: _tus('menü', _menuyuAc),
        ),
        bottom: const EkranBasligi('İlaç Asistanı'),
        actions: [
          YardimDugmesi(
            ekran: YardimEkrani.anaEkran,
            soyle: (m) => _isler.calistir('yardım', () => _konus(m)),
          ),
        ],
      ),
      // Ekrana iki kez dokununca dinleme yalnızca ayarlardan açıldıysa
      // çalışır; varsayılan olarak kapalıdır.
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        // "Dokunarak dinle" çalışırken iki kez dokunma tuşları çalıştırır;
        // ekranın boş yerine iki kez dokunma o sırada dinlemeyi başlatmaz.
        onDoubleTap: _ikiKezDokunma && !(_dokunma?.etkin ?? false)
            ? _dinlemeyiBaslat
            : null,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, alan) {
              final sabit = _tuslarSigarMi(context, alan);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Kamera açıkken sabit yükseklikte ve kendi alanının dışına
                  // taşmayacak şekilde kırpılır. Kapalıyken yalnızca
                  // "Kamerayı aç" düğmesi kadar yer kaplar.
                  if (_kameraIzniVar)
                    SizedBox(
                      height: alan.maxHeight * _kameraOrani,
                      child: ClipRect(child: _kameraAlani()),
                    )
                  else
                    _kameraAlani(),
                  // Durum kutusu kalan alanı doldurur; uzun yazı kutunun
                  // içinde kaydırılır ve hiçbir tuşun arkasında kalmaz.
                  if (sabit) ...[
                    Expanded(child: _durumPaneli()),
                    _ustTuslar(),
                    _altTus(),
                  ] else
                    // Yazı çok büyükse tuşlar sığmaz: hepsi aynı sırayla
                    // kaydırılan bir listede durur; Sesli komut ver yine en
                    // sondadır.
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.zero,
                        children: [
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxHeight: 240),
                            child: _durumPaneli(),
                          ),
                          _ustTuslar(),
                          _altTus(),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _kameraAlani() {
    if (!_kameraIzniVar) {
      // Kamera izni sesle sorulmaz; kullanıcı bu düğmeye basınca istenir.
      return ColoredBox(
        color: Renkler.kameraArka,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: BuyukDugme(
            yazi: 'Kamerayı aç',
            ipucu:
                'İlaç kutularını okuyabilmek için kamerayı açar. Gerekirse '
                'kamera izni ister.',
            simge: Icons.videocam,
            onPressed: _tus('kamerayı aç', _kameraIzniniAl),
          ),
        ),
      );
    }
    // TalkBack açıkken ekranın her yerine iki kez dokunma çalışmaz; ayar
    // açıksa kamera alanına dokunma eylemi olarak dinleme bağlanır.
    return Semantics(
      label:
          'Kamera açık. İlacın karekodunu ya da barkodunu telefonun '
          'arkasına doğru tutun.',
      hint: _ikiKezDokunma ? 'Sesli komut vermek için iki kez dokunun.' : null,
      image: true,
      onTap: _ikiKezDokunma ? _dinlemeyiBaslat : null,
      child: ExcludeSemantics(
        child: ColoredBox(
          color: Renkler.kameraArka,
          child: MobileScanner(
            controller: _kamera,
            onDetect: _kodOkundu,
            errorBuilder: _hataEkrani,
          ),
        ),
      ),
    );
  }

  /// Sol tuş duruma göre değişir ama yeri değişmez: silmeden hemen sonra
  /// "Geri al", hatırlatma gelmişse "Ertele", yoksa "Hatırlatma kur".
  Widget _solTus() {
    if (_eklemeBekleniyor && _taslak != null) {
      return BuyukDugme(
        yazi: 'Hatırlatmaya dön',
        ipucu: 'İlaç eklemeden Hatırlatma kur ekranına döner',
        simge: Icons.playlist_add_check,
        kompakt: true,
        onPressed: _tus('hatırlatmaya dön', _hatirlatmayaDon),
      );
    }
    final geriAl = _geriAlinabilir.value;
    if (geriAl != null) {
      return BuyukDugme(
        yazi: 'Geri al',
        ipucu: '$geriAl işlemini geri alır',
        simge: Icons.undo,
        kompakt: true,
        onPressed: _tus('geri al', _geriAl),
      );
    }
    if (_bekleyenHatirlatma != null) {
      return BuyukDugme(
        yazi: 'Ertele',
        ipucu: '${_model.ertelemeDakikasi} dakika sonra yeniden hatırlatır',
        simge: Icons.snooze,
        kompakt: true,
        onPressed: _tus('ertele', _ertele),
      );
    }
    return BuyukDugme(
      yazi: 'Hatırlatma kur',
      ipucu: 'Son okutulan ilaç için saat seçip her gün hatırlatma kurar',
      simge: Icons.alarm_add,
      kompakt: true,
      onPressed: _tus('hatırlatma kur', _hatirlatmaKurDugmesi),
    );
  }

  /// Durum kutusunun altındaki üç tuş: [sol tuş][Aldım] ve [Tekrar söyle].
  Widget _ustTuslar() {
    final bekleyen = _bekleyenHatirlatma;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!_ses.turkceSesHazir) _turkceSesUyarisi(),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _solTus()),
                const SizedBox(width: 8),
                Expanded(
                  child: BuyukDugme(
                    yazi: 'Aldım',
                    ipucu: bekleyen == null
                        ? 'İlacınızı aldığınızı kaydeder'
                        : '${bekleyen.okunacakAd} ilacını aldığınızı kaydeder',
                    simge: Icons.check_circle,
                    kompakt: true,
                    onPressed: _tus('aldım', _aldim),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          BuyukDugme(
            yazi: 'Tekrar söyle',
            ipucu: 'Son söylenen bilgiyi yeniden sesli söyler',
            simge: Icons.volume_up,
            onPressed: _tus('tekrar söyle', _tekrarSoyle),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  /// Ekranın en altındaki sabit ana işlem: "Sesli komut ver".
  Widget _altTus() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Renkler.vurgu, width: 3)),
      ),
      child: BuyukDugme(
        yazi: 'Sesli komut ver',
        ipucu:
            'Mikrofonu açar ve dinler. Örneğin her gün saat dokuzda '
            'hatırlat diyebilirsiniz.',
        simge: Icons.mic,
        onPressed: _dinlemeyiBaslat,
      ),
    );
  }

  /// Kameranın hemen altındaki durum kutusu: "Dinliyorum" göstergesi ve
  /// son söylenen cümle. Kaydırılan listenin parçası değildir.
  Widget _durumPaneli() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Renkler.yuzey,
        border: Border(
          top: BorderSide(color: Renkler.vurgu, width: 3),
          bottom: BorderSide(color: Renkler.vurgu, width: 3),
        ),
      ),
      child: Scrollbar(
        controller: _durumKaydirma,
        thumbVisibility: true,
        child: SingleChildScrollView(
          controller: _durumKaydirma,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ValueListenableBuilder<bool>(
                valueListenable: _ses.dinliyor,
                builder: (context, dinliyor, _) => dinliyor
                    ? Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: SimgeliYazi(
                          simge: Icons.mic,
                          yazi: 'Dinliyorum...',
                          renk: Renkler.uyari,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              Semantics(
                label: 'Son durum',
                child: Text(
                  _durum,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: YaziBoyutu.buyuk,
                    fontWeight: FontWeight.bold,
                    color: Renkler.yazi,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Telefonda Türkçe ses yoksa en üstte duran büyük uyarı.
  /// Uyarı yalnızca renkle değil, simge ve yazıyla da belirtilir.
  Widget _turkceSesUyarisi() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Renkler.yuzey,
        border: Border.all(color: Renkler.uyari, width: 4),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SimgeliYazi(
            simge: Icons.warning_amber_rounded,
            yazi: 'Uyarı: Türkçe ses yüklü değil',
            renk: Renkler.uyari,
            boyut: YaziBoyutu.cokBuyuk,
            hizala: false,
          ),
          const SizedBox(height: 8),
          Text(
            'Uygulamanın Türkçe konuşabilmesi için telefona Türkçe ses '
            'yükleyin:\nAyarlar > Metin okuma > Google > Ses verilerini '
            'yükle > Türkçe',
            style: TextStyle(fontSize: YaziBoyutu.normal, color: Renkler.yazi),
          ),
          const SizedBox(height: 12),
          BuyukDugme(
            yazi: 'Ses ayarlarını aç',
            ipucu: 'Telefonun metin okuma ayarlarını açar',
            simge: Icons.settings_voice,
            onPressed: _tus('ses ayarları', () async {
              if (!await _isler.ekranda(Cihaz.sesAyarlariniAc)) {
                await _konus(
                  'Ayarlar açılamadı. Telefonun Ayarlar bölümünden Metin '
                  'okuma seçeneğini bulun.',
                );
              }
            }),
          ),
        ],
      ),
    );
  }

  Widget _hataEkrani(BuildContext context, MobileScannerException hata) {
    final metin = hata.errorCode == MobileScannerErrorCode.permissionDenied
        ? 'Kamera izni verilmedi. Uygulamayı kullanmak için ayarlardan '
              'kamera iznini açın.'
        : 'Kamera açılamadı.';
    if (!_izinUyarisiSoylendi) {
      _izinUyarisiSoylendi = true;
      // Ekran çizilirken değil, çizim bittikten sonra söylenir ve durum
      // kutusuna da yazılır (Tekrar söyle ile yeniden dinlenebilir).
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_konus(metin));
      });
    }
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: SimgeliYazi(simge: Icons.error_outline, yazi: metin),
      ),
    );
  }
}
