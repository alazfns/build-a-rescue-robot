# Yeni fikirler, v2 (14 Aralık 2026)

İlk liste (robot birleştirme, saatlik olay, beğeni panosu...) Alaz'a göre "Roblox'a uzak" çıktı ve çöpe gitti. Bu liste Roblox'ta gerçekten tutan dille yazıldı:
- Nadir çıkış anı.
- Mutasyon.
- Çalma ve koruma.
- Takas.
- Kodlar.
- Admin etkinliği.

Karar Alaz'ın; seçilenler Codex/Yağız görevine çevrilir. Robux karşılığı şans kutusu yine yok.

## Ana 5

### R1 · Mutasyonlu robotlar
Kurtarılan her robot küçük bir ihtimalle mutasyonlu çıkar:

| Mutasyon | Şans | Gelir |
|---|---|---|
| Altın | %5 | ×2 |
| Elmas | %1 | ×5 |
| Gökkuşağı | %0,2 | ×10 |
| Lav | %0,05 | ×25 |

- Model parlar, adın yanında etiket görünür.
- Nadir çıkışta bütün sunucuya duyuru gider: "Player1 GÖKKUŞAĞI Titan kurtardı!"
- Index'te mutasyonlar ayrı sayılır; koleksiyon 4 katına çıkar.
- **İş:** Az-orta. Robot verisine `Mutation` alanı, gelir çarpanı, parıltı efekti.

### R2 · Robot kaçırma ve üs kilidi
- Başkasının üssüne girip yerleştirilmiş bir robotu kapıp kendi üssüne koşarsın.
- Robotu taşırken yavaşlarsın. Robotun sahibi seni yakalarsa robot geri döner.
- Her üssün girişinde **KİLİT** düğmesi var: 60 saniye üsse kimse giremez, sonra bekleme süresi başlar.
- Eşyalar:
  - İtici tokmak: kaçıranı düşürür.
  - Hız bobini: kaçarken hızlandırır.
- **Adalet kuralları:**
  - Oyunda olmayan oyuncunun üssü korunur.
  - Kat 1'deki ilk 3 robot çalınamaz.
  - Yeni oyuncu ilk 10 dakika korumalı.
- **İş:** Büyük; 2 oyunculu testi şart. Hız bölgesi ve zıplama kuralıyla birlikte düşünülmeli.

### R3 · Takas meydanı
- Uzay limanında takas alanı kurulur. İki oyuncu yan yana gelince takas penceresi açılır.
- Pencerede robotlar ve mutasyonlar konur, iki taraf da "Onayla" der, 3 saniyelik geri sayım biter, takas olur.
- Sunucu yetkili çalışır: aynı robot iki kez verilemez, kayıt güvenli olur. G1 fiş mantığına benzer bir işlem kaydı tutulur.
- Mutasyonlarla birlikte "Elmas Atlas'ı kaç Altın'a verirsin" ekonomisi oluşur.
- **İş:** Orta-büyük; kayıt güvenliği kritik.

### R4 · Admin etkinliği (haftada 1, sabit saat)
- Örneğin cumartesi 20:00: gökten robot yağmuru, 10 dakika ×10 mutasyon şansı, herkese hediye.
- Haritada geri sayım tabelası, etkinlikte tema müziği ve gökyüzü değişimi.
- Etkinliği Alaz ya da Yağız oyun içinden bir komutla başlatabilir. Komut yalnız onların kimliğiyle çalışır.
- **İş:** Az-orta.

### R5 · Kodlar
- Menüde **KODLAR** kutusu. Örnek kodlar:
  - "MARS1000": 1.000 Gold.
  - "MUTASYON": 15 dakika ×2 mutasyon şansı.
- Kodlar Config'te tanımlanır, son tarihli ve oyuncu başı bir kez kullanılır.
- TikTok, YouTube ve Discord paylaşımlarına bağlanır; büyümenin en ucuz yolu.
- **İş:** Az.

## Ek fikirler

- **Konveyör SOS hattı:** Garajda bant üstünde sürekli robotlar geçer. Gold ile anında satın alırsın; nadir olanı kapmak için yarış olur. Mars görevine gitmeden de koleksiyon büyür.
- **Şanslı sandık (Gold ile):** Haritaya rastgele düşer, ilk dokunan açar. İçinden robot, mutasyon ya da eşya çıkar. Robux değil, oyun parası.
- **Game Pass'ler:**
  - 2× mutasyon şansı.
  - +1 taşıma kapasitesi.
  - Hızlı araç.
  - VIP sohbet etiketi (N2 düzeltilince).
  
  Hepsi sabit fayda; kutu yok.
- **Grup ödülü:** Roblox grubuna katılan oyuncu her gün bir kez +%10 Gold alır.
- **Robot dansı ve emote:** Üssünde robotların sırayla dans eder. Ziyaretçiye gösteriş, kısa video malzemesi.

## Önerilen sıra

R5 (kodlar, 1 gün) → R1 (mutasyon) → R4 (etkinlik) → R3 (takas) → R2 (kaçırma, en büyük iş).

Mutasyon olmadan takas ve kaçırma anlamsız kalır; bu yüzden R1 önce gelmeli.

## Araştırma notu (14 Aralık, yarıda durdurulan derin araştırmadan; doğrulama aşamasına gelmedi)

- **Steal a Brainrot'un yapısı:**
  - 8 kişilik sunucu, tek katlı üs, 8 karakter yuvası.
  - 60 saniyelik kilit paneli.
  - Sopayla sersemletip çalma.
  - Rebirth yeni kat açıyor.
  
  Bizim oyun (8 oyuncu, 8 yuvalı kat, katlar) zaten buna çok yakın. **R2 kaçırma eklenirse oyun bu oyunun kopyasına döner;** R2 ya farklılaştırılmalı ya da atlanmalı.
- **Grow a Garden mutasyonları:**
  - Altın %1 şans, ×20; Gökkuşağı %0,1 şans, ×50.
  - En yüksek çarpanlar hava ve admin etkinliklerinden geliyor (×100–125). Bu, oyuncuyu etkinlik saatinde oyunda tutuyor.
  - Mutasyonlar birleşip daha yüksek çarpan verebiliyor.
- **Çok düşük oran tepki çekiyor:** %0,08 şanslı Kitsune'ye topluluk tepki gösterdi, geliştirici özür diledi. R1'deki Lav %0,05 fazla düşük; en nadir mutasyon %0,1'in altına inmemeli.
- **Takas:**
  - Resmi sistem gelmeden dolandırıcılık yaygındı.
  - Çözüm: iki tarafın aynı anda gördüğü ve onayladığı ekran.
  - Bilinen açık: onaydan hemen önce eşya değiştirme. Değişiklik yapılınca onay sıfırlanmalı ve kısa bir bekleme konmalı. Mantık sunucuda olmalı.
- **Ücretli rastgele ürün kuralı:**
  - Robux ile, ya da Robux'la alınan para ile alınan her rastgele ödülde bütün oranlar yüzde olarak gösterilmeli, toplamı tam %100 olmalı.
  - Şans artırıcının etkisi sayıyla anlatılmalı.
  - `PolicyService:GetPolicyInfoForPlayerAsync` kullanılmalı; `ArePaidRandomItemsRestricted` ise o oyuncuya bu ürün kapatılmalı.
  - Bizim kural (Robux karşılığı kutu yok) bunu zaten aşıyor.
- **Tutunma ölçütleri (1M+ aylık oyunculu oyunlar, 2023–2025):**

  | | 1. gün | 7. gün | 30. gün |
  |---|---|---|---|
  | Ortanca | %10,8 | %1,8 | %0,5 |
  | En iyi %5 | %24,8 | %6,4 | %1,9 |

  Oturum uzadıkça hem tutunma hem gelir artıyor.
- **Roblox'un önerileri:**
  - Oyuncu ilk 5 dakikada eğlenceye ulaşmalı.
  - Her 2–4 haftada küçük, her 2–3 ayda büyük güncelleme.
  - Takas, parti ve skor tablosu gibi sosyal özellikler 30. gün tutunmasını artırır.
- **Patlama sonrası düşüş:** Grow a Garden 21 milyon eşzamanlı oyuncuya ulaştı, sonra yarısını bile zor buldu. Patlamalar kalıcı değil; düzenli güncelleme şart.
