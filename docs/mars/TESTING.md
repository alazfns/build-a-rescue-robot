# Test planı • kanıt olmadan tamamlandı işareti yok

**13 Aralık 2026 · [Görevler](PLAN.md) · [Mimari](TECHNICAL_ARCHITECTURE.md)**

Bu tasarım turunda kaynak taraması, pazar verisi toplama ve [ekonomi hesapları](ECONOMY.md) yapıldı. Mars kodu yazılmadı. Aşağıdaki oyun ve cihaz testleri **bekliyor**. 12 Aralık günlüğündeki Y5 için dokuz alanda 36 kontrol ve Y6 için 30 saniyede 30 → 15 Bench olayı v2 kanıtıdır. Bu gözlem ağ baytlarını, mobil akıcılığı veya yeni akışın sonuçlarını göstermez. Statik garajda T3'ün 300 karelik son örneği yaklaşık 60 FPS. Mars için başlangıç karşılaştırması olarak yeni ölçüm gerekir.

## Çalışma ortamı

Tek Roblox Studio penceresi kullan. Birim testleri ve Play bu pencerede sırayla. Çok oyunculu Studio modu ek pencere açacaksa aynı Studio'yu açık bırakıp izole test deneyimine katılan gerçek cihaz ve yetkili test hesaplarıyla ayrı istemciler kullan. Erişilemeyen eşzamanlı test bekler. Tek oyunculu simülasyon çoklu istemci sonucu sayılamaz. Canlı kayıt ve gerçek para kullanılmaz. Hataları ayrı örnek profillerde canlandır. Her kayda sürüm, cihaz, grafik modu, tarih, medya veya sayaç dosyası, beklenen ve görülen sonuç ekle.

## İşlevsel doğrulama

| Test | Hazırlık ve eylem | Geçiş koşulu |
|---|---|---|
| T01 Taban | Temiz adayda derle. UnitTest ve TR/EN doğrulamasını çalıştır. fx_neon ve fx_smoke yollarını kontrol et | Bilinen kırmızı ayrı raporlanır. Aday yayında tüm testler yeşil, yeni kırmızı hata yok |
| T02 Kaynak | Rojo ve üretici çıktısında aynı servisleri, Workspace ayarlarını ve test yerini karşılaştır | Tek sunucu başlatıcısı, doğru model ağaçları. Testler oyuncuya kopyalanmaz |
| T03 AFK | Her istasyon ve tezgahta 65 dk sahte saati ilerlet. Bir gerçek oturumda eşik çevresini incele | Sıfır pasif XP, R puanı, açılım, süre hediyesi ve yinelenen Bench olayı. Tek hak en fazla 12 Gold. Giriş ödülü ayrı |
| T04 İlk oyun | Taze profille ekrana dokunmadan başla, iki yoldan birini seç | Tank kontrolü açık. Görev kabulü, arena ve satış yok. İlk sinyal erişilebilir |
| T05 Gizlilik | Yedi sınıfı test seçiminde ayrı ayrı üret. Onay öncesi istemci verisini, modeli ve sesi karşılaştır | Sınıfa özgü ön bilgi yok. Onayda doğru kart, ses, ödeme ve tek kayıt. Düşük modda da metin var |
| T06 Yoğunluk | 1, 2 ve 8 kişiyle 20 dk aynı koridoru ve farklı koridorları kullan | Birinin kurtarması diğerinin hakkını tüketmez. Ulaşılamayan soket yok. Kişi başına hız sapması ≤%10 |
| T07 Yarış | Aynı test isteğini eşzamanlı ilet. Bağlantıyı rezervasyonda ve işlemden sonra ayrı kes | En fazla bir ücret ve bir kopya. Kilitli enkaz 3 sn içinde çözülür veya bir kez tüketilir. Yeni girişte çift ödeme yok |
| T08 Sınır | Test içinde geçersiz tür, mesafe, görüş, yanlış sahip, eski sıra ve geçersiz para isteğini canlandır | Kalıcı değişim yok. Yalnız yetkili sunucu sonucu kabul edilir. Diğer oyuncu etkilenmez |
| T09 Kitap | Sınıf içinde art arda üç Mars kaydı, dördüncü kopya, 499/500/501 adımı | İlk üç farklı. Bir arşiv kaydı, fazladan fiziksel kopya veya para yok. Tam sayfa kararlı |
| T10 Olasılık | Sabit tohum kümesinde 1.000.000 bağımsız sınıf seç. Her olasılık sınırının iki yanını sınayarak kontrol et | Toplam 1. Her sınıf için mutlak sapma ≤5√(np(1−p)). Secret beklenen 2.000. Başarısızlığı yeni tohum seçerek gizleme |
| T11 Üs | Tek kopyayı iki yuvaya, ziyaretçiden değişimi ve dolu yuvada takası dene | Yerleştirilmiş ≤ sahip olunan. Başarısızlıkta her iki yuva aynı. Ziyaret sahibi kapatınca güvenli dönüş |
| T12 Üretim | Bir Secret ve 40 sn, sonra aynı aralıkta 400 sn bekle, çık gir ve tekrar tahsil et | Önce 8, aralıkta en fazla 12. İlk tahsil sonrası en çok 4 ek. Çevrimdışı 0 ve yeni hak yok |
| T13 R | Mars'ta 39/40, 1.439/1.440, işaret eksik/tam ve çift onay. R2 ve R3'te tekrarla | Üç şartın hepsi gerekir. Yalnız puan ile bedel gider. R1 sonrası Common 63. Haklar, Gold kalanı ve XP korunur |
| T14 Geçiş | R3 ve 2.530 ile Ay kapalı/açık, bağlantı kaybı ve dönüş | Kapalıda 0 kesinti. İlk açılış bir kez 2.530, ikinci seyahat ücretsiz. Eski dünyada yeni R puanı yok |
| T15 Görev | 5/15 günlük, 100 haftalık, iki H2 koşulu, pazar 23.59 UTC → pazartesi 00.00 ve yeniden giriş | D1+D2 280 Gold ve 40 XP. H1 600 ve 100. Tek tahsil. Giriş damgası silinmez |
| T16 XP | Toplam 79, 80, 439, 440, 1.440 ve R onayı | Seviye sırasıyla 1, 2, 4, 5, 10. R'den sonra aynı |
| T17 Para | 59.990 Gold ile R0 Common, boş kasa. 80.000 miras profiliyle de dene | İlk örnekte 10 Gold ve 50 restorasyon. Mirasın 80.000'i durur, yeni 60 restorasyon |
| T18 Satış | ID 0, eksik fiyat, iptal, sahibi olunan paket, farklı bölge ve erişilemeyen kayıt | Uygunsuz istem 0. Yerel ekran ve platform bedeli uyumlu. Sahip olunan ürün tekrar satılmaz |
| T19 Makbuz | Simüle bir DP'yi iki sunucuda yinele. İlk yazmayı başarısız kıl. 51 başka işlemden sonra ilk makbuzu tekrar ver | Kalıcı kayıttan önce onay yok. Sonunda tek hak. Hata halinde yeniden denenebilir. Eski kimlik unutulmaz |
| T20 Kilit | Aynı sentetik hesabı iki yazarla aç. Kilit yenilenirken gecikme ve yabancı sahip dönüşümü üret | Tek sahip. İptal edilmiş yazma başarı sayılmaz. Eski yazar yeni veriyi ezemez |
| T21 Göç | v4, v5 boş/zengin/hasarlı, R100, 16 yuva, eski ödeme ve beklenmeyen gelecek sürümü iki kez yükle | İkinci dönüşüm ilkine eşit. Eski hak kaybı ve iki kez ödeme 0. İleri sürüme yazılmaz. Y5 sonlu sayı sınırları sürer |
| T22 Geri alma | Köprüye dön, yeni yöntemle alınan bir robota ve kalıcı hakka yeniden eriş | İki kayıt korunur. V5 yazıcısı yeni şemayı ezemez. Sağlıksız sürümde satış durur |
| T23 Etkinlik | 1, 2 ve 8 etkin oyuncu, gecikmeli katılım ve yarım olay | Hedef 3/6/24. Tek katkı yeterli. Kişisel kazanım başarısızlıkta korunur |
| T24 Görünüm | Tüm katalog satırlarını hak, kaynak, düşük kalite ve R sonrasında kontrol et | 78 tanım, 51 ücretsiz, 27 paket içi. Kayıp görünüm, oynanış avantajı ve ulaşılamayan açık ürün yok |

## Arayüz, cihaz ve performans

| Test | Kurulum | Kabul |
|---|---|---|
| T25 Düzen | 360×800, 390×844, 844×390, 1.024×768, 1.366×768 ve 1.920×1.080. TR/EN, döndürme, büyük yazı, dokunma ve kumanda | 14 yüzeyde kritik taşma ve örtüşme 0. Etkin hedef ≥48×48. Geri tek adım. Oyun kolu odağı saklı |
| T26 Erişim | Ses, renk, sarsıntı ve hareket yardımını ayrı ayrı değiştir | Her sınıf metinden ayırt edilir. Yalnız renge veya sese bağlı eylem yok. Alım kısayol tuşuyla tetiklenmez |
| T27 Akıcılık | Düşük telefon, orta telefon, tablet ve PC'de aynı 90 sn rotayı 3 kez, 15 dk ısınmış cihazda tekrar. 8 arsa dolu ve olay açık | Orta sınıf ve üzeri hedef 60 FPS, p95 ≤22 ms. Düşük mod hedef ≥30 FPS ve p95 ≤40 ms. Ölçümde ilk yüklenmeyi ayrı tut |
| T28 Bellek | 20 kez bölge geç, 50 kez kitap aç kapat, sonra 5 dk bekle | Isınmış kararlı tabana göre istemci belleği artışı ≤%10. Açık önizleme ≤1. Terk edilmiş bağlantı veya sürekli büyüme yok |
| T29 Ağ | Aynı rota ve boşta 5 dk boyunca State/Bench/delta adetleri ve istemci başına veri hızını ölç | Boşta tekrarlanan tam State ve Bench 0. Oyun için özel olayların ortalama yükü ≤5 KB/sn/oyuncu hedefi. Fizik ve streaming ayrı raporlanır |
| T30 Kayıt yükü | Sekiz oyuncu, 2 kurtarma/dk/kişi, 30 dk ve kısa kesinti. Kapanışta bekleyenleri izle | Başarılı onayın kaybı 0. Kuyruk sınırsız büyümez. Sağlıklı ağda kurtarma onayından keşif kartına p95 ≤0,75 sn. Bütçe ve p99 ayrıca kaydedilir |
| T31 Analitik | 20 test profilinde yeniden giriş, yarım akış ve çift olay | Her geçerli ilk adım tek kez. Kapalı mağaza denemesinde ödeme yok. Sentetik kullanıcılar ticari veriden ayrı |

Bütçeler tasarım hedefleridir. Cihaz modeli, işletim sistemi, grafik seviyesi, sıcaklık durumu, gerçek kare süresi dağılımı ve sunucu oyuncu sayısı olmadan sonuç genellenmez.

## Pilot kararları

1. **P0 geçidi.** Yeni kırmızı hata, hak kaybı, iki ödeme, veri kaybı veya ücretsiz erişim engeli varsa yayın durur. Kayıt geri dönüşü denenmeden kademeli dağıtım yapılmaz.
2. **İlk oturum.** En az 20 gözlemde hareket, ilk SOS, ilk onay, ilk yerleştirme, gönüllü ikinci rota. Pilot hedefi ilk kurtarmada p90 ≤75 sn ve ilk 5 dakikada ≥%70 yerleştirme. Bunlar küçük örneklemde kullanılabilirlik sinyalidir. Düşükse önce görüş hattı, dokunma ve metni düzelt.
3. **Ekonomi.** Yeni ücretsiz profilde ilk R medyanı hedef 20–40 etkin dakika. Üs/aktif oranı toplu ≤%20. Başlangıçta doğrulanmış kaynak ve harcama toplamlarını günlük uzlaştır. Tavanı görenlerin payını, tavan sonrası ayrılmayı ve müze kullanımını izle. Mars bitişi 220 kurtarmada yığılırsa Ay önceliklidir.
4. **Geri dönüş.** D1, D7 ve D30 için başlangıç gününde ilk kez gelen ve ölçüm günü olgunlaşmış benzersiz kullanıcıları paydaya al. İlgili günde tekrar oynayanları say. Trafik kaynağı, sürüm, cihaz ve ülke politikalarına uygun grupları ayır. Az sayıda kişiye ait kırılımları yayımlama. Erken ayrılmaları gizleme.
5. **Deney.** Önce üretim hakkı ile sınırlı çevrimdışı kol, ayrı dönemde tavan ve müze anlatımı. Sonra tek fiyat veya tek sunum değişkeni. Hesap bazında kalıcı atama ve aynı mağaza koşulu. Örneğin D1 %20'den %25'e çıkışı iki yönlü %5 hata ve %80 güçle değerlendirmek için normal yaklaşım yaklaşık 1.093 hesap/kol gerektirir. Bu değerler örnek varsayımdır. Pilot tabanı geldikten sonra yeniden hesapla. Yeterli gözlem yoksa farkı kesin sonuç olarak sunma.

Ölçüm tanımları için [Roblox Analytics](https://create.roblox.com/docs/production/analytics/get-started) ve [geri dönüş ölçümleri](https://create.roblox.com/docs/production/analytics/retention) 13 Aralık 2026 tarihinde kontrol edildi.
