# DEVİR NOTU: projeyi buradan devral

Güncelleme: 13 Aralık 2026 akşamı (Claude). Son commit: `441dc17`.
**Devralan: Yağız (`Yagozdemir`) ve onun Codex'i.** Alaz işi sana bırakıyor; bu dosya, sormadan devam edebilmen için gereken her şeyi içeriyor.

> **17 Aralık eki (Claude): koloni dalı master'a birleşti.** Bundan sonra ana sürüm `master`. Aşağıdaki eski notlarla çelişirse bu bölüm ve kod geçerlidir.
> - Gelenler: koloni haritası, gizli kazı yerleriyle büyük Mars, saatlik görevler, anahtarlı sandıklar (Robux yok), yeni araç modelleri, robot görselli envanter ve bilgi kartı, robotu elde taşıma, yerleştirme önizlemesi, yenilenen üs, grafik.
> - Yürürlükteki tercihler: yaya zıplayabilir, araçta zıplama kapalı. Kat 2 = 2 rebirth + 2.500, Kat 3 = 4 rebirth + 7.500 para.
> - Test: iki istemcili Studio testi geçti, UnitTest 77/77 (`TEST.md`).
> - Açık: sohbetin gerçek iki hesapla denenmesi, gerçek telefon, canlı DataStore, sekiz gerçek oyuncu, ilk 3 dakika ve ilk oturum ölçümü.

> **14 Aralık eki (Claude):** Yağız'ın ChatGPT'sinin yazdığı büyük istek K1–K3 olarak Codex'e yaptırıldı, denetlendi, push'landı:
> - **K1** `7ffbeab`: spawn önündeki Power Bench kalktı. `Config.MoveZones` (garaj ve üslerde hız 28, zıplama kapalı; dışarıda 16) ve `MoveZoneService`.
> - **K2** `9679f7e`: her oyuncunun aracı kendi üssünde. Görev garajda seçilir (`MissionService.Select`), araca üsteki park yerinden binilir. `premiumbench` kalktı, x2 güç takviyesi x2 Gold oldu.
> - **K3** `afe70a4`: katlı üs (`Config.BaseFloors`: 8/8/10 yuva, Kat 2 10.000, Kat 3 30.000 Gold). `data.Base.Floors` alanı, eski kayıt göçü, `BaseFloors_Test`.
> - UnitTest 57/58 (bilinen fx testi). Telefon FPS ve gerçek DataStore denenmedi.
> - Alaz'ın "his" kontrolü bekleyenler: kat fiyatları ve x2 Gold. Codex'in limiti doldu; sıradaki işleri Yağız alır.

## 1. İlk 10 dakika
1. `git pull --rebase origin master`
2. Okuma sırası:
   1. Bu dosya.
   2. `AGENTS.md` (kurallar).
   3. `GOREV-YAGIZ.md` (sıradaki işler, hazır promptlarla).
   4. `GUNLUK.md` (en üstteki 10 girdi).
   5. `docs/mars/PLAN.md`.
3. Derle ve dene:
   1. `python tools/build_rbxlx.py`
   2. `Build_a_Rescue_Robot.rbxlx`'i Studio'da aç, Play, Output'ta kırmızı hata olmasın.

## 2. Oyunun durumu
Sürüm **v2.0** ve oyuncak tuğla görünümü. Mars planının ilk iki adımı yapıldı.

| Alan | Durum |
|---|---|
| v2.0 sistemleri | Rebirth ve güç tezgâhları, 10 tank (`TankModels`), skin ve efekt, VIP/MVP, 5 fiziksel global pano, 21 robot ve 7 nadirlik, robot üssü (8 arsa), Robot Index, 12'li oynama ödülü, 7 günlük giriş, kamera yönlü sürüş. Ayrıntı `README.md` v2.0 tablosunda. |
| Görünüş | T1–T4: harita, garaj, eğitim alanı, güç tezgâhları ve üsler tuğla tarzında. Referans görseller `gorseller/referans/`. |
| Arayüz | Türkçe eksikleri (A2) ve küçük kusurlar (A3) düzeltildi. Uzak açıda yazı kalabalığı giderildi (T3). |
| Performans | Masaüstünde 60 FPS, v1.1 ile aynı. Telefonda ölçülmedi. |
| Denge | Secret robot geliri 75, çevrim dışı oran 0,25. Gerekçe: `tools/denge_deney.py` ve `GUNLUK.md` 13 Aralık girdisi. |
| Güvenlik | Y5: kayıtta sayı sınırları. G1: kayıt yabancı kilitte artık "kaydedildi" demiyor; Robux fişi yalnız kayıt yazılınca onaylanıyor. A1: isteklerde sayı doğrulaması. |
| Mars | 01 (`docs/mars/BASELINE.md`) ve 02 (`ReleaseFlags`, 4 anahtar, hepsi KAPALI) yapıldı. Anahtarlar kapalıyken oyun v2.0 ile aynı. |
| Testler | Studio'da `ServerStorage.UnitTest`: 33/34 geçiyor. Tek hata bilinen bir karar konusu: `fx_neon` ve `fx_smoke` efektleri hiçbir kutudan çıkmıyor. |

## 3. Sıradaki iş: Mars 03–04
Hazır prompt `GOREV-YAGIZ.md` → **M1** başlığında. Kısaca:
- G1 (`5c90a95`), 03 ve 04'ün bir kısmını zaten yaptı:
  - Yabancı kilitte `Save` false dönüyor.
  - Kayıtlar `p.saving` ile sıraya alınıyor.
  - Fiş yalnız kayıt yazılınca onaylanıyor.
- **Kalanlar:** Kilit nesli ya da revision, doğrulanmış yazma, zaman payı, kayıtsızken ticaretin kapalı olması, plandaki T18–T20 ve T30 testleri.
- Ondan sonra 05 (sayısal sözleşme). **06 (kayıt göçü) ve DataVersion değişikliği Alaz'ın açık onayı olmadan yapılmaz.**

## 4. Çalışma düzeni (bugüne kadar işe yarayan)
- **Bir iş, bir commit.** Biri bitmeden ötekine geçilmez.
- **Commit:** Mesaj başı `[yagiz]` ya da `[codex]`. Önce `git pull --rebase origin master`. Force push yok.
- **Her işten sonra:**
  - `python tools/build_rbxlx.py`
  - `python tools/luacheck.py <dosya>`: Lua 5.1 uyumu ve parantez dengesi. Not: bu denetleyici mantık hatası yakalamaz.
  - Studio'da Play ve kırmızı hata kontrolü.
  - `GUNLUK.md`'nin en üstüne girdi; "denendi" ile "denenmedi" ayrı yazılır.
- **Codex ayarı:** En güçlü model (GPT-6.2 Sol), seviye Yüksek. Codex'e Roblox Studio MCP bağlanabilir. Alaz'ın bilgisayarında `~/.codex/config.toml` içinde `mcp_servers.roblox_studio` var:
  - `command = "cmd.exe"`
  - `args = ["/c", "<LocalAppData>\\Roblox\\mcp.bat"]`
- **Studio kuralı:**
  - Studio'da elle yapılan değişiklik bir sonraki derlemede silinir. Kalıcı her şey `src/` içinde kod olur.
  - Test kopyasını kaydetme.
  - İş bitince geçici Studio pencerelerini kapat (`AGENTS.md`).
- **Kod ve görev sahipliği:** Sıradaki işler `GOREV-YAGIZ.md`'de. Şu an sen tek geliştiricisin. `Config.lua` sayıları ve `DataService` hassas: değiştirmeden önce `GUNLUK.md`'ye gerekçeyi yaz.

## 5. Studio test kancası (yalnız Studio)
`game.ServerStorage.RRDebug:Invoke(...)`:
- `"call", "BuyTank", "scout"`: herhangi bir istek işleyicisini istemciden gelmiş gibi çalıştırır, JSON döner.
- `"state"`: oyuncu durumunu döner.
- Değer ayarlama:
  - `"cash", n`
  - `"power", n`
  - `"rebirths", n`
  - `"playtime", sn`
- Robot ve üyelik:
  - `"bot", id`
  - `"allbots"`
  - `"pass", "mvp"`
- Zaman benzetimi:
  - `"yesterday"`: haftalık giriş için son günü düne alır.
  - `"offline", sn`: çevrim dışı kazanç için.
- Görev:
  - `"start", "rubble_run", 1`
  - `"rare", "mythic"`: o nadirlikte robotlu görev başlatır.
  - `"finish"`: görevi gerçek kurtarma ve teslim koduyla bitirir.

## 6. Bilinen açıklar ve denenmeyenler
1. **2 oyunculu test yapılmadı.** Studio → Test → Clients: 2. Bakılacaklar: nadir robot duyurusu, üs ziyareti, ortak kurtarma, sohbet [VIP]/[MVP] etiketi.
2. Gerçek DataStore, global panolar ve gerçek Robux satın alma denenmedi (Studio'da API kapalı). Panolarda avatar fotoğrafı Studio'da boş geliyor.
3. Telefonda FPS ve dokunmatik sürüş ölçülmedi.
4. `fx_neon` / `fx_smoke` hiçbir yoldan elde edilemiyor. Mars planı 16'da "ücretsiz kazanma yolu" öneriliyor.
5. Roblox sohbet penceresi sol menünün üstüne açılabiliyor.

## 7. Alaz'ın kararını bekleyenler (sen karar verme, ona sor)
- Küçük resim ve ikon seçimi. Adaylar `gorseller/`; arkadaşının yatay tuğla görseli önde.
- Game Pass (vip, mvp, premiumbench) ve ürün (tank_legendary) ID'leri. Creator Dashboard'u Alaz açar; ID'ler `Config.GamePasses` ve `Config.Products` içine yazılır.
- Mars 06: DataVersion 6'ya geçiş ve canlı kayıt göçü.
- Yayın, para, reklam.

## 8. Değişmeyen sınırlar
- Robux ile şans kutusu satılmaz. Kutular yalnız oyun içi ödül.
- Dış asset yalnız CC0 ya da Alaz onaylı olur; kaynağı `varliklar.md`'ye yazılır. Uydurma asset ID yasak.
- "LEGO" adı ve logosu hiçbir yerde kullanılmaz; tarzın adı "oyuncak tuğla".
- Denemediğin şeye "çalışıyor" deme.

## 9. Belge haritası
| Dosya | Ne |
|---|---|
| `README.md` | Oyunun sistemleri, v2.0 tablosu, Alaz'ın elle yapacakları |
| `AGENTS.md` | Kurallar, dokunulmaz yerler, git düzeni |
| `GOREV-YAGIZ.md` | Sıradaki işler, hazır Codex promptları |
| `GUNLUK.md` | Ortak değişiklik günlüğü |
| `docs/mars/` | Mars geliştirme planı (25 iş) ve kanıtları |
| `FIKIRLER.md` | Yeni sistem fikirleri ve araştırma notu |
| `TEST.md` | Test sonuçları |
| `tools/` | `build_rbxlx.py` (derleme), `luacheck.py` (sözdizimi), `denge_sim.py` ve `denge_deney.py` (ekonomi) |
