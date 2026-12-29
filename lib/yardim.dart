/// Ekranlardaki "Yardım" tuşlarının metinleri ve ilk kullanım rehberinin
/// adımları. Hepsi kısa tutulur; tıbbi bilgi ya da öneri içermez.
library;

enum YardimEkrani { anaEkran, ayarlar, hatirlatmaKur, hatirlatmalarim, not }

/// "Dokunarak dinle" açıkken yardımın sonuna eklenen cümle.
const String dokunarakDinleAciklamasi =
    'Tuşlara bir kez dokununca adlarını söylerim, iki kez dokununca '
    'çalışırlar.';

const Map<YardimEkrani, String> yardimMetinleri = {
  YardimEkrani.anaEkran:
      'Ana ekran. En üstte kamera var; ilacın karekodunu kameraya tutunca '
      'adını ve son kullanma tarihini söylerim. Kamera kapalıysa Kamerayı aç '
      'tuşuna basın. Hatırlatma kur: son okutulan ilaç için saat seçip her '
      'gün hatırlatma kurar. Aldım: ilacınızı aldığınızı kaydeder. Tekrar '
      'söyle: son söylediğimi tekrarlar. Sesli komut ver: mikrofonu açar; '
      'komutları duymak için yardım deyin. Hatırlatmalarım: kurulu '
      'hatırlatmaları okur. Bugün ilacımı aldım mı: bugünkü kayıtları okur. '
      'Ayarlar: konuşma hızı, yazı boyutu, renkler ve diğer ayarlar. '
      'Ekranın en altında hatırlatmalarınızın listesi var.',
  YardimEkrani.ayarlar:
      'Ayarlar ekranı. Konuşma hızı: yavaş, normal ya da hızlı. Yazı boyutu: '
      'büyük ya da çok büyük. Renk teması: siyah üzerine sarı ya da siyah '
      'üzerine beyaz. Erteleme süresi: Ertele tuşunun kaç dakika sonra '
      'yeniden hatırlatacağı. Titreşim, dokunarak dinle, bip sesi ve iki kez '
      'dokununca dinle ayarlarını açıp kapatabilirsiniz. En altta ilk '
      'kullanım rehberini tekrar dinleme ve geri dönme tuşları var.',
  YardimEkrani.hatirlatmaKur:
      'Hatırlatma saati ekranı. En üstte seçili saat yazılıdır. Sabah, öğle '
      've akşam tuşları hazır saatlerdir. Saat artı ve eksi saati, dakika '
      'artı ve eksi dakikayı beşer beşer değiştirir. Not ekle ile '
      'hatırlatmaya kendi notunuzu ekleyebilirsiniz. Kaydet hatırlatmayı '
      'kurar, Vazgeç kurmadan geri döner.',
  YardimEkrani.hatirlatmalarim:
      'Hatırlatmalarım bölümü. Her satırda saat, ilacın adı ve varsa '
      'notunuz yazar. Sil tuşu o hatırlatmayı sorup siler. Not tuşu notu '
      'ekler ya da değiştirir. Listeyi baştan dinlemek için Hatırlatmalarım '
      'tuşuna basın.',
  YardimEkrani.not:
      'Not ekranı. Notunuzu kutuya klavyeyle yazabilir ya da Notu sesle '
      'söyle tuşuna basıp söyleyebilirsiniz. Kaydet notu saklar, Notu sil '
      'notu kaldırır, Vazgeç değiştirmeden geri döner. Not, hatırlatma '
      'okunurken ilacın adından sonra olduğu gibi okunur.',
};

String yardimMetni(YardimEkrani ekran, {required bool dokunarakDinle}) =>
    dokunarakDinle
    ? '${yardimMetinleri[ekran]!} $dokunarakDinleAciklamasi'
    : yardimMetinleri[ekran]!;

/// İlk kullanım rehberinin bir adımı.
typedef RehberAdimi = ({String baslik, String metin});

/// İlk kullanım rehberi: beş kısa adım.
const List<RehberAdimi> rehberAdimlari = [
  (
    baslik: 'İlaç okutma',
    metin:
        'İlacın kutusundaki karekodu telefonun arkasındaki kameraya tutun. '
        'İlacın adını ve son kullanma tarihini söylerim. Kamera kapalıysa '
        'önce Kamerayı aç tuşuna basın.',
  ),
  (
    baslik: 'Hatırlatma kur',
    metin:
        'Bir ilacı okuttuktan sonra Hatırlatma kur tuşuna basın. Saati seçin, '
        'isterseniz not ekleyin ve Kaydet tuşuna basın. Her gün o saatte '
        'bildirim gelir.',
  ),
  (
    baslik: 'Aldım',
    metin:
        'İlaç saati gelince bildirim gelir. İlacınızı aldıysanız Aldım '
        'tuşuna basın. Biraz sonra hatırlatılmasını isterseniz Ertele tuşuna '
        'basın.',
  ),
  (
    baslik: 'Hatırlatmalarım',
    metin:
        'Hatırlatmalarım tuşu kurulu hatırlatmalarınızı okur. Ekranın '
        'altındaki listeden bir hatırlatmayı silebilir ya da notunu '
        'değiştirebilirsiniz.',
  ),
  (
    baslik: 'Yardım',
    metin:
        'Her ekranda bir Yardım tuşu var; o ekrandaki tuşları anlatır. Bu '
        'rehberi Ayarlar ekranından tekrar dinleyebilirsiniz.',
  ),
];

/// Rehberin bir adımının okunacak metni: "Adım 1, toplam 5. İlaç okutma. …"
String rehberAdimMetni(int sira, {bool dokunarakDinle = false}) {
  final adim = rehberAdimlari[sira];
  final bas =
      'Adım ${sira + 1}, toplam ${rehberAdimlari.length}. ${adim.baslik}. ';
  final son = sira == rehberAdimlari.length - 1
      ? ' Bitirmek için Bitir tuşuna basın.'
      : ' Devam etmek için İleri, rehberi geçmek için Atla tuşuna basın.';
  // İlk adımda, tuşların nasıl kullanılacağı da söylenir.
  final dokunma = sira == 0 && dokunarakDinle
      ? ' $dokunarakDinleAciklamasi'
      : '';
  return '$bas${adim.metin}$dokunma$son';
}
