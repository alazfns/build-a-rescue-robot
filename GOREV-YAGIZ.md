# Yağız'ın Codex'i için görevler

Güncelleme: 13 Aralık 2026. Önce `DEVIR.md`'yi oku.
Başlamadan: `git pull --rebase origin master`. **Birini bitirip commit'lemeden ötekine geçme.**
Her görev için aşağıdaki promptu olduğu gibi Codex'e yapıştır. Model: en güçlüsü (GPT-6.2 Sol), seviye Yüksek.
Bitince sırayla:
1. `git add`
2. Commit; mesajın başı `[yagiz]`.
3. `git pull --rebase origin master`
4. `git push`

## 14 Aralık: yeni görevler (sıra N1 → N2 → N3)

Bu arada Alaz'ın Codex'i K1–K3'ü yaptı: Power Bench kaldırıldı, hız bölgeleri, kişisel araç ve katlı üs. Ayrıntısı `DEVIR.md` başında. Codex limitin dolduysa önce **N1**'i yap; yapay zekâ gerektirmiyor.

**14 Aralık kontrolü · [yagiz]** · [Test ve sınırlar](TEST.md)
- [x] N1 PC ve emülatör raporu. Basış süresi yardımcı kodla tutuldu. Fiziksel cihaz ve tam 3/3 tur açık.
- [x] N2 karşılıklı ziyaret ve iki ekranda yerel etiketler.
- [ ] N2 mesajların karşı hesaba da ulaştığını doğrula.
- [x] N3-1 rampa görüşü düzeltildi, saydamlığın geri döndüğü doğrulandı.

### N1: Elle ve telefonda deneme (yapay zekâ gerekmez)
Derle (`python tools/build_rbxlx.py`), Studio'da aç, önce PC'de sonra telefonda dene. Telefon için Studio Device Emulator ya da yayınlanmamış test sürümü kullanılabilir. Her madde için iyi / kötü ve bir cümle yaz:
1. Garajda ve üslerde hız artıyor, zıplama kapalı mı? Bölgeden çıkınca normal hız ve zıplama geri geliyor mu?
2. Garajda görev al, kendi üssüne yürü, aracına bin, Mars rotasını **elle sür**, robotu kurtar, teslim et, üsse dön. Rota geçişleri şimdiye kadar yalnız test betiğiyle denendi.
3. Kat 2'yi ve Kat 3'ü aç (RRDebug `"cash", 50000`). Zıplamadan rampayla üst katlara çık, robot yerleştir. Telefonda rampa rahat mı, kamera katların arasında sıkışıyor mu?
4. Katlı üsle birlikte FPS (Studio `Shift+F5`). 8 üs aynı anda dolu olunca ne kadar?
5. His: Kat 2 = 10.000 ve Kat 3 = 30.000 Gold makul mü? x2 güç takviyesinin x2 Gold'a dönüşmesi mantıklı mı?

Sonuçları `TEST.md`'nin en üstüne ve `GUNLUK.md`'ye `[yagiz]` olarak yaz. Ekran görüntüleri `gorseller/test-N1-*.png`. Kod değiştirme.

### N2: Sohbet etiketleri ve üs ziyareti (Codex)
```
Calisma klasoru bu repo. 'git pull --rebase origin master'. TEST.md'deki M3 bulgularini (madde 2 ve 4) oku.
Gorev N2 (yalniz bu, sonra DUR):
1) Sohbet [VIP]/[MVP] etiketleri cikmiyor: Progress.client.lua etiketleri TextChatService.OnIncomingMessage ile ekliyor ama yer LegacyChatService kullaniyor. TextChatService.ChatVersion'i TextChatService yapacak sekilde derlemeyi (tools/build_rbxlx.py ve/veya default.project.json) duzelt; etiketler genel kanalda (RBXGeneral) cikmali. Eski sohbet koduna bagli baska yer varsa guncelle.
2) Us ziyareti Studio'da reddediliyor: Main.server.lua VisitBase en az 1 kimlik bekliyor, Studio test oyunculari negatif. Studio'da negatif kimliklere de izin ver (RunService:IsStudio), canlida kural ayni kalsin. Ziyaretcinin baskasinin yuvasina, katina ve aracina dokunamadigini dogrula.
Dogrulama: build, luacheck, Studio Test > Clients: 2: iki ekranda etiketli sohbet mesaji, karsilikli us ziyareti. UnitTest. gorseller/test-N2-*.png. Studio kopyasini KAYDETME, bitince tum Studio pencerelerini kapat. GUNLUK [yagiz] N2 (denendi / denenmedi). Commit atabilirsin: mesaj basi [yagiz], once pull --rebase, sonra push.
```

### N3: N1'de çıkan hatalar
N1'de "kötü" çıkan her madde için ayrı bir düzeltme işi aç. Codex'e verirken K1–K3'ün kurallarını bozmamasını söyle: hız bölgeleri, kişisel araç, `Config.BaseFloors` ve kayıt göçü. Kat fiyatı ya da ekonomi değişecekse önce Alaz'a sor.

---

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

## Görsel paket · 14 Aralık 2026
- [~] Y2 ve Y3 güncel haritaya uygulanmıyor. Güç tezgâhı sırası ve eğitim sahası önceki sürümlerde kaldırıldı.
- [x] Y4 pano çevresi tamamlandı. Beş panonun mevcut yüzeyleri, konumları ve çarpışmaları korundu.
- [ ] Fiziksel telefonda 60 FPS hedefini ölç. [Test kaydı](TEST.md)
