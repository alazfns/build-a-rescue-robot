# Codex çalışma kuralları • Mars tasarım paketi

Bu belge gelecek uygulama için önerilen çalışma düzenidir. Mevcut depo kökündeki AGENTS.md, sahiplik tablosu ve günlük korunur. Bu dizinin tek başına bulunması uygulama, yayın, satın alma veya şema geçişi talimatı vermez.

## İşe giriş

- [PLAN](PLAN.md), [mimari](TECHNICAL_ARCHITECTURE.md), [testler](TESTING.md), depodaki GUNLUK, DEVIR ve güncel görev paylaşımını oku. Uygulama işinde branch, çalışma ağacı ve güncel master farkını incele. Yerel değişiklik ve eşzamanlı çalışmaları koru.
- Tasarım belgeleri 1528a37 tabanına göre hazırlandı. Yeni kaynak farklıysa dosya ve işlev adlarını tekrar doğrula. Mevcut özellikleri yeniden kurmadan önce çalışan akışı ölç.
- Ortak kök kurallarında sistem, ekonomi ve sunucu Claude'a, çevre ve görsel Codex'e, gerçek varlık, Robux kimliği ve yayın Alaz'a ayrılmış. Yeni görev dağılımını kullanıcı ve proje sorumlusunun güncel talimatıyla uzlaştır. Aynı dosyadaki eşzamanlı işleri günlüğe yaz. Özellikle BaseService T4 durumunu kontrol et.
- Sıradaki bağımlılıkları tamamlanmış tek görevi seç. Başlamadan başarı kriterini ve geri dönüş yolunu yaz. Yetki kapsamı içinde bağımsız kalan işleri sürdür.

## Uygulama

- Kaynak src altında. Kalıcı değişiklikleri Studio'nun geçici sahnesinde bırakma. Luau kullan, projenin mevcut Lua 5.1 sözdizimi uyumluluğunu koru. Yeni çözüm yazmadan Config, Strings, model üreticileri, güvenlik ve test yardımcılarını ara.
- Tek ekonomik kaynak, tamsayı hesap, sabit ve çevrilmeyen katalog kimliği. Metinler TR/EN. Tüm yeni ücret ve eşikler [ekonomi](ECONOMY.md) ile uyumlu. Rastgeleliği testte sabit tohumla üret. Canlı çekim sunucuda. Ücretli şans, süreyle alan açma ve tekrarlı AFK gücü yok.
- Sunucu, sahiplik, envanter, para, rota ve satın alma kararlarında yetkilidir. İstemci yalnız niyet gönderir. Her mutasyonda tip, sınır, izin, hız ve tek işlem denetimi. RRDebug yalnız Studio. Canlı kayıtlarda deney yapma. Kimlik, erişim bilgisi veya oyuncu verisini dokümana koyma.
- Kayıt sürümünü kök sorumlusuyla planlanmış köprü, yedek ve tekrar giriş testleri olmadan artırma. Sürüm geri alımında eski yazıcıyla yeni profili ezme. Kalıcı satın alma, koleksiyon ve görev alacağı kaybı yayın engelidir.
- Eski MissionService, tezgâh ve süre ödüllerini özellik anahtarlarıyla ayır. Yeni ve eski ekonomi aynı kurtarmayı ödeyemez. Kullanılmayan kaynakları doğrulanmış geçişten sonra ayrı değişiklikte temizle.
- Sınırlı istemci çizimi, streaming ve yaşam döngüsü temizliği zorunlu. Cihaz seçeneği oynanış bilgisini saklamaz. Dış varlıklarda izin ve kaynağı varliklar.md'ye işle. Kimlik uydurma. Yeni bağımlılığın lisansını ve gerekliliğini doğrula.

## Doğrulama ve teslim

1. Kaynak değiştiyse projenin `python tools/build_rbxlx.py` derlemesini, birim testlerini ve tek Studio penceresinde etkilenen akışı çalıştır. Projenin yürürlükteki derlenmiş dosya kuralını izle. Salt belge ve hesap değişikliğini Studio'da çalışmış gibi sunma.
2. [Test numaralarını](TESTING.md), gözlenen ve beklenen değerleri, cihazı, sürümü ve kalan riski kaydet. Bekleyen işi açık tut. Tek oyunculu ölçümü çok oyunculu sonuç olarak yazma.
3. Her doğrulanmış görevden sonra depodaki GUNLUK.md üstüne tarih, görev, değişen dosyalar, önce ve sonra, denenen ve denenmeyenler, geri dönüş ve kanıt bağlantısı ekle. [Plan](PLAN.md) kutusunu ancak kabul kanıtı varsa işaretle.
4. Git işlemlerinde geçerli proje düzenini ve kullanıcının kapsamını izle. İlgisiz dosya ekleme. Ortak geçmişi zorla değiştirme. Ürün tanımlama, yayımlama ve canlı veri geçişi ayrı operasyonlardır.

Paketin kanıt klasörü araştırma verisidir. Oyun paketine, istemciye veya canlı analitik hattına kopyalanmaz.
