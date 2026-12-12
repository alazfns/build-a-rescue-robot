# Ekonomi • model, deney ve karar

**13 Aralık 2026 · Tasarım önerisi · [Plan](PLAN.md) · [Robotlar](ROBOTS.md) · [Gezegenler](PLANETS.md)**

Mars'ta bir saatlik ücretsiz örnek 90 robot kurtarıyor, medyan 15 tür görüyor ve R1'e ulaşıyor. İlk Rebirth için aktif katılım zorunlu. Oyuncu çok şanslı olsa da 40. kurtarmadan önce geçemiyor. Sorun ilk saatten sonra başlıyor. 220 kurtarmada Mars'ın zorunlu içeriği bitiyor. Bu yüzden tek dünyalı sürüm kapalı pilot olmalı.

## Mevcut taban

[1528a37 kaynak ağacı](https://github.com/alazfns/build-a-rescue-robot/tree/1528a37ba4c49db9f6a14673dd0927e68bc3153b) ve [değişiklik günlüğü](https://github.com/alazfns/build-a-rescue-robot/blob/1528a37ba4c49db9f6a14673dd0927e68bc3153b/GUNLUK.md) esas alındı. DENGE-RAPORU eski varsayımları içeriyor. Son deneyde 50 tohum, gelişen görev seviyesi ile 7. gün birikimli üs/görev oranı 2,8 ve 120. gün 4,6. Bunlar simülasyon. Eski görev temposu Mars'la birebir kıyaslanamaz.

Config'te başlangıç 350. Secret için 75 katsayı × 0,5 taban = **37,5 Gold/sn**. İki saat × %25 × 37,5 = **67.500** çevrimdışı brüt Gold, boş banka varsayımıyla. README'deki %50 ve eski tablolardaki doğrudan 75/sn hesapta kullanılmadı. R bedeli tabanı 500 güç, büyüme 2,2. Güç hızı tezgâh, tank ve R ile katlanıyor. Görev kazancında ayrıca Power, teklifler ve süre etkileri var. Yeni açık dünyada tek bir çarpan kaynağı kullanılacak.

## Yeni para akışı

- Başlangıç 350 Gold, dört üretim yuvası ve Starter. Ödül tabanları sırasıyla 60, 72, 90, 120, 180, 270, 420. [Dağılımla](ROBOTS.md) ortalama 76,26. Her kayıtlı kurtarmaya 10 XP ve geçerli dünyada bir kalibrasyon puanı. Toplam ve kalan sayı arayüzde ayrı.
- R, bu yeni hattaki tamamlanmış Rebirth sayısı. `M = (100 + 5 × min(R,30)) / 100`. Aktif ödeme `floor(taban × M)`. Kuruş hatasını önlemek için tamsayı çarp sonra böl. R0'da 76,26 ortalama, R30'da 190,65. Para için premium, etkinlik veya eski güç katsayıları eklenmez.
- Son kurtarma tek seferlik **12 Gold** üretim hakkı açar. Sonrakinde kalan hak yenilenir, üst üste toplanmaz. Saniyelik yerleşik toplam oran A ise iki onay arasında `floor(min(12, A × çevrimiçi saniye))`. Yuvalar değişirken önce eski hızla ara hesabı kapat, kesri aynı aralıkta sakla. Elle tahsil veya sonraki kurtarmada otomatik aktarım aynı bakiyeyi düşürür. Çıkışta kazanılan kesri ve kalan hakkı sakla. Kapalı geçen süre 0. İlk kurtarmadan önce üretim 0. Kayıt yenilemek yeni hak vermez.
- Bir yaygın robot 40 saniyede 0,8, dört tanesi 3,2 brüt. Bir Secret 8, sekiz Secret bile en fazla 12. Asgari 60 aktif ödülle uzun dönemde üs / aktif ≤ %20 ve üs / ikisi toplamı ≤ %16,67. Başlangıç kasası ve eski banka bu metriğin dışında. Kayda bağlı kayıp olmaması için 12 birimlik hakkı ilk sahaya çıkışta açıkla. Üretim bittiğinde “Sıradaki kurtarma üretimi yeniler” yaz.
- Çevrimdışı ödeme başlangıçta **kapalı**. D7 zayıf, üs kurulumu sağlıklıysa deney kolunda kalan 12 hakkı üzerinden `min(kalan, A × min(uzak_saniye, 900) × 0,1)`. Tek sunucu saati ve tek tahsil, ilk çevrimiçi üretimden düş. Yeni kurtarma olmadan zaman ilerlemesi başka kredi açamaz.
- Günlük eşikler 5 / 15 kurtarmaya 100 / 180 Gold ve 15 / 25 XP. Haftalık 100'e 600 Gold ve 100 XP. 15 günlük kurtarmada ek ödül ana beklenen paranın %24,5'i, 90'da %4,1'i. Sadece etkin gün sayacı kullanılır. Diğer görevler [tahsil tablosunda](QUESTS.md) parasız. Seviye L→L+1 için `80 + 20 × (L−1)` XP. Toplam eşik `10 × (L−1)² + 70 × (L−1)`. Örnek L2 80, L5 440, L10 1.440, L25 7.440. Seviye kalıcı.

## Maliyet ve seçim sırası

Dünya numarası D1…D10, w = D−1. Aynı dünyada ardışık üç R'nin yeni kurtarma gereksinimi `40+5w, 70+10w, 110+15w`. R ücreti `floor(36 × gereken × M_önce)`. 36, taban 60'ın %60'ı. Böylece en kötü seri bile ekipmana ve fırlatmaya pay bırakır. Üçüncü R sonrası diğer dünya mevcutsa tek seferlik `floor(10 × (220+30w) × M_sonra)`. Fırlatma açıldıktan sonra seyahat ücretsiz. Son dünyada fatura yok. Mars'ta 1.440 + 2.646 + 4.356 + 2.530 = 10.972. Salt yaygınlarla 40×60 + 70×63 + 110×66 = 14.070. Büyük isteğe bağlı alımlar çıkışı geciktirebilir. UI kalan farkı önceden gösterir.

| Araç | Alt sınır | Gold | Kullanım ve karşılığı |
|---|---|---:|---|
| Starter | Başlangıç | 0 | Tüm zorunlu yolları tamamlar |
| Scout | 14 toplam | 900 | Dar dönüş, daha az süspansiyon |
| Heavy | R1 | 1.800 | Gevşek zeminde tutuş, geniş dönüş |
| Rescue | R2 | 2.400 | Vinç hizalama yardımcısı, daha büyük gövde |
| Military / Saha | R3 | 3.600 | Yan rüzgârda denge, ağır kalkış |
| Cyber | R6 | 5.000 | Buz frenlemesi, uzun dönüş |
| Plasma | R9 | 7.500 | Isı görselleştirme, standart sürüş |
| Titan | R12 | 10.000 | Çamur tutuşu, iri kasa |
| Omega | R15 | 14.000 | İki sürüş profili, aynı hız sınırı |
| Legendary | Geçmiş hak veya R18 rozet | 0 | Eşdeğer gövde görünümü, ücretli üstünlük yok |

Altı stat dalında üçer geliştirme kademesi vardır. Her yükseltme tüm araçlar için kalıcıdır. Her açık stat için 4 toplam kurtarmada 200, R1'de 600, R3'te 1.500 Gold. Altı dal toplam 13.800. İlk 200 Gold, 350 başlangıcın içinde ve oyuncu tercihini görünür kılar. Kademeler +%2, +%4, +%6 toplam yerel yardım verir. Hız ve etkileşim kazancı tek başına veya birleşik %6'da kesilir. Dallar [antrenman ekranında](GAME_DESIGN.md) tanımlı. Üretim yuvaları 5/6/7/8 için R1/3/6/9 ve 700/1.200/2.200/3.500 Gold. Diğer sekiz yuva sergi amaçlı. Ücretli paketler üretim sayısını değiştirmez.

## Hesap yöntemi ve tekrarlanabilirlik

Gerçek oyuncu telemetrisi yok. Her profil için 0…99 tohumlu 100 bağımsız yol, 30 gün, her gün tek kesintisiz oturum. Pazartesi başlat. Python 3.12 Random(seed), her kurtarmada bir uniform sayı, kümülatif olasılığın üzerindeki ilk sınıf. Aynı sınıfın yeni modeli öncelikli olduğu için kimlik seçimine ilave sayı çekilmedi. Her dünyada 500'lük arşiv kuralı uygulanır. Ücretli ve ücretsiz eşleştirmede aynı sayılar. Dakika hedefi için aşağı yuvarlanmış tempo × süre kadar olay, gün sonunda kesir atılır. İlk olay 1/tempo dakika sonra. Aralık 60/tempo saniye. Önceki gün kazanılmış son üretim hakkı gece işlemez, yeni oturumun ilk aralığına taşınır.

| Profil | dk/gün | Kurtarma/dk | Günlük adet | Yorum |
|---|---:|---:|---:|---|
| F2P-15 | 15 | 0,9 | 13 | Kısa ücretsiz keşif |
| G30 | 30 | 1,2 | 36 | Günlük rahat tur |
| G60 | 60 | 1,5 | 90 | Referans ücretsiz |
| G120 | 120 | 1,8 | 216 | Kısa yolları öğrenmiş |
| Yogun | 240 | 2 | 480 | Yük sınaması |
| VIP60 | 60 | 1,5 | 90 | 299 Robux kozmetik VIP varsayımı |

Her olayda önce önceki aralığın üretimini kapat, kurtarmayı ve hak edilmiş görev ödüllerini ekle. Düzenlenmiş senaryoda aşağıdaki taşmayı uygula. Sonra sıradaki uygun tek alım için ilk 200'lük geliştirme → Scout → Heavy → Rescue → Saha → Cyber → Plasma → Titan → Omega sırasını izle. Ayrı olarak tek uygun üretim yuvasını, sonra uygunsa R ve uçuşu satın al. En iyi dolu yuvaları otomatik seç. Tüm arazi koşulları ve kalibrasyonlar o sürede bitiyor varsayımı var. Model yalnızca en yeni dünyada kalıyor. Diğer geliştirmeler, kozmetik harcaması, eski hesaplar, kesintiler, dolaşma kayıpları ve başarısız denemeler yok. Hız tanktan yeniden çarpılmadı. Her metrik ayrı alt medyan, P10 ve P90 sıralı gözlemin yukarı yuvarlanan sıra numarası. Medyan sütunları birbirine eklenmeyebilir.

## İlk saat ve 30 gün

Aşağıdaki tablolar on dünyalı önerideki medyanlar. Hücre sırası **kurtarma / R / dünya / seviye / kalan Gold**. 15 ve 30 dakikalık profillerde uzun dakika sütunları yalnız kesintisiz oynarlarsa geçerli. Gün sütunları kendi programında.

| Profil | 5 dk | 15 dk | 30 dk | 60 dk |
|---|---|---|---|---|
| F2P-15 | 4 / 0 / 1 / 1 / 457 | 13 / 0 / 1 / 2 / 1.334 | 27 / 0 / 1 / 4 / 1.840 | 54 / 1 / 1 / 5 / 358 |
| G30 | 6 / 0 / 1 / 1 / 711 | 18 / 0 / 1 / 3 / 1.011 | 36 / 0 / 1 / 4 / 2.622 | 72 / 1 / 1 / 6 / 1.994 |
| G60 | 7 / 0 / 1 / 2 / 789 | 22 / 0 / 1 / 3 / 1.354 | 45 / 1 / 1 / 5 / 1.134 | 90 / 1 / 1 / 7 / 3.603 |
| G120 | 9 / 0 / 1 / 2 / 942 | 27 / 0 / 1 / 4 / 1.747 | 54 / 1 / 1 / 5 / 392 | 108 / 1 / 1 / 9 / 5.823 |
| Yogun | 10 / 0 / 1 / 2 / 1.025 | 30 / 0 / 1 / 4 / 1.967 | 60 / 1 / 1 / 6 / 769 | 120 / 2 / 1 / 9 / 1.876 |
| VIP60 | 7 / 0 / 1 / 2 / 789 | 22 / 0 / 1 / 3 / 1.354 | 45 / 1 / 1 / 5 / 1.134 | 90 / 1 / 1 / 7 / 3.603 |

| Profil | 1. gün | 7. gün | 14. gün | 30. gün |
|---|---|---|---|---|
| F2P-15 | 13 / 0 / 1 / 2 / 1.334 | 91 / 1 / 1 / 8 / 4.196 | 182 / 2 / 1 / 12 / 8.414 | 390 / 5 / 2 / 18 / 14.307 |
| G30 | 36 / 0 / 1 / 4 / 2.622 | 252 / 3 / 2 / 14 / 4.823 | 504 / 6 / 3 / 21 / 12.800 | 1.080 / 12 / 5 / 32 / 28.467 |
| G60 | 90 / 1 / 1 / 7 / 3.603 | 630 / 8 / 3 / 23 / 17.913 | 1.260 / 14 / 5 / 34 / 37.635 | 2.700 / 25 / 9 / 51 / 46.387 |
| G120 | 216 / 2 / 1 / 13 / 11.097 | 1.512 / 16 / 6 / 37 / 36.830 | 3.024 / 26 / 9 / 53 / 60.000 | 6.480 / 30 / 10 / 79 / 60.000 |
| Yogun | 480 / 6 / 3 / 20 / 5.692 | 3.360 / 29 / 10 / 55 / 57.000 | 6.720 / 30 / 10 / 80 / 60.000 | 14.400 / 30 / 10 / 118 / 60.000 |
| VIP60 | 90 / 1 / 1 / 7 / 3.603 | 630 / 8 / 3 / 23 / 17.913 | 1.260 / 14 / 5 / 34 / 37.635 | 2.700 / 25 / 9 / 51 / 46.387 |

G60 için ilk R 26,7 dk, ikinci 73,3 dk, üçüncü 146,7 dk. G30'da sırasıyla 33,3 / 91,7 / 183,3 aktif dakika. Bunlar sayım eşiklerinden doğan sonuçlar. Hız %25 düşerse G60'ın ilk R'si yaklaşık 35,6 dk olur. P10–P90 birinci saat bakiyesi G60 için 3.194–4.052. R zamanındaki düşük varyans, sabit tempo varsayımının sonucu. R tesadüfe bağlanmadı.

## Para taşması ve içerik riski

Sınırsız koşuda yoğun profilde 30. gün bakiye medyanı 2.408.930. Bu, yeni tank bedellerini anlamsızlaştırır. İkinci deneyde **60.000 Gold** üstünde her yeni kazanımın aşan kısmı 1:1 müze restorasyon puanına dönüşüyor. Mevcut bakiyeye el konulmaz. Tavan, 21.609 en yüksek R + 10.810 son uçuş + 14.000 Omega için gereken toplamın üzerinde. Ödülden önce dağılımı göster. Restorasyon 5.000 başına kalıcı duvar plakası kademesi verir, 10 plakada çerçeve rengi seçimi açılır. Sonraki dereceler tek rozette sayılır. Takas, Gold'a geri dönüş ve gelir çarpanı yok. Bu kural denenmeden yayına alınmamalı. Kazanımın boşa gittiği algısını çıkış anketi ve harcama oranıyla karşılaştır.

| 30. gün | Mars pilot R | Pilot bakiye | 10 dünya sınırsız | 10 dünya düzenli | Restorasyon (10 dünya) |
|---|---|---|---|---|---|
| F2P-15 | 3 | 21.511 | 14.307 | 14.307 | 0 |
| G30 | 3 | 60.000 | 28.467 | 28.467 | 0 |
| G60 | 3 | 60.000 | 130.010 | 46.387 | 83.804 |
| G120 | 3 | 60.000 | 802.854 | 60.000 | 742.854 |
| Yogun | 3 | 60.000 | 2.408.930 | 60.000 | 2.348.930 |
| VIP60 | 3 | 60.000 | 130.010 | 46.387 | 83.804 |

G60 on dünyada 30. gün üs/aktif ≈ %9,32. Yüksek tempoda on dünyayı bitirenler bile 30 gün dolmadan çok fazla restorasyon biriktiriyor. Bu deney para stokunu sınırlıyor, içerik tüketim hızını çözmüyor. Rotasyonlu beceri rotaları, eski gezegen kitabına dönüş ve sezon posterleri denenmeli. D7'de Mars pilotu R3'e yığılıyorsa genel yayından önce Ay hazır olmalı. Bir sonraki bölümü ertelemek için yapay zaman engeli koyma.

**Deney dosyaları.** [Sınırsız 4.800 ölçüm](kanit/kosular.csv), [özet ve yüzdelikler](kanit/ozet.csv), [iki içerik kapsamıyla düzenlenmiş 96 satır](kanit/dengeli.csv). CSV içindeki alimAdimi 0–9 sırasıyla henüz alım yok, ilk ayar ve Scout’tan Omega’ya sekiz tank alımıdır. m dakikayı, d günü belirtir. Bakiye denetimi her adımda `350 + aktif + üs + görev − harcama − restorasyon`. Satın alınan kozmetiklerin Gold etkisi sıfır. Satış geliri tahmini için fiyat dışında veri yok. [Mağaza](MONETIZATION.md) gelir duyarlılığını ayırıyor.
