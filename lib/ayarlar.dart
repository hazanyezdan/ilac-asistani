/// Kullanıcı ayarlarının telefonda saklanması (shared_preferences).
library;

import 'package:shared_preferences/shared_preferences.dart';

class AyarDeposu {
  static const _bipAnahtari = 'bip_acik';
  static const _ikiKezDokunmaAnahtari = 'iki_kez_dokunma_dinlesin';

  /// Bip sesiyle yönlendirme açık mı? Varsayılan: açık.
  Future<bool> bipAcikMi() async =>
      (await SharedPreferences.getInstance()).getBool(_bipAnahtari) ?? true;

  Future<void> bipAyarla(bool acik) async =>
      (await SharedPreferences.getInstance()).setBool(_bipAnahtari, acik);

  /// Ekranın her yerine iki kez dokununca dinlemeye başlansın mı?
  /// Varsayılan: kapalı. Mikrofon yalnızca "Sesli komut ver" düğmesiyle
  /// açılır; isteyen kullanıcı bu hareketi ayarlardan açabilir.
  Future<bool> ikiKezDokunmaAcikMi() async =>
      (await SharedPreferences.getInstance()).getBool(_ikiKezDokunmaAnahtari) ??
      false;

  Future<void> ikiKezDokunmaAyarla(bool acik) async =>
      (await SharedPreferences.getInstance()).setBool(
        _ikiKezDokunmaAnahtari,
        acik,
      );
}
