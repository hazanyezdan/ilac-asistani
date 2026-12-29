import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilac_asistani/tema.dart';

void main() {
  test('kontrast oranı hesabı bilinen değerleri verir', () {
    expect(
      kontrastOrani(const Color(0xFFFFFFFF), const Color(0xFF000000)),
      closeTo(21, 0.01),
    );
    expect(kontrastOrani(Renkler.yazi, Renkler.yazi), closeTo(1, 0.001));
  });

  for (final cift in renkCiftleri) {
    test('${cift.ad}: en az ${cift.enAz}:1', () {
      expect(
        kontrastOrani(cift.on, cift.zemin),
        greaterThanOrEqualTo(cift.enAz),
      );
    });
  }

  test('yazılar en az 22 punto, düğmeler en az 72 piksel', () {
    expect(YaziBoyutu.normal, greaterThanOrEqualTo(22));
    expect(enKucukDugmeYuksekligi, greaterThanOrEqualTo(72));
  });
}
