-- Strings_Test: metin tablolarının sözleşmesi (Strings.lua + StringsMajor.lua).
-- Türkçe oyuncu İngilizce metin görmesin; çeviride %d/%s sayısı ve sırası aynı kalsın
-- (yoksa string.format pcall'a düşer ve oyuncu ham şablonu görür).
return function(t)
	local Shared = game:GetService("ReplicatedStorage").Shared
	local Strings = require(Shared.Strings)
	local Config = require(Shared.Config)
	local expect = t.expect
	local T = Strings._tables

	local function specs(s)
		local out = {}
		-- %% kaçışını at, sonra biçim belirteçlerini sırayla topla.
		-- Boşluk bayrağı ("% s") sayılmaz: "+4% speed" gibi argümansız metinler yanlış alarm veriyordu.
		s = string.gsub(s, "%%%%", "")
		for spec in string.gmatch(s, "%%[%-%+#0]*%d*%.?%d*([diouxXeEfgGqsc])") do
			local norm = spec
			if spec == "i" or spec == "u" then
				norm = "d"
			end
			table.insert(out, norm)
		end
		return table.concat(out, ",")
	end

	-- Her İngilizce anahtarın Türkçesi var.
	t.test("every en key has a tr translation", function()
		local missing = {}
		for k in pairs(T.en) do
			if T.tr[k] == nil then
				table.insert(missing, k)
			end
		end
		table.sort(missing)
		expect.empty(missing, "keys missing in tr")
	end)

	-- Türkçede olup İngilizcede olmayan anahtar yok (yazım hatası belirtisi).
	t.test("no tr-only keys", function()
		local extra = {}
		for k in pairs(T.tr) do
			if T.en[k] == nil then
				table.insert(extra, k)
			end
		end
		table.sort(extra)
		expect.empty(extra, "keys only in tr")
	end)

	-- Biçim belirteçleri iki dilde aynı sayıda ve sırada.
	t.test("format specifiers match between en and tr", function()
		local bad = {}
		for k, en in pairs(T.en) do
			local tr = T.tr[k]
			if type(en) == "string" and type(tr) == "string" and specs(en) ~= specs(tr) then
				table.insert(bad, k .. " [" .. specs(en) .. " / " .. specs(tr) .. "]")
			end
		end
		table.sort(bad)
		expect.empty(bad, "format mismatch")
	end)

	-- Bilinmeyen dil İngilizceye düşer, bilinmeyen anahtar kendini döndürür.
	t.test("Get falls back to en and to the key", function()
		local anyKey = next(T.en)
		expect.equal(Strings.Get("xx", anyKey), T.en[anyKey])
		expect.equal(Strings.Get("tr", "__no_such_key__"), "__no_such_key__")
	end)

	-- Config'teki her ad tablosu (robot, tank, kozmetik, nadirlik, pano) iki dilde dolu.
	t.test("config names have en and tr", function()
		local bad = {}
		local groups = {
			Bots = Config.Bots, Tanks = Config.Tanks, Cosmetics = Config.Cosmetics, Rarities = Config.Rarities,
			GamePasses = Config.GamePasses, Products = Config.Products,
		}
		for gname, g in pairs(groups) do
			for id, def in pairs(g) do
				local n = def.Name
				if type(n) ~= "table" or type(n.en) ~= "string" or type(n.tr) ~= "string" or n.en == "" or n.tr == "" then
					table.insert(bad, gname .. "." .. id)
				end
			end
		end
		for id, b in pairs(Config.Boards) do
			if type(b.Title) ~= "table" or not b.Title.en or not b.Title.tr then
				table.insert(bad, "Boards." .. id)
			end
		end
		table.sort(bad)
		expect.empty(bad, "missing names")
	end)
end
