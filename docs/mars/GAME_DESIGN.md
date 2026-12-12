# Build a Rescue Robot • Kızıl Sinyal

**13 Aralık 2026 · Tasarım kararı · [Sıralı plan](PLAN.md)**

Oyuncu açık garajdan çıktığında kanyonun yamacındaki devrilmiş anteni ve altında yanıp sönen tek bir SOS lambasını görür. Kendi tankıyla yanaşır. Vinci kilitlediği an paslı kabuk açılır. Kurtardığı İşaretçi daha sonra kendi üssünde aynı iki kısa sinyalle selam verir. Oyunun ayırt edici anı, keşifte rastlanan makinenin oyuncunun evinde yaşamaya devam etmesidir.

## Oyun döngüsü

**Sinyali seç → yolunu bul → onar ve çıkar → kimliği gör → üste sergile veya rotaya devam et.** Tek oyuncu her zorunlu adımı tamamlar. Grup aynı anda oynayabilir. Başlangıçta görev panosu, süre barı, paket teklifi ve arena yok. Eski ayrı görev girişleri, taşıma sonu ödeme, yıldız kapıları, zamanla güç ve süre hediyeleri yeni sürümde kapalı. Rubble Run enkazı ilk bölgeye, Flood Zone rampaları kuru kanala dönüşür. Eski kaynaklar geçiş bitene kadar korunur.

| Süre (dk:sn) | Oyuncu eylemi | Oyun yanıtı | Takılırsa |
|---|---|---|---|
| 0:00–0:15 | Starter ile garajdan çıkar | Kamerada tek enkaz, “Sinyale yaklaş” | 8 sn hareket yoksa giriş cihazına göre kısa işaret |
| 0:15–0:45 | İlk sinyale yanaşır, kancayı hizalar | Taramada yön oku, tek eylem, hemen keşif | İlk üç kurtarmada geniş açı ve otomatik hizalama |
| 0:45–1:30 | İlk robota bakar, boş kaideye yollar | Tür, gelir, kitap ve ilk sergi tek kartta | Kapatırsa robot kaydedilir, üs sekmesinde bekler |
| 1:30–2:30 | Kanyon ya da röle yoluna sapar | İki farklı uzunlukta hat, ikinci kayıt | Geri çağırma ücretsiz, ceza yok |
| 2:30–3:30 | Dördüncü robotu bulur | 200 Gold'luk ilk ayarı dener | Para yetmiyorsa ücretsiz sürüş sürer |
| 3:30–5:00 | Beşinci kurtarma, günlük ödül ve üssü inceleme | Görev otomatik ilerler, 40'a giden sayaç açılır | Yavaş oyuncuda sıradaki adım kalır, süre dolmaz |

Dakika aralıkları yönlendirici. İlk 30 saniyedeki hareket dersini atlamak mümkün. İlk 15 dakikada farklı üç saha, ilk saatte oyuncunun seçtiği bir gelişim ve sergi hedeflenir. Bunlar ölçülecek tasarım varsayımları.

## Mars'a yerleşim ve yoğunluk

- Başlangıç yüzeyi 1.200 × 1.200 stud. Üs kuşağı güneyde, merkezi iniş pisti iki yöne açılır. Batıdaki Kanyon kısa ama dar, doğu Rölesi açık ve yön bulması kolay. Kuzeyde krater içindeki kırık istasyon ikisini bağlar. Öğrenme halkasında hiçbir yol tek yönlü çıkmaz. Kızıl kum, bej şevler, soğuk mavi sinyaller ve oyuncak bağlantı çıkıntıları. Güneş yönünü pusula desteği olarak sabitle.
- 24 bağlantılı rota hücresinin her birinde eğimi ve yaklaşma alanı doğrulanmış 6 soket, toplam 144. Her oyuncu için hücre başına bir etkin SOS ve yakın rotada eksikse en fazla iki yedek. En fazla 26 kişisel işaret, sekiz oyuncuda 208 mantıksal kayıt. Yalnız yakın altı tanesi ayrıntılı çizilir. Sunucuda her oyuncu için model kopyalama yok. Birinci işaret 60–90 stud uzakta. Normal iki rota seçeneği 110–220 stud yol mesafesinde. Komşu etkinler en az 65 stud aralıklı. Görüşteki işaret sessizce yer değiştirmez.
- Hedef 40 sn/kurtarma. Örnek olarak 12 stud/sn etkin ilerleme ile 180 stud 15 sn, rota seçimi ve küçük engel 15 sn, hizalama ve vinç 6 sn, kayıt ve yönelme 4 sn. Bunlar sürüş ölçümü gerektirir. Serbest başlangıçta basılı tutuş 0,8 sn, erişilebilirlikte dokunup onaylama eşdeğer. Zamanlama bonusu ve başarısızlık cezası yok.
- Tükenen soket 45–75 sn kapalı. Aynı hücrede görünmeyen başka soket 8–15 sn sonra etkinleşir. İki komşu ve en az bir alternatif soket tutulur. 2/dk üst tempoda 75 sn içinde 2,5 nokta tüketilir. Altı soket teoride yeterli, duvar ve görüş engellerini test et. Önündeki erişilebilir sinyal sayısı iki altına düşerse ağırlık, az kullanılan komşu yola kayar. Aynı sokette kamp etmek yeni başarı sağlamaz. Harita dışı veya tıkalı noktaları devreden çıkar. Sorun devam ederse sabit kurtarma iskelesini kullan.
- [M01 ve M03 karşılaştırması](MARKET_RESEARCH.md) ana eylemi uzun aralıklı kıt kaynağa bağlamama kararını destekliyor. Bu sayılar rakiplerin gizli sunucu ayarları değildir. Bir ve sekiz kişide ilk sinyal p90 ≤75 sn, ardışık bulma p50 30–50 sn, p90 ≤75 sn ve kişi başı hız farkı ≤%10. p90 yüksekse önce rotayı ve soketleri düzelt. Nadirlik oranını değiştirme.

### Sekiz kişi aynı noktaya giderse

[24 yoğunluk senaryosu](kanit/yogunluk.csv) için her satır 0–99 tohumlarıyla 100 adet 20 dakikalık hesaplamayı birleştiriyor. 6×4 komşuluk ızgarasında oyuncu başına her 30 veya 40 saniyede bir girişim var. Her girişim, önce seçilen hücreyi ve doluysa tek komşu hücreyi kontrol eder. Bir kurtarma hücreyi 8–15 sn, kullandığı altı soketten birini 45–75 sn kapatır. Beklemeler eşit olasılıklı sürekli dağılımdan. Dağınık grupta başlangıç hücresi ve ilk girişim anı rastgele. Sonraki hücre dört yöndeki geçerli komşular arasından eşit olasılıkla seçilir. Konvoy aynı altı hücrelik halkayı izler ve oyuncular dört saniyelik pencerede varır. Ortak ve kişisel seçenekler aynı girişimlerle karşılaştırıldı.

| Durum | Hak | İlk tercih | Alternatif | İkisi de kapalı | Pay |
|---|---|---:|---:|---:|---:|
| 1 kişi, dağınık, 40 sn | Ortak | 3.000 | 0 | 0 | %0 |
| 2 kişi, konvoy, 40 sn | Ortak | 3.000 | 3.000 | 0 | %0 |
| 8 kişi, dağınık, 40 sn | Ortak | 21.942 | 1.893 | 165 | %0,69 |
| 8 kişi, dağınık, 30 sn | Ortak | 28.437 | 3.083 | 480 | %1,50 |
| 8 kişi, konvoy, 40 sn | Ortak | 3.000 | 3.000 | 18.000 | %75 |
| 8 kişi, konvoy, 40 sn | Kişisel | 24.000 | 0 | 0 | %0 |

**Yorum.** En kötü konvoyda yalnız iki nokta erişilebilir ve sekiz kişi yenilenme süresinden daha kısa aralıkta gelir. Bu koşulda 6/8'inin önünde boş nokta kalmaması modelin doğrudan sonucudur. Pilot için kişisel hak seçimi özellikle beraber oynayan arkadaşları koruyor. Kişisel sütunda bekleme sıfır çünkü tek oyuncu en erken 30 saniyede gelir ve hücre en geç 15 saniyede yenilenir. Yedek sinyal, görüş engeli, gerçek rota sapması, ağ, cihaz ve fizik bu hesapta yok. Sayılar gerçek oyuncu kaybı veya sunucu performansı tahmini değildir. T06 ile sahada doğrulanacak.

## Kurtarma sözleşmesi

Ekranda nötr kabuk, aynı SOS tonu ve aynı etkileşim çapı. Oyuncu yakın, serbest ve görüş içindeyse sunucu vinci başlatır. Menzilden çıkma, ölme ya da ayrılma kilidi geri bırakır. Tek başarılı onayda [sınıf çekimi](ROBOTS.md), robot adedi, ücret, görev, kitap ve XP birlikte güncellenir. Sonuç gelmeden nadirlik rengi, model sınıfı, isim veya değer hiçbir istemciye gönderilmez. Onaydan sonra sergiye ışınlanan kurtarılanın küçük hologramı görülebilir. Üs doluysa envanterde kalır. Başka biri aynı araziyi temizleyemez. Büyük ortak yapı yalnız ekip etkinliği içindir.

## Üs ve üretim

Mevcut sekiz arsa ve 16 kaide yerleşimi korunur. Dört üretken başlangıç, dört Gold ile açılan üretken kaide, dört ücretsiz dekoratif kaide R1/2/3/6, iki Ustalık ve iki ücretli ilave **görsel** kaide. Eski açılmış yuvalar ve sahiplik korunur. Bir karttan yerleştir, dolu hedefte değişim önizlemesi, eski robot envantere. En güçlüleri diz seçimi isteğe bağlıdır. Kilitlenmiş favoriye dokunulmaz. Üstünde saniyelik potansiyel, kalan üretim hakkı ve kasadaki gerçek birikim ayrı gösterilir. [Üretim bütçesi](ECONOMY.md) tamamen sunucuda.

Kitap, yerel ve gezegenler üstü tamamlama ile üç favoriyi gösterir. Üs kabuğu, bayrak, aydınlatma, platform ve hologram değiştirilebilir. Ziyaret yalnız aynı sunucuda açık üsler için, giriş izni sahibi tarafından kapatılabilir. Ziyaretçi hazır simgelerle tepki verir, eşya taşıyamaz. Güvenli dönüş eski rotaya. Haftalık sergi teması, ödülsüz akran keşfi. Popülerlik para üretmez.

## Aktif eğitim ve Rebirth

Her geçerli yerel kurtarma bir kalibrasyon puanı kazandırır. Eski stat istasyonları kısa sürüş sınavlarıdır. Motor ardışık çıkış kapıları, Handling slalom, Grip vinç hizalama, Battery verimli yol seçimi, Suspension rampa inişi, Power sıkışmış paneli serbest bırakma. R0 motor ve Handling, R1 Grip ve Battery, R2 Suspension ve Power. İstasyonun yanına durmak hiçbir sayaç artırmaz. Yolda tamamlanan eşdeğer hareket sınavı da geçerli. Erişilebilir alternatif aynı noktaları zaman baskısı olmadan sırayla geçmektir.

| Eşik | Tezgâh ve işlev | Kalıcı ödül |
|---|---|---|
| R0 | b1 temel parça ayarı ve rota eğitimi | İlk takım |
| R1 | b2 kanca ve enerji kalibrasyonu | Bakır Halkalar animasyonu, %5 artış |
| R2 | b3 rampa, panel ve kanyon kestirmesi | Mercek Açılışı, %10 toplam artış |
| R3 | b4 kalkış ve gezegen ayarı | Üç Ufuk, %15 toplam artış |
| R6 | b5 iki kayıtlı sürüş düzeni | Yörünge etiketi, %30 toplam artış |
| R9…30 | Her üç R'de o dünyanın yeni rozeti ve rota varyasyonu | Kademe başına +5 yüzde puan, toplam çarpan en fazla 2,5 |

Altıncı Premium tezgâhı deneme standına çevir. R1 için İniş işareti ve iki çıkış kapısı, R2 için ikinci işaret ve bir vinç hizalaması, R3 için üçüncü işaret ve bir rampa geçişi. Öğretilen eylemler doğal rotada sayılır. Sonraki dünyalarda aynı sırayla yerel işaret, ikinci işaret ve üçüncü işaret aranır. [R ücret tablosu](PLANETS.md). Sunucu onayında ücret düşer, yalnız yeni aşama puanı ve yerel sınav ilerlemesi sıfırlanır. Fazla puan bir sonraki aşamaya geçmez, eşikte sayaç durur. Gold kalanı, tüm modeller, kitap, stat gelişimi, XP, görevler, üs, açık rotalar, rozetler ve Robux hakları kalır. Onaysız reset yok. Eski dünya açık kalır.

## Tekrar oynama ve ek mekanik seçimi

Her hafta görev panosu yenilenir. Her dört haftada bir isteğe bağlı tematik rota, iki ödül, önceki tema arşivde. En çok oynanan süre panosunu çıkar. Haftalık farklı işaret, temiz hat ve yardımla tamamlanan olay sayacı kullan. Günlük katkı sıralamasında ilk 20 farklı soketi say. Ödül, sıralamada yer alma gerektirmez. [Görev tasarımı](QUESTS.md) ile [arayüz](UI_UX.md) birlikte değerlendirilir.

Maliyet ve yük düşük, orta veya yüksek tasarım tahminidir. Gelir sütununda kozmetik kullanım alanı yazılı. Satış beklentisi ölçülmedi.

| Fikir | Oynanış | Dönüş nedeni | Gelir olasılığı | Yapım / yük | Öncelik | Gerekli mi |
|---|---|---|---|---|---|---|
| 1 Çift yönlü SOS | İki yolun zorluk işaretini seç | Öteki geçidi dene | Yok | Orta / düşük | P0 | Evet |
| 2 Nötr kurtarma kabuğu | Kimliği vinçte aç | Sürpriz kayıt | Açılış efekti | Orta / düşük | P0 | Evet |
| 3 Robotun selamı | İlk açılış motifini üste tekrarlar | Eve anlam katar | Platform | Düşük / düşük | P1 | Evet |
| 4 Rota kalibrasyonu | Eğitim hareketini yolda say | Yeni sürüş biçimi | Yok | Orta / düşük | P0 | Evet |
| 5 Hasar günlüğü | İlk buluntuya bölge damgası | Anı koleksiyonu | Çerçeve | Düşük / düşük | P1 | Evet |
| 6 Çift vinç | İki kişi farklı uçları onarır | Birlikte tamamlama | Uyumlu iz | Orta / orta | P2 | Pilot sonrası |
| 7 Gezgin röle | Ortak ilerleme tabelayı onarır | Sunucu hikâyesi | Bayrak | Orta / düşük | P1 | Evet |
| 8 Kısa gölge yolu | Gölgelerde yeni viraj gör | Rota ustalığı | İz | Orta / orta | P2 | İsteğe bağlı |
| 9 Kayıp çizim | 500 keşifte eksik kayıt aç | Kötü şansı sınırlar | Yok | Düşük / düşük | P1 | Evet |
| 10 Sessiz keşif | Telsiz ritmini titreşim ve simgeye çevir | Erişilebilir oyun | Yok | Düşük / düşük | P0 | Evet |
| 11 Tamir vitrini | Üç robot birlikte eski aracı gösterir | Set peşinde koşma | Üs teması | Orta / orta | P2 | İsteğe bağlı |
| 12 Gezegen kartpostalı | Hazır açıda kişisel kare | Rota hatırası | Çerçeve | Düşük / düşük | P2 | İsteğe bağlı |
| 13 Rüzgâr şeritleri | Alternatif yolun yönü değişir | Aynı alan farklı oynanır | Palet | Orta / düşük | P2 | Deney |
| 14 Dost hayaleti | Kendi temiz sürüşünü takip et | Kişisel rekor | Gövde ışığı | Yüksek / orta | P3 | Ertele |
| 15 Yaşayan müze | Fazla Gold panel açar | Uzun dönem sergi | Salon kabuğu | Orta / düşük | P1 | Ölçerek |
| 16 Eski sinyal rotası | Önceki gezegende eksik sayfaya dön | Gerideki kitaplar | Yok | Düşük / düşük | P2 | Ay ile |
| 17 Dönüş penceresi | Son aracını ve açık hedefi göster | Kaldığı yerden devam | Yok | Düşük / düşük | P1 | Evet |

İlk pilot yalnız P0 ve gereken P1 parçalarını içerir. P2 ve P3 için yeni özellik eklemeden önce oyuncunun nerede takıldığını bul. Oyunun başarısı kurtarmadan sergiye geçiş, tekrar keşif ve sağlıklı geri dönüşle ölçülür.
