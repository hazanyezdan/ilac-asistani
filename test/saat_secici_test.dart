import 'package:flutter_test/flutter_test.dart';
import 'package:ilac_asistani/saat_secici.dart';

void main() {
  test('varsayılan saat sabah 09:00', () {
    final s = SaatSecimi();
    expect(s.yazi, '09:00');
    expect(s.okunacakMetin, 'Sabah 09:00');
  });

  test('hazır seçenekler: sabah, öğle, akşam', () {
    expect(
      SaatSecimi.hazirSecenekler.map((h) => '${h.ad} ${h.saat}:${h.dakika}'),
      ['Sabah 9:0', 'Öğle 12:0', 'Akşam 20:0'],
    );
  });

  test('saat artırma ve azaltma gün içinde döner', () {
    final s = SaatSecimi(saat: 23);
    s.saatArtir();
    expect(s.saat, 0);
    expect(s.okunacakMetin, 'Gece 00:00');
    s.saatAzalt();
    expect(s.saat, 23);
  });

  test('dakika 5 dakikalık adımlarla ilerler ve döner', () {
    final s = SaatSecimi(saat: 8, dakika: 55);
    s.dakikaArtir();
    expect(s.dakika, 0);
    s.dakikaAzalt();
    expect(s.dakika, 55);
    // 5'in katı olmayan dakika önce en yakın kata yuvarlanır.
    final t = SaatSecimi(dakika: 7);
    t.dakikaArtir();
    expect(t.dakika, 10);
    final u = SaatSecimi(dakika: 7);
    u.dakikaAzalt();
    expect(u.dakika, 5);
  });

  test('seçilen saat günün bölümüyle okunur', () {
    final s = SaatSecimi()..sec(20, 30);
    expect(s.okunacakMetin, 'Akşam 20:30');
    expect(s.bilgi.saat, 20);
    expect(s.bilgi.dakika, 30);
    s.sec(12, 0);
    expect(s.okunacakMetin, 'Öğlen 12:00');
  });
}
