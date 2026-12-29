/// Kullanıcının söylediği cümleden komut çıkaran saf Dart kodu.
library;

import 'saat_ayristir.dart';
import 'turkce.dart';
import 'yazi_eslestirme.dart' show harfFarki;

enum KomutTuru {
  tekrar,
  fenerAc,
  fenerKapat,
  ajandaOku,
  hatirlatmaKur,
  hatirlatmaSil,
  aldim,
  alimSorgula,
  ertele,
  kameraIzni,
  yardim,
  sus,
  bipAc,
  bipKapat,
  geriAl,
  ayrintiOku,
  notEkle,
  ilacEkle,
  ayar,
  ayarlariAc,
  menuAc,
  rehber,
  bilinmiyor,
}

/// Sesle değiştirilebilen ayarlar.
enum SesliAyar {
  konusmaHizi,
  yaziBoyutu,
  renkTemasi,
  ertelemeSuresi,
  tekrarHatirlatma,
  titresim,
  dokunarakDinle,
  ikiKezDokunma,
}

class Komut {
  const Komut(
    this.tur, {
    this.saat,
    this.ayar,
    this.acik,
    this.secenek,
    this.ayrinti = false,
    this.coklu = false,
  });

  final KomutTuru tur;

  /// Cümlede bir saat geçiyorsa (ör. "dokuzdaki hatırlatmayı sil").
  final SaatBilgisi? saat;

  /// [KomutTuru.ayar] için hangi ayar.
  final SesliAyar? ayar;

  /// Aç/kapat ayarlarında istenen durum.
  final bool? acik;

  /// Seçenekli ayarlarda istenen seçenek ("yavaş", "çok büyük", "15");
  /// `null` ise sonraki seçeneğe geçilir.
  final String? secenek;

  /// "Bugün ilacımı aldım mı, ayrıntılı" gibi: kısa özet yerine hepsi.
  final bool ayrinti;

  /// "Okuttuğum ilaçların hepsi için dokuzda hatırlat": son okutulan
  /// bütün ilaçlara aynı saatte hatırlatma.
  final bool coklu;
}

enum Yanit { evet, hayir, belirsiz }

const Set<String> _hayirKelimeleri = {
  'hayır',
  'hayir',
  'istemiyorum',
  'istemem',
  'iptal',
  'vazgeç',
  'vazgeçtim',
  'yok',
  'onaylamıyorum',
  'kalsın',
  'kurma',
  'silme',
};

const Set<String> _evetKelimeleri = {
  'evet',
  'tamam',
  'olur',
  'onaylıyorum',
  'onayla',
  'onay',
  'isterim',
  'istiyorum',
  'peki',
  'aynen',
  'tabii',
  'tabi',
  'elbette',
  'kur',
  'kurulsun',
  'sil',
  'silinsin',
};

/// Evet/hayır sorusuna verilen cevabı anlar. "Hayır" önce aranır ki
/// "istemiyorum" gibi cevaplar yanlışlıkla evet sayılmasın.
Yanit yanitiAnla(String cumle) {
  final k = kelimeler(cumle);
  if (k.any(_hayirKelimeleri.contains)) return Yanit.hayir;
  if (k.any(_evetKelimeleri.contains)) return Yanit.evet;
  // Konuşma tanıma kısa cevaplarda bir harfi yanlış yazabilir
  // ("hayır" → "ayır", "evet" → "evvet").
  if (k.any((w) => _birHarfFarkli(w, 'hayır') || _birHarfFarkli(w, 'hayir'))) {
    return Yanit.hayir;
  }
  if (k.any((w) => _birHarfFarkli(w, 'evet'))) return Yanit.evet;
  return Yanit.belirsiz;
}

/// [kelime], [hedef]ten en fazla bir harf farklı mı? Çok kısa kelimeler
/// ("eve" gibi gerçek kelimeler) yanlış eşleşmesin diye en az 4 harf gerekir.
bool _birHarfFarkli(String kelime, String hedef) =>
    kelime.length >= 4 &&
    (kelime.length - hedef.length).abs() <= 1 &&
    harfFarki(kelime, hedef, sinir: 1) <= 1;

bool _baslayan(List<String> k, List<String> onekler) =>
    k.any((kelime) => onekler.any(kelime.startsWith));

const Set<String> _soruEkleri = {'mı', 'mi', 'mu', 'mü', 'mıyım', 'miyim'};
const List<String> _almaFiilleri = ['aldım', 'aldim', 'içtim', 'ictim'];

/// "Bugün ilacımı aldım mı?", "ilacımı içtim mi", "bugün neleri aldım",
/// "ilaç geçmişim" gibi soruları tanır.
bool alimSorusuMu(List<String> k) {
  final almaFiili = _baslayan(k, _almaFiilleri);
  // "aldım mı" ya da bitişik yazılmış "aldımmı".
  final soruEki =
      k.any(_soruEkleri.contains) ||
      k.any(
        (w) =>
            _almaFiilleri.any(w.startsWith) &&
            _soruEkleri.any((e) => w.endsWith(e) && w.length > e.length + 3),
      );
  if (almaFiili && soruEki) return true;
  final soruKelimesi = _baslayan(k, ['ne', 'hangi', 'kaç']);
  if (almaFiili && soruKelimesi) return true;
  return _baslayan(k, ['geçmiş']) && _baslayan(k, ['ilaç', 'alım', 'alim']);
}

bool? _acKapa(List<String> k) {
  if (_baslayan(k, ['kapa', 'kapat', 'istemiyorum', 'durdur', 'sustur'])) {
    return false;
  }
  if (_baslayan(k, ['aç', 'ac', 'istiyorum', 'başlat'])) return true;
  return null;
}

/// Ayar komutları ("titreşimi kapat", "daha yavaş konuş", "yazıları
/// büyüt", "erteleme süresini 15 dakika yap", "tekrar hatırlatmayı kapat").
Komut? _ayarKomutu(List<String> k) {
  final acik = _acKapa(k);
  Komut ayar(SesliAyar a, {bool? acik, String? secenek}) =>
      Komut(KomutTuru.ayar, ayar: a, acik: acik, secenek: secenek);

  if (_baslayan(k, ['titreş'])) {
    return ayar(SesliAyar.titresim, acik: acik ?? true);
  }
  if (_baslayan(k, ['dokunarak'])) {
    return ayar(SesliAyar.dokunarakDinle, acik: acik ?? true);
  }
  if ((k.contains('iki') && _baslayan(k, ['kez', 'kere'])) ||
      _baslayan(k, ['çift'])) {
    if (_baslayan(k, ['dokun'])) {
      return ayar(SesliAyar.ikiKezDokunma, acik: acik ?? true);
    }
  }
  if (_baslayan(k, ['tekrar']) && _baslayan(k, ['hatırlat']) && acik != null) {
    return ayar(SesliAyar.tekrarHatirlatma, acik: acik);
  }
  if (_baslayan(k, ['erteleme']) && _baslayan(k, ['süre', 'sure', 'dakika'])) {
    final metin = k.join(' ');
    final secenek = metin.contains('15') || metin.contains('on beş')
        ? '15'
        : metin.contains('10') || RegExp(r'\bon\b').hasMatch(metin)
        ? '10'
        : metin.contains('5') || metin.contains('beş')
        ? '5'
        : null;
    return ayar(SesliAyar.ertelemeSuresi, secenek: secenek);
  }
  final konusma = _baslayan(k, ['konuş', 'konus', 'hız', 'hiz', 'oku']);
  if (konusma && _baslayan(k, ['yavaş', 'yavas'])) {
    return ayar(SesliAyar.konusmaHizi, secenek: 'yavaş');
  }
  if (konusma && _baslayan(k, ['hızlı', 'hizli', 'çabuk'])) {
    return ayar(SesliAyar.konusmaHizi, secenek: 'hızlı');
  }
  if (konusma && _baslayan(k, ['normal'])) {
    return ayar(SesliAyar.konusmaHizi, secenek: 'normal');
  }
  if (_baslayan(k, ['konuşma', 'konusma']) && _baslayan(k, ['hız', 'hiz'])) {
    return ayar(SesliAyar.konusmaHizi);
  }
  if (_baslayan(k, ['yazı', 'yazi', 'harf'])) {
    if (_baslayan(k, ['küçült', 'küçük', 'kucult'])) {
      return ayar(SesliAyar.yaziBoyutu, secenek: 'büyük');
    }
    if (_baslayan(k, ['büyüt', 'buyut', 'çok', 'daha'])) {
      return ayar(SesliAyar.yaziBoyutu, secenek: 'çok büyük');
    }
    if (_baslayan(k, ['boyut', 'değiştir'])) {
      return ayar(SesliAyar.yaziBoyutu);
    }
  }
  if (_baslayan(k, ['renk', 'tema'])) {
    return ayar(
      SesliAyar.renkTemasi,
      secenek: _baslayan(k, ['sarı', 'sari'])
          ? 'sarı'
          : _baslayan(k, ['beyaz'])
          ? 'beyaz'
          : null,
    );
  }
  return null;
}

/// Cümleyi bir komuta çevirir.
Komut komutuTani(String cumle) {
  final k = kelimeler(cumle);
  if (k.isEmpty) return const Komut(KomutTuru.bilinmiyor);
  final saat = saatiAyikla(cumle);
  final hatirlatmaGeciyor = _baslayan(k, ['hatırlat', 'alarm', 'ajanda']);

  // "Silmeyi geri al" "sil" komutundan önce denenir.
  if (k.contains('geri') && _baslayan(k, ['al'])) {
    return const Komut(KomutTuru.geriAl);
  }
  final ayrinti =
      _baslayan(k, ['ayrıntı', 'ayrinti', 'detay']) ||
      (k.contains('hepsini') && _baslayan(k, ['oku', 'söyle', 'say'])) ||
      k.join(' ').contains('tek tek');
  final ayarKomutu = _ayarKomutu(k);
  if (ayarKomutu != null) return ayarKomutu;

  // "Notu sil", "not ekle": not ekranı açılır (silme orada onaylanır).
  if (k.any((w) => w == 'not' || w.startsWith('notu') || w == 'nota')) {
    return Komut(KomutTuru.notEkle, saat: saat);
  }
  // "Başka ilaç ekle": birden fazla ilaca tek seferde hatırlatma için.
  if (_baslayan(k, ['ekle']) &&
      _baslayan(k, ['ilaç', 'ilac', 'başka', 'baska', 'kutu'])) {
    return const Komut(KomutTuru.ilacEkle);
  }
  if (_baslayan(k, ['sil']) || (k.contains('iptal') && hatirlatmaGeciyor)) {
    return Komut(KomutTuru.hatirlatmaSil, saat: saat);
  }
  // "Bugün ilacımı aldım mı?" soru olduğu için "aldım" kaydından önce denenir.
  if (alimSorusuMu(k)) {
    return Komut(KomutTuru.alimSorgula, ayrinti: ayrinti);
  }
  if (ayrinti) return const Komut(KomutTuru.ayrintiOku);
  if (_baslayan(k, ['aldım', 'aldim', 'içtim', 'ictim'])) {
    return const Komut(KomutTuru.aldim);
  }
  if (_baslayan(k, ['ertele'])) return const Komut(KomutTuru.ertele);
  // "Okuttuğum ilaçların hepsi için dokuzda hatırlat" ("okut" kelimesi
  // ajanda okumayla karışmasın diye önce denenir).
  if (hatirlatmaGeciyor &&
      _baslayan(k, ['hepsi', 'tümü', 'tümün', 'ikisi', 'ilaçlar', 'ilaclar'])) {
    return Komut(KomutTuru.hatirlatmaKur, saat: saat, coklu: true);
  }
  if (_baslayan(k, ['ajanda']) ||
      (hatirlatmaGeciyor &&
          _baslayan(k, ['oku', 'söyle', 'neler', 'listele', 'say']))) {
    return const Komut(KomutTuru.ajandaOku);
  }
  if (hatirlatmaGeciyor) return Komut(KomutTuru.hatirlatmaKur, saat: saat);
  // "bip sesini kapat" fener ya da "sus" komutlarından önce denenir.
  if (_baslayan(k, ['bip', 'bib'])) {
    return _baslayan(k, ['kapa', 'sus', 'kes', 'durdur', 'istemiyorum'])
        ? const Komut(KomutTuru.bipKapat)
        : const Komut(KomutTuru.bipAc);
  }
  if (_baslayan(k, ['fener', 'ışık', 'ışığ', 'lamba', 'flaş'])) {
    if (_baslayan(k, ['kapa', 'söndür'])) {
      return const Komut(KomutTuru.fenerKapat);
    }
    return const Komut(KomutTuru.fenerAc);
  }
  if (_baslayan(k, ['tekrar', 'yinele', 'yeniden', 'anlamadım']) ||
      k.join(' ').contains('bir daha')) {
    return const Komut(KomutTuru.tekrar);
  }
  if (_baslayan(k, ['kamera'])) return const Komut(KomutTuru.kameraIzni);
  if (_baslayan(k, ['ayar'])) return const Komut(KomutTuru.ayarlariAc);
  if (_baslayan(k, ['menü', 'menu'])) return const Komut(KomutTuru.menuAc);
  if (_baslayan(k, ['rehber'])) return const Komut(KomutTuru.rehber);
  if (_baslayan(k, ['yardım', 'komut', 'yapabil'])) {
    return const Komut(KomutTuru.yardim);
  }
  if (_baslayan(k, ['sus', 'yeter', 'sessiz']) ||
      (k.contains('dur') || k.contains('durdur'))) {
    return const Komut(KomutTuru.sus);
  }
  return const Komut(KomutTuru.bilinmiyor);
}
