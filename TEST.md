# Test listesi (Studio'da F5 ile)

İşaretli olanlar 12 Aralık 2026'da Studio'da denendi.

## Garaj
- [x] Oyun açılınca robot görünür, para 350, seviye 1
- [x] Studio'da "kayıt çalışmıyor" uyarısı çıkar (API kapalıyken beklenen davranış)
- [x] Garaj > Yardımcı > Impact Shield satın al: para 350 → 0, buton TAK olur
- [x] TAK: kart yeşil çerçeve, TAKILI olur
- [ ] Parası yetmeyen parçayı almaya çalış: "Paran yetmiyor" uyarısı, para değişmez
- [ ] Her sürüş/motor/alet parçasında robot görünüşü değişiyor mu

## Rubble Run
- [x] Görevler > Başla: oyuncu kendi alanına ışınlanır, HUD ve batarya sayacı çalışır
- [x] Enkazda yavaşlama
- [x] SOS robotunun yanında "Rescue" (E) çıkar, robot üste biner, Taşınan 1/1
- [x] Güvenli bölgede "Deliver" (E): +$150, Kurtarılan +1
- [x] Garaja dön: görev sonu penceresi, garaja ışınlanma
- [ ] 3 robotun hepsini teslim et: +$200 bonus, FLOOD ZONE açılır
- [ ] Batarya bitince: "BATARYA BİTTİ", teslim edilen para kalır
- [ ] Kapasite doluyken ikinci robotu almaya çalış: "Kapasite dolu"

## Flood Zone
- [ ] Rubble Run bitince kilit açılıyor mu
- [ ] Tekerlekle suda belirgin yavaşlama, Amphibious Floats ile normal hız
- [ ] 4 robot + $320 bonus

## Kayıt ve sıralama (oyun yayınlandıktan sonra)
- [ ] Studio API erişimini aç, para kazan, çık, gir: para duruyor mu
- [ ] Sıralama sekmesi "GLOBAL" başlığıyla doluyor mu
- [ ] İki sunucuda aynı anda girince ikincisi "verin başka sunucuda açık" diyor mu

## Mobil ve çok oyunculu
- [ ] Studio > Test > Cihaz: telefon görünümünde düğmeler okunuyor ve basılıyor mu
- [ ] Test > Sunucu + 2 oyuncu: herkes kendi alanına gidiyor mu, alanlar karışmıyor mu
