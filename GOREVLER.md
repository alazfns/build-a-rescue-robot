# GÖREVLER: kim ne yapıyor

> **13 Aralık 2026 güncellemesi:** Projeyi Yağız devralıyor. Sıradaki işler ve hazır promptlar `GOREV-YAGIZ.md` dosyasında (M1 → M2 → M3). Durum `DEVIR.md`'de. Aşağıdaki liste tarihçe.
> Biten: A1-A4, T1-T4, Y5-Y7, G1, denge ayarı, Mars 01-02.

Güncelleme: 12 Aralık 2026. Düzen: Claude görevi yazar, dağıtır ve denetler. İşi Codex'ler yapar.
Kurallar `AGENTS.md`'de. Her görev ayrı commit; bitince `GUNLUK.md`'ye not ve bu dosyada kutuyu işaretle.

## Çakışmamak için dosya sahipliği
| Kim | Dokunabildiği dosyalar |
|---|---|
| **Codex-Y** (Yağız'ın Codex'i) | `WorldService.lua` görsel kısımları, `BaseService.lua` içinde yalnız `buildPlot` görseli, yeni `DecorService.lua` |
| **Codex-A** (Alaz'ın Codex'i, Claude çağırır) | `src/client/*`, `StringsMajor.lua`, `LeaderboardService.lua` görünümü, `src/tests` |
| **Claude** | Brif, inceleme, Studio testi, `Config.lua` sayıları, birleştirme |

`Config.lua` sayıları ve `DataService` kimseye açık değil; değişiklik gerekiyorsa `GUNLUK.md`'ye "Claude'a istek" yaz.

## Codex-Y (Yağız): şimdiki işler → `GOREV-YAGIZ.md`
- [ ] **Y5.** Kayıttaki aşırı büyük sayılara üst sınır (`DataService`, Claude izin verdi).
- [ ] **Y6.** Tezgâh ağ trafiğini azalt (`ProgressService`).
- [ ] **Y7.** Ekonomi denge raporu (Python simülasyonu, kod değişikliği yok).

## Codex-Y (Yağız): görsel paket (BEKLEMEDE: önce T1 tuğla tarzı bitecek, sonra bu tarza göre)
- [~] **Y1. Robot üsleri.** → Codex-A T4 olarak yapıyor. Arsalar düz zemin ve duvar. Tycoon hissi ver: çit ya da alçak duvar, giriş kapısı, pad'lerin altında şarj ünitesi, toplayıcıya kasa görünümü. Pad konumları ve boyutları değişmez. Arsa başına en fazla 40 yeni parça, hepsi çarpışmasız dekor.
- [ ] **Y2. Güç tezgâhları sırası.** Halter, ağırlık rafı, zemin çizgileri, kademe arttıkça daha gösterişli. Tezgâh bölgeleri (`benchZones`) ve konumlar değişmez.
- [ ] **Y3. Eğitim istasyonları.** `PLAN.md` → "Codex: görsel" 2. madde: her istasyona kendi kimliği. Konumlar değişmez.
- [ ] **Y4. Liderlik panoları çevresi.** Podyum, spot ışığı, zemin. Pano yüzeyine dokunma.
- Her iş için: `python tools/build_rbxlx.py`, Studio'da Play, konsolda kırmızı hata yok, ekran görüntüsü. Telefonda 60 fps hedefi: az parça, az Neon.

## Codex-A (Alaz, Claude üzerinden)
- [x] A1 inceleme + düzeltme, A2 Türkçe, A3 küçük kusurlar, A4 görseller (12 Aralık)
- [x] T1 tuğla dönüşümü, T2 garaj + eğitim alanı, T3 performans (masaüstü 60 FPS) + yazı kalabalığı
- [ ] **T4. Robot üsleri tuğla tarzında** (çalışıyor; eski Y1 buraya alındı)
- [ ] **A1. v2.0 kod incelemesi.** `cd4266a..HEAD` farkını incele: hata, açık (RemoteFunction doğrulaması, veri çoğaltma), performans. Yalnız rapor, düzeltme yok.
- [ ] **A2. Türkçe eksikleri.** Haritadaki robot etiketleri (`BaseService` pad yazıları), "…'S BASE" tabelası ve pano "SERVER/GLOBAL" yazısı İngilizce. İstemci tarafında çeviri (LocLabel düzeni) ile çöz.
- [ ] **A3. Küçük arayüz kusurları.** Index ödül düğmesinde kutu çıkan emoji; Roblox sohbet penceresi sol menünün üstüne açılıyor.
- [ ] **A4. Küçük resim ve ikon.** 1920x1080 küçük resim, 512x512 ikon. Görsel üretimi CLI'dan olmuyorsa ChatGPT uygulamasından.

## Claude
- [ ] Brifleri yaz, Codex-A'yı çağır, çıktıları denetle.
- [ ] 2 oyunculu Studio testi ve telefon görünümü (alt ajanla).
- [ ] Karar bekleyen: `fx_neon` / `fx_smoke` efektleri elde edilemiyor (testte çıktı); kutuya mı eklensin, Alaz'a sorulacak.
