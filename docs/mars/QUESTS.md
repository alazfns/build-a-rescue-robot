# Görevler • oyuncu dünyadayken ilerler

**13 Aralık 2026 · [Oyun](GAME_DESIGN.md) · [Bütçe](ECONOMY.md)**

Görevi kabul etmek gerekmez. Takip yıldızı HUD'da bir kartı sabitler. Oyun ekranında örneğin **“İlk vardiya · 3/5 · Doğrulanmış 2 kurtarma daha · 100 Gold ve 15 XP”** gösterilir. Kart genişlediğinde nelerin sayıldığı, tekrar süresi, ek ödül, dünya, ödenmiş durumu ve saat dilimi görünür. İlerleme sahada, üste ve farklı dünyalarda aynı kaynaktan gelir.

| Kimlik ve sıklık | Hedef ve bitiş şartı | Sayaç | Gold | XP | Ek ödül |
|---|---|---|---:|---:|---|
| T1 ilk | İlk SOS'u kurtar | 0/1 | 0 | 0 | İlk kitap sayfası |
| T2 ilk | Kendi üssünde bir robot yerleştir | 0/1 | 0 | 0 | İşaretçi bayrağı |
| T3 ilk | İlk sürüş ayarını al | 0/1 | 0 | 0 | Ayar etiketi |
| D1 günlük | Bugün 5 kurtarma | 0/5 | 100 | 15 | Günlük damga |
| D2 günlük | Bugün toplam 15 kurtarma | 0/15 | 180 | 25 | Vardiya şeridi |
| D3 günlük | İki farklı hücrede kurtar | 0/2 | 0 | 0 | Kartpostal motifi |
| H1 haftalık | Aynı hafta 100 kurtarma | 0/100 | 600 | 100 | Hafta rozeti |
| H2 haftalık | 3 Rare veya üstü ya da 25 kurtarma | 0/3 veya 0/25 | 0 | 0 | Sinyal çıkartması |
| H3 haftalık | 5 farklı tür sergile, eşzamanlı olması gerekmez | 0/5 | 0 | 0 | Kaide etiketi |
| A1 başarı | 10 fiziksel kurtarma | 0/10 | 0 | 0 | İlk Hat unvanı |
| A2 başarı | Kurtarmadan toplam 50.000 brüt Gold | 0/50.000 | 0 | 0 | Sayman panosu |
| A3 başarı | İlk R'yi tamamla | 0/1 | 0 | 0 | Bakır Halkalar |
| A4 başarı | Üç farklı sürüş dalını geliştir | 0/3 | 0 | 0 | Atölyeci amblemi |
| P1 her dünya | İlk işareti bul | 0/1 | 0 | 0 | Harita damgası |
| P2 her dünya | Üç yerel işareti bul | 0/3 | 0 | 0 | [Yerel gövde](PLANETS.md) |
| P3 her dünya | O dünyanın açık dünya hedefini bitir | 0/1 | 0 | 0 | [Hatıra](PLANETS.md) |
| K1 her dünya | Farklı tür kaydı oranı | %25/50/75/100 | 0 | 0 | Sayfa köşesi, fon, kapak, mühür |
| S1 sezon | Dört hafta içinde 3 ayrı tematik rotayı bitir | 0/3 | 0 | 0 | Mevsim posteri |
| S2 sezon | Aynı sezon 20 kurtarma | 0/20 | 0 | 0 | Mevsim zili |

Ödül sütunları kurtarmanın kendi 10 XP ve Gold tutarına **ek** değerlerdir. Eşikler dahil, D1 ve D2 ortak sayaç kullanır. D2 dahil günlük toplam 280 ve 40. Yedi tam gün ve H1 toplamı 2.560 Gold, 380 XP. K1 eşiği yukarı yuvarlanır. Mars'ta 6/11/16/21 kayıt. Eski alınan Index seviyeleri tekrar ödenmez. Mevcut fx_neon, ilk iki ayrı bölge keşfinde, fx_smoke ise onuncu fiziksel kurtarmada ek ücretsiz hak olarak açılır. Tekrarlanan motifler tarihli defter damgası verir. Görev şekli bir harita giriş anahtarı oluşturamaz.

## Kalıcı seviye, eğitim ve tekrar

Seviye XP'si profil genelindedir. R, bulunduğu gezegendeki etap ve para taahhüdüdür. Eğitim dalı ise araç kullanımını değiştirir. Birini artırmak diğerinin sayacını doğrudan artırmaz. [Seviye denklemi](ECONOMY.md) ile L2 profil rengi, L3 bir rota sabitleme kısayolu, L5 bir sergi düzenini kaydetme, L10 ve L20 birer dekoratif Ustalık kaidesi, L25 müze başlığı, sonra her 10 seviyede çerçeve derecesi. Temel yerleştirme ve görev takibi L1'de açık.

Girişte alınan günlük ödül kalıcı çıkartmadır. 7 farklı UTC gününde girişte mevcut Gün Doğumu görünümü, zaten sahipse tarihli anı kartı gelir. Kaçırılan günde hiçbir adım silinmez. Eski süre ekranı emekli olur. Gün sınırı 00.00 UTC, hafta pazartesi 00.00 UTC. Türkiye'de 03.00. Yerel geri sayım bilgi amaçlı. Ödül başarı anında kayda eklenir. Çevrimdışı oyuncuya kaçırma bildirimi gönderilmez.

## Topluluk ve sayaç bütünlüğü

Her 8 dakikada dört dakikalık Röle Onarımı teklif edilir. Başlarken o dünya için son iki dakikada en az bir kurtarma yapan N oyuncuyu say. Hedef `max(3, 3×N)`. Doğal kurtarmalar birer katkı, katılım için tek katkı yeterli. Tek kişi bitirebilir. Sonradan katılanların katkısı sayılır, hedef artmaz. Başarıda üs hologramı ve o sunucunun röle ışığı açılır. Başarısızlık kişisel ilerlemeyi silmez. Sezon ödülü kaçıran için sonraki arşiv rotası açıktır.

Ödeme kimliği oyuncu, dönem, hedef ve eşik bileşimidir. Ödül bir kez, sayaçla aynı profil işleminde kaydedilir. Aynı olay tekrar gelirse ödeme ve rozet tekrarlanmaz. Yeniden bağlanmada geçmişi hesaplamadan önce dönem kontrolü yapılır. Gün sınırını aşan işlemde sunucunun kabul zamanı kullanılır. Saat geri giderse eski dönem açılmaz. Yalnız oyuncunun kendi eylemi sayılır. [Kabul testleri](TESTING.md) yeniden giriş, yarım kalan ödeme, H2'nin iki kolu ve sınır zamanını kapsar.
