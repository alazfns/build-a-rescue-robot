# Yağız • Koloni ve Mars | 14 Aralık 2026

## 17 Aralık 2026 · [yagiz] Küçük ekranlar ve üs hız bantları

- [ ] Mars’a varınca sinyal göstergesini ve sinyal takip etme gereğini kaldır. Çocuklar ilk kazı yerini yazı okumadan bulabilsin. Öneri olarak en yakın kazı noktasına yönelen bir ok ve hedefte kürek simgesi kullan.
- [x] Robotlarım kısayolu kaldırıldı. Envanter korundu. Kat satın alma üs girişlerindeki basılı tutma işlemine taşındı. Mars paneli, dönüş düğmesi ve menüler küçültüldü. Başlangıçta üst üste gelen iki bildirim kaldırıldı. Üs yollarına üç hız bandı eklendi.


- [x] Studio’da test edildi. 77/77 kontrol geçti. Bantlarda hız 44, çıkışta 28. İki kat açıldı. Mars paneli 271 × 67, dönüş 100 × 40. Bildirimle arada 22 piksel kaldı.
- [ ] Fiziksel telefon, tablet ve misafir arsasında kat istemi kontrolü yapılacak. Bantlar yaya hızını artırıyor. Hareketli bant animasyonu eklenmedi.

## 17 Aralık 2026 · [yagiz] İlk üç dakika

- [x] Test edildi — İlk kurtarmasını yapmamış oyuncular için kapatılabilir Türkçe ve İngilizce rehber eklendi. Kamera yönüne göre ok, kendi aracını işaretleme, sürüş, sinyal, kazı, teslim ve yerleştirme adımları var. İlk yerleştirmede veya 180 saniye sonunda kapanıyor.


## 17 Aralık 2026 · [yagiz] Dolu üslerde istemci yükü

- [x] Test edildi — Stand komutları yalnız oyuncunun arsasında güncelleniyor. RobotCarry oyuncu listesini her karede kopyalamıyor. Boşta duran oyuncular için kol ve gövde araması atlanıyor.


## 17 Aralık 2026 · Son kontrol ve Alaz’a notlar

- [x] Üç kumulda önceki ve yeni sürüm karşılaştırıldı. Başlangıç aracı tüm geçişleri tamamladı. PC’de iki sürüm de yaklaşık 60 FPS verdi. [Ölçümler](TEST.md).
- [x] iPhone 17 Pro emülasyonunda azaltılmış efektler ve sürüş ekranı kontrol edildi. Fiziksel cihaz ölçümü açık.
- [x] Tek dosyalık sürümü açarken çıkan aydınlatma geçiş penceresi giderildi. Son oyun dosyasındaki 55 kaynak doğrulandı.

### Alaz’a önerilen test sırası

- [x] **İki ayrı istemci** — V1’de karşılıklı ziyaret, taşıma ve bırakma, stand, kat, kasa ve araç izinleri denendi. Her iki oyuncu da sırayla robotla ayrıldı. Elde model kalmadı, arsa boşaldı. [Sonuçlar](TEST.md).
- [x] **Bellek deposuyla yeniden bağlanma** — V1’de iki profil de yeni Studio istemcisine yüklendi. 1.234,5 Gold, üç kat, üç yerleşim ve boşta bir robot korundu. Elde kopya kalmadı.
- [ ] **Fiziksel telefon ve tablet** — On dakikalık sürüşte FPS düşüşünü ve ısınmayı kontrol edin. Kartta uzun basış, çift parmak zoom, kazı, teslim ve dönüşte envanteri deneyin. Cihaz modeli ve grafik seviyesini kaydedin.
- [x] **Yük** — V1’de sekiz dolu üste iki istemci eşzamanlı robot taşıdı. [Parça sayıları ve FPS](TEST.md).
- [ ] **Birleştirme** — master birleştirmesini değerlendirin.

## 17 Aralık 2026 · [yagiz] Stand işlemleri ve kayıt kontrolü

- [x] **Düzeltildi ve test edildi** — BaseService artık ölü, araca binmiş veya Humanoid bileşeni olmayan karakterlerin standı değiştirmesini engelliyor. Gecikmiş yerleştirme ve geri alma istekleri yakındayken de reddedildi. Yürürken yerleştirme ve geri alma çalıştı.
- [x] **Test edildi** — BaseFloors_Test içinde iki ayrı test profili kullanıldı. Misafir birinci arsadaki robotu alamadı ve boş standa robot yerleştiremedi. Bellekteki profil yeniden yüklenince kasa 1.234 ve ilk yuvadaki Cıvata korundu.
- [x] **Test edildi** — Studio Play’de iki rampanın başına ayrı ayrı konumlandırılan karakter her iki sahanlığa yürüdü. Başlangıç aracına binince eldeki robotun sunucu bilgisi temizlendi. Ares’te dört kazı ve teslim tamamlandı. Kazı ve teslim noktaları arasında test kodu karakteri taşıdı.
- [x] **Doğrulandı** — Studio 76/76, Lua denetimi 55/55. Derlenen oyun 55 kaynağın tamamıyla eşleşti. Canlı veri deposu kullanılmadı.
- [x] **V1’de denendi** — İki bağımsız istemciyle karşılıklı ziyaret ve robot taşırken istemcinin ayrılması doğrulandı.


Tik, kod değişikliğinin tamamlandığını gösterir. Oyun içi sonuçlar her satırda ayrıca belirtilir.

## 16 Aralık 2026 · [yagiz] Görselli robot envanteri

- [x] Alt çubuk artık robotların kendi modellerini gösteriyor. Seçilen kutu altın çerçeveli. Tek robot için adet rozeti gizli. Boş yuvalar yer kaplamıyor.
- [x] Test edildi — Studio’da 21 robotun önizlemesi beş sayfada kontrol edildi. Aynı tipte yenileme modeli korudu. PC ve yatay iPhone 17 Pro emülasyonunda sayaçlar açık kaldı. Dokunmayla dördüncü robot seçildi. Birim testleri 66/66, kaynak eşleşmesi 52/52.
- [x] Z1’de iPad A16 emülasyonunda yerleşim kontrol edildi.
- [ ] Denenmedi — Fiziksel telefon ve tablet.

## Koloni ve üsler

- [x] Hangar iki yana açıldı. Mars terminali kaldırıldı. Tabela, mekik ve koloni yerleştirildi. — Test edildi. Spawn ve tabela görüldü. Yan alanlar gezilmedi.
- [x] Harita, yollar ve üs aralıkları genişletildi. Sıralama panoları taşındı. — Test edildi. 8 arsa ve 100 stud orta açıklık. Panolar gezilmedi.
- [x] Duvar, kapı ve koloni yapılarının çarpışma ayarları düzenlendi. — Test edildi. 57 duvar ve kapı parçasının çarpışması açık. Yağız oyun içinde duvarlardan geçilemediğini doğruladı.
- [x] Yaya zıplaması açıldı, araçta kapalı. Kamera mesafesi 8–14 stud aralığına ayarlandı. — Test edildi. Yaya zıplama açık, araçta kapalı. Yağız yaya zıplamasını ve fare tekerleğiyle uzaklaşma sınırını doğruladı.
- [x] Grafik düğmesi kaldırıldı. Efektler Roblox grafik ayarını izliyor. — Test edilmedi
- [x] Katlar yükseltildi. Robot yuvaları yanlarda. Kilitli katlar gizli. — Test edildi. Gizli katlar ve 26 yuva. Rampa yürüyüşü denenmedi.
- [x] 2. kat için 2 yeniden doğuş ve 2.500 para, 3. kat için 4 yeniden doğuş ve 7.500 para gerekiyor. — Test edildi. Eksik para, sıra ve yeniden doğuş sınırları geçti.
- [x] Üs sahibi zemindeki kasa basamağına basarak gelir alıyor. — Test edildi. Basamak 300 para aktardı.
- [x] Robot seçimi 1–5 çubuğunda. Elde taşıma ve yuvaya yakından yerleştirme eklendi. — Test edildi. Yakın yerleştirme, kaldırma, uzak istek reddi ve çubuk görünürlüğü geçti. Elle seçim denenmedi.

## Görevler ve ödüller

- [x] Her saat otomatik üç görev, tamamlayınca para ve üçü bitince açılabilen sandık. — Test edildi. Saat dönemi değişimi benzetildi.
- [x] Günlük 8 ve haftalık 40 robot teslimi için 800 ve 4.500 para. — Test edildi. Ödeme, tekrar ödeme engeli ve ayrı dönem sıfırlamaları geçti.
- [x] Günlük oynama ödüllerinin bekleme aralıkları üçer kez 5, 10, 15 ve 20 dakika. — Test edildi. 12 aralık ve ilk ödülün erken ve çift alınma engeli geçti.
- [x] Sürüşte aynı anda altı özellik yerine bir özellik XP alıyor. — Test edildi. 31 ek sürüş adımında seviye 1’den 2’ye çıktı.
- [x] Teslim başına temel 25 güç. Araç ve yeniden doğuş çarpanları uygulanıyor. — Test edilmedi
- [x] Kazı başına %0,5 anahtar kutusu şansı. Anahtarlar kayda dahil edildi. — Test edildi. Anahtar kaydı geçti. Rastgele düşüş oranı ölçülmedi.
- [x] Hangarda Kızıl Kum (1), Kutup Işığı (2) ve Phobos (3 anahtar) sandıkları. Ödül olasılıkları sandıkların üzerinde. — Test edildi. Üç etkileşimde 6 → 5 → 3 → 0. Ödül dağılımı ölçülmedi.

## Mars

- [x] Kendi aracına binip ilerleyince açık en yüksek Ares seviyesine çıkış. Görev seçimi, ışınlanma uyarısı ve acil çağrı kaldırıldı. — Test edildi. Görev seçmeden araçla harekette Ares başladı.
- [x] Y2 · Ares 420 × 420 stud. Krater, bazalt geçidi, kumul, eski istasyon ve uzaktan görünen yeşil teslim kapısı. — Studio’da görsel olarak incelendi.
- [x] Y2 · 34 adaydan 12 gizli kazı yeri, boş izler, üç kademeli sinyal ve 12 stud mesafede kazı istemi. Robot kazı anında sunucuda seçiliyor. Sefer sınırı dört.
- [x] Robotun adı ve teslim değeri kazıda gösteriliyor. Ödeme ve envantere ekleme teslimde. — Test edildi. Sunucuda ad ve değer üretildi, dört teslim sayıldı. Ekrandaki metin doğrulanmadı.

## Menü ve görünüm

- [x] Garaj, robot, üs ve yeniden doğuş sabit. Diğer seçenekler sağa animasyonla açılıyor. — Test edildi. Dört ana düğme görüldü. Animasyon denenmedi.
- [x] Y1’de süre ödülleri, haftalık giriş, mağaza ve görevler geniş ekranda sağda, yatay telefonda üstte. Para ve kurtarma sayısı sol altta. — Studio’da denendi.
- [x] Mağazanın vitrin simgesi ve “Yakında gelecek” kartı var. — Y1’de panel açılarak kontrol edildi.
- [x] Panellere gezegen simgesi ve yeni renkler eklendi. Isınma kartı ve acil çağrı bildirimi kaldırıldı. — Test edilmedi
- [x] Anlık bildirimler sağ kenarda en fazla iki kısa mesaj olarak gösteriliyor. — Test edildi. İki kısa mesaj sağ kenarda görüldü.
- [x] Nane, Neon, Galaksi, Siberpunk ve Elmas kaplamalarına yakında renk geçişi eklendi. Düşük grafik ayarında sabit renk kullanılıyor. — Test edilmedi
- [x] Efekt izleri, petlerin gözleri, kulakları ve süzülme hareketleri yenilendi. — Test edilmedi

## Araç modelleri

- [x] Başlangıç ekskavatörü korundu. Keşif, Ağır, Kurtarma ve Askerî araçlar yeniden modellendi. — Test edildi. Model oluşturma geçti.
- [x] Siber, Plazma, Titan ve Omega için ayrı gövde, yan profil ve ışıklar eklendi. — Test edildi. Model oluşturma geçti.
- [x] Efsane Tank için katmanlı kanatlar, altın çerçeveler, güneş diskleri ve kristal burun eklendi. — Test edildi. Güneş diski parkta doğrulandı, araçla Ares turu tamamlandı.
- [x] Fabrika renkleri ve takılı yürüyüş takımı garaj önizlemesine bağlandı. — Test edildi. 10 araç × 3 yürüyüş takımı oluşturuldu. Boya ve garaj görüntüsü incelenmedi.

## Kamera düzeltmesi

- [x] Başlangıç, sunucu ve istemci kamera sınırları eşitlendi. Mars giriş kamerası yaklaştırıldı. — Test edildi. PC tekerlek girdisiyle 12,5 → 14 stud. Araçta en çok 14. Engel araya girince kamera yaklaşabiliyor.

## 14 Aralık 2026 • Studio test devri

İlk tur 55/61, son tur **62/62**. Eski kat, arsa ve ödül beklentileri güncellendi. Neon ve Duman efektleri, kutunun desteklediği Nadir sınıfına taşındı. 49 Lua dosyası yapısal kontrolden geçti ve paketle eşleşti.

Tek Studio penceresinde iki ayrı Play oturumu çalıştı. Geçici kopyalarda bellek içi kayıt, kontrollü konum değişimleri ve servis çağrıları kullanıldı. Canlı kayıt ve satın alma denenmedi. Test kodu dağıtım dosyasında yok. İlk yüklemede Studio'nun tr-tr tarih kaynağı uyarısı görüldü. Oyun betiği hatası gözlenmedi. Masaüstünde başlangıçta 43, sonrasında örneklerde 58–60 FPS görüldü. Studio kapatıldı.

### Yapılacak ve kaldığımız yer

- [x] Yağız zıplamayı, fare tekerleğiyle uzaklaşmayı ve duvar çarpışmalarını oyun içinde test etti. Üçü de geçti.

#### 15 Aralık için öncelikler

- [x] Y2 · Mars genişletildi, robot yerleri gizlendi ve dört kazı sınırı doğrulandı.
- [x] Y2 · Yatay telefonda ROBOTLARIM yazısının son harfi de sığıyor.

**Y2 denendi** — Üç ayrı seçim, başlangıç aracıyla 41,3 saniyede iki teslim, boş yer varken beşinci kazı reddi, 34 adayın yol taraması, iPhone 17 Pro simülasyonu, PC’de parça ve FPS karşılaştırması. UnitTest 65/65. [Ölçümler ve görüntüler](GUNLUK.md).

**Y2 denenmedi** — Fiziksel telefon, sekiz oyuncu ile yük testi, tüm yolların elle sürülmesi ve tam Su Baskını seferi.
- [x] Y1 · Günlük oynama ve saatlik görev sayaçları hareket beklemeden ilerliyor. Açık kart, rozet ve ödül alma durumu yenileniyor.
- [x] Y1 · Mağaza, görev ve ödül düğmeleri diğer menülerle aynı simge ve panel düzenine geçti.

**Denendi** — Studio’da 21 saniye hareketsiz bekleme, ödülün açılıp alınması, gerçek saat başında görevlerin yenilenmesi, görev ve yeniden doğuş sırasında süre, PC ile yatay iPhone 17 Pro ve iPad A16 simülasyonları. UnitTest 63/63 geçti. [Görseller ve sonuçlar](GUNLUK.md) en üstte.

**Denenmedi** — Fiziksel cihazlar, İngilizce ekranlar ve gerçek gece yarısı. Gün sıfırlaması sentetik veriyle denendi.

#### Önceki turdan kalan kontroller

- [x] Y2 · Dördüncü kazıdan sonra 1/2 yükle beşinci istek reddedildi.
- [x] Önceki turun ölçümleri ve açık kalan işler aşağıda ayrıldı.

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

#### Yağız’ın istediği geliştirmeler

- [x] **Grafik geliştirmesi** — Koloni ve Mars’ta ışığı, malzemeleri ve renkleri iyileştir. Düşük grafik ayarında da yollar ve hedefler seçilebilsin. Aynı rotada önceki ve yeni FPS değerlerini karşılaştır. _17 Aralık: yapıldı, 74/74, masaüstünde 60 FPS. Aynı rotada karşılaştırma ve düşük efektli telefon emülasyonu yapıldı. Fiziksel telefon açık._
- [x] **Envanter geliştirmesi** — Z1’de 0, 1, 5, 6 ve 21 türle sıralama, sayfa ve seçim denendi. 44 × 44 piksel oklar, model ve adet yerleşimi Studio’da kontrol edildi.
- [x] **Robotu elde tutma animasyonu** — Z2’de R6 ve R15 ile elde tutma, yürüyüş, üç katta bırakma ve iptal, ölüm, üs çıkışı ve araç binişinde temizlik denendi.
- [x] **Üs geliştirmesi** — Z2’de standlar, kat girişleri ve kasa yenilendi. Üç katta 26 yuva ve park korundu. Araç ve sergilenen robotlar hariç 98 → 78 parça ölçüldü.

#### Codex önerileri

- [x] **Yerleştirme önizlemesi** — Z2’de uygun boş standın vurgusu ve yarı saydam robot PC ve telefon emülasyonunda görüldü. Dolu ve kilitli retleri denendi. Farklı sahipli test arsasında önizleme çıkmadı.
- [x] **V1’de denendi** — İki ayrı istemciyle gözlemci kontrolü ve oyuncu ayrılışı geçti. İki rampanın yürüyüş kontrolü önceki turda geçti. [Test kaydı](GUNLUK.md).
- [ ] Denenmedi — Z2 için fiziksel telefon.
- [x] **Robot bilgi kartı** — Z1’de fareyle ve iPhone 17 Pro emülasyonunda 0,4 saniyelik basışla ad, nadirlik ve taban gelir görüldü. Bırakınca seçim değişmeden kapandı.
- [ ] Denenmedi — Z1 kartının fiziksel cihazda ve İngilizce arayüzde görsel kontrolü. Gerçek araç binişinde sunucunun eldeki robotu temizlediği doğrulandı. Kartın kapanışı ayrı gözlenmedi.

#### Önceki turdan kalan kontroller

- [x] **V1’de denendi** — İki ayrı istemciyle karşılıklı arsa ziyareti ve izinler, bellek deposundan yeniden yükleme.
- [ ] **Test edilmedi** — Sekiz gerçek oyuncu yükü ve aynı hesapla canlı yeniden bağlanma.
- [ ] **Test edilmedi** — Fiziksel telefon ve tablette çift parmak zoom, uzun süreli FPS ve düşük donanım. Tüm araç ve kozmetik kombinasyonlarının görsel kontrolü.
- [ ] **Test edilmedi** — Bütün rotaları elle sürme, gerçek gece yarısı, canlı ödeme ve kalıcı veri deposu. Otomatik seferlerde karakter hedeflere taşındı, test profilleri bellekte tutuldu.
- [ ] **Yapılacak** — İki istemcili arsa testi V1’de tamamlandı. Ortak entegrasyon için master birleştirmesini değerlendir.
