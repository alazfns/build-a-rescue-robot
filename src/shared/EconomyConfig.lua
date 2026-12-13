-- Mars sayısal sözleşmesi. Hesaplar profil ve eski Config üzerinde değişiklik yapmaz.
local E = {
	StartingCash = 350, RescueXp = 10, MaxRebirth = 30,
	CashLimit = 60000, ProductionCredit = 12, OfflineRate = 0,
	InitialSlots = 4, MaxProductionSlots = 8, MaxSlots = 16,
	SlotPrices = {700,1200,2200,3500}, SlotRebirths = {1,3,6,9},
	UpgradePrices = {200,600,1500}, UpgradeRebirths = {0,1,3},
	UpgradeRescues = 4, UpgradePercent = {2,4,6},
	Daily = {[5]={Cash=100,Xp=15},[15]={Cash=180,Xp=25}},
	Weekly = {[100]={Cash=600,Xp=100}},
	Tanks = {
		starter={Price=0,Rebirths=0}, scout={Price=900,Rebirths=0,Rescues=14},
		heavy={Price=1800,Rebirths=1}, rescue={Price=2400,Rebirths=2},
		military={Price=3600,Rebirths=3}, cyber={Price=5000,Rebirths=6},
		plasma={Price=7500,Rebirths=9}, titan={Price=10000,Rebirths=12},
		omega={Price=14000,Rebirths=15}, legendary={Price=0,Rebirths=18,LegacyAccess=true},
	},
}

function E.Percent(r)
	return 100 + 5 * math.clamp(r, 0, E.MaxRebirth)
end

function E.Payout(base, r)
	return math.floor(base * E.Percent(r) / 100)
end

function E.LevelFromXp(xp)
	return 1 + math.floor((math.sqrt(4900 + 40 * math.max(0, xp)) - 70) / 20)
end

function E.XpAtLevel(level)
	local n = level - 1
	return 10 * n * n + 70 * n
end

-- Yalnız yeni kazancı böl, miras bakiyesini düşürme.
function E.Credit(cash, amount)
	assert(amount >= 0 and amount == math.floor(amount))
	local gold = math.min(amount, math.max(0, E.CashLimit - cash))
	return cash + gold, amount - gold
end

-- Kesirleri tahsile kadar yüzde bir Gold cinsinde tut.
function E.ProductionCents(rateCents, seconds, remainingCents)
	return math.min(rateCents * seconds, remainingCents, E.ProductionCredit * 100)
end

return E
