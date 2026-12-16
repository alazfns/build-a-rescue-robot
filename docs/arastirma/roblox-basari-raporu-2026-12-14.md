# Roblox başarı araştırması raporu

Tarih: 14 Aralık 2026. Hazırlayan: Claude (otomatik araştırma görevi). Oyun: Build a Rescue Robot.

**Bu rapor nasıl okunmalı**

- Araştırmayı 6 paralel alt ajan yaptı; her biri 25–35 sayfa okudu. Ben üç kritik resmi sayfayı kendim açıp okudum: keşif algoritması soru-cevap sayfası, ücretli rastgele ürün kuralı, Kids ve Select duyurusu. Bunlar metinde **(kendim okudum)** diye işaretli. Geri kalanı ajanların okuduğu sayfalardan geliyor.
- **Oyun rakamlarının çoğu ikincil kaynaktan.** Roblox oyun bazında gelir yayımlamıyor. Eşzamanlı oyuncu rakamları takip sitelerinden (Rolimons, Bloxodes, BloxBunny, RoWatcher) geliyor ve bu siteler birbirleriyle, hatta kendi sayfaları içinde çelişiyor. RoWatcher'ı zayıf kaynak say.
- "Doğrulanamadı" yazan yerde kaynak bulunamadı ya da sayfa açılmadı. Hafızadan bilgi eklenmedi.
- "Eşzamanlı" = aynı anda oyunda olan oyuncu sayısı. "D1/D7/D30" = yeni oyuncunun 1., 7. ve 30. gün geri gelme oranı.
- Önceki nottaki (FIKIRLER.md) iki bilgi düzeltildi: tutunma tablosunun kapsamı (bölüm 5.1) ve Steal a Brainrot'un üs yapısı (bölüm 8.0).

---

## 1. Özet: en önemli 10 bulgu

1. **Yeni bir oyun başta yalnız 16 yaş üstüne görünüyor.** Roblox'un 2026'daki Kids (5–8) ve Select (9–15) hesap düzeninde, bir oyunun bu yaş gruplarının kataloğuna girmesi için 500 "yüksek etkileşimli oyuncu" eşiğini geçmesi gerekiyor. Katalogda kalma eşiği son 60 günde 25. Oyun yayımlamak ve güncellemek için geliştiricinin yüzle yaş tahmininden geçmesi şart. Bizim hedef kitlemiz tam bu yaş grubu; ilk büyüme hedefi "1.000 oyuncu"dan önce "500 yüksek etkileşimli oyuncu" olmalı. (kendim okudum) [DevForum duyurusu, 16 Haziran 2026, son güncelleme 16 Temmuz 2026](https://devforum.roblox.com/t/roblox-kids-and-select-global-launch-upcoming-updates-to-eligibility-ads-manager-and-expedited-review/4685717)
2. **Öneri algoritması toplam oyuncuya değil, oyuncu başına ortalamaya bakıyor.** En önemli dört sinyal: önerilen oyunu açıp oynama oranı, ilk oynayışta hemen çıkma oranı, oyuncu başına oynanan gün, oyuncu başına oynama süresi. Küçük ama bağlı kitlesi olan oyun dezavantajlı değil. Yeni oyun 28 gün beklemiyor; ilk oturum sinyalleri hemen sayılıyor. (kendim okudum) [Discovery FAQ, 11 Aralık 2026](https://create.roblox.com/docs/en-us/discovery-faq.md)
3. **Reklamla gelen oyuncu öneri sinyaline sayılmıyor.** Reklamdan gelen oyuncunun süresi, geri gelişi ve harcaması öneri sıralamasına hiç girmiyor. Reklam yalnızca ölçüm ve ilk kitle için işe yarıyor; büyümeyi organik oyuncuların davranışı taşıyor. (kendim okudum, aynı sayfa)
4. **Roblox "özgün olmayan" oyunun görünürlüğünü açıkça düşürüyor.** Görünürlüğü azaltan nedenler listesinde "özgün olmayan oyunlar", "hediye vaadini öne çıkarmak" ve "yanıltıcı başlık ya da görsel" var. Kopya riski artık yalnız etik değil, doğrudan keşif sorunu. (kendim okudum, aynı sayfa)
5. **Patlamaların neredeyse hepsi sönüyor.** En az 1 milyon eşzamanlı görmüş 28 oyunun 16'sı en güçlü ayına göre en az %90 düşmüş; ortanca düşüş %90,9 (Eylül 2026, Rolimons verisiyle). Grow a Garden 22,3 milyon zirveden (23 Ağustos 2025) on binlere indi. [Max Power Gaming](https://www.maxpowergaming.co/post/the-million-player-curse-why-roblox-s-biggest-hits-struggle-to-last), [Wikipedia](https://en.wikipedia.org/wiki/Grow_a_Garden)
6. **Kalıcı olanların ortak noktası: oyunun dışında da süren değer ve sosyal bağ.** Adopt Me (2017), Blox Fruits (2019), Brookhaven (2020) hâlâ ilk dörtte (Kasım 2026). Üçünde de ya takas ekonomisi ya rol yapma var. Güncelleme temposu ise ortak değil: Adopt Me haftalık, Blox Fruits yedi ayda bir.
7. **Tutunma rakamları sanıldığından çok düşük.** 1 milyon üstü aylık oyunculu 500'den fazla başarılı oyunda ortanca D1 %10,3, D7 %1,6, D30 %0,5; ortanca oturum 9,8 dakika (Ağustos 2025–Temmuz 2026). "D1 %20 iyi, %30 harika" kuralı resmi değil. [GameAnalytics 2026 raporunun özeti](https://gamedevreports.substack.com/p/gameanalytics-key-roblox-and-roblox)
8. **Küçük ekip hâlâ çıkabiliyor ama yol hep aynı: hızlı yap, ölç, tutuyorsa büyüt.** Fisch tek kişi ve 4 ay; 99 Nights in the Forest 5 kişi ve 3 ay; Grow a Garden'ın ilk sürümü tek genç geliştirici ve yaklaşık 3 gün. Üçünde de büyümeyi reklam değil, fragman, etkinlik, YouTuber ve algoritma taşıdı.
9. **Para hırsı oyunu öldürebiliyor, geri adım kurtarabiliyor.** Fisch yayıncıya satıldıktan sonra şans artırıcıları ve pahalı geçişlerle düştü; özgün geliştirici Ağustos 2025'te geri alıp bunları kaldırınca Ekim 2025'te 1 milyon eşzamanlıyı geçti (düşüşün boyutu doğrulanamadı). [Fischipedia](https://fischipedia.org/wiki/Fisch)
10. **Platform 2026'da küçülüyor.** 2026 üçüncü çeyrekte günlük aktif kullanıcı 138 milyon, yıllık %9 düşüş (ilk yıllık düşüş); neden olarak yaş doğrulaması öne çıkıyor. Roblox önerileri "viral ve çok para kazandıran"dan "kaliteli ve geri getiren"e kaydırdığını söylüyor. [GGRecon, 29 Ekim 2026 açıklaması](https://www.ggrecon.com/articles/roblox-daily-players-fall-q3-2026/), [Yahoo Finance](https://finance.yahoo.com/technology/articles/roblox-blames-falling-player-numbers-104902706.html)

---

## 2. Oyun oyun inceleme

### 2.0 Güncel liste (Kasım 2026 ortalama eşzamanlı oyuncu)

Kaynak: [Bloxodes Kasım 2026 raporu](https://bloxodes.com/stats/reports/roblox-november-2026), çapraz kontrol [ROLearn](https://rolearn.dev/trend-reports/roblox-market-report-2026-11/). Aralık için tam sıralama bulunamadı.

| # | Oyun | Ortalama | Not |
|---|---|---|---|
| 1 | Steal an Egg | 792 bin | Temmuz 2026 çıkışlı; zirve yaklaşık 14,3 milyon (19 Eylül 2026) |
| 2 | Brookhaven RP | 351 bin | 2020 |
| 3 | Blox Fruits | 305 bin | 2019 |
| 4 | Adopt Me | 229 bin | 2017 |
| 5 | Throw Food For Animals | 219 bin | 18 Eylül 2026 çıkışlı |
| 6 | Murder Mystery 2 | 204 bin | eski |
| 7 | 99 Nights in the Forest | 160 bin | Haziran 2025 |
| 8 | RIVALS | 145 bin | |
| 9 | Dandy's World | 94 bin | ROLearn'de 9. sırada Anime Crusaders X var |
| 10 | Jujutsu Shenanigans | 84 bin | |

Görev metnindeki örneklerden Grow a Garden 62. sırada, Steal a Brainrot 14. sırada, Dead Rails ve Escape Tsunami for Brainrots ilk 47'de yok. Bloxodes'e göre ilk 100'ün 40'ı Ekim–Kasım 2026'da açılmış oyunlar (arama özetinden, tam doğrulanmadı). **Liste her ay değişiyor; kalıcı olan dördü hep aynı.**

Steal an Egg kaynağı: [Otakukart](https://otakukart.com/robloxs-steal-an-egg-reaches-6-billion-visits-and-14-2-million-peak-concurrent-players/), [StudioKrew](https://studiokrew.com/blog/top-roblox-games-november-2026/).

### 2.1 Grow a Garden

| | |
|---|---|
| Döngü | Tohum al, ek, hasat et, sat, daha değerli tohum al. Bitkiler çevrim dışıyken de büyüyor. |
| İlk 5 dakika | Öğretici gerektirmiyor, rekabet yok; eski oyuncular yenilere meyve hediye ediyor. İlk ödül süresi doğrulanamadı. |
| Tutan mekanik | Stok yenilenmesi için çevrim içi olma zorunluluğu; her cumartesi aynı saatte güncelleme; sınırlı süreli etkinlikler; nadir bitki ve hayvanlar. Mutasyon oranları bu turda doğrulanamadı. |
| Para kazanma | Bekleme süresini Robux ile hızlandırma, avantajlar, başkasının ürününü çalma. Fiyatlar doğrulanamadı. |
| Rakam | Zirve 22,3 milyon eşzamanlı (23 Ağustos 2025). 35,3 milyar ziyaret (Mayıs 2026). 1 milyar ziyarete 33 günde ulaştı. Güncel: Kasım 2026 ortalaması yaklaşık 17 bin, anlık okumalar 17–120 bin arasında dalgalanıyor. |
| Kaynak | [Wikipedia](https://en.wikipedia.org/wiki/Grow_a_Garden), [GameDiscoverCo, 27 Mayıs 2025](https://newsletter.gamediscover.co/p/what-grow-a-gardens-89-million-ccu), [Bloxodes](https://bloxodes.com/stats/reports/roblox-november-2026) |

İlk sürümü 16 yaşında olduğu bildirilen tek bir geliştirici yaklaşık 3 günde yaptı; oyun yaklaşık 1.000 eşzamanlıdayken (Nisan 2025) Splitting Point ortak oldu ve 19 kişilik ekibinin 12'sini bu işe verdi. Yani oyunu büyüten şey fikir kadar, arkasına giren canlı operasyon ekibiydi. Güç noktası sakinlik ve "çevrim dışıyken de ilerliyor" hissiydi. Sahiplik konusunda kaynaklar çelişiyor: Wikipedia "Splitting Point ortak, DoBig azınlık" diyor; Tubefilter/Bloomberg "Mayıs 2025'te DoBig'e satıldı" diyor. Düşüş nedenleri bölüm 4'te.

### 2.2 Steal a Brainrot

| | |
|---|---|
| Döngü | Banttan geçen karakterleri satın al, üssüne koy, gelir üret. Daha nadirini al ya da başkasının üssünden çal. |
| İlk 5 dakika | Doğrulanamadı. |
| Tutan mekanik | Çalma ve koruma (kilit düğmesi, tuzaklar, sopa); çalarken yavaşlama ve sahibine uyarı; rebirth ile çarpan, yeni eşya ve kat; mutasyon ve koleksiyon defteri; "admin abuse" etkinlikleri; belirli aralıklarla garantili nadir karakter. |
| Para kazanma | Eşya ve ekipman oyun parası ya da Robux ile; sunucu yönetici yetkisi satışı. Polygon "en iyi eşyalar yalnız parayla" diye eleştirmiş. Fiyatlar doğrulanamadı. |
| Rakam | Zirve 25,4 milyon (Ekim 2025; başka kaynaklar 25,2 ve 25,8 diyor). Kasım 2026 ortalaması yaklaşık 67 bin, 14. sıra. |
| Kaynak | [Wikipedia](https://en.wikipedia.org/wiki/Steal_a_Brainrot), [PocketGamer.biz](https://www.pocketgamer.biz/robloxs-steal-a-brainrot-becomes-first-game-to-surpass-25m-concurrent-players), [allthings.how](https://allthings.how/steal-a-brainrot-roblox-efficient-stealing-events-and-rebirths), [Beebom](https://beebom.com/steal-a-brainrot-rebirth-guide-levels-and-rewards/) |

Oyunun çekiciliği, başka oyuncunun her an senden bir şey alabilmesi; bu hem video malzemesi hem de oyunda kalma nedeni üretiyor. 23 Ağustos 2025'te Grow a Garden ile yapılan kurgu "admin savaşı" platformu 47,4 milyon eşzamanlı rekoruna taşıdı; iki oyunun sahipleri arasındaki "kavga" pazarlamaydı. Sonrasında film, oyuncak ve başka oyunlarla iş birliği geldi. Yine de oyun zirvesinin %99'undan fazlasını kaybetti ve çalma döngüsü Steal an Egg'e miras kaldı.

### 2.3 Escape Tsunami for Brainrots

| | |
|---|---|
| Döngü | Üsten çık, platformlardaki karakterleri topla, arkadan gelen dalgaya yakalanmadan geri taşı. Yakalanırsan elindekiler gider. Üsteki karakterler gelir üretir; uzaktaki daha nadirdir. |
| İlk 5 dakika | Başta yalnız 1 karakter taşınıyor, harita düz. Öğretici var mı doğrulanamadı. |
| Tutan mekanik | Hız ve taşıma kapasitesi yükseltmeleri (en fazla 7), rebirth, çevrim dışı kazanç, etkinlikler. |
| Para kazanma | VIP 59 Robux, özel dalga çağırma 19 Robux. |
| Rakam | Oyun 15 Aralık 2025'te açıldı. Zirve 4,1 ya da yaklaşık 5 milyon (Şubat 2026, aynı sitenin iki sayfası çelişiyor). Aralık 2026 için güvenilir sayı bulunamadı; Temmuz 2026'da 5,3 bin diyen bir kaynak var. |
| Kaynak | [Designer Daily rehberi](https://www.designer-daily.com/how-to-play-escape-tsunami-for-brainrots-a-beginners-guide-211326), [RoWatcher](https://rowatcher.com/games/9363735110/escape-tsunami-for-brainrots) |

Bu oyun bizim için en öğretici örnek, çünkü döngüsü bizimkine en yakın olanı: dışarı çık, bir şey al, riskle geri getir, üste gelire çevir. Farkı, riskin her saniye görünür olması (arkandan gelen dalga) ve "ne kadar uzağa gidersen o kadar nadir" kuralı. Ocak 2026'da kısa süre platformun en çok oynanan oyunu oldu, sonra hızla söndü.

### 2.4 99 Nights in the Forest

| | |
|---|---|
| Döngü | Ormanda arkadaşlarla gece gece hayatta kal; kamp ateşini koru, kaynak topla. |
| İlk 5 dakika | Doğrulanamadı. |
| Tutan mekanik | Birlikte oynama; haftalık güncelleme; her güncellemeden önce 45 dakikalık "güncelleme partisi" (geliştiriciler oyuncularla oynuyor); sınıflar; mevsimlik etkinlikler; tekrarlanan zindan. |
| Para kazanma | Robux ile elmas; Robux'lu özel sınıflar (350 Robux, arama özetinden). Resmi liste doğrulanamadı. |
| Rakam | Zirve 14,15 milyon (4 Ekim 2025, Rolimons). 31 milyar ziyaret (14 Aralık 2026). Güncel 140–190 bin. Ortalama oturum 15,2 dakika (Rolimons). |
| Kaynak | [DevForum Creator Spotlight, 31 Ekim 2025](https://devforum.roblox.com/t/creator-spotlight-the-story-behind-99-nights-in-the-forest/4036940), [PCGamesN, 12 Eylül 2026](https://www.pcgamesn.com/roblox/99-nights-in-the-forest-interview), [Rolimons](https://www.rolimons.com/game/79546208627805), [BloxBunny](https://bloxbunny.com/games/79546208627805/99-nights-in-the-forest) |

Üç kurucu, bir sanatçı ve bir animatörden oluşan ekip oyunu bir haftalık deneme olarak başlatıp yaklaşık 3 ayda çıkardı. Biçimi Dead Rails'ten aldıklarını kendileri söylüyor: tanıdık bir kalıp, yeni bir tema. Zirveden %99 düşmesine rağmen 18 ay sonra hâlâ ilk 10'da; 2025 patlamaları içinde en iyi tutunan bu. Ortak nokta olarak öne çıkan şey arkadaşla oynanması ve haftalık ritim (bu benim yorumum; kaynak neden belirtmiyor).

### 2.5 Dead Rails

| | |
|---|---|
| Döngü | Arkadaşlarla bir treni koru, yakıt ve parça topla, zombilerden kaç, mümkün olduğunca uzağa git. |
| İlk 5 dakika | Doğrulanamadı. |
| Tutan mekanik | Birlikte oynama, sınıflar (oyun içi parayla açılıyor), "kaç kilometre gittin" hedefi. |
| Para kazanma | Ucuz geçişler: silah 148, depo 79 Robux; diriliş 45 Robux (düşük güvenilir kaynak). |
| Rakam | Zirve çelişkili: Nisan 2025 aylık ortalaması yaklaşık 652 bin; tepe değer için 600 bin ile 1,4 milyon arası rakamlar var. Güncel yaklaşık 20 bin. 6,7 milyar ziyaret. |
| Kaynak | [GameAnalytics blogu](https://gameanalytics.com/blog/dead-rails-and-the-hit-makers-formula), [Max Power Gaming](https://www.maxpowergaming.co/post/the-million-player-curse-why-roblox-s-biggest-hits-struggle-to-last), [BloxBunny](https://bloxbunny.com/games/7018190066/dead-rails), [Bloxodes](https://bloxodes.com/stats/games/dead-rails-7018190066) |

Patlamayı Şubat 2025 sonunda Roblox'un kendi sosyal medya hesapları ve hemen ardından büyük YouTuber'lar başlattı. Oyun hâlâ "Beta" etiketli. Düşüşün kök nedeni için birincil kaynak yok; ikincil bir kaynak geliştiricinin bir süre pasif kaldığını söylüyor (doğrulanamadı). Çıkarılacak ders: iyi bir fikir bir oyunu patlatır, ama devamı gelmezse fikir başka bir oyunda (99 Nights) yaşamaya devam eder.

### 2.6 Fisch

| | |
|---|---|
| Döngü | Balık tut, sat, daha iyi olta al, yeni adaya git. Balık defteri doldur. |
| İlk 5 dakika | Doğrulanamadı. |
| Tutan mekanik | Balık başına yaklaşık 25 mutasyon; hava olayları yakalama oranını değiştiriyor; yalnız etkinlikte çıkan balıklar; koleksiyon defteri; takas; kış etkinliğinde 31 günlük ödül takvimi. |
| Para kazanma | Başta ucuz geçişler (99–499 Robux). Yayıncı döneminde şans artırıcılar ve pahalı tek geçiş (kaynaksız blog iddiası). |
| Rakam | İlk etkinlikten sonra yaklaşık 470 bin (Kasım 2024). 4 Ekim 2025'te 1 milyon üstü. Güncel yaklaşık 129 bin (14 Aralık 2026; kış etkinliği 12 Aralık'ta başladı). 5,3 milyar ziyaret. |
| Kaynak | [DevForum Creator Spotlight, 22 Kasım 2024](https://devforum.roblox.com/t/creator-spotlight-woozynate-makes-a-splash-with-fisch/3269481), [Fischipedia](https://fischipedia.org/wiki/Fisch), [BloxBunny](https://bloxbunny.com/games/16732694052/fisch) |

Tek kişinin 4 ayda yaptığı oyun. Geliştiricinin kendi tavsiyeleri: güçlü bir fragman yap, moderasyonu erken kur, güncelleme sıklığından çok kaliteye bak, etkinlik yalnız süs olmasın. Çıkıştan bir ay sonra yayıncıya (DoBig) geçti, Temmuz 2025'te yayıncı çekildi, Ağustos 2025'te geliştirici geri aldı. İki yıl sonra hâlâ 100 bin üstünde; incelenen 2024–2025 çıkışları içinde en sağlamı.

### 2.7 Blox Fruits

| | |
|---|---|
| Döngü | Seviye atla, yeni denize geç, güç meyvesi bul, boss kes. |
| Tutan mekanik | Çok uzun ilerleme; meyve takası (seviye 700 şartı, yalnız belirli yerlerde); seyrek ama dev güncellemeler. |
| Para kazanma | Kalıcı çarpan geçişleri: 2x deneyim 450, 2x para 450, meyve bildirici 2.700 Robux. |
| Rakam | Zirve 2,4 milyon (Aralık 2024). Yaklaşık 66 milyar ziyaret. Eylül 2026 ortalaması 291 bin (zirve ayına göre %69 düşük). Son iki güncelleme arası yaklaşık 7 ay (14 Şubat ve 5 Eylül 2026). |
| Kaynak | [RoWatcher](https://rowatcher.com/games/994732206), [Pocket Tactics](https://www.pockettactics.com/blox-fruits/update), [Sportskeeda](https://www.sportskeeda.com/roblox-news/everything-know-gamepasses-roblox-blox-fruits) |

Haftalık güncelleme şart değil; yeter ki oyunda bitmeyen bir ilerleme merdiveni ve takas edilen değerli şeyler olsun. İlk 5 dakika ve gelir doğrulanamadı.

### 2.8 Brookhaven RP

| | |
|---|---|
| Döngü | Belirgin döngü yok: ev, araba, rol yapma. |
| Tutan mekanik | Sosyal ortam; aynı yer farklı insanlarla farklı oyun oluyor. |
| Para kazanma | Doğrulanamadı. |
| Rakam | Temmuz 2025 ortalaması 741 bin, Eylül 2026'da 406 bin. Şubat 2025'te Voldex satın aldı (tarih Wikipedia'dan). |
| Kaynak | [Wikipedia](https://en.wikipedia.org/wiki/Brookhaven_RP), [Max Power Gaming](https://www.maxpowergaming.co/post/the-million-player-curse-why-roblox-s-biggest-hits-struggle-to-last) |

İlerleme sistemi olmadan altı yıldır ilk üçte. Bu, "içerik" değil "insanlar" üzerine kurulu oyunun yorulmadığını gösteriyor. Bizim türümüz bu değil; ama üs ziyareti ve gösteriş gibi sosyal parçaların neden önemli olduğunu anlatıyor.

### 2.9 Adopt Me

| | |
|---|---|
| Döngü | Hayvan edin, büyüt, birleştir, takas et. |
| Tutan mekanik | Takas ekonomisi; yumurtalar oyundan kalkınca eski hayvanlar nadirleşiyor; dört aynı hayvan bir üst sürüme birleşiyor; haftalık güncelleme. Takasa geçmiş görüntüleme ve adalet uyarısı eklendi. |
| Para kazanma | Robux ve oyun parası; bazı hayvanlar yalnız Robux ile. Güncel fiyat doğrulanamadı. |
| Rakam | Zirve 1,92 milyon (Nisan 2021). 45 milyar üstü ziyaret (Ekim 2026). Eylül 2026 ortalaması yaklaşık 145 bin; Kasım'da 229 bin. |
| Kaynak | [Wikipedia](https://en.wikipedia.org/wiki/Adopt_Me!), [GameSpot](https://www.gamespot.com/articles/a-roblox-game-about-adopting-critters-just-set-a-new-concurrent-player-record/1100-6490282/), [Vice, 2021](https://vice.com/en/article/how-these-developers-hope-to-build-a-100-person-game-studio-inside-roblox) |

Dokuz yaşında bir oyun. Sırrı "arz kesme": eski içerik bir daha gelmiyor, böylece eski oyuncunun elindeki değerleniyor ve takas konuşuluyor. Haftalık tempo ekibi yormuş; stüdyo bunu yapımcı alıp ekibi bölerek çözmüş. Küçük ekip için uyarı: haftalık söz vermek kolay, tutmak zor.

### 2.10 Pet Simulator 99

| | |
|---|---|
| Döngü | Yumurta aç, hayvan topla, alan aç, daha iyi yumurta aç. |
| Tutan mekanik | Her cumartesi güncelleme; süreli etkinlikler; çok nadir "dev" hayvanlar; önceki oyundan hayvan aktarımı. |
| Para kazanma | Çoklu yumurta açma geçişleri, 400 Robux'luk özel yumurtalar, süreli paketler, oyuncak satışı. "Parayla kazanılıyor" eleştirisi var. |
| Rakam | 1 Aralık 2023 çıkış. Çıkışta 400 bin üstü iddiası ile "zirve 282 bin" aynı sitede çelişiyor. Mart 2026 civarı 47–58 bin. |
| Kaynak | [RoWatcher oyun sayfası](https://rowatcher.com/games/3317771874), [RoWatcher stüdyo yazısı](https://rowatcher.com/news/inside-big-games-how-pet-simulator-became-a-100m-roblox-empire) |

Stüdyonun yaklaşımı: aynı kitleyi yeni oyuna taşımak ve haftalık ritmi hiç bozmamak. Ama kaynak yalnız bir takip sitesi; rakamlara güven düşük. Yoğun şans kutusu satışı üzerine kurulu bu model bizim "Robux karşılığı kutu yok" kuralımızla uyuşmuyor ve kural yükü de en ağır olan model (bölüm 6.1).

---

## 3. Ortak başarı kalıpları

### Her başarılı oyunda olanlar

1. **Bir cümleyle anlatılan döngü.** "Ek, hasat et, sat." "Çal, koru." "Dalgadan kaç." İsimlerin çoğu döngünün kendisi.
2. **Hemen başlayan oyun.** Roblox'un resmi tavsiyesi: oyuncu ilk 5 dakikada eğlenceye ulaşmalı, uzun zorunlu öğretici olmamalı, başlangıç eşyası ya da parası verilmeli. [Creator Hub: etkileşim](https://create.roblox.com/docs/en-us/production/analytics/engagement.md), [tutunma](https://create.roblox.com/docs/en-us/production/analytics/retention.md)
3. **Sayıyla büyüyen bir şey ve "bir tane daha" hissi.** Gelir üreten üs, koleksiyon defteri, rebirth. İncelenen gelir üretmeli oyunların hepsinde çevrim dışı kazanç var.
4. **Nadirlik ve sürpriz.** Mutasyon, nadir çıkış, sunucuya duyuru.
5. **Belli saatte bir şey olması.** Cumartesi güncellemesi (Grow a Garden, Pet Simulator 99), cuma (Adopt Me), güncelleme partisi (99 Nights), etkinlik takvimi (Fisch).
6. **Ucuz ve sabit faydalı geçişler.** Görülen fiyatlar çoğunlukla 59–499 Robux arası.

### Fark yaratanlar

1. **Başka oyuncunun oyunu değiştirmesi.** Çalma (Steal a Brainrot), birlikte hayatta kalma (99 Nights, Dead Rails), takas (Adopt Me, Blox Fruits), rol yapma (Brookhaven). Roblox'un algoritmasında "bilerek birlikte oynanan gün" ayrı bir sinyal: davet, arkadaşına katılma, özel sunucu. (kendim okudum) [Discovery FAQ](https://create.roblox.com/docs/en-us/discovery-faq.md)
2. **Görünür risk.** Dalga, gece, başka oyuncu. Risk yoksa video da yok.
3. **Tanıdık kalıp, yeni tema.** 99 Nights kalıbı Dead Rails'ten aldı; Dead Rails de daha eski oyunlardan. Bu kopya değil, tür. Sınır bölüm 6.5'te.
4. **Arz kesme.** Eski içeriğin bir daha gelmemesi (Adopt Me) eldeki şeyi değerli kılıyor.
5. **Arkadaki ekip.** Grow a Garden 1.000 eşzamanlıdayken arkasına 12 kişi girdi. Fikir tek başına taşımıyor.

### Her zaman olmayan (yani şart olmayan)

- Haftalık güncelleme (Blox Fruits yedi ayda bir).
- Şans kutusu satışı (Fisch bunu kaldırınca toparlandı).
- Büyük ekip ya da uzun yapım süresi.

---

## 4. Patlayıp sönenler ve kalıcı olanlar

### Veri

- En az 1 milyon eşzamanlı görmüş 28 oyunun 16'sı (%57) en güçlü ayına göre en az %90 düşmüş. Son bir yılda zirve yapan 16 oyunun 12'si 100 bin altına inmiş. Yazar da nedenin kanıtlanmadığını söylüyor; bu yalnız aylık ortalama karşılaştırması. [Max Power Gaming, Eylül 2026](https://www.maxpowergaming.co/post/the-million-player-curse-why-roblox-s-biggest-hits-struggle-to-last)
- Örnekler (aynı kaynak): Grow a Garden Temmuz 2025'te ortalama 2,2 milyon, Eylül 2026'da 22 bin. Dead Rails 652 bin, sonra 15 bin. Plants & Brainrots 676 bin, sonra 2.400.
- Kalanlar da düşüyor ama tabanı yüksek: Blox Fruits %69, Brookhaven %45 düşük; Adopt Me zirvesinden altı yıl sonra 100 bin üstünde.

### Grow a Garden neden düştü?

Kesin, birincil kaynaklı bir açıklama yok. Kaynaklarda geçen nedenler, güven sırasıyla:

1. **Rekorunu ve oyuncusunu yeni oyuna kaptırdı.** Eylül 2025'te eşzamanlı rekoru Steal a Brainrot geçti. [Wikipedia](https://en.wikipedia.org/wiki/Grow_a_Garden)
2. **Zirveler etkinlik anlarıydı, taban değil.** 21 Haziran 2025 zirvesinden bir saat sonra 7,6 milyona inmişti. Yani rekor sayılar "herkes aynı saatte girdi" sayılarıydı. (PocketGamer.biz'den Wikipedia aktarımı)
3. **Oyun karmaşıklaştı ve para kazanma sertleşti.** Hayvanların bahçenin önüne geçmesi, kalabalık bahçelerde takılma, pahalı yumurta paketleri, ücretli kolaylıklar, sezon geçişleri, heyecanı azalan etkinlikler. Bu bir yorum yazısı. [Roonby, 13 Ocak 2026](https://roonby.com/2026/01/13/grow-a-garden-is-losing-players-is-it-finally-dead/)
4. **Takasta kopyalama hatası.** Tekrarlanan takas kapatmaları ve eşya silmeleri. Yalnız bir takip sitesi anlatıyor; doğrulanamadı. [RoWatcher](https://rowatcher.com/news/the-simulation-takeover-why-casual-sims-rule-roblox-in-2026)
5. Bot ve boşta bekleyen oyuncu iddiası: güçlü kaynak yok, doğrulanamadı.

### Farkı ne yaratıyor? (çoğu yorum; kaynak türü belirtildi)

| Sönenlerde | Kalıcılarda |
|---|---|
| Tek numara: döngü öğrenilince yeni bir şey yok | Bitmeyen ilerleme ya da ilerlemeye ihtiyaç duymayan sosyal ortam |
| Değer oyunun içinde kalıyor | Değer oyuncular arasında dolaşıyor (takas) |
| Büyüme tek bir dalgaya (akım, YouTuber, etkinlik) bağlı | Kitle yıllar içinde birikmiş |
| Kopyası ve ardılı çabuk çıkıyor (Brainrot dizisi, sonra yumurta dizisi) | Kopyalanması zor: ekonomi ve topluluk taşınamıyor |
| Para kazanma zirvede sertleşiyor | Para kazanma yıllardır aynı |

- Naavik'in değerlendirmesi: 2025'teki sıçrama tekrarlanması beklenmeyecek bir olaydı; kalıcı oyunlar iyi yönetilen mobil oyunlar gibi çalışıyor (sürekli içerik, günlük giriş ödülü, sezon görevleri, dengeli para birimi). [Naavik](https://naavik.co/digest/robloxs-expensive-year-of-good-intentions/)
- Roblox'un mali işler yöneticisi (Ağustos 2026): etkileşim 2025'in çok para kazandıran viral oyunlarından daha az kazandıranlara kaydı. [Yahoo Finance](https://finance.yahoo.com/technology/articles/roblox-blames-falling-player-numbers-104902706.html)
- Sektör gözlemi: iyi ekipler 10–20 kişi, çıkış süresi 12–16 haftadan 5–8 haftaya indi. [Deconstructor of Fun, 2026](https://www.deconstructoroffun.com/blog/how-to-build-a-real-business-on-roblox-in-2026)

**Bizim için anlamı:** Günde bir saat çalışılan bir keyif projesinin hedefi patlama olamaz ve olmamalı. Gerçekçi hedef, küçük ama geri gelen bir kitle. Algoritma da tam bunu ödüllendiriyor (oyuncu başına ortalama).

---

## 5. Ölçütler ve hedefler

### 5.1 Tutunma (D1, D7, D30)

**Önceki nottaki tablonun düzeltmesi.** FIKIRLER.md'deki "ortanca %10,8 / %1,8 / %0,5; en iyi %5 %24,8 / %6,4 / %1,9" rakamları gerçek, ama bütün oyunların değil. GameAnalytics 2025 raporunda yalnız "ortalama oturumu 25 dakika ve üstü" olan oyunların satırı. [GameAnalytics 2025 Roblox raporu](https://www.gameanalytics.com/cn/reports/2025-roblox-report)

Aynı rapordan, oturum süresine göre D1 / D7 / D30 (yüzde):

| Ortalama oturum | Ortanca | En iyi %25 | En iyi %5 |
|---|---|---|---|
| 0–3 dk | 4,3 / 0,4 / 0,1 | 7,4 / 1,0 / 0,3 | 10,7 / 2,1 / 0,7 |
| 4–6 dk | 6,2 / 0,9 / 0,3 | 8,6 / 1,7 / 0,5 | 13,2 / 3,2 / 1,1 |
| 7–12 dk | 7,9 / 0,9 / 0,2 | 9,8 / 1,5 / 0,5 | 13,4 / 2,6 / 0,9 |
| 13–18 dk | 10,2 / 1,2 / 0,3 | 12,2 / 1,8 / 0,6 | 15,9 / 3,1 / 1,3 |
| 19–24 dk | 11,5 / 1,6 / 0,5 | 13,6 / 2,8 / 0,8 | 23,6 / 7,9 / 1,9 |
| 25+ dk | 10,8 / 1,8 / 0,5 | 12,3 / 2,9 / 1,2 | 24,8 / 6,4 / 1,9 |

Okuması: oturum uzadıkça tutunma artıyor. En büyük sıçrama 13 dakikanın üstünde.

2026 raporu (Ağustos 2025–Temmuz 2026; 1 milyon üstü aylık oyunculu 500'den fazla oyun): ortanca D1 %10,3, D7 %1,6, D30 %0,5. En iyi %1: %22,2 / %9,1 / %4,7. [Özet](https://gamedevreports.substack.com/p/gameanalytics-key-roblox-and-roblox)

Dikkat: bu örneklem zaten başarılı oyunlar. Bütün oyunlar dahil olsa değerler daha düşük çıkardı.

**Roblox'un kendi kıyası.** Creator Hub panosu, oyunu "benzer oyunlar" ya da "tür" kümesiyle karşılaştırıp yüzdelik gösteriyor. Roblox sayısal bir "iyi" eşiği vermiyor. 2023'te örnek olarak verilen D1 aralığı %12,4–24,1 idi (benzer oyunların 50.–90. yüzdeliği); güncel aralık doğrulanamadı. Kıyaslar öneri algoritmasını etkilemiyor. [DevForum, Mart 2023](https://devforum.roblox.com/t/analytics-similar-experience-benchmarks-broader-access/2210285), [DevForum, 16 Ekim 2025](https://devforum.roblox.com/t/analytics-view-retention-by-acquisition-source-and-select-your-benchmark-set/4010157)

Roblox'un tanımıyla: D1 çekirdek döngüyü ve ilk deneyimi, D7 ilerleme sistemini, D30 oyun sonu içeriğini ölçer. [Creator Hub: tutunma](https://create.roblox.com/docs/en-us/production/analytics/retention.md)

### 5.2 Oturum süresi

- Oyun bazında ortanca 9,8 dk; en iyi %5 16,6 dk; en iyi %1 21,1 dk (2026 raporu).
- Oyuncu bazında ortanca 6,6 dk; en uzun %25'lik dilim 14,5 dk üstü (2025 raporu).
- Örnek: 99 Nights in the Forest ortalama 15,2 dk (Rolimons).
- Tür bazında resmi kıyas doğrulanamadı.

### 5.3 Gelir

- Harcama yapan oyuncu oranı %3,8 (iki yıl önce %4,2). Oyun başına ödeyen oyuncu geliri: ortanca 0,70 dolar, en iyi %10 2,33 dolar (2026 raporu; tanımlar tam doğrulanamadı).
- Geliştirici payı: oyun içi Robux satışında genelde %70. [Creator Hub: ekonomi](https://create.roblox.com/docs/production/monetization/economics)
- Robux'u paraya çevirme (DevEx): 1 Robux 0,0038 dolar (5 Eylül 2025'ten beri; öncesi 0,0035). En az 30.000 kazanılmış Robux, yani yaklaşık 114 dolar. [Creator Hub: DevEx](https://create.roblox.com/docs/production/monetization/developer-exchange)
- Premium oyuncu süresine dayalı ödeme 24 Temmuz 2025'te kalktı, yerine Creator Rewards geldi (ayrıntısı okunmadı). [Creator Hub](https://create.roblox.com/docs/en-us/production/monetization/engagement-based-payouts.md)
- Geliştiricilere 2025'te 1,5 milyar dolardan fazla ödendi; çevirme yapan geliştiricinin ortanca yıllık kazancı yaklaşık 1.500 dolar. [Roblox Newsroom, 3 Eylül 2026](https://about.roblox.com/newsroom/2026/09/global-impact-of-creation-on-roblox)
- Türkiye'den para çekme konusu bu raporun kapsamı dışında; önceki araştırmadaki belirsizlik sürüyor (bölüm 6.6).

### 5.4 Öneri algoritması neye bakıyor (kendim okudum)

Kaynak: [Discovery FAQ, son güncelleme 11 Aralık 2026](https://create.roblox.com/docs/en-us/discovery-faq.md)

- Amaç iki şey: uzun vadeli geri gelme ve uzun vadeli harcama.
- **En önemli sinyaller:** oynama oranı (öneriyi görenin oyunu açıp oynaması), ilk oynayışta hemen çıkma oranı, oyuncu başına oynanan gün, oyuncu başına oynama süresi.
- **Diğer önemli sinyaller:** bilerek birlikte oynanan gün, nitelikli oturum sayısı, harcama yapılan gün, harcanan Robux.
- Sinyaller üç dönemde ayrı ayrı ve birlikte değerlendiriliyor: 1. gün, 2–7. gün, 8–28. gün. "28 günlük pencere" iddiasının doğrusu bu: tek pencere değil, üç dönem.
- Hepsi oyuncu başına ortalama. Büyük oyun kayırılmıyor.
- Yeni oyun 28 gün beklemiyor; ilk oturum sinyalleri hemen devreye giriyor. İlk test kötü gitse ceza yok; algoritma oyunu her gün yeni oyuncularla yeniden deniyor.
- Yalnız tutunması ya da yalnız geliri güçlü oyun da öneri alıyor; ikisi birden güçlüyse daha geniş dağıtım alıyor. Roblox'un tavsiyesi: önce tutunma, sonra gelir.
- Tür etiketi sıralama etkeni değil.
- Reklamla gelen oyuncunun hiçbir davranışı sinyale sayılmıyor; reklam sıralamayı düşürmüyor da.
- Görünürlüğü düşüren nedenler: hediye vaadini öne çıkarmak, yanıltıcı başlık ya da görsel, özgün olmayan oyun, kural ihlali.

Ek bilgiler (ajan okudu): ilk çıkış ölçümü 60 saniye altı ve 61–180 saniye olarak iki basamaklı; oyuncu başına günde en fazla 60 dakika sayılıyor; Home'da görünmek için özel küçük resim şart. 2026'da "derin oynama oranı" ve "7 günlük nitelikli oturum" sinyalleri eklendi. Naavik'e göre Haziran 2026'da sinyal süresi 7 günden 28 güne uzadı. [Creator Hub: keşif](https://create.roblox.com/docs/en-us/discovery.md), [DevForum: Home'u nasıl geliştiriyoruz](https://devforum.roblox.com/t/how-we-are-improving-home-this-year/4502571), [Naavik](https://naavik.co/digest/robloxs-expensive-year-of-good-intentions/)

### 5.5 Küçük bir oyun için gerçekçi hedef

Roblox resmi eşik vermiyor. Aşağıdaki hedefler benim yorumum; dayanakları yanında.

| Ölçüt | İlk hedef | İyi | Dayanak |
|---|---|---|---|
| İlk 60 saniyede çıkmayan oyuncu | Ölç, her sürümde iyileştir | | Algoritmanın en önemli dört sinyalinden biri |
| D1 | %10 | %15 | %10: başarılı oyunların ortancası. %15: tek geliştiricinin kendi eşiği (Fantasy Forest) |
| Ortalama oturum | 10 dk | 13–15 dk | 9,8 dk ortanca; 13 dk üstünde tutunma sıçrıyor |
| D7 | %1,6 | %3 | Ortanca ve en iyi %25–5 arası |
| D30 | %0,5 | %1 | Ortanca |
| Yüksek etkileşimli oyuncu | 500 | | Kids ve Select kataloğuna giriş eşiği |

Kurallar:

- Günde birkaç yeni oyuncuyla karar verme; örneklem küçükse rakam oynar.
- Tutunmayı geliş kaynağına göre ayrı izle. Reklam ve dış bağlantıdan gelenin D1'i düşük çıkar; bu oyunun kötü olduğunu göstermez.
- Fantasy Forest örneği: D1 en az %15 ve oturum 8–9 dakika hedefiyle çıktı, yeni içerikle oturumu 13 dakikaya çıkardı, sonra reklamı kesip içeriğe döndü; 4 haftada 2.000 eşzamanlıya ulaştı. Tek geliştirici deneyimi, eski tarihli. [DevForum](https://devforum.roblox.com/t/from-0-to-2000-players-in-4-weeks-fantasy-forest-launch-post-mortem/2044257)

---

## 6. Roblox kuralları ve riskler

### 6.1 Ücretli rastgele ürünler (kendim okudum)

Kaynak: [Creator Hub: ücretli rastgele ürün kuralı](https://create.roblox.com/docs/production/monetization/paid-random-items)

- **Kapsam:** Robux ile doğrudan ya da dolaylı alınan her rastgele sonuç. Robux ile alınan oyun parası, anahtar, bilet, yeniden çekme hakkı da dahil. Türler: çark, yumurta, sandık; rastgele sonuçlu geliştirme; birleştirme; **şans artırıcılar**.
- **Zorunluluk:** bütün olası sonuçlar ve gerçek oranlar, satın almadan önce, yüzde olarak gösterilecek; toplam tam %100. Çok sonuç varsa "Bilgi" ya da "Ayrıntılar" yazılı tıklanabilir bir düğme olabilir; yalnız (i) simgesi yetmez. Yuvarlama yapılırsa bunu söyleyen bir not gerekir.
- **Şans artırıcı:** etkisi sayıyla anlatılacak; etkinken gösterilen oranlar güncellenecek.
- **Kapsam dışı:** Robux ya da oyun parası ödemeden kazanılan rastgele ödül. Örnek olarak sayfanın kendisi "bulunan anahtarla açılan sandık" diyor.
- **Kısıtlı oyuncular:** `PolicyService:GetPolicyInfoForPlayerAsync()` ile bakılır. `ArePaidRandomItemsRestricted` doğruysa o oyuncuya şu yollardan biri uygulanır: ücretsiz kazanma yolu, önceden bildirilen sabit sonuç, beklenen değere göre fiyatlanmış doğrudan satış, ürünü gizleme, satın almayı engelleme, oyuncuyu o bölümden uzaklaştırma.
- **Takas:** `IsPaidItemTradingAllowed` yanlışsa o oyuncu ücretli eşya takası yapamamalı.
- Hangi ülkelerde kısıt olduğu sayfada yazmıyor; doğrulanamadı. Kuralın 2025–2026'da değişip değişmediği de doğrulanamadı.

**Bizim durumumuz.** "Robux karşılığı kutu yok" kuralımız sürdükçe yükümlülük hafif. Ama üç noktaya dikkat:

1. Yağız'ın dalındaki anahtarlı sandıklar: anahtar yalnız kazıdan düşüyorsa kapsam dışı. Anahtar ya da Gold bir gün Robux ile satılırsa sandık anında kapsama girer. Sandık üstünde oranların yazması zaten doğru hamle.
2. "2× mutasyon şansı" Game Pass'i bir şans artırıcıdır. Mutasyon, Robux'la alınabilen bir şeyle (Gold, hızlandırma) bağlantılıysa kural devreye girer. En güvenlisi: mutasyon oranlarını oyunda açıkça göstermek ve geçişin etkisini sayıyla yazmak.
3. Gold satışı açılırsa, Gold ile alınan her rastgele şey ücretli rastgele ürün olur.

### 6.2 Yaş, içerik etiketi ve erişim

- **İçerik anketi zorunlu.** Derecesi olmayan oyun herkese kapalı kalıyor. Etiketler: Minimal, Mild, Moderate, Content May Vary, Restricted. Minimal ve Mild oyunlara Kids (5–8) ve Select (9–15) hesapları girebiliyor. İçerik değişirse anket yenilenmeli. [Creator Hub: içerik olgunluğu](https://create.roblox.com/docs/production/promotion/content-maturity)
- **Kids ve Select kataloğu (kendim okudum).** 16 Haziran 2026'dan beri dünya genelinde. Kataloğa girmek için 500 yüksek etkileşimli oyuncu; kalmak için son 60 günde 25. Geliştiricinin yüzle yaş tahmininden geçmesi, yeni oyun yayımlamak ve güncelleme göndermek için şart. Roblox eşiği düşürmeyi "Ağustos başında" duyuracağını yazmış; sonrası bu sayfanın okunan kısmında yok, **yayın öncesi güncel eşik kontrol edilmeli.** [DevForum](https://devforum.roblox.com/t/roblox-kids-and-select-global-launch-upcoming-updates-to-eligibility-ads-manager-and-expedited-review/4685717)
- Aynı duyuruya göre: iade edilebilir 1.000 Robux'luk bir yayımlama ücreti var; profesyonel stüdyolar için 100.000 Robux'luk hızlı inceleme seçeneği var. Ads Manager'da tam bu eşiğe yönelik "Engagement" hedefi (beta) açıldı.
- **Sosyal medya bağlantıları** 30 Haziran 2026'dan beri yalnız yaşı doğrulanmış 16 yaş üstüne görünüyor (kendim okudum, aynı duyuru). Yani oyun sayfasındaki Discord ya da TikTok bağlantısı asıl kitlemize görünmüyor.
- **Sohbet:** Ocak 2026'dan beri sohbet için yaş kontrolü şart; oyuncular yalnız kendi yaş grubuna yakın olanlarla yazışabiliyor; 9 yaş altında oyun içi sohbet varsayılan kapalı (arama özetinden). [Roblox Newsroom](https://about.roblox.com/newsroom/2026/01/roblox-age-checks-required-to-chat)

**Bizim için anlamı:** Sohbete dayanan hiçbir mekanik (takas pazarlığı, yardım isteme) küçük yaşta çalışmayabilir. Düğmeyle çalışan, yazı gerektirmeyen etkileşim tasarlanmalı.

### 6.3 Reklam ve keşif araçları

- **Ads Manager:** hedefler Plays, Earnings ve Kids/Select'e hak kazanma. 13 yaş üstü ve doğrulanmış e-posta gerekiyor. Kart yalnız 18 yaş üstü; diğerleri Robux'u reklam kredisine çeviriyor (geri alınamaz). Özgün olmayan oyunda kampanya sonuç vermeyebilir. [Creator Hub: Ads Manager](https://create.roblox.com/docs/production/promotion/ads-manager)
- **Maliyet (Roblox personelinin duyurusu, 20 Kasım 2025):** kampanya alt sınırı 10 reklam kredisi. Ortalama oynama başına maliyet 0,0073 dolar (oynama hedefi) ile 0,0187 dolar (yeni kullanıcı hedefi) arası. Şirket ortalaması, garanti değil. [DevForum](https://devforum.roblox.com/t/ads-manager-updates-home-search-combined-new-benchmarks-and-sunsetting-the-classic-flow/4084863)
- **Küçük resim kişiselleştirme:** aynı anda 2–5 küçük resim; sistem her saat en iyi oynama oranını getirene daha çok gösterim veriyor. Kullanan oyunlarda ortalama %12 göreli artış. Tavsiyeler: 5 resmi dolu tut, birbirinden gerçekten farklı olsunlar, yeni içeriği göster, en az 7 gün bekle, tık tuzağı yapma. [DevForum: 5 ipucu](https://devforum.roblox.com/t/5-tips-from-roblox-staff-to-get-the-most-out-of-thumbnail-personalization/3471689)
- **Ödüllü video reklam:** 4 Mayıs 2026'dan beri bütün reklam bütünleştirmeleri Ads Manager'a kayıtlı olmalı; 13 yaş altına ödüllü reklam yasak. Bizim kitlemizde kullanışsız. [DevForum](https://devforum.roblox.com/t/new-advertising-policies-standards/4527365)
- **Beğeni ya da grup katılımı karşılığı ödül:** resmi bir izin ya da yasak metni bulunamadı; kural sayfaları açılmadı. Bilinenler: "hediye vaadini öne çıkarmak" görünürlüğü düşürüyor (kendim okudum); Roblox bot kaynaklı beğeni ve grup katılımlarını geri alıyor. FIKIRLER.md'deki "grup ödülü" fikri bu belirsizlik netleşmeden yapılmamalı; beğeni karşılığı ödül hiç yapılmamalı.
- Oyun içi etkinlik duyurusu ve bildirim araçları: resmi sayfaları okunmadı, doğrulanamadı.

### 6.4 Takas ve çalma

- Ücretli eşya takası `IsPaidItemTradingAllowed` ile oyuncu bazında sınırlanıyor (kendim okudum).
- Parayla alınmış bir şeyin başka oyuncu tarafından çalınabilmesi hakkında bir kural ya da duyuru bulunamadı; doğrulanamadı.
- Uygulama riski: Grow a Garden'da takasta kopyalama hatası iddiası (doğrulanamadı) ve Adopt Me'nin takasa sonradan eklediği geçmiş ve adalet uyarıları, takasın en riskli sistem olduğunu gösteriyor.

### 6.5 Kopya ve fikrî mülkiyet

- Roblox "özgün olmayan oyun"un görünürlüğünü düşürüyor. Birbirinden ayırt edilemeyen oyunlar arasında, özgün başlık, görsel ve oyun dosyasını ilk ekleyen öne çıkarılıyor (kendim okudum). Hangi düzeyde benzerliğin "özgün olmayan" sayıldığını sayfa sayıyla tanımlamıyor; etkilenen oyun Creator Dashboard'da uyarı görüyor.
- Steal a Brainrot'un yüzlerce taklidi var (Bloomberg, Mart 2026, arama özeti). Oyunun sahipleri bir Fortnite kopyasına dava açtı; dava karakterlere değil arayüz, bölüm tasarımı ve animasyona dayanıyor (PC Gamer, arama özeti). [Bloomberg](https://www.bloomberg.com/news/articles/2026-03-24/roblox-s-hit-game-steal-a-brainrot-battles-its-many-imitators), [PC Gamer](https://www.pcgamer.com/games/a-brainrot-themed-roblox-game-is-taking-a-brainrot-themed-fortnite-game-to-court-for-being-a-copy/)
- Brainrot karakterlerinin kendisi de davalık: bir karakterin yaratıcısıyla oyunun sahipleri arasında dava sürüyor. [Plagiarism Today, 7 Ekim 2026](https://www.plagiarismtoday.com/2026/10/07/who-owns-this-brainrot-character/)

**Çıkarım:** Tür ve mekanik serbest; arayüz düzeni, bölüm yerleşimi, animasyon ve karakter benzerliği riskli. Bizim robotlarımız ve Mars temamız özgün; risk üs yerleşiminde ve arayüzde (bölüm 8.0).

### 6.6 Türkiye

- Erişim engeli 7 Ağustos 2024'te geldi. Haziran 2026'da "açıldı" haberleri çıktı ama aynı günlerde BTK sorgusu engelin sürdüğünü gösteriyordu; bakan da kaldırma kararı olmadığını söyledi. [Karar, 20 Haziran 2026](https://www.karar.com/teknoloji-haberleri/roblox-yeniden-acildi-iddialarina-aciklama-2055064), [Tamindir, 18 Haziran 2026](https://www.tamindir.com/haber/roblox-turkiye-erisime-acildi-mi_109980/)
- Aralık 2026 için güncel kaynak bulunamadı. Güncel durum BTK sorgu sayfasından kontrol edilmeli.
- Sonuç: Türkiye'den oyuncu beklenmemeli; oyun dili İngilizce öncelikli olmalı. Geliştiricinin yüzle yaş tahmini ve yayımlama adımlarının Türkiye'den yapılabilirliği ayrıca denenmeli (denenmedi).

---

## 7. Küçük ekip için büyüme yolu

### 7.1 Örnek vakalar

| Oyun | Ekip ve süre | İlk oyuncular nereden geldi | Sonra |
|---|---|---|---|
| Fisch | 1 kişi, 4 ay | Fragman (X ve YouTube), ilk etkinlik, ardından Roblox ana sayfası | Yayıncıya geçti, geri alındı |
| 99 Nights in the Forest | 5 kişi, 3 ay | Kaynakta yazmıyor | Bağımsız; film ve oyuncak anlaşmaları |
| Fantasy Forest | 1 kişi, 2 haftalık ilk sürüm | Yaklaşık 40–45 bin Robux reklam, sonra algoritma | 4 haftada 2.000 eşzamanlı |
| Dead Rails | Ekip büyüklüğü doğrulanamadı | Roblox'un resmi sosyal medya hesapları, sonra büyük YouTuber'lar | Sert düşüş |
| Grow a Garden | 1 genç geliştirici, yaklaşık 3 gün | Doğrulanamadı | 1.000 eşzamanlıda stüdyo ortak oldu |
| SpongeBob Tower Defense | 4 kişi, 6 hafta | Doğrulanamadı | 52 hafta üst üste güncelleme |

Kaynaklar: [Fisch](https://devforum.roblox.com/t/creator-spotlight-woozynate-makes-a-splash-with-fisch/3269481), [99 Nights](https://devforum.roblox.com/t/creator-spotlight-the-story-behind-99-nights-in-the-forest/4036940), [Fantasy Forest](https://devforum.roblox.com/t/from-0-to-2000-players-in-4-weeks-fantasy-forest-launch-post-mortem/2044257), [Dead Rails](https://www.gameanalytics.com/blog/dead-rails-and-the-hit-makers-formula), [Grow a Garden](https://en.wikipedia.org/wiki/Grow_a_Garden), [Deconstructor of Fun](https://www.deconstructoroffun.com/blog/how-to-build-a-real-business-on-roblox-in-2026)

Yayıncı modeli: Roblox Aralık 2024'te oyun sahipliğini devretme özelliğini getirdi; o günden beri DoBig, Splitting Point ve Voldex gibi şirketler küçük geliştiricilerin oyunlarını satın alıyor ya da ortak oluyor. Koşullar gizli. Artısı: nakit ve büyük ekip. Eksisi: kontrol kaybı; Fisch örneğinde para kazanma sertleşti ve oyun düştü. [Tubefilter, 14 Temmuz 2025](https://www.tubefilter.com/2025/07/14/indie-game-creators-are-making-millions-selling-their-roblox-worlds/)

### 7.2 Sıfırdan ilk 1.000 oyuncuya

1. **Yayın şartlarını tamamla.** İçerik anketi, yüzle yaş tahmini, özel Home küçük resmi. Bunlar olmadan oyun ya kapalı ya görünmez.
2. **Kapalı deneme.** Arkadaşlar ve küçük bir grupla ilk oturumu izle: nerede takılıyorlar, ilk robot kaçıncı dakikada geliyor. Roblox da küçük grup denemesi ve "Beta" etiketli açık deneme öneriyor. [Creator Hub: stratejiler](https://create.roblox.com/docs/get-started/strategies)
3. **Ölçümü kur.** İlk oturumdaki adımları olay olarak kaydet (görev alındı, araca binildi, Mars'a varıldı, robot kazıldı, teslim edildi, yuvaya kondu). Hangi adımda oyuncu kaybedildiği görülmeden hiçbir şey düzeltilemez.
4. **Küçük reklam, yalnız ölçüm için.** Birkaç günlük, küçük bütçeli kampanya ile birkaç yüz oyuncu getir; D1'e, oturum süresine ve adım kayıplarına bak. Reklam sıralamayı etkilemiyor, yalnız veri getiriyor.
   - Uyarı (tek geliştirici deneyimi): 25.000 Robux'luk kampanya 846 oynama getirdi ve oyun tutmadı; sorunlar hızlı akan öğretici, belirsiz kontroller ve boş lobiydi. [DevForum](https://devforum.roblox.com/t/spent-25k-robux-on-advertising-and-my-game-is-failing-looking-for-feedback-to-improve-it/4227343)
   - Uyarı (tek geliştirici deneyimi, 29 Ağustos 2026): reklamlı dönemde D1 yaklaşık %3, reklamsız dönemde %5–8. Reklamdan gelen oyuncu daha az bağlı. [DevForum](https://devforum.roblox.com/t/sponsored-ads-traffic-degrades-the-engagement-metrics-used-for-discovery-causing-paid-acquisition-to-harm-organic-ranking/4838351)
5. **Düzelt, tekrar ölç.** D1 %10 ve oturum 10 dakikanın altındaysa büyütmeye çalışma; ilk 5 dakikayı düzelt.
6. **Fragman ve küçük resimler.** Oyun sayfasına gerçek oynanış videosu; 5 farklı küçük resim. Bu Alaz'ın en güçlü olduğu alan.

### 7.3 1.000'den ilk 10.000'e

1. **500 yüksek etkileşimli oyuncu eşiği.** Kids ve Select kataloğuna giriş asıl kitleyi açıyor. Gerekirse Ads Manager'ın bu eşiğe yönelik hedefi kullanılabilir (maliyeti normal oynama hedefinden yüksek).
2. **Sabit ritim.** Sürdürülebilir olan seçilmeli: iki haftada bir küçük güncelleme ve haftada bir sabit saatli etkinlik. Roblox'un tavsiyesi 2–4 haftada küçük, 2–3 ayda büyük güncelleme.
3. **İçerik üreticiler.** Roblox'un resmi önerisi YouTuber ve yayıncılarla çalışmak ve paylaşılabilir "vay" anları tasarlamak. Küçük kanallara erken erişim ve kod vermek ucuz bir yol; ama sayılı bir küçük ekip örneği bulunamadı.
4. **Kısa video.** Nadir çıkış anı, dev robot, dolu üs. Sosyal bağlantılar 16 yaş altına görünmediği için kodlar oyun sayfasından değil, doğrudan TikTok ve YouTube'dan yayılmalı.
5. **Birlikte oynama.** Arkadaş daveti ve ortak görev, algoritmanın ayrı saydığı sinyal.
6. **Organik tutunmayı ayrı izle** ve reklamı kes. Fantasy Forest'ın dersi: tutunma iyiyse algoritma taşıyor.

### 7.4 Küçük ekiplerin sık hataları

- Tutmayan oyuna reklam vermek.
- Hızlı akan ya da uzun öğretici; belirsiz kontroller; boş lobi; hedefin başlangıç noktasından uzak olması.
- Küçük resimleri sık değiştirip testi sıfırlamak.
- Sözünü tutamayacağı güncelleme temposu vermek.
- Telefonda denememek. Bunun için sayılı kaynak bulunamadı, ama bizim oyunda telefon performansı hiç ölçülmedi ve bu en büyük açık.

---

## 8. Build a Rescue Robot için öneriler

### 8.0 Steal a Brainrot benzerliğinin değerlendirmesi

Önceki not "8 kişilik sunucu, tek katlı üs, 8 yuva, 60 saniyelik kilit, rebirth yeni kat açıyor" diyordu. Doğrulama sonucu:

| Özellik | Steal a Brainrot (kaynak) | Bizim oyun | Benzerlik |
|---|---|---|---|
| Sunucuda üs sayısı | 8 üs (doğrulandı, allthings.how) | 8 arsa | Aynı |
| Gelir üreten karakterleri üsse dizme | Var | Var | Aynı kalıp; türün ortak özelliği |
| Katlar | 2. kat Rebirth 2 ile, 3. kat Rebirth 10 ile (Beebom) | 3 kat; Yağız'ın dalında 2. kat 2 rebirth, 3. kat 4 rebirth ile | **Çok yakın** |
| Yuva sayısı | Kaynaklar çelişiyor (başlangıç 10 diyen var); net doğrulanamadı | 8 + 8 + 10 | Önceki nottaki "8 yuva" doğrulanamadı |
| Kilit | 60 saniye, rebirth başına +10 sn (çoğu kaynak) | Yok | Yok |
| Çalma | Oyunun çekirdeği | Yok | Yok |
| Karakteri edinme | Banttan satın alma | Mars'a araçla gidip kazma ve kurtarma | **Farklı** |
| Araç, tank, yakıt | Yok | Var | Farklı |
| Tema ve karakterler | İnternet esprisi karakterleri | Özgün robotlar, Mars | Farklı |

**Değerlendirme.** Bugünkü haliyle oyun bir kopya değil: karakteri edinme yolu, araçlar ve tema tamamen farklı ve çalma yok. Ama üs tarafı (8 arsa, rebirth ile açılan katlar, sıra sıra gelir üreten karakterler) aynı iskelet. FIKIRLER.md'deki R2 (robot kaçırma ve 60 saniyelik kilit) eklenirse üs tarafı birebir örtüşür; Roblox'un "özgün olmayan oyun" kısıtına ve en kötü durumda arayüz ve yerleşim üzerinden hukuki riske yaklaşılır. Ek olarak çalma türü zaten doymuş ve düşüşte: Steal a Brainrot zirvesinin %99'unu kaybetti, kalıbı şimdi Steal an Egg taşıyor.

Öte yandan döngümüz Escape Tsunami for Brainrots'a da yakın (dışarı çık, al, riskle geri getir). Oradan alınacak ders kopya değil, bir eksik: **bizim seferde görünür bir risk yok.**

### 8.1 Öneriler (öncelik sırasıyla)

| # | Ne | Neden (bulgu) | İş | Risk |
|---|---|---|---|---|
| 1 | **Telefonda dene ve ilk oturum ölçümünü kur.** İlk oturumun her adımını olay olarak kaydet; telefonda kare hızı ve dokunmatik sürüşü ölç. | Algoritmanın en önemli sinyalleri ilk oturumdan geliyor (5.4). Ölçüm olmadan diğer dokuz madde tahmin. Telefon hiç ölçülmedi (DEVIR.md). | Az | Yok. Kopya riski yok. |
| 2 | **İlk robot 3 dakikanın içinde.** Yeni oyuncu doğar doğmaz hazır bir SOS, dolu yakıtlı araç ve kısa bir ilk sefer; ilk robot yuvaya konduğunda gelir sayacı hemen dönsün. Zorunlu yazılı öğretici yok. | Roblox'un "ilk 5 dakikada eğlence" tavsiyesi; ilk 60 ve 180 saniyede çıkma olumsuz sinyal (5.4); reklam vakasındaki hatalar (7.2). | Az–orta | Dengede ilk seferi fazla kolaylaştırmak sonraki seferleri sönük gösterebilir. Kopya riski yok. |
| 3 | **Yayın şartları ve 500 oyuncu planı.** İçerik anketi, yüzle yaş tahmini, özel Home küçük resmi; güncel Kids ve Select eşiğini kontrol et. | Bulgu 1: eşik geçilmeden asıl kitle oyunu göremiyor. | Az | Türkiye'den bu adımların yapılabilirliği denenmedi. Hesap ve yayın işi Alaz'ın. |
| 4 | **Çalma (R2) eklenmesin; üs tarafı ayrıştırılsın.** Katları rebirth yerine başka bir şeye bağla (örneğin kurtarılan robot sayısı ya da Index ilerlemesi); üssü "sıra sıra raf" yerine robotların çalıştığı bir atölye ya da koloni gibi göster; kilit düğmesi koyma. | 8.0 tablosu; özgün olmayan oyun kısıtı (6.5); çalma türü doymuş (2.0). | Orta | Kat koşulunu değiştirmek kayıt verisine dokunabilir; DataService hassas, Alaz'ın onayı gerekir. **Bu madde kopya riskini azaltmak için var.** |
| 5 | **Birlikte kurtarma oyunun farkı olsun.** İki ve daha çok oyuncuyla yapılınca daha iyi ödül veren ortak SOS; arkadaşının seferine tek düğmeyle katılma; yardım çağrısı düğmesi (yazı gerektirmeden). | "Bilerek birlikte oynama" ayrı sinyal (5.4); 99 Nights ve Dead Rails'in çekiciliği; küçük yaşta sohbet kısıtlı (6.2). | Orta–büyük | 2 oyunculu test hiç yapılmadı; önce o. Tür düzeyinde bir mekanik, kopya riski düşük. |
| 6 | **Sefere görünür risk ve "uzak olan daha nadir" kuralı.** Mars'ta süre, fırtına ya da yakıt baskısı; uzak kazı noktaları daha nadir robot versin; başarısızlıkta robotun bir kısmı kaybedilsin, hepsi değil. | Görünür risk fark yaratıyor (3); Escape Tsunami'nin dersi (2.3). | Orta | **Kopya riski var:** arkadan gelen dalga ve platform dizilimi birebir alınmamalı. Bizim araçlı, yakıtlı sürüşümüzle zaten farklı; tehlike Mars'a özgü olmalı (kum fırtınası, güneş patlaması). |
| 7 | **Mutasyon (R1), oranlar açık.** En nadir mutasyon %0,1'in altına inmesin; oran tablosu oyunda görünsün; en yüksek çarpanlar hava olayı ve etkinlikten gelsin; nadir çıkış sunucuya duyurulsun. | Nadirlik ve sürpriz ortak kalıp (3); Fisch'te hava olayı ve mutasyon; oran gösterimi kuralı (6.1). | Az–orta | Şans artırıcı geçiş satılırsa kural yükü doğar (6.1). Mutasyon türü ortak bir mekanik; isimler ve görünüş özgün olmalı. |
| 8 | **Sabit saatli haftalık etkinlik (R4) ve tutulabilir ritim.** Haftada bir, hep aynı saatte kısa bir etkinlik; iki haftada bir küçük güncelleme. Etkinlik yalnız süs olmasın, oyunu değiştirsin. | Belli saatte bir şey olması ortak kalıp (3); Grow a Garden'ın cumartesi ritmi; Fisch geliştiricisinin tavsiyesi; Adopt Me'deki yorulma uyarısı. | Az–orta | Günde bir saatlik çalışma düzeninde haftalık söz tutulamayabilir. Elle başlatılan değil, kendiliğinden başlayan etkinlik tasarlanmalı. "Admin abuse" adını ve biçimini birebir alma. |
| 9 | **Fragman ve 5 küçük resim.** Gerçek oynanış videosu; birbirinden farklı beş küçük resim (kurtarma anı, dolu üs, nadir robot, araç, birlikte oynama); kişiselleştirme testi. Hediye vaadini görselin merkezine koyma. | Oynama oranı en önemli dört sinyalden biri (5.4); küçük resim testi ortalama %12 artış (6.3); Fisch'in fragmanı (2.6). | Az | Başka oyunların ikon ve küçük resim düzenini taklit etmek özgünlük kısıtına girer. Alaz'ın tasarım gücü burada. |
| 10 | **Kodlar (R5) şimdi, takas (R3) sonra.** Kodlar basit ve ucuz; kısa videolarla yayılır. Takas ancak D30 anlamlı hale gelince ve mutasyon oturduktan sonra. | Kod maliyeti düşük; sosyal bağlantılar 16 altına görünmüyor (6.2). Takas kalıcılığın ana kaynağı (4) ama en riskli sistem (6.4). | Kod: az. Takas: büyük | Takasta kopyalama hatası ve `IsPaidItemTradingAllowed` kontrolü. Sohbet kısıtı yüzünden takas ekranı yazışma gerektirmemeli. Beğeni karşılığı kod verme. |

### 8.2 Para kazanma notu

- Mevcut "Robux karşılığı kutu yok" kuralı doğru; hem kural yükünü hem "parayla kazanılıyor" tepkisini önlüyor. Fisch örneği bunu destekliyor.
- Görülen fiyat aralığı 59–499 Robux. Sabit faydalı geçişler (taşıma kapasitesi, hızlı araç, VIP) bu aralıkta kalmalı.
- Roblox'un tavsiyesi: önce tutunma, sonra gelir. Tutunma kanıtlanmadan yeni geçiş eklemeye gerek yok.

### 8.3 Önerilen sıra

1 ve 2 (ölçüm ve ilk 3 dakika) → 3 (yayın şartları) → 9 (fragman ve küçük resimler) → küçük ölçüm reklamı → 4 (üs ayrıştırma) ve 7 (mutasyon) → 8 (etkinlik) ve kodlar → 5 ve 6 (birlikte kurtarma, risk) → takas.

FIKIRLER.md'deki sıra (kodlar → mutasyon → etkinlik → takas → kaçırma) içerik eklemeye odaklıydı. Bu araştırmanın gösterdiği: içerikten önce ilk oturum ve ölçüm geliyor, kaçırma ise listeden çıkmalı.

---

## 9. Kaynakça

### Roblox resmi (Creator Hub, DevForum duyuruları, Newsroom)

- https://create.roblox.com/docs/en-us/discovery-faq.md (kendim okudum)
- https://create.roblox.com/docs/en-us/discovery.md
- https://create.roblox.com/docs/production/monetization/paid-random-items (kendim okudum)
- https://create.roblox.com/docs/reference/engine/classes/PolicyService
- https://create.roblox.com/docs/production/promotion/content-maturity
- https://create.roblox.com/docs/production/promotion/ads-manager
- https://create.roblox.com/docs/production/promotion/rewarded-video-ads
- https://create.roblox.com/docs/production/promotion/experience-events
- https://create.roblox.com/docs/production/monetization/developer-exchange
- https://create.roblox.com/docs/production/monetization/economics
- https://create.roblox.com/docs/en-us/production/monetization/engagement-based-payouts.md
- https://create.roblox.com/docs/creator-rewards
- https://create.roblox.com/docs/en-us/production/analytics/retention.md
- https://create.roblox.com/docs/en-us/production/analytics/engagement.md
- https://create.roblox.com/docs/en-us/production/analytics/monetization.md
- https://create.roblox.com/docs/production/game-design/liveops-planning
- https://create.roblox.com/docs/production/game-design/liveops-essentials
- https://create.roblox.com/docs/get-started/strategies
- https://devforum.roblox.com/t/roblox-kids-and-select-global-launch-upcoming-updates-to-eligibility-ads-manager-and-expedited-review/4685717 (kendim okudum)
- https://devforum.roblox.com/t/important-updates-unrated-experiences-and-changes-to-experience-pages/3899317
- https://devforum.roblox.com/t/age-check-requirement-to-chat-now-live-globally/4226101
- https://devforum.roblox.com/t/new-advertising-policies-standards/4527365
- https://devforum.roblox.com/t/rewarded-video-ads-are-now-available-to-all-ads-eligible-creators/4063278
- https://devforum.roblox.com/t/addressing-botted-followers-favorites-and-stats-across-the-platform/4801409
- https://devforum.roblox.com/t/ads-manager-updates-home-search-combined-new-benchmarks-and-sunsetting-the-classic-flow/4084863
- https://devforum.roblox.com/t/ads-for-creators-rdc-recap-and-what%E2%80%99s-next/3929106
- https://devforum.roblox.com/t/5-tips-from-roblox-staff-to-get-the-most-out-of-thumbnail-personalization/3471689
- https://devforum.roblox.com/t/boost-your-discovery-with-the-improved-recommended-for-you-algorithm-and-analytics-for-creators/3587441
- https://devforum.roblox.com/t/how-we-are-improving-home-this-year/4502571
- https://devforum.roblox.com/t/analytics-similar-experience-benchmarks-broader-access/2210285
- https://devforum.roblox.com/t/analytics-view-retention-by-acquisition-source-and-select-your-benchmark-set/4010157
- https://devforum.roblox.com/t/creator-spotlight-woozynate-makes-a-splash-with-fisch/3269481
- https://devforum.roblox.com/t/creator-spotlight-the-story-behind-99-nights-in-the-forest/4036940
- https://about.roblox.com/newsroom/2026/01/roblox-age-checks-required-to-chat
- https://about.roblox.com/newsroom/2026/04/roblox-fuels-high-fidelity-games-over-18-players-increases-qualifying-devex-rate-42
- https://about.roblox.com/newsroom/2026/09/global-impact-of-creation-on-roblox

### DevForum: tek geliştirici deneyimleri

- https://devforum.roblox.com/t/from-0-to-2000-players-in-4-weeks-fantasy-forest-launch-post-mortem/2044257
- https://devforum.roblox.com/t/spent-25k-robux-on-advertising-and-my-game-is-failing-looking-for-feedback-to-improve-it/4227343
- https://devforum.roblox.com/t/sponsored-ads-traffic-degrades-the-engagement-metrics-used-for-discovery-causing-paid-acquisition-to-harm-organic-ranking/4838351
- https://devforum.roblox.com/t/home-thumbnail-impressions-jumped-70x-after-changing-thumbnails-qualified-play-through-rate-fell-to-003/4935276
- https://devforum.roblox.com/t/boundaries-of-in-game-rewards/3051700
- https://devforum.roblox.com/t/the-issue-of-bribing-players-for-likes/4495969
- https://devforum.roblox.com/t/incorrect-devex-rate-percentage-update-85-claim-is-not-accurate-%F0%9F%A5%80%E2%98%A0%EF%B8%8F/3920224

### Analiz firmaları ve sektör yazıları

- https://www.gameanalytics.com/cn/reports/2025-roblox-report
- https://gamedevreports.substack.com/p/gameanalytics-key-roblox-and-roblox
- https://gamedevreports.substack.com/p/newzoo-roblox-as-a-platform-in-2025
- https://www.gameanalytics.com/blog/dead-rails-and-the-hit-makers-formula
- https://naavik.co/digest/robloxs-expensive-year-of-good-intentions/
- https://naavik.co/podcast/century-games-how-a-top-20-mobile-publisher-found-success-on-roblox/
- https://www.deconstructoroffun.com/blog/how-to-build-a-real-business-on-roblox-in-2026
- https://newsletter.gamediscover.co/p/what-grow-a-gardens-89-million-ccu
- https://www.maxpowergaming.co/post/the-million-player-curse-why-roblox-s-biggest-hits-struggle-to-last

### Haber ve röportaj

- https://www.pcgamesn.com/roblox/99-nights-in-the-forest-interview
- https://www.pcgamer.com/games/survival-crafting/with-a-peak-player-count-of-14-2-million-99-nights-in-the-forest-has-an-audience-other-multiplayer-games-would-kill-for-to-find-these-behemoth-playerbases-you-need-to-be-on-a-platform-like-roblox/
- https://www.pcgamer.com/games/a-brainrot-themed-roblox-game-is-taking-a-brainrot-themed-fortnite-game-to-court-for-being-a-copy/
- https://www.pocketgamer.biz/robloxs-steal-a-brainrot-becomes-first-game-to-surpass-25m-concurrent-players
- https://www.tubefilter.com/2025/07/14/indie-game-creators-are-making-millions-selling-their-roblox-worlds/
- https://www.tubefilter.com/2026/03/09/kreekcraft-has-spent-over-100000-making-a-roblox-game-whats-the-roi-for-developers/
- https://www.tubefilter.com/2026/01/30/roblox-steal-a-brainrot-movie-story-kitchen/
- https://www.bloomberg.com/news/articles/2026-03-24/roblox-s-hit-game-steal-a-brainrot-battles-its-many-imitators
- https://www.plagiarismtoday.com/2026/10/07/who-owns-this-brainrot-character/
- https://www.ggrecon.com/articles/roblox-daily-players-fall-q3-2026/
- https://finance.yahoo.com/technology/articles/roblox-blames-falling-player-numbers-104902706.html
- https://finance.yahoo.com/markets/stocks/articles/roblox-users-miss-estimates-despite-201714367.html
- https://www.gamespot.com/articles/a-roblox-game-about-adopting-critters-just-set-a-new-concurrent-player-record/1100-6490282/
- https://vice.com/en/article/how-these-developers-hope-to-build-a-100-person-game-studio-inside-roblox
- https://gamesbeat.com/voldex-acquires-roblox-sports-game-ultimate-football
- https://sportsday.dallasnews.com/business/technology/2025/07/12/roblox-game-buying-frenzy-is-turning-teens-into-millionaires
- https://roonby.com/2026/01/13/grow-a-garden-is-losing-players-is-it-finally-dead/
- https://otakukart.com/robloxs-steal-an-egg-reaches-6-billion-visits-and-14-2-million-peak-concurrent-players/
- https://studiokrew.com/blog/top-roblox-games-november-2026/
- https://www.karar.com/teknoloji-haberleri/roblox-yeniden-acildi-iddialarina-aciklama-2055064
- https://www.tamindir.com/haber/roblox-turkiye-erisime-acildi-mi_109980/
- https://www.milliyet.com.tr/teknoloji/oyun-haberleri/roblox-turkiyede-yeniden-erisime-acildi-680-gunluk-bekleyis-sona-erdi-7607846

### Ansiklopedi, wiki ve rehberler

- https://en.wikipedia.org/wiki/Grow_a_Garden
- https://en.wikipedia.org/wiki/Steal_a_Brainrot
- https://en.wikipedia.org/wiki/Adopt_Me!
- https://en.wikipedia.org/wiki/Brookhaven_RP
- https://en.wikipedia.org/wiki/List_of_Roblox_games
- https://fischipedia.org/wiki/Fisch
- https://allthings.how/steal-a-brainrot-roblox-efficient-stealing-events-and-rebirths
- https://beebom.com/steal-a-brainrot-rebirth-guide-levels-and-rewards/
- https://www.designer-daily.com/how-to-play-escape-tsunami-for-brainrots-a-beginners-guide-211326
- https://www.pockettactics.com/blox-fruits/update
- https://www.sportskeeda.com/roblox-news/everything-know-gamepasses-roblox-blox-fruits
- https://www.newscoolchronicle.org/news/the-rise-and-fall-and-rise-of-roblox-fisch (kaynaksız blog; düşük güven)

### Takip siteleri (rakamlar; güven sırasıyla)

- https://www.rolimons.com/game/79546208627805
- https://bloxodes.com/stats/reports/roblox-november-2026
- https://bloxodes.com/stats/games/dead-rails-7018190066
- https://rolearn.dev/trend-reports/roblox-market-report-2026-11/
- https://rolearn.dev/case-studies/brainrot-game-meme-culture-25m-ccu/
- https://bloxbunny.com/games/79546208627805/99-nights-in-the-forest
- https://bloxbunny.com/games/7018190066/dead-rails
- https://bloxbunny.com/games/16732694052/fisch
- https://rowatcher.com/games/994732206 (zayıf)
- https://rowatcher.com/games/3317771874 (zayıf)
- https://rowatcher.com/games/9363735110/escape-tsunami-for-brainrots (zayıf)
- https://rowatcher.com/games/7436755782/grow-a-garden/dying (zayıf)
- https://rowatcher.com/news/inside-big-games-how-pet-simulator-became-a-100m-roblox-empire (zayıf)
- https://rowatcher.com/news/the-simulation-takeover-why-casual-sims-rule-roblox-in-2026 (zayıf)
- https://rowatcher.com/news/is-the-brainrot-trend-dying-what-ccu-data-from-three-top-games-reveals (zayıf)

### Bu araştırmada açılamayan ya da bulunamayanlar

- Roblox Topluluk Standartları ve Kullanım Şartları sayfaları (erişim hatası). Beğeni karşılığı ödül, çalma ve kopya kurallarının resmi metni bu yüzden doğrulanamadı.
- Bu oyunlara özel Naavik, Bloomberg ve Polygon yazılarının tam metni; RDC konuşmaları.
- Oyunların çoğu için "ilk 5 dakika" ayrıntısı ve güncel Game Pass fiyat listeleri. Bunun en sağlam yolu oyunları 10'ar dakika bizzat oynayıp not almak; bu araştırmada yapılmadı.
- Dress to Impress, DOORS ve 2026'nın yeni oyunlarının (Steal an Egg, Throw Food For Animals) ayrıntılı incelemesi.
