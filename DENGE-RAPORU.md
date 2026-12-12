# v2.0 ekonomi denemesi

Günde bir saat oynayan ücretsiz oyuncu, bu senaryoda ilk rebirth’i **37. oyun dakikasında**, beşinciyi **ilk gün 46. dakikada**, onuncuyu **üçüncü gün 47. dakikada** yapıyor. 0–49 tohumlarıyla ilk rebirth her seferinde 37, beşinci 45–46, onuncu 156–169 toplam oyun dakikasında geldi.

## Senaryo

`python tools/denge_sim.py` 42 tohumlu 120 günü ve iki karşılaştırmayı üretir. İlk 30 dakika üç dakikada bir başarılı görev, sonraki 25 dakika açık en güçlü tezgâh, son 5 dakika üs yönetimi varsayıldı. Rubble ve Flood dönüşümlü, ilk turdan sonra 750 Gold yüzdürücü alınır. Görevler SV2’de tekrarlanır. MissionSpec'in robot sayısı, seviye ödülü ve bitiş bonusu uygulanır. Tanklar sırayla, şartları sağlandığı ilk tam dakikada alınır. Secret kontrolünde aynı çekilişler kullanılır.

Model, üs gelirini dakika sonunda kullanılabilir sayar ve en iyi robotları otomatik yerleştirir. Başarısız görevler, donanım değiştirme süreleri, günlük hediyeler, geçici çarpanlar, satın alınabilen ek yuvalar ve premium ürünler hariçtir. Bu yüzden zamanlar etkin oynayan bir örnek oyuncuya aittir. Bir dakikadan kısa farklar yorumlanmamalı.

## Tankların satın alınma zamanı

| Tank | Gün | Günün oyun dakikası |
|---|---:|---:|
| Starter | 1 | Başlangıç |
| Scout | 1 | 8 |
| Heavy | 1 | 18 |
| Rescue | 1 | 37 |
| Military | 2 | 1 |
| Cyber | 2 | 46 |
| Plasma | 3 | 55 |
| Titan | 5 | 1 |
| Omega | 8 | 1 |
| Legendary | — | Gold ile alınamıyor, Robux ürünü |

## Üs ile görev arasındaki fark

Aşağıdaki değerler, birikimli üs Gold’unun birikimli görev Gold’una oranıdır.

| Gün | Temel | Çevrimdışı kazanç kapalı | Secret yerine Common |
|---|---:|---:|---:|
| 1 | 3,00 | 3,00 | 3,00 |
| 7 | 14,75 | 8,13 | 14,75 |
| 30 | 33,09 | 16,88 | 26,58 |
| 120 | 56,15 | 28,21 | 27,77 |

Secret tek başına saniyede 75 Gold, iki saat çevrimdışında %50 oranla 270.000 Gold üretir. 150.000 Gold’luk Cyber tanktan daha yüksek bu ödeme, rebirth şartını kaldırmaz. Secret çıkmadığında bile üs baskın. 50 tohumda 120. gün oranının medyanı 33,88; tek bir şanslı koşunun 56,15 değeri tipik sonuç sayılmamalı. Çevrimdışı gelir kapatıldığında Omega sekizinci günden onuncu güne kayıyor. Beşinci tezgâhtan sonra tezgâh kademesi sabitken rebirth maliyeti her turda 2,2 katına çıkıyor. Uzun vadede asıl darboğaz güç, erken dönemdeyse tank ilerlemesini önemli ölçüde üs geliri belirliyor.

## Alaz için iki deney

1. `Config.Rarities.secret.Income` 150 → 75. Tek Secret’ın gecelik ödemesi 135.000 Gold’a iner. Görevdeki nadir kurtarma ödülü korunur.
2. `Config.OfflineRate` 0,5 → 0,25. İki saatlik sınırda çevrimdışı gelir 60 yerine 30 dakikalık aktif üs gelirine eşitlenir. İki değişikliği ayrı deneyerek tank alım zamanlarını karşılaştır.
