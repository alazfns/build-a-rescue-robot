# Yağız'ın Codex'i için görevler (12 Aralık 2026)

Başlamadan: `git pull --rebase origin master`. Sıra: Y5 → Y6 → Y7. **Birini bitirip commit'lemeden ötekine geçme.**
Her görev için aşağıdaki promptu olduğu gibi Codex'e yapıştır. Model: en güçlüsü (GPT-6.2 Sol), seviye Yüksek.
Bitince: `git add` + commit (mesaj başı `[yagiz]`) + `git pull --rebase origin master` + `git push`.

> Not: Alaz'ın Codex'i şu an harita görsellerini (oyuncak tuğla tarzı, görev T1) değiştiriyor. **`WorldService.lua`, `BaseService.lua` görünümü ve `src/client/*` dosyalarına dokunma**, çakışır. Görsel işler (Y1-Y4) T1 bitince tuğla tarzına göre verilecek.

---

## Y5: Kayıttaki aşırı büyük sayılara üst sınır
```
Calisma klasoru bu repo (Roblox/Luau oyunu). Once AGENTS.md, GOREVLER.md ve INCELEME-A1-codex.md (2 numarali bulgu) dosyalarini oku.
Gorev Y5: src/server/Services/DataService.lua'daki reconcile fonksiyonu kayittan gelen sayilari safeNumber ile aliyor ama ust sinir koymuyor. Bozuk ya da eski bir kayitta Power=10^300, Rebirths=1000000 gibi degerler ekonomiyi kalici bozar.
Yap: her ekonomi alani icin makul ust sinir koy (Cash, Power, Rebirths, TotalRescued, Xp, TotalPlaytime, Base.Bank, Bots adetleri, Playtime.Seconds). Sinirlari DataService.lua'nin basinda tek bir tabloda topla (ornegin Cash ve Power icin 1e15, Rebirths icin 1000, adetler icin 1e6). Mevcut normal kayitlarin davranisi DEGISMEMELI.
Kurallar: Lua 5.1 uyumu (+=, continue, tip aciklamasi yok). Baska dosyaya dokunma. 'python tools/build_rbxlx.py' calistir. GUNLUK.md'nin en ustune kisa [yagiz] girdisi yaz. Son mesajda degisikligi ve sinir degerlerini Turkce ozetle.
```

## Y6: Tezgâh ağ trafiğini azalt
```
Calisma klasoru bu repo. Once AGENTS.md ve INCELEME-A1-codex.md (5 numarali bulgu) dosyalarini oku.
Gorev Y6: src/server/Services/ProgressService.lua'da tezgahta duran her oyuncuya her saniye Bench RemoteEvent'i gidiyor (OnBench). Ayrica 15 saniyede bir butun oyunculara tam state gonderiliyor.
Yap: (1) Bench olayini yalniz tezgah degisince, tezgahtan inince ve en fazla 3 saniyede bir gonder; istemci HUD'u zaten 3 sn olay gelmezse kapaniyor, bu sureyi bozma (gerekirse 2.5 sn'de bir gonder). (2) 15 saniyelik toplu state gonderimini yalniz oynama suresi odulu yeni alinabilir hale gelen oyunculara gonder (Config.PlaytimeRewards esiklerini gecenler).
Kurallar: Lua 5.1 uyumu. src/client/* dosyalarina dokunma. Davranis (guc kazanimi, odul) degismemeli. 'python tools/build_rbxlx.py' calistir. GUNLUK.md'ye [yagiz] girdisi. Son mesajda ne degistigini ve trafik farkini Turkce ozetle.
```

## Y7: Ekonomi denge raporu (kod yok)
```
Calisma klasoru bu repo. Once README.md (v2.0 tablosu) ve src/shared/Config.lua'daki "v2.0 MAJOR UPDATE" bolumunu oku.
Gorev Y7: KOD DEGISTIRME. Oyunun ekonomisini Python ile simule eden kucuk bir betik yaz (tools/denge_sim.py) ve bir rapor cikar (DENGE-RAPORU.md).
Senaryo: yeni bir oyuncu gunde 1 saat oynuyor; zamanini gorev (Rubble Run / Flood Zone seviyeleri, Config.MissionSpec), guc tezgahi ve us geliri arasinda makul bolustururuyor; robot nadirlikleri Config.Rarities ihtimalleriyle cikiyor.
Raporla: ilk rebirth kacinci dakikada, 5 ve 10 rebirth kacinci gunde; hangi tank ne zaman alinabiliyor; us gelirinin gorev gelirine orani zamanla nasil degisiyor; Secret robot (gelir x150) ve 2 saatlik cevrim disi kazanc ekonomiyi bozuyor mu; oyuncunun "takildigi" bir duvar var mi.
Sonunda en fazla 5 somut oneri yaz (hangi Config degeri, simdiki -> onerilen, neden). Oneriler yalniz rapor; Config'i DEGISTIRME, karar Alaz'da.
GUNLUK.md'ye [yagiz] girdisi. Son mesajda raporun ozetini Turkce yaz.
```
