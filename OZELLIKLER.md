# İlaç Asistanı: tüm özellikler

Bu belge, uygulamanın **şu an yapabildiği her şeyi** anlatır. Uygulama görme
engelli kullanıcılar için yazılmış, yalnızca Android'de çalışan ve tamamen
Türkçe konuşan bir Flutter uygulamasıdır. Nasıl kurulup çalıştırılacağı
`README.md` dosyasındadır.

> Not: Uygulama otomatik testlerle (ekran, tuş ve uçtan uca senaryo testleri dahil;
> ayrıntılar `TEST_RAPORU.md`)
> kontrol edildi. Yeni tuşlu tasarım gerçek bir telefonda henüz denenmedi.
> Telefonda denenmesi gereken noktalar en sonda “Bilinen sınırlar”
> bölümünde.

**Temel ilke:** Uygulama kullanıcı istemeden **soru sormaz** ve **mikrofonu
açmaz**. Her şey ekrandaki büyük tuşlarla yapılabilir; mikrofon yalnızca
“Sesli komut ver” düğmesine basınca açılır.

---

## 1. Açılış ve izinler

| Ne olur | Ayrıntı |
| --- | --- |
| İlk açılışta rehber | Uygulama ilk kez açılınca **ilk kullanım rehberi** açılır (bölüm 16). Bitince ya da atlanınca bir daha kendiliğinden açılmaz. |
| Kısa açılış | Sonraki açılışlarda yalnızca **“İlaç Asistanı hazır.”** der. Soru sormaz, izin istemez, mikrofonu açmaz. |
| Kamera | İzin daha önce verildiyse kamera hemen açılır. Verilmediyse ekranın üstünde büyük **“Kamerayı aç”** düğmesi durur; basınca Android'in izin penceresi açılır. Kamera izni sesle (“evet / hayır”) sorulmaz. |
| Mikrofon | İzin ancak **“Sesli komut ver”** düğmesine ilk basışta istenir; izin verilince hemen dinlemeye geçer. |
| İzin verilmezse yol gösterir | Telefonun Ayarlar > Uygulamalar > İlaç Asistanı > İzinler bölümünden nasıl açılacağını söyler. Kamera izni kalıcı olarak reddedilmişse ayarları kendisi açar. |
| Türkçe ses yoksa uyarır | Telefonda Türkçe metin okuma sesi yüklü değilse ekranda amber çerçeveli, uyarı simgeli ve “Uyarı:” yazılı büyük bir kutu çıkar ve yükleme yolu yazılır: Ayarlar > Metin okuma > Google > Ses verilerini yükle > Türkçe. “Ses ayarlarını aç” düğmesi o ekranı açar. Ayarlardan geri dönünce yeniden kontrol eder. (Açılışta bunu sesle anlatmaz.) |

Android'in kendi izin pencereleri sesle cevaplanamaz; bu yüzden pencere
açılmadan hemen önce hangi düğmeye dokunulacağı kısaca söylenir. TalkBack bu
pencereleri de okur.

---

## 2. Karekod ve barkod okuma

- Kamera **sürekli tarar**; düğmeye basmak gerekmez.
- Kod okununca telefon **titrer** (0,3 saniye) ve bilgi **sesle söylenir**,
  ekranda da büyük yazıyla görünür.
- Aynı kod **5 saniye** içinde tekrar okunursa yeniden söylenmez (kutu
  kamerada dururken durmadan konuşmasın diye).
- Uygulama konuşurken yeni kodlar beklemeye alınır.
- Kod okununca ilacın adı ve son kullanma tarihi söylenir; ardından **soru
  sorulmaz** ve **mikrofon açılmaz**. Hatırlatma “Hatırlatma kur” düğmesiyle
  kurulur.

### İlaç karekodu (GS1 DataMatrix)
Karekoddaki alanlar ayrıştırılır: `01` ürün numarası (GTIN), `21` seri
numarası, `17` son kullanma tarihi, `10` parti numarası.

| Durum | Söylenen |
| --- | --- |
| İlaç listede var | “**Coraspin 100 miligram.** Son kullanma tarihi Mart 2027.” |
| İlaç listede yok | “İlaç karekodu okundu ama ilacın adı listede yok. Son kullanma tarihi Mart 2027.” |
| Tarihi geçmiş | “… Dikkat! Bu ilacın son kullanma tarihi geçmiş. Son kullanma tarihi Ocak 2025.” |
| Tarihe 30 gün ya da daha az kalmış | “… Son kullanma tarihi Aralık 2026. **Dikkat, son kullanma tarihine 16 gün kaldı.**” (son gün: “Dikkat, bugün son kullanma tarihinin son günü.”) |
| Karekodda tarih yok | “İlaç karekodu okundu. Son kullanma tarihi bulunamadı.” |

Karekod okumada şunlar da ele alınır:
- Tarihte gün “00” ise ayın son günü sayılır (GS1 kuralı).
- Alanlar arasındaki ayırıcı karakter eksikse de tarih bulunur.
- Başta `]d2` gibi okuyucu kodları varsa atlanır.
- Parantezli yazım (`(01)…(17)270331`) da okunur.
- Geçersiz tarihler (13. ay gibi) kabul edilmez.

### Diğer kodlar
- İlaç kutusundaki **normal barkod** listede varsa: “Majezik 100 miligram.
  Barkod okundu.”
- Listede olmayan, yalnızca rakamlı barkodlar rakam rakam okunur:
  “Barkod okundu: 8 6 9 9 …”
- İçinde yazı olan kodlar (QR gibi) içerikleriyle okunur: “Kod okundu: …”

---

## 3. İlacın adı

- Uygulamanın içinde Türkiye İlaç ve Tıbbi Cihaz Kurumu'nun (TİTCK) resmî
  **“SKRS e-Reçete İlaç ve Diğer Farmasötik Ürünler Listesi”**nden alınmış
  **18.241 ilaç** vardır (`assets/ilaclar.tsv`). İnternet gerekmez.
- Karekoddaki 14 haneli ürün numarası ile kutudaki 13 haneli barkod aynı ilaç
  olarak eşleşir.
- Ad **kısa ve anlaşılır** söylenir: “CORASPIN 100 MG 30 ENTERIK KAPLI TABLET”
  → “Coraspin 100 miligram”. Paket bilgisi atılır; “MG” → “miligram”,
  “ML” → “mililitre”, “I.U.” / “IU” / “ÜNİTE” → “ünite”, “MIU” → “milyon
  ünite”, “%” → “yüzde”, “/” → “ve” olur.
- Aynı ilacın farklı dozları karışmasın diye ilacın adı söylenen **her
  yerde dozu da söylenir**: okutunca, hatırlatma kurulurken, bildirimde,
  listede, silme onayında, “Bugün aldım mı?” cevabında.
- Liste, TİTCK'nin yeni yayınıyla `tool/ilac_listesi_guncelle.py` betiği
  kullanılarak güncellenebilir (adımlar README'de).

---

## 4. Karekod okunamazsa: kutunun yazısından tahmin

- Kamera açıkken **10 saniye** hiçbir kod okunamazsa uygulama tarayıcıyı bir
  an durdurur, kutunun **fotoğrafını çeker** ve üzerindeki yazıyı **telefonun
  içinde, internetsiz** okur (Google ML Kit yazı tanıma).
- Okunan yazı ilaç listesindeki marka adlarıyla karşılaştırılır:
  - Birden fazla kelimeli markalar (“Majezik Duo”) önce denenir.
  - Yazı tanımanın “O” yerine “0”, “I” yerine “1” okuması düzeltilir.
  - Uzun adlarda 1–2 harf hatasına izin verilir.
  - Kutuda doz yazıyorsa (“100 mg”) o dozdaki ürün seçilir.
  - “Sodyum klorür”, “laktoz” gibi genel kelimeler marka sayılmaz.
- Bulunursa **mutlaka “muhtemelen” denir**: “Kutunun yazısından: muhtemelen
  Coraspin 100 miligram. Kesin değil, mümkünse karekodu okutun.” Kutuda
  yalnızca marka okunabildiyse doz uydurulmaz, bu da söylenir: “…
  muhtemelen Coraspin; miligram bilgisi okunamadı. …”
- Emin olunamazsa (hiç aday yoksa ya da iki eşit aday varsa) **hiçbir şey
  söylenmez**.
- En fazla iki kez denenir (10. ve 30. saniye); bir kod okununca sayaç baştan
  başlar.
- Bu tahminle hatırlatma kurulmaz. Uygulama **hiçbir zaman doz önerisi ya da
  tıbbi tavsiye vermez**, yalnızca ürünün adını söyler.

---

## 5. Kod bulmaya yardım: bip ve ipucu

- **Bip ile yönlendirme (park sensörü gibi):** Kamera bir kod görüp henüz
  okuyamadığında kısa bip sesleri çalar. Kod ekranın **ortasına** ve
  **kameraya yaklaştıkça** bipler hızlanır (1 saniyeden 0,12 saniyeye). Kod
  okununca bip durur. Uygulama konuşurken ya da dinlerken bip çalmaz.
- **İpucu:** 15 saniye boyunca hiç kod bulunamazsa: “Kod bulunamadı. Kutuyu
  biraz uzaklaştırın.” Kod hâlâ bulunamazsa 30 saniye sonra “Kutuyu çevirin,
  kod diğer yüzde olabilir.” der, sonra bir kod görene kadar susar.
- Bip; “bip sesini kapat” / “bip sesini aç” diyerek ya da Menü > Ayarlar >
  Ses ve dokunma'daki **“Bip sesiyle yönlendirme”** anahtarıyla açılıp kapatılır. Ayar telefonda
  saklanır.

---

## 6. Sesli komutlar

Sesli komutlar isteğe bağlıdır. Mikrofon **yalnızca** şu durumlarda açılır:
- **“Sesli komut ver”** düğmesine basınca,
- ayarlardan **“Ekrana iki kez dokununca dinle”** açıldıysa, ekranın herhangi
  bir yerine iki kez dokununca (bu ayar **varsayılan olarak kapalıdır**;
  TalkBack açıkken bunun yerine kamera alanına dokunup iki kez dokunulur).

Dinleme başlarken telefon kısa titrer, ekranda “Dinliyorum…” yazar. En
fazla 8 saniye dinlenir; 3 saniye sessizlik olunca dinleme biter.

| Söyleyin | Ne olur |
| --- | --- |
| “tekrar söyle”, “bir daha söyle” | Son söylenen bilgiyi tekrarlar |
| “feneri aç” / “feneri kapat”, “ışığı yak” | Telefonun ışığını açar / kapatır |
| “başka ilaç ekle” | Aynı saatte hatırlatma kurulacak listeye bir kutu daha eklemek için kameraya döner |
| “okuttuğum ilaçların hepsi için dokuzda hatırlat” | Son okutulan ilaçların hepsine aynı saatte hatırlatma kurar (onay sorar) |
| “ajandamı oku”, “hatırlatmalarımı söyle” | Hatırlatmaları saat sırasıyla okur |
| “dokuzdaki hatırlatmayı sil” | Onay alarak siler |
| “her gün saat dokuzda hatırlat” | Son okutulan ilaç için hatırlatma kurar |
| “aldım”, “ilacımı içtim” | Alındığını kaydeder, bekleyen tekrarları iptal eder |
| “bugün ilacımı aldım mı”, “ilacımı içtim mi”, “bugün neleri aldım” | Bugünkü “aldım” kayıtlarını hatırlatmalarla birlikte söyler |
| “ertele” | Şu anki hatırlatmayı 10 dakika erteler |
| “bip sesini kapat” / “bip sesini aç” | Bip yönlendirmesini kapatır / açar |
| “kamera izni” | Kamera iznini ister / kamerayı açar |
| “yardım” | Komutları sayar |
| “sus”, “dur”, “yeter” | Uygulamayı susturur |

Anlaşılmayan bir cümlede: “Anlayamadım. Komutları duymak için yardım deyin.”

Konuşma tanıma hata verirse uygulama durmaz, nedenini kısaca söyler:
“Sizi duyamadım, tekrar dener misiniz?” (sessizlik, anlaşılmayan cümle, zaman
aşımı), “Mikrofon meşgul. Biraz sonra tekrar deneyin.”, “İnternet bağlantısı
yok. Sesli komut için internet gerekiyor.”, “Mikrofon izni yok. Telefonun
ayarlarından mikrofonu açın.”, “Konuşma tanıma şu an çalışmıyor. Biraz sonra
tekrar deneyin.”

Uygulama konuşurken, dinlerken ya da soru beklerken bir tuşa basılırsa (ya da
bildirime dokunulursa) süren iş hemen kesilir ve tuşun işi yapılır; iki iş
aynı anda çalışmaz. Saat seçme, Ayarlar gibi bir ekran açıkken gelen istek
ekran kapanınca yapılır. Aynı tuşa art arda hızlıca basmak bir kez sayılır.
Beklenmedik bir hata olursa kırmızı hata ekranı yerine “Bir sorun oldu,
tekrar deneyin.” denir ve uygulama çalışmaya devam eder.

### Evet / hayır cevapları
- **Evet:** evet, tamam, olur, onaylıyorum, isterim, istiyorum, peki, tabii…
- **Hayır:** hayır, istemiyorum, iptal, vazgeç, yok, onaylamıyorum, kalsın…
- “İstemiyorum” gibi cevaplar yanlışlıkla evet sayılmasın diye önce “hayır”a
  bakılır. Anlaşılmazsa bir kez daha sorulur.
- Evet/hayır soruları **yalnızca siz sesli komutla bir iş başlattığınızda**
  sorulur (ör. “dokuzdaki hatırlatmayı sil” deyince onay). Ekrandaki “Sil”
  düğmesiyle silerken onay ekranda “Evet / Hayır” penceresiyle alınır.

### Sözünü kesme (kaldırıldı)
Eskiden uygulama konuşurken mikrofon açık tutulur, kullanıcı konuşunca
uygulama susardı. Bu özellik **kaldırıldı**: uygulama konuşurken mikrofon
kapalıdır. Konuşmayı kesmek için “Sesli komut ver” düğmesine basılır
(uygulama susar ve hemen dinlemeye başlar).

---

## 7. Hatırlatma kurma

### Tuşlarla (önerilen)
1. İlacın karekodunu okutun; uygulama adını ve son kullanma tarihini söyler.
2. **“Hatırlatma kur”** düğmesine basın. (Hiç ilaç okutulmadıysa: “Önce
   ilacın karekodunu okutun.”) **Hatırlatma kur** ekranı açılır: “Hatırlatma
   kur ekranı. Coraspin 100 miligram. Saat: Sabah 09:00.” Ekranda ilaç
   (ya da ilaçlar) ve saat büyük yazıyla durur. Tuşlar: **Saat: Sabah
   09:00**, **Başka ilaç ekle**, (iki ve daha fazla ilaçta) **Son ekleneni
   çıkar**, en altta **Kaydet**.
3. **“Saat: …”** tuşu saat seçme ekranını açar: “Hatırlatma saati ekranı,
   Coraspin 100 miligram. Seçili saat: Sabah 09:00.” Saat seçilip en
   alttaki **Tamam**'a basılınca Hatırlatma kur ekranına dönülür (“Hatırlatma
   kur ekranı. Saat: Akşam 20:00.”); Geri saati değiştirmeden döner.
   - Seçili saat ekranın üstünde **büyük rakamlarla** ve altında “sabah /
     öğlen / akşam / gece” yazısıyla durur (yalnızca rakama bakmadan da
     anlaşılsın). Bu alan kaydırılmaz, hep görünür.
   - **Hazır saat:** her basışta sıradaki hazır saate geçer (Sabah 09:00,
     Öğle 12:00, Akşam 20:00).
   - **Daha erken / Daha geç:** saati 15'er dakika değiştirir (15'in katına
     yuvarlar; gece yarısından sonra başa döner).
   - Her değişiklikte yeni saat sesli okunur (“Akşam 20:15”). TalkBack'te
     düğmeler “Daha geç: 15 dakika ileri” diye okunur.
4. Hatırlatma kur ekranının en altındaki **“Kaydet”** hatırlatmayı kurar:
   “Hatırlatma kuruldu. Her gün 20:00'de.” Sol üstteki **“Geri”** ya da
   telefonun geri tuşu: “Hatırlatma kurulmadı.”
5. **Not** (isteğe bağlı): Menü > Hatırlatmalarım > hatırlatma > **“Not
   ekle”** ya da sesle “dokuzdaki hatırlatmaya not ekle”. Not klavyeyle
   yazılır ya da **“Notu sesle söyle”** tuşuyla söylenir (mikrofon yalnızca bu
   tuşla açılır). Not en fazla 200 harftir; uygulama nota bir şey eklemez,
   değiştirmez. Not silinmeden önce onay istenir ve 30 saniye geri
   alınabilir.

### Birden fazla ilaca tek seferde

Aynı saatte birden çok ilaç alınıyorsa hepsine tek seferde hatırlatma
kurulabilir. **“Başka ilaç ekle” ana ekranda yoktur** (ana ekran dört tuşta
kalır); yalnızca Hatırlatma kur ekranında çıkar.

1. İlk ilacı okutun, **Hatırlatma kur**'a basın.
2. **Başka ilaç ekle**: ana ekrana (kameraya) dönülür: “Eklenecek ilacın
   kutusunu kameraya tutun. Vazgeçmek için Hatırlatmaya dön tuşuna basın.”
   Bu sırada ana ekranın sol tuşu **“Hatırlatmaya dön”** olur; tuş sayısı
   ve yerleri değişmez.
3. İkinci kutuyu okutun. Uygulama ilacın adını ve son kullanma tarihini
   söyler, ilacı listeye ekler ve Hatırlatma kur ekranını yeniden açar:
   “Majezik 100 miligram. Son kullanma tarihi Mart 2027. Listeye eklendi.
   Hatırlatma kur ekranı. 2 ilaç: Coraspin 100 miligram ve Majezik 100
   miligram. Saat: Sabah 09:00.” Ekranda ilaçlar numaralı yazılır.
4. İstediğiniz kadar tekrarlayın (en fazla 5 ilaç). Aynı ilaç ikinci kez
   okutulursa “Bu ilaç zaten listede.” denir. Yanlış kutu eklendiyse **Son
   ekleneni çıkar**.
5. Saati seçip **Kaydet**: “2 hatırlatma kuruldu. Her gün 20:00'de:
   Coraspin 100 miligram ve Majezik 100 miligram.” Listedeki bir ilacın o
   saatte zaten hatırlatması varsa ayrıca söylenir. Her ilaç için ayrı
   hatırlatma (ve ayrı bildirim) kurulur; Hatırlatmalarım'da ayrı satırlar
   olarak görünür, ayrı ayrı silinir ve not eklenir.

**Sesle:** ilk ilacı okuttuktan sonra Sesli komut ver'e basıp **“başka ilaç
ekle”** deyin, ikinci kutuyu okutun (mikrofon kendiliğinden açılmaz), sonra
yine Sesli komut ver'e basıp **“her gün akşam sekizde hatırlat”** deyin.
Onay sorusu bütün ilaçları sayar: “Coraspin 100 miligram ve Majezik 100
miligram için her gün akşam 20:00'de hatırlatma kurulsun mu?” Ya da birkaç
kutuyu art arda okutup **“okuttuğum ilaçların hepsi için akşam sekizde
hatırlat”** deyin (son 10 dakikada okutulanlar, en fazla 5).

### Sesle (isteğe bağlı)
“Sesli komut ver”e basıp **“her gün saat dokuzda hatırlat”** deyin.
1. Saat söylenmediyse uygulama sorar: “Saat kaçta hatırlatayım? Örneğin
   sabah dokuzda.”
2. Saati onaylatır: **“Coraspin 100 miligram için her gün sabah 09:00'da
   hatırlatma kurulsun mu?”** “Hayır, akşam dokuzda”
   derseniz yeni saati onaylatır.
3. Saat iki denemede anlaşılmazsa vazgeçer: “Saati anlayamadım, hatırlatma
   kurmadım.”

Bu sorular yalnızca siz sesli komutu başlattığınızda sorulur; ilaç
okutulduktan sonra uygulama artık **kendiliğinden** “Bu ilaç için hatırlatma
kurmak ister misiniz?” diye sormaz.

### Anlaşılan saat söyleyişleri
| Söylenen | Saat |
| --- | --- |
| “her gün saat dokuzda hatırlat” | 09:00 |
| “her gün sabah 9'da” | 09:00 |
| “akşam sekizde” | 20:00 |
| “saat dokuz buçukta” | 09:30 |
| “öğlen on ikide” | 12:00 |
| “gece on birde” | 23:00 |
| “dokuzu çeyrek geçe” / “dokuza çeyrek var” | 09:15 / 08:45 |
| “saat yedi otuzda”, “21:00”, “8.30'da” | 07:30, 21:00, 08:30 |
| “öğleden sonra üçte”, “gece ikide” | 15:00, 02:00 |

Sabah/akşam söylenmezse **sabah** kabul edilir ama onayda açıkça söylenir.
Aynı ilaç için aynı saatte ikinci hatırlatma kurulmaz.

### İzinler (ilk hatırlatmada)
- **Bildirim izni** (Android 13 ve üstü): neden gerektiği anlatılır, pencere
  açılır.
- **Alarmlar ve hatırlatıcılar izni** (Android 12 ve üstü): ayar ekranı açılır,
  hangi anahtarın açılacağı söylenir. Verilmezse hatırlatma yine kurulur ama
  “birkaç dakika gecikebilir” denir. Uygulamaya geri dönünce hatırlatmalar tam
  saate göre yeniden kurulur.

---

## 8. Bildirimler

- Her hatırlatma için **her gün aynı saatte** bildirim gelir (telefonun
  saatine göre; telefon Türkiye saatindeyse Europe/Istanbul).
- Bildirim ilaç adıyla konuşur: **“Saat 09:00. Coraspin 100 miligram alma
  zamanı.”** Hatırlatmanın notu varsa ilacın adından sonra olduğu gibi
  eklenir: “… alma zamanı. Notunuz: mavi kutudaki.”
- Bildirimde iki düğme vardır: **“Aldım”** ve **“Ertele (10 dakika)”**.
  Düğmedeki süre Ayarlar'da seçilen erteleme süresidir (5, 10 ya da 15
  dakika). Uygulama kapalıyken de çalışırlar.
- **“Aldım” denmezse** 10 dakika sonra **bir kez daha** hatırlatılır
  (“İlacınızı aldınız mı?”). Bu, Menü > Ayarlar > Hatırlatmalar'daki “10
  dakika sonra tekrar hatırlat” ile kapatılabilir (sesle: “tekrar
  hatırlatmayı kapat”).
- **“Aldım”** denince o günün bekleyen tekrarları iptal edilir. Saatten en
  fazla 1 saat önce “aldım” denirse o günün bildirimi de gelmez.
- **“Ertele”** seçilen süre kadar (varsayılan 10 dakika) sonra yeniden hatırlatır; o günün diğer tekrarları
  üst üste binmesin diye iptal edilir.
- Bildirime dokununca uygulama açılır, hatırlatmayı söyler (“Saat 09:00.
  Coraspin 100 miligram alma zamanı. Aldıysanız Aldım, ertelemek için
  Ertele düğmesine basın.”) ve ekranda büyük **“Aldım”** ve **“Ertele”**
  düğmelerini gösterir. **Mikrofonu açmaz.** Düğmelerden birine basınca
  ekran normale döner.
- **Telefon yeniden başlatılsa** da hatırlatmalar yeniden kurulur.
- Kutunun son kullanma tarihi yaklaştıysa ya da geçtiyse, bildirime
  dokununca hatırlatmadan sonra bu da söylenir.

---

## 9. Doğru ilaç kontrolü

Hatırlatma saatinde (saatin 1 saat öncesinden 2 saat sonrasına kadar ya da
bildirime dokunduktan sonraki 2 saat içinde) bir kutu okutulursa:
- doğru kutuysa: **“Evet, doğru ilaç.”**
- başka bir kutuysa: **“Dikkat, bu hatırlatılan ilaç değil. Şu an
  hatırlatılan: Coraspin 100 miligram.”**

O gün için **“Aldım”** denen hatırlatma artık beklenmez: sonra başka bir kutu
okutulursa yalnızca ilacın adı ve son kullanma tarihi söylenir, uyarı
çıkmaz. Hatırlatma silinmez, ertesi gün yine beklenir. Aynı anda birden fazla
bekleyen hatırlatma varsa okutulan kutu bunlardan herhangi biriyse “Evet,
doğru ilaç.” denir. Hatırlatmalarım listesinde bugün alınan hatırlatmanın
altında “Bugün alındı, saat 09:05” yazar ve okunur.

Karşılaştırma karekoddaki ürün numarasıyla (GTIN) yapılır.

---

## 10. “Bugün ilacımı aldım mı?”

İlacı iki kez almamak ya da unutmamak için uygulamaya sorabilirsiniz:
“bugün ilacımı aldım mı”, “ilacımı içtim mi”, “bugün neleri aldım”, “ilaç
geçmişim”. Uygulama bugünkü “aldım” kayıtlarını hatırlatmalarla
karşılaştırıp her ilaç için söyler:

> “Bugünkü kayıtlarınız. sabah 09:00 Coraspin 100 miligram: aldınız, saat
> 09:05'te. akşam 20:00 Majezik 100 miligram: saati henüz gelmedi.”

- Saati geçmiş ama kaydı olmayan ilaç için: “aldım kaydı yok.”
- Hatırlatma dışında söylenen “aldım”lar da sayılır: “Ayrıca bugün
  hatırlatma dışında 1 aldım kaydı var: saat 12:30'da.”
- Hiç kayıt yoksa: “Bugün için aldım kaydı yok.”
- Kayıtlar hem uygulamada “aldım” demekten hem de bildirimdeki “Aldım”
  düğmesinden gelir.
- Uygulama yalnızca kayıtları söyler; **ilacın alınıp alınmaması konusunda
  öneri vermez.**

---

## 11. Son kullanma tarihi yaklaşıyor uyarısı

- **Kutu okutulunca:** Tarihe 30 gün ya da daha az kaldıysa cümlenin sonunda
  “Dikkat, son kullanma tarihine 16 gün kaldı.” denir.
- **Hatırlatması kurulu ilaçlar için bildirim:** Hatırlatma kurulurken
  kutunun karekodundaki son kullanma tarihi saklanır. Bu tarihten **30 gün
  önce**, **7 gün önce** ve **tarih geçince (ertesi gün)** saat 10:00'da,
  uygulama kapalı olsa bile bildirim gelir: “Dikkat, Coraspin 100 miligram
  için kayıtlı kutunun son kullanma tarihine 30 gün kaldı (31 Mart 2027).
  Yeni kutu aldıysanız karekodunu okutun.” Bu bildirimler ayrı bir kanaldan
  (“Son kullanma uyarıları”) ve düğmesiz gelir; dokununca uyarı sesle okunur.
- **Yeni kutu:** Aynı ilacın yeni kutusu okutulunca saklanan tarih
  kendiliğinden yeni kutunun tarihiyle değişir ve uyarılar ona göre yeniden
  kurulur.
- **Ajanda okunurken** tarihi yaklaşan ya da geçen kutular için sonda uyarı
  söylenir.

---

## 12. Ajanda

- Hatırlatmalar telefonda kalıcı saklanır; uygulama kapanıp açılınca kaybolmaz.
- **“ajandamı oku”**: “2 hatırlatmanız var. sabah 09:00'da Coraspin 100
  miligram. akşam 20:00'de Majezik 100 miligram.”
- **Silme:** “dokuzdaki hatırlatmayı sil” → onay sorulur → silinir → 30
  saniye içinde “geri al” denirse (ya da ana ekranda “Hatırlatma kur”un
  yerinde çıkan **“Geri al”** tuşuna basılırsa) hatırlatma ve bildirimi
  yeniden kurulur.
  - “Dokuzdaki” hem 09:00'ı hem 21:00'ı kapsar; ikisi de varsa “sabah ya da
    akşam diyerek tekrar söyler misiniz?” diye sorar.
  - Aynı saatte birden fazla ilaç varsa (ör. 09:00'da Coraspin ve Majezik)
    ilaçların adını sayar ve “Hangisini silmek istiyorsunuz? İlacın adını
    söyleyin.” diye sorar; “Majezik” denince onu siler.
  - Saat söylenmezse ve tek hatırlatma varsa onu siler; birden fazlaysa hangisi
    olduğunu sorar.
- **“aldım”** kayıtları da saklanır (en son 500 kayıt).
- **Uzun listede önce özet:** 3 ya da daha fazla hatırlatma varsa önce
  “3 hatırlatmanız var, 1'i bekliyor.” denir (bekleyen: saati bugün geçmiş ve
  “Aldım” denmemiş). Ayrıntı “Hepsini oku” tuşuyla ya da sesle “hepsini oku”
  denince okunur. Daha kısa listeler hemen okunur.
- **Menü > Hatırlatmalarım** ekranında her hatırlatma tek büyük satırdır;
  ilacın uzun adı yerine kısa adını gösterir (“09:00  Coraspin 100
  miligram”). Not varsa satırda “Not: mavi kutudaki” yazar. TalkBack satırı
  “Her gün sabah saat 09:00, Coraspin 100 miligram. Notunuz: mavi
  kutudaki.” diye okur. Satıra basınca o hatırlatmanın ekranı açılır:
  büyük **“Sil”** (Evet/Hayır onayı, sonra 30 saniye “Geri al”) ve en altta
  **“Not ekle / Notu değiştir”**.
- Ajanda okunurken not da söylenir: “Sabah 09:00'da Coraspin 100 miligram.
  Notunuz: mavi kutudaki.”

---

## 13. TalkBack ve erişilebilirlik

- **Ses çakışması yok:** TalkBack açıksa uygulama kendi sesini kullanmaz, her
  şeyi TalkBack üzerinden söyler. TalkBack kapalıysa kendi Türkçe sesiyle
  konuşur. Bu karar tek bir yerde (`lib/duyurucu.dart`) verilir.
- TalkBack açılıp kapanınca uygulama konuşma yolunu kendisi değiştirir;
  bunu sesle anlatmaz (kendiliğinden konuşmaz).
- Her tuş TalkBack'te adıyla ve ne yaptığıyla okunur.
- “Ekrana iki kez dokununca dinle” ayarı açık olsa bile TalkBack açıkken
  ekranın her yerine iki kez dokunma çalışmaz (TalkBack bu hareketi kendisi
  kullanır). Bunun yerine kamera alanı ya da “Sesli komut ver” düğmesi
  kullanılır.
- TalkBack açıkken mikrofon, TalkBack'in sesi karışmasın diye kısa bir
  beklemeden sonra açılır.
- Ekran: siyah zemin, beyaz yazı, açık mavi büyük düğmeler (varsayılan tema
  “Siyah üzerine beyaz”). Ayarlar'dan “Siyah üzerine sarı” seçilebilir. Bütün
  renkler `lib/tema.dart` dosyasında toplanmıştır. Yazı/zemin kontrastı en
  az 7:1, düğme ve çerçeve kontrastı en az 3:1'dir (oranların tablosu
  README'de). Yazılar en az 22 punto, düğmeler en az 72 piksel
  yüksekliğindedir; telefonun yazı büyütme ayarı açıkken de ekran taşmaz.
  Her düğmenin TalkBack için ne yaptığını anlatan bir açıklaması vardır.
- Bilgi yalnızca renkle verilmez: uyarılarda simge ve “Uyarı:” yazısı,
  kullanılamayan düğmelerde “(kullanılamıyor)”, ayarlarda “Şu an: Açık /
  Kapalı” yazısı vardır.
- Durum yazısı kameranın hemen altında, kaydırılan listeden ayrı bir kutuda
  durur; alttaki liste ne kadar uzun olursa olsun kesilmez ya da kameranın
  arkasında kalmaz. Yazı çok büyütülmüşse ve cümle çok uzunsa kutunun
  içinde kaydırılır.
- Kamera alanı TalkBack'te tek bir açıklama olarak okunur: “Kamera açık.
  İlacın karekodunu ya da barkodunu telefonun arkasına doğru tutun.”
- Ekrandaki düğmelerle başlatılan onaylar (ör. “Sil”) her zaman ekranda
  büyük “Evet / Hayır” penceresiyle alınır (Hayır solda, Evet sağda);
  mikrofon açılmaz. Silme işlemleri 30 saniye geri alınabilir.
- Her ekran açılınca adını kısa bir cümleyle söyler (“Menü.”,
  “Hatırlatmalarım ekranı.”, “Ayarlar ekranı.”); bir alt ekrandan geri
  dönülünce de dönülen ekranın adı söylenir.
- Tuşlar her ekranda aynı yerdedir: sol üstte Geri (ana ekranda Menü), sağ
  üstte Yardım, ana işlem en altta. Bir ekranda en fazla dört büyük tuş
  vardır.
- Büyük tuşlar TalkBack'te tek parça okunur: adı, ne yaptığı ve (gerekirse)
  “kullanılamıyor”. Testlerde bütün ekranlar Flutter'ın “her tuşun adı var”
  ve “dokunma alanı en az 48 piksel” kurallarıyla denetlenir.

---

## 14. Ekrandaki düğmeler

Tuşlar her ekranda aynı yerdedir: **sol üst** Geri (ana ekranda Menü),
**sağ üst** Yardım, **ana işlem en altta** sabit. Bir ekranda en fazla dört
büyük tuş vardır.

| Ekran | Büyük tuşlar | En altta |
| --- | --- | --- |
| Ana ekran | Hatırlatma kur (bildirimden sonra Ertele, silmeden sonra 30 saniye Geri al), Aldım, Tekrar söyle | Sesli komut ver |
| Menü | Hatırlatmalarım, Bugün ilacımı aldım mı?, Feneri aç / kapat, Ayarlar | – |
| Hatırlatmalarım | Her hatırlatma tek satır-tuş; silmeden sonra en üstte Geri al | Hepsini oku |
| Hatırlatma | Sil | Not ekle / Notu değiştir |
| Not | Notu sesle söyle, Notu sil | Kaydet |
| Hatırlatma saati | Hazır saat, Daha erken, Daha geç | Kaydet |
| Ayarlar | Ses ve dokunma, Görünüm, Hatırlatmalar, İlk kullanım rehberi | – |
| İlk kullanım rehberi | Tekrar söyle | İleri / Bitir |

| Düğme | Ne yapar |
| --- | --- |
| **Kamerayı aç** | (Kamera kapalıyken kamera alanında) Kamera iznini ister ve kamerayı açar |
| **Hatırlatma kur** | Son okutulan ilaç için saat seçme ekranını açar |
| **Aldım** | İlacı aldığınızı kaydeder |
| **Ertele** | (Bildirime dokununca görünür) Seçilen süre (varsayılan 10 dakika) sonra yeniden hatırlatır |
| **Geri al** | (Silmeden sonra 30 saniye görünür) Silinen hatırlatmayı ya da notu geri getirir |
| **Tekrar söyle** | Son söylenen bilgiyi tekrar söyler |
| **Sesli komut ver** | Mikrofonu açar ve bir komut dinler (mikrofon yalnızca bununla açılır) |
| **Menü** | Hatırlatmalarım, Bugün ilacımı aldım mı?, Fener ve Ayarlar'ı açar |
| **Hatırlatmalarım** | Hatırlatma listesini açar; önce özet okunur |
| **Bugün ilacımı aldım mı?** | Bugünkü “aldım” kayıtlarını okur (uzun listede önce sayıları; bir dakika içinde ikinci basış ayrıntıyı) |
| **Feneri aç / Feneri kapat** | Telefonun ışığını açar / kapatır |
| **Yardım** | O ekrandaki tuşları ve yapılabilecekleri kısaca okur |
| **Ayarlar** | Ayarlar ekranını açar (bölüm 16) |
| Ses ayarlarını aç | (Türkçe ses yoksa görünür) Metin okuma ayarlarını açar |

Yazı boyutu çok büyükse ya da ekran küçükse ana ekrandaki tuşlar aynı sırayla
kaydırılabilir bir alana geçer; “Sesli komut ver” yine en sondadır.

---

## 16. Ayarlar, rehber, yardım, titreşim ve dokunarak dinle

### Ayarlar ekranı
Menü > **“Ayarlar”** ile açılır (sesle: “ayarları aç”). Üç gruptur: **Ses ve
dokunma**, **Görünüm**, **Hatırlatmalar**; her grupta en fazla dört büyük tuş
vardır. Değeri olan ayarlar tek tuştur ve değerini yazar (“Konuşma hızı:
Normal”); her basışta sonraki seçeneğe geçer. Açık/kapalı ayarlarda “Şu an:
Açık” yazar. Ayarlar telefonda saklanır; uygulama kapanıp açılınca korunur.
Hepsi sesle de değiştirilebilir (“daha yavaş konuş”, “yazıları büyüt”, “sarı
temaya geç”, “erteleme süresini 15 dakika yap”, “tekrar hatırlatmayı kapat”,
“titreşimi kapat”).

| Ayar | Seçenekler | Ne yapar |
| --- | --- | --- |
| Konuşma hızı | Yavaş / **Normal** / Hızlı | Normal, doğal konuşma hızıdır (ses motorunun hızının 1,1 katı); Yavaş 0,9, Hızlı 1,4 katı. Seçince o hızda örnek cümle söyler (“Konuşma hızı: Yavaş. Bu cümleyi yavaş hızda okuyorum.”). Uygulamanın bütün konuşmalarına uygulanır. TalkBack açıkken TalkBack kendi hızıyla okur. |
| Yazı boyutu | **Büyük** / Çok büyük | Çok büyük, yazıları 1,3 kat büyütür (telefonun kendi yazı boyutunun üzerine). Hiçbir yazı taşmaz ya da kesilmez; ekranlar kaydırılabilir. |
| Renk teması | **Siyah üzerine beyaz** / Siyah üzerine sarı | İkisinde de yazı/zemin kontrastı en az 7:1. |
| Erteleme süresi | 5 / **10** / 15 dakika | Uygulamadaki ve bildirimdeki “Ertele” bu süreyi kullanır; bildirim düğmesi “Ertele (15 dakika)” gibi süreyi yazar. |
| 10 dakika sonra tekrar hatırlat | **Açık** / Kapalı | “Aldım” denmezse 10 dakika sonra bir kez daha bildirim gelir. Kapatılınca kurulu tekrar bildirimleri silinir. |
| Titreşim | **Açık** / Kapalı | Kapalıyken uygulama hiç titreşmez. |
| Dokunarak dinle | **Açık** / Kapalı | Aşağıda. |
| Bip sesiyle yönlendirme | **Açık** / Kapalı | Bölüm 5. |
| Ekrana iki kez dokununca dinle | Açık / **Kapalı** | Bölüm 6. |

Ayarlar ekranındaki **“İlk kullanım rehberi”** tuşu rehberi yeniden açar.
(Kalın yazılanlar varsayılandır.)

### İlk kullanım rehberi
İlk açılışta beş kısa adım: **İlaç okutma, Hatırlatma kur, Aldım,
Hatırlatmalarım, Yardım.** Her adım büyük yazıyla gösterilir ve okunur
(“İlk kullanım rehberi. Adım 1, toplam 5. İlaç okutma. …”). Tuşlar: en altta
**İleri** (son adımda **Bitir**), ortada **Tekrar söyle**; rehberi sol
üstteki **Geri** kapatır. Bitince “Rehber bitti. İlaç Asistanı hazır.”,
kapatılınca “Rehber kapatıldı. Menüdeki Ayarlar ekranından tekrar
açabilirsiniz.” der. Bir daha kendiliğinden açılmaz. Uygulama ilk kez bir
bildirimle açılırsa önce hatırlatma okunur, rehber bir sonraki açılışa kalır.
Rehber soru sormaz, mikrofonu açmaz.

### Yardım tuşu
Her ekranın sağ üst köşesinde bir **“Yardım”** tuşu vardır. O ekrandaki
tuşları ve yapılabilecekleri kısaca okur. (Sesli “yardım” komutu da
çalışmaya devam eder.)

### Titreşim desenleri
Desenler tek bir dosyadadır (`lib/titresim.dart`):

| Durum | Titreşim |
| --- | --- |
| Kod okundu | Tek kısa (eskisi gibi) |
| Başarılı işlem: hatırlatma kaydedildi, “Aldım” kaydedildi, doğru ilaç | İki kısa |
| Uyarı: tarihi geçmiş, yanlış kutu, son kullanma tarihi yaklaşıyor, anlaşılamadı | Tek uzun |

Kod okununca önce kısa titreşim, ardından (varsa) sonucun deseni gelir.
Titreşim Ayarlar'da kapalıysa hiç titreşmez.

### Dokunarak dinle
Varsayılan olarak açıktır. **TalkBack kapalıyken** bir tuşa **bir kez**
dokununca tuş çalışmaz; adını ve ne yaptığını söyler: “Hatırlatma kur. Son
okutulan ilaç için saat seçip her gün hatırlatma kurar. Çalıştırmak için iki
kez dokunun.” Aynı tuşa **bir daha** dokununca (12 saniye içinde) çalışır.
Yeni bir tuşa dokununca önceki konuşma kesilir. Bütün ekranlardaki bütün
tuşlara uygulanır (Evet/Hayır onayı dahil).

- **TalkBack açıkken** bu mod kendiliğinden devre dışıdır; tuşlar TalkBack'in
  kendi yöntemiyle çalışır. TalkBack açılıp kapanınca uygulama bunu fark eder.
- Ayarlar'dan kapatılınca tuşlar tek dokunuşla çalışır.
- Mod açıkken ekranın boş yerine iki kez dokunmak dinlemeyi başlatmaz (iki kez
  dokunma tuşlar için kullanılır).
- Not ekranındaki yazı kutusuna dokununca klavye açılır (bu mod yazı kutusuna
  uygulanmaz).

---

## 15. Gizlilik ve internet

- İlaç listesi, yazı tanıma, hatırlatmalar ve ajanda **telefonun içinde**
  çalışır; bu bilgiler hiçbir yere gönderilmez.
- Konuşma tanıma telefonun konuşma tanıma hizmetini (genelde Google) kullanır;
  telefonda çevrimdışı Türkçe paketi yoksa internet gerekebilir.

---

## Bilinen sınırlar (gerçek telefonda denenmeli)

- **“Aldım mı?” sorusu:** Konuşma tanıma sondaki “mı”yı duymazsa cümle
  “aldım” sayılıp kayıt eklenebilir. Uygulama “Kaydedildi” diyeceği için
  fark edilir; yine de denenmeli.
- **Son kullanma tarihi en son okutulan kutudan gelir:** Evde aynı ilacın
  farklı tarihli iki kutusu varsa, en son hangisi okutulduysa onun tarihi
  saklanır.

- **Bip seyrek çalabilir:** Google'ın kod okuyucusu çoğu zaman yalnızca tam
  okuyabildiği kodları bildirir; “görüp okuyamadığı” kod durumu az oluşabilir.
- **TalkBack'in okuma süresi tahmin ediliyor:** TalkBack çok yavaş ayarlıysa
  mikrofon erken açılıp TalkBack'i duyabilir.
- **Kendiliğinden konuşan iki durum kaldı:** Kamera açıkken 10 saniye kod
  okunamazsa kutu yazısından tahmin denenir (eşleşme bulursa söyler), 15
  saniye kod bulunamazsa ipucu verilir. Bunlar mevcut özellik olarak
  korundu; mikrofonu açmazlar.
- **Kutu yazısından okuma:** Kamera bir an kapanıp açılır; karanlık ya da
  bulanık kutuda okunamayabilir; tahmin her zaman kesin değildir.
- **Bildirim düğmeleri uygulama kapalıyken:** “Aldım” ve “Ertele” bu durumda
  arka planda çalışacak şekilde yazıldı; telefonda denenmeli.
- **“09:00'da” okunuşu:** Telefonun ses motorunun saati nasıl okuyacağı
  denenmeli.
- **Yeni özellikler** (Ayarlar, rehber, not, titreşim desenleri, Yardım
  tuşları, dokunarak dinle) yalnızca otomatik testlerle denendi; gerçek
  telefonda denenmedi. Özellikle titreşim desenlerinin hissedilip ayırt
  edilmesi, konuşma hızlarının farkı ve dokunarak dinlenin TalkBack açılıp
  kapanınca doğru davranması telefonda denenmeli.
- **Uygulama boyutu:** Yayın APK'sı yaklaşık 98 MB (yazı tanıma modeli dahil).
- Yalnızca Android içindir; iOS ayarları yapılmadı.
