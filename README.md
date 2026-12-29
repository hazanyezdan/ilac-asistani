# İlaç Asistanı

Görme engelli kişiler için hazırlanmış, tamamen Türkçe bir Android uygulaması.

- Kamerayı ilaç kutusuna tutunca karekodu ya da barkodu okur, telefonu titretir
  ve **ilacın adını ve son kullanma tarihini sesli söyler**
  (“Coraspin 100 miligram. Son kullanma tarihi Mart 2027.”).
- Hatırlatma saatinde kutu okutulursa **doğru ilaç mı** diye kontrol eder.
- Karekod okunamazsa **kutunun yazısından** ilacı tahmin eder (“muhtemelen…”).
- **Kendiliğinden soru sormaz, mikrofonu kendiliğinden açmaz.** Her şey
  **büyük tuşlarla** yapılır; her ekranda en fazla dört büyük tuş vardır ve
  tuşlar her ekranda aynı yerde durur: sol üstte **Geri** (ana ekranda
  **Menü**), sağ üstte **Yardım**, ekranın ana işlemi **en altta**.
- Ana ekran: “Hatırlatma kur” (bildirimden sonra “Ertele”, silmeden sonra
  kısa süre “Geri al”), “Aldım”, “Tekrar söyle” ve en altta “Sesli komut
  ver”. Menü: “Hatırlatmalarım”, “Bugün ilacımı aldım mı?”, “Feneri aç”,
  “Ayarlar”.
- Her ekran açılınca **adını kısa bir cümleyle söyler** (“Menü.”,
  “Hatırlatmalarım ekranı.”).
- İlaç adı söylenen her yerde **dozu da söylenir** (“Coraspin 100
  miligram”, “… 50.000 ünite”).
- Hatırlatma saati **tuşlarla** seçilir: “Hazır saat” (Sabah 09:00, Öğle
  12:00, Akşam 20:00), “Daha erken” / “Daha geç” (15'er dakika).
- İsteyen **“Sesli komut ver”** düğmesine basıp sesle de komut verebilir
  (“her gün saat dokuzda hatırlat”). Mikrofon yalnızca bu düğmeyle açılır.
  Tuşla yapılan her işlem sesli komutla da yapılabilir.
- Her gün aynı saatte **bildirimle hatırlatır**; “Aldım” denmezse **10
  dakika sonra bir kez daha** hatırlatır (Ayarlar'dan kapatılabilir).
- Silme gibi geri alınamayan işlemlerden önce **onay ister**, sonra 30
  saniye **“Geri al”** imkânı verir.
- Uzun listelerde **önce özet** söyler (“3 hatırlatmanız var, 1'i
  bekliyor.”); ayrıntıyı “Hepsini oku” ile okur.
- **TalkBack açıksa** kendi sesiyle değil **TalkBack üzerinden** konuşur;
  iki ses üst üste binmez.
- Kod kamerada görünüp okunamadığında **park sensörü gibi bip** sesleriyle
  yönlendirir; kod bulunamazsa “Kutuyu biraz uzaklaştırın”, sonra “Kutuyu
  çevirin, kod diğer yüzde olabilir” der.
- Telefonda **Türkçe ses yoksa** bunu büyük yazıyla gösterir ve nasıl
  yükleneceğini yazar.
- **Ayarlar** üç gruptur: Ses ve dokunma (konuşma hızı, dokunarak dinle,
  iki kez dokununca dinle, bip), Görünüm (yazı boyutu, renk teması),
  Hatırlatmalar (erteleme süresi, 10 dakika sonra tekrar hatırlat, titreşim).
- İlk açılışta 5 adımlık **ilk kullanım rehberi**; her ekranda büyük
  **“Yardım”** tuşu.
- Hatırlatmaya **kişisel not** eklenebilir (“Notunuz: mavi kutudaki.”).
- **Dokunarak dinle:** TalkBack kapalıyken bir tuşa bir kez dokununca tuşun
  adını söyler, iki kez dokununca çalıştırır. TalkBack açıkken kendiliğinden
  devre dışı kalır.
- Başarıda iki kısa, uyarıda tek uzun **titreşim**.

Tüm özelliklerin ayrıntılı listesi: **[OZELLIKLER.md](OZELLIKLER.md)**

## Nasıl çalıştırılır?

1. Bilgisayara [Flutter](https://docs.flutter.dev/get-started/install) ve
   Android Studio (Android SDK) kurun.
2. Android telefonda **Geliştirici seçenekleri** → **USB hata ayıklama**
   özelliğini açın ve telefonu USB kablosuyla bilgisayara bağlayın.
3. Bu klasörde bir terminal açıp şunları çalıştırın:

   ```bash
   flutter pub get      # gerekli paketleri indirir
   flutter run          # uygulamayı telefona kurar ve açar
   ```

   Telefona kurulabilir bir APK dosyası almak için:

   ```bash
   flutter build apk --release
   # dosya: build/app/outputs/flutter-apk/app-release.apk
   ```

4. Telefonda şunlar olmalı:
   - **Türkçe metin okuma sesi:** Ayarlar > Metin okuma > Google > Ses
     verilerini yükle > Türkçe. (Yoksa uygulama bunu ekranda büyük yazıyla
     gösterir; “Ses ayarlarını aç” düğmesi sizi oraya götürür.)
   - **Türkçe konuşma tanıma:** Google uygulaması yüklü ve güncel olmalı.
     İnternetsiz kullanmak için Google ayarlarından Türkçe çevrimdışı konuşma
     tanıma paketini indirebilirsiniz.

Kontroller için:

```bash
flutter analyze   # kodda hata/uyarı var mı bakar
flutter test      # birim testleri ve ekran/tuş testleri
```

## Uygulama nasıl kullanılır?

### Ekrandaki tuşlar

Tuşlar her ekranda aynı yerdedir: **sol üst köşe** Geri (ana ekranda Menü),
**sağ üst köşe** Yardım, ekranın **ana işlemi en altta** sabit durur. Bir
ekranda en fazla dört büyük tuş vardır.

**Ana ekran**

| Tuş | Ne yapar |
| --- | --- |
| **Menü** (sol üst) | Menüyü açar (aşağıda). |
| **Yardım** (sağ üst) | O ekrandaki tuşları ve yapılabilecekleri kısaca okur. Her ekranda aynı köşededir. |
| **Kamerayı aç** | Kamera kapalıysa kamera alanında durur. Basınca kamera iznini ister ve kamerayı açar. İzin daha önce verildiyse kamera açılışta kendiliğinden açılır ve bu tuş görünmez. |
| **Hatırlatma kur** | Son okutulan ilaç için Hatırlatma kur ekranını açar (saat seçme ve “Başka ilaç ekle” orada). Hiç ilaç okutulmadıysa “Önce ilacın karekodunu okutun.” der. Bu tuşun yerinde, bir bildirime dokunduğunuzda **Ertele**, bir şey sildikten sonra 30 saniye **Geri al** durur. |
| **Aldım** | İlacı aldığınızı kaydeder, o günün bekleyen tekrar hatırlatmasını iptal eder. Listede “Bugün alındı, saat 09:05” yazar. |
| **Tekrar söyle** | Son söylenen cümleyi yeniden okur. |
| **Sesli komut ver** (en altta) | Mikrofonu açar ve bir komut dinler. İlk basışta mikrofon izni istenir. Mikrofon yalnızca bu tuşla açılır. |

**Menü:** Hatırlatmalarım, Bugün ilacımı aldım mı? (uzun listede önce
sayıları söyler; bir dakika içinde ikinci basış ayrıntıyı okur), Feneri aç /
kapat, Ayarlar.

**Hatırlatmalarım:** önce özet söylenir (3'ten az hatırlatma varsa hepsi
hemen okunur). Her hatırlatma tek büyük bir satırdır (“09:00  Coraspin 100
miligram”); basınca o hatırlatmanın ekranı açılır. En alttaki **Hepsini
oku** bütün listeyi okur. Silmeden sonra en üstte **Geri al** çıkar.

**Hatırlatma ekranı:** saat, ilaç ve doz, not. **Sil** (önce “Evet / Hayır”
onayı, sonra 30 saniye Geri al) ve en altta **Not ekle / Notu değiştir**.

Her tuş TalkBack'te adıyla ve ne yaptığıyla, tek parça okunur.

**Dokunarak dinle** (varsayılan açık): TalkBack kapalıyken bir tuşa bir kez
dokununca tuş çalışmaz, adını ve ne yaptığını söyler (“Hatırlatma kur. Son
okutulan ilaç için saat seçip her gün hatırlatma kurar. Çalıştırmak için iki
kez dokunun.”); aynı tuşa bir kez daha dokununca çalışır. TalkBack açıkken
kendiliğinden devre dışı kalır; TalkBack'in kendi “bir dokun: dinle, iki
kez dokun: çalıştır” hareketleri geçerlidir. Ayarlar'dan kapatılabilir.

### Ayarlar

Menü > Ayarlar üç gruptur; her grupta en fazla dört büyük tuş vardır. Değeri
olan ayarlar tek tuştur, her basışta sonraki seçeneğe geçer (“Konuşma hızı:
Normal” → “Konuşma hızı: Hızlı”).

| Grup | Ayar | Seçenekler (kalın: varsayılan) |
| --- | --- | --- |
| Ses ve dokunma | Konuşma hızı | Yavaş / **Normal** / Hızlı (seçince örnek cümle okunur) |
| Ses ve dokunma | Dokunarak dinle | **Açık** / Kapalı |
| Ses ve dokunma | Ekrana iki kez dokununca dinle | Açık / **Kapalı** |
| Ses ve dokunma | Bip sesiyle yönlendirme | **Açık** / Kapalı |
| Görünüm | Yazı boyutu | **Büyük** / Çok büyük |
| Görünüm | Renk teması | **Siyah üzerine beyaz** / Siyah üzerine sarı |
| Hatırlatmalar | Erteleme süresi | 5 / **10** / 15 dakika (bildirim düğmesi “Ertele (15 dakika)” gibi süreyi yazar) |
| Hatırlatmalar | 10 dakika sonra tekrar hatırlat | **Açık** / Kapalı |
| Hatırlatmalar | Titreşim | **Açık** / Kapalı |

Ayarlar ekranındaki “İlk kullanım rehberi” tuşu rehberi yeniden açar. Ayarlar
telefonda saklanır. Hepsi sesle de değiştirilebilir (“daha yavaş konuş”,
“tekrar hatırlatmayı kapat”, “titreşimi kapat”).

Telefonun yazı boyutu çok büyükse (ya da ekran küçükse) ana ekrandaki tuşlar
aynı sırayla kaydırılabilir bir alana geçer; “Sesli komut ver” yine en
sondadır.

### İlk açılış

1. İlk açılışta **ilk kullanım rehberi** açılır: 5 kısa adım (İlaç okutma,
   Hatırlatma kur, Aldım, Hatırlatmalarım, Yardım), her biri büyük yazıyla
   gösterilir ve okunur. En altta **İleri** (son adımda **Bitir**), ortada
   **Tekrar söyle**; sol üstteki **Geri** rehberi kapatır. Bitince ya da
   kapatılınca bir daha kendiliğinden açılmaz (Menü > Ayarlar'dan tekrar
   açılabilir). Sonraki açılışlarda uygulama yalnızca **“İlaç
   Asistanı hazır.”** der. Soru sormaz, izin istemez, mikrofonu açmaz.
2. Kamera izni daha önce verildiyse kamera hemen açılır. Verilmediyse ekranın
   üstünde büyük bir **“Kamerayı aç”** düğmesi durur; basınca Android'in izin
   penceresi açılır (“Uygulamayı kullanırken izin ver”e dokunun).
3. Mikrofon izni ancak **“Sesli komut ver”** düğmesine ilk kez bastığınızda
   istenir.
4. İzin verilmezse, ayarlardan nasıl açılacağı söylenir; kamera izni kalıcı
   olarak reddedilmişse telefon ayarları açılır.

### İlaç okutma ve hatırlatma kurma

1. “Kamerayı aç”a basın (kamera kapalıysa), ilaç kutusunu telefonun arka
   kamerasına yavaşça yaklaştırın.
2. Kod okununca telefon **kısa titrer** (doğru ilaçsa ardından iki kısa,
   tarihi geçmiş / yaklaşmış ya da yanlış kutuysa tek uzun titreşim) ve ilacın **adını** ve **son kullanma
   tarihini** söyler. Tarih geçmişse önce “Dikkat!” uyarısı gelir. Bundan
   sonra uygulama **soru sormaz** ve **mikrofonu açmaz**.
3. Hatırlatma kurmak için **“Hatırlatma kur”** düğmesine basın. Hatırlatma
   kur ekranı açılır: ilaç ve saat büyük yazıyla durur; tuşlar **Saat**,
   **Başka ilaç ekle** ve en altta **Kaydet**.
   - **Başka ilaç ekle:** aynı saatte alınan başka bir ilacın kutusunu
     okutup listeye eklersiniz; Kaydet hepsine aynı saatte hatırlatma kurar
     (“2 hatırlatma kuruldu. Her gün 20:00'de: Coraspin 100 miligram ve
     Majezik 100 miligram.”). Bu tuş ana ekranda yoktur, yalnızca bu
     ekrandadır. Sesle: “başka ilaç ekle”.
   - **Saat** tuşu saat seçme ekranını açar (seçip **Tamam**):
   - Seçili saat ekranın üstünde **büyük rakamlarla** ve altında “sabah /
     öğlen / akşam / gece” yazısıyla durur; her değişiklikte sesli okunur
     (“Akşam 20:00”).
   - **Hazır saat:** her basışta sıradaki hazır saate geçer: Sabah 09:00,
     Öğle 12:00, Akşam 20:00.
   - **Daha erken / Daha geç:** saati 15'er dakika değiştirir.
   - Hatırlatma kur ekranındaki **Kaydet** hatırlatmayı kurar: “Hatırlatma
     kuruldu. Her gün 20:00'de.” Sol üstteki **Geri** (ya da telefonun geri
     tuşu) kurmadan döner.
   - **Not:** kurulan hatırlatmanın ekranından (Menü > Hatırlatmalarım >
     hatırlatma > Not ekle) ya da sesle (“dokuzdaki hatırlatmaya not ekle”)
     eklenir. Klavyeyle yazılır ya da “Notu sesle söyle”ye basıp söylenir.
     Not, hatırlatma okunurken ilacın adından sonra olduğu gibi söylenir:
     “Saat 09:00. Coraspin 100 miligram alma zamanı. Notunuz: mavi
     kutudaki.” Uygulama nota bir şey eklemez.
4. İlk hatırlatmada **bildirim izni** (Android 13+) ve **alarmlar ve
   hatırlatıcılar izni** (Android 12+) neden gerektiği söylenerek istenir.
5. Sesle kurmak isterseniz: “Sesli komut ver”e basıp **“her gün sabah
   dokuzda hatırlat”** deyin. Saati söylemezseniz uygulama saati sorar ve
   onay ister; bu sorular yalnızca siz sesli komutu başlattığınızda sorulur.

### Bildirim geldiğinde

- Bildirimde **“Aldım”** ve **“Ertele (10 dakika)”** düğmeleri vardır
  (süre Ayarlar'da seçilen erteleme süresidir).
- “Aldım”a basılmazsa **10 dakika sonra bir kez daha** hatırlatılır (“İlacınızı
  aldınız mı?”). Menü > Ayarlar > Hatırlatmalar'daki “10 dakika sonra tekrar
  hatırlat” ile kapatılabilir. “Aldım” denince o günün tekrarı iptal edilir.
- “Ertele” seçilen süre kadar (varsayılan 10 dakika) sonra yeniden hatırlatır.
- Hatırlatmanın notu varsa bildirimde ilacın adından sonra yazar.
- Bildirime dokunursanız uygulama açılır, **“Saat 09:00. Coraspin 100
  miligram alma zamanı.”** der ve ekranda büyük **“Aldım”** ve **“Ertele”**
  düğmelerini gösterir. **Mikrofonu açmaz**; düğmeye basmanız beklenir.
- Telefon yeniden başlatılsa da hatırlatmalar yeniden kurulur.

### Sesli komutlar (isteğe bağlı)

Mikrofon **yalnızca “Sesli komut ver” düğmesine bastığınızda** açılır.
Düğmeye basın ve şunlardan birini söyleyin:

| Söyleyin | Ne olur |
| --- | --- |
| “tekrar söyle” | Son söylenen bilgiyi yeniden söyler |
| “feneri aç” / “feneri kapat” | Telefonun ışığını açar / kapatır |
| “ajandamı oku” | Kurulu hatırlatmaları saat sırasıyla okur |
| “dokuzdaki hatırlatmayı sil” | Onay alarak o saatteki hatırlatmayı siler |
| “aldım” | İlacı aldığınızı kaydeder, bekleyen tekrarları iptal eder |
| “bugün ilacımı aldım mı” | Bugünkü “aldım” kayıtlarını hatırlatmalarla birlikte söyler |
| “ertele” | Şu anki hatırlatmayı 10 dakika erteler |
| “her gün saat dokuzda hatırlat” | Son okutulan ilaç için hatırlatma kurar |
| “kamera izni” | Kamera iznini ister / kamerayı açar |
| “yardım” | Komutları sayar |
| “sus” | Uygulamayı susturur |
| “bip sesini kapat” / “bip sesini aç” | Bip ile yönlendirmeyi kapatır / açar (ayar kalıcıdır) |

Uygulama konuşurken mikrofon **açık tutulmaz**; eski “sözünü kesme”
özelliği kaldırıldı. Konuşmayı kesmek için “Sesli komut ver” düğmesine
basabilirsiniz (uygulama susar ve hemen dinlemeye başlar).

**Ekrana iki kez dokununca dinleme** varsayılan olarak **kapalıdır**. Ekrandaki
**“Ekrana iki kez dokununca dinle”** ayarından açılabilir; açıkken ekranın
herhangi bir yerine iki kez dokunmak “Sesli komut ver” gibi çalışır.

### Son kullanma tarihi yaklaşıyor uyarısı

- Kutu okutulunca tarihe 30 gün ya da daha az kaldıysa: “Dikkat, son
  kullanma tarihine 16 gün kaldı.”
- Hatırlatması kurulu ilacın kutusundaki tarih saklanır; tarihten 30 ve 7 gün
  önce ve tarih geçince saat 10:00'da (uygulama kapalı olsa da) bildirim
  gelir. Aynı ilacın yeni kutusu okutulunca tarih kendiliğinden güncellenir.

### İlacın adı ve doğru ilaç kontrolü

- Karekoddaki ürün numarası (GTIN) uygulamanın içindeki ilaç listesiyle
  eşleştirilir ve ilacın **kısa adı** söylenir: “Coraspin 100 miligram. Son
  kullanma tarihi Mart 2027.” (Paket bilgisi, ör. “30 enterik kaplı tablet”,
  söylenmez.)
- Listede yoksa: “İlaç karekodu okundu ama ilacın adı listede yok.” ve son
  kullanma tarihi söylenir.
- Hatırlatmalar, bildirimler ve ajanda ilaç adıyla konuşur:
  “Saat 09:00. Coraspin 100 miligram alma zamanı.”
- **Hatırlatma saatinde** (saatin 1 saat öncesinden 2 saat sonrasına kadar ya
  da bildirime dokunduktan sonraki 2 saat içinde) bir kutu okutulursa:
  - doğru kutuysa **“Evet, doğru ilaç.”**
  - başka bir kutuysa **“Dikkat, bu hatırlatılan ilaç değil. Şu an
    hatırlatılan: Coraspin 100 miligram.”**

### Karekod okunamazsa: kutunun yazısından tahmin

- Kamera açıkken **10 saniye** boyunca hiçbir kod okunamazsa uygulama
  tarayıcıyı bir an durdurur, kutunun fotoğrafını çeker ve üzerindeki yazıyı
  **telefonun içinde, internetsiz** okur (`google_mlkit_text_recognition`).
- Okunan yazıyı ilaç listesindeki marka adlarıyla karşılaştırır; yazı tanıma
  hatalarına (ör. “0” yerine “O”, bir harf eksik) biraz tolerans gösterir.
  Kutuda doz yazıyorsa (“100 mg”) o dozdaki ürünü seçer.
- Bir eşleşme bulursa **mutlaka “muhtemelen” diyerek** söyler: “Kutunun
  yazısından: muhtemelen Coraspin 100 miligram. Kesin değil, mümkünse
  karekodu okutun.” Kutuda yalnızca marka okunabildiyse doz uydurulmaz:
  “… muhtemelen Coraspin; miligram bilgisi okunamadı. …”
- Emin olamazsa (hiç ya da iki farklı eşit aday) **hiçbir şey söylemez**.
- Bu tahmin ile hatırlatma kurulmaz ve doğru ilaç kontrolü yapılmaz; bunlar
  için karekod gerekir. Uygulama **hiçbir zaman doz önerisi ya da tıbbi
  tavsiye vermez**, yalnızca ürünün adını söyler.
- En fazla iki kez denenir (10. ve 30. saniyede); bir kod okununca sayaç
  baştan başlar.

### Bip sesiyle yönlendirme

- Kamera bir kod görüp henüz okuyamadığında kısa **bip** sesleri çalar.
  Kod **ekranın ortasına** ve **kameraya yaklaştıkça** bipler hızlanır
  (park sensörü gibi). Kod okununca bip durur.
- Uygulama konuşurken ya da sizi dinlerken bip çalmaz.
- **15 saniye** boyunca hiç kod bulunamazsa: “Kod bulunamadı. Kutuyu biraz
  uzaklaştırın.” der. Kod hâlâ bulunamazsa 30 saniye sonra “Kutuyu çevirin,
  kod diğer yüzde olabilir.” der, sonra bir kod görene kadar susar.
- “bip sesini kapat” / “bip sesini aç” diyerek ya da Menü > Ayarlar > Ses ve
  dokunma'daki **“Bip sesiyle yönlendirme”** anahtarıyla açıp
  kapatabilirsiniz.

### TalkBack ile kullanım

- **TalkBack açıksa** uygulama kendi sesini (flutter_tts) kullanmaz; her şeyi
  TalkBack'e duyurur. Böylece iki ses aynı anda konuşmaz. TalkBack açılıp
  kapanınca uygulama bunu fark eder ve sesli haber verir.
- Her tuş TalkBack'te adıyla ve ne yaptığıyla okunur (ör. “Hatırlatma kur,
  düğme. Son okutulan ilaç için saat seçip her gün hatırlatma kurar”). Saat
  seçme ekranındaki + / – düğmeleri “Saati bir artır”, “Dakikayı 5 azalt”
  diye okunur; seçili saat değişince TalkBack yeni saati duyurur.
- TalkBack açılıp kapanınca uygulama konuşma yolunu kendisi değiştirir ama
  bunu sesli anlatmaz (kendiliğinden konuşmaz).
- **“Dokunarak dinle”** TalkBack açıkken kendiliğinden devre dışı kalır;
  tuşlar TalkBack'in kendi yöntemiyle (bir kez dokun: oku, iki kez dokun:
  çalıştır) kullanılır. TalkBack açıkken uygulamanın konuşma hızı ayarı
  yerine TalkBack'in kendi hızı geçerlidir.
- “Ekrana iki kez dokununca dinle” ayarı açıkken bile, TalkBack açıksa
  ekranın her yerine iki kez dokunma çalışmaz (TalkBack bu hareketi kendisi
  kullanır). Bu durumda kamera alanına dokunup iki kez dokunabilir ya da
  “Sesli komut ver” düğmesini kullanabilirsiniz.
- TalkBack açıkken dinleme, TalkBack'in kendi sesi mikrofona karışmasın diye
  kısa bir beklemeden sonra başlar.

### Ekran

Ana ekran yukarıdan aşağıya:

0. **Üst çubuk:** sol üstte **Menü**, ortada uygulamanın adı, sağ üstte
   **Yardım**. Diğer ekranlarda sol üstte **Geri** durur.
1. **Kamera alanı:** kamera açıkken ekran yüksekliğinin sabit %25'ini kaplar
   ve kendi alanının dışına taşmaz. Kamera kapalıyken burada yalnızca büyük
   **“Kamerayı aç”** düğmesi durur.
2. **Durum kutusu** (kameranın hemen altında): uygulamanın son söylediği
   cümle burada büyük yazıyla durur. Kutu yazının boyu kadar uzar; yazı
   boyutu çok büyütülmüşse ve cümle çok uzunsa kutunun kendi içinde
   kaydırılır.
3. **Büyük tuşlar:** “Hatırlatma kur” (ya da “Ertele” / “Geri al”) ve
   “Aldım” yan yana, altında “Tekrar söyle”.
4. **En altta:** “Sesli komut ver”.

Hatırlatmalar Menü > Hatırlatmalarım ekranındadır. Listede ilacın uzun adı
yerine kısa, okunur adı görünür (“09:00  Coraspin 100 miligram”). TalkBack
satırı “Her gün sabah saat 09:00, Coraspin 100 miligram” diye okur.

#### Renkler ve okunabilirlik

Bütün renkler ve yazı boyutları tek bir dosyada, `lib/tema.dart` içinde
toplanmıştır. İki renk teması vardır: **“Siyah üzerine beyaz”** (varsayılan)
ve **“Siyah üzerine sarı”**; Ayarlar ekranından seçilir. Kurallar:

- Yazı ile arka planı arasındaki kontrast **en az 7:1** (WCAG AAA),
  düğme ve çerçevelerin arka plana kontrastı **en az 3:1**.
- Bilgi **hiçbir zaman yalnızca renkle verilmez**: uyarılarda simge ve
  “Uyarı:” yazısı, kullanılamayan düğmelerde “(kullanılamıyor)” yazısı,
  açık/kapalı ayarlarında “Şu an: Açık / Kapalı” yazısı vardır.
- Yazılar **en az 22 punto**, düğmeler **en az 72 piksel** yüksekliğindedir.
  Düğme yazıları sığmazsa alt satıra geçer; telefonun yazı büyütme ayarı
  açıkken de ekran taşmaz (testlerde 1×, 1,5× ve 2× yazı boyutuyla
  denetlenir). Ayarlar'daki **“Çok büyük”** yazı boyutu yazıları ayrıca 1,3
  kat büyütür; bu durumda da taşma olmadığı denetlenir.

| Renk | Siyah üzerine beyaz (varsayılan) | Siyah üzerine sarı | Nerede |
| --- | --- | --- | --- |
| Zemin | `#000000` | `#000000` | Ekranın arka planı |
| Kart | `#1B232C` | `#161616` | Durum kutusu, hatırlatma satırları, uyarı kutusu |
| Yazı | `#FFFFFF` | `#FFE14D` | Ana yazılar |
| İkincil yazı | `#D5DEE7` | `#FFF0A8` | Açıklamalar |
| Vurgu | `#8CD2FF` | `#FFD60A` | Ana düğmelerin zemini, çerçeveler |
| Vurgu üstü yazı | `#06121C` | `#000000` | Ana düğmelerin yazısı ve simgesi |
| Uyarı | `#FFCF5C` | `#FFFFFF` | Uyarı ve başlıklar |
| Pasif çerçeve | `#8A98A6` | `#9A9A9A` | Kullanılamayan düğmenin çerçevesi |
| Kamera zemini | `#000000` | `#000000` | Kamera kapalıyken kamera alanı |

Kullanılan renk çiftlerinin kontrast oranları (WCAG formülüyle hesaplandı;
`test/tema_test.dart` ve `test/yeni_ozellikler_test.dart` iki temanın her
çiftini otomatik olarak denetler):

| Renk çifti | Siyah üzerine beyaz | Siyah üzerine sarı | Gereken |
| --- | --- | --- | --- |
| Yazı / zemin | `#FFFFFF` / `#000000` **21.00:1** | `#FFE14D` / `#000000` **16.13:1** | 7:1 |
| İkincil yazı / zemin | `#D5DEE7` / `#000000` **15.43:1** | `#FFF0A8` / `#000000` **18.28:1** | 7:1 |
| Yazı / kart | `#FFFFFF` / `#1B232C` **15.87:1** | `#FFE14D` / `#161616` **13.90:1** | 7:1 |
| İkincil yazı / kart (kullanılamayan düğme yazısı da) | `#D5DEE7` / `#1B232C` **11.66:1** | `#FFF0A8` / `#161616` **15.75:1** | 7:1 |
| Ana düğme yazısı / ana düğme | `#06121C` / `#8CD2FF` **11.50:1** | `#000000` / `#FFD60A` **14.88:1** | 7:1 |
| Uyarı yazısı / zemin | `#FFCF5C` / `#000000` **14.33:1** | `#FFFFFF` / `#000000` **21.00:1** | 7:1 |
| Uyarı yazısı / kart | `#FFCF5C` / `#1B232C` **10.83:1** | `#FFFFFF` / `#161616` **18.10:1** | 7:1 |
| Yazı / kamera alanı | `#FFFFFF` / `#000000` **21.00:1** | `#FFE14D` / `#000000` **16.13:1** | 7:1 |
| Ana düğme / zemin | `#8CD2FF` / `#000000` **12.78:1** | `#FFD60A` / `#000000` **14.88:1** | 3:1 |
| Çerçeve / kart | `#8CD2FF` / `#1B232C` **9.66:1** | `#FFD60A` / `#161616` **12.82:1** | 3:1 |
| Pasif düğme çerçevesi / zemin | `#8A98A6` / `#000000` **7.12:1** | `#9A9A9A` / `#000000` **7.46:1** | 3:1 |

## Kod ne yapıyor? (basitçe)

| Dosya | Ne işe yarar |
| --- | --- |
| `lib/tema.dart` | İki renk teması, yazı boyutları, tema ve kontrast oranı hesabı. |
| `lib/main.dart` | Ana ekran ve tuşlar: izinler, karekod okuma, hatırlatma kurma, silme, aldım/ertele, sesli komutlar. |
| `lib/saat_secici.dart` | Hatırlatma saatini tuşlarla seçme ekranı (hazır saatler, + / –, Kaydet). |
| `lib/dugmeler.dart` | Büyük düğme, seçenek düğmesi, Yardım tuşu, simgeli yazı ve açık/kapalı ayar bileşenleri. |
| `lib/ses.dart` | Dinleme (`speech_to_text`, `tr_TR`) ve Türkçe ses kontrolü. Konuşmayı `Duyurucu` üzerinden yapar; konuşurken mikrofonu açmaz. |
| `lib/duyurucu.dart` | **Tek karar noktası:** TalkBack açıksa duyuruyu TalkBack'e (`SemanticsService`), kapalıysa `flutter_tts`'e verir. |
| `lib/bip.dart` | Bip aralığını kodun konumuna ve büyüklüğüne göre hesaplar; 15 saniye ipucu zamanlaması. |
| `lib/ayarlar.dart` | Bütün ayarları saklar (`AyarlarModeli`): konuşma hızı, yazı boyutu, renk teması, erteleme süresi, titreşim, dokunarak dinle, rehber, bip, iki kez dokunma. |
| `lib/is_yoneticisi.dart` | Uygulamanın durumunu (tarıyor, konuşuyor, dinliyor, soru bekliyor, ekran açık) ve süren işi tek yerden yönetir: aynı anda tek iş; tuşa basılınca süren konuşma/dinleme kesilir, ekran açıkken istek sıraya girer. |
| `lib/hata_yakalayici.dart` | Yakalanmamış hataları (`runZonedGuarded`, `FlutterError.onError`) yakalar; kırmızı ekran yerine “Bir sorun oldu, tekrar deneyin.” der. |
| `lib/ayarlar_sayfasi.dart` | Ayarlar ekranı. |
| `lib/rehber.dart` | İlk kullanım rehberi ekranı. |
| `lib/yardim.dart` | Yardım tuşlarının ve rehber adımlarının metinleri. |
| `lib/not_sayfasi.dart` | Hatırlatmaya not ekleme ekranı (klavye ya da “Notu sesle söyle”). |
| `lib/titresim.dart` | Titreşim desenleri (kod okundu, başarı, uyarı) ve titreşim ayarına uyma. |
| `lib/dokunarak_dinle.dart` | “Dokunarak dinle”: tek dokunuşta tuşun adını söyleme, ikinci dokunuşta çalıştırma; TalkBack açıkken devre dışı. |
| `lib/cihaz.dart` + `MainActivity.kt` | Android'e özel: bip sesini çalar (`ToneGenerator`), ses ayarlarını açar. |
| `lib/saat_ayristir.dart` | Söylenen cümleden saati bulan saf Dart fonksiyonu (`saatiAyikla`). |
| `lib/komutlar.dart` | Cümleden komutu (“feneri aç”, “aldım”…) ve evet/hayır cevabını anlayan kod. |
| `lib/ajanda.dart` | Hatırlatma listesi: ekleme, silme, saate göre bulma, sesli okuma metni; `shared_preferences` ile kalıcı saklama. |
| `lib/hatirlatma_servisi.dart` | Günlük bildirimleri kurar (`flutter_local_notifications`, `timezone`, telefonun saat dilimi), “Aldım/Ertele” düğmelerini işler. |
| `lib/zamanlama.dart` | Bildirimin ne zaman çalacağını hesaplayan saf Dart fonksiyonları. |
| `lib/ilac_veritabani.dart` | Barkoddan ilaç adını bulur; kısa ve sesli okunacak ad (“CORASPIN 100 MG 30 ENTERIK…” → “Coraspin 100 miligram”); marka indeksi. |
| `lib/yazi_eslestirme.dart` | Kutu yazısını (OCR metni) ilaç listesindeki markalarla eşleştiren saf Dart kodu. |
| `lib/yazi_okuyucu.dart` | Fotoğraf çekip yazıyı cihaz üzerinde okur (`camera`, `google_mlkit_text_recognition`). |
| `lib/karekod.dart` | İlaç karekodunu çözer, son kullanma tarihini Türkçe cümleye çevirir. |
| `lib/turkce.dart` | Türkçe küçük harf, kelimelere bölme, “09:00'da / 20:00'de” ekleri. |
| `assets/ilaclar.tsv` | ~18 bin ilacın barkodu ve adı (TİTCK listesinden). |
| `tool/ilac_listesi_guncelle.py` | İlaç listesini güncellemek için betik. |
| `test/` | Birim testleri; `test/ekran_test.dart` ekran düzenini, yazı büyütmeyi, tuşları ve uygulamanın kendiliğinden soru sormadığını / mikrofonu açmadığını, `test/tema_test.dart` renk kontrastlarını, `test/yeni_ozellikler_test.dart` ayarları, titreşim desenlerini, dokunarak dinleyi ve notları denetler. `test/senaryolar/` uçtan uca senaryolar (a–l) ve konuşma dökümleri; sonuçlar `TEST_RAPORU.md`'de. |

### Saat nasıl anlaşılıyor?

`saatiAyikla` cümleyi kelimelere böler, “dokuzda”, “on birde”, “9'da”,
“21:00” gibi sayıları bulur; “buçuk” (30 dakika), “çeyrek geçe/var” gibi
dakikaları ekler. “akşam”, “gece”, “öğlen” sözlerine göre saati 12 saat ileri
alır (“akşam sekizde” → 20:00, “gece on birde” → 23:00).

### Hatırlatma nasıl çalışıyor?

Her hatırlatma için Android'e iki günlük bildirim verilir: tam saatinde ve
(ayar açıksa) 10 dakika sonra. “Aldım” denince 10 dakikalık bildirim o gün
için iptal edilip ertesi günden başlayacak şekilde yeniden kurulur. Eski
sürümün kurduğu 20 dakikalık bildirim, uygulama açılınca bütün bildirimler
yeniden kurulurken silinir. Hatırlatmada ilacı ayırt etmek için karekoddaki
ürün numarası (GTIN) saklanır.

### İlaç listesi: nereden geliyor, nasıl güncellenir?

**Uygulamadaki liste gerçektir.** `assets/ilaclar.tsv`, Türkiye İlaç ve Tıbbi
Cihaz Kurumu'nun (TİTCK) yayımladığı “SKRS e-Reçete İlaç ve Diğer Farmasötik
Ürünler Listesi”nin aktif ve pasif ürünlerinden üretildi (18.241 ürün).
Uydurma örnek kayıtlar **yalnızca testlerde** (`test/ilac_tanima_test.dart`)
vardır ve orada açıkça “gerçek değildir” diye işaretlenmiştir; uygulamanın
kullandığı listede uydurma kayıt yoktur.

Dosya biçimi: her satırda bir ilaç, **barkod ⇥ ilaç adı** (sekmeyle ayrılmış
CSV, yani TSV). Sekme kullanıldı çünkü ilaç adlarında virgül geçiyor.

```
8699546130238	CORASPIN 100 MG 30 ENTERIK KAPLI TABLET
```

Listeyi TİTCK'nin en yeni yayınıyla güncellemek için, adım adım:

1. Tarayıcıda <https://www.titck.gov.tr/dinamikmodul/43> sayfasını açın.
2. En üstteki (en yeni tarihli) **“SKRS E-Reçete İlaç ve Diğer Farmasötik
   Ürünler Listesi”** Excel (.xlsx) dosyasını indirin.
3. Bilgisayarda Python 3 kurulu olmalı. Excel okuyucuyu kurun:
   `pip install openpyxl`
4. Bu klasörde çalıştırın:
   `python3 tool/ilac_listesi_guncelle.py ~/Downloads/indirilen_dosya.xlsx`
   Betik “AKTİF ÜRÜNLER LİSTESİ” ve “PASİF ÜRÜNLER LİSTESİ” sayfalarındaki
   *İlaç Adı* ve *Barkod* sütunlarını alır ve `assets/ilaclar.tsv` dosyasını
   yeniden yazar (ekrana kaç ilaç yazıldığını söyler).
5. `flutter test` ile kontrol edin, sonra uygulamayı yeniden derleyin
   (`flutter run` ya da `flutter build apk`).

Listeye elle ilaç eklemek isterseniz `assets/ilaclar.tsv` dosyasının sonuna
aynı biçimde (barkod, sekme, ad) bir satır ekleyebilirsiniz; ancak bir sonraki
güncellemede betik dosyayı baştan yazar.

### Android ayarları (AndroidManifest.xml)

- `CAMERA`: kodu okumak için kamera.
- `VIBRATE`: kod okununca titreşim.
- `RECORD_AUDIO`: sesli komutlar için mikrofon.
- `POST_NOTIFICATIONS`: hatırlatma bildirimleri (Android 13+).
- `SCHEDULE_EXACT_ALARM`: hatırlatmanın tam saatinde gelmesi (Android 12+).
- `RECEIVE_BOOT_COMPLETED`: telefon yeniden başlayınca hatırlatmaları
  yeniden kurmak.
- `TTS_SERVICE` ve `RecognitionService` sorguları: Android 11+ telefonlarda
  metin okuma ve konuşma tanıma hizmetlerini bulabilmek.
- `flutter_local_notifications` alıcıları: zamanlanmış bildirimler, yeniden
  başlatma ve bildirim düğmeleri için.

## Ekran görüntüleri

`ekran_goruntuleri/` klasöründeki görüntüler testlerdeki sahte telefonla
üretilir (kamera alanı bu yüzden siyahtır):

```
flutter test tool/ekran_goruntuleri_test.dart
```
