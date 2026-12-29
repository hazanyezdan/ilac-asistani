/// İş yöneticisi (aynı anda tek iş) ve genel hata yakalayıcı.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilac_asistani/hata_yakalayici.dart';
import 'package:ilac_asistani/is_yoneticisi.dart';

void main() {
  group('IsYoneticisi', () {
    late List<String> olaylar;
    late IsYoneticisi y;
    late DateTime saat;

    setUp(() {
      olaylar = [];
      saat = DateTime(2026, 1, 1, 9);
      y = IsYoneticisi(
        kes: () async => olaylar.add('kes'),
        hataBildir: (h, _) async => olaylar.add('hata: $h'),
        saat: () => saat,
      )..hazirlandi();
    });

    test('iki iş aynı anda çalışmaz; tuş süren konuşmayı keser', () async {
      final birinci = Completer<void>();
      final f1 = y.calistir('okuma', () async {
        olaylar.add('okuma başladı');
        await birinci.future;
        if (y.iptalEdildi) olaylar.add('okuma iptal edildi');
        olaylar.add('okuma bitti');
      }, tur: IsTuru.arkaPlan);
      await Future<void>.delayed(Duration.zero);
      expect(y.durum.value, UygulamaDurumu.konusuyor);

      final f2 = y.calistir('aldım', () async => olaylar.add('aldım'));
      await Future<void>.delayed(Duration.zero);
      // Kesildi ama yeni iş, eskisi toparlanmadan başlamaz.
      expect(olaylar, ['okuma başladı', 'kes']);
      birinci.complete();
      await Future.wait([f1, f2]);
      expect(olaylar, [
        'okuma başladı',
        'kes',
        'okuma iptal edildi',
        'okuma bitti',
        'aldım',
      ]);
      expect(y.mesgul, isFalse);
      expect(y.durum.value, UygulamaDurumu.tariyor);
    });

    test('arka plan işi meşgulken yok sayılır', () async {
      final c = Completer<void>();
      final f = y.calistir('aldım', () => c.future);
      await y.calistir(
        'kamera',
        () async => olaylar.add('kamera'),
        tur: IsTuru.arkaPlan,
      );
      c.complete();
      await f;
      expect(olaylar, isNot(contains('kamera')));
    });

    test('ekran açıkken iş kesilmez; yeni istek sıraya girer', () async {
      final ekran = Completer<void>();
      final f1 = y.calistir('ayarlar', () async {
        await y.ekranda(() => ekran.future);
        olaylar.add('ayarlar kapandı');
      });
      await Future<void>.delayed(Duration.zero);
      expect(y.durum.value, UygulamaDurumu.ekranAcik);
      final f2 = y.calistir('bildirim', () async => olaylar.add('bildirim'));
      await Future<void>.delayed(Duration.zero);
      expect(olaylar, isEmpty, reason: 'ekran açıkken kesilmez');
      await y.arkaPlanaGecti();
      expect(olaylar, isEmpty, reason: 'arka planda da kesilmez');
      ekran.complete();
      await Future.wait([f1, f2]);
      expect(olaylar, ['ayarlar kapandı', 'bildirim']);
    });

    test('aynı tuşa art arda basılınca bir kez çalışır', () async {
      final c = Completer<void>();
      final f = y.calistir('aldım', () async {
        olaylar.add('aldım');
        await c.future;
      });
      await y.calistir('aldım', () async => olaylar.add('aldım'));
      saat = saat.add(const Duration(milliseconds: 300));
      await y.calistir('aldım', () async => olaylar.add('aldım'));
      c.complete();
      await f;
      expect(olaylar.where((o) => o == 'aldım'), hasLength(1));
      // Biraz sonra yeniden basılırsa çalışır.
      saat = saat.add(const Duration(seconds: 2));
      await y.calistir('aldım', () async => olaylar.add('aldım'));
      expect(olaylar.where((o) => o == 'aldım'), hasLength(2));
    });

    test('sırada bekleyen eski istek yerini yenisine bırakır; bildirim '
        'silinmez', () async {
      final ekran = Completer<void>();
      final f1 = y.calistir('ayarlar', () => y.ekranda(() => ekran.future));
      await Future<void>.delayed(Duration.zero);
      final f2 = y.calistir(
        'bildirim',
        () async => olaylar.add('bildirim'),
        silinebilir: false,
      );
      final f3 = y.calistir(
        'hatırlatmalarım',
        () async => olaylar.add('liste'),
      );
      final f4 = y.calistir('bugün aldım mı', () async => olaylar.add('bugün'));
      ekran.complete();
      await Future.wait([f1, f2, f3, f4]);
      expect(olaylar, ['bildirim', 'bugün']);
    });

    test('işin içinden çağrılan iş hemen çalışır (kilitlenmez)', () async {
      await y.calistir('dış', () async {
        olaylar.add('dış');
        await y.calistir('iç', () async => olaylar.add('iç'));
      });
      expect(olaylar, ['dış', 'iç']);
    });

    test('hata veren iş yakalanır, sonraki işler çalışır', () async {
      await y.calistir('bozuk', () async => throw StateError('patladı'));
      await y.calistir('sonraki', () async => olaylar.add('sonraki'));
      expect(olaylar, ['hata: Bad state: patladı', 'sonraki']);
      expect(y.mesgul, isFalse);
    });

    test('arka plana geçince süren dinleme iptal edilir', () async {
      final c = Completer<void>();
      final f = y.calistir('sesli komut', () async {
        y.durumBildir(UygulamaDurumu.dinliyor);
        await c.future;
        if (!y.iptalEdildi) olaylar.add('devam etti');
      });
      await Future<void>.delayed(Duration.zero);
      expect(y.durum.value, UygulamaDurumu.dinliyor);
      await y.arkaPlanaGecti();
      c.complete();
      await f;
      expect(olaylar, ['kes']);
    });
  });

  group('HataYakalayici', () {
    setUp(HataYakalayici.sifirla);
    tearDown(() => HataYakalayici.soyleyici = null);

    test('hatayı kısa cümleyle söyler, art arda gelenleri bir kez', () async {
      final soylenen = <String>[];
      HataYakalayici.soyleyici = (m) async => soylenen.add(m);
      var saat = DateTime(2026, 1, 1, 9);
      await HataYakalayici.bildir(StateError('a'), null, saat: () => saat);
      await HataYakalayici.bildir(StateError('b'), null, saat: () => saat);
      expect(soylenen, ['Bir sorun oldu, tekrar deneyin.']);
      saat = saat.add(const Duration(seconds: 5));
      await HataYakalayici.bildir(StateError('c'), null, saat: () => saat);
      expect(soylenen, hasLength(2));
      expect(HataYakalayici.yakalananSayisi, 3);
    });

    test('söyleyici hata verse de uygulama durmaz', () async {
      HataYakalayici.soyleyici = (_) async => throw StateError('ses yok');
      await HataYakalayici.bildir(StateError('a'), null);
      expect(HataYakalayici.yakalananSayisi, 1);
    });

    testWidgets('kırmızı hata ekranı yerine sakin kutu', (tester) async {
      await tester.pumpWidget(
        Builder(
          builder: (_) => HataYakalayici.sakinHataKutusu(
            FlutterErrorDetails(exception: StateError('çizim hatası')),
          ),
        ),
      );
      expect(find.text('Bir sorun oldu, tekrar deneyin.'), findsOneWidget);
    });

    test('kur(): Flutter ve platform hataları yakalanır', () async {
      final eskiFlutter = FlutterError.onError;
      final eskiWidget = ErrorWidget.builder;
      addTearDown(() {
        FlutterError.onError = eskiFlutter;
        ErrorWidget.builder = eskiWidget;
      });
      final soylenen = <String>[];
      HataYakalayici.soyleyici = (m) async => soylenen.add(m);
      HataYakalayici.kur();
      FlutterError.onError!(
        FlutterErrorDetails(exception: StateError('düğme hatası')),
      );
      await Future<void>.delayed(Duration.zero);
      expect(soylenen, ['Bir sorun oldu, tekrar deneyin.']);
      expect(ErrorWidget.builder, HataYakalayici.sakinHataKutusu);
    });
  });
}
