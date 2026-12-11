# BUILD A RESCUE ROBOT! (v0.1 MVP)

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
| `src/client/Main.client.lua` | Arayüz, HUD, bildirimler |

## Neler var
- 15 parça, 5 yuva (Drive, Motor, Tool, Battery, Utility), mağaza + envanter + takma
- 2 görev: RUBBLE RUN (enkaz yavaşlatır) ve FLOOD ZONE (su yavaşlatır, ilki bitince açılır)
- Her oyuncuya ayrı görev alanı, batarya süresi, kurtarma (E) ve teslim (E), kapasite ve menzil
- Teslim edilen robotun parası süre bitse de oyuncuda kalır, bonus yalnız görev bitince
- PC (WASD + E) ve mobil (Roblox joystick + dokunmatik düğmeler), takip kamerası
- Kayıt, global sıralama, sunucu taraflı doğrulama, istek hız sınırı
- Arayüz cihaz Türkçe ise Türkçe, değilse İngilizce

## Test durumu (12 Aralık 2026, Studio'da elle denendi)
Çalıştığı görüldü: açılış, garaj, parça satın alma ve takma, görev başlatma, sürüş, enkaz yavaşlaması,
kurtarma, teslim ve para, kapasite sınırı, Rubble Run tamamlama ve bonus, Flood Zone kilidinin açılması, suda yavaşlama ve yüzdürücü, batarya bitişi, garaja dönüş.

**Denenmedi:** FLOOD ZONE'u 4 robotla bitirme, gerçek DataStore kaydı (Studio'da kapalı),
global sıralama, mobil cihaz, 2+ oyuncu. Ayrıntı: `TEST.md`.

## Bilinçli sınırlar (v0.1)
- Robot hareketi Humanoid tabanlı (kinematik). Gerçek fizikle parça yerleştirme yok.
- Ses yok: uydurma asset ID kullanmamak için eklenmedi. Creator Store'dan lisansı uygun ses seçilip eklenmeli.
- Gamepass / Developer Product yok. Ürün ID'leri Creator Dashboard'da açılmadan yazılamaz.
