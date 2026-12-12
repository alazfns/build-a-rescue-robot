# Build a Rescue Robot • Mars geliştirme planı

**13 Aralık 2026 · [İncelenen master 1528a37](https://github.com/alazfns/build-a-rescue-robot/tree/1528a37ba4c49db9f6a14673dd0927e68bc3153b) · Karar paketi**

İlk denemede tek rotada 90 saniyelik oynanabilir bir kurtarma ve sergileme akışı kurun. Ardından Mars yüzeyini tamamlayın. 16 rakibin incelemesi ve yeni ekonomi hesabı, kişisel keşfi, görünür bir üs ve aktif Rebirth'i birlikte sınamayı destekliyor. Günde 60 dk örneğinde ilk R 26,7 aktif dakikada ve son Mars R'si 146,7 dakikada. Bu yüzden Mars kapalı pilot, Ay genel yayın öncesi ikinci içerik hedefi. On gezegeni aynı anda inşa etmeyin.

Bu dizin araştırma ve uygulama şartnamesidir. Oyun uygulaması başlamadı. Bütün geliştirme kutuları açıktır. Mevcut kök PLAN ve AGENTS ile otomatik birleştirilmez. Görsel ve sistem sahiplikleri [çalışma kurallarında](AGENTS.md).

## Okuma sırası

| Karar | Belge |
|---|---|
| Hangi oyunlar incelendi, hangi veriler eksik | [Pazar ve 16 oyun](MARKET_RESEARCH.md) |
| İlk beş dakika, Mars, AFK, Rebirth ve 17 fikir | [Oyun tasarımı](GAME_DESIGN.md) |
| Para, altı profil, fiyatlar ve duyarlılık | [Ekonomi](ECONOMY.md) |
| Nadirlik, 21 mevcut tür, arşiv | [Robotlar](ROBOTS.md) |
| 10 dünya, 63 ileri tür ve uçuş | [Gezegenler](PLANETS.md) |
| Günlük, haftalık, başarı, yerel hedef ve XP | [Görevler](QUESTS.md) |
| Gerçek fiyat karşılıkları ve ödeme | [Monetizasyon](MONETIZATION.md) |
| 78 kozmetik, ücretsiz ve paketli dağılım | [Kozmetik](COSMETICS.md) |
| Cihazlar, iki taslak ve 14 yüzey | [UI/UX](UI_UX.md) |
| Kaynak envanteri, kayıt geçişi ve servisler | [Teknik mimari](TECHNICAL_ARCHITECTURE.md) |
| 31 test ve pilot ölçümü | [Testler](TESTING.md) |
| Kod, doğrulama ve ekip çalışma biçimi | [AGENTS](AGENTS.md) |

## Sıralı işler

P0 güvenlik ve ana oynanış, P1 pilot, P2 genişletme ve gelir, P3 sonraki içerik. Kod yollarında S = src/server/Services, C = src/client, K = src/shared, T = src/tests/Cases. “Yeni” dosya planıdır. Var olan aynı amaçlı bir dosya çıkarsa birleştir. Her görevin testi ve kanıtı ortak GUNLUK.md'ye yazılır.

### A · Çalışan sürümü koru

- [ ] **01 · P0 · Sürüm ve sorumluluklar.** Bağımlılık yok. Kök AGENTS, GOREVLER, GUNLUK, PLAN, TEST ve son master farkını incele. Yeni belge `docs/mars/BASELINE.md`. T4 dahil paralel sahiplik ve bilinen hatalar kayıtlı, tek Studio tabanı T01–02 alınmış olmalı.
- [ ] **02 · P0 · Özellik anahtarları.** 01 sonrası. `src/server/Main.server.lua` ve `K/Config.lua`, yeni `S/ReleaseFlags.lua`. Açık dünya, v6 yazımı, mağaza ve çevrimdışı deney bağımsız ve başlangıçta kapalı. Eski akış T01 ile değişmeden çalışır. Kapalı ürün istemi yok.
- [ ] **03 · P0 · Kayıt kilidi.** 02 sonrası. `S/DataService.lua`, yeni `T/Session_Test.lua`. Tek yazma kuyruğu, kilit nesli, revision, doğrulanmış yazma ve zaman payı. T20 ile yabancı yazma başarı sayılamaz. T30 kısa kesinti deneyi geçer.
- [ ] **04 · P0 · Makbuz güvenliği.** 03 sonrası. `S/ShopService.lua` ve DataService, yeni `S/ReceiptService.lua` ile `T/Receipt_Test.lua`. Kayıtsızken ticaret kapalı. T18–19'da kalıcı teslim bir kez. Eski ürün eşlemesi korunur.
- [ ] **05 · P0 · Sayısal sözleşme.** 02 sonrası. `K/Config.lua`, yeni `K/EconomyConfig.lua`, `K/RobotCatalog.lua`, `K/PlanetCatalog.lua`, `T/Economy_Test.lua`. 21 mevcut anahtar, tüm bedeller ve 7 sınıf tanımlı. T09–10, T13, T16–17 ve formül denetimi geçer. Eski modda fiyatlar değişmez.
- [ ] **06 · P0 · Göç provası.** 03, 04 ve 05 sonrası. `S/DataService.lua` ve Config, yeni `S/ProfileMigration.lua`, `T/Migration_Test.lua`. Sentetik v4/v5 kopyasıyla T21–22. Kök kayıt sorumlusu onayı ve köprü okuyucusu gelmeden canlı DataVersion değişmez.

### B · İlk oynanabilir rota

- [ ] **07 · P0 · Ortak Mars alanı.** 02 ve 05 sonrası. `S/WorldService.lua`, RobotService, yeni `S/PlanetService.lua` ve `S/MarsLayout.lua`. Mevcut garajdan tek sinyale araçla ulaşılır. Güvenli geri çağırma var. İlk rota T04. Eski arena geometrisi ayrı anahtarda saklı.
- [ ] **08 · P0 · Kişisel SOS.** 07 sonrası. WorldService, Security ve `C/Extras.client.lua`, yeni `S/SpawnService.lua` ve `C/RescueView.lua`. Bir rotada iki oyuncu birbirinin düğümünü tüketemez. T05–06. Nadirlik sızıntısı 0.
- [ ] **09 · P0 · Kurtarma ve ödeme.** 05, 06 ve 08 sonrası. `S/MissionService.lua`, `S/ProgressService.lua` ve Main, yeni `S/RescueService.lua`, `S/EconomyService.lua` ve `T/Rescue_Test.lua`. Tek onayla kopya, para, XP ve kitap. T05, T07–10. Yeni modda teslim çağrısından ek ödeme çıkmaz.
- [ ] **10 · P0 · İlk sergi.** 09 sonrası. `S/BaseService.lua` ve Progress, yeni `T/Base_Test.lua`. İlk kopya seçilip yerleşir, kontrolsüz ücret veya yuva çoğalması yok. T11–12 ve T17. T4 görsel çalışmasıyla aynı dosya için ekip sırası korunur.
- [ ] **11 · P0 · Giriş arayüzü.** 09–10 sonrası. Main, Extras, Progress ve Graphics istemcileri, Strings, yeni `C/UIRouter.lua`, `C/RecoveryCard.lua`. Tek HUD'dan ilk onay ve yerleştirme, 90 sn gözlem senaryosu. T04–05, T25–26 ilk akış geçer.
- [ ] **12 · P0 · Eski döngüleri ayır.** 09 ve 11 sonrası. Main, TrainingService, ProgressService, RewardService, RetentionService ve MissionService, yeni `T/Idle_Test.lua`. Yeni modda arena girişi, teslim, süre ödülü, bekleyerek güç ve eski çarpan yolları kapalı. T03 ve T07. Giriş ödülü açık kalır.

### C · Kapalı Mars pilotu

- [ ] **13 · P1 · Tam rota ağı.** 07–12 sonrası. MarsLayout, SpawnService, WorldService ve `K/TankModels.lua`, yeni `T/Route_Test.lua`. 24 hücre, 144 aday, üç işaret. Starter ile bütün yollar erişilebilir. T04, T06, T08.
- [ ] **14 · P1 · Aktif ilerleme.** 05, 12 ve 13 sonrası. ProgressService, TrainingService, RobotService, Config ve Progress istemcisi, yeni `T/Rebirth_Test.lua`. Üç Mars R'si, altı aktif stat, tank sırası ve kalıcı XP T13 ve T16 ile tutarlı. Ödenen hak kaybı yok.
- [ ] **15 · P1 · Görev ve geri dönüş.** 12 ve 14 sonrası. RewardService, RetentionService, CommunityService, LeaderboardService, yeni `K/QuestCatalog.lua`, `S/QuestService.lua` ve `T/Quest_Test.lua`. İlerleme otomatik. T15 ve T23 geçer. İkinci nakit kaynağı kalmaz.
- [ ] **16 · P1 · Kitap ve kişiselleştirme.** 10, 11 ve 15 sonrası. Progress istemcisi, BotModels, BaseService, StringsMajor, yeni `K/CosmeticCatalog.lua` ve `C/CollectionView.lua`. Sergi, çizim ve fiziksel adet ayrı. Eski fx_neon ve fx_smoke için ücretsiz kazanma yolu. T01, T09, T11 ve T24.
- [ ] **17 · P1 · Cihaz ve ağ bütçesi.** 13–16 sonrası. Graphics, Feel, Main, WorldService, `default.project.json` ve `tools/build_rbxlx.py`, yeni `C/ObjectPool.lua` ve `T/State_Test.lua`. T02 ve T25–30. Telefon, tablet ve PC sonuçları ayrı. Tek Studio ayarıyla iki derleme yolunda eşdeğer davranış.
- [ ] **18 · P1 · Ölçüm.** 11 ve 15 sonrası. RetentionService ve Main, yeni `S/TelemetryService.lua` ve `docs/mars/METRICS.md`. T31 olay sırası, dönemsel kaynak ve harcama uzlaştırması, kişisel veri içermeyen sayaçlar.
- [ ] **19 · P1 · Pilot kararı.** 06 ve 13–18 sonrası. TEST ve GUNLUK, yeni `docs/mars/PILOT.md`. T01–31'in uygulanabilir bütün bölümleri kanıtlı. Ay ve gerçek satış bölümleri kapalı durumda doğrulanır. Eksik çoklu oyuncu testi tamamlanmış sayılamaz. İlk 20 gözlem ve ekonomi verisiyle açık hata listesi çıkar.

### D · Ay, ticari deneme ve büyüme

- [ ] **20 · P2 · Ay manifesti.** 19 sonrası. PlanetCatalog, RobotCatalog, PlanetService ve QuestCatalog, yeni `S/MoonLayout.lua`, `T/Planet_Test.lua`. Yedi yeni robot, üç işaret ve tek 2.530 bedel. T09–10, T14 ve T27. Yeni servis kopyalanmadan gezegen eklenir.
- [ ] **21 · P2 · Ücretsiz ve premium vitrin.** 04, 16 ve 19 sonrası. ShopService, CosmeticCatalog, Graphics ve Progress istemcisi, yeni `C/StoreView.lua` ve `T/Store_Test.lua`. İlk dört paket için sahiplik, bölgesel fiyat, iptal ve düşük grafik önizlemesi. T18–19, T24–26. Gerçek ürün kimliklerini yayın sahibi sağlar.
- [ ] **22 · P2 · Kademeli geçiş.** 19–21 sonrası. ReleaseFlags, DataService, README, TEST ve GUNLUK, yeni `docs/mars/ROLLOUT.md`. Köprü, test grubu, ücretli işlem uzlaştırma ve geri dönüş tatbikatı kayıtlı. T20–22 ve T30–31. Yayın sahibi kararıyla küçük kohorttan genişle. Kritik hatada dur.
- [ ] **23 · P2 · Denge deneyi.** 22 sonrası. EconomyConfig ve TelemetryService, yeni `docs/mars/BALANCE.md`. G60 zamanları, pasif pay, restorasyon ve D1/D7/D30 ölçülür. Yeterli sayı olmadan fark iddiası yok. T12, T17, T31.
- [ ] **24 · P3 · Sonraki sekiz dünya.** 20 ve 23 sonrası. PlanetCatalog, RobotCatalog, QuestCatalog ve bölge şablonları, yeni `docs/mars/WORLD_ACCEPTANCE.md`. Her gezegene ayrı değişiklik ve T06, T10, T14, T21, T25–30 kanıtı. Hazır olmayan dünyaya ödeme yapılamaz.
- [ ] **25 · P3 · Ustalık ve sezonlar.** 23 sonrası. CommunityService, QuestCatalog, CosmeticCatalog ve LeaderboardService, yeni `T/Season_Test.lua`. En fazla bir mekanik deneyi ve dört haftalık arşiv akışı. T15, T23–24 ve T31. Sonuç olumsuzsa görünüm hakları korunarak deney kapanır.

## Bitirme ölçütü

Bir kutu ancak bağımlılıkları geçtikten, ilgili testlerin gözlenen sonuçları ve dosya farkı kaydedildikten sonra işaretlenir. Bekleyen cihaz, hizmet ya da yayın kararı varsa kutu açık kalır. Araştırma, simülasyon, kod ve gerçek oyuncu gözlemini ayrı raporla.


## Araştırma günlüğü • 13 Aralık 2026

| Adım | Kanıt ve karar |
|---|---|
| Kaynak | Yerel 5f7f5fc ile uzak master arasındaki fark incelendi. Dosyalar [1528a37](https://github.com/alazfns/build-a-rescue-robot/commit/1528a37ba4c49db9f6a14673dd0927e68bc3153b) kopyasından okundu. Çalışma ağacı korunuyor |
| Pazar | [16 deneyim](kanit/pazar.csv), [123 satış kaydı](kanit/pass.csv) ve [ürün dizini](kanit/urunler.csv) karşılaştırıldı. Beş deneyimde DP kaydı alınamadı |
| Denge | [600 temel yol](kanit/kosular.csv) ve [iki içerik kapsamı](kanit/dengeli.csv) ile para stoku incelendi. İki ayrı albüm deneyi ve [rota yoğunluğu](kanit/yogunluk.csv) hesabı yapıldı |
| Karar | İlk hedef kısa kurtarma ve sergi. Kişisel SOS, sınırlı üretim, ücretsiz ilerleme ve kapalı ticaret pilotu |
| Kapsam | 13 Markdown ve 9 CSV. Kaynak kodu, Studio, canlı oyuncu verileri ve uzak depo değiştirilmedi. Uygulama testleri bekliyor |
