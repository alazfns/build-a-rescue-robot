# AGENTS.md: Build a Rescue Robot! (Codex / ChatGPT için)

Bu oyunu iki yapay zekâ birlikte geliştiriyor:
- **Claude (Claude Code):** oyun sistemleri, ekonomi ve sunucu kodu.
- **Codex / ChatGPT:** çevre, harita ve görsel güzelleştirme.

Sahibi Alaz. Yazışma dili Türkçe.

## Önce oku
1. `DEVIR.md` ve `docs/mars/PLAN.md`: güncel durum ve yol haritası.
2. `GUNLUK.md`: son değişiklikler. **Her iş bitince en üste kendi girdini yaz** (şablon dosyanın başında).
3. `README.md`: oyunun sistemleri. `TEST.md`: neyin denendiği.

## Proje nasıl çalışır
- Kaynak dosyalar `src/` altında (Rojo yapısı, `default.project.json`):
  - `src/shared/` → ReplicatedStorage.Shared. `Config.lua` bütün sayıları, `Strings.lua` bütün metinleri (en/tr) tutar.
  - `src/server/` → ServerScriptService.Server. `Main.server.lua` ve `Services/*.lua`.
  - `src/client/` → StarterPlayerScripts.Client. `*.client.lua` dosyaları LocalScript olur.
- **Harita kodla üretiliyor.** Garaj, eğitim alanı ve görev arenaları oyun açılınca `src/server/Services/WorldService.lua` tarafından kuruluyor. Studio'daki mekân dosyasında elle yapılmış model yok.
- Derleme: `python tools/build_rbxlx.py` komutu `Build_a_Rescue_Robot.rbxlx` dosyasını yalnız `src/` içinden üretir.
  - **Studio'da elle yapılan değişiklik bir sonraki derlemede silinir.** Kalıcı olması gereken her şey `src/` içinde koda dönüşmeli.
  - Rojo ile canlı senkron da kullanılabilir (`rojo serve`). Kaynak yine `src/`.
- Dil: Luau, ama **Lua 5.1 ile uyumlu yaz**:
  - `+=`, `continue` ve tip açıklamaları (`: number`) yok.
  - Claude'un sözdizimi denetleyicisi bunlarda hata veriyor.

## Codex'in alanı (görsel)
**Serbest:**
- Renk, malzeme, ışık (`WorldService.SetupLighting`).
- Süs parçaları (`decor(...)`, yani CanCollide=false olanlar).
- Gökyüzü, atmosfer, parçacık efektleri, tabelalar.
- Garajdaki ve eğitim alanındaki dekor.
- Arenalara görsel tema.
- Arayüz renkleri ve ikonları (`TH` tema tabloları istemci dosyalarının başında).

**Önerilen yapı:** Yeni süsleri mümkünse ayrı bir dosyaya koy: `src/server/Services/DecorService.lua`. Bunu `Main.server.lua`'da `WorldService.BuildHub()` çağrısından sonra çalıştır. Böylece Claude'un sistem değişiklikleriyle çakışma azalır.

**Dokunmadan önce `GUNLUK.md`'ye not düş, mümkünse hiç dokunma:**
- **Eğitim istasyonlarının yeri:** x = -75, -45, -15, 15, 45, 75 ve z = 42. Yol izi ve istasyon algılama (`StationAt`) bu konumlara bağlı.
- **Spawn ve ev konumu:** spawn (0, 0.5, -10), `HomeCFrame` (0, 5, -4).
- **Arenalardaki oyun geometrisi:**
  - `solid(...)` ile kurulanlar, `addZone` bölgeleri, enkaz, plato eğimi, ada, güvenli bölge.
  - Bunlar görevin zorluğunu belirliyor: tırmanma açısı, yüzme, güç kapısı.
- **Öznitelik ve etiket adları:** `SOSOwner`, `SafeOwner`, `Station`, `BaseSpeed`, `TurnRate`, `Accel`, `Pets`, `PetSkin`.
- **Çarpışma grupları** (`SetupCollision`).
- **Sistem dosyaları:**
  - Ekonomi ve veri: `DataService`, `MissionService`, `TrainingService`, `RewardService`, `ShopService`, `RetentionService`, `Config.lua`'daki sayılar.
  - Bu dosyalar Claude'un alanı. Değişiklik gerekirse `GUNLUK.md`'ye "Claude'a istek" diye yaz.
- **`Config.DataVersion`:** Kayıt şeması. Değiştirme.

## Kurallar
- **Dış varlıklar (mesh, ses, görsel):** Yalnız Roblox Creator Store'dan ücretsiz ve kullanımı açık olanlar ya da Alaz'ın onayladıkları. Asset ID'yi ve kaynağı `varliklar.md`'ye yaz. **Uydurma asset ID yazma.**
- **Robux:** Gamepass ve ürün ID'leri (`Config.GamePasses`, `Config.Products`) boş kalır, onları Alaz dolduracak. Robux ile rastgele ödül (loot box) satılmaz.
- **Performans:** Hedef telefonda 60 fps.
  - Çok sayıda küçük parça yerine az sayıda büyük parça ya da mesh kullan.
  - Neon ve ışık kaynaklarını abartma.
  - Arenalar oyuncu başına kuruluyor; arena süsleri ucuz olmalı.
- **Doğrulama:** İş bitince `python tools/build_rbxlx.py` çalıştır, Studio'da Play ile aç ve Output'ta kırmızı hata olmadığını kontrol et. Denemediğin şeye "çalışıyor" deme; `GUNLUK.md`'de "denendi / denenmedi" diye ayır.
- **Studio pencerelerini kapat.** Aynı anda tek geçici test kopyası açık tut. Test bittiğinde, hata aldığında veya kullanıcı işi durdurduğunda Play’i durdur ve bu iş için açtığın tüm geçici Roblox Studio pencerelerini ve sekmelerini kapat. Son yanıtından önce açık Studio listesinden kapandıklarını doğrula. Kapatamadığın pencereyi bildir. Kullanıcının önceden açık olan pencerelerini, sekmelerini ve kaydedilmemiş çalışmalarını koru.
- **Git:** Ortak repo: https://github.com/alazfns/build-a-rescue-robot (herkese açık, dal `master`).
  - Yağız (`Yagozdemir`) yazma yetkili ortak çalışan. Codex de işini **buraya** push'lar, ayrı repoya değil.
  - Her işe başlamadan önce `git pull --rebase origin master`. Push'tan önce tekrar `git pull --rebase`.
  - Force push, rebase ile başkasının commit'ini silme ve `reset --hard` yasak.
  - Her iş ayrı commit. Mesaj Türkçe, başında `[codex]` ya da `[yagiz]` olsun. İşi `GUNLUK.md`'ye de yaz.
  - Derlenmiş `Build_a_Rescue_Robot.rbxlx` dosyası da commit'lenir: önce `python tools/build_rbxlx.py` çalıştır.
