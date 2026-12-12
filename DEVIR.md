# DEVİR NOTU: yeni oturum buradan başlasın

Yazan: Claude, 12 Aralık 2026 akşamı. Bu oturum çok uzadı, iş yeni oturuma devrediliyor.
Yeni oturum `C:\0-Brain\Claude.Projeler\roblox` klasöründe açılacak.

## Okuma sırası
1. `../CLAUDE.md` (roblox atölyesinin kuralları)
2. Bu dosya
3. `AGENTS.md`, `PLAN.md`, `GUNLUK.md` (en üstteki 3 girdi), `README.md` (v2.0 tablosu)

## Durum: v2.0.0 yerelde hazır, GitHub'da değil
Commit'ler (12 Aralık'ta GitHub'a push'landı, `origin/master` = `ab5f725` ve sonrası):

| Commit | Ne |
|---|---|
| `24a6d70` | Codex incelemesi (`INCELEME-2026-12-12.md`) |
| `68b62e9` | Codex'in v1.2'si alındı |
| `eac7910` | v2.0 Major Update |
| (bu not) | Devir notu |

**Push'landı (12 Aralık).** Remote: `origin` = https://github.com/alazfns/build-a-rescue-robot (herkese açık kalıyor, Alaz'ın kararı).
**Yağız (`Yagozdemir`) yazma yetkisiyle davet edildi.** Projenin kalanına o devam edecek. Kurallar `AGENTS.md` → Git bölümünde. Her oturumda önce `git pull --rebase origin master`: repo artık iki kişilik.

### Codex nerede çalışıyor
- Codex işini kendi özel reposuna push'luyor: `Yagozdemir/build-a-rescue-robot`. Daveti 12 Aralık'ta Alaz'ın onayıyla kabul ettik.
- O repoda proje, `arkada-m-sana-bir-repo-yollad/outputs/build-a-rescue-robot-master/` altında düz kopya olarak duruyor. Git geçmişi bizimkiyle ortak değil.
- Artık ortak repo `alazfns/build-a-rescue-robot`. Yağız ve Codex buraya push'lar. Eski `Yagozdemir/...` reposu kullanılmıyor.

### Major Update PDF'i
- Kaynak: Alaz'ın `Downloads\83jd6f3.pdf` dosyası, 13 bölüm.
- Eşleme kararları:
  - "tank" = oyuncunun kurtarma aracı.
  - "Gold" = $.
  - "bench" = yeni GÜÇ TEZGÂHLARI sırası (z=96).
- Altı stat istasyonu (x = -75…75, z = 42) ve görev geometrisi değişmedi.
- PDF'teki "30/60 dk bench açma" bizde yoktu; kaldırılacak bir şey çıkmadı.

## Mimari (v2.0)
- `src/shared/Config.lua` → "v2.0 MAJOR UPDATE" bölümü. Bütün sayılar burada:
  - Rarities, Bots (21 robot), Benches, Rebirth fonksiyonları
  - Tanks (10 tank), skin/efekt (`Config.Cosmetics` içinde Kind=Paint/Effect)
  - PlaytimeRewards (12), WeeklyRewards (7), Premium, Base ayarları, Boards
  - `Config.DataVersion = 5`
- Sunucu:
  - `ProgressService`: güç, rebirth, oynama/haftalık ödüller, kutular, tanklar, skin, Index, VIP/MVP, saniyelik döngü, `state.major`.
  - `BaseService`: 8 arsa (z = -140 / -215), yerleştirme, gelir, birikim, çevrim dışı kazanç, ziyaret.
  - `LeaderboardService`: 5 fiziksel global pano (z = 138), OrderedDataStore.
  - `MissionService`: kurtarılan robotun türünü ve nadirliğini `ProgressService.RollBot` seçiyor. Teslimde robot envantere giriyor, Legendary ve üstü duyuruluyor.
  - `RobotService`: gövde `TankModels`'ten geliyor; efektler `AddEffect` ile kuruluyor ("RobotFX" etiketi); VIP/MVP isim etiketi.
  - `TrainingService`: yalnız stat istasyonları kaldı. Eski hediye, işçi maaşı ve günlük para serisi kaldırıldı.
- Paylaşılan:
  - `TankModels.Build(tankId, opts, piece)` ve `BotModels.Build(botId, piece)`. Aynı kod hem sunucuda hem istemci önizlemesinde kullanılıyor.
  - `StringsMajor.lua` (yeni metinler, en ve tr).
- İstemci:
  - `Progress.client.lua`: 7 panel (Rebirth, Tanklar, Kozmetik, Robot Üssü, Index, Ödüller, Giriş), dock, tezgâh HUD'u, sohbet etiketi.
  - `Main.client.lua`: sürüş. W ile tank kameranın yatay yönüne gider, S geri vites.

## Studio'da test yöntemi (işe yaradı)
- Derleme: `python tools/build_rbxlx.py`. Kopyayı scratchpad'e alıp Studio'yu onunla aç; proje dosyasını Studio'da kaydetme.
- Sözdizimi denetleyici: `C:\Users\TEKNOPLUS\AppData\Local\Temp\claude\s\978971001346\scratchpad\tools\luacheck.py`. Temp klasöründe duruyor, silinmiş olabilir.
- Sunucu test kancası (yalnız Studio): `game.ServerStorage.RRDebug:Invoke(...)`
  - `"call", "BuyTank", "scout"`: herhangi bir istek işleyicisini gerçek istemci isteği gibi çalıştırır, sonucu JSON döner.
  - `"state"`, `"cash", n`, `"power", n`, `"rebirths", n`
  - `"bot", id`, `"allbots"`, `"pass", "mvp"`
  - `"playtime", sn`, `"yesterday"`, `"offline", sn`
  - `"rare", "mythic"`, `"finish"`
- Panel tıklama: `user_mouse_input` ile `x/y` kullan. y koordinatı GUI'nin AbsolutePosition'ı (üst bar payı eklenmeden). `instance_path` aynı adlı düğmelerde yanlış yere tıklıyor.

## Denendi (12 Aralık, tek oyuncu, Studio)
- Kırmızı konsol hatası yok.
- Tank alma: rebirth ve Robux kilitleri doğru çalışıyor.
- Rebirth, tezgâh gücü.
- Üs: yerleştirme ve kopya koruması, gelir, toplama, yer açma, çevrim dışı kazanç.
- Ödüller: 12 oynama ödülü, haftalık giriş, Index.
- Mitik robot, MVP.
- Sürüş: yalnız W ile tank 90° dönüp kamera yönüne gitti.
- Ekran görüntüsüyle bakılanlar: 10 tank, üs, panolar, tezgâhlar, 7 panel.

## 12 Aralık gecesi eki: GitHub taraması
- Rapor: `GITHUB-TARAMA-2026-12-12.md`. Ayrıntı ve rakamlar `GUNLUK.md` ve `TEST.md`'de.
- Panel kapanma hatası düzeltildi.
- Kamera sarsıntısı eklendi (`Feel.client.lua` + MIT CameraShaker).
- Birim testleri eklendi: `src/tests`, 31 test.
- **Karar bekleyen:** `fx_neon` ve `fx_smoke` efektleri elde edilemiyor. Test kasıtlı olarak kırmızı.

## Denenmedi / açık işler (öncelik sırasıyla)
1. **2 oyunculu Studio testi** (Test → Clients 2): x_rare duyurusu iki ekranda, üs ziyareti, ortak kurtarma, sohbet [VIP]/[MVP] etiketi.
2. Efektlerin görüntüsü (yalnız sayıları kontrol edildi). Telefon görünümü (Device Simulator) ve dokunmatik sürüş.
3. Küçük kusurlar:
   - Haritadaki robot adları, nadirlik yazıları ve "…'S BASE" tabelası İngilizce.
   - Panolarda avatar fotoğrafı Studio'da boş geldi.
   - Index ödül düğmesindeki emoji kutu olarak görünüyor.
   - Roblox sohbet penceresi sol menünün üstüne açılıyor.
4. Denge: Secret robot 75 $/sn veriyor ve 1 saatlik çevrim dışı kazanç çok büyük çıkabiliyor. Alaz oynayıp "his"e bakmalı. Sayılar Config'te.
5. Alaz'ın işleri:
   - Game Pass (vip, mvp, premiumbench) ve ürün (tank_legendary) ID'lerini Config'e yazmak.
   - Studio'da API erişimini açmak.

## Sınırlar (değişmedi)
- Dış asset yalnız CC0 ya da Alaz onaylı olmalı; kaynağı `varliklar.md`'ye yazılır. Uydurma asset ID yasak.
- Robux ile şans kutusu satılmaz. Kutular yalnız oyun içi ödül.
- Para, hesap, yayın ve push Alaz'ın onayıyla yapılır.
- Denemediğin şeye "çalışıyor" deme.

## Yeni araç: Higgsfield (12 Aralık kuruldu, RAFA KALDIRILDI)
- **Durum:** Alaz şimdilik rafa kaldırdı. Giriş yapılmadı, plan alınmadı. Alaz istemeden açma.
- **Öğrenilen:** "Unlimited" modeller yalnız higgsfield.ai sitesinde geçerli; CLI ve MCP her üretimde kredi harcar. Kaynak: higgsfield.ai/pricing.md, 12 Aralık.
  - Free: 0 kredi.
  - Starter: 19 $/ay, 270 kredi. Küçük resim ve ikon için yeter.
  - Plus: 59 $/ay, yıllıkta 35 $/ay.
- `higgsfield` CLI v1.2.2 kuruldu. 9 skill `~/.claude/skills/higgsfield-*` altında.
- Giriş: `higgsfield auth login` (Alaz tarayıcıda onaylar). Durumunu `higgsfield account` ile kontrol et.
- Roblox için kullanım alanı: küçük resim (1920x1080) ve ikon (512x512). `higgsfield-generate` ya da `higgsfield-youtube-thumbnail` skill'i kullanılabilir.
- Higgsfield kredi harcar. Üretmeden önce maliyeti `generate cost` ile göster ve Alaz'a sor.
- Üretilen görsel oyunun içine asset olarak girecekse lisans ve kaynak `varliklar.md`'ye yazılır.
