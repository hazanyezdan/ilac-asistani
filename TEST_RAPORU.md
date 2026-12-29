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

**Beşinci tur (erişilebilirlik incelemesi):** Yeni özellikten önce uygulamanın
tamamı yalnızca görme engelli kişilerin kullanacağı gözüyle incelendi: her
ekranda en fazla dört büyük tuş ve sabit tuş yerleri, ekran adlarının
söylenmesi, kod bulunamayınca yönlendirme, doz bilgisi, tek tekrar
hatırlatma ve ayarı, onay ve "Geri al", uzun listede özet, sesli komutlar,
TalkBack. Bulgular ve değişiklikler bölüm 11'de; bölüm 7 ve 10.4'teki
dökümler yeni düzene göre yenilendi.

**Altıncı tur (birden fazla ilaca tek seferde hatırlatma):** "Başka ilaç
ekle" yalnızca yeni **Hatırlatma kur** ekranında çıkar; ana ekran dört tuşta
kaldı. Ayrıntılar, testler ve dökümler bölüm 12'de; ekran görüntüleri
`ekran_goruntuleri/` klasöründe.

**Dördüncü tur (demo hazırlığı):** Önceki canlı gösterimde yaşanan üç sorun
için önce sorunu yeniden üreten testler yazıldı (eski kodda başarısız
oldukları görüldü), sonra düzeltildi: (1) uygulama konuşurken araya giren
komutta hata vermesi, (2) "Aldım" sonrası yanlış "Dikkat, bu hatırlatılan
ilaç değil" uyarısı, (3) yavaş konuşma ve uzun cümleler. Ayrıntılar bölüm
10'da; "zorlama" senaryoları ve dökümleri bölüm 10.4'te.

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
| Toplam test | **377** (erişilebilirlik turundaki 359 + çoklu ilaç turunda 18 yeni test, bölüm 12.3) |
| Geçen | **377** |
| Başarısız | **0** |
| Kod kapsamı | **%91,7** (3.275 satırın 3.002'si). Erişilebilirlik turunda %90,3, demo turunda %92,0, ilk turdan önce %79,0'du. |
| `flutter analyze` | **Hata ve uyarı yok.** 15 bilgi notu var; hepsi aynı not: "`package:flutter/material.dart` eski, yerine `material_ui` kullanın". Bu not bilgisayardaki Flutter'ın projeden yeni olmasından geliyor, uygulamayı etkilemiyor. Önceki 12 nota yeni Hatırlatma kur ekranı, ekran görüntüsü aracı ve çoklu ilaç senaryoları eklendi. |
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
| **Demo turu:** `test/is_yoneticisi_test.dart`, `test/senaryolar/m_zorlama_test.dart`, f3–f4 ve doğru ilaç birim testleri | Bölüm 10 | 36 | Geçti |
| **Erişilebilirlik:** `test/erisilebilirlik_birim_test.dart` | Yeni sesli komutlar, liste özeti, iyelik eki, saat seçici, tekrar hatırlatma ayarı | 13 | Geçti |
| **Erişilebilirlik:** `test/senaryolar/n_erisilebilirlik_test.dart` | n1–n5: ekran adları, TalkBack, hız, sesli komutlar | 5 | Geçti |
| **Erişilebilirlik:** d5, e7–e9, g3, ünite birim testi, `ekran_test`'te alt ekranların tuş yerleri | Bölüm 11.3 | 7 | Geçti |
| **Çoklu ilaç:** `test/coklu_ilac_birim_test.dart` | Liste sayma, hatırlatma taslağı (ekleme, aynı ilaç, en fazla 5, çıkarma), yeni sesli komutlar | 11 | Geçti |
| **Çoklu ilaç:** `test/senaryolar/o_coklu_ilac_test.dart` | o1–o7: tuşla ve sesle birden fazla ilaç, ekran düzeni | 7 | Geçti |
| **Toplam** | | **377** | **Hepsi geçti** |

### 3.2 Dosya dosya kod kapsamı

"Kapsam", testler çalışırken o dosyadaki satırların yüzde kaçının en az bir kez
çalıştığını gösterir.

| Dosya | Çalışan satır | Kapsam |
| --- | ---: | ---: |
| `lib/ajanda.dart` | 259 / 273 | %94,9 |
| `lib/ayarlar.dart` | 85 / 94 | %90,4 |
| `lib/ayarlar_sayfasi.dart` | 123 / 124 | %99,2 |
| `lib/bip.dart` | 34 / 34 | %100 |
| `lib/cihaz.dart` | 0 / 5 | %0,0 |
| `lib/dokunarak_dinle.dart` | 40 / 41 | %97,6 |
| `lib/dugmeler.dart` | 139 / 139 | %100 |
| `lib/duyurucu.dart` | 38 / 38 | %100 |
| `lib/hata_yakalayici.dart` | 25 / 33 | %75,8 |
| `lib/hatirlatma_servisi.dart` | 131 / 145 | %90,3 |
| `lib/hatirlatmalarim_sayfasi.dart` | 118 / 118 | %100 |
| `lib/ilac_veritabani.dart` | 63 / 66 | %95,5 |
| `lib/is_yoneticisi.dart` | 80 / 83 | %96,4 |
| `lib/karekod.dart` | 97 / 99 | %98,0 |
| `lib/komutlar.dart` | 87 / 99 | %87,9 |
| `lib/main.dart` | 753 / 938 | %80,3 |
| `lib/menu_sayfasi.dart` | 29 / 30 | %96,7 |
| `lib/not_sayfasi.dart` | 61 / 62 | %98,4 |
| `lib/rehber.dart` | 37 / 37 | %100 |
| `lib/saat_ayristir.dart` | 98 / 102 | %96,1 |
| `lib/saat_secici.dart` | 99 / 99 | %100 |
| `lib/ses.dart` | 122 / 137 | %89,1 |
| `lib/tema.dart` | 64 / 64 | %100 |
| `lib/titresim.dart` | 18 / 19 | %94,7 |
| `lib/turkce.dart` | 51 / 52 | %98,1 |
| `lib/yardim.dart` | 13 / 13 | %100 |
| `lib/yazi_eslestirme.dart` | 74 / 76 | %97,4 |
| `lib/yazi_okuyucu.dart` | 1 / 17 | %5,9 |
| `lib/zamanlama.dart` | 24 / 24 | %100 |
| **Toplam** | **2.763 / 3.061** | **%90,3** |

Kapsamı düşük kalan yerler ve nedenleri:
- `yazi_okuyucu.dart` (%5,9): Kutunun fotoğrafını çekip yazısını okuyan kısım.
  Gerçek kamera ve Google ML Kit gerektirdiği için bilgisayarda çalışmıyor.
  Fotoğraftan çıkan yazının ilaç adıyla eşleştirilmesi ise ayrıca test edildi
  (`yazi_eslestirme.dart` %97,3).
- `cihaz.dart` (%0): Telefona özel küçük kod (bip sesi çalma, ses ayarlarını
  açma). Yalnızca telefonda çalışıyor.
- `ses.dart` (%73,0): Konuşma tanımanın hata verip yeniden denediği kısımlar
  (ör. "tanıyıcı meşgul" hatası). Bunlar ancak gerçek telefonda oluşuyor.
- `main.dart` (%80,3): Kalan satırların çoğu izin reddedilince söylenen
  cümleler, fener, bazı sesli ayar komutlarının dalları (ör. "yazıları
  küçült") ve gerçek zamana bağlı "10 saniye / 15 saniye" kendiliğinden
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
| d. Bildirim kurulan saatte ve 10 dakika sonra bir kez (erişilebilirlik incelemesinden önce 10 ve 20 dakika) | d1 | Geçti |
| d. "10 dakika sonra tekrar hatırlat" ayarı | d5, n5 | Geçti |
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
| j. İlk kullanım rehberi (İleri, Geri ile kapatma, bir daha açılmaması, Ayarlar'dan açılması) | j3, j4 | Geçti |
| n. Erişilebilirlik incelemesi (ekran adları, TalkBack, hız, sesli komutlar, özet, geri al) | n1–n5, e7–e9, g3, d5 | Geçti (bölüm 11) |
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
Uygulama: "Hatırlatma kur ekranı. Coraspin 100 miligram. Saat: Sabah 09:00."
Kullanıcı: "Saat: Sabah 09:00" düğmesine bastı
Uygulama: "Hatırlatma saati ekranı, Coraspin 100 miligram. Seçili saat: Sabah 09:00."
Kullanıcı: "Hazır saat" düğmesine bastı
Uygulama: "Öğlen 12:00"
Kullanıcı: "Hazır saat" düğmesine bastı
Uygulama: "Akşam 20:00"
Kullanıcı: "Daha erken" düğmesine bastı
Uygulama: "Akşam 19:45"
Kullanıcı: "Daha erken" düğmesine bastı
Uygulama: "Akşam 19:30"
Kullanıcı: "Daha erken" düğmesine bastı
Uygulama: "Akşam 19:15"
Kullanıcı: "Daha erken" düğmesine bastı
Uygulama: "Akşam 19:00"
Kullanıcı: "Daha geç" düğmesine bastı
Uygulama: "Akşam 19:15"
Kullanıcı: "Tamam" düğmesine bastı
Uygulama: "Hatırlatma kur ekranı. Saat: Akşam 19:15."
Kullanıcı: "Kaydet" düğmesine bastı
Uygulama: "Hatırlatma kuruldu. Her gün 19:15'te."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Hatırlatmalarım" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı. 1 hatırlatmanız var. Akşam 19:15'te Coraspin 100 miligram."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ana ekran."
```

#### b2. İlaç okutulmadan "Hatırlatma kur"

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Hatırlatma kur" düğmesine bastı
Uygulama: "Önce ilacın karekodunu okutun."
```

#### b3. Saat seçerken "Geri"

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Majezik kutusunun karekodunu tuttu
Uygulama: "Majezik 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Hatırlatma kur" düğmesine bastı
Uygulama: "Hatırlatma kur ekranı. Majezik 100 miligram. Saat: Sabah 09:00."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Hatırlatma kurulmadı."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Hatırlatmalarım" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı. Kurulu hatırlatmanız yok."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ana ekran."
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
Uygulama: "Coraspin 100 miligram için her gün sabah 09:00'da hatırlatma kurulsun mu?"
  (mikrofon açıldı)
Kullanıcı: "evet" dedi
Uygulama: "Hatırlatma kuruldu. Her gün 09:00'da."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Hatırlatmalarım" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı. 1 hatırlatmanız var. Sabah 09:00'da Coraspin 100 miligram."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ana ekran."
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
Uygulama: "Coraspin 100 miligram için her gün akşam 20:00'de hatırlatma kurulsun mu?"
  (mikrofon açıldı)
Kullanıcı: "evet" dedi
Uygulama: "Hatırlatma kuruldu. Her gün 20:00'de."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Hatırlatmalarım" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı. 1 hatırlatmanız var. Akşam 20:00'de Coraspin 100 miligram."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ana ekran."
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
Uygulama: "Coraspin 100 miligram için her gün sabah 09:30'da hatırlatma kurulsun mu?"
  (mikrofon açıldı)
Kullanıcı: "evet" dedi
Uygulama: "Hatırlatma kuruldu. Her gün 09:30'da."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Hatırlatmalarım" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı. 1 hatırlatmanız var. Sabah 09:30'da Coraspin 100 miligram."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ana ekran."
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
Uygulama: "Anlayamadım. Komutları duymak için yardım deyin."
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
Uygulama: "Saat kaçta hatırlatayım? Örneğin sabah dokuzda."
  (mikrofon açıldı)
Kullanıcı: "bilmiyorum" dedi
Uygulama: "Anlayamadım, saati tekrar söyler misiniz?"
  (mikrofon açıldı)
Kullanıcı: "şey" dedi
Uygulama: "Saati anlayamadım, hatırlatma kurmadım."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Hatırlatmalarım" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı. Kurulu hatırlatmanız yok."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ana ekran."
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
Uygulama: "Coraspin 100 miligram için her gün sabah 09:00'da hatırlatma kurulsun mu?"
  (mikrofon açıldı)
Kullanıcı: "hayır akşam dokuzda" dedi
Uygulama: "Coraspin 100 miligram için her gün akşam 21:00'de hatırlatma kurulsun mu?"
  (mikrofon açıldı)
Kullanıcı: "evet" dedi
Uygulama: "Hatırlatma kuruldu. Her gün 21:00'de."
```

#### d1. Bildirimlerin kurulduğu saatler

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Coraspin kutusunu okuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Hatırlatma kur" düğmesine bastı
Uygulama: "Hatırlatma kur ekranı. Coraspin 100 miligram. Saat: Sabah 09:00."
Kullanıcı: "Saat: Sabah 09:00" düğmesine bastı
Uygulama: "Hatırlatma saati ekranı, Coraspin 100 miligram. Seçili saat: Sabah 09:00."
Kullanıcı: "Hazır saat" düğmesine bastı
Uygulama: "Öğlen 12:00"
Kullanıcı: "Hazır saat" düğmesine bastı
Uygulama: "Akşam 20:00"
Kullanıcı: "Tamam" düğmesine bastı
Uygulama: "Hatırlatma kur ekranı. Saat: Akşam 20:00."
Kullanıcı: "Kaydet" düğmesine bastı
Uygulama: "Hatırlatma kuruldu. Her gün 20:00'de."
  (bildirim kurulu: 2026-12-30T20:00:00 "İlaç zamanı")
  (bildirim kurulu: 2026-12-30T20:10:00 "İlacınızı aldınız mı?")
  (son kullanma uyarısı kurulu: 2027-03-01T10:00:00 "Dikkat, Coraspin 100 miligram için kayıtlı kutunun son kullanma tarihine 30 gün kaldı (31 Mart 2027). Yeni kutu aldıysanız karekodunu okutun.")
  (son kullanma uyarısı kurulu: 2027-03-24T10:00:00 "Dikkat, Coraspin 100 miligram için kayıtlı kutunun son kullanma tarihine 7 gün kaldı (31 Mart 2027). Yeni kutu aldıysanız karekodunu okutun.")
  (son kullanma uyarısı kurulu: 2027-04-01T10:00:00 "Dikkat, Coraspin 100 miligram için kayıtlı kutunun son kullanma tarihi geçmiş (31 Mart 2027). Yeni kutu aldıysanız karekodunu okutun.")
```

#### d2. "Aldım" sonrası tekrarların iptali

```text
  (hatırlatma saati geldi, bildirime dokunuldu)
Kullanıcı: uygulamayı açtı
Uygulama: "Saat 00:57. Coraspin 100 miligram alma zamanı. Aldım ya da Ertele düğmesine basın."
Kullanıcı: "Aldım" düğmesine bastı
Uygulama: "Kaydedildi. Coraspin 100 miligram bugün tekrar hatırlatılmayacak."
  (bildirim kurulu: 2026-12-31T00:57:00 "İlaç zamanı")
  (bildirim kurulu: 2026-12-31T01:07:00 "İlacınızı aldınız mı?")
```

#### d3. "Ertele"

```text
  (hatırlatma saati geldi, bildirime dokunuldu)
Kullanıcı: uygulamayı açtı
Uygulama: "Saat 00:57. Coraspin 100 miligram alma zamanı. Aldım ya da Ertele düğmesine basın."
Kullanıcı: "Ertele" düğmesine bastı
Uygulama: "10 dakika sonra tekrar hatırlatacağım."
  (bildirim kurulu: 2026-12-31T00:57:00 "İlaç zamanı")
  (bildirim kurulu: 2026-12-31T01:07:00 "İlacınızı aldınız mı?")
  (bildirim kurulu: 2026-12-30T01:07:17 "Ertelenen ilaç hatırlatması")
```

#### d4. Bildirimdeki "Aldım" düğmesi

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: bildirime dokundu
Uygulama: "Saat 00:57. Coraspin 100 miligram alma zamanı. Aldım ya da Ertele düğmesine basın."
Kullanıcı: bildirimdeki "Aldım" düğmesine bastı
Uygulama: "Kaydedildi. Coraspin 100 miligram bugün tekrar hatırlatılmayacak."
```

#### e1. Ajandayı listeleme ve okuma

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Hatırlatmalarım" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı. 2 hatırlatmanız var. Sabah 09:00'da Coraspin 100 miligram. Akşam 21:00'de Majezik 100 miligram."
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
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Hatırlatmalarım" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı. 2 hatırlatmanız var. Sabah 09:00'da Coraspin 100 miligram. Akşam 21:00'de Majezik 100 miligram."
Kullanıcı: listede "09:00" hatırlatmasına bastı
Uygulama: "Hatırlatma ekranı. Her gün sabah saat 09:00, Coraspin 100 miligram."
Kullanıcı: "Sil" düğmesine bastı
Uygulama: "Sabah 09:00 Coraspin 100 miligram hatırlatması silinsin mi?"
Kullanıcı: "Evet" düğmesine bastı
Uygulama: "Hatırlatma silindi. Geri almak için 30 saniye içinde Geri al tuşuna basın."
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
Uygulama: "Hatırlatma silindi. Geri almak için 30 saniye içinde Sesli komut ver tuşuna basıp geri al deyin."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Hatırlatmalarım" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı. 1 hatırlatmanız var. Sabah 09:00'da Coraspin 100 miligram."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ana ekran."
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
Uygulama: "Hatırlatma silindi. Geri almak için 30 saniye içinde Sesli komut ver tuşuna basıp geri al deyin."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Hatırlatmalarım" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı. 1 hatırlatmanız var. Sabah 09:00'da Coraspin 100 miligram."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ana ekran."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Hatırlatmalarım" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı. 1 hatırlatmanız var. Sabah 09:00'da Coraspin 100 miligram."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ana ekran."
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
Uygulama: "Silinecek hatırlatmayı bulamadım."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Hatırlatmalarım" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı. 2 hatırlatmanız var. Sabah 09:00'da Coraspin 100 miligram. Sabah 09:00'da Majezik 100 miligram."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ana ekran."
```

#### f1. Doğru ilaç kontrolü (bildirimden sonra)

```text
  (Coraspin hatırlatmasının saati geldi, bildirime dokunuldu)
Kullanıcı: uygulamayı açtı
Uygulama: "Saat 00:56. Coraspin 100 miligram alma zamanı. Aldım ya da Ertele düğmesine basın."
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
Uygulama: "Saat 00:56. Coraspin 100 miligram alma zamanı. Aldım ya da Ertele düğmesine basın."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Bugün ilacımı aldım mı?" düğmesine bastı
Uygulama: "Bugünkü kayıtlarınız. Gece 00:56 Coraspin 100 miligram: aldım kaydı yok."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ana ekran."
Kullanıcı: "Aldım" düğmesine bastı
Uygulama: "Kaydedildi. Coraspin 100 miligram bugün tekrar hatırlatılmayacak."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Bugün ilacımı aldım mı?" düğmesine bastı
Uygulama: "Bugünkü kayıtlarınız. Gece 00:56 Coraspin 100 miligram: aldınız, saat 00:56'da."
```

#### g2. Sesle "aldım" ve "bugün aldım mı"

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "aldım" dedi
Uygulama: "Kaydedildi."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "bugün ilacımı aldım mı" dedi
Uygulama: "Bugünkü kayıtlarınız. Öğlen 12:55 Coraspin 100 miligram: saati henüz gelmedi. Ayrıca bugün hatırlatma dışında 1 aldım kaydı var: saat 00:56'da."
```

#### h1. Ayarlar yeniden açılışta korunur

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Ayarlar" düğmesine bastı
Uygulama: "Ayarlar ekranı."
Kullanıcı: "Ses ve dokunma" düğmesine bastı
Uygulama: "Ses ve dokunma ayarları."
Kullanıcı: "Bip sesiyle yönlendirme" düğmesine bastı
Uygulama: "Bip sesi kapatıldı."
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
Uygulama: "Bip sesi kapatıldı."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "bip sesini aç" dedi
Uygulama: "Bip sesi açıldı."
```

#### i1. Ekrana iki kez dokununca dinle

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: ekrana (durum yazısına) iki kez dokundu
  (ayar kapalı: mikrofon açılmadı)
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Ayarlar" düğmesine bastı
Uygulama: "Ayarlar ekranı."
Kullanıcı: "Ses ve dokunma" düğmesine bastı
Uygulama: "Ses ve dokunma ayarları."
Kullanıcı: "Ekrana iki kez dokununca dinle" düğmesine bastı
Uygulama: "Ekrana iki kez dokununca dinleme açıldı."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ayarlar ekranı."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ana ekran."
Kullanıcı: ekrana (durum yazısına) iki kez dokundu
  (mikrofon açıldı)
Kullanıcı: "yardım" dedi
Uygulama: "Şunları söyleyebilirsiniz: tekrar söyle. Aldım. Ertele. Ajandamı oku. Hepsini oku. Dokuzdaki hatırlatmayı sil. Geri al. Dokuzdaki hatırlatmaya not ekle. Başka ilaç ekle. Okuttuğum ilaçların hepsi için dokuzda hatırlat. Bugün ilacımı aldım mı. Feneri aç. Feneri kapat. Daha yavaş konuş. Titreşimi kapat. Tekrar hatırlatmayı kapat. Ayarları aç. Menüyü aç. Sus. Bip sesini kapat. Bip sesini aç. Bir ilaç okuttuktan sonra, her gün saat dokuzda hatırlat da diyebilirsiniz."
```

#### i2. TalkBack açıkken konuşma

```text
  (TalkBack açık)
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Hatırlatmalarım" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı. Kurulu hatırlatmanız yok."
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
Uygulama: "Şunları söyleyebilirsiniz: tekrar söyle. Aldım. Ertele. Ajandamı oku. Hepsini oku. Dokuzdaki hatırlatmayı sil. Geri al. Dokuzdaki hatırlatmaya not ekle. Başka ilaç ekle. Okuttuğum ilaçların hepsi için dokuzda hatırlat. Bugün ilacımı aldım mı. Feneri aç. Feneri kapat. Daha yavaş konuş. Titreşimi kapat. Tekrar hatırlatmayı kapat. Ayarları aç. Menüyü aç. Sus. Bip sesini kapat. Bip sesini aç. Bir ilaç okuttuktan sonra, her gün saat dokuzda hatırlat da diyebilirsiniz."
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
Uygulama: "Saat 09:00. Coraspin 100 miligram alma zamanı. Aldım ya da Ertele düğmesine basın."
```

#### k3. İzinler yalnızca düğmeyle istenir

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Kamerayı aç" düğmesine bastı
Uygulama: "Açılan pencerede Uygulamayı kullanırken düğmesine dokunun."
  (Android izin penceresi açıldı, kullanıcı izin verdi)
Uygulama: "Kamera açıldı. Karekodu kameraya tutun."
```

#### l3. Kutu yazısından tahmin cümlesi

```text
Kullanıcı: kutunun ön yüzünü (CORASPIN 100 mg) 10 saniye kameraya tuttu
Uygulama: "Kutunun yazısından: muhtemelen Coraspin 100 miligram. Kesin değil, mümkünse karekodu okutun."
  (karekod okunamayınca kutu yazısından tahmin)
```

### Yeni özelliklerin dökümleri

#### h3. Ayarlar ekranı ve yeniden açılış

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Ayarlar" düğmesine bastı
Uygulama: "Ayarlar ekranı."
Kullanıcı: "Ses ve dokunma" düğmesine bastı
Uygulama: "Ses ve dokunma ayarları."
Kullanıcı: "Konuşma hızı: Normal" düğmesine bastı
Uygulama: "Konuşma hızı: Hızlı. Bu cümleyi hızlı hızda okuyorum."
Kullanıcı: "Konuşma hızı: Hızlı" düğmesine bastı
Uygulama: "Konuşma hızı: Yavaş. Bu cümleyi yavaş hızda okuyorum."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ayarlar ekranı."
Kullanıcı: "Görünüm" düğmesine bastı
Uygulama: "Görünüm ayarları."
Kullanıcı: "Yazı boyutu: Büyük" düğmesine bastı
Uygulama: "Yazı boyutu: Çok büyük."
Kullanıcı: "Renk teması: Siyah üzerine beyaz" düğmesine bastı
Uygulama: "Renk teması: Siyah üzerine sarı."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ayarlar ekranı."
Kullanıcı: "Hatırlatmalar" düğmesine bastı
Uygulama: "Hatırlatmalar ayarları."
Kullanıcı: "Erteleme süresi: 10 dakika" düğmesine bastı
Uygulama: "Erteleme süresi: 15 dakika. Ertele tuşu 15 dakika sonra yeniden hatırlatır."
  (bildirim yeniden kuruldu, düğmeler: Aldım, Ertele (15 dakika))
Kullanıcı: "Titreşim" düğmesine bastı
Uygulama: "Titreşim kapatıldı."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ayarlar ekranı."
Kullanıcı: "Ses ve dokunma" düğmesine bastı
Uygulama: "Ses ve dokunma ayarları."
Kullanıcı: "Dokunarak dinle" düğmesine bastı
Uygulama: "Dokunarak dinle açıldı. Tuşlara bir kez dokununca adlarını söylerim, iki kez dokununca çalışırlar."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Geri. Ayarlar ekranına döner. Çalıştırmak için iki kez dokunun."
Kullanıcı: "Geri" tuşuna bir kez dokundu
Uygulama: "Ayarlar ekranı."
Kullanıcı: uygulamayı kapatıp yeniden açtı
  (Ayarlarda: Konuşma hızı Yavaş, Yazı boyutu Çok büyük, Renk teması Siyah üzerine sarı, Erteleme süresi 15 dakika; konuşma hızı açılışta 0.45)
```

#### h4. Erteleme süresi 15 dakika

```text
  (erteleme süresi Ayarlar'da 15 dakika seçili)
  (hatırlatma saati geldi, bildirime dokunuldu)
Kullanıcı: uygulamayı açtı
Uygulama: "Saat 00:57. Coraspin 100 miligram alma zamanı. Aldım ya da Ertele düğmesine basın."
Kullanıcı: "Ertele" düğmesine bastı
Uygulama: "15 dakika sonra tekrar hatırlatacağım."
  (ertelenen bildirim kurulu: 2026-12-30T01:12:03 "Ertelenen ilaç hatırlatması", düğmeler: Aldım, Ertele (15 dakika))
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
Uygulama: "Hatırlatma kur ekranı. Coraspin 100 miligram. Saat: Sabah 09:00."
Kullanıcı: "Kaydet" düğmesine bastı
  (titreşim: kısa + kısa)
Uygulama: "Hatırlatma kuruldu. Her gün 09:00'da."
Kullanıcı: "Aldım" düğmesine bastı
  (titreşim: kısa + kısa)
Uygulama: "Kaydedildi."
  (sesli komutta anlaşılmayan bir cümle söylendi)
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (titreşim: kısa)
  (mikrofon açıldı)
Kullanıcı: "bugün hava çok güzel" dedi
  (titreşim: uzun)
Uygulama: "Anlayamadım. Komutları duymak için yardım deyin."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Ayarlar" düğmesine bastı
Uygulama: "Ayarlar ekranı."
Kullanıcı: "Hatırlatmalar" düğmesine bastı
Uygulama: "Hatırlatmalar ayarları."
Kullanıcı: "Titreşim" düğmesine bastı
Uygulama: "Titreşim kapatıldı."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ayarlar ekranı."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Geri" düğmesine bastı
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
Uygulama: "Hatırlatma kur ekranı. Coraspin 100 miligram. Saat: Sabah 09:00."
Kullanıcı: "Kaydet" düğmesine bastı
Uygulama: "Hatırlatma kuruldu. Her gün 09:00'da."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Hatırlatmalarım" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı. 1 hatırlatmanız var. Sabah 09:00'da Coraspin 100 miligram."
Kullanıcı: listede "09:00" hatırlatmasına bastı
Uygulama: "Hatırlatma ekranı. Her gün sabah saat 09:00, Coraspin 100 miligram."
Kullanıcı: "Not ekle" düğmesine bastı
Uygulama: "Not ekranı, Coraspin 100 miligram. Notu yazabilir ya da Notu sesle söyle tuşuna basabilirsiniz."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Not değişmedi. Hatırlatma ekranı."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ana ekran."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Ayarlar" düğmesine bastı
Uygulama: "Ayarlar ekranı."
Kullanıcı: "Ses ve dokunma" düğmesine bastı
Uygulama: "Ses ve dokunma ayarları."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ayarlar ekranı."
Kullanıcı: "Görünüm" düğmesine bastı
Uygulama: "Görünüm ayarları."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ayarlar ekranı."
Kullanıcı: "Hatırlatmalar" düğmesine bastı
Uygulama: "Hatırlatmalar ayarları."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ayarlar ekranı."
Kullanıcı: "İlk kullanım rehberi" düğmesine bastı
Uygulama: "İlk kullanım rehberi. Adım 1, toplam 5. İlaç okutma. İlacın kutusundaki karekodu telefonun arkasındaki kameraya tutun. İlacın adını miligramıyla birlikte ve son kullanma tarihini söylerim. Kod bulunamazsa nasıl tutacağınızı söylerim. Kamera kapalıysa önce Kamerayı aç tuşuna basın. Devam etmek için en alttaki İleri tuşuna basın. Rehberi kapatmak için sol üstteki Geri tuşuna basın."
Kullanıcı: "İleri" düğmesine bastı
Uygulama: "Adım 2, toplam 5. Hatırlatma kur. Bir ilacı okuttuktan sonra Hatırlatma kur tuşuna basın. Saati seçin ve en alttaki Kaydet tuşuna basın. Her gün o saatte bildirim gelir. Devam etmek için en alttaki İleri tuşuna basın."
Kullanıcı: "İleri" düğmesine bastı
Uygulama: "Adım 3, toplam 5. Aldım. İlaç saati gelince bildirim gelir. İlacınızı aldıysanız Aldım tuşuna basın. Biraz sonra hatırlatılmasını isterseniz Ertele tuşuna basın. Aldım demezseniz 10 dakika sonra bir kez daha hatırlatırım. Devam etmek için en alttaki İleri tuşuna basın."
Kullanıcı: "İleri" düğmesine bastı
Uygulama: "Adım 4, toplam 5. Hatırlatmalarım. Sol üst köşedeki Menü tuşunda Hatırlatmalarım var. Orada bir hatırlatmanın üstüne basıp notunu değiştirebilir ya da onu silebilirsiniz. Devam etmek için en alttaki İleri tuşuna basın."
Kullanıcı: "İleri" düğmesine bastı
Uygulama: "Adım 5, toplam 5. Yardım. Her ekranda sağ üst köşede Yardım tuşu var; o ekrandaki tuşları anlatır. Geri tuşu hep sol üst köşede, ana işlem hep en alttadır. Bu rehberi Ayarlar ekranından tekrar dinleyebilirsiniz. Bitirmek için en alttaki Bitir tuşuna basın."
Kullanıcı: "Bitir" düğmesine bastı
Uygulama: "Rehber bitti. Ayarlar ekranı."
  (yazı boyutu Çok büyük, telefonun yazısı 1,5 kat: ana ekran, saat seçme, Menü, Hatırlatmalarım, hatırlatma, not, Ayarlar (üç grup) ve rehber ekranlarında taşma yok)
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
Kullanıcı: "Menü" tuşuna iki kez dokundu
Uygulama: "Menü. Hatırlatmalarım, Bugün ilacımı aldım mı, Fener ve Ayarlar. Çalıştırmak için iki kez dokunun."
Uygulama: "Menü."
Kullanıcı: "Hatırlatmalarım" tuşuna iki kez dokundu
Uygulama: "Hatırlatmalarım. Kurulu hatırlatmaları açar; önce kaç tane olduğunu söyler. Çalıştırmak için iki kez dokunun."
Uygulama: "Hatırlatmalarım ekranı. Kurulu hatırlatmanız yok."
Kullanıcı: "Geri" tuşuna iki kez dokundu
Uygulama: "Geri. Önceki ekrana döner. Çalıştırmak için iki kez dokunun."
Uygulama: "Menü."
Kullanıcı: "Geri" tuşuna iki kez dokundu
Uygulama: "Geri. Ana ekrana döner. Çalıştırmak için iki kez dokunun."
Uygulama: "Ana ekran."
Kullanıcı: "Yardım" tuşuna bir kez dokundu
Uygulama: "Yardım. Bu ekrandaki tuşları ve yapılabilecekleri anlatır. Çalıştırmak için iki kez dokunun."
Kullanıcı: "Yardım" tuşuna bir kez dokundu
Uygulama: "Ana ekran. En üstte kamera var; ilacın karekodunu kameraya tutunca adını miligramıyla birlikte ve son kullanma tarihini söylerim. Altında dört tuş var. Sol üstte Hatırlatma kur: son okutulan ilaç için saat seçer. Hatırlatma gelince bu tuş Ertele olur. Sağ üstte Aldım: ilacınızı aldığınızı kaydeder. Ortada Tekrar söyle: son söylediğimi tekrarlar. En altta Sesli komut ver: mikrofonu açar; komutları duymak için yardım deyin. Sol üst köşedeki Menü tuşunda Hatırlatmalarım, Bugün ilacımı aldım mı, Fener ve Ayarlar var. Tuşlara bir kez dokununca adlarını söylerim, iki kez dokununca çalışırlar."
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
Kullanıcı: "Menü" tuşuna iki kez dokundu
Uygulama: "Menü. Hatırlatmalarım, Bugün ilacımı aldım mı, Fener ve Ayarlar. Çalıştırmak için iki kez dokunun."
Uygulama: "Menü."
Kullanıcı: "Ayarlar" tuşuna iki kez dokundu
Uygulama: "Ayarlar. Konuşma hızı, yazı boyutu, renkler ve hatırlatma ayarlarını açar. Çalıştırmak için iki kez dokunun."
Uygulama: "Ayarlar ekranı."
Kullanıcı: "Ses ve dokunma" tuşuna iki kez dokundu
Uygulama: "Ses ve dokunma. Ses ve dokunma ayarlarını açar. Çalıştırmak için iki kez dokunun."
Uygulama: "Ses ve dokunma ayarları."
Kullanıcı: "Dokunarak dinle" tuşuna bir kez dokundu
Uygulama: "Dokunarak dinle. Şu an açık. Açıksa tuşa bir kez dokununca adını söyler, iki kez dokununca çalışır. Çalıştırmak için iki kez dokunun."
Kullanıcı: "Dokunarak dinle" tuşuna bir kez dokundu
Uygulama: "Dokunarak dinle kapatıldı. Tuşlar tek dokunuşla çalışır."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ayarlar ekranı."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ana ekran."
Kullanıcı: "Hatırlatma kur" düğmesine bastı
Uygulama: "Önce ilacın karekodunu okutun."
```

#### j3. İlk kullanım rehberi (İleri ... Bitir)

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlk kullanım rehberi. Adım 1, toplam 5. İlaç okutma. İlacın kutusundaki karekodu telefonun arkasındaki kameraya tutun. İlacın adını miligramıyla birlikte ve son kullanma tarihini söylerim. Kod bulunamazsa nasıl tutacağınızı söylerim. Kamera kapalıysa önce Kamerayı aç tuşuna basın. Tuşlara bir kez dokununca adlarını söylerim, iki kez dokununca çalışırlar. Devam etmek için en alttaki İleri tuşuna basın. Rehberi kapatmak için sol üstteki Geri tuşuna basın."
Kullanıcı: "İleri" tuşuna iki kez dokundu
Uygulama: "İleri. Sonraki adıma geçer. Çalıştırmak için iki kez dokunun."
Uygulama: "Adım 2, toplam 5. Hatırlatma kur. Bir ilacı okuttuktan sonra Hatırlatma kur tuşuna basın. Saati seçin ve en alttaki Kaydet tuşuna basın. Her gün o saatte bildirim gelir. Devam etmek için en alttaki İleri tuşuna basın."
Kullanıcı: "İleri" tuşuna iki kez dokundu
Uygulama: "İleri. Sonraki adıma geçer. Çalıştırmak için iki kez dokunun."
Uygulama: "Adım 3, toplam 5. Aldım. İlaç saati gelince bildirim gelir. İlacınızı aldıysanız Aldım tuşuna basın. Biraz sonra hatırlatılmasını isterseniz Ertele tuşuna basın. Aldım demezseniz 10 dakika sonra bir kez daha hatırlatırım. Devam etmek için en alttaki İleri tuşuna basın."
Kullanıcı: "İleri" tuşuna iki kez dokundu
Uygulama: "İleri. Sonraki adıma geçer. Çalıştırmak için iki kez dokunun."
Uygulama: "Adım 4, toplam 5. Hatırlatmalarım. Sol üst köşedeki Menü tuşunda Hatırlatmalarım var. Orada bir hatırlatmanın üstüne basıp notunu değiştirebilir ya da onu silebilirsiniz. Devam etmek için en alttaki İleri tuşuna basın."
Kullanıcı: "İleri" tuşuna iki kez dokundu
Uygulama: "İleri. Sonraki adıma geçer. Çalıştırmak için iki kez dokunun."
Uygulama: "Adım 5, toplam 5. Yardım. Her ekranda sağ üst köşede Yardım tuşu var; o ekrandaki tuşları anlatır. Geri tuşu hep sol üst köşede, ana işlem hep en alttadır. Bu rehberi Ayarlar ekranından tekrar dinleyebilirsiniz. Bitirmek için en alttaki Bitir tuşuna basın."
Kullanıcı: "Bitir" tuşuna iki kez dokundu
Uygulama: "Bitir. Rehberi bitirir ve ana ekrana döner. Çalıştırmak için iki kez dokunun."
Uygulama: "Rehber bitti. İlaç Asistanı hazır."
Kullanıcı: uygulamayı kapatıp yeniden açtı
  (rehber yeniden açılmadı; "İlaç Asistanı hazır." dedi)
```

#### j4. Rehberi kapatma ve Ayarlar'dan açma

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlk kullanım rehberi. Adım 1, toplam 5. İlaç okutma. İlacın kutusundaki karekodu telefonun arkasındaki kameraya tutun. İlacın adını miligramıyla birlikte ve son kullanma tarihini söylerim. Kod bulunamazsa nasıl tutacağınızı söylerim. Kamera kapalıysa önce Kamerayı aç tuşuna basın. Devam etmek için en alttaki İleri tuşuna basın. Rehberi kapatmak için sol üstteki Geri tuşuna basın."
Kullanıcı: "Tekrar söyle" düğmesine bastı
Uygulama: "Adım 1, toplam 5. İlaç okutma. İlacın kutusundaki karekodu telefonun arkasındaki kameraya tutun. İlacın adını miligramıyla birlikte ve son kullanma tarihini söylerim. Kod bulunamazsa nasıl tutacağınızı söylerim. Kamera kapalıysa önce Kamerayı aç tuşuna basın. Devam etmek için en alttaki İleri tuşuna basın. Rehberi kapatmak için sol üstteki Geri tuşuna basın."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Rehber kapatıldı. Menüdeki Ayarlar ekranından tekrar açabilirsiniz."
Kullanıcı: uygulamayı kapatıp yeniden açtı
Kullanıcı: (yeniden açılış)
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Ayarlar" düğmesine bastı
Uygulama: "Ayarlar ekranı."
Kullanıcı: "İlk kullanım rehberi" düğmesine bastı
Uygulama: "İlk kullanım rehberi. Adım 1, toplam 5. İlaç okutma. İlacın kutusundaki karekodu telefonun arkasındaki kameraya tutun. İlacın adını miligramıyla birlikte ve son kullanma tarihini söylerim. Kod bulunamazsa nasıl tutacağınızı söylerim. Kamera kapalıysa önce Kamerayı aç tuşuna basın. Devam etmek için en alttaki İleri tuşuna basın. Rehberi kapatmak için sol üstteki Geri tuşuna basın."
Kullanıcı: "İleri" düğmesine bastı
Uygulama: "Adım 2, toplam 5. Hatırlatma kur. Bir ilacı okuttuktan sonra Hatırlatma kur tuşuna basın. Saati seçin ve en alttaki Kaydet tuşuna basın. Her gün o saatte bildirim gelir. Devam etmek için en alttaki İleri tuşuna basın."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Rehber kapatıldı. Ayarlar ekranı."
```

#### j5. Yardım tuşları

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Yardım" düğmesine bastı
Uygulama: "Ana ekran. En üstte kamera var; ilacın karekodunu kameraya tutunca adını miligramıyla birlikte ve son kullanma tarihini söylerim. Altında dört tuş var. Sol üstte Hatırlatma kur: son okutulan ilaç için saat seçer. Hatırlatma gelince bu tuş Ertele olur. Sağ üstte Aldım: ilacınızı aldığınızı kaydeder. Ortada Tekrar söyle: son söylediğimi tekrarlar. En altta Sesli komut ver: mikrofonu açar; komutları duymak için yardım deyin. Sol üst köşedeki Menü tuşunda Hatırlatmalarım, Bugün ilacımı aldım mı, Fener ve Ayarlar var."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Yardım" düğmesine bastı
Uygulama: "Menü. Hatırlatmalarım: kurulu hatırlatmaları açar. Bugün ilacımı aldım mı: bugünkü kayıtları okur. Fener: telefonun ışığını açar ya da kapatır ve kameraya döner. Ayarlar: konuşma hızı, yazı boyutu, renkler ve hatırlatma ayarları. Ana ekrana dönmek için sol üstteki Geri tuşuna basın. Geri tuşu hep sol üst köşede, Yardım tuşu hep sağ üst köşededir. Ekranın ana işlemi en alttadır."
Kullanıcı: "Hatırlatmalarım" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı. 1 hatırlatmanız var. Akşam 21:00'de Coraspin 100 miligram."
Kullanıcı: "Yardım" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı. Önce kaç hatırlatmanız olduğunu söylerim. En alttaki Hepsini oku tuşu hepsini tek tek okur. Bir hatırlatmanın notunu değiştirmek ya da onu silmek için listede üstüne basın. Sildikten sonra kısa bir süre Geri al tuşu çıkar. Geri tuşu hep sol üst köşede, Yardım tuşu hep sağ üst köşededir. Ekranın ana işlemi en alttadır."
Kullanıcı: listede 21:00 hatırlatmasına bastı
Uygulama: "Hatırlatma ekranı. Her gün akşam saat 21:00, Coraspin 100 miligram."
Kullanıcı: "Yardım" düğmesine bastı
Uygulama: "Hatırlatma ekranı. Saat, ilacın adı ve miligramı, varsa notunuz yazar. Sil tuşu sorduktan sonra siler; kısa bir süre geri alabilirsiniz. En alttaki tuş notu ekler ya da değiştirir. Geri tuşu hep sol üst köşede, Yardım tuşu hep sağ üst köşededir. Ekranın ana işlemi en alttadır."
Kullanıcı: "Not ekle" düğmesine bastı
Uygulama: "Not ekranı, Coraspin 100 miligram. Notu yazabilir ya da Notu sesle söyle tuşuna basabilirsiniz."
Kullanıcı: "Yardım" düğmesine bastı
Uygulama: "Not ekranı. Notunuzu kutuya klavyeyle yazabilir ya da Notu sesle söyle tuşuna basıp söyleyebilirsiniz. Notu sil notu kaldırır. En alttaki Kaydet notu saklar. Değiştirmeden çıkmak için sol üstteki Geri tuşuna basın. Not, hatırlatma okunurken ilacın adından sonra okunur. Geri tuşu hep sol üst köşede, Yardım tuşu hep sağ üst köşededir. Ekranın ana işlemi en alttadır."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Not değişmedi. Hatırlatma ekranı."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ana ekran."
Kullanıcı: Coraspin kutusunu tuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Hatırlatma kur" düğmesine bastı
Uygulama: "Hatırlatma kur ekranı. Coraspin 100 miligram. Saat: Sabah 09:00."
Kullanıcı: "Yardım" düğmesine bastı
Uygulama: "Hatırlatma kur ekranı. Ortada hatırlatma kurulacak ilaçlar ve saat yazılıdır. Saat tuşu saati değiştirir. Başka ilaç ekle tuşu kameraya döner; okuttuğunuz kutu listeye eklenir ve hepsine aynı saatte hatırlatma kurulur. Son ekleneni çıkar tuşu son eklenen ilacı listeden çıkarır. En alttaki Kaydet hatırlatmaları kurar. Kurmadan çıkmak için sol üstteki Geri tuşuna basın. Geri tuşu hep sol üst köşede, Yardım tuşu hep sağ üst köşededir. Ekranın ana işlemi en alttadır."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Hatırlatma kurulmadı."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Ayarlar" düğmesine bastı
Uygulama: "Ayarlar ekranı."
Kullanıcı: "Yardım" düğmesine bastı
Uygulama: "Ayarlar ekranı. Ses ve dokunma: konuşma hızı, dokunarak dinle, iki kez dokununca dinle ve bip sesi. Görünüm: yazı boyutu ve renkler. Hatırlatmalar: erteleme süresi, 10 dakika sonra tekrar hatırlatma ve titreşim. En altta ilk kullanım rehberi var. Geri tuşu hep sol üst köşede, Yardım tuşu hep sağ üst köşededir. Ekranın ana işlemi en alttadır."
Kullanıcı: "Ses ve dokunma" düğmesine bastı
Uygulama: "Ses ve dokunma ayarları."
Kullanıcı: "Yardım" düğmesine bastı
Uygulama: "Ses ve dokunma ayarları. Konuşma hızı tuşu her basışta sonraki hıza geçer: yavaş, normal, hızlı. Dokunarak dinle, iki kez dokununca dinle ve bip sesiyle yönlendirme tuşları açıp kapatır. Geri tuşu hep sol üst köşede, Yardım tuşu hep sağ üst köşededir. Ekranın ana işlemi en alttadır."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ayarlar ekranı."
Kullanıcı: "Görünüm" düğmesine bastı
Uygulama: "Görünüm ayarları."
Kullanıcı: "Yardım" düğmesine bastı
Uygulama: "Görünüm ayarları. Yazı boyutu ve renk teması tuşları her basışta sonraki seçeneğe geçer. Geri tuşu hep sol üst köşede, Yardım tuşu hep sağ üst köşededir. Ekranın ana işlemi en alttadır."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ayarlar ekranı."
Kullanıcı: "Hatırlatmalar" düğmesine bastı
Uygulama: "Hatırlatmalar ayarları."
Kullanıcı: "Yardım" düğmesine bastı
Uygulama: "Hatırlatma ayarları. Erteleme süresi tuşu her basışta sonraki süreye geçer: 5, 10 ya da 15 dakika. 10 dakika sonra tekrar hatırlat açıksa, Aldım denmezse bir kez daha hatırlatırım. Titreşimi de buradan açıp kapatabilirsiniz. Geri tuşu hep sol üst köşede, Yardım tuşu hep sağ üst köşededir. Ekranın ana işlemi en alttadır."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ayarlar ekranı."
```

#### j6. Hatırlatmaya not (klavyeyle)

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Coraspin kutusunu tuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Hatırlatma kur" düğmesine bastı
Uygulama: "Hatırlatma kur ekranı. Coraspin 100 miligram. Saat: Sabah 09:00."
Kullanıcı: "Kaydet" düğmesine bastı
Uygulama: "Hatırlatma kuruldu. Her gün 09:00'da."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Hatırlatmalarım" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı. 1 hatırlatmanız var. Sabah 09:00'da Coraspin 100 miligram."
Kullanıcı: listede "09:00" hatırlatmasına bastı
Uygulama: "Hatırlatma ekranı. Her gün sabah saat 09:00, Coraspin 100 miligram."
Kullanıcı: "Not ekle" düğmesine bastı
Uygulama: "Not ekranı, Coraspin 100 miligram. Notu yazabilir ya da Notu sesle söyle tuşuna basabilirsiniz."
Kullanıcı: klavyeyle "mavi kutudaki" yazdı
Kullanıcı: "Kaydet" düğmesine bastı
Uygulama: "Not kaydedildi. Notunuz: mavi kutudaki."
  (bildirim kuruldu: "Saat 09:00. Coraspin 100 miligram alma zamanı. Notunuz: mavi kutudaki.")
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı."
Kullanıcı: "Hepsini oku" düğmesine bastı
Uygulama: "1 hatırlatmanız var. Sabah 09:00'da Coraspin 100 miligram. Notunuz: mavi kutudaki."
  (saat 09:00 oldu, bildirime dokunuldu)
Uygulama: "Saat 09:00. Coraspin 100 miligram alma zamanı. Notunuz: mavi kutudaki. Aldım ya da Ertele düğmesine basın."
```

#### j7. Sesle not, değiştirme ve silme

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Hatırlatmalarım" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı. 1 hatırlatmanız var. Akşam 21:00'de Coraspin 100 miligram."
Kullanıcı: listede "21:00" hatırlatmasına bastı
Uygulama: "Hatırlatma ekranı. Her gün akşam saat 21:00, Coraspin 100 miligram."
Kullanıcı: "Not ekle" düğmesine bastı
Uygulama: "Not ekranı, Coraspin 100 miligram. Notu yazabilir ya da Notu sesle söyle tuşuna basabilirsiniz."
Kullanıcı: "Notu sesle söyle" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "tok karnına beyaz kutudaki" dedi
Uygulama: "Notunuz: tok karnına beyaz kutudaki. Saklamak için Kaydet tuşuna basın."
Kullanıcı: "Kaydet" düğmesine bastı
Uygulama: "Not kaydedildi. Notunuz: tok karnına beyaz kutudaki."
Kullanıcı: "Notu değiştir" düğmesine bastı
Uygulama: "Not ekranı, Coraspin 100 miligram. Şu anki notunuz: tok karnına beyaz kutudaki. Notu yazabilir ya da Notu sesle söyle tuşuna basabilirsiniz."
Kullanıcı: "Notu sil" düğmesine bastı
Uygulama: "Not silinsin mi? Notunuz: tok karnına beyaz kutudaki."
Kullanıcı: "Evet" düğmesine bastı
Uygulama: "Not silindi. Geri almak için 30 saniye içinde Geri al tuşuna basın."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ana ekran."
Kullanıcı: "Geri al" düğmesine bastı
Uygulama: "Geri alındı. Notunuz: tok karnına beyaz kutudaki."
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
| "Kutuyu biraz uzaklaştırın" / "Kutuyu çevirin" ipuçları (15 ve 45 saniye) | Yukarıdakiyle aynı neden: gerçek saate bağlı. | Kamerayı 15 saniye boş bir yere tutun; ipuçlarını sırayla söylemeli, soru sormamalı, mikrofonu açmamalı. |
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

---

## 10. Demo hazırlığı (dördüncü tur)

Her sorun için **önce** sorunu yeniden üreten bir test yazıldı ve eski kodda
(`17831e0`) çalıştırıldı. Yeni senaryoların 14'ü eski kodda başarısız oldu
(m1, m5, m7, m8, m10'un 7 hatası, m11, f3, f4); dört yeni birim testi ise
eski kodda derlenmedi bile (eksik özellik). Düzeltmelerden sonra hepsi geçti.
m2, m3, m4, m6 ve m9 eski kodda da geçiyordu; bundan sonra bozulmasın diye
korundular.

### 10.1 Sorun 1: aynı anda olan işler ve hata ekranı

**Neden oluyordu?** Canlı gösterimde uygulama ilacın adını okurken
"Sesli komut ver"e basıldı. Uygulama konuşmayı kesip hemen mikrofonu açmaya
çalıştı. Android'in konuşma tanıyıcısı, ses motoru sesi daha bırakmadan
açılınca "tanıyıcı meşgul" hatası verir. Bu hata
(`ListenFailedException`) kodda yakalanmıyordu: sesli komut akışı yarıda
kesildi, ekrandaki "dinliyor" bilgisi açık kaldı ve kullanıcıya hiçbir şey
söylenmedi. Bunun yanında:

- İşler birbirinden habersizdi: her tuş kendi akışını başlatıyordu, iki akış
  aynı anda konuşup dinleyebiliyordu (ör. art arda basılan "Aldım" üç kez
  kaydediliyordu, m5).
- Konuşma tanıma hataları (internet yok, izin yok, zaman aşımı...) hep aynı
  uzun cümleyle karşılanıyordu ya da hiç söylenmiyordu (m10).
- Uygulama genelinde yakalanmamış bir hata (ör. telefonun bildirim izni
  sorusunda hata vermesi, m11) akışı sessizce durduruyordu.
- Soru beklerken uygulama arka plana atılınca yarım kalan akış sürüyordu;
  uygulama geri açılınca kendiliğinden konuştu (m7).
- Ayarlar ekranı açıkken bildirime dokunulunca bildirim hiç okunmuyordu (m8).

**Nasıl düzeldi?**

- Yeni `lib/is_yoneticisi.dart`: uygulamanın durumu (hazırlanıyor, tarıyor,
  konuşuyor, dinliyor, soru bekliyor, ekran açık) ve süren iş **tek yerden**
  yönetilir. Aynı anda tek iş çalışır:
  - Tuşa basılınca ya da bildirime dokununca süren konuşma, dinleme ya da
    Evet/Hayır sorusu **hemen kesilir** (ses susar, mikrofon kapanır, pencere
    kapanır); yeni iş eskisi toparlanınca başlar. İptal edilen iş bir daha
    konuşmaz, soru sormaz, titremez.
  - Bir ekran (saat seçme, Ayarlar, not, rehber) ya da telefonun izin
    penceresi açıkken iş kesilmez; gelen istek **sıraya girer** ve ekran
    kapanınca çalışır. Bildirimler sıradan silinmez.
  - Kamera okuması, ipucu gibi arka plan işleri meşgulken yok sayılır.
  - Aynı tuşa 0,8 saniye içinde yeniden basılırsa ikinci basış yok sayılır.
  - Uygulama arka plana atılınca süren konuşma/dinleme/soru iptal edilir;
    geri açılınca uygulama kendiliğinden konuşmaz.
  - Bir işte beklenmedik hata olursa yakalanır, "Bir sorun oldu, tekrar
    deneyin." denir ve sıradaki işler çalışır.
- `lib/ses.dart`: dinleme hiçbir zaman hata fırlatmaz. Mikrofon açılamazsa
  ya da tanıyıcı meşgulse bir kez daha denenir; yine olmazsa nedeni kısa bir
  cümleyle söylenir. Konuşma kesilip hemen dinlenecekse ses motoruna 0,25
  saniye verilir (meşgul hatasını önler). Tanıyıcının hata dinleyicisi her
  açılışta yeniden bağlanır.
- Konuşma tanıma hatalarının cümleleri:

| Hata | Söylenen |
| --- | --- |
| Duyulamadı, anlaşılamadı, zaman aşımı | Sizi duyamadım, tekrar dener misiniz? |
| Meşgul / mikrofon açılamadı (iki denemede de) | Mikrofon meşgul. Biraz sonra tekrar deneyin. |
| İnternet yok | İnternet bağlantısı yok. Sesli komut için internet gerekiyor. |
| İzin yok | Mikrofon izni yok. Telefonun ayarlarından mikrofonu açın. |
| Tanıma hizmeti çalışmıyor | Konuşma tanıma şu an çalışmıyor. Biraz sonra tekrar deneyin. |
| Türkçe tanıma yok | Telefonda Türkçe konuşma tanıma yok. Google uygulamasının ses ayarlarından Türkçe dilini ekleyin. |

- Yeni `lib/hata_yakalayici.dart`: `main()` uygulamayı `runZonedGuarded`
  içinde başlatır; `FlutterError.onError` ve `PlatformDispatcher.onError`
  bağlanır. Yakalanan her beklenmedik hata kırmızı ekran yerine "Bir sorun
  oldu, tekrar deneyin." diye söylenir (3 saniye içinde gelen hatalar için
  bir kez); bir ekran parçası çizilemezse kırmızı hata ekranı yerine aynı
  cümleyi yazan sakin bir kutu görünür.

### 10.2 Sorun 2: "Aldım" sonrası yanlış ilaç uyarısı

**Neden oluyordu?** "Doğru ilaç mı?" kontrolü, bildirime dokunulan
hatırlatmayı 2 saat boyunca ve saati yakın olan hatırlatmaları her zaman
"bekleyen" sayıyordu. "Aldım" denince hatırlatma kaydediliyordu (son alım
zamanı), ama kontrol bu bilgiye bakmıyordu. Bu yüzden "Aldım" dedikten sonra
başka bir kutu okutulunca "Dikkat, bu hatırlatılan ilaç değil" deniyordu
(f3 eski kodda tam bu cümleyle başarısız oldu).

**Nasıl düzeldi?** (`lib/ajanda.dart`)

- Hatırlatmalar silinmez; ama bugünkü tekrarı için "Aldım" denmiş
  hatırlatma artık **bekleyen** sayılmaz (`bugunAlindiMi`; saatinden en
  fazla 1 saat önce denen "Aldım" de sayılır, bildirimlerdeki kuralla aynı).
  Ertesi gün yine beklenir.
- Uyarı yalnızca henüz "Aldım" denmemiş bir hatırlatma varken çıkar. Birden
  fazla bekleyen hatırlatma varsa (bildirimdeki ve saati yakın olanlar)
  okutulan kutu herhangi biriyse "Evet, doğru ilaç." denir; değilse
  uyarıda bekleyen ilaçların hepsinin adı söylenir.
- Bekleyen hatırlatma yoksa yalnızca ilacın adı ve son kullanma tarihi
  söylenir.
- "Aldım" düğmesi, saati yakın birden fazla hatırlatma varsa henüz
  alınmamış olanı kaydeder.
- Hatırlatmalarım listesinde bugün alınan hatırlatmanın altında
  **"Bugün alındı, saat 09:05"** yazar; TalkBack bunu okur ve "Hatırlatmalarım"
  da sesli okurken söyler.

### 10.3 Sorun 3: konuşma hızı ve akıcılık

**Konuşma hızı.** Değerler artık yalnızca `lib/ayarlar.dart` içindeki
`KonusmaHizi`'nda. Hız, ses motorunun kendi normal hızına göre çarpan
olarak yazıldı (Android eklentisi verilen değeri 2 ile çarpar):

| Ayar | Önce (ses motoruna giden) | Sonra |
| --- | --- | --- |
| Yavaş | 0,35 → motorun 0,7 katı | 0,45 → motorun **0,9** katı |
| Normal (varsayılan) | 0,5 → motorun 1,0 katı, kullanıcıya "yavaş" geliyordu | 0,55 → motorun **1,1** katı (doğal konuşma) |
| Hızlı | 0,65 → motorun 1,3 katı | 0,7 → motorun **1,4** katı |

**Kısaltılan cümleler (önce → sonra).** İlaç adı, saat, son kullanma tarihi
ve uyarılar korundu; tekrarlar ve uzun açıklamalar çıkarıldı.

| # | Önce | Sonra |
| --- | --- | --- |
| 1 | Rehber kapatıldı. İlaç Asistanı hazır. Rehberi Ayarlar ekranından tekrar açabilirsiniz. | Rehber kapatıldı. Ayarlar ekranından tekrar açabilirsiniz. |
| 2 | Sesli komut için mikrofon izni gerekiyor. Açılan pencerede uygulamayı kullanırken izin ver düğmesine dokunun. | Mikrofon izni gerekiyor. Açılan pencerede Uygulamayı kullanırken düğmesine dokunun. |
| 3 | Kamera izni daha önce reddedilmiş. Şimdi telefon ayarlarını açıyorum. İzinler bölümünden kamerayı açın, sonra geri tuşuna basın. | Kamera izni kapalı. Telefon ayarlarını açıyorum: İzinler bölümünden kamerayı açıp geri dönün. |
| 4 | Açılan pencerede uygulamayı kullanırken izin ver düğmesine dokunun. | Açılan pencerede Uygulamayı kullanırken düğmesine dokunun. |
| 5 | Hatırlatmaları gösterebilmem için bildirim izni gerekiyor. Şimdi açılacak pencerede izin ver düğmesine dokunun. | Bildirim izni gerekiyor. Açılan pencerede İzin ver düğmesine dokunun. |
| 6 | Hatırlatmanın tam saatinde gelmesi için alarmlar ve hatırlatıcılar izni gerekiyor. Şimdi bir ayar ekranı açılacak. Oradaki izin ver anahtarını açın, sonra geri tuşuna basın. | Tam saatinde hatırlatmak için alarm izni gerekiyor. Açılan ekranda anahtarı açıp geri dönün. |
| 7 | Bip sesi açıldı. Kod görünüp okunamadığında bip sesleriyle yönlendireceğim. / Bip sesi kapatıldı. Açmak için bip sesini aç deyin. | Bip sesi açıldı. / Bip sesi kapatıldı. |
| 8 | Her gün saat kaçta hatırlatayım? Örneğin her gün sabah dokuzda diyebilirsiniz. | Saat kaçta hatırlatayım? Örneğin sabah dokuzda. |
| 9 | Saati anlayamadım, hatırlatma kurmadım. İsterseniz ilacı kameraya tekrar tutabilirsiniz. | Saati anlayamadım, hatırlatma kurmadım. |
| 10 | Coraspin 100 miligram için her gün sabah 09:00'da hatırlatma kurulacak. Onaylıyor musunuz? | Coraspin 100 miligram için her gün sabah 09:00'da hatırlatma kurulsun mu? |
| 11 | Hatırlatma kuruldu. Her gün 09:00'da size haber vereceğim. | Hatırlatma kuruldu. Her gün 09:00'da. |
| 12 | Silinecek hatırlatmayı bulamadım, hiçbir şey silmedim. | Silinecek hatırlatmayı bulamadım. |
| 13 | Kaydedildi. İlacınızı aldığınızı not ettim. | Kaydedildi. |
| 14 | Kaydedildi. Coraspin 100 miligram için bugünkü tekrar hatırlatmalarını iptal ettim. | Kaydedildi. Coraspin 100 miligram bugün tekrar hatırlatılmayacak. |
| 15 | Tamam, 10 dakika sonra tekrar hatırlatacağım. | 10 dakika sonra tekrar hatırlatacağım. |
| 16 | Aldıysanız Aldım, ertelemek için Ertele düğmesine basın. | Aldım ya da Ertele düğmesine basın. |
| 17 | Anlayamadım. Neler yapabileceğimi duymak için yardım deyin. | Anlayamadım. Komutları duymak için yardım deyin. |
| 18 | Ekrana iki kez dokununca dinleme kapatıldı. Sesli komut için Sesli komut ver düğmesine basın. | Ekrana iki kez dokununca dinleme kapatıldı. |
| 19 | Kamera açıldı. İlacın karekodunu kameraya tutun. | Kamera açıldı. Karekodu kameraya tutun. |
| 20 | Karekod bulunamadı, kutunun yazısından okuyorum: muhtemelen Ornekspirin 100 miligram. Bu tahmin kesin değil, mümkünse karekodu okutun. | Kutunun yazısından: muhtemelen Ornekspirin 100 miligram. Kesin değil, mümkünse karekodu okutun. |
| 21 | Bir şey duyamadım. Tekrar denemek için Notu sesle söyle tuşuna basın. | Sizi duyamadım, tekrar dener misiniz? |
| 22 | Bir şey duyamadım. Tekrar denemek için Sesli komut ver düğmesine basın. | Sizi duyamadım, tekrar dener misiniz? |

Kısaltılmayanlar: ilacın adı ve son kullanma tarihi cümleleri zaten kısaydı;
"Dikkat, bu hatırlatılan ilaç değil. Şu an hatırlatılan: …" ve son kullanma
uyarıları önemli bilgi olduğu için aynen kaldı; izin verilmeyince
söylenen "Telefonun Ayarlar, Uygulamalar, İlaç Asistanı, İzinler
bölümünden…" cümleleri kullanıcıya yolu tarif ettiği için korundu.

**Beklemeler.** Ses motoru yolunda cümleler arasında yapay bir bekleme yok;
bir cümle bitince sıradaki hemen başlar. Asıl gecikme, yavaş hız ve uzun
cümlelerden geliyordu (yukarıda düzeltildi). Kalan beklemeler bilerek
tutuldu: iki mikrofon oturumu arası 0,4 sn (yoksa tanıyıcı "meşgul" der),
TalkBack açıkken dinlemeden önce 0,8 sn ve TalkBack'in cümleyi okuma süresi
tahmini (yoksa mikrofon TalkBack'in sesini duyar), meşgul hatasından sonra
yeniden deneme 0,6 sn. Yeni eklenen tek bekleme: konuşma kesilip hemen
mikrofon açılırken 0,25 sn (canlı gösterimdeki "meşgul" hatasını önlemek
için).

### 10.4 Zorlama senaryoları

Bu senaryolarda sahte telefon **gerçekçi modda** çalışır: her konuşma 2
saniye sürer (susturulunca hemen biter), mikrofon Android'deki gibi
"dinliyor/bitti" bildirir ve kapatılana kadar açık kalır; gerektiğinde
mikrofon "meşgul" hatası verir, konuşma tanıma hata kodu gönderir, izin
pencerelerinde "İzin verme"ye basılır ya da telefon beklenmedik bir hata
verir. Her senaryonun sonunda şunlar denetlenir: iki ses üst üste binmedi,
mikrofon açıkken yeniden açılmadı, mikrofon kapalı ve uygulama yeni bir kutuyu
okuyor (takılmadı).

| Senaryo | Ne denendi | Beklenen | Eski kod | Şimdi |
| --- | --- | --- | --- | --- |
| m1 | İlaç okunurken "Sesli komut ver" (tanıyıcı bir kez meşgul); sonra iki kez meşgul | Okuma hemen kesilir, yeniden denenir, hatırlatma kurulur; iki kez meşgulse kısa cümle, uygulama çalışmaya devam eder | **Hata** (`ListenFailedException`) | Geçti |
| m2 | İlaç okunurken araya "hatırlatma kur" | Saat sorulur, hatırlatma kurulur | Geçti | Geçti |
| m3 | Konuşurken başka tuşa basma | Konuşma hemen kesilir, tuşun işi yapılır | Geçti | Geçti |
| m4 | Dinlerken yeni kod okutma | Kod yok sayılır, komut cevaplanır | Geçti | Geçti |
| m5 | "Tekrar söyle"ye 5, "Aldım"a 3 kez hızlıca basma | "Aldım" bir kez kaydedilir | **3 kayıt** | Geçti |
| m6 | Aynı anda iki farklı kutu | Yalnızca biri okunur, okuma yarıda kesilmez | Geçti | Geçti |
| m7 | Saat sorusu beklenirken arka plana atıp 20 sn sonra geri açma | Mikrofon kapanır; geri gelince kendiliğinden konuşmaz | **Geri açılınca yarım kalan akış kendiliğinden konuştu** | Geçti |
| m8 | Okurken bildirim; Ayarlar açıkken bildirim | Okuma kesilip bildirim okunur; Ayarlar kapanınca bildirim okunur | **Ayarlar'dan sonra okunmadı** | Geçti |
| m9 | Mikrofon ve kamera izni vermeden tuşlara basma | İzin sorulur, verilmezse kısa açıklama; hata yok | Geçti | Geçti |
| m10 | 7 konuşma tanıma hatası (no_match, speech_timeout, network, network_timeout, insufficient_permissions, server, busy) | Her biri kısa cümle; uygulama durmaz | **7'si de başarısız** | Geçti |
| m11 | Bildirim izni sorulurken telefon beklenmedik hata verir | "Bir sorun oldu, tekrar deneyin."; kırmızı ekran yok; sonra hatırlatma kurulabilir | **Hata** | Geçti |
| m12 | İlk açılış rehberi açıkken kameraya kutu tutmak | Rehber açıkken kutu okunmaz | (bu turda eklenen iş yöneticisinin ilk hâlinde bulundu: rehber açılış işinden bağımsız açılıyordu ve uygulama boşta sanılıyordu; düzeltildi) | Geçti |
| f3 | "Aldım" sonrası başka kutu | Uyarı yok; listede "Bugün alındı, saat …" | **"Dikkat, bu hatırlatılan ilaç değil"** | Geçti |
| f4 | Aynı saatte iki hatırlatma | İkisi de "Evet, doğru ilaç"; biri alınınca diğeri beklenir | **Uyarı verdi** | Geçti |

Birim testleri (`test/is_yoneticisi_test.dart`, 12 test): iki işin aynı anda
çalışmaması, tuşun konuşmayı kesmesi, arka plan işinin yok sayılması,
ekran açıkken sıraya girme, art arda basma, sıradaki eski isteğin yerini
yenisine bırakması (bildirim hariç), iç içe işlerin kilitlenmemesi, hata
veren işten sonra devam, arka plana geçince dinlemenin iptali, hata
cümlesinin bir kez söylenmesi, kırmızı ekran yerine sakin kutu,
`FlutterError.onError` bağlantısı.

#### Zorlama senaryolarının dökümleri

#### m1. Okurken araya sesli komut (meşgul hatası)

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Coraspin kutusunu kameraya tuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (konuşma kesildi)
  (mikrofon açılamadı: tanıyıcı meşgul)
  (mikrofon açıldı)
Kullanıcı: "her gün saat dokuzda hatırlat" dedi
Uygulama: "Coraspin 100 miligram için her gün sabah 09:00'da hatırlatma kurulsun mu?"
  (mikrofon açıldı)
Kullanıcı: "evet" dedi
Uygulama: "Hatırlatma kuruldu. Her gün 09:00'da."
Kullanıcı: Majezik kutusunu kameraya tuttu
Uygulama: "Majezik 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açılamadı: tanıyıcı meşgul)
  (mikrofon açılamadı: tanıyıcı meşgul)
Uygulama: "Mikrofon meşgul. Biraz sonra tekrar deneyin."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "ajandamı oku" dedi
Uygulama: "1 hatırlatmanız var. Sabah 09:00'da Coraspin 100 miligram."
Kullanıcı: uygulamanın hâlâ çalıştığını görmek için Coraspin kutusunu tuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
```

#### m2. Okurken araya "hatırlatma kur"

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Coraspin kutusunu kameraya tuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (konuşma kesildi)
  (mikrofon açıldı)
Kullanıcı: "hatırlatma kur" dedi
Uygulama: "Saat kaçta hatırlatayım? Örneğin sabah dokuzda."
  (mikrofon açıldı)
Kullanıcı: "sabah dokuzda" dedi
Uygulama: "Coraspin 100 miligram için her gün sabah 09:00'da hatırlatma kurulsun mu?"
  (mikrofon açıldı)
Kullanıcı: "evet" dedi
Uygulama: "Hatırlatma kuruldu. Her gün 09:00'da."
Kullanıcı: uygulamanın hâlâ çalıştığını görmek için Majezik kutusunu tuttu
Uygulama: "Majezik 100 miligram. Son kullanma tarihi Mart 2027."
```

#### m3. Konuşurken tuşa basma

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Coraspin kutusunu kameraya tuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Tekrar söyle" düğmesine bastı
  (konuşma kesildi)
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: uygulamanın hâlâ çalıştığını görmek için Majezik kutusunu tuttu
Uygulama: "Majezik 100 miligram. Son kullanma tarihi Mart 2027."
```

#### m4. Dinlerken yeni kod okutma

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: dinlenirken Coraspin kutusunu kameraya tuttu
Kullanıcı: "ajandamı oku" dedi
Uygulama: "Kurulu hatırlatmanız yok."
Kullanıcı: uygulamanın hâlâ çalıştığını görmek için Majezik kutusunu tuttu
Uygulama: "Majezik 100 miligram. Son kullanma tarihi Mart 2027."
```

#### m5. Art arda hızlı dokunma

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Tekrar söyle" düğmesine bastı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Tekrar söyle" düğmesine bastı
Kullanıcı: "Tekrar söyle" düğmesine bastı
Kullanıcı: "Tekrar söyle" düğmesine bastı
Kullanıcı: "Tekrar söyle" düğmesine bastı
Kullanıcı: "Aldım" düğmesine bastı
  (konuşma kesildi)
Uygulama: "Kaydedildi. Coraspin 100 miligram bugün tekrar hatırlatılmayacak."
Kullanıcı: "Aldım" düğmesine bastı
Kullanıcı: "Aldım" düğmesine bastı
Kullanıcı: uygulamanın hâlâ çalıştığını görmek için Majezik kutusunu tuttu
Uygulama: "Majezik 100 miligram. Son kullanma tarihi Mart 2027."
```

#### m6. Aynı anda iki kutu

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Coraspin ve Majezik kutularını birlikte tuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: uygulamanın hâlâ çalıştığını görmek için Majezik kutusunu tuttu
Uygulama: "Majezik 100 miligram. Son kullanma tarihi Mart 2027."
```

#### m7. Soru beklerken arka plana atma

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Coraspin kutusunu tuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "hatırlatma kur" dedi
Uygulama: "Saat kaçta hatırlatayım? Örneğin sabah dokuzda."
  (mikrofon açıldı)
Kullanıcı: uygulamayı arka plana attı
  (mikrofon kapandı)
Kullanıcı: uygulamayı yeniden açtı
Kullanıcı: uygulamanın hâlâ çalıştığını görmek için Majezik kutusunu tuttu
Uygulama: "Majezik 100 miligram. Son kullanma tarihi Mart 2027."
```

#### m8. Uygulama açıkken bildirim

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Majezik kutusunu kameraya tuttu
Uygulama: "Majezik 100 miligram. Son kullanma tarihi Mart 2027. Dikkat, bu hatırlatılan ilaç değil. Şu an hatırlatılan: Coraspin 100 miligram."
  (ilaç okunurken bildirim geldi, bildirime dokunuldu)
  (konuşma kesildi)
Uygulama: "Saat 00:57. Coraspin 100 miligram alma zamanı. Aldım ya da Ertele düğmesine basın."
Kullanıcı: "Aldım" düğmesine bastı
Uygulama: "Kaydedildi. Coraspin 100 miligram bugün tekrar hatırlatılmayacak."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Ayarlar" düğmesine bastı
Uygulama: "Ayarlar ekranı."
  (Ayarlar açıkken bildirime dokunuldu)
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ana ekran."
Uygulama: "Saat 00:57. Coraspin 100 miligram alma zamanı. Aldım ya da Ertele düğmesine basın."
Kullanıcı: uygulamanın hâlâ çalıştığını görmek için Coraspin kutusunu tuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
```

#### m9. İzin olmadan tuşlar

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Sesli komut ver" düğmesine bastı
Uygulama: "Mikrofon izni gerekiyor. Açılan pencerede Uygulamayı kullanırken düğmesine dokunun."
  (Android izin penceresi açıldı, kullanıcı izin vermedi)
Uygulama: "Mikrofon izni verilmedi. Sesli komutları kullanmak için telefonun Ayarlar, Uygulamalar, İlaç Asistanı, İzinler bölümünden mikrofonu açabilirsiniz."
Kullanıcı: "Kamerayı aç" düğmesine bastı
Uygulama: "Açılan pencerede Uygulamayı kullanırken düğmesine dokunun."
  (Android izin penceresi açıldı, kullanıcı izin vermedi)
Uygulama: "Kamera izni verilmedi. Telefonun Ayarlar, Uygulamalar, İlaç Asistanı, İzinler bölümünden kamerayı açabilirsiniz."
Kullanıcı: "Hatırlatma kur" düğmesine bastı
Uygulama: "Önce ilacın karekodunu okutun."
Kullanıcı: "Aldım" düğmesine bastı
Uygulama: "Kaydedildi."
Kullanıcı: "Tekrar söyle" düğmesine bastı
Uygulama: "Kaydedildi."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Bugün ilacımı aldım mı?" düğmesine bastı
  (konuşma kesildi)
Uygulama: "Bugünkü kayıtlarınız. Bugün 1 aldım kaydı var: saat 00:57'de."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ana ekran."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Hatırlatmalarım" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı. Kurulu hatırlatmanız yok."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ana ekran."
```

#### m11. Beklenmedik hata

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Coraspin kutusunu tuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Hatırlatma kur" düğmesine bastı
Uygulama: "Hatırlatma kur ekranı. Coraspin 100 miligram. Saat: Sabah 09:00."
  (telefon bildirim izni sorulurken beklenmedik hata veriyor)
Kullanıcı: "Kaydet" düğmesine bastı
Uygulama: "Bir sorun oldu, tekrar deneyin."
Kullanıcı: "Hatırlatma kur" düğmesine bastı
Uygulama: "Hatırlatma kur ekranı. Coraspin 100 miligram. Saat: Sabah 09:00."
Kullanıcı: "Kaydet" düğmesine bastı
Uygulama: "Hatırlatma kuruldu. Her gün 09:00'da."
Kullanıcı: uygulamanın hâlâ çalıştığını görmek için Majezik kutusunu tuttu
Uygulama: "Majezik 100 miligram. Son kullanma tarihi Mart 2027."
```

#### m12. Rehber açıkken kutu

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlk kullanım rehberi. Adım 1, toplam 5. İlaç okutma. İlacın kutusundaki karekodu telefonun arkasındaki kameraya tutun. İlacın adını miligramıyla birlikte ve son kullanma tarihini söylerim. Kod bulunamazsa nasıl tutacağınızı söylerim. Kamera kapalıysa önce Kamerayı aç tuşuna basın. Tuşlara bir kez dokununca adlarını söylerim, iki kez dokununca çalışırlar. Devam etmek için en alttaki İleri tuşuna basın. Rehberi kapatmak için sol üstteki Geri tuşuna basın."
Kullanıcı: rehber açıkken Coraspin kutusunu tuttu
```

#### f3. Aldım sonrası başka ilaç okutma

```text
  (Coraspin hatırlatmasının saati geldi, bildirime dokunuldu)
Kullanıcı: uygulamayı açtı
Uygulama: "Saat 00:56. Coraspin 100 miligram alma zamanı. Aldım ya da Ertele düğmesine basın."
Kullanıcı: "Aldım" düğmesine bastı
Uygulama: "Kaydedildi. Coraspin 100 miligram bugün tekrar hatırlatılmayacak."
Kullanıcı: Aldım dedikten sonra Majezik kutusunu kameraya tuttu
Uygulama: "Majezik 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Hatırlatmalarım" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı. 1 hatırlatmanız var. Gece 00:56'da Coraspin 100 miligram. Bugün alındı, saat 00:56."
  (listede "Bugün alındı, saat 00:56" yazıyor)
```

#### f4. İki bekleyen hatırlatma

```text
  (aynı saatte Coraspin ve Majezik hatırlatması var; Coraspin bildirimine dokunuldu)
Kullanıcı: uygulamayı açtı
Uygulama: "Saat 00:56. Coraspin 100 miligram alma zamanı. Aldım ya da Ertele düğmesine basın."
Kullanıcı: önce Majezik kutusunu tuttu
Uygulama: "Majezik 100 miligram. Son kullanma tarihi Mart 2027. Evet, doğru ilaç."
Kullanıcı: "Aldım" düğmesine bastı
Uygulama: "Kaydedildi. Coraspin 100 miligram bugün tekrar hatırlatılmayacak."
Kullanıcı: Coraspin için Aldım dedi, sonra yine Majezik kutusunu tuttu
Uygulama: "Majezik 100 miligram. Son kullanma tarihi Ocak 2028. Evet, doğru ilaç."
```

### 10.5 Önceki testlerde yapılan değişiklikler

Önceki 298 testin beklentileri yalnızca **istediğiniz değişiklikler**
yüzünden güncellendi:

| Dosya | Değişiklik | Neden |
| --- | --- | --- |
| `test/yeni_ozellikler_test.dart` | `KonusmaHizi.normal.oran == 0.5` yerine "Normal, ses motorunun hızından yavaş değil" | Konuşma hızı değişti (sorun 3) |
| `test/senaryolar/h_ayarlar_ekrani_test.dart` (h3) | 0,5 / 0,35 yerine `KonusmaHizi.normal.oran` / `KonusmaHizi.yavas.oran` | Aynı neden; değerler artık tek yerde |
| `test/ekran_test.dart` | "Bir şey duyamadım…" yerine "Sizi duyamadım, tekrar dener misiniz?" | Sorun 1'de istenen cümle |
| c1–c4, d3, d4, e6, h1, h4, j4, j6, k3, OCR birim testi | Kısaltılan cümlelerin yeni hâli (bölüm 10.3 tablosu) | Sorun 3 |
| `test/senaryolar/g_bugun_aldim_mi_test.dart` (g2) | Hatırlatma saati sabit 23:55 yerine "şu andan 12 saat sonra" | Test, gece 23:00–01:55 arasında çalıştırılınca eski kodda da başarısız oluyordu (hatırlatma "şu an" sayılıyordu). Uygulamanın değil testin hatası; beklenen cümle değişmedi. |
| `test/senaryolar/sahte_telefon.dart` | Gerçekçi mod, mikrofon/konuşma tanıma hataları, izin reddi, arka plana atma yardımcıları | Zorlama senaryoları için; eski testler eski hâliyle çalışır |

### 10.6 Demodan önce telefonda denenecekler

1. Uygulamayı açın, Ayarlar > Konuşma hızı > **Normal**'i seçin. Hızın doğal
   geldiğini, Yavaş ve Hızlı'nın gerçekten farklı olduğunu dinleyin.
2. **Canlı gösterimdeki sorun:** Bir kutuyu okutun; uygulama ilacın adını
   söylerken hemen "Sesli komut ver"e basın ve "her gün saat dokuzda
   hatırlat" deyin. Konuşma hemen kesilmeli, "… kurulsun mu?" diye sormalı,
   "evet" deyince kurmalı. Bunu 3–4 kez, farklı anlarda basarak deneyin.
3. Uygulama konuşurken "Hatırlatmalarım", "Aldım", "Yardım" tuşlarına basın:
   konuşma hemen kesilmeli, tuşun işi yapılmalı.
4. "Sesli komut ver"e basıp hiçbir şey söylemeyin: "Sizi duyamadım, tekrar
   dener misiniz?" demeli. Uçak modunu açıp deneyin: internet cümlesini
   söylemeli (çevrimdışı Türkçe paketi yüklüyse yine çalışabilir).
5. "Sesli komut ver" > "hatırlatma kur" deyin, saat sorulurken ana ekran
   tuşuyla çıkın, sonra geri açın: uygulama kendiliğinden konuşmamalı,
   mikrofon simgesi (telefonun üst çubuğunda) kapanmış olmalı.
6. 2 dakika sonrası için hatırlatma kurun. Bildirim gelince dokunun, "Aldım"a
   basın. Sonra **başka** bir kutu okutun: yalnızca adını ve tarihini
   söylemeli, "Dikkat" dememeli. "Hatırlatmalarım" listesinde "Bugün alındı,
   saat …" yazmalı ve okunmalı.
7. Aynı saate iki ilaç için hatırlatma kurun; bildirim gelince iki kutuyu da
   okutun: ikisinde de "Evet, doğru ilaç" demeli.
8. Tuşlara hızlı hızlı art arda basın, iki kutuyu birlikte kameraya tutun:
   uygulama takılmamalı, iki ses üst üste binmemeli, kırmızı hata ekranı
   çıkmamalı.
9. TalkBack açıkken 2–3. adımları bir kez tekrarlayın.

---

## 11. Erişilebilirlik incelemesi

Yeni özellikten önce, uygulamanın tamamı **yalnızca görme engelli kişilerin
kullanacağı** gözüyle incelendi. İstenen her madde için önce mevcut durum
bulundu, eksikler düzeltildi ve testlerle denetlendi. Bütün değişiklikler
tek, ayrı bir commit'tedir.

### 11.1 Bulgular ve yapılan değişiklikler

| # | İstenen | Bulgu (önceki durum) | Yapılan değişiklik | Test |
| --- | --- | --- | --- | --- |
| 1 | Her ekranda en fazla 3–4 büyük tuş | Ana ekranda 9 büyük tuş (Hatırlatma kur, Aldım, Tekrar söyle, Sesli komut ver, Hatırlatmalarım, Bugün aldım mı, Fener, Yardım, Ayarlar), iki ayar anahtarı ve her hatırlatma için Sil ve Not tuşları vardı. Saat seçme ekranında 11, Ayarlar'da 17 tuş vardı. | **Ana ekran:** 4 büyük tuş — [Hatırlatma kur / Ertele / Geri al] [Aldım], Tekrar söyle, en altta Sesli komut ver. Diğerleri sol üstteki **Menü**'ye taşındı (Hatırlatmalarım, Bugün ilacımı aldım mı?, Fener, Ayarlar). Hatırlatma listesi ayrı ekran; her satır tek tuş, Sil ve Not hatırlatmanın kendi ekranında. **Saat seçme:** Hazır saat, Daha erken, Daha geç + en altta Kaydet. **Ayarlar** üç gruba bölündü; değerli ayarlar tek tuş ("Konuşma hızı: Normal", her basışta sonraki). Not ekranındaki Vazgeç, rehberdeki Atla kaldırıldı (Geri aynı işi yapıyor). | `ekran_test` (ana ekranda 4 tuş, alt ekranlarda ≤ 4), n2 |
| 1a | Tuşlar her ekranda aynı yerde | Geri tuşu yoktu (ekrana göre "Vazgeç", "Geri dön", "Atla" farklı yerlerde); Kaydet bazen ortada, Yardım bazen listenin içindeydi. | Ortak `EkranIskeleti`: **sol üst** Geri (ana ekranda Menü), **sağ üst** Yardım, **ana işlem en altta** sabit (kaydırılmaz). Köşe tuşları 120 piksel genişliğinde sabit; yazı büyüyünce küçülerek sığar. | `ekran_test` ("alt ekranlarda da Geri sol üstte, ana işlem en altta"; 8 ekranda konum ölçülüyor) |
| 1b | "Başka ilaç ekle" ekranı kalabalıklaştırmasın | Bu akış henüz yok. | Yeni akış için yer hazır: ana ekranda 4 tuş, Menü'de 4 tuş dolu; yeni akış kendi ekranında `EkranIskeleti` ile (Geri sol üst, ana işlem en alt) yapılmalı. Altıncı turda böyle yapıldı (bölüm 12). | o1, o4 |
| 2 | Her ekran açılınca adını söylesin | Ayarlar ("Ayarlar ekranı. Seçenekleri duymak için…") dışında hiçbir ekran adını söylemiyordu; saat ekranı "… için hatırlatma saati seçin", not ekranı yalnızca ilacın adını söylüyordu. Geri dönülünce hiçbir şey söylenmiyordu. | Her ekran açılınca kısa cümle: "Menü.", "Hatırlatmalarım ekranı.", "Hatırlatma ekranı.", "Not ekranı, Coraspin 100 miligram.", "Hatırlatma saati ekranı, …", "Ayarlar ekranı.", "Ses ve dokunma ayarları.", "İlk kullanım rehberi. …". Geri dönülünce de dönülen ekranın adı ("Ana ekran.", "Menü.", "Ayarlar ekranı."). Ana ekran açılışta "İlaç Asistanı hazır." der (uygulamanın adı; eski testler bu cümleyi bekliyor). | n1 |
| 3 | Kod bulunamazsa yönlendirme; kod görününce bip hızlansın | Bip zaten vardı (kod ortaya ve kameraya yaklaştıkça hızlanıyor). Bulunamazsa tek bir ipucu vardı: "Kutuyu yavaşça çevirin, karekod genelde kutunun yan yüzündedir." (15. ve 45. saniyede aynı cümle). | İki farklı ipucu sırayla: 15 saniye: "Kod bulunamadı. Kutuyu biraz uzaklaştırın." 45 saniye: "Kutuyu çevirin, kod diğer yüzde olabilir." Sonra kod görünene kadar susar (kendiliğinden konuşmayı sınırlamak için). Bip davranışı değişmedi. | `bip_test` |
| 4 | İlaç adıyla birlikte doz | Kısa ad "Coraspin 100 miligram" diyordu, ama gerçek listede rakam içeren 18.001 addan **1.138'inde doz düşüyordu**: I.U., IU, MIU, ÜNİTE gibi birimler tanınmıyordu ("D-COLEFOR 50.000 I.U." → yalnızca "D-colefor"). Kutu yazısından tahminde doz okunamazsa yalnızca marka söyleniyordu. | Birimler eklendi: "D-colefor 50.000 ünite", "… 3 milyon ünite", "… 100 ünite". Kalan dozsuz adların çoğu iğne ucu, şırınga gibi ürünler. Kutu yazısından yalnız marka okunursa: "muhtemelen Ornekspirin; miligram bilgisi okunamadı." Ad söylenen bütün yerler (okutma, hatırlatma kurma, bildirim, liste, silme onayı, bugün aldım mı, not ekranı) aynı kısa adı kullanıyor. Yardım metinlerinde "dozu" yerine "miligramı" (tıbbi tavsiye denetimi "doz" kelimesini yasaklıyor). | `ilac_tanima_test` (eski kodda başarısız olduğu görüldü), l2 |
| 5 | "Aldım" denmezse 10 dakika sonra bir kez daha; açık/kapalı ayarı | 10 **ve 20** dakika sonra iki tekrar vardı, kapatılamıyordu. | Tek tekrar: 10 dakika sonra ("İlacınızı aldınız mı?"). Ayarlar > Hatırlatmalar > **"10 dakika sonra tekrar hatırlat"** (varsayılan açık); sesle "tekrar hatırlatmayı kapat / aç". Değişince bütün bildirimler yeniden kurulur. Eski sürümün kurduğu 20 dakikalık bildirim de silinir. | d1, d2, d5, n5, `erisilebilirlik_birim_test` |
| 6 | Geri alınamaz işlemden önce onay + "Geri al" | Hatırlatma silmeden önce onay vardı, geri alma yoktu. **Not silme onaysızdı.** | Hatırlatma ve not silme: önce onay (Evet/Hayır; Hayır solda, Evet sağda, ikisi de büyük), sonra **30 saniye "Geri al"**: ana ekranda "Hatırlatma kur"un yerinde, listede en üstte; sesle "geri al". Geri alınca bildirim de yeniden kurulur. 30 saniye sonra tuş kalkar ve "Geri alınacak bir işlem yok." denir. | e3, e9, j7 |
| 7 | Uzun listede önce özet | Liste her zaman tamamen okunuyordu. | 3 ya da daha fazla hatırlatmada önce özet: "3 hatırlatmanız var, 1'i bekliyor." (bekleyen: saati bugün geçmiş, Aldım denmemiş). Ayrıntı: Hatırlatmalarım ekranının altındaki "Hepsini oku" ya da sesle "hepsini oku". "Bugün ilacımı aldım mı?" da önce sayıları söyler; bir dakika içinde ikinci basış ayrıntıyı okur. Kısa listeler eskisi gibi hemen okunur. | e7, e8, g3, `erisilebilirlik_birim_test` |
| 8 | Mikrofon kendiliğinden açılmasın; her işlem sesle de yapılabilsin | Mikrofon zaten yalnızca "Sesli komut ver" (ve not ekranında "Notu sesle söyle") ile açılıyordu. Sesli komut sırasında uygulamanın sorduğu sorular (onay, saat) aynı tuşla başlatılmış akışın parçası. Not ekleme, ayarlar, menü, geri alma, liste ayrıntısı sesle yapılamıyordu. | Yeni sesli komutlar: "geri al", "hepsini oku", "dokuzdaki hatırlatmaya not ekle", "menüyü aç", "ayarları aç", "rehberi aç", "daha yavaş konuş", "yazıları büyüt", "sarı temaya geç", "erteleme süresini 15 dakika yap", "tekrar hatırlatmayı kapat", "titreşimi kapat", "dokunarak dinlemeyi kapat". Sesli "yardım" bunları da sayar. "Ekrana iki kez dokununca dinle" ayarı (kullanıcının açması gereken bir hareket, varsayılan kapalı) korundu. | n5, i4, k1–k3, `erisilebilirlik_birim_test` |
| 9a | TalkBack açıkken tuşlar doğru okunsun | **Hata bulundu:** ayrıca adı verilmemiş büyük tuşlarda (ör. "Hatırlatma kur", "Aldım", Menü'deki tuşlar) TalkBack'in ilk odaklandığı katmanda ad yoktu, yalnızca ipucu vardı; ad içteki ikinci bir katmandaydı. TalkBack tuşu iki parça ya da adsız okuyabilirdi. | Her büyük tuş TalkBack'te tek parça: ad, ipucu, "kullanılamıyor" durumu tek düğümde. Bütün ekranlar Flutter'ın "her tuşun adı var" ve "dokunma alanı en az 48 piksel" kurallarıyla, ayrıca "ad iki kez okunmuyor" denetimiyle test edildi (ana ekran, Menü, Hatırlatmalarım, Hatırlatma, Not, Ayarlar ve üç grubu, rehber, saat seçme). | n2 (düzeltmeden önce ana ekranda adsız tuş buldu) |
| 9b | "Dokunarak dinle" TalkBack hareketleriyle çakışmasın | TalkBack açıkken mod zaten devre dışıydı (i5). TalkBack'in "iki kez dokun" hareketinin gönderdiği erişilebilirlik eylemi ayrıca denenmemişti. | TalkBack'in iki kez dokunma eylemi (semantik "dokun" eylemi) tuşu **bir kerede** çalıştırıyor; "Çalıştırmak için iki kez dokunun" tanıtımı hiç gelmiyor; cümleler ses motoruna değil TalkBack'e gidiyor. | n3, i5 |
| 9c | Hız ayarı uygulansın | Ayarlar'dan seçilen hız ses motoruna veriliyordu (h3). | Açılışta kayıtlı hız, Ayarlar'daki değişiklik ve sesli komut ("daha yavaş konuş") ses motoruna doğru oranla gidiyor (Android hızı ikiyle çarptığı için oran = çarpan / 2). TalkBack açıkken TalkBack kendi hızıyla okur (bölüm 6.3). | n4, h3 |
| + | Çok büyük yazı | 2 kat yazıda alt tuş çok uzayıp kaydırılan alanı 79 piksele indiriyordu; "Hatırlatma kur"a ulaşılamıyordu. | Yazı çok büyükse bütün tuşlar aynı sırayla tek kaydırılan alanda; Sesli komut ver yine en sonda. | `ekran_test`, h6 |

### 11.2 Değiştirilen eski testler ve nedenleri

Eski testlerin beklentisi yalnızca **istenen davranış değişikliğini** sabitlediği
yerde değiştirildi. Gezinme değişen yerlerde (ör. "Hatırlatmalarım" artık
Menü'de) test aynı şeyi yeni yoldan denetliyor.

| Dosya (test) | Değişiklik | Neden |
| --- | --- | --- |
| `sahte_telefon.dart` | Yardımcılar: `menudenSec`, `hatirlatmayiAc`, `hatirlatmalardaVar`, `anaEkranaDon` | Liste ve ayarlar artık Menü'de |
| `ekran_test.dart` | Tuş sayısı/konum testleri yeni düzene göre; liste, ayarlar ve "bugün aldım mı" Menü'den; saat ekranı yeni tuşlarla; silme sonrası "Geri al" | Madde 1, 1a, 6 |
| `bip_test.dart` | İpucu cümlesi testi iki cümleye | Madde 3 |
| `ilac_tanima_test.dart` | Yalnız marka okunduğunda "miligram bilgisi okunamadı" eklendi; ünite testleri yeni | Madde 4 |
| b1, b3 | "Akşam 20:00 / Dakika + / Saat –" yerine "Hazır saat / Daha erken / Daha geç"; "Vazgeç" yerine "Geri" | Madde 1, 1a |
| c1–c3, c5, e1–e6, f3 | Liste denetimi Menü > Hatırlatmalarım'dan; silme sonrası cümleye "Geri al" eklendi | Madde 1, 6 |
| d1, d2 | 20 dakikalık tekrar yerine tek 10 dakikalık tekrar | Madde 5 (istenen değişiklik) |
| g1 | "Bugün ilacımı aldım mı?" Menü'den | Madde 1 |
| h1, h3, h5, h6 | Ayarlar Menü'de ve gruplu; seçenekler sırayla değişen tek tuş; "Geri dön" yerine "Geri" | Madde 1, 1a |
| i1, i2, i4, i6 | Ayarlar/Hatırlatmalarım Menü'den; ekran adı cümlesi | Madde 1, 2 |
| j1 | Sesli yardım cümlesi yeni komutları da sayıyor (eski komutlar aynen içinde) | Madde 8 |
| j3, j4 | Rehber açılınca adını söylüyor; "Atla" yerine "Geri" | Madde 1a, 2 |
| j5 | Bütün ekranlardaki Yardım tuşu (ana ekran, Menü, Hatırlatmalarım, Hatırlatma, Not, saat seçme, Ayarlar ve 3 grup) | Madde 1a |
| j6, j7 | Not, saat ekranından değil hatırlatmanın ekranından ekleniyor; not silme onay istiyor ve geri alınabiliyor | Madde 1, 6 |
| m3, m8, m9 | "Hatırlatmalarım", "Ayarlar", "Bugün aldım mı" Menü'den | Madde 1 |
| `yeni_ozellikler_test.dart` (rehber) | İlk adımın sonu "Atla tuşuna basın" yerine "Rehberi kapatmak için sol üstteki Geri tuşuna basın" | Madde 1a |

### 11.3 Yeni testler

| Test | Ne denetliyor |
| --- | --- |
| `test/erisilebilirlik_birim_test.dart` (13) | Yeni sesli komutlar, eski komutların değişmediği, "1'i / 2'si / 3'ü" ekleri, uzun liste özeti ve bekleyen sayısı, "bugün aldım mı" özeti, geri ekleme, Hazır saat / Daha erken / Daha geç, tekrar hatırlatma ayarı |
| d5 | Tekrar hatırlatma kapatılınca 10 dakikalık bildirim silinir, açılınca geri gelir |
| e7, e8 | Uzun listede önce özet (tuşla ve sesle), "Hepsini oku" ile ayrıntı |
| e9 | Sesle silme, sesle geri alma, 30 saniye sonra geri alınamaması |
| g3 | "Bugün aldım mı?" önce sayılar, ikinci basışta ayrıntı |
| n1 | 11 ekranın açılınca ve geri dönülünce adını söylemesi |
| n2 | TalkBack açıkken 11 ekranda her tuşun adı, dokunma alanı, adın iki kez okunmaması |
| n3 | Dokunarak dinle açıkken TalkBack'in iki kez dokunma eylemi tuşu bir kerede çalıştırır |
| n4 | Konuşma hızı açılışta, sesle ve Ayarlar'dan ses motoruna uygulanır |
| n5 | Ayar, not, menü ve ayarlar sesle; mikrofon yalnızca tuşla açılır |
| `ekran_test` (yeni test) | 8 alt ekranda Geri sol üstte, Yardım sağ üstte, ana işlem en altta, en fazla 4 büyük tuş |
| `ilac_tanima_test` (yeni test) | I.U. / IU / MIU / ÜNİTE dozlarının söylenmesi (eski kodda başarısız) |

Sonuç: **359 testin hepsi geçti** (önceki 334 + 25 yeni). `flutter analyze`:
hata ve uyarı yok; 12 bilgi notu (önceki 10 + yeni iki ekran dosyasında aynı
"`material.dart` eski" notu). Kod kapsamı **%90,3** (3.061 satırın 2.763'ü;
yeni Menü ve Hatırlatmalarım ekranları %96,7 ve %100).

### 11.4 Bilinçli bırakılanlar

- **"Ekrana iki kez dokununca dinle"** ayarı korundu: mikrofonu kendiliğinden
  açmaz, kullanıcının yaptığı bir hareketle açar; varsayılan kapalıdır ve
  Dokunarak dinle ya da TalkBack açıkken çalışmaz.
- **Türkçe ses yoksa** çıkan "Ses ayarlarını aç" tuşu ana ekranda beşinci bir
  tuş olur; yalnızca ses yüklü değilken görünür ve uygulamanın konuşabilmesi
  için gerekli olduğundan kaldırılmadı.
- **Ana ekranın açılış cümlesi** "İlaç Asistanı hazır." olarak kaldı (ekranın
  ve uygulamanın adı); geri dönüldüğünde "Ana ekran." denir.
- Uzun liste sınırı **3** hatırlatmadır; 1–2 hatırlatma hemen okunur.

### 11.5 Telefonda denenecekler

1. TalkBack açın. Her ekranda parmağınızı ekranda gezdirin: her tuş bir kez
   ve tek parça okunmalı (ör. "Hatırlatma kur, düğme, Son okutulan ilaç için
   saat seçip…"). Sol üstte Geri/Menü, sağ üstte Yardım, en altta ana işlem.
2. TalkBack açıkken iki kez dokunarak tuşları çalıştırın: tuş bir kerede
   çalışmalı, uygulama "Çalıştırmak için iki kez dokunun" dememeli.
3. TalkBack kapalı, Dokunarak dinle açık: bir dokunuş adı söylemeli, ikinci
   dokunuş çalıştırmalı.
4. Ayarlar > Ses ve dokunma > Konuşma hızı'na üç kez basın: her basışta hız
   duyulur biçimde değişmeli. TalkBack açıkken TalkBack'in kendi hızı geçerli.
5. Kamerayı 15 saniye boş yere tutun: "Kutuyu biraz uzaklaştırın"; 45.
   saniyede "Kutuyu çevirin, kod diğer yüzde olabilir" demeli. Kodu yarım
   gösterin: bip, yaklaştırınca hızlanmalı.
6. 2 dakika sonrasına hatırlatma kurun, bildirime dokunmayın: 10 dakika sonra
   bir kez "İlacınızı aldınız mı?" gelmeli, 20. dakikada gelmemeli. Ayarı
   kapatıp yeniden deneyin: tekrar gelmemeli.
7. Bir hatırlatmayı silin: onay sorulmalı; ardından ana ekranda "Geri al"
   görünmeli, basınca hatırlatma ve bildirimi geri gelmeli.
8. 3 hatırlatma kurun, Menü > Hatırlatmalarım: önce özet okunmalı, "Hepsini
   oku" ayrıntıyı okumalı.
9. Telefonun yazı boyutunu en büyüğe alın: bütün tuşlara kaydırarak
   ulaşılabilmeli, Geri ve Yardım köşelerde kalmalı.

### 11.6 Yeni senaryoların dökümleri

#### d5. Tekrar hatırlatma ayarı

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Ayarlar" düğmesine bastı
Uygulama: "Ayarlar ekranı."
Kullanıcı: "Hatırlatmalar" düğmesine bastı
Uygulama: "Hatırlatmalar ayarları."
Kullanıcı: "10 dakika sonra tekrar hatırlat" düğmesine bastı
Uygulama: "Tekrar hatırlatma kapatıldı."
  (bildirim kurulu: 2026-12-30T20:00:00 "İlaç zamanı")
Kullanıcı: "10 dakika sonra tekrar hatırlat" düğmesine bastı
Uygulama: "Tekrar hatırlatma açıldı. Aldım denmezse 10 dakika sonra bir kez daha hatırlatırım."
```

#### e7. Uzun listede önce özet

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Hatırlatmalarım" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı. 3 hatırlatmanız var, 1'i bekliyor. Hepsini duymak için en alttaki Hepsini oku tuşuna basın."
Kullanıcı: "Hepsini oku" düğmesine bastı
Uygulama: "3 hatırlatmanız var. Gece 00:00'da Coraspin 100 miligram. Gece 23:58'de Majezik 100 miligram. Gece 23:59'da Coraspin 100 miligram."
```

#### e8. Uzun listeyi sesle okuma

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "hatırlatmalarımı oku" dedi
Uygulama: "3 hatırlatmanız var, 1'i bekliyor. Hepsini duymak için Sesli komut ver tuşuna basıp hepsini oku deyin."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "hepsini oku" dedi
Uygulama: "3 hatırlatmanız var. Gece 00:00'da Coraspin 100 miligram. Gece 23:58'de Majezik 100 miligram. Gece 23:59'da Coraspin 100 miligram."
```

#### e9. Silmeyi geri alma

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "akşam dokuzdaki hatırlatmayı sil" dedi
Uygulama: "Akşam 21:00 Majezik 100 miligram hatırlatması silinsin mi?"
  (mikrofon açıldı)
Kullanıcı: "evet" dedi
Uygulama: "Hatırlatma silindi. Geri almak için 30 saniye içinde Sesli komut ver tuşuna basıp geri al deyin."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "geri al" dedi
Uygulama: "Geri alındı. Akşam 21:00 Majezik 100 miligram hatırlatması yeniden kuruldu."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Hatırlatmalarım" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı. 2 hatırlatmanız var. Sabah 09:00'da Coraspin 100 miligram. Akşam 21:00'de Majezik 100 miligram."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ana ekran."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "akşam dokuzdaki hatırlatmayı sil" dedi
Uygulama: "Akşam 21:00 Majezik 100 miligram hatırlatması silinsin mi?"
  (mikrofon açıldı)
Kullanıcı: "evet" dedi
Uygulama: "Hatırlatma silindi. Geri almak için 30 saniye içinde Sesli komut ver tuşuna basıp geri al deyin."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "geri al" dedi
Uygulama: "Geri alınacak bir işlem yok."
```

#### g3. Uzun listede önce özet

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Bugün ilacımı aldım mı?" düğmesine bastı
Uygulama: "Bugün 3 hatırlatmanız var. Aldınız: 0. Aldım kaydı olmayan: 1. Saati gelmeyen: 2. Hepsini duymak için bu tuşa bir kez daha basın."
Kullanıcı: "Bugün ilacımı aldım mı?" düğmesine bastı
Uygulama: "Bugünkü kayıtlarınız. Gece 00:00 Coraspin 100 miligram: aldım kaydı yok. Gece 23:58 Coraspin 100 miligram: saati henüz gelmedi. Gece 23:59 Coraspin 100 miligram: saati henüz gelmedi."
```

#### n1. Her ekran adını söyler

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Hatırlatmalarım" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı. 1 hatırlatmanız var. Akşam 21:00'de Coraspin 100 miligram."
Kullanıcı: listede 21:00 hatırlatmasına bastı
Uygulama: "Hatırlatma ekranı. Her gün akşam saat 21:00, Coraspin 100 miligram."
Kullanıcı: "Not ekle" düğmesine bastı
Uygulama: "Not ekranı, Coraspin 100 miligram. Notu yazabilir ya da Notu sesle söyle tuşuna basabilirsiniz."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Not değişmedi. Hatırlatma ekranı."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Ayarlar" düğmesine bastı
Uygulama: "Ayarlar ekranı."
Kullanıcı: "Ses ve dokunma" düğmesine bastı
Uygulama: "Ses ve dokunma ayarları."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ayarlar ekranı."
Kullanıcı: "Görünüm" düğmesine bastı
Uygulama: "Görünüm ayarları."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ayarlar ekranı."
Kullanıcı: "Hatırlatmalar" düğmesine bastı
Uygulama: "Hatırlatmalar ayarları."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ayarlar ekranı."
Kullanıcı: "İlk kullanım rehberi" düğmesine bastı
Uygulama: "İlk kullanım rehberi. Adım 1, toplam 5. İlaç okutma. İlacın kutusundaki karekodu telefonun arkasındaki kameraya tutun. İlacın adını miligramıyla birlikte ve son kullanma tarihini söylerim. Kod bulunamazsa nasıl tutacağınızı söylerim. Kamera kapalıysa önce Kamerayı aç tuşuna basın. Devam etmek için en alttaki İleri tuşuna basın. Rehberi kapatmak için sol üstteki Geri tuşuna basın."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Rehber kapatıldı. Ayarlar ekranı."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ana ekran."
Kullanıcı: Coraspin kutusunu tuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Hatırlatma kur" düğmesine bastı
Uygulama: "Hatırlatma kur ekranı. Coraspin 100 miligram. Saat: Sabah 09:00."
Kullanıcı: "Saat: Sabah 09:00" düğmesine bastı
Uygulama: "Hatırlatma saati ekranı, Coraspin 100 miligram. Seçili saat: Sabah 09:00."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Saat değişmedi. Hatırlatma kur ekranı."
```

#### n2. TalkBack ile tuş adları

```text
  (TalkBack açık)
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Hatırlatmalarım" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı. 1 hatırlatmanız var. Akşam 21:00'de Coraspin 100 miligram."
Uygulama: "Hatırlatma ekranı. Her gün akşam saat 21:00, Coraspin 100 miligram."
Kullanıcı: "Not ekle" düğmesine bastı
Uygulama: "Not ekranı, Coraspin 100 miligram. Notu yazabilir ya da Notu sesle söyle tuşuna basabilirsiniz."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Not değişmedi. Hatırlatma ekranı."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ana ekran."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Ayarlar" düğmesine bastı
Uygulama: "Ayarlar ekranı."
Kullanıcı: "Ses ve dokunma" düğmesine bastı
Uygulama: "Ses ve dokunma ayarları."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ayarlar ekranı."
Kullanıcı: "Görünüm" düğmesine bastı
Uygulama: "Görünüm ayarları."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ayarlar ekranı."
Kullanıcı: "Hatırlatmalar" düğmesine bastı
Uygulama: "Hatırlatmalar ayarları."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ayarlar ekranı."
Kullanıcı: "İlk kullanım rehberi" düğmesine bastı
Uygulama: "İlk kullanım rehberi. Adım 1, toplam 5. İlaç okutma. İlacın kutusundaki karekodu telefonun arkasındaki kameraya tutun. İlacın adını miligramıyla birlikte ve son kullanma tarihini söylerim. Kod bulunamazsa nasıl tutacağınızı söylerim. Kamera kapalıysa önce Kamerayı aç tuşuna basın. Devam etmek için en alttaki İleri tuşuna basın. Rehberi kapatmak için sol üstteki Geri tuşuna basın."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Rehber kapatıldı. Ayarlar ekranı."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ana ekran."
Kullanıcı: Coraspin kutusunu tuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Hatırlatma kur" düğmesine bastı
Uygulama: "Hatırlatma kur ekranı. Coraspin 100 miligram. Saat: Sabah 09:00."
Kullanıcı: "Saat: Sabah 09:00" düğmesine bastı
Uygulama: "Hatırlatma saati ekranı, Coraspin 100 miligram. Seçili saat: Sabah 09:00."
  (ana ekran, Menü, Hatırlatmalarım, hatırlatma, not, Ayarlar, üç ayar grubu, rehber, Hatırlatma kur ve saat seçme ekranlarında her tuşun TalkBack adı var, hiçbiri iki kez okunmuyor, dokunma alanları 48 pikselden büyük)
```

#### n3. TalkBack hareketleriyle çakışma yok

```text
  (TalkBack açık)
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: TalkBack ile "Hatırlatma kur" tuşuna iki kez dokundu
Uygulama: "Önce ilacın karekodunu okutun."
Kullanıcı: TalkBack ile "Menü" tuşuna iki kez dokundu
Uygulama: "Menü."
Kullanıcı: TalkBack ile "Geri" tuşuna iki kez dokundu
Uygulama: "Ana ekran."
```

#### n4. Konuşma hızı uygulanır

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "daha yavaş konuş" dedi
Uygulama: "Konuşma hızı: Yavaş. Bu cümleyi yavaş hızda okuyorum."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Ayarlar" düğmesine bastı
Uygulama: "Ayarlar ekranı."
Kullanıcı: "Ses ve dokunma" düğmesine bastı
Uygulama: "Ses ve dokunma ayarları."
Kullanıcı: "Konuşma hızı: Yavaş" düğmesine bastı
Uygulama: "Konuşma hızı: Normal. Bu cümleyi normal hızda okuyorum."
  (ses motoruna verilen hızlar: [0.55, 0.7, 0.45, 0.55])
```

#### n5. Sesli komutla ayar, not, menü

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "tekrar hatırlatmayı kapat" dedi
Uygulama: "Tekrar hatırlatma kapatıldı."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "tekrar hatırlatmayı aç" dedi
Uygulama: "Tekrar hatırlatma açıldı. Aldım denmezse 10 dakika sonra bir kez daha hatırlatırım."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "titreşimi kapat" dedi
Uygulama: "Titreşim kapatıldı."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "erteleme süresini 5 dakika yap" dedi
Uygulama: "Erteleme süresi: 5 dakika. Ertele tuşu 5 dakika sonra yeniden hatırlatır."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "dokuzdaki hatırlatmaya not ekle" dedi
Uygulama: "Not ekranı, Coraspin 100 miligram. Notu yazabilir ya da Notu sesle söyle tuşuna basabilirsiniz."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Not değişmedi."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "menüyü aç" dedi
Uygulama: "Menü."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ana ekran."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "ayarları aç" dedi
Uygulama: "Ayarlar ekranı."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ana ekran."
```

---

## 12. Birden fazla ilaca tek seferde hatırlatma

Aynı saatte birden çok ilaç alan kullanıcı, her ilaç için akışı baştan
tekrarlamadan hepsine tek seferde hatırlatma kurabilir. Erişilebilirlik
incelemesindeki kurala uygun olarak **"Başka ilaç ekle" ana ekranda yoktur**;
yalnızca "Hatırlatma kur" akışının içinde çıkar.

### 12.1 Akış ve ekranlar

| Ekran | Büyük tuşlar (en fazla 4) | Söylenen |
| --- | --- | --- |
| Ana ekran (değişmedi) | [Hatırlatma kur] [Aldım], Tekrar söyle, en altta Sesli komut ver | – |
| **Yeni: Hatırlatma kur** | Saat: Sabah 09:00, Başka ilaç ekle, (2+ ilaçta) Son ekleneni çıkar, en altta **Kaydet** | "Hatırlatma kur ekranı. Coraspin 100 miligram. Saat: Sabah 09:00." |
| Ana ekran, kutu beklerken | Sol tuş **Hatırlatmaya dön** olur; diğerleri aynı yerde | "Eklenecek ilacın kutusunu kameraya tutun. Vazgeçmek için Hatırlatmaya dön tuşuna basın." |
| Hatırlatma saati | Hazır saat, Daha erken, Daha geç, en altta **Tamam** (önceden Kaydet) | "Hatırlatma saati ekranı, 2 ilaç. Seçili saat: Sabah 09:00." |

- Okutulan kutu eklenince ilacın adı ve son kullanma tarihi yine söylenir,
  ardından Hatırlatma kur ekranı kendiliğinden yeniden açılır (kullanıcı
  ekran aramaz).
- Ad söylenen her yerde doz da söylenir: "2 ilaç: Coraspin 100 miligram ve
  Majezik 100 miligram".
- Aynı ilaç iki kez eklenmez; en fazla 5 ilaç (liste kısa ve anlaşılır
  kalsın). Son eklenen çıkarılabilir; ilk ilaç çıkarılmaz (vazgeçmek için
  Geri).
- Her ilaç için ayrı hatırlatma ve ayrı bildirim kurulur (bildirimdeki
  "Aldım" ve "doğru ilaç" kontrolü ilaç ilaç çalışmaya devam eder).
- **Sesle:** "başka ilaç ekle" (sonra kutu okutulur, mikrofon kendiliğinden
  açılmaz) ve "her gün akşam sekizde hatırlat"; ya da birkaç kutu okutup
  "okuttuğum ilaçların hepsi için akşam sekizde hatırlat". Onay sorusu bütün
  ilaçları sayar.
- **Ekran görüntülerinde bulunan sorun:** köşe tuşları 120 piksel sabit
  olduğu için dar ekranda başlık iki tuşun arasına sığmıyor, "Hatır…" diye
  kesiliyordu (bütün ekranlarda). Başlık köşe tuşlarının altında tam
  genişlikte bir satıra taşındı. Bu satır ana ekranda 44 piksel yer
  kapladığı için, yazı büyütülmüşse tuşların sabit alanda durması için
  gereken ekran yüksekliği 600'den 700 piksele çıkarıldı (daha kısa
  ekranlarda tuşlar eskisi gibi kaydırılan alanda, aynı sırayla durur).

### 12.2 Değiştirilen eski testler ve nedenleri

| Dosya (test) | Değişiklik | Neden |
| --- | --- | --- |
| b1, d1 | "Hatırlatma kur"dan sonra "Saat: Sabah 09:00" tuşuna basılıyor; saat ekranında "Kaydet" yerine "Tamam", kaydetme Hatırlatma kur ekranında | İstenen akış: "Başka ilaç ekle" Hatırlatma kur akışının içinde; saat ekranında 4 tuş sınırı |
| `ekran_test.dart` ("Hatırlatma kur ile saat…", "saat seçme ekranı yazı büyütme … taşmaz") | Aynı yeni adım; taşma testi artık hem Hatırlatma kur hem saat ekranını deniyor | Aynı neden |
| n1, n2 | Ekran adları ve TalkBack denetimine yeni Hatırlatma kur ekranı eklendi | Aynı neden |

Beklenen cümleler ("Hatırlatma kuruldu. Her gün 19:15…", bildirim saatleri)
değişmedi.

### 12.3 Yeni testler

| Test | Ne denetliyor |
| --- | --- |
| `test/coklu_ilac_birim_test.dart` (11) | "A, B ve C" sayma; taslak: ilk ilaç ve 09:00, doz ile sayma, aynı ilaç, en fazla 5, son ekleneni çıkarma, adı listede olmayan ilaç; "başka ilaç ekle" ve "hepsi için hatırlat" komutları, "not ekle" ve "hepsini oku" ile karışmaması |
| o1 | İki ilaca tuşlarla 20:00 hatırlatması; kutu beklerken ana ekranda hâlâ 4 tuş ve "Başka ilaç ekle" yok; iki bildirim; mikrofon açılmıyor |
| o2 | Aynı ilaç ikinci kez eklenmiyor; son eklenen çıkarılıyor; Geri hiçbir şey kurmuyor |
| o3 | "Hatırlatmaya dön" kutu eklemeden geri dönüyor |
| o4 | Hatırlatma kur ekranında en fazla 4 büyük tuş, Geri sol üstte, Kaydet en altta, başlık kesilmeden köşe tuşlarının altında |
| o5 | Sesle "başka ilaç ekle", kutu okutma (mikrofon kendi açılmıyor), sesle saat ve onay |
| o6 | "Okuttuğum ilaçların hepsi için akşam sekizde hatırlat" |
| o7 | Listedeki bir ilacın o saatte zaten hatırlatması varsa söyleniyor |

### 12.4 Telefonda denenecekler

1. Coraspin'i okutun, **Hatırlatma kur** → "Hatırlatma kur ekranı. Coraspin
   100 miligram. Saat: Sabah 09:00." duyulmalı.
2. **Başka ilaç ekle** → ana ekrana dönülmeli, sol tuş "Hatırlatmaya dön"
   olmalı. İkinci kutuyu okutun → Hatırlatma kur ekranı kendiliğinden
   açılmalı ve iki ilacı saymalı.
3. **Saat** → Hazır saat ile Akşam 20:00 → **Tamam** → **Kaydet** → "2
   hatırlatma kuruldu…". Menü > Hatırlatmalarım'da iki satır olmalı.
4. TalkBack açıkken aynı akış: her tuş adıyla okunmalı, iki kez dokununca
   bir kerede çalışmalı.
5. Saat 20:00'de iki ayrı bildirim gelmeli; her birinde "Aldım" ayrı
   çalışmalı.

### 12.5 Ekran görüntüleri

`flutter test tool/ekran_goruntuleri_test.dart` ile üretilir (testlerdeki
sahte telefon; kamera alanı siyahtır): `ekran_goruntuleri/01_ana_ekran.png`
… `08_hatirlatmalarim.png`.

### 12.6 Konuşma dökümleri

#### o1. İki ilaca tek seferde hatırlatma

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Coraspin kutusunu okuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Hatırlatma kur" düğmesine bastı
Uygulama: "Hatırlatma kur ekranı. Coraspin 100 miligram. Saat: Sabah 09:00."
Kullanıcı: "Başka ilaç ekle" düğmesine bastı
Uygulama: "Eklenecek ilacın kutusunu kameraya tutun. Vazgeçmek için Hatırlatmaya dön tuşuna basın."
Kullanıcı: Majezik kutusunu okuttu
Uygulama: "Majezik 100 miligram. Son kullanma tarihi Mart 2027. Listeye eklendi. Hatırlatma kur ekranı. 2 ilaç: Coraspin 100 miligram ve Majezik 100 miligram. Saat: Sabah 09:00."
Kullanıcı: "Saat: Sabah 09:00" düğmesine bastı
Uygulama: "Hatırlatma saati ekranı, 2 ilaç. Seçili saat: Sabah 09:00."
Kullanıcı: "Hazır saat" düğmesine bastı
Uygulama: "Öğlen 12:00"
Kullanıcı: "Hazır saat" düğmesine bastı
Uygulama: "Akşam 20:00"
Kullanıcı: "Tamam" düğmesine bastı
Uygulama: "Hatırlatma kur ekranı. Saat: Akşam 20:00."
Kullanıcı: "Kaydet" düğmesine bastı
Uygulama: "2 hatırlatma kuruldu. Her gün 20:00'de: Coraspin 100 miligram ve Majezik 100 miligram."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Hatırlatmalarım" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı. 2 hatırlatmanız var. Akşam 20:00'de Coraspin 100 miligram. Akşam 20:00'de Majezik 100 miligram."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ana ekran."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Hatırlatmalarım" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı. 2 hatırlatmanız var. Akşam 20:00'de Coraspin 100 miligram. Akşam 20:00'de Majezik 100 miligram."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ana ekran."
```

#### o2. Aynı kutu, çıkarma ve vazgeçme

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Coraspin kutusunu okuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Hatırlatma kur" düğmesine bastı
Uygulama: "Hatırlatma kur ekranı. Coraspin 100 miligram. Saat: Sabah 09:00."
Kullanıcı: "Başka ilaç ekle" düğmesine bastı
Uygulama: "Eklenecek ilacın kutusunu kameraya tutun. Vazgeçmek için Hatırlatmaya dön tuşuna basın."
Kullanıcı: aynı ilacın başka bir kutusunu okuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Haziran 2027. Bu ilaç zaten listede. Hatırlatma kur ekranı. Coraspin 100 miligram. Saat: Sabah 09:00."
Kullanıcı: "Başka ilaç ekle" düğmesine bastı
Uygulama: "Eklenecek ilacın kutusunu kameraya tutun. Vazgeçmek için Hatırlatmaya dön tuşuna basın."
Kullanıcı: Majezik kutusunu okuttu
Uygulama: "Majezik 100 miligram. Son kullanma tarihi Mart 2027. Listeye eklendi. Hatırlatma kur ekranı. 2 ilaç: Coraspin 100 miligram ve Majezik 100 miligram. Saat: Sabah 09:00."
Kullanıcı: "Son ekleneni çıkar" düğmesine bastı
Uygulama: "Majezik 100 miligram çıkarıldı. Coraspin 100 miligram."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Hatırlatma kurulmadı."
Kullanıcı: "Menü" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Hatırlatmalarım" düğmesine bastı
Uygulama: "Hatırlatmalarım ekranı. Kurulu hatırlatmanız yok."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Menü."
Kullanıcı: "Geri" düğmesine bastı
Uygulama: "Ana ekran."
```

#### o3. Eklemeden dönmek

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Coraspin kutusunu okuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Hatırlatma kur" düğmesine bastı
Uygulama: "Hatırlatma kur ekranı. Coraspin 100 miligram. Saat: Sabah 09:00."
Kullanıcı: "Başka ilaç ekle" düğmesine bastı
Uygulama: "Eklenecek ilacın kutusunu kameraya tutun. Vazgeçmek için Hatırlatmaya dön tuşuna basın."
Kullanıcı: "Hatırlatmaya dön" düğmesine bastı
Uygulama: "Hatırlatma kur ekranı. Coraspin 100 miligram. Saat: Sabah 09:00."
Kullanıcı: "Kaydet" düğmesine bastı
Uygulama: "Hatırlatma kuruldu. Her gün 09:00'da."
```

#### o4. Hatırlatma kur ekranının düzeni

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Coraspin kutusunu okuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Hatırlatma kur" düğmesine bastı
Uygulama: "Hatırlatma kur ekranı. Coraspin 100 miligram. Saat: Sabah 09:00."
Kullanıcı: "Başka ilaç ekle" düğmesine bastı
Uygulama: "Eklenecek ilacın kutusunu kameraya tutun. Vazgeçmek için Hatırlatmaya dön tuşuna basın."
Kullanıcı: Majezik kutusunu okuttu
Uygulama: "Majezik 100 miligram. Son kullanma tarihi Mart 2027. Listeye eklendi. Hatırlatma kur ekranı. 2 ilaç: Coraspin 100 miligram ve Majezik 100 miligram. Saat: Sabah 09:00."
  (Hatırlatma kur ekranında büyük tuşlar: [Saat: Sabah 09:00, Başka ilaç ekle, Son ekleneni çıkar, Kaydet])
```

#### o5. Sesli komutla birden fazla ilaç

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Coraspin kutusunu okuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "başka ilaç ekle" dedi
Uygulama: "Eklenecek ilacın kutusunu kameraya tutun. Bitince Sesli komut ver tuşuna basıp saati söyleyin."
Kullanıcı: Majezik kutusunu okuttu
Uygulama: "Majezik 100 miligram. Son kullanma tarihi Mart 2027. Listeye eklendi. 2 ilaç: Coraspin 100 miligram ve Majezik 100 miligram. Başka ilaç için kutuyu okutun ya da Sesli komut ver tuşuna basıp saati söyleyin."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "her gün akşam sekizde hatırlat" dedi
Uygulama: "Coraspin 100 miligram ve Majezik 100 miligram için her gün akşam 20:00'de hatırlatma kurulsun mu?"
  (mikrofon açıldı)
Kullanıcı: "evet" dedi
Uygulama: "2 hatırlatma kuruldu. Her gün 20:00'de: Coraspin 100 miligram ve Majezik 100 miligram."
```

#### o6. "Hepsi için" sesli komutu

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Coraspin kutusunu okuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: Majezik kutusunu okuttu
Uygulama: "Majezik 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Sesli komut ver" düğmesine bastı
  (mikrofon açıldı)
Kullanıcı: "okuttuğum ilaçların hepsi için akşam sekizde hatırlat" dedi
Uygulama: "Coraspin 100 miligram ve Majezik 100 miligram için her gün akşam 20:00'de hatırlatma kurulsun mu?"
  (mikrofon açıldı)
Kullanıcı: "evet" dedi
Uygulama: "2 hatırlatma kuruldu. Her gün 20:00'de: Coraspin 100 miligram ve Majezik 100 miligram."
```

#### o7. Zaten kurulu olan ilaç

```text
Kullanıcı: uygulamayı açtı
Uygulama: "İlaç Asistanı hazır."
Kullanıcı: Coraspin kutusunu okuttu
Uygulama: "Coraspin 100 miligram. Son kullanma tarihi Mart 2027."
Kullanıcı: "Hatırlatma kur" düğmesine bastı
Uygulama: "Hatırlatma kur ekranı. Coraspin 100 miligram. Saat: Sabah 09:00."
Kullanıcı: "Başka ilaç ekle" düğmesine bastı
Uygulama: "Eklenecek ilacın kutusunu kameraya tutun. Vazgeçmek için Hatırlatmaya dön tuşuna basın."
Kullanıcı: Majezik kutusunu okuttu
Uygulama: "Majezik 100 miligram. Son kullanma tarihi Mart 2027. Listeye eklendi. Hatırlatma kur ekranı. 2 ilaç: Coraspin 100 miligram ve Majezik 100 miligram. Saat: Sabah 09:00."
Kullanıcı: "Kaydet" düğmesine bastı
Uygulama: "1 hatırlatma kuruldu. Her gün 09:00'da: Majezik 100 miligram. Coraspin 100 miligram için 09:00'da zaten bir hatırlatma vardı."
```
