-- Strings: oyun içi metinler. Ana dil İngilizce, ikinci dil Türkçe.
-- Sunucu yalnız anahtar gönderir, metni istemci oyuncunun diline göre seçer.

local Strings = {}

local T = {
	en = {
		cash = "Cash", level = "LV", rescued = "Rescued",
		garage = "GARAGE", missions = "MISSIONS", ranks = "RANKS",
		close = "X", ok = "OK",
		equip = "EQUIP", equipped = "EQUIPPED", buy = "BUY",
		start = "START", replay = "PLAY AGAIN", locked = "LOCKED",
		unlock_req = "Complete %s to unlock",
		robots = "Robots", reward = "Per robot", bonus = "Bonus", best = "Best",
		speed = "Speed", range = "Range", capacity = "Capacity", duration = "Battery",
		ground = "Ground", rubble = "Rubble", water = "Water", rubble_slow = "rubble slowdown", free = "FREE",
		Drive = "Drive", Motor = "Motor", Tool = "Tool", Battery = "Battery", Utility = "Utility",
		mission_hint = "Find the SOS robots, press E to rescue, bring them to the green SAFE ZONE!",
		battery = "BATTERY", carrying = "Carrying", earned = "Earned",
		return_garage = "RETURN TO GARAGE",
		global_board = "GLOBAL - Most robots rescued",
		server_board = "SERVER ONLY - global ranking unavailable",
		loading = "Loading...",
		empty_board = "No entries yet",
		-- bildirimler
		bought = "Bought %s!",
		equipped_toast = "%s equipped",
		not_enough_cash = "Not enough cash",
		already_owned = "You already own this",
		not_owned = "Buy this part first",
		cant_in_mission = "Return to the garage first",
		already_in_mission = "You are already on a mission",
		mission_locked = "This mission is locked",
		no_character = "Your robot is not ready yet",
		pickup = "Robot picked up! Bring it to the SAFE ZONE",
		full = "Capacity full! Deliver first",
		too_far = "Too far away",
		delivered = "+$%d  Robot saved!",
		nothing_to_deliver = "You are not carrying any robot",
		mission_started = "%s started!",
		save_disabled = "Saving is unavailable right now. Progress will not be saved.",
		data_locked = "Your data is open in another server. Please rejoin in a minute.",
		slow_down = "Too many requests",
		-- görev sonu
		end_complete = "MISSION COMPLETE!",
		end_battery = "BATTERY DEPLETED",
		end_returned = "RETURNED TO GARAGE",
		end_lost = "ROBOT LOST",
		end_earned = "Earned this run: $%d",
		end_bonus = "Completion bonus: $%d",
		end_unlocked = "New mission unlocked: %s",
		end_keep = "Cash from delivered robots is yours to keep.",
	},
	tr = {
		cash = "Para", level = "SV", rescued = "Kurtarılan",
		garage = "GARAJ", missions = "GÖREVLER", ranks = "SIRALAMA",
		close = "X", ok = "TAMAM",
		equip = "TAK", equipped = "TAKILI", buy = "SATIN AL",
		start = "BAŞLA", replay = "TEKRAR OYNA", locked = "KİLİTLİ",
		unlock_req = "Açmak için %s görevini bitir",
		robots = "Robot", reward = "Robot başı", bonus = "Bonus", best = "En iyi süre",
		speed = "Hız", range = "Menzil", capacity = "Kapasite", duration = "Batarya",
		ground = "Zemin", rubble = "Enkaz", water = "Su", rubble_slow = "enkaz yavaşlaması", free = "ÜCRETSİZ",
		Drive = "Sürüş", Motor = "Motor", Tool = "Alet", Battery = "Batarya", Utility = "Yardımcı",
		mission_hint = "SOS veren robotları bul, E ile kurtar, yeşil GÜVENLİ BÖLGE'ye getir!",
		battery = "BATARYA", carrying = "Taşınan", earned = "Kazanç",
		return_garage = "GARAJA DÖN",
		global_board = "GLOBAL - En çok robot kurtaranlar",
		server_board = "SADECE SUNUCU - global sıralama şu an yok",
		loading = "Yükleniyor...",
		empty_board = "Henüz kayıt yok",
		bought = "%s satın alındı!",
		equipped_toast = "%s takıldı",
		not_enough_cash = "Paran yetmiyor",
		already_owned = "Bu parça zaten sende",
		not_owned = "Önce bu parçayı satın al",
		cant_in_mission = "Önce garaja dön",
		already_in_mission = "Zaten bir görevdesin",
		mission_locked = "Bu görev kilitli",
		no_character = "Robotun henüz hazır değil",
		pickup = "Robot alındı! GÜVENLİ BÖLGE'ye götür",
		full = "Kapasite dolu! Önce teslim et",
		too_far = "Çok uzaktasın",
		delivered = "+$%d  Robot kurtarıldı!",
		nothing_to_deliver = "Taşıdığın robot yok",
		mission_started = "%s başladı!",
		save_disabled = "Kayıt şu an çalışmıyor. İlerleme kaydedilmeyecek.",
		data_locked = "Verin başka bir sunucuda açık. Bir dakika sonra tekrar gir.",
		slow_down = "Çok hızlı istek gönderiyorsun",
		end_complete = "GÖREV TAMAMLANDI!",
		end_battery = "BATARYA BİTTİ",
		end_returned = "GARAJA DÖNÜLDÜ",
		end_lost = "ROBOT KAYBEDİLDİ",
		end_earned = "Bu turda kazanç: $%d",
		end_bonus = "Tamamlama bonusu: $%d",
		end_unlocked = "Yeni görev açıldı: %s",
		end_keep = "Teslim ettiğin robotların parası sende kalır.",
	},
}

function Strings.Get(lang, key, ...)
	local tbl = T[lang] or T.en
	local s = tbl[key] or T.en[key] or key
	if select("#", ...) > 0 then
		local ok, out = pcall(string.format, s, ...)
		if ok then
			return out
		end
	end
	return s
end

return Strings
