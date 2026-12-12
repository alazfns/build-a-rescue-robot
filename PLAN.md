# PLAN: Build a Rescue Robot!

Son güncelleme: 12 Aralık 2026 akşamı. Sürüm **2.0.0**, GitHub'da (`alazfns/build-a-rescue-robot`). Yağız yazma yetkisiyle katıldı.
Yeni oturum için devir notu: **`DEVIR.md`**. Önce onu oku.

## v2.0 (12 Aralık): Major Update yapıldı
- Codex v1.2'yi bitirdi (nadir kurtarma, ortak kurtarma, 7 günlük seri, ölçüm, dekor). Claude bunu repoya aldı.
- Ardından Alaz'ın PDF'indeki 13 bölüm uygulandı: Rebirth ve güç tezgâhları, 10 tank, skin ve efekt, VIP/MVP, 3D global panolar, 7 nadirlik ve 21 robot, robot üssü (tycoon), Robot Index, oynama süresi ve haftalık ödüller, kamera yönlü sürüş, veri v5. Ayrıntı `README.md` tablosunda.
- Sıradaki iş: 2 oyunculu test, telefon görünümü, küçük kusurlar ve denge. Liste `DEVIR.md`'de.
- Aşağıdaki v1.2 bölümü tarihçe; maddeleri yapıldı (v2.0'da 7 kademeye genişledi).

## Nerede duruyorduk (v1.1, tarihçe)
- **Oyun sistemleri tamam:**
  - Döngü: kurtar, teslim et, para kazan, parça al, eğitim istasyonunda (AFK) güçlen, yeni görev seviyesi aç.
  - Robotun 6 parametresi var. Görevlerde ✓/✗ ile gösterilen gereksinimler var.
  - Seviye ödülleri, yıldızlar, günlük görev ve sandık, dron pet'ler, Robux altyapısı (ID'ler boş).
  - İlk 10 dakika sistemleri: Çaylak zinciri, ısınma, seri, acil çağrı, süre hediyeleri.
- **Eksik olanlar:**
  1. Görünüş: harita düz bloklardan oluşuyor.
  2. Sosyallik: oyuncular birbirini etkilemiyor.
  3. Paylaşılacak an: "bak ne çıktı" dedirtecek bir şey yok.
  4. Tanıtım.
- **Değerlendirme (Claude, 12 Aralık):** Bu haliyle tanıtımsız yayınlanırsa büyük ihtimalle günde 50 oyuncunun altında kalır. Tutan oyunlarda (Grow a Garden, Steal a Brainrot, Dress to Impress) üç ortak nokta var:
  - İlk saniyede tıklatan bir küçük resim.
  - Paylaşılan bir an.
  - Oyuncular arası bir etkileşim.

  Aşağıdaki plan bu üç açığı kapatmak için.

## Kim ne yapar
| Alan | Kim | Dosyalar |
|---|---|---|
| Sistemler, ekonomi, sunucu, arayüz mantığı | Claude | `src/server/**`, `src/shared/Config.lua`, `src/client/*` mantığı |
| Çevre, harita süsü, ışık, efekt, renk | Codex / ChatGPT | `DecorService.lua` (yeni), `WorldService` görsel kısımları, istemcideki `TH` renkleri |
| Görsel karar, küçük resim, ikon, Robux ürünleri, yayın | Alaz | Creator Dashboard |

Kurallar ve dokunulmayacak yerler `AGENTS.md`'de. Herkes işini `GUNLUK.md`'ye yazar.

---

## v1.2: Paylaşılan an + sosyal (Claude)
### 1. Nadir kurtarma
- Her SOS robotunun küçük bir ihtimalle nadir çıkması:
  - **Altın** (%3): para ×5.
  - **Efsane** (%0,5): para ×20, ayrıca koleksiyona özel bir boya.
- Nadir robot uzaktan belli olur: parlak renk, ışık sütunu, farklı SOS sesi.
- Kurtarılınca **sunucudaki herkese duyurulur**: "Alaz EFSANE robot kurtardı!" bannerı ve ses.
- Koleksiyonda "Nadir kurtarmalar" sayacı tutulur.
- Bu ödül bedava oyunun içinde; Robux ile satılmaz, şans kutusu değil.
- **Ayar yeri:** `Config.Rarity`.
- **Bitti tanımı:** RRDebug ile nadir robot zorla çıkarılır; 2 oyunculu Studio testinde duyuru iki oyuncuda da görülür.

### 2. Sunucu çapında büyük kurtarma (sosyal)
- Her ~8 dakikada bir sunucu olayı: "Dev Kurtarma: sunucu birlikte 30 robot kurtarsın".
- Katkı yapan herkese ödül verilir; katkıya göre küçük bir pay da eklenir. Hedef aşılırsa herkese 10 dakika ×1,5 eğitim.
- Üstte ortak bir ilerleme çubuğu durur. Bu olay mevcut kişisel acil çağrıyla birleştirilmeyecek, ayrı çalışacak.
- **Bitti tanımı:** 2 oyunculu testte çubuk iki oyuncunun katkısıyla dolar ve ödül iki oyuncuya da gelir.

### 3. Yarın kancası
- Günlük giriş serisi: 1. gün $200 … 7. gün özel dron skin'i.
- Çaylak zinciri bitince bu seri hedef kartında gösterilir.

### 4. Ölçüm
- `AnalyticsService` ile ilk oturum hunisi: zincirin her adımı, 2/5/10. dakika, ilk satın alma.
- Yayından sonra Creator Dashboard'da hangi adımda oyuncu kaybettiğimiz görülür. Sayıların ayarı buna göre yapılır.

## Codex: görsel (ChatGPT)
Öncelik sırası ilk izlenime göre:
1. **Garaj (spawn yeri, ilk kare):**
   - Atölye havası: ışıklı tabelalar, alet duvarı, robot parçaları, sıcak ışık.
   - Oyuncu ilk 3 saniyede "robot yapıyorum" hissini almalı.
2. **Eğitim alanı:**
   - 6 istasyonun her birine kendi kimliğini veren dekor ve renk: koşu bandı, slalom, vinç kafesi, şarj, rampa, pres.
   - İstasyonların yeri değişmeyecek (`AGENTS.md`).
3. **Görev arenaları:**
   - Rubble Run: yıkılmış şehir.
   - Flood Zone: su baskını.
   - Diğerleri: kendi temaları.
   - Oyun geometrisine (`solid`, bölgeler, eğimler) dokunulmaz, yalnız üstüne süs eklenir.
4. **Gökyüzü, ışık ve atmosfer:** Günün saati, sis, bloom. Telefonda 60 fps korunacak.
5. **Nadir robot görselleri:** Altın ve efsane için renk ve efekt önerisi. Claude kodda bir kanca bırakacak, adı `GUNLUK.md`'ye yazılacak.

## Alaz
- [ ] Görsel yönü seç: çizgi film mi, parlak oyuncak mı, gerçekçi mi. Codex'e bu yönle başlat.
- [ ] Küçük resim ve ikon: 512×512 ikon, 1920×1080 küçük resim. Robot ve kurtarılan minik robot aynı karede, büyük yazı.
- [ ] Robux ürünlerini Creator Dashboard'da aç, ID'leri `Config.GamePasses` ve `Config.Products` alanlarına yaz.
- [ ] Yayın: önce arkadaşlarla kapalı deneme, sonra herkese açık. Küçük bir reklam bütçesi kararı.

## Para (gerçekçi beklenti)
- ChatGPT'nin taban önerisi:
  - 200 günlük oyuncu, %0,5 alıcı oranı, 49 Robux ile hesaplanınca günde yaklaşık 34 Robux, ayda yaklaşık 4 dolar eder.
  - DevEx alt sınırı 30.000 Robux. Bu hızla ilk çekime yaklaşık 2,5 yıl var.
- Creator Rewards ödemesi oyuncunun oyunda geçirdiği süreye göre yapılıyor; Roblox oran yayımlamıyor. Hesapta sıfır sayılıyor.
- Proje keyif işi. Para hesabı yayından sonra gerçek Analytics sayılarıyla yeniden yapılacak.
- Türkiye'den DevEx ve vergi konusu: `C:\0-Brain\ALAZ\🧠 500-Knowledge\Roblox-Para-Turkiye-Arastirma-2026-10-13.md`.
