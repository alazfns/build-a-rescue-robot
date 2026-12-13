# Build a Rescue Robot! (v2.0.0)

## v2.0 Major Update (12 Aralık 2026)

Alaz'ın "Major Update" PDF'i bu oyuna şöyle eşlendi:
- "Tank": oyuncunun kurtarma aracı.
- "Gold": para ($).
- K1 ile garaj önündeki güç tezgâhları kaldırıldı. Garaj ve üs bölgesinde yayalar 28 hızla yürür ve zıplayamaz. Bölge dışında hız 16 ve zıplama açık. Araç ve görev hareketi mevcut kuralları kullanır.

Altı stat istasyonu ve görev geometrisi değişmedi. Bütün sayılar `src/shared/Config.lua` → "v2.0 MAJOR UPDATE" bölümünde.

| PDF | Oyunda | Dosya |
|---|---|---|
| 1 Rebirth | Güç, oynama süresi ve haftalık giriş ödüllerinden kazanılır ve görev Gold'una çarpan verir. Rebirth gücü sıfırlar, güç çarpanına 0,5 ekler. | ProgressService |
| 2 Günlük oynama süresi | 12 ödül, 120 dk, 4x3 ızgara. Her gün sıfırlanır, çıkıp girince kaybolmaz. Eski oturum hediyesinin yerini aldı. | ProgressService, Progress.client |
| 3 Haftalık giriş | 7 gün. 7. gün Gün Doğumu tank skini ve büyük Gold. Eski günlük para serisinin yerini aldı. | ProgressService |
| 4 Tanklar | 10 tank, her biri ayrı model. Gold, rebirth şartı ya da Robux ile alınır. Özellikler: hız, güç çarpanı, kapasite, kurtarma hızı, dayanıklılık. | Config.Tanks, TankModels, RobotService |
| 5 Skin / efekt | 7 nadirlik. Skin ve efekt kutuları, Gold'la alınan skinler, 11 efekt. Hepsi kozmetik. | Config.Cosmetics, RobotService.AddEffect |
| 6 VIP / MVP | Game Pass. Etiket isim etiketinde ve sohbette görünür. x1,25 / x1,5 Gold, +2 / +4 üs yeri, özel skin ve efekt. | ProgressService, ShopService |
| 7 Liderlik | Soldaki sıralama kalktı. Yerine 5 fiziksel global pano var (OrderedDataStore). | LeaderboardService |
| 8 Nadirlik | 21 robot, 7 nadirlik; ihtimal ve çarpan PDF'teki gibi. Legendary ve üstü sunucuya duyurulur. | Config.Rarities/Bots, MissionService |
| 9 Robot üssü | Sunucuda 8 arsa, 4 başlangıç yeri, en çok 16. Gelir saniyelik birikir, TOPLA ile alınır. Çevrim dışı kazanç en çok 2 saat, %50 oranında. Üsler ziyaret edilebilir. | BaseService |
| 10 Robot Index | Bulunmayan robot silüet olarak görünür. Tamamlama yüzdesi ve %25/50/75/100 ödülleri var. | Progress.client |
| 11 Sürüş | W ile tank kameranın yatay yönüne gider, kamera dönünce o da döner. S geri vitestir. | Main.client RobotDrive |
| 12 Arayüz | Yedi ilerleme paneli. Rebirth paneli güç bakiyesini, gerekli gücü ve çarpanı gösterir. | Progress.client |
| 13 Veri | DataVersion 5. Eski kayıtlar taşınır (kurtarılan robotlar Sıradan robot olarak gelir, en çok 8). Yerleşim adedi elde olandan fazla olamaz. | DataService |

**Alaz'ın Studio / Creator Hub'da elle yapacakları:**
1. VIP ve MVP Game Pass ID'lerini `Config.GamePasses` içine yaz. Premium tezgâh kimliği 0 kalır.
2. "Efsane Tank" ürün ID'sini `Config.Products.tank_legendary` içine yaz. ID 0 olduğu sürece buton "YAKINDA" görünür.
3. Studio'da Game Settings → Security → "Enable Studio Access to API Services" açılırsa kayıt ve global panolar Studio'da da çalışır.

Altın ve Efsane robotlar, sunucu çapında ortak kurtarma ve yedinci gün dron kaplaması v1.2 ile eklendi. Grafik profilini ekrandaki **Grafik** düğmesine basarak değiştirebilirsin. **Otomatik** profili kare hızını izler. **Performans** gölgeleri ve bloom efektini kapatır. **Detay** ikisini de açar. Değişiklikler ve cihaz testlerinin sonuçları için [ortak günlüğe](GUNLUK.md) bak.

Garajda robotunu parça parça kur, felaket bölgelerinde mahsur kalan küçük robotları kurtar,
para kazan, daha iyi parçalar al. Roblox / Luau.

## Studio'da açma (en kolay yol)
1. Roblox Studio'yu aç.
2. **Dosya > Dosyadan aç** (Ctrl+O) ile `Build_a_Rescue_Robot.rbxlx` dosyasını seç.
3. **F5** (Play). Harita, arayüz ve her şey oyun başlarken koddan kurulur, düzenleme modunda dünya boş görünür, bu normal.

Kayıt (DataStore) Studio'da varsayılan olarak kapalıdır. Oyun bunu fark eder, "kayıt çalışmıyor" uyarısı verir ve
kayıtsız oynatır. Kaydı Studio'da denemek için: oyunu Roblox'a yayınla, sonra **Oyun Ayarları > Güvenlik >
Studio Access to API Services** aç. Studio'daki kayıtlar `_Studio` ekli ayrı bir depoya gider, gerçek oyuncu verisine dokunmaz.

## Yayınlama
Dosya > Roblox'a yayınla. Sonra Creator Dashboard'da sunucu kapasitesini 8 yap.

## Kodu düzenleme
Kaynak `src/` altında. Değişiklikten sonra Studio dosyasını yeniden üret:

```
python tools/build_rbxlx.py
```

Rojo kullanmak istersen `default.project.json` hazır (`rojo serve`).

| Dosya | Görev |
| --- | --- |
| `src/shared/Config.lua` | Bütün fiyatlar, hızlar, görev ödülleri (denge buradan değişir) |
| `src/shared/Strings.lua` | İngilizce + Türkçe metinler |
| `src/server/Main.server.lua` | Remote'lar, istek doğrulama, satın alma/takma |
| `src/server/Services/DataService.lua` | Kayıt: UpdateAsync, oturum kilidi, tekrar deneme |
| `src/server/Services/MissionService.lua` | Görev, kurtarma, teslim, batarya, hız denetimi |
| `src/server/Services/WorldService.lua` | Garaj ve görev haritaları (bloklardan) |
| `src/server/Services/RobotService.lua` | Takılı parçalara göre robot görünümü |
| `src/server/Services/LeaderboardService.lua` | Global sıralama (OrderedDataStore) |
| `src/server/Services/TrainingService.lua` | AFK eğitim istasyonları, işçi robot geliri, hediyeler, günlük ödül |
| `src/client/Main.client.lua` | Arayüz, HUD, bildirimler |

## Neler var
- 15 parça, 5 yuva (Drive, Motor, Tool, Battery, Utility), mağaza + envanter + takma
- 2 görev, her biri 10 seviyeli. Seviye arttıkça robot sayısı, ödül ve zor engeller artar
- Her oyuncuya ayrı görev alanı, batarya süresi, kurtarma (E) ve teslim (E), kapasite ve menzil
- PC (WASD + E) ve mobil, kayıt, global sıralama, sunucu taraflı doğrulama
- Arayüz ve dünyadaki yazılar cihaz Türkçe ise Türkçe, değilse İngilizce

## v0.2 oyun döngüsü
**AFK → robot güçlenir → zor seviye açılır → daha çok para → daha iyi parça → daha hızlı AFK**

- **Eğitim alanı (AFK):** Garajın önünde 4 istasyon var. Robot istasyonun üstünde durdukça o özellik XP toplar:
  Motor Test Bandı (+%4 hız/seviye), Şarj İstasyonu (+5 sn batarya), Süspansiyon Rampası (+3° tırmanma),
  Hidrolik Pres (+1 güç). Eğitim hızı ilgili parçanın kademesiyle (+%50/kademe) ve kurtarılan robot
  sayısıyla (+%1/robot, en çok +%100) artar.
- **İşçi robotlar:** Kurtarılan her robot, oyunda kalındıkça dakikada $1 getirir (en çok 60 robot sayılır).
- **Oyunda kalma hediyeleri:** Oturumun 5/10/20/30/45/60. dakikasında $100 ile $1600 arası.
- **Günlük seri:** 7 gün, $150 ile $2000 arası; gün kaçarsa seri baştan.
- **Engeller (fiziksel, sahte değil):**
  - *Tepe:* Gerçek rampa. Robotun tırmanma açısı (Humanoid.MaxSlopeAngle) rampanın açısından küçükse robot çıkamaz.
    Açı seviye ile 30°'den 66°'ye çıkar. Paletli sürüş +10°, yüzdürücü -4°.
  - *Çökmüş oda:* Kapıyı enkaz kapatır, robotun gücü yetmezse kaldıramaz. Duvarın arkasındaki robot görüş hattı olmadan alınamaz.
  - *Derin su adası:* Yüzdürücü takılı değilse görünmez sınır robotu durdurur.
- **Çarpışma:** Robotun görünmez bir gövde kutusu var. Duvar, makine, ev, araba ve enkazdan geçemez.
  Küçük moloz ve devrik kütükler alçak, robot bunların içinden değil üstünden geçer.

## v0.3: 6 parametre, ödüller, dronlar, Robux altyapısı
- **6 robot parametresi** (hepsi yalnız AFK eğitimle artar): Motor (hız), **Kullanım** (dönüş hızı 120°/sn + 15/seviye,
  tam hıza çıkış 1,2 sn'den 0,3 sn'ye; robot artık anında dönmez, araç gibi döner), **Maşa** (+1 menzil/seviye,
  SV5 ve SV10'da +1 taşıma kapasitesi, maşa görseli büyür, robotun üstünde taşıma yuvaları görünür), Batarya, Süspansiyon, Güç.
  Eğitim alanında 6 istasyon var (Slalom Pisti ve Maşa Kafesi yeni).
- **Görev kartında 5 parametre:** Tırmanma, Güç, Yüzdürücü zorunlu; Batarya ve "aynı anda N robot" önerilen (sarı "!").
  SV4'ten itibaren açık alandaki robotlar ikişer durur, tek taşıyan yetişemez.
- **Robot seviyesi ödülleri:** SV3 $500 + kırmızı boya, SV5 Keşif Dronu, SV8 $1500 + "Kurtarıcı", SV10 $3000 + krom maşa + mavi boya,
  SV12 neon dron kaplaması, SV15 2. dron yuvası, SV20 neon boya + $5000, SV25 altın maşa, SV30 "Efsane Kurtarıcı" + $10000;
  aradaki seviyelerde SV × $100. Büyük ödülde tam ekran kart çıkar.
- **Yıldızlar:** Her görev seviyesinde 3 yıldız (bitir, süre altında bitir, seviyeye özel iş: batarya payı ya da tek seferde 2-3 teslim).
  Her yeni yıldız SV × $100. 10/25/50 toplam yıldızda boya açılır.
- **Günlük:** Her gün 3 görev (eğitim, kurtarma, enkaz, yıldız, görev bitirme havuzundan). Üçü bitince bedava sandık (para, %20 boya).
- **Koleksiyon:** Boya, maşa rengi, dronlar, dron kaplaması. Dronlar: Keşif (en yakın SOS robotuna, taşıma doluysa güvenli bölgeye
  noktalı yol çizer, PathfindingService), Kıvılcım (+%5 eğitim, $2500), Mıknatıs (+2 menzil, $4000).
- **Robux (kod hazır, ürünler kapalı):** `Config.GamePasses` (2x Eğitim, VIP, +1 Dron Yuvası, Otomatik Hediye) ve `Config.Products`
  (30 dk 3x eğitim, para paketleri, görevde batarya doldurma, altın boya, altın dron kaplaması). `Id = 0` olan ürün görünmez;
  hepsi 0 olduğu için MAĞAZA düğmesi de gizli. Creator Dashboard'da ürünü açıp ID'yi `src/shared/Config.lua`'ya yazınca açılır.
  Satın alma `ShopService`'te fiş ID'siyle bir kez işlenir; kayıt yazılamazsa Roblox'a "işlenmedi" döner, sonra yeniden dener.
  Robux ile rastgele ödül satılmaz.
- Kayıt sürümü 3 (`DataVersion`); eski kayıtlar `DataService.reconcile` ile taşınır, yeni parametreler SV1'den başlar.

## v1.1: İlk 10 dakika (oyunda tutma)
Hedef: yeni oyuncu ilk oturumda en az ~10 dakika bir döngüde kalsın; ödüller küçük ama sık, büyüğü sonda.
Dayanak: Roblox Creator Hub onboarding/retention rehberleri (eğlenceye ilk 5 dakikada ulaşma, her an görünen kısa/orta/uzun hedef,
döngüyü kutlama) ve Engagement Rewards paketindeki oturum süresi ödülleri.
- **Çaylak Kurtarıcı zinciri (10 adım, sol altta hep görünür):** görev başlat ($50) → 3 robot kurtar ($75) → görevi bitir ($100) →
  eğitim istasyonunda seviye atla ($100, yol izi en yakın istasyona gider) → garajdan parça al ($50) → SV2 görevi bitir ($200) →
  5 yıldız ($150) → enkaz kaldır ($150) → Robot SV3 ($150) → 10. dakika hediyesini al ($300 + **Keşif Dronu**).
  Bitince kutlama kartı ve "yarın gel" mesajı. Zincir bitince kart, en yakın günlük görevi ya da sıradaki robot seviye ödülünü gösterir.
  Eski oyuncular (en az bir görevi bitirmiş) zinciri atlar. İlgili düğme (GÖREVLER / GARAJ) yanıp söner.
- **Oyun süresi hediyeleri:** 2, 5, **10**, 15, 20, 30, 45, 60. dakika ($50 … $1500). İlk dakikalarda sık, sonra seyrek.
- **Isınma:** Oyunda kaldıkça her 3 dakikada eğitim XP'si ve görev parasına +%10 (en çok +%50, 15. dakika). Çıkınca sıfırlanır.
- **Seri:** Görev bitince 45 sn içinde yenisini başlatırsan seri artar, her seri +%5 para (en çok +%25). Mor şerit geri sayar.
- **Acil çağrı:** Oturumun 2,5. dakikasında, sonra her 4 dakikada: 90 sn içinde görev başlatana o görevde 2x para. Kırmızı şerit geri sayar.
- Görevde para çarpanı sol altta (💰 x2.20), görev sonunda nedeniyle birlikte ("acil çağrı, ısınma") yazılır.
- SV5 robot ödülü artık Kıvılcım Dronu + $300 (Keşif Dronu zincirin sonunda veriliyor).
- Bütün süre/ödül sayıları `src/shared/Config.lua` içinde (`Config.Starter`, `Config.Gifts`, `Warmup*`, `Combo*`, `Event*`); ayar oradan yapılır.
- Kayıt sürümü 4 (`Starter` alanı).

## v1.0 rötuşları
- **Yeni oyuncu rehberi:** İlk görevi bitirene kadar altta "Buradan başla" yazısı çıkar, GÖREVLER düğmesi yanıp söner.
  İlk görevden sonra robot SV1'deyken eğitim alanına yönlendirir.
- **Sesler:** Yalnız Roblox istemcisinin kendi içinde gelen sesler (`rbxasset://sounds/...`) kullanılıyor, dışarıdan asset ID yok:
  düğme tıkı, robot alma, teslim/seviye/görev "ding"leri (tık sesinin artan perdeyle çalınması), enkaz kırılması, suya giriş.
- **İsim + unvan etiketi:** Robotun üstünde oyuncu adı ve en iyi unvanı (Efsane Kurtarıcı > Kurtarıcı > VIP) görünür; oyuncunun kendisi görmez.
- **SV4+ ikili robotlar:** Zorlu engel sayısı açık alanda en az 2 robot bırakacak şekilde ayarlandı.
- Ödül kartları görevin ortasında açılmaz, görev bitince sırayla gelir.
- Türkçede başlıklar Gotham Black: FredokaOne "ş, ğ, İ" çizemiyordu ("Ma;a" gibi görünüyordu).
- Görevde batarya azalınca (25 sn) "Batarya Doldur" Robux düğmesi çıkar (yalnız ürün ID'si girildiyse).
- Yeni paneller (Günlük, Koleksiyon, Mağaza) istek sonucunu kısa bildirimle gösterir ("yuva dolu", "sandığı açtın" vb.).

## Yayına çıkarmadan önce (Alaz'ın elle yapacakları)
1. Studio'da `Build_a_Rescue_Robot.rbxlx`'i aç, **Dosya > Roblox'a yayınla**.
2. Oyun Ayarları > Güvenlik: **Studio'nun API hizmetlerine erişimi** açık olsun (kayıt için DataStore).
3. Oyun simgesi ve kapak görseli yükle (Creator Dashboard).
4. İstersen Robux: Creator Dashboard > Monetization'da gamepass ve ürünleri aç, ID'leri `src/shared/Config.lua` içindeki
   `Config.GamePasses` / `Config.Products`'a yaz, `python tools/build_rbxlx.py` ile yeniden üret, yeniden yayınla.
5. Yayınlanmış oyunda bir tur: para kazan, çık, gir, para duruyor mu (TEST.md "Kayıt" bölümü).

## Test durumu (12 Aralık 2026, Studio'da elle denendi)
v0.1'de görülenler: açılış, garaj, satın alma/takma, sürüş, kurtarma/teslim, Rubble Run tamamlama, Flood kilidi, batarya bitişi.

v0.2'de görülenler: günlük ödül, Robot paneli, motor istasyonunda XP dolması, seviye seçici ve gereksinim listesi,
30° tepeye çıkış (tırmanma 32°) ve 20°'de rampanın dibinde kalma, Güç 1 ile enkazın kalkmaması ("Güç 2 gerekiyor"),
Güç 2 ile kalkması, odaya girip robotu alma, oda duvarında durma, yüzdürücüsüz derin su sınırında durma,
yüzdürücüyle adaya gidip kurtarma, işçi robot geliri (+$10/dk), 5. dakika hediyesi (+$100), Türkçe E yazıları ve istasyon tabelaları.

v0.3'te görülenler: 6 satırlı Robot paneli, Koleksiyon paneli ve boya takma (robot kırmızı oldu), Maşa 5'te 2 taşıma yuvası,
seviye ödül kartları (SV3/5/8/10/12/15, paralar toplamı doğru), Keşif Dronu'nun robotu takip etmesi ve SOS robotuna noktalı yol çizmesi,
Kullanım: robotun yavaş dönüp ivmeyle hızlanması, görev kartında 5 parametre, görev sonunda 3 yıldız ve +$300, günlük görev sayaçları,
ID'ler boşken MAĞAZA'nın gizli kalması.

v1.0'da görülenler: yeni oyuncu rehberi, SV4'te ikili robotlar ve ikisini birden taşıma, taşıma dolunca yolun güvenli bölgeye dönmesi,
günlük sandık (para + şanslı boya) ve "zaten açtın" uyarısı, Kıvılcım dronu satın alma ve dron değiştirme, Slalom istasyonunda gerçek
seviye atlama (Kullanım SV2, robot SV2 ödülü +$200), Türkçe başlıklarda "ş", istemci ve sunucu hata kaydının temiz olması
(tek uyarı Studio'da beklenen "kayıt kapalı").

**Denenmedi:** Robux satın alma (ürün ID'si yok), sesler (test ortamında duyulamadı, yalnız hata vermediği görüldü),
isim etiketi (tek oyunculu testte kendi etiketin gizli), v2 kaydın v3'e taşınması, mobil, 2+ oyuncu. Bir istasyonda tam seviye atlama (ilk seviye 30 sn), SV2+ görevi baştan sona bitirme ve sonraki seviyenin açılması,
gerçek DataStore kaydı (v1 kayıtların v2'ye taşınması dahil), global sıralama, mobil, 2+ oyuncu. Ayrıntı: `TEST.md`.

## Studio test kancası
Yalnız Studio'da `ServerStorage.RRDebug` oluşur (canlı oyunda yok). Sunucu komut satırından:
`game.ServerStorage.RRDebug:Invoke("level", "rubble_run", 5)`; diğer komutlar: `stat`, `cash`, `start`, `runstat`, `rescued`, `finish` (enkazı kaldırıp robotu her SOS robotuna ışınlar, gerçek kurtarma/teslim kodunu çalıştırır), `quests` (bugünkü günlük görevleri bitirir), `age` (oturumu saniye kadar ileri sarar; ısınma ve acil çağrı testi için).

## Bilinçli sınırlar
- Robot hareketi Humanoid tabanlı (kinematik). Tam araç fiziği (süspansiyon yayı, tekerlek sürtünmesi) yok.
- Ses yok: uydurma asset ID kullanmamak için eklenmedi. Creator Store'dan lisansı uygun ses seçilip eklenmeli.
- Robux ürünleri kodda hazır ama kapalı: ürün ID'leri Creator Dashboard'da açılmadan yazılamaz.
