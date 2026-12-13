# Yeni fikirler (14 Aralık 2026, Claude)

Hepsi oyunun şu anki çekirdeğine dayanıyor: SOS al → kişisel araçla Mars'a git → robotu kurtar → katlı üsse yerleştir → gelir → Rebirth. Karar Alaz'ın; seçilenler Codex/Yağız görevine çevrilir.

**Neden bunlar:**
- Roblox önerileri artık uzun dönem tutunmaya (28 gün) bakıyor.
- Tycoon türünde oyuncuyu tutan üç şey öne çıkıyor:
  - Yarın geri gelme sebebi.
  - Komşunun üssünü görüp kıyaslama, yani PvP'siz rekabet.
  - Oyundan çıkanı cezalandırmamak.
- Popüler oyunlarda koleksiyon ve birlikte oynama (co-op) yükselişte.

Kaynaklar:
- [rowatcher: tycoon](https://rowatcher.com/news/tycoon-games-the-genre-that-built-roblox-and-still-hasn-t-peaked)
- [rowatcher: tutunma](https://rowatcher.com/news/how-top-roblox-games-keep-players-coming-back-retention-mechanics-that-work)
- [games.gg Aralık trendleri](https://games.gg/news/roblox-top-games-and-trends-december-2025/)

Bu verinin bir kısmı düşük otoriteli bloglardan; kesin rakam değil, yön gösterir.

## Öncelikli 5 (en çok değer / en az iş)

| # | Fikir | Ne katar | İş |
|---|---|---|---|
| F1 | **Robot birleştirme (yıldız)** | 3 aynı robot birleşince 1 adet ★2 robot çıkar; ★2 robotlardan 3'ü 1 adet ★3 yapar. Her yıldız geliri yükseltir ve modele parıltı ekler. 26 yuvaya anlam katar; tekrar çıkan robot çöp olmaz. | Orta: BaseService, Config, panel. |
| F2 | **Saatlik Mars olayı** | Her saat başı 10 dakikalık toz fırtınası ya da meteor yağmuru. Nadir robot oranı artar, görüş azalır, sohbette geri sayım görünür. Oyuncuya "saat başı gel" randevusu verir. | Az-orta: MissionService, Lighting, duyuru. |
| F3 | **Ortak büyük SOS (2–4 kişi)** | Dev bir robot (ör. "Titan Rover"), tek araçla çekilemez; 2–4 oyuncu kendi araçlarıyla birlikte çeker. Ödül herkese gider. Mevcut ortak kurtarma (community) sistemini Mars'a taşır. | Orta-büyük: fizik ve ağ testi gerekir. |
| F4 | **Araç garajı / özelleştirme** | Kişisel araç artık var: renk, tekerlek, anten, korna Gold ile alınır. Üssün önünde park eder, herkes görür. Robux tarafı yalnız kozmetik paket olabilir. | Az-orta: TankModels, panel. |
| F5 | **Üs puanı ve beğeni** | Ziyaretçi bir üsse 👍 bırakır (günde oyuncu başı 1). "En beğenilen üs" panosu kurulur. Katlı üs ve araç süsleri bu sayede gösterişe dönüşür. | Az: BaseService, LeaderboardService (N2'deki ziyaret düzeltmesinden sonra). |

## Sonraki dalga

- **Robot işleri:** Yerleştirilen robot "madenci / tamirci / tarayıcı" olarak atanır. Tamirci aracın pilini yavaş doldurur, tarayıcı nadir SOS'u biraz önce gösterir. Robotlar dekor olmaktan çıkar, oynanışa bağlanır.
- **Kat temaları:** Kat 2 ve Kat 3 açılınca tema seçilir (laboratuvar, sera, hangar). Görünüş Gold ile alınır, gelir etkisi yoktur.
- **Kurtarma rekoru:** Her rota için "en hızlı kurtarma" panosu. Rekabet var, birbirini engelleme yok.
- **Robot günlüğü hikâyesi:** Index'teki her robotun 1–2 satırlık hikâyesi olur; yeni gezegen (Ay, Mars plan 20) açılınca hikâye devam eder.
- **Davet ödülü:** Arkadaşınla aynı sunucuda görev bitirirsen ikiniz de +%10 Gold alırsınız (Party API). Arkadaşla oynamayı ödüllendirir.

## Bilerek önerilmeyenler

- **Robux karşılığı şans kutusu:** Kural gereği yok.
- **Başkasının üssünden robot çalma:** Popüler bir mekanik, ama oyundan çıkan oyuncuyu cezalandırır ve sertleştirir. İstenirse yumuşak hâli şu olabilir: rakip üsse "ziyaret görevi" yapılır, kimseden bir şey eksilmez.
- **Çevrim dışı kazancı geri açmak:** Yağız aktif oyun tasarımına geçti; bunu kendisi kapattı.
