/// Ekranlardaki "Yardım" tuşlarının metinleri ve ilk kullanım rehberinin
/// adımları. Hepsi kısa tutulur; tıbbi bilgi ya da öneri içermez.
library;

enum YardimEkrani {
  anaEkran,
  menu,
  ayarlar,
  sesAyarlari,
  gorunumAyarlari,
  hatirlatmaAyarlari,
  hatirlatmaKur,
  hatirlatmaSaati,
  hatirlatmalarim,
  hatirlatmaAyrinti,
  not,
}

/// "Dokunarak dinle" açıkken yardımın sonuna eklenen cümle.
const String dokunarakDinleAciklamasi =
    'Tuşlara bir kez dokununca adlarını söylerim, iki kez dokununca '
    'çalışırlar.';

/// Bütün ekranlarda aynı olan tuş yerleri.
const String tusYerleri =
    'Geri tuşu hep sol üst köşede, Yardım tuşu hep sağ üst köşededir. '
    'Ekranın ana işlemi en alttadır.';

const Map<YardimEkrani, String> yardimMetinleri = {
  YardimEkrani.anaEkran:
      'Ana ekran. En üstte kamera var; ilacın karekodunu kameraya tutunca '
      'adını miligramıyla birlikte ve son kullanma tarihini söylerim. Altında '
      'dört tuş '
      'var. Sol üstte Hatırlatma kur: son okutulan ilaç için saat seçer. '
      'Hatırlatma gelince bu tuş Ertele olur. Sağ üstte Aldım: ilacınızı '
      'aldığınızı kaydeder. Ortada Tekrar söyle: son söylediğimi tekrarlar. '
      'En altta Sesli komut ver: mikrofonu açar; komutları duymak için '
      'yardım deyin. Sol üst köşedeki Menü tuşunda Hatırlatmalarım, Bugün '
      'ilacımı aldım mı, Fener ve Ayarlar var.',
  YardimEkrani.menu:
      'Menü. Hatırlatmalarım: kurulu hatırlatmaları açar. Bugün ilacımı '
      'aldım mı: bugünkü kayıtları okur. Fener: telefonun ışığını açar ya '
      'da kapatır ve kameraya döner. Ayarlar: konuşma hızı, yazı boyutu, '
      'renkler ve hatırlatma ayarları. Ana ekrana dönmek için sol üstteki '
      'Geri tuşuna basın.',
  YardimEkrani.ayarlar:
      'Ayarlar ekranı. Ses ve dokunma: konuşma hızı, dokunarak dinle, iki '
      'kez dokununca dinle ve bip sesi. Görünüm: yazı boyutu ve renkler. '
      'Hatırlatmalar: erteleme süresi, 10 dakika sonra tekrar hatırlatma ve '
      'titreşim. En altta ilk kullanım rehberi var.',
  YardimEkrani.sesAyarlari:
      'Ses ve dokunma ayarları. Konuşma hızı tuşu her basışta sonraki hıza '
      'geçer: yavaş, normal, hızlı. Dokunarak dinle, iki kez dokununca dinle '
      've bip sesiyle yönlendirme tuşları açıp kapatır.',
  YardimEkrani.gorunumAyarlari:
      'Görünüm ayarları. Yazı boyutu ve renk teması tuşları her basışta '
      'sonraki seçeneğe geçer.',
  YardimEkrani.hatirlatmaAyarlari:
      'Hatırlatma ayarları. Erteleme süresi tuşu her basışta sonraki süreye '
      'geçer: 5, 10 ya da 15 dakika. 10 dakika sonra tekrar hatırlat açıksa, '
      'Aldım denmezse bir kez daha hatırlatırım. Titreşimi de buradan açıp '
      'kapatabilirsiniz.',
  YardimEkrani.hatirlatmaKur:
      'Hatırlatma kur ekranı. Ortada hatırlatma kurulacak ilaçlar ve saat '
      'yazılıdır. Saat tuşu saati değiştirir. Başka ilaç ekle tuşu kameraya '
      'döner; okuttuğunuz kutu listeye eklenir ve hepsine aynı saatte '
      'hatırlatma kurulur. Son ekleneni çıkar tuşu son eklenen ilacı '
      'listeden çıkarır. En alttaki Kaydet hatırlatmaları kurar. Kurmadan '
      'çıkmak için sol üstteki Geri tuşuna basın.',
  YardimEkrani.hatirlatmaSaati:
      'Hatırlatma saati ekranı. Ortada seçili saat yazılıdır. Hazır saat '
      'tuşu sırayla sabah, öğle ve akşam saatlerini seçer. Daha erken ve '
      'Daha geç tuşları saati 15 dakika değiştirir. En alttaki Tamam saati '
      'seçer. Saati değiştirmeden dönmek için sol üstteki Geri tuşuna basın.',
  YardimEkrani.hatirlatmalarim:
      'Hatırlatmalarım ekranı. Önce kaç hatırlatmanız olduğunu söylerim. '
      'En alttaki Hepsini oku tuşu hepsini tek tek okur. Bir hatırlatmanın '
      'notunu değiştirmek ya da onu silmek için listede üstüne basın. '
      'Sildikten sonra kısa bir süre Geri al tuşu çıkar.',
  YardimEkrani.hatirlatmaAyrinti:
      'Hatırlatma ekranı. Saat, ilacın adı ve miligramı, varsa notunuz yazar. '
      'Sil tuşu sorduktan sonra siler; kısa bir süre geri alabilirsiniz. En '
      'alttaki tuş notu ekler ya da değiştirir.',
  YardimEkrani.not:
      'Not ekranı. Notunuzu kutuya klavyeyle yazabilir ya da Notu sesle '
      'söyle tuşuna basıp söyleyebilirsiniz. Notu sil notu kaldırır. En '
      'alttaki Kaydet notu saklar. Değiştirmeden çıkmak için sol üstteki '
      'Geri tuşuna basın. Not, hatırlatma okunurken ilacın adından sonra '
      'okunur.',
};

String yardimMetni(YardimEkrani ekran, {required bool dokunarakDinle}) {
  final metin = ekran == YardimEkrani.anaEkran
      ? yardimMetinleri[ekran]!
      : '${yardimMetinleri[ekran]!} $tusYerleri';
  return dokunarakDinle ? '$metin $dokunarakDinleAciklamasi' : metin;
}

/// İlk kullanım rehberinin bir adımı.
typedef RehberAdimi = ({String baslik, String metin});

/// İlk kullanım rehberi: beş kısa adım.
const List<RehberAdimi> rehberAdimlari = [
  (
    baslik: 'İlaç okutma',
    metin:
        'İlacın kutusundaki karekodu telefonun arkasındaki kameraya tutun. '
        'İlacın adını miligramıyla birlikte ve son kullanma tarihini '
        'söylerim. Kod bulunamazsa nasıl tutacağınızı söylerim. Kamera '
        'kapalıysa önce Kamerayı aç tuşuna basın.',
  ),
  (
    baslik: 'Hatırlatma kur',
    metin:
        'Bir ilacı okuttuktan sonra Hatırlatma kur tuşuna basın. Saati seçin '
        've en alttaki Kaydet tuşuna basın. Her gün o saatte bildirim gelir.',
  ),
  (
    baslik: 'Aldım',
    metin:
        'İlaç saati gelince bildirim gelir. İlacınızı aldıysanız Aldım '
        'tuşuna basın. Biraz sonra hatırlatılmasını isterseniz Ertele tuşuna '
        'basın. Aldım demezseniz 10 dakika sonra bir kez daha hatırlatırım.',
  ),
  (
    baslik: 'Hatırlatmalarım',
    metin:
        'Sol üst köşedeki Menü tuşunda Hatırlatmalarım var. Orada bir '
        'hatırlatmanın üstüne basıp notunu değiştirebilir ya da onu '
        'silebilirsiniz.',
  ),
  (
    baslik: 'Yardım',
    metin:
        'Her ekranda sağ üst köşede Yardım tuşu var; o ekrandaki tuşları '
        'anlatır. Geri tuşu hep sol üst köşede, ana işlem hep en alttadır. Bu '
        'rehberi Ayarlar ekranından tekrar dinleyebilirsiniz.',
  ),
];

/// Rehberin bir adımının okunacak metni: "Adım 1, toplam 5. İlaç okutma. …"
String rehberAdimMetni(int sira, {bool dokunarakDinle = false}) {
  final adim = rehberAdimlari[sira];
  final bas =
      'Adım ${sira + 1}, toplam ${rehberAdimlari.length}. ${adim.baslik}. ';
  final son = sira == rehberAdimlari.length - 1
      ? ' Bitirmek için en alttaki Bitir tuşuna basın.'
      : ' Devam etmek için en alttaki İleri tuşuna basın.'
            '${sira == 0 ? ' Rehberi kapatmak için sol üstteki Geri tuşuna '
                      'basın.' : ''}';
  // İlk adımda, tuşların nasıl kullanılacağı da söylenir.
  final dokunma = sira == 0 && dokunarakDinle
      ? ' $dokunarakDinleAciklamasi'
      : '';
  return '$bas${adim.metin}$dokunma$son';
}
