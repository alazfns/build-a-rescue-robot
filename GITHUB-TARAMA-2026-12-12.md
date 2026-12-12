# GitHub taraması: oyuna ne işe yarar? (12 Aralık 2026, Claude)

Alaz'ın isteği: "GitHub'ı baştan aşağı araştır, gerekli repoları çek, test et, geliştirmeleri yap."
Tarama `gh` API ile yapıldı. Her reponun lisansı API'den, sözdizimi gerçek kaynak dosyadan kontrol edildi.

## Alınanlar ve sonuçları
| Repo | Lisans | Ne için | Sonuç |
|---|---|---|---|
| [luau-lang/luau](https://github.com/luau-lang/luau) 0.750 (`luau-analyze`) | MIT | Resmî Luau denetleyicisi | **Gerçek bir hata buldu:** sol menüde GÜNLÜK, KOLEKSİYON ve MAĞAZA ikinci tıklamada kapanmıyordu (`x and nil or y` her zaman `y` döner). Düzeltildi ve Studio'da tıklayarak denendi. |
| [Kampfkarren/selene](https://github.com/Kampfkarren/selene) 0.33.0 | MPL-2.0 | Roblox kurallı linter | 0 hata. 46 uyarının hepsi stil uyarısı (aynı satırda iki komut, kullanılmayan değişken, `UDim2.fromScale` önerisi). Davranışı bozan bir şey çıkmadı. |
| [Sleitnick/RbxCameraShaker](https://github.com/Sleitnick/RbxCameraShaker) | MIT | Kamera sarsıntısı (oyun hissi) | Oyuna eklendi: `src/shared/Vendor/CameraShaker`, `src/client/Feel.client.lua`. |
| Roblox Studio MCP `rbx-unit-test` skill'inin koşucusu | (Roblox) | Birim testi | `src/tests/` altında 31 test. Biri gerçek bir veri hatası buldu (aşağıda). |

Çalıştırılabilir araçlar (`luau-analyze`, `selene`) projeye kurulmadı. Yalnız geçici klasörde çalıştırıldılar.
Yeniden çalıştırma: `TEST.md` → "Statik denetim".

## Alınmayanlar (neden)
- **ProfileStore** (MadStudioRoblox, Apache-2.0): Taramanın 1 numaralı önerisiydi. Ancak bizim `DataService` zaten UpdateAsync, oturum kilidi, tekrar deneme ve BindToClose yapıyor. Geçiş canlı veri şemasına (v5) dokunur; riski kazancından büyük.
- **RbxUtil** (Trove, Signal, Spring), **spr**, **jest-roblox**, **Promise**: hepsi tipli Luau ile yazılmış. `AGENTS.md`'deki "Lua 5.1 uyumlu yaz" kuralına uymuyorlar ve bugün çözdükleri somut bir sorunumuz yok. Gerekirse `darklua` (MIT) ile 5.1 sözdizimine çevrilebilirler.
- **StyLua**: ilk çalıştırma bütün dosyaları değiştirir; Codex'le ortak çalışırken çakışma çıkarır.
- **ByteNet**: ağ yükü ölçülüp darboğaz çıkmadan pahalı (bütün RemoteEvent'ler değişir).
- **ZonePlus**: bakımı durmuş; istasyon algılama zaten çalışıyor.
- **TopbarPlus**: lisansı oyun açıklamasında atıf istiyor; Alaz onaylarsa alınabilir.
- **DataStore2**: izinli lisans değil. **TestEZ, Knit, Roact, Red**: arşivlenmiş.
- **Simülatör/tycoon şablonları, VFX, gündüz-gece, ışık paketleri**: güvenilir repo çıkmadı. Sonuçlar ya lisanssızdı ya da spam/exploit repolarıydı.

## Testlerin bulduğu, karar bekleyen sorun
- **"Neon Işıklar" (`fx_neon`) ve "Duman" (`fx_smoke`) efektleri hiçbir yoldan elde edilemiyor.**
  - İkisi "kutudan çıkar" (`Crate = true`) işaretli ve nadirlikleri Yaygın Olmayan (uncommon).
  - Efekt kutusu bilinçli olarak "en az Nadir" veriyor (`EffectCrateOdds.uncommon = 0`).
  - Bu efektler Gold mağazasında da yok. Sonuç olarak Kozmetik panelinde sonsuza kadar kilitli kalıyorlar.
  - Seçenekler (Alaz'ın kararı):
    - (a) İkisinin nadirliğini Nadir yapmak.
    - (b) Efekt kutusuna küçük bir uncommon olasılığı vermek.
    - (c) Gold ile satmak.
  - Test bu yüzden kasıtlı olarak kırmızı bırakıldı (`Config_Test > every crate cosmetic can actually drop`).
