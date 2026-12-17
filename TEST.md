## 17 Aralık 2026 · [yagiz] Küçük ekranlar ve üs hız bantları

- [x] Robotlarım kısayolu kaldırıldı. Envanter korundu. Kat satın alma üs girişlerindeki basılı tutma işlemine taşındı. Mars paneli, dönüş düğmesi ve menüler küçültüldü. Başlangıçta üst üste gelen iki bildirim kaldırıldı. Üs yollarına üç hız bandı eklendi.

Studio 77/77. Robotlarım yok, Rebirth mevcut. Entry2 ve Entry3 üzerinden 2.500 ve 7.500 düşüldü. Üç bantta yaya hızı 44, çıkışta 28. Bantlar çift yönlü hız verir, oyuncuyu kendiliğinden taşımaz. Mars paneli 271 × 67, dönüş 100 × 40, bildirim alanıyla arası 22 piksel. Bilgi satırı sığdı. XML 56/56.

- [ ] Fiziksel telefon, tablet ve yabancı arsa kontrolü. Eski menüdeki üs ziyaret kısayolu kaldırıldı, ziyaret için yürünebilir yollar mevcut. Ayrı ziyaret kısayolu istenirse yeni konum değerlendirilecek.

## 17 Aralık 2026 · [yagiz] İlk üç dakika

- [x] Test edildi — İlk kurtarmasını yapmamış oyuncular için kapatılabilir Türkçe ve İngilizce rehber eklendi. Kamera yönüne göre ok, kendi aracını işaretleme, sürüş, sinyal, kazı, teslim ve yerleştirme adımları var. İlk yerleştirmede veya 180 saniye sonunda kapanıyor.

Studio PC 1452 × 764 ve iPhone 17 Pro emülasyonu 750 × 381. Telefonda Türkçe adımlar sırasıyla göründü, metinler sığdı. Dört robot teslim edildi. Rehber özette gizlendi ve dönüşte ilk stant yerleştirmesiyle kapandı. Geçici test kodu hedefler arasında karakteri taşıdı ve oyun servislerini çağırdı. Süre gerçek oyuncunun ilerleme süresi olarak yorumlanmamalı. Kurtarma geçmişi olan test profilinde rehber çıkmadı. PC’de × düğmesi tıklanarak kapatıldı. Ayrı testte İngilizce sürüş metni göründü, hızlandırılmış saatle 179. saniyede açık, 180 sonrasında kapalı olduğu doğrulandı. Studio 77/77, Lua 56/56 ve XML kaynakları eşleşti. Açılış kamerasında rehber hangar yazısının bir bölümünün önünde kalabiliyor.

- [ ] Alaz ile sonraki kontrol — İlk kez oynayan birinin yardımsız ilk biniş, kazı, teslim ve yerleştirme sürelerini gözlemle. Fiziksel mobil cihaz ve sekiz bağımsız istemciyle performansı karşılaştır.

## 17 Aralık 2026 · [yagiz] Dolu üslerde istemci yükü

- [x] Test edildi — Stand komutları yalnız oyuncunun arsasında güncelleniyor. RobotCarry oyuncu listesini her karede kopyalamıyor. Boşta duran oyuncular için kol ve gövde araması atlanıyor.

Studio’da bir istemci ve yedi ek profille 8 × 26 Cıvata yerleştirildi. Aynı sahnede eski ve yeni refreshPrompts işlevi üçer kez 250 çağrıyla ölçüldü. Çağrı başına ortanca süre 0,208 ms → 0,031 ms. Taranan komut sayısı 208 → 26. Sahiplik değişiminde etkin sayısı 26 → 0 → 26, yabancı komut sayısı sıfır. Alma ve bırakma geçti. Beş saniyelik örnekte 60 FPS, Studio 77/77. Süre farkı yalnız bu işlev içindir. Sekiz gerçek istemci ve fiziksel cihaz ölçülmedi.

## 17 Aralık 2026 · [codex] V1 · İki istemcili Studio testi

Yerel Studio sunucusunda aynı anda iki ayrı istemci çalıştı. İlk oyuncu A (Player1), ikinci oyuncu B (Player2). İkisi de sırayla ziyaretçi oldu. Test kodu yalnız geçici kopyada çalıştı. Profil deposu bellekteydi, canlı kayıt kullanılmadı.

### A · İki oyuncu

| Madde | Sonuç | Gözlem |
|---|---|---|
| A1 · Ziyaret ve taşıma | Geçti | İki yönde de VisitBase başarılı. A, B’nin Tamirci robotunu elinde ve standa giderken 17 animasyon karesinde gördü. B, A’nın Cıvata robotunun hareketini 5 karede gördü. Yerleşince eldeki model sayısı 1’den 0’a indi, stantta tek model kaldı. |
| A2 · İzinler | Geçti | Misafire stand ve araca binme komutu çıkmadı. Yakında E tuşu sonuç vermedi. RemoveBot, PlaceBot ve yabancı şasiyle BoardVehicle reddedildi. Kasa yalnız temasla çalışıyor. İki yabancı temas da kaydedildi, ödeme olmadı. Collect adlı sunucu isteği tanımsız olarak reddedildi. Kat düğmesi 2. katı, hedef kimliği de eklenen UnlockFloor isteği 3. katı yalnız ziyaretçinin kendi üssünde açtı. Her iki yönde sahibin kasa, kat, stand, araç ve nakdi korundu. |
| A3 · Önizleme | Geçti | Misafir boş standın yanında kendi robotunu seçti. İki yönde de StandPreview yoktu. Sahibin boş standında önizleme vardı. |
| A4 · Mars | Geçti | Eşzamanlı Ares görevlerinde arena merkezleri 560 stud ayrıydı. İki oyuncu da kendi 1. noktasını kazdı. A bir sprocket ve 468 Gold, B bir tinker ve 450 Gold aldı. Her teslimde diğerinin yükü, envanteri, kazancı ve teslim sayısı değişmedi. |
| A5 · Ayrılma | Geçti | İki yönde de LeaveTest ile gerçek istemci ayrıldı. Kalan istemcide eldeki model, araç ve sahip bilgisi silindi. Sunucuda boşalan arsada 0 stand robotu kaldı. Ayrılma sırasında oyun betiği hatası görülmedi. |
| A6 · Sohbet | Kaldı | RBXGeneral üzerinden iki yönde ikişer mesaj gönderildi. CanUsersChatAsync(-1, -2) false döndü. A yalnız kendi VIP, B yalnız kendi MVP mesajlarını Success durumunda aldı. Karşı tarafa iletim gerçekleşmedi. İki etiketin birlikte görünmesi doğrulanamadı. İzinler değiştirilmedi. |

Karakterler test koduyla hedeflere taşındı. Robot seçimi için Studio’nun engellediği sayı tuşu yerine oyun çubuğunun kendi seçim işlevi kullanıldı. E ve kat düğmesi sanal girdilerle çalıştırıldı. Mars’ta sunucunun Start, Dig ve Deliver işlevleri kullanıldı. Konum değişiminde bir hız uyarısı, tanımsız Collect denemelerinde iki güvenlik uyarısı görüldü.

[A’nın ekranı](gorseller/test-V1-A-goruyor.png) · [B’nin ekranı](gorseller/test-V1-B-tasiyor.png) · [B’nin MessageReceived günlüğü](gorseller/test-V1-sohbet.png). Sohbet görseli, B’nin aldığı gerçek olayları gösteren geçici test panelidir.

### B ve D · Bellekten dönüş ve düzeltme

- **Düzeltildi ve geçti.** Bir Cıvata ile kasaya 1.234,5 Gold yazıldı. Eski DataService yüklemede 1.234 döndürdü. Yeni BaseFloors_Test bu hatayı eski kodda yakaladı. Artık yalnız Bank alanı, sayı ve sınır denetiminden sonra kesrini koruyor. Gelir, tahsilat, fiyat, kat koşulları, kayıt yapısı ve DataVersion değişmedi.
- İki yönde de çıkışta ve dönüşte kasa **1.234,5**, açık kat **3**, yuvalar **1 bolt, 9 tinker, 26 rusty** ve boşta **1 gizmo** idi. Dönüşte elde model yoktu. Studio her yeni bağlantıya farklı kimlik verdi. Ayrılan oyuncunun bellekteki son kaydı yeni test kimliğine kopyalandı ve normal yükleme yolundan okundu. Aynı hesapla canlı yeniden giriş denenmedi.
- İlk çok oyunculu turda hata kaydı yoktu. Düzeltme sonrası son istemci açılırken Roblox CoreGui ve StarterScript içinde CreatorType ve buna bağlı modül yükleme hataları görüldü (13 kayıt). Bu istemcinin profil ve model kontrolleri tamamlandı. Proje betiklerinde hata görülmedi.
- **Doğrulama** — Derleme tamamlandı. Kaynak eşleşmesi 55/55, luacheck 55/55, Studio UnitTest 77/77. Test kopyası kaydedilmedi, açık Studio sayısı 0.

### C · Sekiz dolu üs

İki istemci ve altı ek test profiliyle her üste 26 robot yerleştirildi. İki oyuncu aynı anda birer robot taşıdı. Her istemcide 208 stand robotu ve eldeki iki model görüldü. BasePart sayısı üslerde **3.099**, tüm Workspace içinde sunucuda **3.767**, her istemcide **3.785** idi.

1096 × 663 Studio görüntüsünde iki istemci eşzamanlı ölçüldü. Ortalama FPS, PreRender kare sayısının toplam süreye bölümüdür. Anlık minimum en uzun kare süresinin tersidir. Son sütun yaklaşık birer saniyelik tam örneklerin en düşüğüdür.

| Kamera ve son görüntü alınan istemci | Ölçülen | Kare / saniye | Ort. FPS | Min. FPS | En düşük 1 sn FPS |
|---|---|---:|---:|---:|---:|
| Yakın açı, B | A | 247 / 10,001 | 24,70 | 14,62 | 14,98 |
| Yakın açı, B | B | 599 / 10,004 | 59,88 | 28,61 | 58,14 |
| Genel görünüm, A | A | 601 / 10,013 | 60,02 | 46,74 | 59,96 |
| Genel görünüm, A | B | 151 / 10,059 | 15,01 | 14,46 | 14,98 |
| Genel görünüm, B | A | 282 / 10,010 | 28,17 | 14,42 | 14,98 |
| Genel görünüm, B | B | 601 / 10,009 | 60,05 | 31,32 | 59,90 |

[Sekiz dolu üs](gorseller/test-V1-dolu-usler.png). Aynı açıda son görüntüsü alınan istemci yaklaşık 60 FPS verdi. Diğer istemci daha düşük hızda çalıştı. Bu ölçümler sekiz gerçek istemci veya fiziksel telefon performansını göstermiyor.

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

## 16 Aralık 2026 · [yagiz] Görselli robot envanteri

- [x] Alt çubuk artık robotların kendi modellerini gösteriyor. Seçilen kutu altın çerçeveli. Tek robot için adet rozeti gizli. Boş yuvalar yer kaplamıyor.
- [x] Test edildi — Studio’da 21 robotun önizlemesi beş sayfada kontrol edildi. Aynı tipte yenileme modeli korudu. PC ve yatay iPhone 17 Pro emülasyonunda sayaçlar açık kaldı. Dokunmayla dördüncü robot seçildi. Birim testleri 66/66, kaynak eşleşmesi 52/52.
- [ ] Test edilmedi — Yeni görsellerle fiziksel cihaz ve tablet kontrolü.

## 16 Aralık 2026 · [yagiz] Studio oyun döngüsü ve düzeltmeler

- [x] **Test edildi** — Ares’te araçla çıkış, 12 gizli konum, dört kazı ve teslim, kapasite varken beşinci kazının reddi. Güç 600 arttı. 31 sürüş ilerlemesiyle seviye 1’den 2’ye çıktı.
- [x] **Test edildi** — Valles 1’de yüzdürücü ve Omega ile dört robot aynı anda taşındı. Rehber SOS’tan teslim noktasına geçti. Teslim 4/4, Valles 2 açıldı. Harita kapanınca işaret sayısı sıfırlandı.
- [x] **Düzeltildi ve test edildi** — Üçten sonraki yükler aynı yuvayı kullanıyordu. Kargo ve platform artık aynı iki sıralı hesabı kullanıyor. Tarayıcı öne alındı. Cargo_Test, 1–6 kapasiteyi ve altı platformlu aracı doğruladı.
- [x] **Düzeltildi ve test edildi** — Robot seçimi görünür sayfaya geliyor. Kullanılamayan oklar gizlendi, vurgu yazıdan çerçeveye taşındı. İkinci sayfadaki Piston standa yerleşti. Dolu standa yinelenen istek reddedildi.
- [x] **Test edildi** — İkinci ve üçüncü katın sırası, 2 ve 4 rebirth, 2.500 ve 7.500 para eşikleri, iki rampada karakter yürüyüşü, 300 para toplama ve rebirth sonrası katların korunması.
- [x] **Test edildi** — İkinci test profiliyle uzak ve yetkisiz işlem reddi, kendi arsasına ziyaret, geçersiz hedef reddi, bellekten yeniden yüklemede 1.234 kasa ve robot. İlk denemede gerçek oyuncu bekleyen istemci bildirimi test profilini reddetti. Tekrarda yalnız test profilinin ağ bildirimi atlandı.
- [x] **Test edildi** — 12 panel, açılır menü, 2 tuşuyla robot seçimi, hareketsiz sayaç (300 → 304), erken ve yinelenen ödül reddi, saatlik, günlük ve haftalık dönemlerin test verisiyle yenilenmesi. 10 araç × 3 yürüyüş takımı üretildi.
- [x] **Simülasyonda test edildi** — Sandıklar 6 anahtarı 5, 3 ve 0’a düşürdü. Sabit tohumlu 100.000’er örnekte anahtar 503 kez çıktı. Kızıl Kum 60.292 / 29.791 / 9.917, Kutup Işığı 45.224 / 34.917 / 19.859, Phobos 55.012 / 30.040 / 14.948. Sıra oyun tablosundaki ödül sırasıdır. Dağılım deneyinde ödül verilmedi.
- [x] **Düzeltildi ve test edildi** — iPhone 17 Pro (750 × 381) ve iPad A16 (1179 × 819) yatay Studio emülasyonunda sayaçların üzerine gelen robot çubuğu ayrıldı. Çubuk gövdesi ile sayaç paneli arasında 21 ve 27 piksel ölçüldü. Telefonda sayfa geçişi ve tablette dokunarak seçim çalıştı. Üste hareketsiz örnekler telefonda 60, tablette 53–60 FPS gösterdi. Bunlar bilgisayarın Studio değerleri.
- [x] **Test edildi** — Test kopyasında grafik kalite girdisi 10 → 1 → 10 yapıldı. Altı parçanın altısında renk değişimi durdu ve geri geldi. Gölgeler de kapandı ve açıldı. Kullanıcının grafik tercihi değiştirilmedi.
- [x] **Test edildi** — Son sürümde Studio 66/66, Lua denetimi 52/52. Oyun dosyasındaki 52 kaynak depoyla eşleşiyor. Geçici test kodu çıkarıldı. Studio’nun tr-tr tarih yapılandırma uyarısı görüldü. Oyun betiklerinden hata kaydı çıkmadı.

### Yapılacaklar

- [ ] **Test edilmedi** — İki ayrı istemciyle karşılıklı arsa ziyareti ve izinler, sekiz oyuncu yükü, gerçek yeniden bağlanma.
- [ ] **Test edilmedi** — Fiziksel telefon ve tablette çift parmak zoom, uzun süreli FPS ve düşük donanım. Tüm araç ve kozmetik kombinasyonlarının görsel kontrolü.
- [ ] **Test edilmedi** — Bütün rotaları elle sürme, gerçek gece yarısı, canlı ödeme ve kalıcı veri deposu. Otomatik seferlerde karakter hedeflere taşındı, test profilleri bellekte tutuldu.
- [ ] **Yapılacak** — Ortak entegrasyon için önce iki istemcili arsa testini tamamla, sonra master birleştirmesini değerlendir.

## 2026-12-14 · [yagiz] · N3-1 Üs rampası karakteri kapattığında yerel görünümü düzelt
[x] BaseVisibility.client.lua kamera ile karakter arasındaki rampayı yerel olarak saydamlaştırıyor. PC ve telefon emülatörü denendi. Fiziksel cihaz denenmedi.
- N1’deki sorun [önce](gorseller/test-N1-rampa.png) ve [sonra](gorseller/test-N3-rampa.png). Karakter gövdesine veya başına görüşü engelleyen rampada korkuluk da saydamlaşıyor ve yön levhası geçici olarak gizleniyor. Üs dışındayken görüş sorgulanmıyor.
- Geçici test kopyasında (−86,8 / 18,3 / 106) noktasında [telefon emülatöründe](gorseller/test-N3-mobil.png) rampa ve korkuluk yerel saydamlığı 0,84 oldu. İkinci kat rampası 0 kaldı. [X = −76 konumunda](gorseller/test-N3-normal.png) saydamlık 0 oldu, levha yeniden açıldı. CanCollide her iki ölçümde de açık. Kontrollü kamera ve konumlar yalnız test kopyasındaydı.
- 44 kaynak XML ile eşleşti. Luacheck geçti. Studio UnitTest 60/61, bilinen fx_neon ve fx_smoke hatası. Test pencereleri kapatıldı. Ekonomi, hareket ve kayıt yapısı değişmedi.

## 2026-12-14 · [yagiz] · N2 Genel sohbet etiketleri ve üs ziyareti kontrolleri
İki istemcide karşılıklı ziyaret ve yerel VIP/MVP etiketleri doğrulandı. Mesajın karşı istemciye ulaşması doğrulanmadı. UnitTest 60/61, bilinen fx hatası.
- Derleyici ve Rojo projesi TextChatService kullanıyor. Progress yalnız RBXGeneral mesajlarına etiket ekliyor. Studio test kopyasında ShopService.DebugGrant ile [Player1 MVP](gorseller/test-N2-Player1.png) ve [Player2 VIP](gorseller/test-N2-Player2.png) mesajları kendi ekranlarında Success döndü. Her iki ekranda yalnız kendi mesajı kayda geçti. Gerçek hesaplar arası teslim ve Rojo senkronu denenmedi.
- Main.server içinde zaten mevcut olan Studio −1000…−1 istisnası Security.IsValidVisitUserId fonksiyonuna taşındı. Üç yeni test geçti. Canlıda negatif kimlikler reddediliyor.
- İki yerel istemci Request üzerinden karşılıklı VisitBase çağırdı. İkisi de hedef arsanın merkezinden 36,19 stud uzaktaki girişe ulaştı. Yabancı aracın şasisiyle BoardVehicle, misafirde boş olan ev sahibi yuvası için RemoveBot ve kat 2 açılmadan UnlockFloor(3) reddedildi. Sunucu iki ev sahibinin de robot, kat ve aracını koruduğunu doğruladı. Kat ve yuva işlemleri yalnız çağıranın profiline bağlı.
- Derleme, luacheck ve XML kaynak eşleşmesi geçti. Config_Test fx_neon ve fx_smoke için başarısız. Geçici istemciler ve sunucu kapandı.

## 2026-12-14 · [yagiz] · N1 PC ve telefon emülatöründe Ares ve katlı üs testi
PC ve iPhone 17 Pro emülatöründe birer robot teslim edildi. Rampa görüşü N3-1 için açık. Fiziksel telefon ve sekiz gerçek istemci denenmedi.
1. İyi. Garaj ve üslerde hız 28, zıplama kapalı. Arada hız 16 ve zıplama açık. Sunucu durumları okundu.
2. İyi, kısmi rota. Menüden görev aldım, yürüdüm, kendi aracımla hareket ettim, SOS robotunu aldım, geri viteste teslim alanına döndüm, 1/3 sonrası üsse döndüm. PC ödülü 187 Gold. Yön ve süreleri operatör seçti. Geçici kopyada yardımcı giriş betiği hareket girdisini basılı tuttu ve emülatör istemlerini tetikledi. Konum atama veya otomatik bitirme yok. Tam 3/3, fiziksel dokunmatik sürüş denenmedi. [Araç](gorseller/test-N1-park.png) · [Mars](gorseller/test-N1-mars.png) · [Teslim](gorseller/test-N1-teslim.png) · [Dönüş](gorseller/test-N1-donus.png) · [Mobil](gorseller/test-N1-mobildonus.png)
3. Kötü, N3-1. İki cihaz profilinde RRDebug ile 50.000 Gold ekleyip katları sırayla açtım, rampaları zıplamadan çıktım, 9 ve 17 numaralı yuvalara robot yerleştirdim. İkinci katta üçüncü kat rampasının altında karakter kapanıyor (x −87, z 106). [PC](gorseller/test-N1-rampa.png) · [Telefon](gorseller/test-N1-mobilrampa.png) · [Kat 3](gorseller/test-N1-mobilkat3.png)
4. İyi. 8 açık katlı üs, her birinde 26 kopya robot modeli. Sabit geniş açı, 6 sn ısınma ve 12 sn RenderStepped. [PC 1452×764](gorseller/test-N1-yuk.png) 59,99 FPS, [emülatör 750×381](gorseller/test-N1-mobilyuk.png) 60,00 FPS. Görüntü yükü, gerçek çok oyunculu ağ veya telefon GPU ölçümü değil.
5. İyi, ön değerlendirme. 0,5 Gold/sn sıradan robotlarla dolu 8 ve 16 yuvada yalnız aktif üs üretimiyle 10.000 ve 30.000 Gold yaklaşık 42 ve 63 dk gerektiriyor. x2 Gold bu hedefe doğrudan katkı sağlıyor. Uzun oturumda ekonomi testi yapılmadı. Fiyatlar değişmedi.

# 14 Aralık 2026 · [yagiz] · Y4 podyum kontrolü

- Tek geçici Studio Play kopyasında beş yüzeyin konumu, yönü ve katı paneli doğrulandı. Podyumlar önden 2–1–3 sıralı. Döndürülmüş silindirlerin dünya eksenindeki yüksekliği hesaba katıldığında tüm süsler 4,7 stud sınırının altında.
- Y4verified çıktısı 105 sabit dekor parçası (önceden var olan 10 parça dahil) ve 10 gölgesiz spot gösterdi. Dekorların çarpışma, dokunma, sorgu ve gölge özellikleri kapalı. Pano verilerine müdahale edilmedi.
- 1452 × 764 masaüstü Studio görüntüsünde 3 saniye ısınmanın ardından 18 saniye RenderStepped ortalaması 59,73 FPS. Bu ölçüm yalnız pano görünümlerini kapsıyor. Fiziksel telefon ve sekiz dolu üs denenmedi.
- 42 kaynak derlenmiş XML ile eşleşti. Geçici kamera ve denetim betikleri dağıtımda yok. Son turda CreatorError görülmedi. 58 birim testinin 57’si geçti. Config_Test içindeki fx_neon ve fx_smoke sıfır olasılık hatası önceki sürümden devam ediyor.

# 13 Aralık 2026 · [yagiz] · Uzay limanı ve sıralama

- Studio Play geçici kamera kopyasında PORTCHECK 356 dekor parçası ve 8 üs bildirdi. İlk iki z merkezi 106 ve 230. Üstten yerleşim ve bulvar iki yönden incelendi.
- PORTBOARDS 5. Beş pano da merkeze dönük. Bir uçta rebirth, güç, Gold ve diğerinde kurtarma, süre başlıkları okundu. Oyun betiği hatası görülmedi.
- Değişen 6 Lua dosyası tools/luacheck.py kontrolünü geçti. Derlenmiş XML içindeki 40 kaynak src ile eşleşti. Geçici kamera betiği dağıtıma eklenmedi.
- Tam birim paketi, canlı global veri ve fiziksel mobil FPS bu turda sınanmadı. Sonraki kontrol mobilde bulvar boyunca kare süresi.

# 13 Aralık 2026 · [yagiz] · Mars sürüşü ve kazıcı

Tek Studio penceresinde geçici test kopyasıyla denendi. Sunucu testi konumları CFrame ile değiştirdi. Bazı görevleri bitirmek ve rebirth gücünü hazırlamak için RRDebug kullanıldı. Test yardımcıları dağıtım dosyasında yok.

- Garajda avatar görünür, araç bağlı değil. Hareketsizken güç ve oyun süresi artmadı. Görev seçilip araca geçildikten sonra 4 saniye beklerken görev başlamadı. 4 stud hareket sonrası Ares başladı.
- Ares'te SOS üzerinde kimlik veya nadirlik yok. Tamirci araca alınınca 150 gösterildi, teslimde 150 ödendi. Dönüşte avatar yaya, WalkSpeed 16. Sürüşte 2,01 XP ölçüldü. Valles'te efsanevi robot da SOS olarak göründü ve görev 4/4 bitti.
- İlk iki üssün arka duvarları x = -40, z = 68 ve 206, yönleri karşılıklı. Kendi üssüne geçiş çalıştı.
- Tezgâh bir çalıştırmada 10 saniyede 10 güç verdi ve durdu. Rebirth sonrası güç 0, sayaç 1, çarpan ×1,5 oldu. fx_rebirth ve ikinci tezgâh açıldı. Tekrar denemesi 1100 güç şartıyla reddedildi.
- Studio birim testleri 48/49. Üç yeni MarsRescue testi geçti. Önceden var olan Config_Test hatası fx_neon ve fx_smoke için sıfır düşme ağırlığıyla ilgili. tr-tr yerel ayar uyarısı görüldü. tools/luacheck.py kontrolü 16 dosyada geçti.
- Fiziksel mobil cihaz, FPS, çok oyunculu oturum ve canlı kayıt denenmedi.

# 13 Aralık 2026 · [yagiz] · M3 iki oyunculu Studio testi

98000c0 üzerinde iki tur, her turda bir yerel sunucu ve iki istemci. Alttaki koyu kutu, geçici test kopyasındaki olay kaydıdır. Oyun kodu değişmedi. Studio kaydedilmeden kapatıldı.

1. **Nadir robot duyurusu kısmen doğrulandı.** Player1 için RRDebug ile rare legendary ve finish çalıştı. İki istemci de ilk turda Ember, ikinci turda Nova için x_rare aldı. [Player2 ekranında Nova şeridi](gorseller/test-2p-nova.png) göründü. [Player1 olay kaydı](gorseller/test-2p-chat.png) mevcut. Geçici görünürlük kontrolü ScreenGui.Visible okurken hata verdiği için Player1 şeridi ayrıca doğrulanamadı.
2. **Üs ziyareti yerel testte başarısız.** [Panelde](gorseller/test-2p-panel.png) Player2, Player1 arsasını seçti ama ışınlanmadı. İki yönde de [VisitBase false](gorseller/test-2p-visit.png) döndü. Main.server.lua satır 378 en az 1 bekliyor. Studio kimlikleri −1 ve −2. Player2 için RemoveBot(1) reddedildi ve Player1 yuvasında Atlas kaldı. Bu çağrı kendi boş yuvasını hedeflediğinden ziyaret sırasında başkasının robotuna müdahale engeli doğrulanamadı. Pozitif kimliklerle tekrar denenmeli.
3. **Ortak kurtarma geçti.** RRDebug community ardından Community.Deliver ile iki oyuncudan sırayla 15 katkı verildi. Sayaç 15 ve 30 oldu. Sunucuda iki bakiye de 425 arttı, eğitim çarpanı 1,5 oldu. [Player1](gorseller/test-2p-chat.png) ve [Player2](gorseller/test-2p-reward.png) community_paid aldı. Teslimler servis üzerinden simüle edildi.
4. **Sohbet etiketleri başarısız.** İlk turda CoreGuiChatConnections hatası vardı. İkinci turda Player1 RRDebug ile MVP, Player2 DebugGrant ile VIP aldı. [İki yerel sohbet mesajında](gorseller/test-2p-chat.png) yalnız oyuncu adları çıktı. [Karakter üstünde MVP](gorseller/test-2p-reward.png) görünüyor. Kopya LegacyChatService kullanıyor, RBXGeneral yok. Progress.client.lua satır 1747 etiketleri TextChatService.OnIncomingMessage ile ekliyor.

# Test listesi (Studio'da F5 ile)

İşaretli olanlar 12 Aralık 2026'da Studio'da denendi. Rubble Run tamamlama ve Flood Zone testlerinde
robotlar arası geçiş için komut satırından ışınlama kullanıldı; kurtarma ve teslim gerçek E tuşuyla yapıldı.
Ölçülen hızlar: tekerlekle suda 8.1 (18 x 0.45), yüzdürücüyle suda 18.

## Garaj
- [x] Oyun açılınca robot görünür, para 350, seviye 1
- [x] Studio'da "kayıt çalışmıyor" uyarısı çıkar (API kapalıyken beklenen davranış)
- [x] Garaj > Yardımcı > Impact Shield satın al: para 350 → 0, buton TAK olur
- [x] TAK: kart yeşil çerçeve, TAKILI olur
- [x] Parası yetmeyen parçayı almaya çalış: "Paran yetmiyor" uyarısı, para değişmez
- [ ] Her sürüş/motor/alet parçasında robot görünüşü değişiyor mu

## Rubble Run
- [x] Görevler > Başla: oyuncu kendi alanına ışınlanır, HUD ve batarya sayacı çalışır
- [x] Enkazda yavaşlama
- [x] SOS robotunun yanında "Rescue" (E) çıkar, robot üste biner, Taşınan 1/1
- [x] Güvenli bölgede "Deliver" (E): +$150, Kurtarılan +1
- [x] Garaja dön: görev sonu penceresi, garaja ışınlanma
- [x] 3 robotun hepsini teslim et: +$200 bonus, FLOOD ZONE açılır
- [x] Batarya bitince: "BATARYA BİTTİ", teslim edilen para kalır
- [x] Kapasite doluyken ikinci robotu almaya çalış: "Kapasite dolu"

## Flood Zone
- [x] Rubble Run bitince kilit açılıyor mu
- [x] Tekerlekle suda belirgin yavaşlama, Amphibious Floats ile normal hız
- [ ] 4 robot + $320 bonus

## v0.2: AFK ve gelişim
- [x] Günlük ödül: "GÜN 1: $150" tıklanınca +$150, düğme "YARIN" olur
- [x] Robot paneli 4 özelliği, seviyeyi, XP çubuğunu ve işçi gelirini gösterir
- [x] Motor Test Bandı'na girince alttaki eğitim çubuğu dolar (+1.0 XP/sn)
- [ ] Bir özelliğin seviye atlaması (ilk seviye 30 sn), "SV 2 oldu" bildirimi, hızın artması
- [x] İşçi robotlar: 10 kurtarılan robotla dakikada +$10
- [x] 5. dakika hediyesi: +$100, sayaç sonraki hediyeye geçer
- [ ] 10/20/30/45/60. dakika hediyeleri

## v0.2: Engeller ve seviyeler
- [x] Görev kartında seviye seçici ve gereksinim listesi (yeşil ✓ / kırmızı ✗)
- [x] 30° tepe: tırmanma 32° ile çıkılıyor, 20° ile rampanın dibinde kalıyor
- [x] Enkazlı oda: Güç 1 iken "Güç 2 gerekiyor", Güç 2 ile enkaz dağılıyor, odaya girilip robot alınıyor
- [x] Robot oda duvarının içinden geçmiyor (duvarın önünde duruyor)
- [x] Derin su: yüzdürücü yokken şamandıra hattında durur, yüzdürücüyle adaya gidip robot alınır
- [x] E yazıları ve istasyon tabelaları Türkçe
- [ ] SV2+ görevi baştan sona bitirme, sonraki seviyenin açılması, ödülün %30/seviye artması
- [ ] Eski (v1) kaydın v2'ye taşınması (yayınlanmış oyunda)

## v0.3: Parametreler, ödüller, dronlar
- [x] Robot panelinde 6 satır (Kullanım, Maşa yeni)
- [x] Kullanım: robot anında dönmüyor, D ile yavaşça sağa dönüyor, W ile kamera yönüne dönüp hızlanıyor
- [x] Maşa 5: robotun üstünde 2 taşıma yuvası, görev HUD'unda "Taşınan 0/2"
- [x] Robot seviye kartları sırayla çıkıyor, para/boya/dron/unvan/dron yuvası veriliyor
- [x] Koleksiyon: kilitli/açık boyalar, TAK ile robot rengi değişiyor
- [x] Keşif Dronu robotu takip ediyor, görevde en yakın SOS robotuna noktalı yol çiziyor
- [x] Görev kartında Batarya ve "aynı anda N robot" sarı "önerilen" satırı
- [x] Görev sonu: 3 yıldız şeridi, yıldız parası
- [x] Günlük görev sayaçları (görev bitir, robot kurtar) ilerliyor
- [x] Ürün ID'leri boşken MAĞAZA düğmesi gizli
- [x] Günlük sandık açma (3 görev bitince), ikinci basışta "zaten açtın"
- [x] Kıvılcım dronu satın alma, yuva doluyken değiştirme (2. yuva SV15 denenmedi)
- [x] SV4 görevde ikili robotlar, ikisini birden taşıma
- [ ] Tek seferde 2 teslim yıldızı (teslim edilmedi)
- [x] Taşıma doluyken yolun güvenli bölgeye dönmesi
- [x] Yeni oyuncu rehberi ve GÖREVLER düğmesinin yanıp sönmesi
- [x] Slalom istasyonunda gerçek seviye atlama ve robot seviye ödülü
- [ ] Sesler (kulakla dinlenmedi)
- [ ] İsim/unvan etiketi (2. oyuncuyla bakılmalı)
- [ ] Robux: test ID'siyle Studio test satın alması, `ProcessReceipt`, aynı fişin iki kez işlenmemesi
- [ ] v2 kaydın v3'e taşınması (yayınlanmış oyunda)

## v1.1: İlk 10 dakika
- [x] Yeni oyuncuda sol altta "ÇAYLAK KURTARICI 1/10" kartı, GÖREVLER düğmesi yanıp sönüyor
- [x] Görev başlat / 3 robot / görevi bitir adımları sırayla geçiyor, paralar doğru ($350 → $1525)
- [x] Eğitim adımında yol izi en yakın istasyona gidiyor
- [x] Görev bitince mor "Seri" şeridi 45 sn geri sayıyor
- [x] Oturum 3 dk ileri sarılınca ısınma +%10 ve kırmızı ACİL ÇAĞRI şeridi
- [x] Acil çağrıda başlatılan görev x2.20 (robot başı $330, bonus $440), sonuç penceresinde nedeni yazıyor
- [ ] Zincirin 5-10. adımları ve sondaki Keşif Dronu kartı (baştan sona oynanmadı)
- [ ] İlk 3 dakikadaki "Isınma ... sonra başlıyor" satırı (görülmedi)
- [ ] Gerçek bir yeni oyuncunun 10 dakikayı geçip geçmediği (yayından sonra Creator Dashboard > Analytics: oturum süresi)

## Kayıt ve sıralama (oyun yayınlandıktan sonra)
- [ ] Studio API erişimini aç, para kazan, çık, gir: para duruyor mu
- [ ] Sıralama sekmesi "GLOBAL" başlığıyla doluyor mu
- [ ] İki sunucuda aynı anda girince ikincisi "verin başka sunucuda açık" diyor mu

## Mobil ve çok oyunculu
- [ ] Studio > Test > Cihaz: telefon görünümünde düğmeler okunuyor ve basılıyor mu
- [ ] Test > Sunucu + 2 oyuncu: herkes kendi alanına gidiyor mu, alanlar karışmıyor mu

## Birim testleri (12 Aralık 2026)
- Yer: `src/tests/` → Studio'da `ServerStorage.UnitTest`. Oyuncuya kopyalanmaz.
- Çalıştırma: Play'e bas, sunucu komut satırında `require(game.ServerStorage.UnitTest.RunUnitTest)()`. Sonuç Output'ta `[PASS]`/`[FAIL]` ve `[SUMMARY]` satırlarıyla çıkar.
- Kapsam (31 test):
  - `Config_Test`: nadirlik olasılıkları, robot ve tank listeleri, "Robux tankı bedava tanktan güçlü değil", rebirth ve güç formülleri, kutu olasılıkları, ödül listeleri, üs yeri sınırı, "Robux ile kutu satılmaz".
  - `Strings_Test`: her İngilizce metnin Türkçesi var mı, `%d`/`%s` iki dilde aynı mı, Config adları iki dilde dolu mu.
  - `ProgressService_Test`: robot zarı. Tohumlu, 20.000 atışla dağılım ve kutu alt sınırı kontrol ediliyor.
- Config'e robot, tank, kozmetik ya da ödül eklenince testleri çalıştır.
- 12 Aralık sonucu: 30/31 geçti. Kırmızı olan test gerçek bir sorun gösteriyor: `fx_neon` ve `fx_smoke` elde edilemiyor. Ayrıntı `GITHUB-TARAMA-2026-12-12.md`'de.

## Statik denetim (Studio açmadan)
Araçlar projeye kurulu değil. Gerektiğinde geçici bir klasöre indirilir (Alaz onayıyla, resmî GitHub sürümleri):
```
gh release download --repo luau-lang/luau -p luau-windows.zip
gh release download --repo Kampfkarren/selene -p "selene-*-windows.zip"
```
- `luau-analyze --formatter=plain <src dosyaları>`: Roblox tip tanımları olmadan çalışır. "Unknown global" ve "Unknown type" satırları beklenen gürültü; geri kalan satırlara bak. Özellikle `MisleadingAndOr` gerçek hata demektir.
- `selene src`: proje kökündeki `selene.toml` (`std = "roblox"`) kullanılır. İlk çalıştırmadan önce `selene generate-roblox-std` gerekir.

## Kamera sarsıntısı (Feel.client.lua)
- Studio test kancası (istemci komut satırı): `game.Players.LocalPlayer:SetAttribute("FeelTest", "rebirth")`. Değerler: `complete`, `debris`, `rebirth`, `epic`, `legendary`, `mythic`, `secret`.
- 12 Aralık ölçümü (masaüstü):
  - Sarsıntı sırasında en büyük açı: rebirth 1,1°, efsanevi 1,0°, görev bitişi 0,5°.
  - Bittikten sonra kalan kayma: 0,3°'nin altında; konum kayması 0.
  - Gerçek rebirth (`RRDebug` ile) sarsıntıyı tetikledi (1,2°).
- İlk sürümde sarsıntı birikiyordu ve kamera 77° kaymış kalıyordu. Düzeltildi: önceki sarsıntı, varsayılan kamera çalışmadan önce geri alınıyor.
