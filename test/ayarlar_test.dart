import 'package:flutter_test/flutter_test.dart';
import 'package:ilac_asistani/ayarlar.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('iki kez dokununca dinleme varsayılan olarak kapalı', () async {
    expect(await AyarDeposu().ikiKezDokunmaAcikMi(), isFalse);
  });

  test('iki kez dokunma ayarı saklanır', () async {
    await AyarDeposu().ikiKezDokunmaAyarla(true);
    expect(await AyarDeposu().ikiKezDokunmaAcikMi(), isTrue);
  });

  test('bip varsayılan olarak açık', () async {
    expect(await AyarDeposu().bipAcikMi(), isTrue);
  });
}
