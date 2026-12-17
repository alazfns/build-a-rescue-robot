## 17 Aralık 2026 · [yagiz] Küçük ekranlar ve üs hız bantları

- [x] Robotlarım kısayolu kaldırıldı. Envanter korundu. Kat satın alma üs girişlerindeki basılı tutma işlemine taşındı. Mars paneli, dönüş düğmesi ve menüler küçültüldü. Başlangıçta üst üste gelen iki bildirim kaldırıldı. Üs yollarına üç hız bandı eklendi.

[Ölçümler ve sınırlar](TEST.md)

## 17 Aralık 2026 · [yagiz] İlk üç dakika

- [x] Test edildi — İlk kurtarmasını yapmamış oyuncular için kapatılabilir Türkçe ve İngilizce rehber eklendi. Kamera yönüne göre ok, kendi aracını işaretleme, sürüş, sinyal, kazı, teslim ve yerleştirme adımları var. İlk yerleştirmede veya 180 saniye sonunda kapanıyor.

[Ölçümler ve sınırlar](TEST.md)

## 17 Aralık 2026 · [yagiz] Dolu üslerde istemci yükü

- [x] Test edildi — Stand komutları yalnız oyuncunun arsasında güncelleniyor. RobotCarry oyuncu listesini her karede kopyalamıyor. Boşta duran oyuncular için kol ve gövde araması atlanıyor.

[Ölçümler ve sınırlar](TEST.md)

## 17 Aralık 2026 · [codex] V1 · İki istemcili Studio testi

- **Düzeltildi** — DataService kasaya kaydedilen 1.234,5 Gold’u yüklerken 1.234’e indiriyordu. Yalnız Bank alanında kesir korunuyor. Gelir hesabı, tahsilat, DataVersion ve kayıt yapısı değişmedi. BaseFloors_Test içindeki yeni test önce hatayı yakaladı, düzeltmeden sonra geçti.
- **Denendi** — İki Studio istemcisi rolleri değiştirerek ziyaret, taşıma, bırakma, izinler, önizleme, aynı anda Mars’a gidiş ve robotla çıkışı tamamladı. İki profilde de dönüşte 1.234,5 Gold, üç kat, üç stand robotu ve boşta bir robot korundu. Studio’nun verdiği yeni kimliğe bellekteki son kayıt aktarıldı.
- **Yük** — İki istemci ve altı ek test profili, 8 × 26 stand robotu, eşzamanlı iki taşıma. Üslerde 3.099 parça, sunucuda toplam 3.767, istemci başına 3.785. Genel görünümde son görüntüsü alınan A ve B sırasıyla ortalama 60,02 ve 60,05 FPS verdi. Diğer pencerede 15,01–28,17 FPS ölçüldü. [Tüm ölçümler ve görüntüler](TEST.md).
- **Kaldı** — Roblox iki test kimliği arasında sohbete izin vermedi. VIP ve MVP yalnız gönderen istemcide doğrulandı. Son dönüşte Roblox CoreGui ve StarterScript içinde CreatorType ve bağlı modül hataları görüldü. Oyun betiklerinde hata görülmedi.
- **Denenmedi** — Canlı kayıt, aynı hesapla canlı giriş, fiziksel cihaz ve sekiz gerçek istemci. **Doğrulandı** — Derleme ve kaynak eşleşmesi 55/55, luacheck 55/55, Studio UnitTest 77/77. Geçici kopya kaydedilmedi, açık Studio sayısı 0.

## 17 Aralık 2026 · [yagiz] Z3 sürüş karşılaştırması ve açılış düzeltmesi

- [x] **Test edildi** — Studio, aydınlatma teknolojisi eksik olan Z3 dosyasını açarken dönüştürme penceresi gösteriyordu. Derleyici artık Soft profili için Studio’nun kaydettiği Voxel değerini yazıyor. Yeni kopya uyarısız açıldı. Studio’nun ayrı tr-tr tarih dosyası uyarısı günlükte kaldı.
- [x] **Test edildi** — Başlangıç aracıyla üç kumul da geçildi. Her geçişte araç yamacın başına kondu ve oyun içi sürüş koduna sabit ileri yön verildi. Yerel Z ekseninde tepenin iki tarafı geçildi. Aşağıdaki değerler yaklaşık 3,5–4,3 saniyelik tek geçişlerde kare sayısının süreye bölümüdür.

| Kumul merkezi (X, Z) | Z2 PC (93c9ddd) | Z3 PC | Z3 iPhone 17 Pro emülasyonu |
|---|---:|---:|---:|
| 94, 94 | 59,95 | 59,99 | 59,97 |
| 159, 49 | 60,01 | 60,00 | 60,00 |
| 153, 153 | 59,96 | 59,99 | 60,00 |

Masaüstü karşılaştırması aynı makinede, aynı başlangıç aracıyla yapıldı. Bu kısa örneklerde belirgin FPS farkı görülmedi. Emülatör 750 × 381, dokunmatik açık. Test kopyasında oyunun kalite girdisi 1’e ayarlandı. ReducedFX açık, gölgeler kapalıydı. Studio’nun çizim kalitesi ve kullanıcının ayarları değiştirilmedi. Gerçek telefon performansı ölçülmedi.

## 17 Aralık 2026 · [yagiz] Stand işlemleri ve kayıt kontrolü

- [x] **Düzeltildi ve test edildi** — BaseService artık ölü, araca binmiş veya Humanoid bileşeni olmayan karakterlerin standı değiştirmesini engelliyor. Gecikmiş yerleştirme ve geri alma istekleri yakındayken de reddedildi. Yürürken yerleştirme ve geri alma çalıştı.
- [x] **Test edildi** — BaseFloors_Test içinde iki ayrı test profili kullanıldı. Misafir birinci arsadaki robotu alamadı ve boş standa robot yerleştiremedi. Bellekteki profil yeniden yüklenince kasa 1.234 ve ilk yuvadaki Cıvata korundu.
- [x] **Test edildi** — Studio Play’de iki rampanın başına ayrı ayrı konumlandırılan karakter her iki sahanlığa yürüdü. Başlangıç aracına binince eldeki robotun sunucu bilgisi temizlendi. Ares’te dört kazı ve teslim tamamlandı. Kazı ve teslim noktaları arasında test kodu karakteri taşıdı.
- [x] **Doğrulandı** — Studio 76/76, Lua denetimi 55/55. Derlenen oyun 55 kaynağın tamamıyla eşleşti. Canlı veri deposu kullanılmadı.
- [ ] **Açık** — İki bağımsız istemciyle ziyaret ve gerçek bağlantı kesilmesi henüz denenmedi.

## 17 Aralık 2026 · [codex] Z2 · Elde taşıma, yerleştirme ve üs

- Seçim sunucuda envanterdeki boşta kalan adede göre doğrulanıyor. Karakterin CarriedBot özniteliğini okuyan istemciler taşıma pozunu ve robotu yerel olarak çiziyor. R15’te IKControl, R6’da omuzun geçici Transform pozu kullanılıyor. Alma 0,23 sn, bırakma 0,28 sn, iptal 0,16 sn. Sunucuda yerleştirme onaylanınca standart model eldeki konumdan standa geçiyor.
- Yalnız kendi arsasında etkin boş standın üzerinde yeşil vurgu ve yarı saydam robot çıkıyor. Boş standda +, doluda ✓ var. Kilitli katlar gizli kalıyor. Alt kattaki giriş kilidi ve yuva aralığını, açılınca yön okunu gösteriyor. Kasa tutarı ve TOPLA / COLLECT etiketi ayrı bir levhada. Zemin deseninin önizlemeyi örtmesi ve model parçalarından önce ulaşan yerleştirme etiketi düzeltildi.
- **Parça ölçümü** — Studio’da park edilmiş araç ve robot modelleri hariç arsa başına BasePart sayısı tek katta 36 → 35, üç katta 98 → 78. Sekiz eş arsa için hesaplanan toplamlar 288 → 280 ve 784 → 624. Çarpışmalı parça sayısı aynı kaldı (12 ve 36). 26 yuva, park, ekonomi, kayıt ve kat koşulları korundu.
- **Denendi** — Derleme, altı Lua dosyasında luacheck, Play ve UnitTest 73/73. R6 ve R15, ayrıca 0,8 ve 1,16 boy ölçekli R15. Yürüyüş, üç katta E ile yerleştirme ve büyüme geçişi, dolu/kilitli retleri, seçim iptali, üsten çıkma, ölüm ve gerçek araç binişinde temizlik. Katlar arasında test için konum değiştirildi. Yatay iPhone 17 Pro emülasyonunda dokunarak seçim ve önizleme. Tek istemcide ayrı gözlemci kodu, sunucudan gelen taşıma kimliğiyle modelin ve kolların açılıp kapandığını doğruladı. Farklı sahip kimliği verilen ikinci arsada 7,6 stud mesafede istem, vurgu ve önizleme yoktu. Yerleştirme reddedildi. Geçici test kodu dağıtım dosyasına eklenmedi. Play durduruldu, kopya kaydedilmeden kapatıldı.
- **Denenmedi** — Tek pencere sınırı nedeniyle iki bağımsız istemciyle eşzamanlı test yapılmadı. Gerçek oyuncu ayrılışı, fiziksel telefon, İngilizce ekran, rampaların tamamında yürüyüş ve sekiz oyuncu yükü denenmedi.
- Görüntüler · [Elde](gorseller/test-Z2-elde.png) · [Yürürken](gorseller/test-Z2-yururken.png) · [Önizleme](gorseller/test-Z2-onizleme.png) · [Dolu ve kilitli](gorseller/test-Z2-dolu-kilitli.png) · [Üs](gorseller/test-Z2-us.png) · [Üst kat](gorseller/test-Z2-ust-kat.png) · [Telefon](gorseller/test-Z2-telefon.png)

## 17 Aralık 2026 · [codex] Z3 grafik
- Işık, gökyüzü ve renkler koloni ile Mars için ayrı ayarlandı. Işık profili tek yerde: `default.project.json`; `tools/build_rbxlx.py` oradan okuyor.
- Mars: kumullar yumuşak biçimli, ortada kaya kümeleri ve çift teker izi. Düşük grafik ayarında pahalı efektler kapanıyor.
- Codex limiti test sırasında doldu; son denetimi Claude yaptı.
- **Denendi (tek oyuncu, masaüstü Studio):** UnitTest 74/74. Mars başlangıcında araç dururken 6 sn: ortalama 60 FPS, en düşük 48. Koloni ve Mars görüntüleri `gorseller/test-Z3-*.png`. Codex yarım kalan sürüşünde bir robot teslim etti.
- **Denenmedi:** aynı rotada önce/sonra FPS karşılaştırması, telefon ve düşük grafik ayarının görüntüsü, kumulların üstünde sürüş, iki oyuncu.

## 17 Aralık 2026 · [codex] Z1 · Envanter ve robot bilgi kartı

- Robotlar önce yüksek nadirliğe, ardından yerelleştirilmiş ada göre sıralanıyor. Beşli sayfalarda seçim korunuyor. Son yuva boşalınca çubuk dolu sayfaya dönüyor. Model kutuya sığıyor, adet değişince kamera ve model korunuyor. Oklar 44 × 44 piksel.
- Fareyle üzerine gelince veya 0,4 saniye basılı tutunca kart açılıyor. Ad, renkli nadirlik ve Config.BotIncome ile hesaplanan saniyelik taban gelir TR/EN gösteriliyor. Kısa dokunuş seçim yapıyor.
- **Denendi** — Derleme, dört dosyada luacheck, Studio Play ve UnitTest 72/72. 0, 1, 5, 6 ve 21 türle sıralama, sayfa ve seçim denendi. Geçici test verisinde son sayfadaki tek robot yerleştirilince 2/2 → 1/1 geçişi ve adet değişiminde kameranın korunması doğrulandı. PC’de fare ve 1–5 tuşları, yatay iPhone 17 Pro emülasyonunda kısa ve uzun dokunuş, sayfa okları ve bırakınca kartın kapanması denendi. Panel görünürlüğü ve Driving değişimiyle kapanma kontrol edildi. iPhone 7 ve iPad A16 emülasyonunda yerleşim incelendi. Studio kopyası kaydedilmeden kapatıldı.
- **Denenmedi** — Fiziksel cihazlar, İngilizce arayüzün görsel kontrolü ve gerçek görevde araca binme. Yerleştirme ve araç durumu test verisiyle sınandı.
- Görüntüler · [PC](gorseller/test-Z1-pc.png) · [PC kartı](gorseller/test-Z1-kart-pc.png) · [Telefon](gorseller/test-Z1-telefon.png) · [Telefon kartı](gorseller/test-Z1-kart-telefon.png) · [Sayfa](gorseller/test-Z1-sayfa.png)

## 16 Aralık 2026 · [yagiz] Sonraki geliştirmeler

[Görev listesine](ensonyagizyapilanlar.md#yapılacaklar) grafik, envanter, robot taşıma animasyonu ve üs geliştirmeleri eklendi. Yerleştirme önizlemesi ve robot bilgi kartı ayrı öneriler olarak kaydedildi. Altı madde de açık. Bu turda yalnızca belgeler güncellendi.

## 16 Aralık 2026 · [yagiz] Görselli robot envanteri

- [x] Alt çubuk artık robotların kendi modellerini gösteriyor. Seçilen kutu altın çerçeveli. Tek robot için adet rozeti gizli. Boş yuvalar yer kaplamıyor.
- [x] Test edildi — Studio’da 21 robotun önizlemesi beş sayfada kontrol edildi. Aynı tipte yenileme modeli korudu. PC ve yatay iPhone 17 Pro emülasyonunda sayaçlar açık kaldı. Dokunmayla dördüncü robot seçildi. Birim testleri 66/66, kaynak eşleşmesi 52/52.
- [ ] Test edilmedi — Yeni görsellerle fiziksel cihaz ve tablet kontrolü.

## 16 Aralık 2026 · [yagiz] Robot çubuğu, kargo ve rehber

Telefon ve tablette sayaçların üstüne gelen robot çubuğu artık sayaçların gerçek boyutunu ve güvenli ekran alanını izliyor. Seçili robot değiştiğinde doğru sayfa açılıyor. Sayfa elle değiştirilince eski seçim bırakılıyor. Açık menünün arkasında robot kalmıyor. BaseService aynı standa ikinci yerleştirmeyi reddediyor.

RobotService, vinç ve Grip yükseltmeleriyle altı yuvaya kadar platformları ve yükü aynı koordinatlarla diziyor. MissionService mevcut SOSOwner ve SafeOwner değerlerini koruyup yalnız görünen hedefleri RescueNavigation ile etiketliyor. Extras pet için tüm dünyayı taramıyor ve geçersizleşen yolları eliyor. Gizli kazılar işaretlenmiyor.

**Denendi** — Tek Studio penceresinde ayrı geçici kopyalar. Cargo_Test dahil 66/66, 52 Lua dosyası ve temiz oyun XML’i eşleşti. Ares ve Valles 4/4, katlar, kasa, envanter, panel ve ödül sonuçları [test kaydında](TEST.md).

**Denenmedi** — İki gerçek istemci, doğal rotaların tamamı, fiziksel mobil cihaz, canlı veri kaydı ve ödeme. [Kalan kontroller](ensonyagizyapilanlar.md).

## 16 Aralık 2026 · [codex] Y2 · Ares ve gizli kazılar

Ares 260 × 260 yerine 420 × 420 stud oldu (zemin alanı 2,61 kat). Merkez aralığı 560 stud. Dekor dahil ölçülen en büyük yatay uzanım 250,1 stud. Su Baskını kendi 130 stud yarı genişliğini koruyor. Krater, bazalt geçidi, kumullar, istasyon kalıntısı ve yeşil teslim kapısı eklendi.

Sunucu 34 adaydan her sefer için 12 nokta seçiyor. Kalkış koridorunda bir, yakın kumlukta en az bir iz var. Dolu ve boş izler aynı parçalarla aynı sırada çiziliyor. 48 stud dışından görünmüyor, 22 stud içinde tamamen beliriyorlar. İstemciye sinyal kademesi gidiyor. Sunucu yalnız 12 stud içinde kazı istemi oluşturuyor, mesafe ve görüşü kazıda tekrar denetliyor. Dört kazı, nadirlik, ödüller, batarya ve kayıt yapısı korundu.

**Denendi**

- Derleme ve değişen sekiz Lua dosyasında luacheck geçti. Studio UnitTest 65/65. Yeni testler 100 tohumda 12 ayrı nokta, en az 48 stud ara, sınır, yakın başlangıç ve boş kapasiteyle beşinci kazı reddini denetliyor.
- Studio Play’de RRDebug ile Ares 1 başlatıldı. Başlangıç aracı (18 hız, 95 sn pil, tek yer) W, S, W+D ve E girdileriyle sürüldü. Bu sürüşte ışınlama veya otomatik teslim kullanılmadı. İlk teslim 18,0 sn, ikinci teslim 41,3 sn içinde doğrulandı. Ayrı seferde yalnız test kopyasında kapasite 2 yapılıp kontrollü konumlarla gerçek Dig ve Deliver çağrıldı. Üç teslim ve bir yük varken beşinci Dig false döndü, robot beklemede kaldı.
- Sunucu örneklerinde aşağıdaki 12 konum her seferde farklı bir küme oluşturdu. Koordinatlar arena merkezine göre (X, Z). Test sorgusu oyun kaynaklarında yok.
  1. `(-5,96) (-54,166) (-183,83) (-155,21) (52,104) (49,159) (-31,-17) (-20,-87) (-109,-164) (177,-74) (42,-42) (61,-177)`
  2. `(4,137) (-108,96) (-183,83) (-54,166) (49,159) (52,104) (-20,-87) (-109,-164) (-183,-54) (124,-174) (108,-43) (18,-147)`
  3. `(4,137) (-108,96) (-155,21) (-43,65) (49,159) (96,169) (-185,-145) (-183,-54) (-107,-42) (18,-147) (54,-104) (61,-177)`
- Studio’da 4 stud adımlı, 11 × 6 × 11 kutulu engel taramasında 34/34 adaya kalkıştan ulaşılabildi. En dik kumul 15,95°, başlangıç sınırı 32°. Yan arenada Su Baskını 1 kuruldu, 260 × 260 zemin, 4 konum ve 2 su bölgesi doğrulandı.
- Aynı Studio penceresinde, 1452 × 764 PC, tek oyuncu, kalkışta sabit 6 saniyelik RenderStepped ölçümü. Arena BasePart sayısı 273 → 484, ortalama FPS 60,01 → 60,03. Ölçüm 60 FPS civarında sınırlı.
- [Genel](gorseller/test-Y2-genel.png), [krater](gorseller/test-Y2-krater.png), [kanyon](gorseller/test-Y2-kanyon.png), [uzak](gorseller/test-Y2-ipucu-uzak.png), [yakın](gorseller/test-Y2-ipucu-yakin.png) ve [telefon](gorseller/test-Y2-telefon.png) incelendi. Arazi çekimlerinde kamera ve HUD yalnız testte ayarlandı. Yatay iPhone 17 Pro simülasyonunda ROBOTLARIM tek satır, metin 48 px, alan 51,9 px ve TextFits doğru.
- Play durduruldu. Normal kapatma pencereye odaklanamadığı için yalnız Y2-Test kopyasının süreci kaydedilmeden sonlandırıldı. Studio listesi boş.

**Denenmedi** — Fiziksel telefon, sekiz eşzamanlı oyuncu, her güzergâhın elle sürülmesi ve Su Baskını’nın baştan sona oynanması.

## 16 Aralık 2026 · [codex] Y1 · Oynama süresi ve menüler

- Sunucu her saniye günlük ve toplam süreyi, ActiveSeconds ile ActiveBank değerlerini güncelliyor. Üs geliri, ısınma ve sürüş XP’si mevcut hareket koşulunda kaldı. Ekonomi, kayıt yapısı, zıplama, kat koşulları ve Mars haritası değişmedi.
- Düğmeler geniş ekranda sağda, yatay telefonda üstte. Kodla çizilen simgeler, rozetler, sabit başlık ve kaydırma ortak. Mağaza yalnız “Yakında gelecek” gösteriyor. Saatlik görevler mevcut resetAt ve sunucunun saat başı yenilemesini kullanıyor.
- **Denendi** — Derleme, 7 Lua dosyasında luacheck ve Studio UnitTest 63/63 geçti. Yeni testte eski güne ait süre ve alınan ödüller sıfırlandı. Hareketsiz 15 adımda banka 7 kaldı, hareketle 8 oldu. Play’de aynı konumda 21 saniyede açık panel 00:32 → 00:53, ilk kart 04:28 → 04:07, banka 0 → 0. RRDebug ile 04:59 sonrası kart ve rozet açıldı, ödül alınınca rozet söndü. Görevde ve ölümden yeniden doğuşa süre ilerledi. Saat başında açık panel 00:01 → 00:00 → 59:59 geçti, üç görev değişti ve sandık rozeti söndü.
- **Görsel kontrol** — [PC](gorseller/test-Y1-pc.png), [iPhone 17 Pro](gorseller/test-Y1-telefon.png) ve [iPad A16](gorseller/test-Y1-tablet.png) yatay Studio simülasyonunda incelendi. [Mağaza](gorseller/test-Y1-magaza.png) ve [görev](gorseller/test-Y1-gorev.png) panelleri açıldı. Tablet para göstergesi ve telefon paneli dokunmatik kontrollerden ayrıldı. Telefonda yeni düğmeler yaklaşık 57 × 51 px, kapatma 45 × 45 px. Play durduruldu. Kaydetme iletişim kutusu görünmediği için yalnız geçici Y1-Test işlemi kaydedilmeden sonlandırıldı. Studio listesi boş.
- **Denenmedi** — Fiziksel telefon ve tablet, İngilizce görsel kontrol ve gerçek gece yarısı. İngilizce anahtarlar ve gün değişimi birim testleriyle kontrol edildi.

## 14 Aralık 2026 · Yağız’ın akşam testi

Zıplama, fare tekerleğiyle kamera kontrolü ve duvar çarpışmaları geçti. Önceki zıplama kontrolü kapandı. Günlük görev sayacı yer değiştirene kadar güncellenmiyor. Mars’ın genişletilmesi, robot konumlarının gizlenmesi ve mağaza, görev ve ödül düğmelerinin yenilenmesi [15 Aralık listesine](ensonyagizyapilanlar.md) eklendi.

## 14 Aralık 2026 • Studio test devri

İlk tur 55/61, son tur **62/62**. Eski kat, arsa ve ödül beklentileri güncellendi. Neon ve Duman efektleri, kutunun desteklediği Nadir sınıfına taşındı. 49 Lua dosyası yapısal kontrolden geçti ve paketle eşleşti.

Tek Studio penceresinde iki ayrı Play oturumu çalıştı. Geçici kopyalarda bellek içi kayıt, kontrollü konum değişimleri ve servis çağrıları kullanıldı. Canlı kayıt ve satın alma denenmedi. Test kodu dağıtım dosyasında yok. İlk yüklemede Studio'nun tr-tr tarih kaynağı uyarısı görüldü. Oyun betiği hatası gözlenmedi. Masaüstünde başlangıçta 43, sonrasında örneklerde 58–60 FPS görüldü. Studio kapatıldı.

### Yapılacak ve kaldığımız yer

- [ ] İlk olarak Play modunda Space ile gerçekten yükselmeyi dene. Humanoid zıplamaya izin verdi ancak otomatik denemedeki durum Running idi.
- [ ] Dördüncü kazıda boş kapasite varken beşinci noktayı dene. Anahtar düşüşünü, sandık ödül dağılımını ve güç çarpanını ölç.
- [ ] İki oyuncuyla üs izinlerini, arsa ziyaretini ve yeniden girişte kasayı doğrula. Elle robot seçimi ve tüm katlarda rampa geçişini dene.
- [ ] Sağ mağaza içeriğini, açılır menüyü, petleri, RGB ve düşük grafik ayarını, araçların kargo açıklığını görsel olarak kontrol et.
- [ ] Telefon ve tablette dokunma, zoom, ekran taşması ve FPS ölç. Kalan testlerin ardından master birleştirmesini değerlendir.

Ayrıntılar [Yağız kontrol listesinde](ensonyagizyapilanlar.md). Aşağıdaki önizleme notları test öncesi durumu gösterir.

## 2026-12-14 · [yagiz] · Kamera sınırı
- [x] Önceki 23 stud üst sınırı 14 oldu. Alt sınır 8. Rojo, yerel önizleme ve oyuncu kamerasında uygulandı.
- [ ] Studio Play onayı bekleniyor. Editör kamerası bu ayarın dışında.

## 2026-12-14 · [yagiz] · Araç filosu
- [x] Başlangıç modeli korundu. Diğer dokuz kurtarma aracı ve garaj önizlemeleri güncellendi. Efsane Tank için özel güneş kuşu tasarımı eklendi.
- [ ] Studio ve performans testleri Yağız’ın onayını bekliyor. Önceki yerel .rbxlx korunarak ayrı önizleme üretildi.

## 2026-12-14 · [yagiz] · Koloni önizlemesi
- [x] Üsler arası yollar genişletildi. Açık hangar, mekik, yaşam kubbeleri ve koloni ekibi eklendi.
- [x] Yaya zıplaması, 23 stud kamera sınırı ve Roblox grafik tercihi bağlandı.
- [x] Üs katları sırayla açılıyor. İkinci kat 2 yeniden doğuş ve 2.500, üçüncü kat 4 yeniden doğuş ve 7.500 para istiyor. Kasa zeminde, robot seçimi alt çubukta.
- [x] Araçla Ares çıkışı, 12 noktadan dört kazı, tek özellikli sürüş XP’si, saatlik görevler ve anahtarlı sandıklar eklendi.
- [x] Dört kalıcı düğme, açılır menü, üst ödül şeridi, sağ mağaza, kısa bildirimler, petler ve RGB kaplamalar düzenlendi. Ayrıntılar [Yağız kontrol listesinde](ensonyagizyapilanlar.md).
- [ ] Yağız önce yerel dosyayı inceleyecek. Test, cihaz kontrolleri ve master birleştirmesi bekliyor.

## 2026-12-14 · [yagiz] · N3-1 Üs rampası karakteri kapattığında yerel görünümü düzelt
[x] BaseVisibility.client.lua kamera ile karakter arasındaki rampayı yerel olarak saydamlaştırıyor. PC ve telefon emülatörü denendi. Fiziksel cihaz denenmedi. Ayrıntılar TEST.md içinde.

## 2026-12-14 · [yagiz] · N2 Genel sohbet etiketleri ve üs ziyareti kontrolleri
İki istemcide karşılıklı ziyaret ve yerel VIP/MVP etiketleri doğrulandı. Mesajın karşı istemciye ulaşması doğrulanmadı. UnitTest 60/61, bilinen fx hatası. Ayrıntılar TEST.md içinde.

## 2026-12-14 · [yagiz] · N1 PC ve telefon emülatöründe Ares ve katlı üs testi
PC ve iPhone 17 Pro emülatöründe birer robot teslim edildi. Rampa görüşü N3-1 için açık. Fiziksel telefon ve sekiz gerçek istemci denenmedi. Ayrıntılar TEST.md içinde.

## 2026-12-14 · [yagiz] · Y4 liderlik panoları
- [x] LeaderboardService beş panonun önüne 2–1–3 sıralı tuğla podyum, kategori renkli zemin ve gölgesiz spotlar kuruyor. Pano yüzeyleri, veri akışı ve katı parçalar korundu.
- [~] Y2 ve Y3 için hedef kalmadı. K1 güç tezgâhlarını kaldırdı. TrainingService artık Mars sürüşüyle gelişim sağlıyor. Eski alanlar geri getirilmedi. GOREVLER.md ile GOREV-YAGIZ.md güncellendi.
- Denendi. Studio Play, derleme ve luacheck geçti. Birim testleri 57/58, bilinen kozmetik testi başarısız. Ayrıntılar TEST.md içinde.
- Denenmedi. Fiziksel telefon ve sekiz dolu üs performansı. Sonraki ölçüm mobil cihazda yapılmalı.

## 2026-12-13 · [codex] · K3 katlı üs
- Tek tek yuva satın alma yerine 8 + 8 + 10 yuva ve iki çarpışmalı yan rampa geldi. Kat 1 ücretsiz. Robot Üssü panelinde kilitli yuvalar, sıradaki katın fiyatı ve eksik Gold gösteriliyor. Kat sırası, ücret ve kullanılabilir yuvalar sunucuda, işlemler yalnız çağıranın profiline uygulanıyor. K1 üs bölgesinin tavanı 40 stud oldu. K2 parkı ve kasa üst katların dışında kaldı.
- **Fiyatlar.** Config.BaseFloors içinde Kat 2 için 10.000, Kat 3 için 30.000 Gold seçtim. Eski 2.500 + 7.500 ve bunlara 20.000 eklenmiş toplamları kullandım. Sıradan robot başına 0,5 Gold/sn ile 8 ve 16 dolu yuvada yaklaşık 42 ve 63 aktif dakika gerekir. Nadir robotlar ve görevler süreyi kısaltır. İki tutar da ayrı Mars EconomyConfig kataloğundaki 60.000 sınırının altında. O katalogdaki 700–3.500 fiyatları tek yuva içindi, katalog değişmedi.
- **Göç.** DataVersion aynı. Base.Floors yoksa satın alınmış yuvalar, eski Rebirth eşikleri ve kayıttaki VIP/MVP ödülleri hesaba katılır. 8 üzeri kapasite veya 9–16 arasında geçerli yerleşim Kat 2’yi ücretsiz açar. SlotsBought ve eski 1–16 indeksleri korunur. Yeni kapasite yalnız katlara bağlıdır. VIP/MVP metinlerinden ek yuva vaadi çıkarıldı.
- **Denendi.** Derleme, 10 dosyada luacheck ve git diff --check geçti. UnitTest 57/58, BaseFloors_Test 7/7. Bilinen fx_neon ve fx_smoke kutu testi başarısız. Studio Sunucu ve İstemciler (2) ile yetersiz Gold uyarısı, kilit ve sıra reddi, tek tahsilat, ziyaretçi ayrımı, yerleştirme/kaldırma, 12,5 Gold/sn gelir, 180.000 banka tavanı ve tahsilat doğrulandı. RRDebug ve bellek içi depoyla profil bırakılıp yeniden yüklendi, 26 yuva ile 1/9/26’daki robotlar korundu. İstemcide yürüyerek iki rampadan çıkış ve inişte hız 28, zıplama kapalı. Araçta 18, iptalden sonra 28. Panel arkasında kalan uyarının ZIndex düzeltmesi aynı oturumda doğrulandı. Play durduruldu, tüm Studio pencereleri kaydetmeden kapatıldı ve işlem sayısı 0 doğrulandı. [Panel](gorseller/test-K3-panel.png), [uyarı](gorseller/test-K3-yetersiz-gold.png), [kilitli](gorseller/test-K3-kilitli.png), [katlar](gorseller/test-K3-katlar.png), [Kat 3](gorseller/test-K3-kat-3.png), [park](gorseller/test-K3-park.png).
- **Denenmedi.** Canlı DataStore ile gerçek sunucudan çıkıp tekrar girme ve fiziksel telefonda 60 FPS. Tam açık üst katlar robotlar hariç 25 + 29 parça.

## 2026-12-13 · [codex] · K2 kişisel araç
- Garajdaki ortak araç ve şerit kalktı. MARS terminalinde veya garajdaki Görevler menüsünde görev seçilir. Üsse Git kısayolu ya da yürüyerek kendi parkına ulaşılır. Görevsiz binme isteğine “Önce garajdan görev al” yanıtı gelir. İstem yalnız sahibinde oluşur. Sunucu güncel aracı ve mesafeyi denetler. Hareketle rota ve pil başlar. Bitiş ve iptalde araç parkına, oyuncu yanına döner. Çıkışta araç silinir.
- Kimliği 0 olan `premiumbench` kaldırıldı. Oynama süresinin 20. ve 60. dakikası ile haftanın 5. günündeki güç takviyeleri aynı süreli x2 GOLD oldu (10, 20 ve 30 dk). Eski Boosts.Power okunmaya devam eder. DataVersion, ekonomi sayıları ve gerçek Robux kimlikleri değişmedi.
- **Denendi.** Derleme, 14 Lua dosyasında luacheck, git diff --check. Studio Sunucu ve İstemciler (2), ayrı arsalar, istemci başına 1 kendi / 0 yabancı istem, görevsiz ve uzaktan binme reddi, iki yönde yakından yabancı araca binme reddi, hareket öncesi iptal, ekrandan iki araca binme ve eşzamanlı Ares SV1. Geçici betikle hareket ve SOS/teslim noktalarına taşıma, gerçek Rescue ve Deliver ile oyuncu başına 3/3 teslim ve +60 XP. İkisinde de sürüş 18, dönüşte yaya 28, zıplama kapalı ve araç parkta. Player1 çıkınca sadece onun aracı silindi. UnitTest 50/51, iki yeni test geçti. Bilinen fx_neon / fx_smoke kutu testi başarısız. Bir istemcide Studio CoreGui hataları görüldü. Geçici kamera betiğinin parça yolu aynı oturumda düzeltildi. Görseller `gorseller/test-K2-*.png`. Play durduruldu, kaydetmeden kapatıldı, açık Studio sayısı 0.
- **Denenmedi.** Rotanın tamamını elle sürme, pil tükenmesi, ölümden dönüş, eski canlı kayıt ve gerçek satın alma.

## 2026-12-13 · [yagiz] · Uzay limanı
- [x] Config ve BaseService ile 8 üssün yan boşluğu 4 → 44, karşılıklı boşluğu 14 → 62 stud oldu. Garaj ve tezgâhlar sabit.
- [x] WorldService ve Spaceport artık iki roket rampası, kontrol kulesi, güneş panelleri, kargo alanları, kayalıklar ve yaya geçitli bulvarı kuruyor.
- [x] LeaderboardService içindeki beş sıralama panosu bulvarın iki ucuna taşındı. Puan hesabı aynı kaldı. MarsRescue_Test yeni aralıkları denetliyor.
- Studio Play ve kaynak doğrulaması TEST.md başında. Fiziksel mobil performans testi açık.

# Değişiklik günlüğü (Claude + Codex ortak)

## 2026-12-13 · [codex] · K1 tezgâh kaldırma ve yaya hareket bölgeleri
- Garaj önündeki Power Bench modelleri, zemin, tabelalar, istemler ve etiketler kaldırıldı. Tezgâh şarjı, Rebirth tezgâh açılımları, `Bench` yayını ve istemci HUD’u kaldırıldı. Rebirth, mevcut süre ve giriş ödüllerinden gelen güçle çalışıyor. Tezgâha özgü tank güç bonusu ve x2 güç takviyesi devre dışı. Takviye ödüllerinin kayıt alanı ve Robux kataloğu korundu.
- `Config.MoveZones` garajı ve sekiz üssün bulunduğu alanı kapsıyor. Sunucu yaya hızı için içeride 28, dışarıda 16 uyguluyor. Zıplama içeride kapalı. Araç ve görev hareketi mevcut sürüş akışında.
- **Denendi.** Derleme ve 11 Lua dosyasında `luacheck` geçti. Tek Studio Play’de garaj ve üslerde 28, dışarıda 16 ölçüldü. Space garajda yükselme üretmedi, dışarıda 7,27 stud yükseltti. W ile Mars aracı 18’e ulaştı, Ares SV1’de 3 robot teslim edildi ve garaja dönüşte yaya kuralı yeniden uygulandı. Ölümden sonra garajda 28 hız ve kapalı zıplama doğrulandı. Mevcut ödüllerden 300 ve 600 güç alınıp Rebirth yapıldı. UnitTest 48/49. Bilinen `fx_neon` ve `fx_smoke` düşme testi kırmızı, çalışma zamanı hatası 0. Play durduruldu ve test penceresi kaydedilmeden kapatıldı.
- **Denenmedi.** Fiziksel mobil cihaz, çok oyunculu oturum ve canlı kayıt. [Garaj](gorseller/test-K1-garaj.png), [üsler](gorseller/test-K1-usler.png), [bölge dışı](gorseller/test-K1-bolge-disi.png), [Mars aracı](gorseller/test-K1-arac.png).

## 2026-12-13 · [yagiz] · Garaj, Mars ve kurtarma kazıcısı
- [x] Garajda yaya doğuş, görev seçiminde araca geçiş, 2 stud yatay hareket sonrası pil ve görev, dönüşte avatar ve ekipmanların geri gelmesi. Başlangıç tankının standart aleti eklemli kol ve beş dişli kova oldu. Mıknatıs ve vinç seçenekleri korundu.
- [x] Karşılıklı 4+4 arsa. Eski eğitim sahası ve çevrim dışı üretim kaldırıldı. Aktif saniyeler üs geliri, ısınma ve oyun süresini ilerletir. Mars sürüşü XP verir. Tezgâh etkileşimi 10 saniyelik güç üretimi başlatır. Rebirth tek işlemde çarpan, efekt ve uygun tezgâhları açar.
- [x] Ares ve Valles için Mars zemini, kaya katmanları, kubbeler ve yerel atmosfer. SOS robotu teslim değerini ve modelini araca alındığında gösterir. Ödeme teslimde yapılır.
- Studio testleri ve sınırlar [TEST.md](TEST.md) başında. DataVersion, Robux kimlikleri ve yayın değişmedi. Önceden düzenlenmiş yerel place korundu, commit için ayrı kaynak derlemesi kullanıldı.

## 2026-12-13 · [yagiz] · Sade oyun ekranı
- [x] Main, Extras, Progress ve yeni RescueHud modülüyle Garaj, Robot, Görevler ve Rebirth solda. Diğer seçenekler ve hedef kartı oklu menüde. Para, kurtarılan, güç, Rebirth sayısı ve robot seviyesi sol altta.
- [x] Derleme ve dört dosya için luacheck geçti. Studio Play’de PC'de menü açılıp kapandı. iPhone 17 Pro simülasyonunda hareket çubuğu ile kart ayrıldı, açık menü ortalandı. iPad Air 5 simülasyonunda Günlük ve Rebirth açıldı, Rebirth kapanınca kısayollar geri geldi. Geçici Studio kopyası kaydedilmedi.
- [ ] Fiziksel cihaz, dikey ekran ve FPS ölçümü yapılmadı. Canlı ödeme ve kayıt denenmedi. Yerel Studio dosyasının önceki değişiklikleri korundu, repoya kaynaklardan ayrı üretilen sürüm hazırlandı.

## 2026-12-13 · [yagiz] · M3 iki oyunculu test
- İki tur, dört senaryo ve beş ekran görüntüsü [TEST.md](TEST.md) içinde. İki oyuncuya da 425 ödül geldi. Nova olayı iki istemciye ulaştı, şerit Player2 ekranında doğrulandı.
- Negatif Studio kimlikleriyle ziyaret reddedildi. Ziyaretçi yetkisi doğrulanamadı. LegacyChatService sohbetinde VIP ve MVP etiketleri çıkmadı. Oyun koduna dokunulmadı. Studio kaydetmeden kapatıldı.

## 2026-12-13 · [yagiz] · M2 Mars 05
- EconomyConfig, RobotCatalog, PlanetCatalog ve ReleaseFlags.GetMarsCatalogs eklendi. Eski Config, DataVersion ve varsayılan anahtarlar değişmedi. [Fark tablosu](docs/mars/SAYI-FARKLARI.md).
- Denendi. Derleme ve beş dosyanın luacheck kontrolü geçti. Studio Play’de Economy_Test 7/7. T09, T10 (1 milyon çekilişte 2.027 Secret), T13, T16 ve T17 sayısal kontrolleri geçti. Genel 45/46. Bilinen fx_neon, fx_smoke testi kırmızı.
- Denenmedi. Henüz bağlanmamış Mars servisleri ve canlı ödeme. Eski moda yeni fiyat uygulanmadı.

## 2026-12-13 · [yagiz] · M1, Mars 03–04 kayıt kilidi ve fişler
- G1’in yazma sırası ve profil kopyası korundu. DataService her yüklemede ayrı kilit belirteci kullanıyor. Yazma işlemi dönen sahipliği, işlem kimliğini ve revision değerini doğruluyor. Kilit süresi 120 sn, yenileme 60 sn. Üç denemede kayıt doğrulanamazsa oturumda kayıt ve satış kapanır, yeniden giriş gerekir.
- ShopService ve istemci kayıt kapalıyken satın almayı engelliyor. Fişler 50 kayıtta kesilmiyor. DataVersion 5, ekonomi değerleri ve ürün ID’leri aynı. Yeni alanlar profil zarfında, eski kayıtlarda zorunlu değil.
- [x] Derleme, altı Lua dosyasında luacheck, git diff --check ve tek geçici Studio Play. ReceiptPersistence_Test 8/8. T18 kayıtsız teslim erteleme, T19 51 sonraki alım ve yeniden giriş, T20 eski kilit, yanlış revision ve doğrulanamayan dönüş, T30 yanıt kaybı ile 8 sahte profil × 60 seri yazma ve kapanış geçti. Genel sonuç 38/39. Bilinen Config_Test hatası fx_neon ve fx_smoke.
- [ ] Canlı DataStore, gerçek Robux, bölgesel ödeme ekranı ve 8 eşzamanlı oyuncuyla gerçek 30 dakika yük ölçümü denenmedi. T30 birim testi süreyi ve yükü benzetir. Kalıcı fiş sayısı büyüdükçe profil boyutu izlenmeli. Geçici Studio kopyası kaydedilmedi.

## 2026-12-13 · [claude] · Devir: proje Yağız'a geçiyor
- `DEVIR.md` baştan yazıldı. İçinde: güncel durum, çalışma düzeni, test kancası, bilinen açıklar, Alaz'ın kararını bekleyenler, sınırlar.
- `GOREV-YAGIZ.md` güncellendi; Codex için hazır promptlar:
  - M1: Mars 03-04.
  - M2: Mars 05.
  - M3: 2 oyunculu test.
- `tools/luacheck.py` repoya eklendi (Lua 5.1 uyum denetleyicisi; daha önce yalnız Claude'un geçici klasöründeydi).
- `GOREVLER.md` başına devir notu eklendi.

## 2026-12-13 · [codex] · Mars 02 özellik anahtarları
- `Config.lua`, `ReleaseFlags.lua` ve `Main.server.lua` ile Mars açık dünya, v6 yazımı, mağaza ve çevrimdışı deney için dört bağımsız, kapalı sunucu anahtarı tanımlandı. Yer dosyası yeniden derlendi.
- T01–T02. Başlangıç, Rubble Run SV1, 3 teslim, Gold ödülü ve mağaza görünümü kapalı anahtarlarla tabanla eşleşti. Dördü tek tek bağımsız açıldı. Python ve Rojo’da 33 betik eşleşti. UnitTest 33/34, EN/TR 5/5. Yalnız bilinen efekt testi kırmızı. [Karşılaştırma ve geri dönüş](docs/mars/BASELINE.md).
- Denenmedi. Canlı kayıt, Robux ve çok oyunculu oturum. Geri dönüş için ilgili değer `false` olarak yeniden derlenir.

## 2026-12-13 · [codex] · Mars 01 sürüm ve sorumluluklar
- Güncel `5c90a95` tabanı, T4 sahipliği, bilinen efekt hatası ve G1 sonrasında açık kalan işler [BASELINE.md](docs/mars/BASELINE.md) içinde.
- T01. Python derlemesi geçti. Tek oyunculu masaüstü Studio Play’de Rubble Run SV1 tamamlandı, 3 robot teslim edildi ve çalışma zamanı hatası görülmedi. UnitTest 33/34, EN/TR 5/5. Tek kırmızı, önceden bilinen iki efektin düşme testi.
- T02. Rojo ve Python’da 32 betik, tek Main, test yerleşimi ve okunan Workspace ayarları eşleşti. Aydınlatma ve lisans varlığı farkları tabana yazıldı. Telefon, çok oyunculu oturum ve canlı servisler denenmedi. Sürüm tabanı `5c90a95` üzerinden yeniden derlenebilir.

## 2026-12-13 · [codex] · G1 kayıt ve Robux fişleri
- `DataService.lua` yabancı oturum kilidi yazımı iptal ederse `false` döner ve global panoları atlar. `ShopService.lua` fişi ve ürünü aynı profil kaydında yazar. Kayıt başarısızsa oturum verisi korunur ve fiş yeniden işlenebilir. Kayıt kapalıyken teslim oturumda yapılır.
- Denendi. Derleme ve sözdizimi denetimi geçti. Studio Play’de üç yeni mock testi geçti. Tüm pakette 33/34 test geçti. `fx_neon` ve `fx_smoke` düşme ihtimaliyle ilgili önceden belgelenen `Config_Test` hatası tekrarlandı. Sunucu ve istemci günlüğünde çalışma zamanı hatası görülmedi.
- Denenmedi. Yayımlanmış deneyimde gerçek DataStore ve Robux satın alımı.

## 2026-12-13 · [codex] · Derlemede Voksel aydınlatma
- `tools/build_rbxlx.py` artık Voksel eşdeğerini (`Soft`, aydınlatma kalitesi önceliği kapalı) ve Studio'nun geçişle eklediği Retro ton eşleme ile sıfır yoğunluklu bloom ayarlarını mekân dosyasına yazıyor.
- Denendi. `python tools/build_rbxlx.py` ve `git diff --check` geçti. Yeni dosya, Studio'da aydınlatma geçiş penceresi çıkmadan açıldı ve Play başladı. Geçişi daha önce uygulayan kopyayla Play aydınlatma değerleri eşleşti ve aynı garaj açısından görünüm karşılaştırıldı. Sunucu ve istemci Output'unda kırmızı hata çıkmadı. Play durduruldu.
- Denenmedi. Telefon görünümü ve yayımlanmış deneyim.

## 2026-12-13 · [codex] · T4 robot üslerinde oyuncak tuğla görünümü
- `BaseService.lua` içindeki `buildPlot` görsellerine mavi ve turkuaz zemin plakaları, sarı çizgili giriş koridoru, alçak tuğla çit, mavi-turuncu sütunlu kemer ve ikişer çıkıntılı 16 şarj tabanı eklendi. Toplayıcı, mevcut istemi ve tutar etiketiyle girişin sağına alındı ve kasa görünümü kazandı. Kilitli yuvalar mevcut soluk kenar rengini kullanıyor.
- Denendi. `python tools/build_rbxlx.py` ve `git diff --check` geçti. Studio Play’de sekiz arsanın her birinde 60 yeni, etkileşim bayrakları kapalı dekor parçası sayıldı (toplam 480). Pad ve rim ölçüleri ile konumları, BackWall ve Sign geometrisi, Solid grubu ve nadirlik renkleri doğrulandı. Son derlemede Plot1’e RRDebug ile Nebula ve Atlas yerleştirildi. `gorseller/test-T4-yukaridan.png` ve `gorseller/test-T4-giristen.png` alındı. İstemci ve sunucuda kırmızı hata çıkmadı. Yerel veri kaydı uyarısı görüldü. Play durduruldu, Studio’da mekân kaydedilmedi.
- T3 garaj açısı, 1452 × 804 görünüm ve 70° görüş alanı. 10 saniye ısınmanın ardından 300 `RenderStepped` karesinde **59,99 FPS**. Medyan 16,71 ms, p95 17,99 ms, en uzun kare 18,93 ms. Gölgeler ve bloom açıktı.
- Denenmedi. Telefon performansı, çok oyunculu oturum, robot kaldırma ve toplayıcıdan elle Gold alma.

## 2026-12-13 · [claude] · Denge: Secret geliri 75, çevrim dışı oran %25
- Yağız'ın Y5 (kayıt sınırları) ve Y6 (seyrek bildirim) farkı denetlendi, sorun yok.
- Y7 raporundaki öneriler uygulandı (Alaz onayıyla):
  - `Config.Rarities.secret.Income` 150 → 75.
  - `Config.OfflineRate` 0,5 → 0,25.
- Deney: `tools/denge_deney.py`, 50 tohum. Görev seviyesi gerçekçi biçimde 10'a kadar ilerletildi (Y7 modeli seviyeyi 2'de tutuyordu).
  - Üs/görev Gold oranı 7. gün 3,6 → 2,8, 120. gün 8,8 → 4,6.
  - Omega 8. günden 9. güne kayıyor.
  - Üs taban gelirini yarıya indirmek de denendi (oran 2,3, Omega 12. gün). Tycoon hissini zayıflatacağı için uygulanmadı.
- `tools/denge_sim.py`: Secret'ı artık sabit 150 yerine en yüksek gelirle tanıyor. Not: bu betik çevrim dışı oranı sabit kodda tutuyor; yeni oranı `denge_deney.py` yansıtıyor.
- Yarım kalan T4 (üs görselleri) `git stash` içinde ("T4-yarim-BaseService-12Aralik"). Studio'da denenmedi.

## 2026-12-12 · [yagiz] · Y5 ve Y6 Studio doğrulaması

- Tek Studio Play oturumunda kayıt uzlaştırma fonksiyonuna dokuz alan için 42, 1e300, −2 ve pozitif sonsuzluk verildi. 36/36 kontrol geçti. Normal değer korundu, büyük sonlu değer alanın tavanına, negatif değer sıfıra, sonsuzluk alanın varsayılanına döndü. Girdiler bellekte üretildi.
- Aynı oyuncu ilk tezgahta sabitken Y6 öncesi ve sonrası 30’ar tezgâh güncellemesi ölçüldü. İstemci eski sürümde 30, yeni sürümde 15 Bench olayı aldı. Sunucu sayaçları aynı sonuçları verdi. Her iki örnekte de oyuncu 30 güç ve 30 saniye oynama süresi kazandı.
- Ödül eşiği içermeyen bu iki aralıkta ProgressService kaynaklı tam durum gönderimleri 2’den 0’a düştü. Yeni sürümde ilk ödül eşiği geçilince bir güncelleme geldi. Tezgâhtan ayrıldıktan sonra boşta tekrar bildirim gelmedi; yeniden girişte ilk güncelleme hemen gönderildi.
- Ölçüm olay sayısını karşılaştırır. Ağdaki bayt hacmi ve çok oyunculu sunucu yükü ölçülmedi.

## 2026-12-12 · [yagiz] · Y7 ekonomi simülasyonu
- 120 günlük temel ve iki karşı senaryo, ayrıca 50 tohumla rebirth dağılımı incelendi. Sonuçlar DENGE-RAPORU.md içinde.

## 2026-12-12 · [yagiz] · Y6 tezgâh trafiği
- Güç her saniye artar. HUD geçişte hemen, sabit duruşta normal döngüde iki saniyede bir güncellenir. Tam durum 15 saniyelik yayın yerine ödül eşiğinde gider.

## 2026-12-12 · [yagiz] · Y5 kayıt sınırları
- Ekonomi alanları yüklemede sınırlandırıldı. Rebirth tavanı 100 seçildi; 2,2 üzeri 1000 taşar. Derleme çalıştırıldı.

## 2026-12-12 · [codex] · T3 performans ölçümü ve etiketler
- `PERFORMANS-T3.md` dosyasına v1.1, T1 öncesi ve T2 sonu için aynı garaj kamerasında alınan 300 karelik örnekler ve Workspace sayımları yazıldı. T2 günlüğündeki 24 FPS tekrarlanmadı. HEAD ilk örnekte 54,0 FPS, tekrarda 60,0 FPS verdi.
- `WorldService.lua` içinde güç tezgâhı etiketlerini 90 stud ile sınırlayıp 1,5 stud yükselttim. Eğitim başlığı ve alt yazısını 140 stud ile sınırlayıp küçülttüm ve tabela hizasının altına indirdim. Mekân dosyası yeniden derlendi.
- Denendi. Studio Play'de altı tezgâh ve altı istasyonun etiket ayarları doğrulandı. T2 referansına yakın aynı sabit kamerada iki görüntü alındı. Garajdan iki alan tabelası okunuyor ve tezgâh etiketleri sıraya yaklaşınca görünüyor. İstemci ve sunucu Output'unda kırmızı hata yok. Yerel kayıt kapalı uyarısı görüldü. Play durduruldu ve Studio'da mekân kaydedilmedi.
- Denenmedi. Telefon performansı, birden fazla etkin Play oturumu ve görevlerin tam oynanışı.

## 2026-12-12 · [codex] · T2 garaj ve eğitim alanı
- `WorldService.lua` içinde garaja koyu gri-mavi zemin plakaları, şaşırtmalı tuğla duvarlar, duvar üstlerine tek sıra çıkıntı ve dört büyük oyuncak tuğla eklendi. Eğitim alanında mavi-yeşil plakalar ve altı istasyon tabanında renkli çıkıntılar kullanıldı. Pozlama, gün ışığı ve bloom ayarları dengelendi.
- Denendi. Derleme ve Lua 5.1 sözdizimi denetimi geçti. Studio Play’de garajda 106, eğitim alanında 54 yeni sabit ve çarpışmasız parça sayıldı. Motor Test Bandı’na girince XP geldi, dışarı çıkınca eğitim durdu. Rubble Run seviye 1 ve güç tezgâhları görsel olarak kontrol edildi. İstemci ve sunucu Output’unda kırmızı hata yok. Yerel kayıt kapalı uyarısı görüldü.
- Garaj içi, eğitim alanı ve garajdan dışarı bakış görüntüleri `gorseller/test-T2-*.png` altında. Play durduruldu ve Studio’da mekân kaydedilmedi.
- Denenmedi. Gerçek telefonda 60 FPS ve görevlerin tam oynanışı. Masaüstü Studio’da birden fazla Studio oturumu açıkken alınan 180 karelik örnek ortalama 24 FPS verdi.

## 2026-12-12 · [codex] · T1 oyuncak tuğla görünümü
- `WorldService.lua` içinde gündüz ışığı, canlı plastik renkler, çıkıntılı tabela ve tezgâh tabanları, renkli arena silüetleri ve tuğla yığınları. Mekân yeniden derlendi, üç Studio görüntüsü `gorseller/test-T1-*.png` altında.
- Denendi. Derleme, Lua 5.1, sabit geometri ve bölge sınırları, Studio Play ve `RRDebug` ile Rubble Run seviye 1. Kırmızı hata yok. Yerel kayıt kapalı uyarısı görüldü. İki arenanın 10'ar seviyesinde yeni dekorlar çarpışmasız ve 150 parça sınırının altında. Garaj 14, güç tezgâhları 60, Rubble Run 99–109, Flood Zone 68–84 parça.
- Denenmedi. Gerçek telefonda 60 FPS, Flood Zone görev akışı ve görevlerin tam oynanışı.

## 2026-12-12 · [codex] · A3 üs etiketleri ve Index ödül metni
- Üs etiketleri sunucu metni yenilediğinde yeniden çevriliyor. Türkçe sahip biçimi `ÜS · %s` oldu. Index ödüllerindeki kozmetik ve unvan emojileri kısa metinlere dönüştü.
- Değişen dosyalar `Progress.client.lua`, `StringsMajor.lua` ve yeniden derlenen `Build_a_Rescue_Robot.rbxlx`.
- Denendi. Derleme, sözdizimi denetimi ve `git diff --check` geçti. Studio Play’de deneme etiketiyle metnin döngüsüz çevrildiği ve dört Index düğmesinin Türkçe metni sığdırdığı doğrulandı.
- Denenmedi. Yerel Studio oturumunda kayıt kapalı olduğu için gerçek üs yerleştirme akışı denenmedi.

## 2026-12-12 · [codex] · Üs ve pano harita etiketleri Türkçeleştirildi
- Değişen: `Progress.client.lua`, `StringsMajor.lua`, `BaseService.lua`, `LeaderboardService.lua`
- Üs robotu/arsa yazıları ile pano GLOBAL/SERVER ve dakika birimi, oyuncunun cihaz dilinde istemcide gösteriliyor.
- Denendi: `git diff --check` temiz.
- Denenmedi: Derleme ve Studio Play testi; ortamda Python yorumlayıcısı bulunamadı.

## 2026-12-12 · [codex] · İstemci sayı doğrulaması ve üs banka sınırı
- Değişen: `Security.lua`, `Main.server.lua`, `BaseService.lua`
- İstemciden gelen görev seviyesi, üs yuvası, ziyaretçi kimliği ve ödül değerleri sonlu, tam sayı ve Config sınırları içinde doğrulanıyor.
- Çevrim dışı üs kazancı, saniyelik gelir döngüsüyle aynı banka üst sınırında tutuluyor.
- Denendi: `python tools/build_rbxlx.py` çağrıldı ancak ortamda `python`, `py` ve `python3` bulunmadığı için derleme başlatılamadı.
- Denenmedi: Studio Play testi.

Her iş bitince **en üste** yeni girdi ekle. Kısa yaz: ne değişti, hangi dosyalar, ne denendi, ne denenmedi, karşı tarafa istek.

Şablon:
```
## 2026-12-12 · [claude] · Repo ortak hale geldi
- Bütün yerel commit'ler https://github.com/alazfns/build-a-rescue-robot adresine push'landı. Repo herkese açık kalıyor.
- Yağız (`Yagozdemir`) yazma yetkisiyle ortak çalışan olarak davet edildi; kalan işe o devam edecek.
- `AGENTS.md` Git kuralları güncellendi:
  - Önce `git pull --rebase`.
  - Commit başında `[codex]` ya da `[yagiz]`.
  - Force push yok.
- Yağız'a istek:
  - Daveti kabul et.
  - Repoyu klonla.
  - Önce `DEVIR.md`, `AGENTS.md`, `PLAN.md` dosyalarını oku.
  - Açık işler `DEVIR.md` → "Denenmedi / açık işler" bölümünde.

## AAAA-AA-GG · [claude|codex] · kısa başlık
- Değişen: dosya1, dosya2
- Denendi: ...
- Denenmedi: ...
- İstek (varsa): Claude'a / Codex'e ...
```

---

## 2026-12-12 · [claude] · GitHub taraması: statik denetim, kamera sarsıntısı, birim testleri
- Rapor: `GITHUB-TARAMA-2026-12-12.md` (ne alındı, ne alınmadı, neden).
- Değişen:
  - `src/client/Extras.client.lua`: GÜNLÜK, KOLEKSİYON ve MAĞAZA düğmeleri ikinci tıklamada paneli kapatıyor. Hatayı `luau-analyze` buldu.
  - `src/shared/Strings.lua`: testler için `Strings._tables` eklendi.
  - `tools/build_rbxlx.py`: `init.lua` klasörü artık ModuleScript oluyor (Rojo kuralı). `src/tests` → `ServerStorage.UnitTest`.
  - `default.project.json`: `ServerStorage.UnitTest`.
- Yeni:
  - `src/client/Feel.client.lua`: kamera sarsıntısı (görev bitişi, enkaz, epik+ robot, rebirth). Telefonda %60 güçte çalışır; "hareketi azalt" açıksa kapalı.
  - `src/shared/Vendor/CameraShaker` (MIT).
  - `src/tests/` (31 test), `selene.toml`, `varliklar.md`.
- Denendi (Studio, tek oyuncu):
  - Kırmızı konsol hatası yok.
  - Testler: 30/31 geçti.
  - Sarsıntı ölçüldü; kayma yok (rakamlar `TEST.md`'de). Gerçek rebirth sarsıntıyı tetikledi.
  - GÜNLÜK paneli tıklayınca açıldı, ikinci tıklamada kapandı (ekran görüntüsüyle).
- Denenmedi:
  - Telefonda sarsıntının hissi.
  - KOLEKSİYON ve MAĞAZA düğmeleri tek tek denenmedi; aynı fonksiyonu kullanıyorlar.
- Karar bekleyen: `fx_neon` ve `fx_smoke` hiçbir yoldan elde edilemiyor. Test kırmızı. Seçenekler raporda.
- Codex'e not: kendi dosyalarına `Vendor/` ya da `tests/` eklemen gerekmiyor. Yeni Config verisi eklersen testleri çalıştır (`TEST.md` → "Birim testleri").

## 2026-12-12 · [claude] · v2.0.0 Major Update (Alaz'ın PDF'i, 13 bölüm)
- Codex'in v1.2'si `Yagozdemir/build-a-rescue-robot` reposundan bu repoya alındı (commit 68b62e9).
- Yeni dosyalar:
  - Sunucu: `ProgressService`, `BaseService`.
  - Paylaşılan: `TankModels`, `BotModels`, `StringsMajor`.
  - İstemci: `Progress.client.lua`.
- Değişen dosyalar:
  - Sunucu: `Config`, `DataService` (v5), `MissionService`, `TrainingService`, `RobotService`, `WorldService`, `RewardService`, `ShopService`, `LeaderboardService`, `Main.server`.
  - İstemci: `Main.client`, `Extras.client`, `Graphics.client`.
- Kaldırılan sistemler ve yerlerine gelenler:
  - Oturum hediyeleri → günlük oynama ödülleri.
  - İşçi maaşı → üs geliri.
  - Günlük para serisi → haftalık giriş.
  - Soldaki SIRALAMA → 3D panolar.
  - Codex'in 2 kademeli nadirliği → 7 kademe.
- Denendi (Studio Play, tek oyuncu, `RRDebug "call"` ile gerçek istek işleyicileri):
  - Konsolda kırmızı hata yok.
  - Tankın satın alınması: rebirth kilidi ve Robux kilidi doğru çalışıyor. 9 tank kuşanıldı, her birinde model kuruldu.
  - Rebirth: yetersiz güçte reddediliyor, yeterlide sayaç artıyor.
  - Güç tezgâhı: 1. tezgâh 1 güç/sn veriyor, kilitli tezgâh vermiyor.
  - Skin satın alma, efekt kuşanma.
  - Üs:
    - Yerleştirme çalışıyor. Kopya yerleştirme reddediliyor.
    - Gelir 116 $/sn, toplama çalışıyor.
    - Yer açma çalışıyor.
    - 1 saatlik çevrim dışı kazanç 208.800 çıktı; formüle göre doğru.
  - Ödüller:
    - 12 oynama ödülü alındı, süresi dolmayan reddedildi.
    - Haftalık girişte aynı gün ikinci alım reddedildi, ertesi gün 2. gün verildi.
    - Index %25 ve %100 alındı.
  - Mitik robot zorlandı: ışık sütunu çıktı, teslimde envantere girdi.
  - MVP: etiket, 12 yer, x3 Gold (x1,5 × x2 boost) ve MVP efekti.
  - Sürüş: yalnız W ile tank 90° dönüp kamera yönüne 17,5 stud gitti.
  - Ekran görüntüsüyle bakılanlar: 10 tank, üs, panolar, tezgâhlar ve 7 panel.
- Denenmedi:
  - 2 oyunculu test (duyuru, üs ziyareti, ortak görev).
  - Gerçek DataStore kaydı ve global panolar (Studio'da API kapalı).
  - Telefonda FPS ve dokunmatik sürüş.
  - Gerçek Robux satın alma.
  - Efektlerin görüntüsü (yalnız sayıları kontrol edildi).
- Bilinen küçük konular:
  - Robot etiketleri ve üs tabelası İngilizce.
  - Panolarda avatar fotoğrafı Studio'da boş geldi.
  - Index ödül düğmesindeki para emojisi kutu olarak çıkıyor.
- Codex'e istek: bundan sonra `alazfns/build-a-rescue-robot`'a push'la. Üs arsaları (`BaseService.buildPlot`) ve tezgâh sırası görsel güzelleştirmeye açık; `Config` sayılarına dokunma.

## 2026-12-12 · [claude] · Codex v1.2.0 incelemesi
- Codex'in işi bu repoda değil, özel `Yagozdemir/build-a-rescue-robot` reposunda. Bu repoya henüz alınmadı; karar Alaz'ın.
- Rapor: `INCELEME-2026-12-12.md`.
- Denendi:
  - Derleme ve sözdizimi denetimi temiz.
  - Studio Play'de kırmızı hata yok.
  - Efsane robot ve ×20 ödeme çalıştı ($3300).
  - Ortak kurtarma 30/30 doldu.
- Denenmedi: 2 oyuncu, kalıcı kayıt, Analytics, telefon.
- Bulgular:
  - Codex, `AGENTS.md`'de Claude'a ayrılmış ekonomi/veri dosyalarını değiştirmiş: `MissionService`, `DataService`, `TrainingService`, `RetentionService`, `Config` sayıları.
  - Grafik düğmesi sohbet ipucuyla çakışıyor.
- Codex'e istek: bundan sonra `alazfns/build-a-rescue-robot`'a push'la.

## 2026-12-12 · [codex] · v1.2.0, ortak kurtarma ve cihaz grafikleri

- 11.00 görevi kullanıcı isteğiyle kaldırıldı. Çalışma aynı Studio penceresinde yürütüldü.
- MissionService ve Config: Her kurtarma robotunun %3 Altın (5×) ve %0,5 Efsane (20×) olma şansı var. Sunucu seviyesi belirliyor. Renkli ışık sütunu, SOS işareti, yakınlık sesi, teslim duyurusu ve koleksiyon sayacı eklendi. Efsane teslimi Ametist boyasını açıyor.
- CommunityService: İlk ortak görev 8 dakika sonra açılır. Ekip 4 dakika içinde 30 teslim yaparsa o sırada sunucuda bulunan katkıcılara 200 + teslim başına 15 para, bütün sunucuya 10 dakika boyunca 1,5× eğitim verilir. Sonraki etkinlik için bekleme 8 dakikadır. Kişisel acil çağrı ayrı çalışır.
- TrainingService ve koleksiyon: İlk günlük ödül 200 para, yedinci günün ek ödülü Şafak dron kaplaması. Çaylak zincirinden sonra hedef kartı bu seriyi gösterir. Günlük görev ödeme bildirimi artık açıkça “Günlük görev” diyor.
- RetentionService: Çaylak adımları, ilk oturumun 2/5/10. dakikaları ve ilk parça satın alımı için sunucu ölçümü eklendi. Yayındaki Analytics teslimi Studio'dan doğrulanamaz.
- Graphics.client.lua: Sol üstteki 44 piksel yüksekliğindeki düğme Otomatik, Performans ve Detay arasında geçer. Performans yerel gölgeleri ve bloom efektini kapatır. Otomatik dokunmatik cihazda hafif başlar. Sürekli düşük kare hızında hafifler. Seçim o oyun oturumunda geçerlidir.
- Studio'da Altın ve Efsane ayrı turlarda zorlandı ve teslim edildi. Nadir sayacı, Ametist kilidi, ilk gün ödülü, aynı gün ikinci talebin reddi ve yedinci gün kaplaması sunucu testinden geçti. Ortak görevde 3 gerçek oyun tesliminden sonra test çağrısıyla 27 katkı eklenerek eşik geçildi. 650 para, 1,5× eğitim ve mükerrer ödülün engellendiği doğrulandı. İlk komut çubuğu denemesi assertion verdi; kontroller oyun sunucusu bağlamında tekrarlandı ve geçti.
- Garajdaki aynı başlangıç kamerasında 812×663 görünüm, sürüm başına 300 kare. Medyan 16,63 → 16,64 ms, yüzde 95 değeri 17,64 → 18,05 ms. Bu kısa masaüstü örneğinde medyan yaklaşık 60 FPS. Bu ölçüm son menü konumu rötuşundan önce alındı.
- iPhone XR ve iPad Air 5 simülasyonlarında düğmeye basıp profil değiştirildi. Kısa ekranda alt hedefle menü arasındaki sıkışıklık giderildi, güncel dosyada iPhone 16 yatay görünümü açılıp kontrol edildi.
- Açık doğrulamalar: Fiziksel mobil cihaz performansı, iki bağımsız oyuncunun aynı anda katkı vermesi ve duyuruyu iki ekranda görmesi, canlı DataStore ve Analytics.

## 2026-12-12 · [codex] · Görev arenalarının çevresi ve öğleden sonra ışığı

- Rubble Run sınırının arkasına dört farklı yükseklikte yıkık yapı eklendi. Açık kat döşemeleri ve eğilmiş kirişler oyuncunun giriş yönünden görülüyor. Arena başına 26 dekor parçası.
- Flood Zone'a mavi su deposu ve sığ suyun girişine iki sarı seviye cetveli eklendi. Arena başına 16 dekor parçası. İki haritada da dekor, görev klasörüyle birlikte kaldırılır.
- WorldService.lua içinde saat 16.00 olarak ayarlandı. Dış ortam ışığı, atmosfer ve düşük yoğunluklu bloom güncellendi. Proje kaynaklardan yeniden derlendi.
- Nadir kurtarma için görsel öneri: Altın robota kehribar vizör ve tek ışık halkası, Efsane robota mor vizör ve çift halka. Claude'a istek: nadirliği belirleyen sunucu kodu hazır olduğunda modeldeki alanın adını günlüğe yaz. Böylece efektler ödül hesabıyla aynı nadirliği gösterir.
- Denendi: derlemeyle SHA-256 değeri aynı olan test kopyasında Studio Play açıldı. Rubble Run girişinde yıkık binalar görüldü. Flood Zone'da depo ve cetvelin aynı arenada üretildiği ve deponun çarpışmasız olduğu sunucuda doğrulandı. RRDebug kurtarma/teslim testi Rubble Run'da 3/3, Flood Zone'da 4/4 verdi.
- Denenmedi: parkurları elle sürerek bitirme, telefonda kare hızı ve birden fazla oyuncuyla performans.

## 2026-12-12 · [codex] · Garajın ilk karesi ve eğitim alanının girişleri

- GitHub master arşivindeki 24 dosya çıkarıldı. AGENTS, PLAN, GUNLUK, README ve TEST belgeleri okundu. ZIP'ten yerel bir başlangıç commit'i oluşturuldu.
- İlk sürümde Studio'da Rubble Run SV1 menüden başlatıldı. RRDebug ile 3/3 robot teslim edildi. Sonuç ekranında 450 dolar kazanç, 200 dolar bonus, Rubble Run SV2 ve Flood Zone açılışı görüldü. Aynı turda bildirim 400 dolar bonus gösterdi. Claude'a istek: bu iki değerin farklı gösterilme nedenini kontrol et.
- WorldService.lua içinde ilk kameranın karşısına montaj tezgâhı, turuncu prototip şasi, ışıklı vizör, askı maşası ve iki sıcak çalışma lambası eklendi. Altı eğitim istasyonunun girişine istasyon renginde farklı bir simge yerleştirildi. Yeni dekorlarda mevcut çarpışmasız dekor yardımcısı kullanıldı.
- Denendi: proje kaynaklardan yeniden derlendi. Yeni dosya ayrı bir Studio penceresinde Play ile açıldı. Garajdaki tezgâh, şasi, vizör ve maşa ilk karede görüldü.
- Denenmedi: istasyon simgelerinin telefonda okunabilirliği ve cihazdaki kare hızı. İlk görev testi önceki sürüme ait. Arena temaları, atmosfer ve nadir kurtarma efektleri sonraki görsel işler.

## 2026-12-12 · [claude] · Proje roblox klasörüne taşındı, Codex devri
- Proje `Claude.Projeler/build-a-rescue-robot` klasöründen `Claude.Projeler/roblox/build-a-rescue-robot` klasörüne taşındı. Git geçmişi aynı.
- Eklenen dosyalar:
  - `AGENTS.md`: Codex'in alanı ve kuralları.
  - `PLAN.md`: yol haritası.
  - Bu günlük.
- Codex'e istek: `PLAN.md` içindeki "Codex: görsel" listesinden başla. İlk iş küçük resimde ve ilk karede görünen yerler: garaj ve eğitim alanı.

## 2026-12-12 · [claude] · v1.1 ilk 10 dakika (commit dd42435)
- Yeni: `RetentionService.lua`. Değişenler: `Config.lua`, `DataService`, `MissionService`, `TrainingService`, `Main.server.lua`, `Extras.client.lua`, `Strings.lua`.
- Eklenenler:
  - Çaylak görev zinciri (10 adım).
  - Sol altta hedef kartı.
  - Isınma, seri, acil çağrı.
  - Oyun süresi hediyeleri: 2, 5, 10, 15, 20, 30, 45, 60. dakikalarda.
- Denendi (Studio):
  - Zincirin 1-4. adımları.
  - Seri şeridi.
  - Isınma +%10.
  - Acil çağrı ve x2.20 para.
- Denenmedi:
  - Zincirin 5-10. adımları.
  - Gerçek oyuncu süresi.
