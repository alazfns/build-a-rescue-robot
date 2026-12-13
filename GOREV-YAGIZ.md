# Yağız'ın Codex'i için görevler

Güncelleme: 13 Aralık 2026. Önce `DEVIR.md`'yi oku.
Başlamadan: `git pull --rebase origin master`. **Birini bitirip commit'lemeden ötekine geçme.**
Her görev için aşağıdaki promptu olduğu gibi Codex'e yapıştır. Model: en güçlüsü (GPT-6.2 Sol), seviye Yüksek.
Bitince sırayla:
1. `git add`
2. Commit; mesajın başı `[yagiz]`.
3. `git pull --rebase origin master`
4. `git push`

## Biten
- [x] Y5 kayıt sınırları, Y6 seyrek bildirim, Y7 denge raporu (12 Aralık). Y7 önerileri 13 Aralık'ta uygulandı: Secret 75, çevrim dışı 0,25.
- [x] Mars 01 ve 02 (`d972ca5`).

---

- [x] M1 uygulaması ve Studio birim testleri (8/8). Canlı kontroller GUNLUK.md içinde açık.

## M1: Mars 03–04, kayıt kilidi ve makbuz güvenliğinin kalanı
```
Calisma klasoru bu repo (Roblox/Luau oyunu). Once DEVIR.md, AGENTS.md, docs/mars/PLAN.md (03 ve 04) ve docs/mars/TECHNICAL_ARCHITECTURE.md'yi oku.
Gorev: PLAN.md 03 (Kayit kilidi) ve 04 (Makbuz guvenligi).
Once G1'in (commit 5c90a95) bunlarin ne kadarini karsiladigini cikar: Save artik yabanci kilitte false donuyor, kayitlar p.saving ile siraya aliniyor, fis yalniz kayit yazilinca onaylaniyor. PLAN ve TECHNICAL_ARCHITECTURE'daki bunun disinda kalan sartlari (kilit nesli/revision, dogrulanmis yazma, zaman payi, kayitsizken ticaretin kapali olmasi, T18-T20 ve T30 testleri) yalnizca EKSIK olanlari ekle; G1'i bozma, yeniden yazma.
Sinirlar: DataVersion degismez; kayit semasina yeni ZORUNLU alan ekleme (gerekirse istege bagli alan, eski kayitlar sorunsuz yuklenmeli); Config ekonomi sayilari degismez. Yeni ReceiptService gerekiyorsa ShopService davranisini aynen koruyarak tasi; eski urun eslemesi korunur.
Her degisiklik icin birim testi (src/tests/Cases). 'python tools/build_rbxlx.py' ve 'python tools/luacheck.py <degisen dosyalar>' calistir; Studio'da ServerStorage.UnitTest'i calistir. Studio'da test kopyasini KAYDETME, bitince kapat. GUNLUK.md'nin en ustune [yagiz] girdisi (denendi / denenmedi ayri). Bitince DUR. Son mesajda: G1'in neyi karsiladigi, ne eklendigi, test sonucu (Turkce, kisa).
```

- [x] M2 Mars 05, Studio 7/7. [Farklar](docs/mars/SAYI-FARKLARI.md)

## M2: Mars 05, sayısal sözleşme (M1 commit'lendikten sonra)
```
Calisma klasoru bu repo. Once DEVIR.md, AGENTS.md, docs/mars/PLAN.md (05) ve docs/mars/ECONOMY.md'yi oku.
Gorev: PLAN.md 05. Yeni src/shared/EconomyConfig.lua, RobotCatalog.lua, PlanetCatalog.lua ve src/tests/Cases/Economy_Test.lua.
Kural: ESKI MODDA HICBIR SAYI DEGISMEZ. Yeni kataloglar Mars anahtarlari (ReleaseFlags) acilinca kullanilacak; anahtarlar kapaliyken oyun bugunku Config degerleriyle calisir. 21 mevcut robot anahtari ve 7 nadirlik aynen korunur. ECONOMY.md ile bugunku Config arasindaki farklari docs/mars/SAYI-FARKLARI.md'ye tablo olarak yaz (simdiki -> Mars).
'python tools/build_rbxlx.py', luacheck, UnitTest. GUNLUK.md'ye [yagiz] girdisi. Bitince DUR. Son mesajda: eklenen dosyalar, fark tablosunun ozeti, test sonucu.
```

- [x] M3 iki oyunculu testler çalıştırıldı ve [raporlandı](TEST.md). Üs ziyareti ve sohbet etiketleri başarısız. Duyuru kısmen doğrulandı.

## M3: 2 oyunculu test (Mars'tan bağımsız, istediğin zaman)
```
Calisma klasoru bu repo. Once DEVIR.md'yi oku (bolum 5 ve 6).
Gorev: Roblox Studio'da Test > Clients: 2 ile iki oyunculu test. Kontrol et: (1) bir oyuncu "rare legendary" robot kurtarinca (RRDebug "rare","legendary" + "finish") iki ekranda da duyuru cikiyor mu; (2) Robot Ussu panelinden 'US ZIYARET ET' ile oteki oyuncunun ussune gidiliyor mu, robotlarina dokunulamiyor mu; (3) ortak kurtarma (RRDebug "community") iki oyuncunun katkisiyla doluyor ve odul ikisine de geliyor mu; (4) sohbet [VIP]/[MVP] etiketi (RRDebug "pass","mvp" bir oyuncuya). Her biri icin ekran goruntusu (gorseller/test-2p-*.png) ve sonuc.
Kod degistirme; hata bulursan yalniz rapor et. Sonuclari TEST.md'nin en ustune ve GUNLUK.md'ye [yagiz] olarak yaz. Studio kopyasini kaydetme, bitince kapat.
```

---

## Beklemede: görsel paket (tuğla tarzına göre, istersen M1-M2 arasında)
`GOREVLER.md` → Y2 (güç tezgâhları süsü), Y3 (eğitim istasyonlarının kimliği), Y4 (pano çevresi). Kural:
- Konumlar, bölgeler ve `solid` parçalar değişmez.
- Yalnız çarpışmasız dekor eklenir.
- Telefonda 60 fps hedefi.
