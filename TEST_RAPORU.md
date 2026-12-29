# İlaç Asistanı – Test Raporu

Bu rapor, "İlaç Asistanı" uygulamasının otomatik testlerle nasıl denendiğini
ve uygulamanın her durumda **tam olarak ne söylediğini** anlatır.
İlk turda uygulamanın kodu (`lib/` klasörü) **hiç değiştirilmeden** test
edildi ve bulgular yazıldı. Ardından, isteğiniz üzerine bulunan hatalar
düzeltildi (bölüm 5) ve bütün testler yeniden çalıştırıldı. Bu rapordaki
sayılar ve dökümler **düzeltmelerden sonraki** hâli gösterir.

**Üçüncü tur (yeni özellikler):** İlk turda "uygulamada yok" diye yazılan
özelliklerin hepsi eklendi: Ayarlar ekranı (konuşma hızı, yazı boyutu, renk
teması, erteleme süresi, titreşim, dokunarak dinle), ilk kullanım rehberi,
hatırlatmaya kişisel not, titreşim desenleri, ekranlardaki "Yardım" tuşları
ve "Dokunarak dinle" modu. Ayrıntılar bölüm 6'da; yeni senaryoların
dökümleri bölüm 7'nin sonunda (h3–h6, i4–i6, j3–j7).

- Test tarihi: 29 Aralık 2026
- Denenen kod: `claude/lucid-shannon-ep8cbt` dalı. İlk tur `8611617`,
  düzeltmelerden sonra `9426ea2`, üçüncü tur (yeni özellikler) bu daldaki
  son commit.
- Flutter 3.50.4 (Dart 3.14.4), Linux bilgisayar. Testler Türkiye saatiyle
  (`TZ=Europe/Istanbul`) çalıştırıldı. Senaryolar UTC saatiyle de denendi ve
  yine geçti.

---

## 1. Özet

| | Sonuç |
| --- | --- |
| Toplam test | **298** (önceki 239 + yeni özellikler için 47 birim testi + 12 yeni senaryo testi) |
| Geçen | **298** (önceki 239 testin hepsi dahil) |
| Başarısız | **0** |
| Kod kapsamı | **%90,6** (2.475 satırın 2.243'ü). İkinci turda %88,6, ilk turdan önce %79,0'du. |
| `flutter analyze` | **Hata ve uyarı yok.** 5 bilgi notu var; hepsi aynı not: "`package:flutter/material.dart` eski, yerine `material_ui` kullanın". Bu not bilgisayardaki Flutter'ın projeden yeni olmasından geliyor, uygulamayı etkilemiyor. |
| `flutter pub get` | Sorunsuz. |

**Kısaca:** Uygulamanın var olan bütün özellikleri testlerde beklendiği gibi
çalıştı. Kodda **çökme ya da yanlış bilgi** bulunmadı. İlk turda bir kullanım
eksiği (aynı saatte iki ilaç varken sesle silinemiyordu) ve üç küçük
tutarsızlık bulundu; **dördü de düzeltildi** (bölüm 5). İlk turda
uygulamada bulunamayan özelliklerin **hepsi eklendi** (bölüm 6).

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
| Titreşim | Titreşim isteklerini ve desenlerini (kısa, iki kısa, uzun) kaydediyor. |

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
| `test/ekran_test.dart` | Ekran düzeni, tuşlar, kendiliğinden konuşmama | 24 | Geçti (başlangıç ayarı eklendi, bkz. bölüm 6.2) |
| `test/ilac_tanima_test.dart` | İlaç adı, kısa ad, kutu yazısından tahmin | 24 | Geçti |
| `test/karekod_test.dart` | Karekod çözme | 6 | Geçti |
| `test/komutlar_test.dart` | Sesli komutları anlama | 23 | Geçti |
| `test/saat_ayristir_test.dart` | Söylenen saati anlama | 26 | Geçti |
| `test/saat_secici_test.dart` | Saat seçme ekranı | 5 | Geçti |
| `test/tema_test.dart` | Renk kontrastları | 13 | Geçti |
| `test/senaryolar/a_…` – `l_…` | Uçtan uca senaryolar (bölüm 4) | 42 | Geçti (başlangıç ayarı eklendi, bkz. bölüm 6.2) |
| **Yeni:** `test/yeni_ozellikler_test.dart` | Ayarların saklanması, iki temanın kontrastı, yazı ölçeği, titreşim desenleri, dokunarak dinle kararları, yardım ve rehber metinleri, hatırlatma notu (eski kayıtlarla uyum dahil), erteleme düğmesi yazısı | 47 | Geçti |
| **Yeni:** `test/senaryolar/h_ayarlar_ekrani_test.dart` | h3–h6: Ayarlar ekranı, yeniden açılış, 15 dakika erteleme, titreşim desenleri, çok büyük yazıda taşma | 4 | Geçti |
| **Yeni:** `test/senaryolar/i_dokunarak_dinle_test.dart` | i4–i6: Dokunarak dinle, TalkBack açılıp kapanınca, Ayarlar'dan kapatma | 3 | Geçti |
| **Yeni:** `test/senaryolar/j_rehber_yardim_not_test.dart` | j3–j7: İlk kullanım rehberi, Yardım tuşları, hatırlatma notu (klavye ve ses) | 5 | Geçti |
| **Toplam** | | **298** | **Hepsi geçti** |

### 3.2 Dosya dosya kod kapsamı

"Kapsam", testler çalışırken o dosyadaki satırların yüzde kaçının en az bir kez
çalıştığını gösterir.

| Dosya | Çalışan satır | Kapsam |
| --- | ---: | ---: |
| `lib/ajanda.dart` | 204 / 205 | %99,5 |
| `lib/ayarlar.dart` | 79 / 88 | %89,8 |
| `lib/ayarlar_sayfasi.dart` | 98 / 105 | %93,3 |
| `lib/bip.dart` | 33 / 33 | %100 |
| `lib/cihaz.dart` | 0 / 5 | %0,0 |
| `lib/dokunarak_dinle.dart` | 40 / 41 | %97,6 |
| `lib/dugmeler.dart` | 117 / 119 | %98,3 |
| `lib/duyurucu.dart` | 38 / 38 | %100 |
| `lib/hatirlatma_servisi.dart` | 129 / 143 | %90,2 |
| `lib/ilac_veritabani.dart` | 63 / 66 | %95,5 |
| `lib/karekod.dart` | 97 / 99 | %98,0 |
| `lib/komutlar.dart` | 45 / 45 | %100 |
| `lib/main.dart` | 666 / 806 | %82,6 |
| `lib/not_sayfasi.dart` | 68 / 69 | %98,6 |
| `lib/rehber.dart` | 41 / 41 | %100 |
| `lib/saat_ayristir.dart` | 98 / 102 | %96,1 |
| `lib/saat_secici.dart` | 133 / 133 | %100 |
| `lib/ses.dart` | 65 / 89 | %73,0 |
| `lib/tema.dart` | 64 / 64 | %100 |
| `lib/titresim.dart` | 18 / 19 | %94,7 |
| `lib/turkce.dart` | 40 / 40 | %100 |
| `lib/yardim.dart` | 9 / 9 | %100 |
| `lib/yazi_eslestirme.dart` | 73 / 75 | %97,3 |
| `lib/yazi_okuyucu.dart` | 1 / 17 | %5,9 |
| `lib/zamanlama.dart` | 24 / 24 | %100 |
| **Toplam** | **2.243 / 2.475** | **%90,6** |

Kapsamı düşük kalan yerler ve nedenleri:
- `yazi_okuyucu.dart` (%5,9): Kutunun fotoğrafını çekip yazısını okuyan kısım.
  Gerçek kamera ve Google ML Kit gerektirdiği için bilgisayarda çalışmıyor.
  Fotoğraftan çıkan yazının ilaç adıyla eşleştirilmesi ise ayrıca test edildi
  (`yazi_eslestirme.dart` %97,3).
- `cihaz.dart` (%0): Telefona özel küçük kod (bip sesi çalma, ses ayarlarını
  açma). Yalnızca telefonda çalışıyor.
- `ses.dart` (%73,0): Konuşma tanımanın hata verip yeniden denediği kısımlar
  (ör. "tanıyıcı meşgul" hatası). Bunlar ancak gerçek telefonda oluşuyor.
- `main.dart` (%82,6): Kalan satırların çoğu izin reddedilince söylenen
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
| d. "Ertele" ile ertelenmesi | d3 | Geçti (varsayılan 10 dakika) |
| d. Erteleme süresini **seçme** (5 / 10 / 15 dakika) | h3, h4, `yeni_ozellikler_test` | Geçti (bildirim düğmesi "Ertele (15 dakika)" yazıyor) |
| e. Ajanda: listeleme ve sesli okuma | e1, e2, `ajanda_test` | Geçti |
| e. Ajanda: silme (tuşla ve sesle) | e3, e4 | Geçti |
| e. Aynı saatte iki hatırlatma varken sorulan soru | e4 (09:00 ve 21:00), e5 ve e6 (ikisi de 09:00), `bulgu_duzeltmeleri_test` | Geçti (ilk turda bulunan eksik düzeltildi, bölüm 5.1) |
| f. Doğru ilaç kontrolü: doğru ve yanlış kutu | f1, f2, `alim_ve_skt_test` | Geçti |
| g. "Bugün ilacımı aldım mı?" | g1, g2, `alim_ve_skt_test` | Geçti |
| h. Bip ve "iki kez dokununca dinle" ayarları, yeniden açılınca korunması | h1, h2, `ayarlar_test` | Geçti |
| h. Ayarlar ekranı ve bütün ayarların yeniden açılışta korunması | h3, `yeni_ozellikler_test` | Geçti |
| h. Konuşma hızı (Yavaş / Normal / Hızlı) ve örnek cümle | h3 | Geçti (ses motoruna 0,35 / 0,5 / 0,65 veriliyor) |
| h. Yazı boyutu (Büyük / Çok büyük), taşma olmaması | h3, h6, `ekran_test` | Geçti (Çok büyük + telefonda 1,5× yazıda bile taşma yok) |
| h. Renk teması (siyah üzerine sarı / beyaz), en az 7:1 kontrast | h3, `yeni_ozellikler_test`, `tema_test` | Geçti |
| h. Titreşim açık / kapalı | h5 | Geçti (kapalıyken hiç titreşmiyor) |
| h. Titreşim desenleri (iki kısa / tek uzun / kısa) | h5, `yeni_ozellikler_test` | Geçti |
| i. "Dokunarak dinle": tek dokunuşta tuş adı, çift dokunuşta çalıştırma | i4, i6 | Geçti |
| i. "Dokunarak dinle"nin TalkBack açılınca kendiliğinden devre dışı kalması | i5 | Geçti |
| i. Ekrana iki kez dokununca dinleme (uygulamadaki benzer özellik) | i1, `ekran_test` | Geçti |
| i. TalkBack açıkken konuşmanın TalkBack'e verilmesi | i2, `duyurucu_test` | Geçti |
| i. TalkBack açılınca "Ekrana iki kez dokununca dinle" ayarının kendiliğinden kapanması | i3 | Bu eski ayar için yapılmadı (ayar varsayılan olarak kapalı; bkz. 6.3). Yeni "Dokunarak dinle" modu TalkBack açılınca kendiliğinden devre dışı kalıyor (i5). |
| j. Yardım tuşu (ana ekran, Ayarlar, Hatırlatma kur, Hatırlatmalarım) | j5, `yeni_ozellikler_test` | Geçti |
| j. "Yardım" sesli komutu | j1 | Geçti |
| j. İlk kullanım rehberi (İleri, Atla, bir daha açılmaması, Ayarlar'dan açılması) | j3, j4 | Geçti |
| j. Hatırlatmaya kişisel not (klavye ve ses; liste, bildirim, okuma) | j6, j7, `yeni_ozellikler_test` | Geçti |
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

## 6. İlk turda bulunamayan özellikler: hepsi eklendi

İlk turda bu bölümde 9 eksik özellik vardı. **Hepsi eklendi** ve testlerle
denendi; eksik özellik listesi artık **boş**.

### 6.1 Eklenenler

| # | İlk turdaki eksik | Şimdi | Test |
| --- | --- | --- | --- |
| 1 | Konuşma hızı ayarı | Ayarlar ekranında Yavaş / Normal / Hızlı. Seçince o hızda örnek cümle söylüyor; uygulamanın bütün konuşmalarına uygulanıyor ve açılışta yükleniyor. | h3 |
| 2 | Yazı boyutu ayarı | Büyük / Çok büyük (1,3 kat). Telefonun kendi yazı boyutunun üzerine çarpılıyor. | h3, h6 |
| 3 | Renk teması | "Siyah üzerine beyaz" (varsayılan) ve "Siyah üzerine sarı". İkisinde de yazı/arka plan kontrastı en az 7:1 (beyaz 21:1, sarı 15,6:1). | h3, `yeni_ozellikler_test` |
| 4 | Erteleme süresi | 5 / 10 / 15 dakika. Uygulamadaki ve bildirimdeki "Ertele" bu süreyi kullanıyor; bildirim düğmesi "Ertele (15 dakika)" gibi süreyi yazıyor. Süre değişince kurulu bildirimler yeni yazıyla yeniden kuruluyor. | h3, h4 |
| 5 | Titreşim ayarı | Açık / Kapalı. Kapalıyken hiç titreşmiyor. Desenler tek dosyada (`lib/titresim.dart`): başarı iki kısa, uyarı tek uzun, kod okundu tek kısa. | h5 |
| 6 | "Dokunarak dinle" modu | Varsayılan açık. TalkBack kapalıyken bir tuşa bir kez dokununca tuş çalışmıyor, adını ve ne yaptığını söylüyor; aynı tuşa ikinci dokunuş çalıştırıyor. Yeni bir tuşa dokununca önceki konuşma kesiliyor. Bütün ekranlardaki tuşlara uygulandı (silme onayındaki Evet/Hayır dahil). | i4, i6 |
| 7 | TalkBack açılınca modun kapanması | TalkBack açıkken mod kendiliğinden devre dışı (tuşlar TalkBack'in kendi yöntemiyle çalışıyor). TalkBack açılıp kapanınca uygulama fark ediyor. | i5 |
| 8 | Ekranda "Yardım" tuşu | Ana ekranda, Ayarlar'da, saat seçme ekranında, not ekranında ve Hatırlatmalarım bölümünde. Her biri o ekranın tuşlarını kısaca okuyor. | j5 |
| 9 | İlk kullanım rehberi | İlk açılışta 5 adım (İlaç okutma, Hatırlatma kur, Aldım, Hatırlatmalarım, Yardım). İleri / Tekrar söyle / Atla tuşları. Bitince ya da atlanınca bir daha kendiliğinden açılmıyor; Ayarlar'dan tekrar açılabiliyor. | j3, j4 |
| + | Hatırlatmaya kişisel not | Saat seçerken isteğe bağlı "Not ekle" (klavyeyle ya da "Notu sesle söyle" tuşuyla). Listede, bildirimde ve okunurken ilacın adından sonra olduğu gibi söyleniyor: "Saat 09:00. Coraspin 100 miligram alma zamanı. Notunuz: mavi kutudaki." Listeden değiştirilip silinebiliyor. Eski kayıtlar sorunsuz okunuyor. | j6, j7 |

Kurallar korunuyor: rehber ve not ekranı soru sormuyor, mikrofonu kendiliğinden
açmıyor (mikrofon yalnızca "Sesli komut ver" ya da "Notu sesle söyle" tuşuyla
açılıyor; i4, j3, j7 bunu denetliyor). Uygulama nota bir şey eklemiyor; her
senaryonun sonundaki tıbbi tavsiye denetimi yeni senaryolarda da geçti.

### 6.2 Önceki testlerde yapılan tek değişiklik

Yeni iki varsayılan, önceki testlerin varsayımlarını değiştiriyordu:
"Dokunarak dinle" açık olunca tek dokunuş tuşu çalıştırmıyor, ilk açılışta da
"İlaç Asistanı hazır." yerine rehber açılıyor. Önceki 239 testin
**hiçbir beklentisi değiştirilmedi**; yalnızca başlangıçtaki telefon hafızası
"rehberi görmüş ve dokunarak dinleyi kapatmış kullanıcı" olarak ayarlandı:

| Dosya | Değişiklik |
| --- | --- |
| `test/yardimci/sahte_platform.dart` | `eskiTestlerinOnAyari = {'rehber_goruldu': true, 'dokunarak_dinle': false}` eklendi. |
| `test/ekran_test.dart` | `setUp` içinde `SharedPreferences.setMockInitialValues({})` → `({...eskiTestlerinOnAyari})`. Başka satır değişmedi. |
| `test/senaryolar/sahte_telefon.dart` | `hafizayiTemizle()` aynı ön ayarı kullanıyor. Ayrıca yeni senaryolar için eklemeler: konuşma hızı, susturma ve titreşim desenlerinin kaydı, bildirim düğmelerinin yazıları, `yeniTelefon()`, `birKezDokun()`, `ikiKezDokun()`. `listedeVar()` yazı kutularının iç kaydırıcısını atlıyor (not ekranı için). |
| `test/senaryolar/h_ayarlar_test.dart`, `i_dokunma_ve_talkback_test.dart`, `j_yardim_test.dart` | Yalnızca dosya başındaki açıklama ("uygulamada yok") güncellendi. |

Yeni varsayılanlar (dokunarak dinle açık, ilk açılışta rehber) ayrı yeni
testlerde (i4–i6, j3–j4) denendi.

### 6.3 Yapılamayan ya da bilinmesi gerekenler

- **TalkBack'in kendi konuşma hızı:** TalkBack açıkken uygulamanın cümleleri
  TalkBack'e verildiği için TalkBack'in kendi hız ayarıyla okunur; uygulamadaki
  konuşma hızı yalnızca TalkBack kapalıyken geçerli.
- **Bildirimle açılışta rehber:** Uygulama ilk kez bir bildirime dokunularak
  açılırsa önce hatırlatma okunur; rehber bir sonraki açılışa kalır.
- **"Ekrana iki kez dokununca dinle":** "Dokunarak dinle" çalışırken iki kez
  dokunma tuşları çalıştırmak için kullanıldığından, ekranın boş yerine iki
  kez dokunmak o sırada dinlemeyi başlatmaz.
- **"Ekrana iki kez dokununca dinle" ve TalkBack:** Bu eski ayar (varsayılan
  kapalı) TalkBack açılınca kendiliğinden kapanmıyor; gerçek telefonda
  TalkBack iki kez dokunma hareketini kendisi kullandığı için bir etkisi
  olmaması beklenir, ama telefonda denenmedi.
- **Not yazı kutusu:** Dokunarak dinle modu yazı kutusuna uygulanmadı
  (dokununca klavye açılır); kutunun adı ekranda ve TalkBack'te okunur.
- Bunların hiçbiri gerçek telefonda denenmedi (bölüm 8).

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

### Yeni özelliklerin dökümleri

#### h3. Ayarlar ekranı ve yeniden açılış

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Ayarlar" düğmesine bastı
Uygulama: "Ayarlar ekranı. Seçenekleri duymak için Yardım tuşuna basın."
Kullanıcı: "Yavaş" düğmesine bastı
Uygulama: "Konuşma hızı: Yavaş. Bu cümleyi yavaş hızda okuyorum."
Kullanıcı: "Çok büyük" düğmesine bastı
Uygulama: "Yazı boyutu: Çok büyük."
Kullanıcı: "Siyah üzerine sarı" düğmesine bastı
Uygulama: "Renk teması: Siyah üzerine sarı."
Kullanıcı: "15 dakika" düğmesine bastı
Uygulama: "Erteleme süresi: 15 dakika. Ertele tuşu 15 dakika sonra yeniden hatırlatır."
  (bildirim yeniden kuruldu, düğmeler: Aldım, Ertele (15 dakika))
Kullanıcı: "Titreşim" düğmesine bastı
Uygulama: "Titreşim kapatıldı."
Kullanıcı: "Dokunarak dinle" düğmesine bastı
Uygulama: "Dokunarak dinle açıldı. Tuşlara bir kez dokununca adlarını söylerim, iki kez dokununca çalışırlar."
Kullanıcı: "Geri dön" düğmesine bastı
Uygulama: "Geri dön. Ana ekrana döner. Çalıştırmak için iki kez dokunun."
Kullanıcı: "Geri dön" tuşuna bir kez dokundu
Uygulama: "Ana ekran."
Kullanıcı: uygulamayı kapatıp yeniden açtı
  (Ayarlar ekranında seçili: Yavaş, Çok büyük, Siyah üzerine sarı, 15 dakika; konuşma hızı açılışta 0.35)
```

#### h4. Erteleme süresi 15 dakika

```text
  (erteleme süresi Ayarlar'da 15 dakika seçili)
  (hatırlatma saati geldi, bildirime dokunuldu)
Kullanıcı: uygulamayı açtı
Uygulama: "Saat 22:32. Coraspin 100 miligram alma zamanı. Aldıysanız Aldım, ertelemek için Ertele düğmesine basın."
Kullanıcı: "Ertele" düğmesine bastı
Uygulama: "Tamam, 15 dakika sonra tekrar hatırlatacağım."
  (ertelenen bildirim kurulu: 2026-12-29T22:47:52 "Ertelenen ilaç hatırlatması", düğmeler: Aldım, Ertele (15 dakika))
```

#### h5. Titreşim desenleri

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: tarihi geçmiş Majezik kutusunu tuttu
  (titreşim: kısa + uzun)
Uygulama: "Majezik 100 miligram. Dikkat! Bu ilacın son kullanma tarihi geçmiş. Son kullanma tarihi Ocak 2025."
Kullanıcı: Coraspin kutusunu tuttu
  (titreşim: kısa)
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Hatırlatma kur" düğmesine bastı
Uygulama: "Coraspin 100 miligram için hatırlatma saati seçin. Seçili saat: Sabah 09:00."
Kullanıcı: "Kaydet" düğmesine bastı
  (titreşim: kısa + kısa)
Uygulama: "Hatırlatma kuruldu. Her gün 09:00'da size haber vereceğim."
Kullanıcı: "Aldım" düğmesine bastı
  (titreşim: kısa + kısa)
Uygulama: "Kaydedildi. İlacınızı aldığınızı not ettim."
  (sesli komutta anlaşılmayan bir cümle söylendi)
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (titreşim: kısa)
  (mikrofon açıldı)
Kullanıcı: "bugün hava çok güzel" dedi
  (titreşim: uzun)
Uygulama: "Anlayamadım. Neler yapabileceğimi duymak için yardım deyin."
Kullanıcı: "Ayarlar" düğmesine bastı
Uygulama: "Ayarlar ekranı. Seçenekleri duymak için Yardım tuşuna basın."
Kullanıcı: "Titreşim" düğmesine bastı
Uygulama: "Titreşim kapatıldı."
Kullanıcı: "Geri dön" düğmesine bastı
Uygulama: "Ana ekran."
Kullanıcı: titreşim kapalıyken tarihi geçmiş kutuyu tuttu
Uygulama: "Majezik 100 miligram. Dikkat! Bu ilacın son kullanma tarihi geçmiş. Son kullanma tarihi Ocak 2025."
  (titreşim kapalı: hiç titreşmedi)
```

#### h6. Çok büyük yazı

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Coraspin kutusunu tuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Hatırlatma kur" düğmesine bastı
Uygulama: "Coraspin 100 miligram için hatırlatma saati seçin. Seçili saat: Sabah 09:00."
Kullanıcı: "Not ekle" düğmesine bastı
Uygulama: "Coraspin 100 miligram için not ekranı. Notu yazabilir ya da Notu sesle söyle tuşuna basabilirsiniz."
Kullanıcı: "Vazgeç" düğmesine bastı
Uygulama: "Not değişmedi. Seçili saat: Sabah 09:00."
Kullanıcı: "Vazgeç" düğmesine bastı
Uygulama: "Hatırlatma kurulmadı."
Kullanıcı: "Ayarlar" düğmesine bastı
Uygulama: "Ayarlar ekranı. Seçenekleri duymak için Yardım tuşuna basın."
Kullanıcı: "İlk kullanım rehberini tekrar göster" düğmesine bastı
Uygulama: "Adım 1, toplam 5. İlaç okutma. İlacın kutusundaki karekodu telefonun arkasındaki kameraya tutun. İlacın adını ve son kullanma tarihini söylerim. Kamera kapalıysa önce Kamerayı aç tuşuna basın. Devam etmek için İleri, rehberi geçmek için Atla tuşuna basın."
Kullanıcı: "İleri" düğmesine bastı
Uygulama: "Adım 2, toplam 5. Hatırlatma kur. Bir ilacı okuttuktan sonra Hatırlatma kur tuşuna basın. Saati seçin, isterseniz not ekleyin ve Kaydet tuşuna basın. Her gün o saatte bildirim gelir. Devam etmek için İleri, rehberi geçmek için Atla tuşuna basın."
Kullanıcı: "İleri" düğmesine bastı
Uygulama: "Adım 3, toplam 5. Aldım. İlaç saati gelince bildirim gelir. İlacınızı aldıysanız Aldım tuşuna basın. Biraz sonra hatırlatılmasını isterseniz Ertele tuşuna basın. Devam etmek için İleri, rehberi geçmek için Atla tuşuna basın."
Kullanıcı: "İleri" düğmesine bastı
Uygulama: "Adım 4, toplam 5. Hatırlatmalarım. Hatırlatmalarım tuşu kurulu hatırlatmalarınızı okur. Ekranın altındaki listeden bir hatırlatmayı silebilir ya da notunu değiştirebilirsiniz. Devam etmek için İleri, rehberi geçmek için Atla tuşuna basın."
Kullanıcı: "İleri" düğmesine bastı
Uygulama: "Adım 5, toplam 5. Yardım. Her ekranda bir Yardım tuşu var; o ekrandaki tuşları anlatır. Bu rehberi Ayarlar ekranından tekrar dinleyebilirsiniz. Bitirmek için Bitir tuşuna basın."
Kullanıcı: "Bitir" düğmesine bastı
Uygulama: "Rehber bitti."
  (yazı boyutu Çok büyük, telefonun yazısı 1,5 kat: ana ekran, saat seçme, not, Ayarlar ve rehber ekranlarında taşma yok)
```

#### i4. Dokunarak dinle

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Sesli komut ver" tuşuna bir kez dokundu
Uygulama: "Sesli komut ver. Mikrofonu açar ve dinler. Örneğin her gün saat dokuzda hatırlat diyebilirsiniz. Çalıştırmak için iki kez dokunun."
Kullanıcı: "Hatırlatma kur" tuşuna bir kez dokundu
Uygulama: "Hatırlatma kur. Son okutulan ilaç için saat seçip her gün hatırlatma kurar. Çalıştırmak için iki kez dokunun."
Kullanıcı: "Hatırlatma kur" tuşuna bir kez dokundu
Uygulama: "Önce ilacın karekodunu okutun."
Kullanıcı: "Hatırlatmalarım" tuşuna iki kez dokundu
Uygulama: "Hatırlatmalarım. Kurulu hatırlatmaları okur ve listeye götürür. Çalıştırmak için iki kez dokunun."
Uygulama: "Kurulu hatırlatmanız yok."
Kullanıcı: "Yardım" tuşuna bir kez dokundu
Uygulama: "Yardım. Bu ekrandaki tuşları ve yapılabilecekleri anlatır. Çalıştırmak için iki kez dokunun."
Kullanıcı: "Yardım" tuşuna bir kez dokundu
Uygulama: "Ana ekran. En üstte kamera var; ilacın karekodunu kameraya tutunca adını ve son kullanma tarihini söylerim. Kamera kapalıysa Kamerayı aç tuşuna basın. Hatırlatma kur: son okutulan ilaç için saat seçip her gün hatırlatma kurar. Aldım: ilacınızı aldığınızı kaydeder. Tekrar söyle: son söylediğimi tekrarlar. Sesli komut ver: mikrofonu açar; komutları duymak için yardım deyin. Hatırlatmalarım: kurulu hatırlatmaları okur. Bugün ilacımı aldım mı: bugünkü kayıtları okur. Ayarlar: konuşma hızı, yazı boyutu, renkler ve diğer ayarlar. Ekranın en altında hatırlatmalarınızın listesi var. Tuşlara bir kez dokununca adlarını söylerim, iki kez dokununca çalışırlar."
  (mikrofon hiç açılmadı)
```

#### i5. TalkBack açılıp kapanınca

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
  (TalkBack açıldı)
Kullanıcı: "Hatırlatma kur" tuşuna bir kez dokundu
Uygulama: "Önce ilacın karekodunu okutun."
  (TalkBack kapatıldı)
Kullanıcı: "Hatırlatma kur" tuşuna bir kez dokundu
Uygulama: "Hatırlatma kur. Son okutulan ilaç için saat seçip her gün hatırlatma kurar. Çalıştırmak için iki kez dokunun."
  (TalkBack açıldı)
  (TalkBack kapatıldı)
Kullanıcı: "Hatırlatma kur" tuşuna bir kez dokundu
Uygulama: "Hatırlatma kur. Son okutulan ilaç için saat seçip her gün hatırlatma kurar. Çalıştırmak için iki kez dokunun."
```

#### i6. Dokunarak dinleyi kapatma

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Ayarlar" tuşuna iki kez dokundu
Uygulama: "Ayarlar. Konuşma hızı, yazı boyutu, renkler, erteleme süresi ve diğer ayarları açar. Çalıştırmak için iki kez dokunun."
Uygulama: "Ayarlar ekranı. Seçenekleri duymak için Yardım tuşuna basın."
Kullanıcı: "Dokunarak dinle" tuşuna bir kez dokundu
Uygulama: "Dokunarak dinle. Şu an açık. Açıksa tuşa bir kez dokununca adını söyler, iki kez dokununca çalışır. Çalıştırmak için iki kez dokunun."
Kullanıcı: "Dokunarak dinle" tuşuna bir kez dokundu
Uygulama: "Dokunarak dinle kapatıldı. Tuşlar tek dokunuşla çalışır."
Kullanıcı: "Geri dön" düğmesine bastı
Uygulama: "Ana ekran."
Kullanıcı: "Hatırlatma kur" düğmesine bastı
Uygulama: "Önce ilacın karekodunu okutun."
```

#### j3. İlk kullanım rehberi (İleri ... Bitir)

```text
Kullanıcı: uygulamayı açtı
Uygulama: "Adım 1, toplam 5. İlaç okutma. İlacın kutusundaki karekodu telefonun arkasındaki kameraya tutun. İlacın adını ve son kullanma tarihini söylerim. Kamera kapalıysa önce Kamerayı aç tuşuna basın. Tuşlara bir kez dokununca adlarını söylerim, iki kez dokununca çalışırlar. Devam etmek için İleri, rehberi geçmek için Atla tuşuna basın."
Kullanıcı: "İleri" tuşuna iki kez dokundu
Uygulama: "İleri. Sonraki adıma geçer. Çalıştırmak için iki kez dokunun."
Uygulama: "Adım 2, toplam 5. Hatırlatma kur. Bir ilacı okuttuktan sonra Hatırlatma kur tuşuna basın. Saati seçin, isterseniz not ekleyin ve Kaydet tuşuna basın. Her gün o saatte bildirim gelir. Devam etmek için İleri, rehberi geçmek için Atla tuşuna basın."
Kullanıcı: "İleri" tuşuna iki kez dokundu
Uygulama: "İleri. Sonraki adıma geçer. Çalıştırmak için iki kez dokunun."
Uygulama: "Adım 3, toplam 5. Aldım. İlaç saati gelince bildirim gelir. İlacınızı aldıysanız Aldım tuşuna basın. Biraz sonra hatırlatılmasını isterseniz Ertele tuşuna basın. Devam etmek için İleri, rehberi geçmek için Atla tuşuna basın."
Kullanıcı: "İleri" tuşuna iki kez dokundu
Uygulama: "İleri. Sonraki adıma geçer. Çalıştırmak için iki kez dokunun."
Uygulama: "Adım 4, toplam 5. Hatırlatmalarım. Hatırlatmalarım tuşu kurulu hatırlatmalarınızı okur. Ekranın altındaki listeden bir hatırlatmayı silebilir ya da notunu değiştirebilirsiniz. Devam etmek için İleri, rehberi geçmek için Atla tuşuna basın."
Kullanıcı: "İleri" tuşuna iki kez dokundu
Uygulama: "İleri. Sonraki adıma geçer. Çalıştırmak için iki kez dokunun."
Uygulama: "Adım 5, toplam 5. Yardım. Her ekranda bir Yardım tuşu var; o ekrandaki tuşları anlatır. Bu rehberi Ayarlar ekranından tekrar dinleyebilirsiniz. Bitirmek için Bitir tuşuna basın."
Kullanıcı: "Bitir" tuşuna iki kez dokundu
Uygulama: "Bitir. Rehberi bitirir ve ana ekrana döner. Çalıştırmak için iki kez dokunun."
Uygulama: "Rehber bitti. İlaç Asistanı hazır."
Kullanıcı: uygulamayı kapatıp yeniden açtı
  (rehber yeniden açılmadı; "İlaç Asistanı hazır." dedi)
```

#### j4. Rehberi atlama ve Ayarlar'dan açma

```text
Kullanıcı: uygulamayı açtı
Uygulama: "Adım 1, toplam 5. İlaç okutma. İlacın kutusundaki karekodu telefonun arkasındaki kameraya tutun. İlacın adını ve son kullanma tarihini söylerim. Kamera kapalıysa önce Kamerayı aç tuşuna basın. Devam etmek için İleri, rehberi geçmek için Atla tuşuna basın."
Kullanıcı: "Tekrar söyle" düğmesine bastı
Uygulama: "Adım 1, toplam 5. İlaç okutma. İlacın kutusundaki karekodu telefonun arkasındaki kameraya tutun. İlacın adını ve son kullanma tarihini söylerim. Kamera kapalıysa önce Kamerayı aç tuşuna basın. Devam etmek için İleri, rehberi geçmek için Atla tuşuna basın."
Kullanıcı: "Atla" düğmesine bastı
Uygulama: "Rehber kapatıldı. İlaç Asistanı hazır. Rehberi Ayarlar ekranından tekrar açabilirsiniz."
Kullanıcı: uygulamayı kapatıp yeniden açtı
Kullanıcı: (yeniden açılış)
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Ayarlar" düğmesine bastı
Uygulama: "Ayarlar ekranı. Seçenekleri duymak için Yardım tuşuna basın."
Kullanıcı: "İlk kullanım rehberini tekrar göster" düğmesine bastı
Uygulama: "Adım 1, toplam 5. İlaç okutma. İlacın kutusundaki karekodu telefonun arkasındaki kameraya tutun. İlacın adını ve son kullanma tarihini söylerim. Kamera kapalıysa önce Kamerayı aç tuşuna basın. Devam etmek için İleri, rehberi geçmek için Atla tuşuna basın."
Kullanıcı: "İleri" düğmesine bastı
Uygulama: "Adım 2, toplam 5. Hatırlatma kur. Bir ilacı okuttuktan sonra Hatırlatma kur tuşuna basın. Saati seçin, isterseniz not ekleyin ve Kaydet tuşuna basın. Her gün o saatte bildirim gelir. Devam etmek için İleri, rehberi geçmek için Atla tuşuna basın."
Kullanıcı: "Atla" düğmesine bastı
Uygulama: "Rehber kapatıldı."
```

#### j5. Yardım tuşları

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Yardım" düğmesine bastı
Uygulama: "Ana ekran. En üstte kamera var; ilacın karekodunu kameraya tutunca adını ve son kullanma tarihini söylerim. Kamera kapalıysa Kamerayı aç tuşuna basın. Hatırlatma kur: son okutulan ilaç için saat seçip her gün hatırlatma kurar. Aldım: ilacınızı aldığınızı kaydeder. Tekrar söyle: son söylediğimi tekrarlar. Sesli komut ver: mikrofonu açar; komutları duymak için yardım deyin. Hatırlatmalarım: kurulu hatırlatmaları okur. Bugün ilacımı aldım mı: bugünkü kayıtları okur. Ayarlar: konuşma hızı, yazı boyutu, renkler ve diğer ayarlar. Ekranın en altında hatırlatmalarınızın listesi var."
Kullanıcı: "Hatırlatmalarım yardımı" düğmesine bastı
Uygulama: "Hatırlatmalarım bölümü. Her satırda saat, ilacın adı ve varsa notunuz yazar. Sil tuşu o hatırlatmayı sorup siler. Not tuşu notu ekler ya da değiştirir. Listeyi baştan dinlemek için Hatırlatmalarım tuşuna basın."
Kullanıcı: Coraspin kutusunu tuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Hatırlatma kur" düğmesine bastı
Uygulama: "Coraspin 100 miligram için hatırlatma saati seçin. Seçili saat: Sabah 09:00."
Kullanıcı: "Yardım" düğmesine bastı
Uygulama: "Hatırlatma saati ekranı. En üstte seçili saat yazılıdır. Sabah, öğle ve akşam tuşları hazır saatlerdir. Saat artı ve eksi saati, dakika artı ve eksi dakikayı beşer beşer değiştirir. Not ekle ile hatırlatmaya kendi notunuzu ekleyebilirsiniz. Kaydet hatırlatmayı kurar, Vazgeç kurmadan geri döner."
Kullanıcı: "Vazgeç" düğmesine bastı
Uygulama: "Hatırlatma kurulmadı."
Kullanıcı: "Ayarlar" düğmesine bastı
Uygulama: "Ayarlar ekranı. Seçenekleri duymak için Yardım tuşuna basın."
Kullanıcı: "Yardım" düğmesine bastı
Uygulama: "Ayarlar ekranı. Konuşma hızı: yavaş, normal ya da hızlı. Yazı boyutu: büyük ya da çok büyük. Renk teması: siyah üzerine sarı ya da siyah üzerine beyaz. Erteleme süresi: Ertele tuşunun kaç dakika sonra yeniden hatırlatacağı. Titreşim, dokunarak dinle, bip sesi ve iki kez dokununca dinle ayarlarını açıp kapatabilirsiniz. En altta ilk kullanım rehberini tekrar dinleme ve geri dönme tuşları var."
```

#### j6. Hatırlatmaya not (klavyeyle)

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Coraspin kutusunu tuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Hatırlatma kur" düğmesine bastı
Uygulama: "Coraspin 100 miligram için hatırlatma saati seçin. Seçili saat: Sabah 09:00."
Kullanıcı: "Not ekle" düğmesine bastı
Uygulama: "Coraspin 100 miligram için not ekranı. Notu yazabilir ya da Notu sesle söyle tuşuna basabilirsiniz."
Kullanıcı: klavyeyle "mavi kutudaki" yazdı
Kullanıcı: "Kaydet" düğmesine bastı
Uygulama: "Not eklendi: mavi kutudaki. Kaydetmek için Kaydet tuşuna basın."
Kullanıcı: "Kaydet" düğmesine bastı
Uygulama: "Hatırlatma kuruldu. Her gün 09:00'da size haber vereceğim. Notunuz: mavi kutudaki."
  (bildirim kuruldu: "Saat 09:00. Coraspin 100 miligram alma zamanı. Notunuz: mavi kutudaki.")
Kullanıcı: "Hatırlatmalarım" düğmesine bastı
Uygulama: "1 hatırlatmanız var. Sabah 09:00'da Coraspin 100 miligram. Notunuz: mavi kutudaki."
  (saat 09:00 oldu, bildirime dokunuldu)
Uygulama: "Saat 09:00. Coraspin 100 miligram alma zamanı. Notunuz: mavi kutudaki. Aldıysanız Aldım, ertelemek için Ertele düğmesine basın."
```

#### j7. Sesle not, değiştirme ve silme

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Not ekle" düğmesine bastı
Uygulama: "Coraspin 100 miligram için not ekranı. Notu yazabilir ya da Notu sesle söyle tuşuna basabilirsiniz."
Kullanıcı: "Notu sesle söyle" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "tok karnına beyaz kutudaki" dedi
Uygulama: "Notunuz: tok karnına beyaz kutudaki. Saklamak için Kaydet tuşuna basın."
Kullanıcı: "Kaydet" düğmesine bastı
Uygulama: "Not kaydedildi. Notunuz: tok karnına beyaz kutudaki."
Kullanıcı: "Notu değiştir" düğmesine bastı
Uygulama: "Coraspin 100 miligram için not ekranı. Şu anki notunuz: tok karnına beyaz kutudaki. Notu yazabilir ya da Notu sesle söyle tuşuna basabilirsiniz."
Kullanıcı: "Notu sil" düğmesine bastı
Uygulama: "Not silindi."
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
| Titreşim desenleri | Testte yalnızca hangi desenin istendiği görülüyor; titreşimin hissedilmesi telefonda. | Kutu okununca kısa; doğru ilaçta ve "Kaydet"/"Aldım"da iki kısa; tarihi geçmiş ya da yanlış kutuda tek uzun titreşim hissedilmeli. Ayarlar'da Titreşim kapatılınca hiç titrememeli. |
| Konuşma hızının duyulması | Testte yalnızca ses motoruna verilen hız değeri görülüyor. | Ayarlar'da Yavaş / Normal / Hızlı'yı seçin; örnek cümle gerçekten farklı hızda okunmalı. |
| Dokunarak dinle | Testte dokunuşlar taklit ediliyor. | TalkBack kapalıyken bir tuşa bir kez dokunun: çalışmamalı, adını söylemeli. Hemen bir kez daha dokunun: çalışmalı. Sonra TalkBack'i açın: uygulamanın kendi modu devre dışı kalmalı, TalkBack her zamanki gibi çalışmalı. |
| Renk temaları | Kontrast hesaplandı, ama ekranın parlaklığı telefona bağlı. | Ayarlar'da "Siyah üzerine sarı"yı seçin; bütün ekranlar sarı yazılı olmalı ve okunmalı. |
| Gerçek sesin duyulması | Testte ses motoru sahte; yalnızca cümleler kaydediliyor. | Türkçe sesin yüklü olduğundan emin olun. Cümlelerin anlaşılır okunduğunu, özellikle "09:00'da" ve "miligram" gibi okunuşları dinleyin. |
| Konuşma tanıma | Testte kullanıcının cümlesi hazır yazı olarak veriliyor. | "Sesli komut ver"e basıp c1–c6 senaryolarındaki cümleleri gerçekten söyleyin. Gürültülü bir ortamda da deneyin. |
| Bildirimin telefona gerçekten gelmesi | Testte yalnızca bildirimin "kurulduğu" görülüyor. | 2–3 dakika sonrası için hatırlatma kurun. Uygulamayı kapatın, ekranı kilitleyin; bildirim zamanında gelmeli, 10 ve 20 dakika sonra tekrarlamalı. |
| Uygulama kapalıyken bildirimdeki "Aldım" / "Ertele" | Arka planda çalışan kod yalnızca telefonda çalışıyor. | Uygulama kapalıyken bildirimdeki "Aldım"a basın; tekrar bildirimleri gelmemeli. "Ertele"ye basın; 10 dakika sonra yeni bildirim gelmeli. |
| Telefon yeniden başlatılınca hatırlatmalar | Telefonun açılışı taklit edilemiyor. | Hatırlatma kurup telefonu kapatıp açın; hatırlatma yine gelmeli. |
| Alarm izni / pil tasarrufu | İzin ekranları ve pil tasarrufu telefona özel. | "Alarmlar ve hatırlatıcılar" iznini verin. Samsung'da uygulamayı "Uyku moduna alınmayan uygulamalar"a ekleyip bildirimin geciktiğine bakın. |
| Gerçek TalkBack davranışı | Testte TalkBack yalnızca "açık" diye taklit ediliyor. | TalkBack'i açın. Her düğmeye dokununca adını okumalı, iki kez dokununca çalışmalı. Uygulamanın sesiyle TalkBack aynı anda konuşmamalı. TalkBack çok yavaş ayarlıyken mikrofonun TalkBack'i duyup duymadığına bakın. |
| Büyük yazı | Testte yazı büyütme yalnızca boyut olarak denendi. | Ayarlar'da "Çok büyük"ü seçin ve telefonun yazı boyutunu da büyütün; hiçbir yazı kesilmemeli, bütün ekranlar kaydırılarak okunabilmeli. |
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

**Saat dilimi:** Testleri Türkiye saatiyle çalıştırın
(`TZ=Europe/Istanbul flutter test`). d1–d3 senaryoları "şimdi"yi Türkiye
saatiyle hesapladığı için, bilgisayar başka bir saat dilimindeyse günün bazı
saatlerinde tarih farkından başarısız olabilir (üçüncü turda New York saatiyle
denendi: d1–d3 hem bu dalda hem `main`'de aynı şekilde başarısız oldu; diğer
295 test geçti). Bu, uygulamanın değil testin varsayımıdır.
