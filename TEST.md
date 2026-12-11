# Test listesi (Studio'da F5 ile)

İşaretli olanlar 12 Aralık 2026'da Studio'da denendi. Rubble Run tamamlama ve Flood Zone testlerinde
robotlar arası geçiş için komut satırından ışınlama kullanıldı; kurtarma ve teslim gerçek E tuşuyla yapıldı.
Ölçülen hızlar: tekerlekle suda 8.1 (18 x 0.45), yüzdürücüyle suda 18.

## Garaj
- [x] Oyun açılınca robot görünür, para 350, seviye 1
- [x] Studio'da "kayıt çalışmıyor" uyarısı çıkar (API kapalıyken beklenen davranış)
- [x] Garaj > Yardımcı > Impact Shield satın al: para 350 → 0, buton TAK olur
- [x] TAK: kart yeşil çerçeve, TAKILI olur
- [x] Parası yetmeyen parçayı almaya çalış: "Paran yetmiyor" uyarısı, para değişmez
- [ ] Her sürüş/motor/alet parçasında robot görünüşü değişiyor mu

## Rubble Run
- [x] Görevler > Başla: oyuncu kendi alanına ışınlanır, HUD ve batarya sayacı çalışır
- [x] Enkazda yavaşlama
- [x] SOS robotunun yanında "Rescue" (E) çıkar, robot üste biner, Taşınan 1/1
- [x] Güvenli bölgede "Deliver" (E): +$150, Kurtarılan +1
- [x] Garaja dön: görev sonu penceresi, garaja ışınlanma
- [x] 3 robotun hepsini teslim et: +$200 bonus, FLOOD ZONE açılır
- [x] Batarya bitince: "BATARYA BİTTİ", teslim edilen para kalır
- [x] Kapasite doluyken ikinci robotu almaya çalış: "Kapasite dolu"

## Flood Zone
- [x] Rubble Run bitince kilit açılıyor mu
- [x] Tekerlekle suda belirgin yavaşlama, Amphibious Floats ile normal hız
- [ ] 4 robot + $320 bonus

## Kayıt ve sıralama (oyun yayınlandıktan sonra)
- [ ] Studio API erişimini aç, para kazan, çık, gir: para duruyor mu
- [ ] Sıralama sekmesi "GLOBAL" başlığıyla doluyor mu
- [ ] İki sunucuda aynı anda girince ikincisi "verin başka sunucuda açık" diyor mu

## Mobil ve çok oyunculu
- [ ] Studio > Test > Cihaz: telefon görünümünde düğmeler okunuyor ve basılıyor mu
- [ ] Test > Sunucu + 2 oyuncu: herkes kendi alanına gidiyor mu, alanlar karışmıyor mu
