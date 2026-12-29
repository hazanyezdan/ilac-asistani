# İlaç Asistanı – Test Raporu

Bu rapor, "İlaç Asistanı" uygulamasının otomatik testlerle nasıl denendiğini
ve uygulamanın her durumda **tam olarak ne söylediğini** anlatır.
İlk turda uygulamanın kodu (`lib/` klasörü) **hiç değiştirilmeden** test
edildi ve bulgular yazıldı. Ardından, isteğiniz üzerine bulunan hatalar
düzeltildi (bölüm 5) ve bütün testler yeniden çalıştırıldı. Bu rapordaki
sayılar ve dökümler **düzeltmelerden sonraki** hâli gösterir.

- Test tarihi: 29 Aralık 2026
- Denenen kod: `claude/lucid-shannon-ep8cbt` dalı. İlk tur `8611617`,
  düzeltmelerden sonra `9426ea2`.
- Flutter 3.50.4 (Dart 3.14.4), Linux bilgisayar. Testler Türkiye saatiyle
  (`TZ=Europe/Istanbul`) çalıştırıldı. Senaryolar UTC saatiyle de denendi ve
  yine geçti.

---

## 1. Özet

| | Sonuç |
| --- | --- |
| Toplam test | **239** (eski 190 + 42 senaryo testi + düzeltmeler için 7 yeni test) |
| Geçen | **239** |
| Başarısız | **0** |
| Kod kapsamı | **%88,6** (1.738 satırın 1.539'u). Yeni testlerden önce %79,0'du. |
| `flutter analyze` | **Hata ve uyarı yok.** 5 bilgi notu var; hepsi aynı not: "`package:flutter/material.dart` eski, yerine `material_ui` kullanın". Bu not bilgisayardaki Flutter'ın projeden yeni olmasından geliyor, uygulamayı etkilemiyor. |
| `flutter pub get` | Sorunsuz. |

**Kısaca:** Uygulamanın var olan bütün özellikleri testlerde beklendiği gibi
çalıştı. Kodda **çökme ya da yanlış bilgi** bulunmadı. İlk turda bir kullanım
eksiği (aynı saatte iki ilaç varken sesle silinemiyordu) ve üç küçük
tutarsızlık bulundu; **dördü de düzeltildi** (bölüm 5). İstenen bazı
özellikler uygulamada **yok** (bölüm 6).

---

## 2. Nasıl test edildi?

Testler bilgisayarda çalışır; gerçek telefon kullanılmaz. Telefona bağlı
parçalar **sahte** parçalarla değiştirildi
(`test/senaryolar/sahte_telefon.dart`):

| Telefon parçası | Sahte parça ne yapıyor |
| --- | --- |
| Ses motoru (metin okuma) | Uygulamanın söylediği her cümleyi sırayla kaydediyor. |
| TalkBack | "TalkBack açık" durumu taklit ediliyor; TalkBack'e verilen duyurular da kaydediliyor. |
| Mikrofon (konuşma tanıma) | Mikrofon her açıldığında, testin belirlediği cümleyi kullanıcı söylemiş gibi uygulamaya veriyor (ör. "her gün saat dokuzda hatırlat", sonra "evet"). |
| Kamera (karekod tarayıcı) | Gerçek tarayıcının gönderdiği biçimde karekod/barkod okuması gönderiyor. Böylece okuma, uygulamanın gerçek kamera yolundan geçiyor. |
| Bildirimler | Kurulan her bildirimi (numara, saat, başlık, metin) ve iptal edilenleri kaydediyor. Bildirime ya da bildirimdeki düğmeye dokunmayı taklit edebiliyor. |
| İzinler | Kamera ve mikrofon izni pencerelerini taklit ediyor; hangi iznin ne zaman istendiğini kaydediyor. |
| Titreşim | Titreşim isteklerini kaydediyor. |

İlaç adları için uygulamanın **gerçek ilaç listesi** (`assets/ilaclar.tsv`,
18.241 ilaç) kullanıldı.

Her senaryo bittiğinde iki şey otomatik denetleniyor:
1. Konuşma dökümü `build/senaryo_dokumleri/` klasörüne yazılıyor (bu rapordaki
   dökümler oradan alındı).
2. Söylenen hiçbir cümlede doz önerisi ya da tıbbi tavsiye olmadığı
   denetleniyor (bölüm 4, senaryo l).

---

## 3. Mevcut kontroller

### 3.1 Test dosyaları

| Dosya | Ne test ediliyor | Test | Sonuç |
| --- | --- | ---: | --- |
| `test/ajanda_test.dart` | Ajanda: ekleme, silme, sıralama, okuma metni | 18 | Geçti |
| **Yeni:** `test/bulgu_duzeltmeleri_test.dart` | Ada göre silme seçimi, büyük harf, bildirim saat dilimi | 7 | Geçti |
| `test/alim_ve_skt_test.dart` | "Aldım" kayıtları, son kullanma uyarıları | 28 | Geçti |
| `test/ayarlar_test.dart` | Ayarların saklanması | 3 | Geçti |
| `test/bip_test.dart` | Bip aralığı hesaplama | 12 | Geçti |
| `test/duyurucu_test.dart` | Ses motoru / TalkBack seçimi | 8 | Geçti |
| `test/ekran_test.dart` | Ekran düzeni, tuşlar, kendiliğinden konuşmama | 24 | Geçti |
| `test/ilac_tanima_test.dart` | İlaç adı, kısa ad, kutu yazısından tahmin | 24 | Geçti |
| `test/karekod_test.dart` | Karekod çözme | 6 | Geçti |
| `test/komutlar_test.dart` | Sesli komutları anlama | 23 | Geçti |
| `test/saat_ayristir_test.dart` | Söylenen saati anlama | 26 | Geçti |
| `test/saat_secici_test.dart` | Saat seçme ekranı | 5 | Geçti |
| `test/tema_test.dart` | Renk kontrastları | 13 | Geçti |
| **Yeni:** `test/senaryolar/a_…` – `l_…` | Uçtan uca senaryolar (bölüm 4) | 42 | Geçti |
| **Toplam** | | **239** | **Hepsi geçti** |

### 3.2 Dosya dosya kod kapsamı

"Kapsam", testler çalışırken o dosyadaki satırların yüzde kaçının en az bir kez
çalıştığını gösterir.

| Dosya | Çalışan satır | Kapsam |
| --- | ---: | ---: |
| `lib/ajanda.dart` | 190 / 191 | %99,5 |
| `lib/ayarlar.dart` | 8 / 8 | %100 |
| `lib/bip.dart` | 33 / 33 | %100 |
| `lib/cihaz.dart` | 0 / 5 | %0 |
| `lib/dugmeler.dart` | 59 / 60 | %98,3 |
| `lib/duyurucu.dart` | 38 / 38 | %100 |
| `lib/hatirlatma_servisi.dart` | 121 / 135 | %89,6 |
| `lib/ilac_veritabani.dart` | 63 / 66 | %95,5 |
| `lib/karekod.dart` | 97 / 99 | %98,0 |
| `lib/komutlar.dart` | 45 / 45 | %100 |
| `lib/main.dart` | 476 / 605 | %78,7 |
| `lib/saat_ayristir.dart` | 98 / 102 | %96,1 |
| `lib/saat_secici.dart` | 95 / 95 | %100 |
| `lib/ses.dart` | 62 / 84 | %73,8 |
| `lib/tema.dart` | 16 / 16 | %100 |
| `lib/turkce.dart` | 40 / 40 | %100 |
| `lib/yazi_eslestirme.dart` | 73 / 75 | %97,3 |
| `lib/yazi_okuyucu.dart` | 1 / 17 | %5,9 |
| `lib/zamanlama.dart` | 24 / 24 | %100 |
| **Toplam** | **1.539 / 1.738** | **%88,6** |

Kapsamı düşük kalan yerler ve nedenleri:
- `yazi_okuyucu.dart` (%5,9): Kutunun fotoğrafını çekip yazısını okuyan kısım.
  Gerçek kamera ve Google ML Kit gerektirdiği için bilgisayarda çalışmıyor.
  Fotoğraftan çıkan yazının ilaç adıyla eşleştirilmesi ise ayrıca test edildi
  (`yazi_eslestirme.dart` %97,3).
- `cihaz.dart` (%0): Telefona özel küçük kod (bip sesi çalma, ses ayarlarını
  açma). Yalnızca telefonda çalışıyor.
- `ses.dart` (%73,8): Konuşma tanımanın hata verip yeniden denediği kısımlar
  (ör. "tanıyıcı meşgul" hatası). Bunlar ancak gerçek telefonda oluşuyor.
- `main.dart` (%78,7): Kalan satırların çoğu izin reddedilince söylenen
  cümleler, fener, ve gerçek zamana bağlı "10 saniye / 15 saniye" kendiliğinden
  konuşma kısımları (bölüm 7).

---

## 4. Özellik tablosu

| Özellik | Hangi testler | Sonuç |
| --- | --- | --- |
| a. Karekod okutma: listede olan ilaç | a1, `karekod_test`, `ilac_tanima_test` | Geçti |
| a. Listede olmayan ilaç | a2 | Geçti |
| a. Tarihi geçmiş ilaç | a3, `karekod_test` | Geçti |
| a. Tarihine 30 günden az kalmış ilaç | a4, `alim_ve_skt_test` | Geçti |
| a. Normal barkod | a5 | Geçti |
| a. Aynı kutu 5 saniye içinde tekrar söylenmez | a6 | Geçti |
| b. "Hatırlatma kur" tuşuyla saat seçip kurma | b1, b3, `saat_secici_test`, `ekran_test` | Geçti |
| b. İlaç okutulmadan "Hatırlatma kur" | b2 | Geçti |
| c. Sesle: "her gün saat dokuzda hatırlat" | c1 | Geçti |
| c. Sesle: "akşam sekizde" | c2 | Geçti |
| c. Sesle: "dokuz buçukta" | c3 | Geçti |
| c. Anlaşılmayan cümle | c4, c5 | Geçti |
| c. Onayda saati değiştirme ("hayır, akşam dokuzda") | c6 | Geçti |
| d. Bildirim kurulan saatte, 10 ve 20 dakika sonra | d1 | Geçti |
| d. "Aldım" sonrası bugünün tekrarlarının iptali | d2, d4 | Geçti (d4'teki cümle farkı düzeltildi) |
| d. "Ertele" ile ertelenmesi | d3 | Geçti (süre sabit 10 dakika) |
| d. Erteleme süresini **seçme** | — | **Uygulamada yok** (süre hep 10 dakika) |
| e. Ajanda: listeleme ve sesli okuma | e1, e2, `ajanda_test` | Geçti |
| e. Ajanda: silme (tuşla ve sesle) | e3, e4 | Geçti |
| e. Aynı saatte iki hatırlatma varken sorulan soru | e4 (09:00 ve 21:00), e5 ve e6 (ikisi de 09:00), `bulgu_duzeltmeleri_test` | Geçti (ilk turda bulunan eksik düzeltildi, bölüm 5.1) |
| f. Doğru ilaç kontrolü: doğru ve yanlış kutu | f1, f2, `alim_ve_skt_test` | Geçti |
| g. "Bugün ilacımı aldım mı?" | g1, g2, `alim_ve_skt_test` | Geçti |
| h. Bip ve "iki kez dokununca dinle" ayarları, yeniden açılınca korunması | h1, h2, `ayarlar_test` | Geçti |
| h. Konuşma hızı ayarı | — | **Uygulamada yok** |
| h. Yazı boyutu ayarı | — | **Uygulamada yok** (telefonun kendi yazı boyutu ayarına uyuyor; `ekran_test` 1×, 1,5×, 2× boyutta taşma olmadığını doğruluyor) |
| h. Renk teması ayarı | — | **Uygulamada yok** (tek, yüksek kontrastlı koyu tema; `tema_test`) |
| h. Erteleme süresi ayarı | — | **Uygulamada yok** |
| h. Titreşim ayarı | — | **Uygulamada yok** (titreşim hep açık) |
| i. "Dokunarak dinle": tek dokunuşta tuş adı, çift dokunuşta çalıştırma | — | **Uygulamada yok** (bu davranışı telefonun TalkBack'i sağlıyor) |
| i. Ekrana iki kez dokununca dinleme (uygulamadaki benzer özellik) | i1, `ekran_test` | Geçti |
| i. TalkBack açıkken konuşmanın TalkBack'e verilmesi | i2, `duyurucu_test` | Geçti |
| i. TalkBack açılınca iki kez dokunma modunun kendiliğinden kapanması | i3 | **Uygulamada yok** (ayar zaten varsayılan olarak kapalı; açılırsa uygulama kendisi kapatmıyor) |
| j. Yardım tuşu | — | **Uygulamada yok** (yardım yalnızca "yardım" sesli komutuyla) |
| j. "Yardım" sesli komutu | j1 | Geçti |
| j. İlk kullanım rehberi | j2 | **Uygulamada yok** (ilk açılışta yalnızca "İlaç Asistanı hazır." diyor) |
| k. Okuttuktan sonra kendiliğinden soru sormama, mikrofonu açmama | k1, k2, k3, `ekran_test` | Geçti |
| l. Hiçbir cümlede doz önerisi / tıbbi tavsiye olmaması | l1, l2, l3 ve her senaryonun sonundaki otomatik denetim | Geçti |

---

## 5. Başarısız testler ve bulunan hatalar

**Başarısız test yok.** İlk turda (kod değiştirilmeden) aşağıdaki bulgular
çıktı. İsteğiniz üzerine hepsi düzeltildi; düzeltmeler `9426ea2` commit'inde
(PR #7'nin dalı) ve her biri testlerle doğrulandı.

| # | Bulgu | Dosya | Durum |
| --- | --- | --- | --- |
| 5.1 | Aynı saatte iki ilaç varken sesle silinemiyordu | `lib/main.dart`, `lib/ajanda.dart` | Düzeltildi |
| 5.2 | Bildirimdeki "Aldım" ile ekrandaki "Aldım" farklı cümle söylüyordu | `lib/main.dart` | Düzeltildi |
| 5.3 | Ajanda metninde cümleler küçük harfle başlıyordu | `lib/ajanda.dart`, `lib/main.dart`, `lib/turkce.dart` | Düzeltildi |
| 5.4 | Bildirimler sabit Türkiye saatiyle kuruluyordu | `lib/hatirlatma_servisi.dart` | Düzeltildi |
| 5.5 | Belgelerde eski bilgi | `OZELLIKLER.md`, `README.md` | Düzeltildi |

### 5.1 Aynı saatte iki ilaç varken sesle silme
- **Senaryo:** e5. Saat 09:00'da hem Coraspin hem Majezik hatırlatması var.
  Kullanıcı "dokuzdaki hatırlatmayı sil" diyor.
- **Önce:** Uygulama "Sabah ya da akşam diyerek saati tekrar söyler misiniz?"
  diye soruyordu. İki hatırlatma aynı saatte olduğu için soru işe yaramıyor,
  sonunda "Silinecek hatırlatmayı bulamadım, hiçbir şey silmedim." diyordu.
- **Şimdi:** *"Saat 09:00 için 2 hatırlatma var: Coraspin 100 miligram ve
  Majezik 100 miligram. Hangisini silmek istiyorsunuz? İlacın adını
  söyleyin."* "Majezik olanı" denince onay sorup yalnızca Majezik'i siliyor
  (e5). İlacın adı anlaşılmazsa yine hiçbir şey silinmiyor (e6).
  Ad eşleştirme Türkçe harf ve büyük/küçük harf farklarını yok sayıyor
  ("CORASPIN", "coraspini" aynı ilaç).

### 5.2 "Aldım" sonrası aynı cümle
- **Önce:** Ekrandaki "Aldım": *"Kaydedildi. Coraspin 100 miligram için
  bugünkü tekrar hatırlatmalarını iptal ettim."*; bildirimdeki "Aldım"
  (uygulama açıkken): *"Kaydedildi. İlacınızı aldığınızı not ettim."*
- **Şimdi:** İkisi de ilacın adıyla aynı cümleyi söylüyor (d2, d4).
  Hatırlatma dışında sesle "aldım" denince söylenen *"Kaydedildi. İlacınızı
  aldığınızı not ettim."* cümlesi değişmedi (g2), çünkü orada belirli bir
  ilaç yok.

### 5.3 Cümle başları büyük harf
- **Önce:** *"2 hatırlatmanız var. sabah 09:00'da … akşam 21:00'de …"*
- **Şimdi:** *"2 hatırlatmanız var. Sabah 09:00'da … Akşam 21:00'de …"*.
  Aynı düzeltme "Bugün ilacımı aldım mı?" cevabında ve "… hatırlatması
  silinsin mi?" sorusunda da yapıldı. Türkçe "i" harfi doğru büyütülüyor
  ("ilaç" → "İlaç").

### 5.4 Bildirim saat dilimi
- **Önce:** Bildirimler her zaman Türkiye saatine göre kuruluyordu; uygulamanın
  içindeki kontroller ise telefonun saatine bakıyordu. Telefon başka bir saat
  dilimindeyse ikisi birbirini tutmayabilirdi.
- **Şimdi:** Bildirimler de telefonun saatine göre kuruluyor. Telefon Türkiye
  saatindeyse eskisi gibi `Europe/Istanbul` kullanılıyor; değilse telefonun
  saat farkına uyan dilim seçiliyor. Testler hem Türkiye saatiyle hem New
  York saatiyle çalıştırıldı, ikisinde de geçti.
- **Bilinmesi gereken:** Türkiye dışındaki bir yerde yaz/kış saati
  değişince bildirim saatleri, uygulama bir sonraki açıldığında düzelir
  (uygulama her açılışta bildirimleri yeniden kurar).

### 5.5 Belgeler
- `OZELLIKLER.md` ve `README.md`'deki "ikinci basışta dinler" ifadesi "susar
  ve hemen dinlemeye başlar" olarak, eski test sayısı ve saat dilimi bilgisi
  de güncellendi. Aynı saatteki iki ilacın adla silinmesi belgeye eklendi.

---

## 6. Uygulamada bulunamayan özellikler

İstenen şu özellikler uygulamada **yok**; bunlar için test yazılmadı:

1. **Konuşma hızı ayarı.** Hız kodda sabit (orta hız).
2. **Yazı boyutu ayarı.** Uygulama telefonun kendi yazı boyutu ayarına uyuyor;
   kendi ayarı yok.
3. **Renk teması seçimi.** Tek bir koyu, yüksek kontrastlı tema var.
4. **Erteleme süresi seçimi.** Erteleme hep 10 dakika.
5. **Titreşim ayarı.** Titreşim kapatılamıyor.
6. **"Dokunarak dinle" modu** (tek dokunuşta tuşun adını söyleyip çift
   dokunuşta çalıştırma). Bu davranışı Android'in TalkBack'i sağlıyor;
   uygulamanın kendi modu yok. Uygulamada yalnızca "Ekrana iki kez dokununca
   dinle" ayarı var.
7. **TalkBack açılınca bu modun kendiliğinden kapanması.** Uygulamanın böyle bir
   kodu yok. "İki kez dokununca dinle" ayarı varsayılan olarak kapalı, ve
   gerçek telefonda TalkBack iki kez dokunma hareketini kendisi kullanıyor.
8. **Ekranda "Yardım" tuşu.** Yardım yalnızca "Sesli komut ver" ile "yardım"
   denince söyleniyor.
9. **İlk kullanım rehberi.** İlk açılışta yalnızca "İlaç Asistanı hazır."
   deniyor. Bunun nedeni "uygulama kendiliğinden konuşmasın" kuralı.

---

## 7. Konuşma dökümleri

Her senaryoda kullanıcının yaptıkları ve uygulamanın **sırayla söylediği her
cümle** aşağıda. Parantez içindeki satırlar sahne notudur (ör. mikrofonun ne
zaman açıldığı, hangi bildirimin hangi saate kurulduğu). Saatler testin
çalıştığı ana göre değişir (testler 29 Aralık 2026'da çalıştırıldı).

#### a1. Listede olan ilacın karekodu

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Coraspin kutusunun karekodunu kameraya tuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
```

#### a2. Listede olmayan ilacın karekodu

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: listede olmayan bir ilacın karekodunu tuttu
Uygulama: "İlaç karekodu okundu ama ilacın adı listede yok. Son kullanma tarihi Mart 2027."
```

#### a3. Son kullanma tarihi geçmiş ilaç

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: tarihi Ocak 2025'te geçmiş Majezik kutusunu tuttu
Uygulama: "Majezik 100 miligram. Dikkat! Bu ilacın son kullanma tarihi geçmiş. Son kullanma tarihi Ocak 2025."
```

#### a4. Son kullanma tarihine 16 gün kalmış ilaç

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: son kullanma tarihine 16 gün kalmış Coraspin kutusunu tuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Ocak 2027. Dikkat, son kullanma tarihine 16 gün kaldı."
```

#### a5. Normal barkod

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Parol kutusunun normal (çizgili) barkodunu tuttu
Uygulama: "Parol 500 miligram. Barkod okundu."
Kullanıcı: ilaç olmayan bir ürünün barkodunu tuttu
Uygulama: "Barkod okundu: 4 0 0 6 3 8 1 3 3 3 9 3 1"
```

#### a6. Aynı kutu 5 saniye içinde tekrar okunursa

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Coraspin kutusunu tuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: kutuyu kamerada tutmaya devam etti
```

#### b1. "Hatırlatma kur" tuşuyla saat seçme

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Coraspin kutusunun karekodunu kameraya tuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Hatırlatma kur" düğmesine bastı
Uygulama: "Coraspin 100 miligram için hatırlatma saati seçin. Seçili saat: Sabah 09:00."
Kullanıcı: "Akşam 20:00" düğmesine bastı
Uygulama: "Akşam 20:00"
Kullanıcı: "Dakika +" düğmesine bastı
Uygulama: "Akşam 20:05"
Kullanıcı: "Dakika +" düğmesine bastı
Uygulama: "Akşam 20:10"
Kullanıcı: "Saat –" düğmesine bastı
Uygulama: "Akşam 19:10"
Kullanıcı: "Kaydet" düğmesine bastı
Uygulama: "Hatırlatma kuruldu. Her gün 19:10'da size haber vereceğim."
```

#### b2. İlaç okutulmadan "Hatırlatma kur"

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Hatırlatma kur" düğmesine bastı
Uygulama: "Önce ilacın karekodunu okutun."
```

#### b3. Saat seçerken "Vazgeç"

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Majezik kutusunun karekodunu tuttu
Uygulama: "Majezik 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Hatırlatma kur" düğmesine bastı
Uygulama: "Majezik 100 miligram için hatırlatma saati seçin. Seçili saat: Sabah 09:00."
Kullanıcı: "Vazgeç" düğmesine bastı
Uygulama: "Hatırlatma kurulmadı."
```

#### c1. Sesli komut: "her gün saat dokuzda hatırlat"

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Coraspin kutusunun karekodunu kameraya tuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "her gün saat dokuzda hatırlat" dedi
Uygulama: "Coraspin 100 miligram için her gün sabah 09:00'da hatırlatma kurulacak. Onaylıyor musunuz?"
  (mikrofon açıldı)
Kullanıcı: "evet" dedi
Uygulama: "Hatırlatma kuruldu. Her gün 09:00'da size haber vereceğim."
```

#### c2. Sesli komut: "her gün akşam sekizde hatırlat"

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Coraspin kutusunun karekodunu kameraya tuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "her gün akşam sekizde hatırlat" dedi
Uygulama: "Coraspin 100 miligram için her gün akşam 20:00'de hatırlatma kurulacak. Onaylıyor musunuz?"
  (mikrofon açıldı)
Kullanıcı: "evet" dedi
Uygulama: "Hatırlatma kuruldu. Her gün 20:00'de size haber vereceğim."
```

#### c3. Sesli komut: "dokuz buçukta hatırlat"

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Coraspin kutusunun karekodunu kameraya tuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "dokuz buçukta hatırlat" dedi
Uygulama: "Coraspin 100 miligram için her gün sabah 09:30'da hatırlatma kurulacak. Onaylıyor musunuz?"
  (mikrofon açıldı)
Kullanıcı: "evet" dedi
Uygulama: "Hatırlatma kuruldu. Her gün 09:30'da size haber vereceğim."
```

#### c4. Anlaşılmayan bir cümle

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Coraspin kutusunun karekodunu kameraya tuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "bugün hava çok güzel" dedi
Uygulama: "Anlayamadım. Neler yapabileceğimi duymak için yardım deyin."
```

#### c5. Saat anlaşılmazsa

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Coraspin kutusunun karekodunu kameraya tuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "hatırlatma kur" dedi
Uygulama: "Her gün saat kaçta hatırlatayım? Örneğin her gün sabah dokuzda diyebilirsiniz."
  (mikrofon açıldı)
Kullanıcı: "bilmiyorum" dedi
Uygulama: "Anlayamadım, saati tekrar söyler misiniz?"
  (mikrofon açıldı)
Kullanıcı: "şey" dedi
Uygulama: "Saati anlayamadım, hatırlatma kurmadım. İsterseniz ilacı kameraya tekrar tutabilirsiniz."
```

#### c6. Onayda saati değiştirmek

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Coraspin kutusunun karekodunu kameraya tuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "her gün saat dokuzda hatırlat" dedi
Uygulama: "Coraspin 100 miligram için her gün sabah 09:00'da hatırlatma kurulacak. Onaylıyor musunuz?"
  (mikrofon açıldı)
Kullanıcı: "hayır akşam dokuzda" dedi
Uygulama: "Coraspin 100 miligram için her gün akşam 21:00'de hatırlatma kurulacak. Onaylıyor musunuz?"
  (mikrofon açıldı)
Kullanıcı: "evet" dedi
Uygulama: "Hatırlatma kuruldu. Her gün 21:00'de size haber vereceğim."
```

#### d1. Bildirimlerin kurulduğu saatler

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Coraspin kutusunu okuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Hatırlatma kur" düğmesine bastı
Uygulama: "Coraspin 100 miligram için hatırlatma saati seçin. Seçili saat: Sabah 09:00."
Kullanıcı: "Akşam 20:00" düğmesine bastı
Uygulama: "Akşam 20:00"
Kullanıcı: "Kaydet" düğmesine bastı
Uygulama: "Hatırlatma kuruldu. Her gün 20:00'de size haber vereceğim."
  (bildirim kurulu: 2026-12-29T20:00:00 "İlaç zamanı")
  (bildirim kurulu: 2026-12-29T20:10:00 "İlacınızı aldınız mı?")
  (bildirim kurulu: 2026-12-29T20:20:00 "İlacınızı aldınız mı?")
  (son kullanma uyarısı kurulu: 2027-03-01T10:00:00 "Dikkat, Coraspin 100 miligram için kayıtlı kutunun son kullanma tarihine 30 gün kaldı (31 Mart 2027). Yeni kutu aldıysanız karekodunu okutun.")
  (son kullanma uyarısı kurulu: 2027-03-24T10:00:00 "Dikkat, Coraspin 100 miligram için kayıtlı kutunun son kullanma tarihine 7 gün kaldı (31 Mart 2027). Yeni kutu aldıysanız karekodunu okutun.")
  (son kullanma uyarısı kurulu: 2027-04-01T10:00:00 "Dikkat, Coraspin 100 miligram için kayıtlı kutunun son kullanma tarihi geçmiş (31 Mart 2027). Yeni kutu aldıysanız karekodunu okutun.")
```

#### d2. "Aldım" sonrası tekrarların iptali

```text
  (hatırlatma saati geldi, bildirime dokunuldu)
Kullanıcı: uygulamayı açtı
Uygulama: "Saat 16:08. Coraspin 100 miligram alma zamanı. Aldıysanız Aldım, ertelemek için Ertele düğmesine basın."
Kullanıcı: "Aldım" düğmesine bastı
Uygulama: "Kaydedildi. Coraspin 100 miligram için bugünkü tekrar hatırlatmalarını iptal ettim."
  (bildirim kurulu: 2026-12-30T16:08:00 "İlaç zamanı")
  (bildirim kurulu: 2026-12-30T16:18:00 "İlacınızı aldınız mı?")
  (bildirim kurulu: 2026-12-30T16:28:00 "İlacınızı aldınız mı?")
```

#### d3. "Ertele"

```text
  (hatırlatma saati geldi, bildirime dokunuldu)
Kullanıcı: uygulamayı açtı
Uygulama: "Saat 16:08. Coraspin 100 miligram alma zamanı. Aldıysanız Aldım, ertelemek için Ertele düğmesine basın."
Kullanıcı: "Ertele" düğmesine bastı
Uygulama: "Tamam, 10 dakika sonra tekrar hatırlatacağım."
  (bildirim kurulu: 2026-12-30T16:08:00 "İlaç zamanı")
  (bildirim kurulu: 2026-12-30T16:18:00 "İlacınızı aldınız mı?")
  (bildirim kurulu: 2026-12-30T16:28:00 "İlacınızı aldınız mı?")
  (bildirim kurulu: 2026-12-29T16:18:55 "Ertelenen ilaç hatırlatması")
```

#### d4. Bildirimdeki "Aldım" düğmesi

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: bildirime dokundu
Uygulama: "Saat 16:08. Coraspin 100 miligram alma zamanı. Aldıysanız Aldım, ertelemek için Ertele düğmesine basın."
Kullanıcı: bildirimdeki "Aldım" düğmesine bastı
Uygulama: "Kaydedildi. Coraspin 100 miligram için bugünkü tekrar hatırlatmalarını iptal ettim."
```

#### e1. Ajandayı listeleme ve okuma

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Hatırlatmalarım" düğmesine bastı
Uygulama: "2 hatırlatmanız var. Sabah 09:00'da Coraspin 100 miligram. Akşam 21:00'de Majezik 100 miligram."
```

#### e2. "Ajandamı oku" sesli komutu

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "ajandamı oku" dedi
Uygulama: "2 hatırlatmanız var. Sabah 09:00'da Coraspin 100 miligram. Akşam 21:00'de Majezik 100 miligram."
```

#### e3. "Sil" düğmesiyle silme

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Sil" düğmesine bastı
Uygulama: "Sabah 09:00 Coraspin 100 miligram hatırlatması silinsin mi?"
Kullanıcı: "Evet" düğmesine bastı
Uygulama: "Hatırlatma silindi."
```

#### e4. Sesle silme: sabah mı akşam mı

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "dokuzdaki hatırlatmayı sil" dedi
Uygulama: "Bu saatte birden fazla hatırlatma var. Sabah ya da akşam diyerek saati tekrar söyler misiniz?"
  (mikrofon açıldı)
Kullanıcı: "akşam dokuz" dedi
Uygulama: "Akşam 21:00 Majezik 100 miligram hatırlatması silinsin mi?"
  (mikrofon açıldı)
Kullanıcı: "evet" dedi
Uygulama: "Hatırlatma silindi."
```

#### e5. Aynı saatte iki ilaç varken sesle silme

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "dokuzdaki hatırlatmayı sil" dedi
Uygulama: "Saat 09:00 için 2 hatırlatma var: Coraspin 100 miligram ve Majezik 100 miligram. Hangisini silmek istiyorsunuz? İlacın adını söyleyin."
  (mikrofon açıldı)
Kullanıcı: "majezik olanı" dedi
Uygulama: "Sabah 09:00 Majezik 100 miligram hatırlatması silinsin mi?"
  (mikrofon açıldı)
Kullanıcı: "evet" dedi
Uygulama: "Hatırlatma silindi."
```

#### e6. Aynı saatte iki ilaç varken adı anlaşılmazsa

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "dokuzdaki hatırlatmayı sil" dedi
Uygulama: "Saat 09:00 için 2 hatırlatma var: Coraspin 100 miligram ve Majezik 100 miligram. Hangisini silmek istiyorsunuz? İlacın adını söyleyin."
  (mikrofon açıldı)
Kullanıcı: "bilmiyorum" dedi
Uygulama: "Saat 09:00 için 2 hatırlatma var: Coraspin 100 miligram ve Majezik 100 miligram. Hangisini silmek istiyorsunuz? İlacın adını söyleyin."
  (mikrofon açıldı)
Kullanıcı: "şey" dedi
Uygulama: "Silinecek hatırlatmayı bulamadım, hiçbir şey silmedim."
```

#### f1. Doğru ilaç kontrolü (bildirimden sonra)

```text
  (Coraspin hatırlatmasının saati geldi, bildirime dokunuldu)
Kullanıcı: uygulamayı açtı
Uygulama: "Saat 16:08. Coraspin 100 miligram alma zamanı. Aldıysanız Aldım, ertelemek için Ertele düğmesine basın."
Kullanıcı: yanlışlıkla Majezik kutusunu kameraya tuttu
Uygulama: "Majezik 100 miligram. Son kullanma tarihi Mart 2027. Dikkat, bu hatırlatılan ilaç değil. Şu an hatırlatılan: Coraspin 100 miligram."
Kullanıcı: Coraspin kutusunu kameraya tuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027. Evet, doğru ilaç."
```

#### f2. Doğru ilaç kontrolü (saat civarında)

```text
  (Coraspin hatırlatmasının saati şu an)
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Parol kutusunun barkodunu tuttu
Uygulama: "Parol 500 miligram. Barkod okundu. Dikkat, bu hatırlatılan ilaç değil. Şu an hatırlatılan: Coraspin 100 miligram."
```

#### g1. "Bugün ilacımı aldım mı?"

```text
  (hatırlatma saati geldi, bildirime dokunuldu)
Kullanıcı: uygulamayı açtı
Uygulama: "Saat 16:08. Coraspin 100 miligram alma zamanı. Aldıysanız Aldım, ertelemek için Ertele düğmesine basın."
Kullanıcı: "Bugün ilacımı aldım mı?" düğmesine bastı
Uygulama: "Bugünkü kayıtlarınız. Öğleden sonra 16:08 Coraspin 100 miligram: aldım kaydı yok."
Kullanıcı: "Aldım" düğmesine bastı
Uygulama: "Kaydedildi. Coraspin 100 miligram için bugünkü tekrar hatırlatmalarını iptal ettim."
Kullanıcı: "Bugün ilacımı aldım mı?" düğmesine bastı
Uygulama: "Bugünkü kayıtlarınız. Öğleden sonra 16:08 Coraspin 100 miligram: aldınız, saat 16:08'de."
```

#### g2. Sesle "aldım" ve "bugün aldım mı"

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "aldım" dedi
Uygulama: "Kaydedildi. İlacınızı aldığınızı not ettim."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "bugün ilacımı aldım mı" dedi
Uygulama: "Bugünkü kayıtlarınız. Gece 23:55 Coraspin 100 miligram: saati henüz gelmedi. Ayrıca bugün hatırlatma dışında 1 aldım kaydı var: saat 16:08'de."
```

#### h1. Ayarlar yeniden açılışta korunur

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Bip sesiyle yönlendirme" düğmesine bastı
Uygulama: "Bip sesi kapatıldı. Açmak için bip sesini aç deyin."
Kullanıcı: "Ekrana iki kez dokununca dinle" düğmesine bastı
Uygulama: "Ekrana iki kez dokununca dinleme açıldı."
Kullanıcı: uygulamayı kapatıp yeniden açtı
  (ekranda: Bip "Şu an: Kapalı", İki kez dokunma "Şu an: Açık")
```

#### h2. Bip sesini sesle açıp kapatma

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "bip sesini kapat" dedi
Uygulama: "Bip sesi kapatıldı. Açmak için bip sesini aç deyin."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "bip sesini aç" dedi
Uygulama: "Bip sesi açıldı. Kod görünüp okunamadığında bip sesleriyle yönlendireceğim."
```

#### i1. Ekrana iki kez dokununca dinle

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: ekrana (durum yazısına) iki kez dokundu
  (ayar kapalı: mikrofon açılmadı)
Kullanıcı: "Ekrana iki kez dokununca dinle" düğmesine bastı
Uygulama: "Ekrana iki kez dokununca dinleme açıldı."
Kullanıcı: ekrana (durum yazısına) iki kez dokundu
  (mikrofon açıldı)
Kullanıcı: "yardım" dedi
Uygulama: "Şunları söyleyebilirsiniz: tekrar söyle. Feneri aç. Feneri kapat. Ajandamı oku. Dokuzdaki hatırlatmayı sil. Aldım. Ertele. Bugün ilacımı aldım mı. Sus. Bip sesini kapat. Bip sesini aç. Bir ilaç okuttuktan sonra, her gün saat dokuzda hatırlat da diyebilirsiniz."
```

#### i2. TalkBack açıkken konuşma

```text
  (TalkBack açık)
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Hatırlatmalarım" düğmesine bastı
Uygulama: "Kurulu hatırlatmanız yok."
  (cümlelerin hepsi TalkBack duyurusu olarak gitti, ses motoru hiç kullanılmadı)
```

#### i3. TalkBack açıkken iki kez dokunma

```text
  (TalkBack açık)
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: ekrana (durum yazısına) iki kez dokundu
  (ayar kapalı olduğu için mikrofon açılmadı. Uygulamanın TalkBack açılınca bu ayarı kendisi kapatan bir kodu yok; gerçek telefonda TalkBack iki kez dokunmayı kendisi kullanır.)
```

#### j1. "Yardım" sesli komutu

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "yardım" dedi
Uygulama: "Şunları söyleyebilirsiniz: tekrar söyle. Feneri aç. Feneri kapat. Ajandamı oku. Dokuzdaki hatırlatmayı sil. Aldım. Ertele. Bugün ilacımı aldım mı. Sus. Bip sesini kapat. Bip sesini aç. Bir ilaç okuttuktan sonra, her gün saat dokuzda hatırlat da diyebilirsiniz."
```

#### j2. İlk açılış

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
```

#### k1. Okuttuktan sonra kendiliğinden konuşmama

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Coraspin kutusunu okuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: 1 dakika hiçbir şey yapmadı
  (soru sorulmadı, mikrofon açılmadı (0 yeni cümle))
```

#### k2. Bildirimle açılışta kendiliğinden konuşmama

```text
  (bildirime dokunarak uygulamayı açtı)
Kullanıcı: uygulamayı açtı
Uygulama: "Saat 09:00. Coraspin 100 miligram alma zamanı. Aldıysanız Aldım, ertelemek için Ertele düğmesine basın."
```

#### k3. İzinler yalnızca düğmeyle istenir

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Kamerayı aç" düğmesine bastı
Uygulama: "Açılan pencerede uygulamayı kullanırken izin ver düğmesine dokunun."
  (Android izin penceresi açıldı, kullanıcı izin verdi)
Uygulama: "Kamera açıldı. İlacın karekodunu kameraya tutun."
```

#### l3. Kutu yazısından tahmin cümlesi

```text
Kullanıcı: kutunun ön yüzünü (CORASPIN 100 mg) 10 saniye kameraya tuttu
Uygulama: "Karekod bulunamadı, kutunun yazısından okuyorum: muhtemelen Coraspin 100 miligram. Bu tahmin kesin değil, mümkünse karekodu okutun."
  (karekod okunamayınca kutu yazısından tahmin)
```

---

## 8. Telefon olmadan test edilemeyenler

Bilgisayardaki testler uygulamanın **ne yapmaya çalıştığını** doğrular, ama
telefonun gerçekten ne yaptığını gösteremez. Şunlar ancak gerçek bir Android
telefonda kontrol edilebilir:

| Konu | Neden bilgisayarda denenemiyor | Telefonda nasıl kontrol edilir |
| --- | --- | --- |
| Gerçek kamerayla okuma | Testte kamera görüntüsü yok; okuma sahte olarak gönderiliyor. | Farklı ışıkta (gün ışığı, loş oda) 3–4 farklı kutunun karekodunu ve barkodunu okutun. Ne kadar sürede okunduğuna bakın. |
| Kutu yazısından tahmin (10 saniye) | Fotoğraf çekme ve yazı tanıma (ML Kit) yalnızca telefonda çalışıyor. Ayrıca uygulama gerçek saati kullandığı için testte "10 saniye bekleme" hızlandırılamıyor. | Kutunun ön yüzünü (karekodsuz tarafı) 10 saniye kameraya tutun. "Muhtemelen …" demeli; yanlış bir ilaç adı söylememeli. |
| "Kutuyu yavaşça çevirin" ipucu (15 saniye) | Yukarıdakiyle aynı neden: gerçek saate bağlı. | Kamerayı 15 saniye boş bir yere tutun; ipucunu söylemeli, soru sormamalı, mikrofonu açmamalı. |
| Bip sesi | Bip, telefonun ses sistemiyle çalıyor. | Karekodu yarım gösterin ya da uzaktan tutun; yaklaştırdıkça bip hızlanmalı. |
| Okuma sonrası titreşim | Titreşim eklentisi bilgisayarı "titreşim motoru yok" diye görüyor. | Kutu okununca telefon kısa titremeli. |
| Gerçek sesin duyulması | Testte ses motoru sahte; yalnızca cümleler kaydediliyor. | Türkçe sesin yüklü olduğundan emin olun. Cümlelerin anlaşılır okunduğunu, özellikle "09:00'da" ve "miligram" gibi okunuşları dinleyin. |
| Konuşma tanıma | Testte kullanıcının cümlesi hazır yazı olarak veriliyor. | "Sesli komut ver"e basıp c1–c6 senaryolarındaki cümleleri gerçekten söyleyin. Gürültülü bir ortamda da deneyin. |
| Bildirimin telefona gerçekten gelmesi | Testte yalnızca bildirimin "kurulduğu" görülüyor. | 2–3 dakika sonrası için hatırlatma kurun. Uygulamayı kapatın, ekranı kilitleyin; bildirim zamanında gelmeli, 10 ve 20 dakika sonra tekrarlamalı. |
| Uygulama kapalıyken bildirimdeki "Aldım" / "Ertele" | Arka planda çalışan kod yalnızca telefonda çalışıyor. | Uygulama kapalıyken bildirimdeki "Aldım"a basın; tekrar bildirimleri gelmemeli. "Ertele"ye basın; 10 dakika sonra yeni bildirim gelmeli. |
| Telefon yeniden başlatılınca hatırlatmalar | Telefonun açılışı taklit edilemiyor. | Hatırlatma kurup telefonu kapatıp açın; hatırlatma yine gelmeli. |
| Alarm izni / pil tasarrufu | İzin ekranları ve pil tasarrufu telefona özel. | "Alarmlar ve hatırlatıcılar" iznini verin. Samsung'da uygulamayı "Uyku moduna alınmayan uygulamalar"a ekleyip bildirimin geciktiğine bakın. |
| Gerçek TalkBack davranışı | Testte TalkBack yalnızca "açık" diye taklit ediliyor. | TalkBack'i açın. Her düğmeye dokununca adını okumalı, iki kez dokununca çalışmalı. Uygulamanın sesiyle TalkBack aynı anda konuşmamalı. TalkBack çok yavaş ayarlıyken mikrofonun TalkBack'i duyup duymadığına bakın. |
| Büyük yazı | Testte yazı büyütme yalnızca boyut olarak denendi. | Telefonun yazı boyutunu en büyüğe getirin; düğmeler ve saat seçme ekranı okunur kalmalı. |
| Fener | Fener donanımı telefonda. | Karanlıkta "Feneri aç" çalışmalı. |

---

## 9. Testleri yeniden çalıştırma

Proje klasöründe:

```
flutter pub get
flutter analyze
flutter test --reporter expanded
flutter test --coverage
```

Yalnızca yeni senaryolar için:

```
flutter test test/senaryolar
```

Senaryolar çalışınca konuşma dökümleri `build/senaryo_dokumleri/` klasörüne
yazılır. Her dosya bir senaryonun dökümüdür.
