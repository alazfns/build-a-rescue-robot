# Mars öncesi v2.0 tabanı

13 Aralık 2026. Başlangıç `master` ve `origin/master` aynı commit’teydi (`5c90a95`). Çalışma ağacı temizdi. Oyun sürümü `2.0.0`, veri sürümü `5`. Pass ve Developer Product kimliklerinin tümü `0`. Başlangıç Gold’u `350`.

## Son master farkı ve sahiplik

| Konu | Durum ve sorumlu |
|---|---|
| `1528a37..5c90a95` | `a30fe89` T4 üs görselleri, `deed3a1` Mars karar paketi, `c4920c3` Python derlemesinde Voksel aydınlatma, `5c90a95` G1 kayıt ve fiş düzeltmesi. |
| Mars 01–02 | Codex bu iki işi uygular. Claude her işi denetler ve commit’ler. Kök görev paylaşımı sonraki işler için geçerli. |
| T4 / Y1 | `GOREVLER.md` T4’ü açık gösteriyor. `a30fe89` ve günlük, görsel işin master’a girdiğini doğruluyor. `BaseService.buildPlot` Codex-A’nın T4 alanı. Yağız’ın Codex’i için Y1 aynı işi ifade ediyor. Mars 10’dan önce Claude ile aynı dosyadaki çalışma sırası netleştirilir. |
| Sistem ve ekonomi | Claude, kayıt, ekonomi ve sunucu kodunun proje sorumlusu. Config’in denge değerleri mevcut paylaşımda Claude’a ait. |
| Görsel ve arayüz | Kök görev tablosunda Codex-Y çevre ve üs görsellerini, Codex-A istemci, çeviri, pano görünümü ve testleri üstleniyor. |
| Yayın ve canlı işlemler | Alaz yayın, dış varlık ve Robux kimliklerinden sorumlu. DataVersion, canlı şema yazımı ve ürün tanımlama ayrı Alaz onayı gerektirir. |

Kaynaklar [kök AGENTS](../../AGENTS.md), [Görevler](../../GOREVLER.md), [yol haritası](../../PLAN.md), [devir](../../DEVIR.md) ve [ortak günlük](../../GUNLUK.md).

## Bilinen hatalar ve açık doğrulamalar

- `fx_neon` ve `fx_smoke` kutu kaynağına sahip. Kutu alt sınırı nedeniyle ikisi de düşmüyor. `Config_Test` bunu yakalıyor. Ayrıntı [TEST.md](../../TEST.md) ve [GitHub taramasında](../../GITHUB-TARAMA-2026-12-12.md).
- G1 yabancı kilitte iptal edilen yazım için `false` döndürüyor. Kayıtları oyuncu başına sıraya alıyor ve başarısız fişi ödülü uygulamadan erteliyor. 03’te kilit nesli, revision, doğrulama ve zaman payı açık. 04’te kayıt kapalıyken satış davranışı ve 50 fişlik geçmiş sınırı açık. [Teknik mimari](TECHNICAL_ARCHITECTURE.md).
- Telefon, çok oyunculu oturum, gerçek satın alma ve canlı kayıt bu tabanda denenmedi. T4’ün iki görüntüsü ve masaüstü ölçümü [ortak günlükte](../../GUNLUK.md).

## 01 · T01–T02 Studio tabanı

Yerel, yayımlanmamış yer dosyası. Windows masaüstü, Ryzen 5 5600, RTX 2060 SUPER, `Grafik · Otomatik`. Tek Play oturumunda bir oyuncu ve taze, kayıtsız profil. Python ve Rojo kopyaları sırayla açıldı.

| Kontrol | Gözlenen sonuç |
|---|---|
| T01 derleme ve UnitTest | `python tools/build_rbxlx.py` geçti. 34 testin 33’ü geçti. Tek kırmızı, `Config_Test` içindeki bilinen iki efekt düşme testi. `Strings_Test` EN/TR kontrolleri 5/5. |
| T01 v2.0 açılışı ve görev | 350 Gold, 0 XP, `starter` tank. 6 eğitim istasyonu, 6 güç tezgâhı, 8 üs. `RRDebug` üzerinden normal Rubble Run SV1 başlatıcısı ve gerçek kurtarma/teslim işlevleri çalıştırıldı. Arena açıldı, 3 robot teslim edildi, 1 görev tamamlandı, Gold arttı. Sunucu ve istemci çalışma zamanı hatası 0. |
| T01 mağaza | Sunucu kataloğunda 0 ürün ve 0 pass. İstemcide mağaza ve Robux satın alma düğmesi görünmedi. |
| T02 kaynak ağaçları | Python ve Rojo 7.7.1 çıktısında 32 betiğin yolu, sınıfı ve kaynağı eşleşti. Tek sunucu `Script`i `ServerScriptService.Server.Main`. Testler `ServerStorage.UnitTest` altında ve Play istemcisinde görünmüyor. |
| T02 Workspace | Studio Edit’te iki çıktıda da yerçekimi 196,2, Streaming kapalı, min/hedef yarıçapı 64/1024, StreamingIntegrityMode Default ve düşme sınırı −500. `ModelStreamingBehavior` test aracından okunamadı. |
| T02 yer dosyası farkları | Python çıktısı Voksel için `Bloom` ve `ColorGrading` ekliyor. Rojo çıktısı `CameraShaker.LICENSE` StringValue’sunu içeriyor. Bunlar tabanda mevcut. Aydınlatmanın iki derleme yolunda eşitlenmesi 17 kapsamında izlenir. |

Geri dönüş için temiz `5c90a95` kaynaklarından `python tools/build_rbxlx.py` ile yer dosyası yeniden üretilir. Bu karşılaştırma yerel Play ve kaynak çıktılarıyla sınırlıdır.

## 02 · Anahtarlar kapalıyken karşılaştırma

`Main.server.lua` servisleri başlatmadan önce `Config.ReleaseFlags` değerlerini sunucuda `ReleaseFlags` modülüne verir. `MarsOpenWorld`, `MarsV6Writes`, `MarsShop` ve `MarsOfflineExperiment` varsayılan olarak `false`. Mars servisleri kendi plan adımlarında bu anahtarları kullanır.

- T01. Aynı makine ve grafik modunda yeni Python derlemesinin açılış, Rubble Run SV1, Gold ödülü ve mağaza kontrolleri tabanla eşleşti. Sunucu ve istemcide çalışma zamanı hatası 0. UnitTest 33/34, EN/TR 5/5. Tek kırmızı yine iki efektin düşme testi.
- T02. Python ve Rojo’da yeni sunucu modülüyle birlikte 33 betik eşleşti. Testler ve `ReleaseFlags` modülü Play istemcisinde görünmedi. Yer dosyası farkları tabandakiyle aynı.
- Bağımsızlık. Studio sunucusunda modül kopyasıyla dört varsayılan ve dört tekli açma senaryosu geçti. Bilinmeyen veya boolean olmayan değerler kapalı kaldı. Girdi tablosunun sonradan değişmesi etkin sunucu ayarını değiştirmedi.
- Geri dönüş. İlgili Config değeri `false` olarak derlenip sunucu yeniden başlatılır. Canlı kayıt, ürün ve çok oyunculu doğrulama gerçekleştirilmedi.
