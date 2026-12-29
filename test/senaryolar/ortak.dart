/// Senaryolarda kullanılan örnek kodlar (gerçek ilaç listesinden).
library;

import 'package:ilac_asistani/ajanda.dart';

/// GS1 karekodundaki alan ayırıcı.
const String ayirici = '\u001d';

/// GS1 ilaç karekodu üretir: 01 ürün no, 17 son kullanma, 10 parti, 21 seri.
String karekod(String gtin14, DateTime skt) {
  String iki(int s) => s.toString().padLeft(2, '0');
  final tarih = '${iki(skt.year % 100)}${iki(skt.month)}${iki(skt.day)}';
  return '01${gtin14}21SERI123$ayirici'
      '17${tarih}10PARTI9';
}

/// CORASPIN 100 MG 30 ENTERIK KAPLI TABLET
const String coraspinGtin = '08699546130238';

/// MAJEZIK 100 MG 30 FILM TABLET
const String majezikGtin = '08699536090122';

/// Listede olmayan bir ürün numarası.
const String listedeOlmayanGtin = '08690000000017';

/// PAROL 500 MG 20 TABLET'in kutudaki normal barkodu (EAN-13).
const String parolBarkodu = '8699560010370';

final DateTime uzakTarih = DateTime(2027, 3, 31);

/// Telefon hafızasına hazır bir hatırlatma yazar ve numarasını döner.
Future<int> hatirlatmaEkle({
  required int saat,
  required int dakika,
  String gtin = coraspinGtin,
  String ad = 'CORASPIN 100 MG 30 ENTERIK KAPLI TABLET',
}) async {
  final depo = AjandaDeposu();
  final ajanda = await depo.yukle();
  final sonuc = ajanda.ekle(
    saat: saat,
    dakika: dakika,
    gtin: gtin,
    ilacAdi: ad,
  );
  await depo.kaydet(ajanda);
  return sonuc.hatirlatma.id;
}

/// Bildirim yükü (bildirimin içinde taşınan hatırlatma numarası).
String yuk(int id) => '{"id":$id}';
