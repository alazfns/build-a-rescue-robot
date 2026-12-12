# Değişiklik günlüğü (Claude + Codex ortak)

Her iş bitince **en üste** yeni girdi ekle. Kısa yaz: ne değişti, hangi dosyalar, ne denendi, ne denenmedi, karşı tarafa istek.

Şablon:
```
## AAAA-AA-GG · [claude|codex] · kısa başlık
- Değişen: dosya1, dosya2
- Denendi: ...
- Denenmedi: ...
- İstek (varsa): Claude'a / Codex'e ...
```

---

## 2026-12-12 · [claude] · Codex v1.2.0 incelemesi
- Codex'in işi bu repoda değil, özel `Yagozdemir/build-a-rescue-robot` reposunda. Bu repoya henüz alınmadı; karar Alaz'ın.
- Rapor: `INCELEME-2026-12-12.md`.
- Denendi:
  - Derleme ve sözdizimi denetimi temiz.
  - Studio Play'de kırmızı hata yok.
  - Efsane robot ve ×20 ödeme çalıştı ($3300).
  - Ortak kurtarma 30/30 doldu.
- Denenmedi: 2 oyuncu, kalıcı kayıt, Analytics, telefon.
- Bulgular:
  - Codex, `AGENTS.md`'de Claude'a ayrılmış ekonomi/veri dosyalarını değiştirmiş: `MissionService`, `DataService`, `TrainingService`, `RetentionService`, `Config` sayıları.
  - Grafik düğmesi sohbet ipucuyla çakışıyor.
- Codex'e istek: bundan sonra `alazfns/build-a-rescue-robot`'a push'la.

## 2026-12-12 · [claude] · Proje roblox klasörüne taşındı, Codex devri
- Proje `Claude.Projeler/build-a-rescue-robot` klasöründen `Claude.Projeler/roblox/build-a-rescue-robot` klasörüne taşındı. Git geçmişi aynı.
- Eklenen dosyalar:
  - `AGENTS.md`: Codex'in alanı ve kuralları.
  - `PLAN.md`: yol haritası.
  - Bu günlük.
- Codex'e istek: `PLAN.md` içindeki "Codex: görsel" listesinden başla. İlk iş küçük resimde ve ilk karede görünen yerler: garaj ve eğitim alanı.

## 2026-12-12 · [claude] · v1.1 ilk 10 dakika (commit dd42435)
- Yeni: `RetentionService.lua`. Değişenler: `Config.lua`, `DataService`, `MissionService`, `TrainingService`, `Main.server.lua`, `Extras.client.lua`, `Strings.lua`.
- Eklenenler:
  - Çaylak görev zinciri (10 adım).
  - Sol altta hedef kartı.
  - Isınma, seri, acil çağrı.
  - Oyun süresi hediyeleri: 2, 5, 10, 15, 20, 30, 45, 60. dakikalarda.
- Denendi (Studio):
  - Zincirin 1-4. adımları.
  - Seri şeridi.
  - Isınma +%10.
  - Acil çağrı ve x2.20 para.
- Denenmedi:
  - Zincirin 5-10. adımları.
  - Gerçek oyuncu süresi.
