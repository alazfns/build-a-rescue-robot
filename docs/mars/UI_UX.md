# Arayüz • yola bakarken tek karar

**13 Aralık 2026 · [Pazar](MARKET_RESEARCH.md) · [Testler](TESTING.md)**

## Mevcut ekranın incelemesi

[Garaj referansı](https://github.com/alazfns/build-a-rescue-robot/blob/1528a37ba4c49db9f6a14673dd0927e68bc3153b/gorseller/test-T3-garajdan-disari-sonra.png) turuncu tankı, mavi garajı ve beş büyük skor panosunu aynı bakışta gösteriyor. İstasyon başlıkları üst üste yaklaşıyor. Bazı tabelalarda “burada kal” dili var. Bu karede tam HUD görünmediği için HUD hakkındaki bulgular kaynak incelemesinden. Main ve Progress 1280×720 referansla benzer UIScale hesaplıyor. 390 piksel genişlikte 820 sınırı ölçeği yaklaşık 0,476'ya kadar düşürebilir. Extras ayrı panel yönetiyor. Graphics'in 132×26 düğmesi dokunma için küçük. Progress içindeki ViewportFrame önizlemesi ve yerelleştirme altyapısı değerli.

İlk karede giriş pistini açık bırak, tek sinyali biraz merkezin sağına koy. Panoları üs meydanına taşı. Uzak tabelada tek simge, yaklaştıkça başlık ve eylem. [Adopt Me!](https://www.playadopt.me/news/profiles) favori sunumu, [Fisch](https://fisch.wiki/wiki/bestiary/) tür günlüğü, [BIG Games](https://www.biggames.io/post/pet-simulator-99-update-99) katlanabilir envanter örnekleri bu seçimleri besliyor. İlgili sayfalar 13 Aralık 2026'da incelendi.

## Yerleşim taslakları

**Telefon, yatay • 844 × 390 örnek.** Köşeler fiziksel güvenli alanın içinden başlar. Üstteki Roblox kontrolleri için ayırılan alana düğme koyma.

```text
╭─────────────────────────────────────────────────────────╮
│    1.354 G   Sv 3 ▰▰▱          Kanyon   2/3      ☰      │
│    İlk vardiya  3/5                                    │
│                              ◇ SOS                     │
│                                82 stud                 │
│                        [tank]                          │
│    (hareket)                            [Kancala]      │
│              [Üs]  [Kitap]                     (zıpla) │
╰─────────────────────────────────────────────────────────╯
```

Mesafeyi stud cinsinden göster. Zıplama kullanılamıyorsa yerini sistem kontrollerine bırak. İlk kullanımda sadece ilgili eylemler görünür.

**Tablet ve masaüstü • geniş panel.** Aynı gezinme sırası, boşluğa göre sağda ayrıntı.

```text
  KİTAP  15/21          [Mars ▾]    [Bulunanlar]   [Kapat]
  ──────────────────────────────────────────────────────
  [Cıvata ×8] [Paslı ×6] [Ayaz ×1]    ╭─ Ayaz ─────────╮
  [Atlas  ×1] [   ?   ] [   ?   ]    │   3B görünüm   │
  [       yeniden kullanılan satır]    │ Epic • 0,08/sn │
                                      │ Kanyon • yeni  │
  3 favori      [Düzenle]             ╰─ [Yerleştir] ──╯
```

Telefon dikeyde tek sütun ve aşağıdan açılan ayrıntı kartı. Döndürmede filtre, seçim ve kaydırma konumu saklanır.

## Ekran sözleşmeleri

| Yüzey | Bilgi ve birincil işlem | Hata, boş durum ve geri dönüş |
|---|---|---|
| Ana HUD | Gold, küçük XP, tek rota, yakında tek eylem. Menüde diğerleri | Veri yüklenirken geçici işaret. Doğrulanmamış para gösterme |
| Seviye | 5 → 6, bu seviyedeki XP ve sıradaki ödül | Ayrıntı açılınca toplam XP ayrı. R ile karışmaz |
| Keşif | İsim, şekilli sınıf, +Gold, ilk kayıt, üste gönder | İptal edildiğinde sürüş açık kalır. Kuyrukta tekrar bildirim yok |
| Envanter | Tür başına yığın, mevcut/yerleşik, gelir ve filtre | Fiziksel kopya yoksa “Arşiv çizimi”. Yerleştirme kapalı |
| Robot kitabı | Yerel yüzde, üç favori, eksik siluet, sınıf olasılığı | Harita üstünde o anki sonuca dair ipucu yok |
| Üs | Yerleştir, değiştir, çıkar. Hız, kalan üretim hakkı ve kasa | Doluyken değişim farkı. Misafir için sadece görüntüle ve dön |
| Görev | Günlük, haftalık, başarı, dünya. Hedef ve tek takip | Otomatik ödemede makbuz satırı. Süre bittiğinde yeni dönemi getir |
| Rebirth | Önce ve sonra, ücret, puan, kaybolan ve kalan listesi | Eksik işarete yol göster. Onay beklerken çift basmayı engelle |
| Gezegen | Son güvenli yer, yerel içerik, R ve tek kalkış bedeli | Açılmamış dünyada “Hazırlanıyor”. Geçiş hatasında ücret tekrarı yok |
| Tank garajı | Dönüş, tutuş, boyut önizlemesi ve deneme | Altı statta gerçek toplam tavanı göster. Eski görünümü geri al |
| Kozmetik | Kategori, elde etme, görünüm, ücretsiz filtre | Sahipsen “Tak”. Kapalı ürün önizleme olarak etiketli |
| Robux | Sabit paket listesi, kalıcılık, sahiplik ve platform fiyatı | Fiyat veya profil yoksa alım yok. İptalde aynı filtreye dön |
| Günlük | Damga, 7 farklı gün, sonraki hatıra | Eksik gün cezası yok. İlk girişte sahayı kaplamaz |
| Ayarlar | Otomatik, performans, ayrıntı, hareket, ses, yazı, renk ipucu, ziyaret | Önizle, uygula, varsayılana dön. Hızlı erişim menüde |

## Tasarım ve erişilebilirlik bütçesi

- Koyu lacivert panel #122032, beyaz metin #F4F7FA, amber ana eylem #FFC563 üzerinde lacivert, sinyal #64E1E2. Okunurluk hedefi normal metinde en az 4,5:1. Yazı zemini opak. Renk tek bilgi kanalı olamaz. Türkçe karakterler ve uzun İngilizce metin için iki satır yer bırak.
- Güvenli genişlik 600'ün altında veya yükseklik 480'in altındaysa küçük düzen. 600–1.023 tablette iki sütun, 1.024+ masaüstünde sabit genişlikli ayrıntı paneli. Sınır içine sığmayan metin kayar veya alt satıra geçer. Ölçekten sonra dokunma hedefi en az 48×48 ve aralık 8 piksel. Ana metin en az 16, ikincil 14 piksel. Bu sayılar proje hedefi. [Roblox yerleşim](https://create.roblox.com/docs/ui/position-and-size) ve [güvenli alanlar](https://create.roblox.com/docs/reference/engine/enums/ScreenInsets).
- Dokunmatik, fare ve klavye arasında açık ekranı kapatmadan geç. E eylem, B üs, K kitap. Metin girişi varken kısayol yok. Kumandada görünür odak ve geri düğmesi. Platforma ayrılan düğmeleri sahiplenme. Tek modal açık, geri önce alt kartı kapatır. Etkileşim kısayolu asla satın alma açmaz.
- Izgarada 12–24 geri dönüştürülen kart, tek canlı 3B önizleme. Üç bildirimden fazlası özetlenir. Keşif kartı sıraya alınsa da ödül sunucuda anında işler. Azaltılmış hareket kamera sarsıntısı, parıltı ve hızlı yakınlaştırmayı kapatır. Performans modunda aynı işaret ve sınıf metni kalır.
- Kayıt kapalıysa görünür “Bu denemede ilerleme kaydedilmiyor” şeridi. Yeniden bağlanma ve çıkış yolu sunulur. Veri beklenirken sıfır envanterle satın alma yapılamaz. Sağlıklı dönüşte son rota ve son üç buluntunun tek satırlık özeti gösterilir.
