# T3 performans ölçümü · 12 Aralık 2026

T2 günlüğündeki 24 FPS bu karşılaştırmada tekrarlanmadı. Sabit kamerada v1.1 ve etiket değişikliği öncesi HEAD tekrar ölçümlerinde yaklaşık 60 FPS verdi. HEAD'in ilk örneğinde p95 20,49 ms ve en uzun kare 159,22 ms idi. İkinci örnekte p95 17,98 ms'ye, en uzun kare 18,77 ms'ye indi. Bu sonuçlar aynı garaj açısında kalıcı bir düşüş göstermiyor ve T2'deki 24 FPS için ölçüm koşullarını daha olası kılıyor. T2 günlüğünde birden fazla Studio oturumu açıktı. O koşullar yeniden kurulmadığı için kesin neden ayrıştırılamadı.

## Yöntem

- Sürümler geçici klasörlere çıkarılıp kendi `python tools/build_rbxlx.py` komutlarıyla derlendi. T1 ve T2'nin toplam etkisini önceki oyun güncellemelerinden ayırmak için T1 öncesi `35b7f2a` da ölçüldü. Ölçümler T3 kaynak değişikliğinden önce alındı.
- Ryzen 5 5600 ve RTX 2060 SUPER. Aynı Studio test penceresinde tek oyunculu Play kullanıldı. Önceden açık olan mekânın penceresi ölçümler boyunca küçültülmüş Edit modundaydı. Studio ve istemci grafik kalitesi Otomatikti. Ölçüm sonunda tüm sürümlerde gölgeler açıktı. Bloom, v1.1'de bulunmuyordu, diğer iki sürümde açıktı.
- Kamera garajın içinde, spawn'ın gerisinde `(5, 7, -20)` konumunda ve eğitim alanına doğru `(0, 9, 72)` noktasına bakıyordu. Her örnekte 70° dikey görüş alanı ve 1452 × 804 görünüm kullanıldı. Oyuncu spawn'da kaldı.
- Kamera sabitlendikten 10 saniye sonra istemcide ardışık 300 `RunService.RenderStepped` kare süresi alındı. Örnekler sırasında ekran yakalanmadı. Medyan sıralı 150. ve 151. karenin ortalaması, p95 sıralı 285. kare, ortalama FPS ise 300 / toplam saniye.

## Kare süresi

| Sürüm ve örnek | Kare | Medyan (ms) | p95 (ms) | En uzun kare (ms) | Ort. FPS |
| --- | ---: | ---: | ---: | ---: | ---: |
| v1.1 `dd42435`, yeni Play | 300 | 16,69 | 17,63 | 18,71 | 60,0 |
| v1.1 `dd42435`, ısınmış Play | 300 | 16,66 | 18,03 | 18,80 | 60,0 |
| T1 öncesi `35b7f2a`, yeni Play | 300 | 16,68 | 17,89 | 18,55 | 60,0 |
| HEAD `fe75f56`, yeni Play | 300 | 16,54 | 20,49 | 159,22 | 54,0 |
| HEAD `fe75f56`, aynı Play'de tekrar | 300 | 16,69 | 17,98 | 18,77 | 60,0 |

v1.1'de kameranın Studio tarafından sıfırlandığı ilk deneme tabloya alınmadı. Tabloya giren tüm örneklerde kamera konumu ve yönü doğrulandı. Bu sabit açıdaki kısa masaüstü örnekleri, telefon performansı veya farklı açılardaki kare süresi hakkında sonuç vermiyor.

## Workspace sayımları

Play sırasında sunucuda tüm alt öğeler tarandı. Workspace toplamına oyuncu modeli ve Roblox'un `BasePart` olarak saydığı Terrain dahildir. Klasör satırındaki **—** klasörün sürümde bulunmadığını gösterir.

| Metrik | v1.1 `dd42435` | T1 öncesi `35b7f2a` | HEAD `fe75f56` | HEAD − v1.1 |
| --- | ---: | ---: | ---: | ---: |
| Workspace BasePart | 131 | 540 | 774 | +643 |
| Hub BasePart | 95 | 182 | 416 | +321 |
| Leaderboards BasePart | — | 25 | 25 | +25 |
| Bases BasePart | — | 297 | 297 | +297 |
| Workspace ParticleEmitter | 0 | 0 | 0 | 0 |
| Workspace PointLight | 3 | 3 | 3 | 0 |
| Workspace SurfaceLight | 0 | 2 | 2 | +2 |

Sayılmış tüm ışıklar Hub'da. İki SurfaceLight garajın `TaskLight` parçalarında ve T1 öncesi sürümde de var.

## En çok parça eklenen üç yer

v1.1 → HEAD karşılaştırması:

1. `Workspace.Bases` · **+297**. Sekiz üs arsası ve alt öğeleri T1 öncesi sürümde zaten var.
2. `Workspace.Hub` güç tezgâhları · **+130**. Altı `PowerBench` modelinde 126 parça, sıranın zemini, tabelası ve iki tabela ayağında 4 parça var. T1 öncesine göre altı modele 60 parça eklendi.
3. `Workspace.Hub.GarageBrickDecor` · **+106**. T2'nin garaj zemini, duvar tuğlaları ve oyuncak tuğlaları.

T1 öncesine göre HEAD'deki 234 parçanın tamamı Hub'da. En büyük üç artış garaj tuğla dekoru (**+106**), güç tezgâhı modelleri (**+60**) ve eğitim alanı (**+54**, istasyonlarda 48 ve zeminde 6). Diğer 14 parça garaj tabelasının süsleri. Bu aralıkta sayılmış ışık ve parçacık yayıcı sayısı değişmedi.
