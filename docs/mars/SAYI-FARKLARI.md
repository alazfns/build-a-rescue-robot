# M2 · v2.0 ile Mars hesaplarının karşılaştırması

13 Aralık 2026. Kaynaklar [v2.0](../../src/shared/Config.lua), [Mars modeli](ECONOMY.md), [kitap](ROBOTS.md) ve [gezegen fiyatları](PLANETS.md). ReleaseFlags.GetMarsCatalogs yalnız MarsOpenWorld etkinse yeni modülleri yükler. Dört anahtar kapalı. Uygulamadaki v2.0 servisleri kendi Config değerlerini kullanmaya devam eder.

| Kalem | Şimdiki | Mars |
|---|---|---|
| Başlangıç | 350 Gold | 350 Gold |
| Ana ödeme | Teslimde görev tutarı × çarpanlar | Kurtarmada sınıf tutarı × (100 + 5 × R) / 100, aşağı yuvarlanır |
| İlk üç Rebirth | 500, 1.100, 2.420 güç | 40/70/110 yeni kurtarma, 1/2/3 işaret, sınav ve 1.440/2.646/4.356 Gold |
| R kazancı | Tezgâh gücü 1 + 0,5R | Kurtarma Gold'u 1 + 0,05R, en fazla 2,5 |
| XP | L eşiği 40 × (L−1)² | 10 × (L−1)² + 70 × (L−1), kurtarma başına 10 XP |
| Üs | 4 başlangıç, en fazla 16 yuva | 4 başlangıç, 8 üretim, toplam 16. Kurtarma başına 12 Gold üretim hakkı |
| Ek yuvalar | 2.500/7.500/20.000/60.000 Gold | R1/3/6/9 ve 700/1.200/2.200/3.500 Gold |
| Çevrimdışı | 2 saat, %25 | Kapalı |
| Fazla Gold | Kayıt güvenlik sınırı 10¹⁵ | 60.000 üstü yeni gelir restorasyona, eski bakiye korunur |
| Eğitim | İstasyonda süre ve parça etkisi | Altı dalda 200/600/1.500 Gold, toplam +%2/4/6 |
| Günlük ve haftalık | Oynama süresi ödülleri, yedi günlük giriş | 5/15 kurtarma için 100/180 Gold ve 15/25 XP, haftalık 100 için 600 Gold ve 100 XP |
| Dünya | İki görev arenası | 10 dünya için 30 hesaplanmış aşama, 3.550 kurtarma. İlk uçuş 2.530, son dünyada uçuş bedeli yok |

| Sınıf | Olasılık % eski → yeni | Gold/sn eski → yeni | Mars Gold R0 | Kitap |
|---|---|---|---:|---:|
| Common | 50 → 50 | 0,5 → 0,02 | 60 | 1 |
| Uncommon | 25 → 26 | 1 → 0,03 | 72 | 2 |
| Rare | 15 → 14 | 2 → 0,05 | 90 | 4 |
| Epic | 7 → 6,8 | 4 → 0,08 | 120 | 8 |
| Legendary | 2,5 → 2,4 | 10 → 0,12 | 180 | 16 |
| Mythic | 0,45 → 0,6 | 25 → 0,16 | 270 | 32 |
| Secret | 0,05 → 0,2 | 37,5 → 0,20 | 420 | 64 |

21 kimlik korunur. Sınıfta eksik tür öncelikli. Her 500 yerel kurtarmada en yüksek eksik sınıftan bir çizim önerilir. Gelir hızı kodda Gold'un yüzde biriyle tutulur.

| Araç | Eski fiyat / R | Mars fiyat / R |
|---|---|---|
| Starter | 0 / 0 | 0 / 0 |
| Scout | 2.500 / 0 | 900 / 0 ve 14 kurtarma |
| Heavy | 7.500 / 0 | 1.800 / 1 |
| Rescue | 20.000 / 1 | 2.400 / 2 |
| Military | 60.000 / 2 | 3.600 / 3 |
| Cyber | 150.000 / 3 | 5.000 / 6 |
| Plasma | 400.000 / 5 | 7.500 / 9 |
| Titan | 1.000.000 / 7 | 10.000 / 12 |
| Omega | 2.500.000 / 10 | 14.000 / 15 |
| Legendary | Robux ürünü kapalı | Eski hak veya R18 görünümü |

Studio birim testinde 10 sabit tohumda toplam 1.000.000 seçimden 2.027 Secret geldi. Yedi sınıf da beş standart sapma sınırında. T09, T10, T13, T16, T17 sayısal kontrolleri geçer. Gerçek sahada R işlemi, çizim kaydı ve sergi bağlantısı sonraki servis aşamalarındadır.
