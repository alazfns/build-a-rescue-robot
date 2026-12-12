# Teknik mimari • v2.0 / veri v5 → Mars önerisi

**13 Aralık 2026 · [Kaynak 1528a37](https://github.com/alazfns/build-a-rescue-robot/tree/1528a37ba4c49db9f6a14673dd0927e68bc3153b) · [Plan](PLAN.md) · [Kabul](TESTING.md)**

Bu çalışma kaynak ve belge incelemesidir. Mevcut projenin oyun kodunu, şema sürümünü veya derlemesini değiştirmez. Aşağıdaki yeni dosya ve veri alanları uygulama önerisidir. Dashboard, canlı veriler ve başka bilgisayardaki T4 çalışması incelenmedi.

## Kaynak denetimi

| Bugünkü dosya veya belge | Gözlem | Mars'a taşınacak karar |
|---|---|---|
| default.project.json, tools/build_rbxlx.py | Shared, Server, Client ve ServerStorage.UnitTest eşlemesi var. Üreticide Workspace ayarları görünmüyor | Streaming ile gerçek sunucu sınırını iki derleme yolunda ve Dashboard'da doğrula |
| AGENTS, PLAN, DEVIR, GOREVLER, GOREV-YAGIZ | Sistem, görsel, yayın sorumlulukları ayrı. PLAN içinde eski v1.2 de var | Yeni klasör kök kuralları otomatik değiştirmez. Sunucu görevlerini mevcut sahiplerle sırala |
| README, DENGE-RAPORU, GUNLUK, tools/denge_sim.py ve denge_deney.py | Son kayıt Secret ve çevrimdışı oranı güncellemiş. Önceki rapor farklı varsayımlı | [Yeni model](ECONOMY.md) için farklı senaryo kimliği. Eski test sonuçlarını silme |
| TEST, GITHUB-TARAMA-2026-12-12, INCELEME belgeleri | Önceki 30/31 sonucu ve ulaşılamayan fx_neon, fx_smoke kaydı | İkisine doğrudan kazanma yolu ver, testin beklentisini zayıflatma |
| PERFORMANS-T3, gorseller, varliklar | Sabit açılı masaüstü örneği ve görsel kayıtlar | Telefon performansını ayrıca ölç. Varlık izinlerini kaydet |
| shared/Config.lua 271–289, 371–448, 547–615 | ID'ler 0. 7 sınıf, 21 model, 0/1/2/5/10 R ve ücretli tezgâh. 30/60 dakika ödülü var | Ayrı AFK alan kilidi saptanmadı. Premium işlevini ve zaman ödüllerini ayır |
| server/Main.server.lua 30–111, 207–250, 439–525 | State, Notify, Bench, Training ve Request. Mission run, State ve çok sayıda callback bağlı | Tek yönlendirme noktası kalsın. Açık dünya modunda eski Start, Deliver, MissionEnded ve Tick yollarını bağlama |
| Services/MissionService.lua 148–299, 336–496 | Arena başında kimlik ve renk, teslimde ödeme. Güvenli alan ve taşıma zorunlu | Görüş ve mesafe yardımcılarını al. Ödülü güvenli kurtarma onayına taşı. Eski renkli ışını ve türü istemciye çıkarma |
| TrainingService, ProgressService 163–201, 360–381 ve 501–552 | Saniyelik stat, güç ve süre. Sınıf çekimi ile AddBot ayrı. R gücü sıfırlıyor | Yalnız doğrulanmış eylem, saf olasılık seçimi ve kayıtlı ödül. AFK'yı besleyen Warmup ve otomatik hediye rotaları da kapanır |
| BaseService 163–202, 308–334 ve 357–438 | 8 arsa, yuvaya göre gelir, çevrimdışı hesap ve yerleştirme sahibine göre kontrol | Placed ve adet denetimini koru. Yeni aralık hakkı, tahsil ve ziyaret denetimi ekle |
| RewardService, RetentionService, CommunityService, LeaderboardService | Mevcut görev, yıldız, çaylak, topluluk ve sıralama katmanları | Tek olay kaynağı. Aynı kurtarmaya eski ve yeni nakit birlikte ödenmez. Eski skor panoları ayrı anahtar |
| RobotService, TankModels, BotModels, WorldService | Model, sürüş ve kodla üretilen harita parçaları mevcut | Araç rig'i ve garajı koru. Ortak çevre ve kişisel enkaz gösterimi ayrı |
| Main, Progress, Extras, Feel ve Graphics istemcileri | Birden fazla ScreenGui, iki benzer ölçek hesabı, RobotFX, kamera ve topluluk paneli | Bir ekran yöneticisi, yeniden kullanılan kartlar ve mevcut üç kalite modu |
| src/tests/Cases ve RunUnitTest | Config, ProgressService, Strings için test altyapısı | Yeni modülleri var olan çalıştırıcıya ekle. Studio dışındaki derleme tek başına oyun kanıtı sayılmaz |

### Öncelikli kayıt ve satış riskleri

[DataService.Save](https://github.com/alazfns/build-a-rescue-robot/blob/1528a37ba4c49db9f6a14673dd0927e68bc3153b/src/server/Services/DataService.lua#L446-L480) yabancı kilitte dönüşümü iptal ediyor, dışarıda pcall başarısına bakarak saved değerini true yapabiliyor. Yükleme ve kayıtta tekrar çağrılabilen dönüşümün **geri dönen kaydı**, sahibi ve revision doğrulanmalı. Autosave ve kilit süresi aynı 120 saniye. Gecikme için pay yok. Öneri 60 sn civarında dağıtılmış yenileme, 180 sn kilit, bütçe takibi, her kilit devrinde artan sahiplik nesli. Yabancı kilit görüldüğünde eski sunucu yazmayı bırakır. İki yazarın aynı eski fotoğrafı üzerine yazmasını tek oyuncu kuyruğu önler.

[ShopService](https://github.com/alazfns/build-a-rescue-robot/blob/1528a37ba4c49db9f6a14673dd0927e68bc3153b/src/server/Services/ShopService.lua) ödülü belleğe ekliyor. CanSave kapalı olduğunda başarıya düşebiliyor. Başarısız Save sonrasında aynı kimlik bellekte bulunduğu için yeniden deneme gereğinden önce onaylanabilir. Receipts yalnız son 50'yi tutuyor, reconcile da 50 ile sınırlı. Bunlar kaynak düzeyinde riskler. Config ürünleri kapalı ve fiilî kayıp gösteren satın alma kaydı yok.

## Önerilen sınırlar

Proje kökünde src altında yeni modüller mevcut klasör eşlemesini kullanır. Yeni giriş betiği ekleme, servisleri Main üzerinden başlat. Çift çalışan döngülerden kaçın.

| Modül | Tek iş ve sahiplik |
|---|---|
| shared/EconomyConfig.lua | Tamsayı ücret, üst sınır, tempo ve XP tablosu. Eski Config bir geçiş katmanı |
| shared/PlanetCatalog.lua, RobotCatalog.lua, QuestCatalog.lua, CosmeticCatalog.lua | Sabit kimlik ve istemciye açık tanım. Rastgele sonuç, gizli durum ya da ödeme kararı yok |
| server/Services/ProfileMigration.lua ve DataService | Sürüm dönüştürme, oturum kilidi, yazma kuyruğu, profil sürümü ve dayanıklı işlem |
| server/Services/PlanetService.lua ve WorldService | Hücre geometrisi, işaret, yol bağlantısı ve güvenli geçiş |
| server/Services/SpawnService.lua | Kullanıcıya ait etkin soketler, nesil ve süreler. Sadece yakın işaret bilgisi |
| server/Services/RescueService.lua | Menzil ve durumu doğrula, ayır, tek kurtarma işlemini yürüt |
| server/Services/EconomyService.lua | Ödül, ücret, bakiye değişimi, taşma, neden ve benzersiz işlem kimliği |
| ProgressService ve TrainingService | Yeni R, aktif kalibrasyon, seçim, XP ve görünümler |
| BaseService ve QuestService.lua | Yerleşim, üretim hakkı ve ziyaret. Tek doğrulanmış olaydan görev sayımı |
| ShopService, ReceiptService.lua | Sunucu sahiplik doğrulaması ve tek ProcessReceipt kaydı |
| client/UIRouter.lua, RescueView.lua, ObjectPool.lua | Güvenli ölçek, keşif kartı, soket çizimi ve temizleme. İlk çağrı mevcut LocalScript'ten |

Bağımlılıkları başlangıçta enjekte et. Modüller karşılıklı require kullanmasın. Kayıt işlemi sonucunda onaylı değişiklik listesi çıkınca model, ekran ve analitik tetiklenir. Bunların hatası durumunda ödül tekrarlanmaz.

## Sunucu sözleşmesi ve veri akışı

1. **Görüş.** İstemci yalnız dünya, hücre, nötr soket konumu, kısa opak belirteç ve nesli alır. Oyuncu, sıra ve durum sunucu dizinindedir. Başka oyuncuya ait belirteç işe yaramaz. Enkaz rengine veya Instance adına sonuç yazma.
2. **İstek.** Var olan Request yalnız hızlı kabul veya ret döndürür. RescueStart girdisi belirteç, nesil ve istek kimliğidir. Sunucuda şema, karakter, geçerli gezegen, oturum, 14 stud mesafe, en çok 4 stud dikey fark, görüş, yakın geçmişte makul hareket ve başka işlem olmaması kontrol edilir. Konum tek başına yeterli güvence sağlamaz. Otomatik hizalama toleransı herkes için aynı. Saniyede iki başlangıç, dört anlık kapasite ve genel oyuncu kotası başlangıç önerisi. ListBases için mevcut iki saniyeyi koru. Çöp girişleri sessiz reddet ve örnekleyerek say. Tek gecikmede ceza yok.
3. **Durum.** Uygun → ayrıldı → doğrulandı → tüketildi → yeni nesil. Başlama ve son durum denetimi arasında 0,8 saniye. İptal veya bağlantı kaybında sonlanmamış rezervasyonu en geç üç saniyede bırak. Sonuç belirlenmiş işlem yeniden çekilmez. Yinelenen istek aynı sonuç veya tüketilmiş yanıtı verir. Ödül, tür, XP, görev, sayaç ve üretim hakkı tek oyuncu işlemi. Dünyada düğüm durumunu ayırırken bekleyen çağrı yapma.
4. **Dayanıklılık.** Önce kilitli profilde tek işlem kimliği ve yeni revision oluştur. Değişmeyen sonuçla sıralı UpdateAsync işlemi uygula. Dönüşüm saf olur, tekrarlandığında çekiliş veya dış bildirim yapmaz. Commit doğrulanınca oyuncuya açılış bildirimi tek kez. Disk beklerken hareket serbest, kartta nötr “Kurtarılıyor”. Açılış p95 gecikmesi bütçeyi aşarsa önce ölç, satın alma bütünlüğünden ödün verme. Bağlantı koparsa onaylı kayıt yeniden girişte son keşif olarak okunur. Geçici işlem kimlikleri oturum ve nesil geçerliliğinden uzun saklanır. Eski oturum istekleri reddedilir.
5. **Trafik.** İlk girişte tek State, sonra oyuncuya özel artan sıra numaralı değişimler. Sıra boşluğunda bir kez yeniden eşitle. Kozmetik kataloğu her kurtarmada gönderilmez. Üretim sayacı istemcide yalnız tahmin. Her saniye tüm State dağıtımı yok. Yakınlık güncellemesi hücre değişince, en çok 4 Hz. Ortak ilerleme en çok 1 Hz. Satış ve kurtarma yanıtı bekletilmez. Temizleme PlayerRemoving, CharacterRemoving, hücre çıkışı ve panel kapanışında zorunlu.
6. **Hata.** Kayıt erişimi kapalıysa satış ve kalıcı değişim kapalı deneme modu. Bilinmeyen yeni şemada yazma yok. Her ret için sade TR/EN neden kodu. Bağlantı denemesinde artan bekleme ve üst sınır. Günlüğe ham profil, kimlik bilgisi veya makbuz içeriği yazma.

## Veri v5 → önerilen v6

Bu aşamada Config.DataVersion **5 kalır**. Geçiş, kayıt sorumlusu ve yayın sahibiyle aynı sürümde yapılır. İlk prova ayrı test deposu ve sentetik profillerle. Hedef sürüm zaten gelmişse dönüşümü tekrarlama.

| Mevcut alanlar | Taşıma ve tutarlılık |
|---|---|
| Cash, Base.Bank, LastSeen | Eski bakiye korunur. Banka alacağı bir kere orijinal nominal Gold olarak ayrı alacakta tutulur. Yeni 60.000 tavanı yalnız yeni kazanca. Eski ödeme penceresi ve yeni üretim aynı saniyeyi işleyemez |
| Rebirths ve Power | Orijinali kalıcı Legacy kaydı ve rozet. Yeni R için min(eski R, 3 × yayımlı dünya sayısı). Eski açılımları kaybetme. İleri haklar kayıtta bekler ve yeni içerikte mahsup edilir. Aktarılan her üç R için hâlihazırda yayımlanmış bir sonraki gezegeni aç. Eski oyuncunun giriş yapacağı dünyayı son erişilebilir aşamayla eşleştir. İlk tur öğreticisini ücret almadan tekrar oynat. Güç anı sayacına gider, ikinci para üretmez |
| Bots, Base.Placed, SlotsBought | Anahtar ve adetleri koru. Sadece geçerli sahiplik kadarını yerleştir. Bilinmeyen kimliği korunmuş inceleme listesine al. Sergileri taşırken tercih sırasıyla en çok sekiz aktif yuva, kalan açılmışlar dekoratif. Önce fark önizlemesi |
| Tanks, Owned, Equipped, Stats, Pets | Sahiplik ve seçim saklanır. Eski konfigürasyonu arşivle. Yeni yardım kademesi eski stat yüzdesinin üçle çarpılıp yukarı yuvarlanması, en fazla 3. Miras ekipman dönüşümü ücretsiz |
| Xp, MilestoneLevel, IndexClaimed, Stars | XP'nin sayısal değeri ile önceki kazanılmış seviye eşiğinin yüksek olanı. Eski kazanımlar tekrar verilmez. Fiziksel türlerden ilk keşif kümesi |
| Daily, Playtime, TotalPlaytime, Starter, Quests | Geçmiş sayaçlar salt okunur, hak edilmiş ödül kimliklerini koru. Aynı gün iki kez başlangıç veya giriş ödülü yok. Eski görev ve süre ekranları emekli |
| Cosmetics, Titles, Boosts, Receipts, haklar | Silme yok. Süresi dolmamış haklar ve Robux taahhütleri eşdeğer biçimde korunmadan geçişi durdur. Pass doğrulama hatası sahipliği geri almaz |
| Yeni alanlar | PlanetId, OpenPlanets, CampaignR, StageCount, Markers, LocalRescues, Album, ProductionCredit, Restorasyon, ClaimKeys, Revision, MigrationId, entitlement ve işlem kayıtları |

**Dağıtım sırası.** Eski şemanın anonim örneklerini ve versiyonlarını doğrula. Önce iki sürümü okuyabilen, yeni alanları yazarken koruyan köprü sürümü. Eski yazarları boşalt. Test kohortunda kopyada dönüştür, sayım karşılaştır, hak uyuşmazlığında dur. Profil başına sürüm ve dönüşüm kimliğiyle tek commit. Hata artarsa yeni giriş ve satın almayı durdur, köprü okuyucusuna dön. Yeni işlemleri daha eski bir kopyayla ezme. Onarım öncesi alacakları ve ödeme kayıtlarını uzlaştır. Yeni veri yazıldıktan sonra yalın v5 sunucusu geri dönüş hedefi değildir.

## Satın alma garantisi

Game Pass için başarı bildirimi sonrası sahipliği sunucuda yeniden sorgula. DP için tek ProcessReceipt işleyicisi. Ürün kimliği ve çevrimiçi sahibi geçerli olmalı. Kayıt yoksa, ürün tanınmıyorsa veya kilit, bütçe, işlem sonucu belirsizse NotProcessedYet. Aynı PurchaseId profildeki hakla **aynı atomik kayıtta** tutulur. Daha önce kalıcı teslim edilmişse tekrar hak eklemeden PurchaseGranted. Bellekteki geçici işareti onay sayma. Son 50 sınırını kalıcı makbuz defterine uygulama. Boyut bütçesine yaklaşıldığında yeni DP satışını durdurup doğrulanmış arşiv protokolü olmadan eski kimliği silme. Tekrar eden platform teslimini ödeme istemi kapanışından ayır. Veri ürünü kapatılmış olsa da eski ücretli makbuzları tanıyan eşleme korunur.

## Performans ve görünürlük

- 8 oyuncu, istemci başına en fazla 6 ayrıntılı SOS, 1 canlı önizleme ve yakın üslerde ayrıntılı ilk 8 model. Uzak robotlar tek siluet. Başlangıçta dekoru toplu mesh veya büyük sabit yüzeylerle yap. Fiziksel çarpışma yalnız işlevsel yüzeylerde. Kullanılmayan ışık, parçacık, bağlantı ve animasyonları havuza dönerken temizle.
- Workspace.StreamingEnabled ve başlangıç bölgesinin yüklenmesini gerçek place üzerinde doğrula. Ön yükleme yalnız ilk halka. Işınlanmada güvenli zemin gelene kadar etkileşim kilidi ve dönüş noktası. İstemci nesnesi akış dışına çıktı diye sunucu başarısızlık yazmaz. Sürekli Workspace taraması yerine hücre dizini ve etiket olayları.
- Graphics mevcut otomatik modda dokunmatikte hafif başlar. İki yavaş pencere ve masaüstünde sekiz hızlı pencere mantığını ölçüm için koru. Dokunmatik cihaz türü performans ölçümü değildir. Isınmayı 15 dakika izle. [Test eşikleri](TESTING.md) tutmazsa ilk sırada aydınlatma, kartlar, uzak üs modelleri ve yerel FX azaltılır.
- Onaylı analitik olaylar spawn, ilk hareket, sinyal, kurtarma, yerleştirme, ilk geliştirme, R, uçuş, gönüllü mağaza ziyareti ve ödeme sonucu. Cihaz sınıfı, sürüm, dünya ve süre aralığı yeterli. Kişisel veri veya serbest metin toplama.

13 Aralık 2026'da başvurulan Roblox rehberleri [sunucu doğrulaması](https://create.roblox.com/docs/scripting/security/client-server-boundary), [oyuncu verisi ve ödemeler](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing), [veri deposu](https://create.roblox.com/docs/cloud-services/data-stores/best-practices), [MarketplaceService](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService), [performans](https://create.roblox.com/docs/performance-optimization/improve) ve [akış](https://create.roblox.com/docs/workspace/streaming). Sayısal bütçeler proje hedefleridir.
