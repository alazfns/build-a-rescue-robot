-- LeaderboardService (v2.0): ana alanda herkesin gördüğü 5 fiziksel 3D liderlik panosu.
-- Top Gold / Power / Rebirths / Rescued / Playtime. Veriler bütün sunuculardan (OrderedDataStore).
-- Mağaza okunamazsa (Studio'da API kapalı) panoda "SUNUCU" yazar ve bu sunucudaki oyuncular gösterilir.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local LeaderboardService = {}

local DataService
local nameCache = {}
local boards = {} -- [key] = { rows = { {frame, rank, avatar, name, value} }, sub = TextLabel }

local ROWS = 10
local MEDAL = { Color3.fromRGB(255, 205, 60), Color3.fromRGB(215, 222, 235), Color3.fromRGB(215, 130, 60) }

local function short(n)
	n = math.floor(tonumber(n) or 0)
	if n >= 1e9 then
		return string.format("%.1fB", n / 1e9)
	elseif n >= 1e6 then
		return string.format("%.1fM", n / 1e6)
	elseif n >= 1e4 then
		return string.format("%.1fK", n / 1e3)
	end
	return tostring(n)
end
LeaderboardService.Short = short

local function nameFor(userId)
	if nameCache[userId] then
		return nameCache[userId]
	end
	local p = Players:GetPlayerByUserId(userId)
	if p then
		nameCache[userId] = p.Name
		return p.Name
	end
	local ok, name = pcall(function()
		return Players:GetNameFromUserIdAsync(userId)
	end)
	if ok and name then
		nameCache[userId] = name
		return name
	end
	return "Player " .. tostring(userId)
end

local function make(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do
		inst[k] = v
	end
	inst.Parent = parent
	return inst
end

local function part(parent, name, size, cf, color, material)
	return make("Part", {
		Name = name, Size = size, CFrame = cf, Color = color, Material = material or Enum.Material.SmoothPlastic,
		Anchored = true, TopSurface = Enum.SurfaceType.Smooth, BottomSurface = Enum.SurfaceType.Smooth,
	}, parent)
end

local function buildBoard(folder, key, cf)
	local def = Config.Boards[key]
	local W, H = 30, 34
	local model = make("Model", { Name = "Board_" .. key }, folder)
	-- direkler ve çerçeve (katı: robot içinden geçmez)
	for _, x in ipairs({ -W / 2 - 0.8, W / 2 + 0.8 }) do
		local post = part(model, "Post", Vector3.new(1.4, H + 6, 1.4), cf * CFrame.new(x, (H + 6) / 2, 0), Color3.fromRGB(42, 45, 52), Enum.Material.Metal)
		post.CollisionGroup = "Solid"
	end
	local panel = part(model, "Panel", Vector3.new(W, H, 0.8), cf * CFrame.new(0, H / 2 + 5, 0), Color3.fromRGB(18, 23, 40))
	panel.CollisionGroup = "Solid"
	part(model, "Trim", Vector3.new(W + 0.4, 0.6, 1), cf * CFrame.new(0, H + 5.2, 0), def.Color, Enum.Material.Neon)
	part(model, "TrimLow", Vector3.new(W + 0.4, 0.4, 1), cf * CFrame.new(0, 4.9, 0), def.Color, Enum.Material.Neon)

	-- Ön yüz -Z'ye bakar (cf'nin yönünde). PixelsPerStud: uzaktan okunur, telefonda ucuz.
	local gui = make("SurfaceGui", {
		Name = "BoardGui", Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
		PixelsPerStud = 20, LightInfluence = 0, MaxDistance = 320,
	}, panel)
	local title = make("TextLabel", {
		Name = "Title", Size = UDim2.new(1, 0, 0, 80), BackgroundColor3 = def.Color, BorderSizePixel = 0,
		Font = Enum.Font.GothamBlack, TextScaled = true, TextColor3 = Color3.fromRGB(18, 23, 40), Text = def.Title.en,
	}, gui)
	title:SetAttribute("TitleTr", def.Title.tr)
	local sub = make("TextLabel", {
		Name = "Sub", Position = UDim2.fromOffset(0, 80), Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold, TextScaled = true, TextColor3 = Color3.fromRGB(165, 175, 205), Text = "",
	}, gui)
	local rows = {}
	local rowH = (H * 20 - 124) / ROWS
	for i = 1, ROWS do
		local f = make("Frame", {
			Name = "Row" .. i, Position = UDim2.fromOffset(8, 118 + (i - 1) * rowH), Size = UDim2.new(1, -16, 0, rowH - 4),
			BackgroundColor3 = (i % 2 == 0) and Color3.fromRGB(34, 44, 74) or Color3.fromRGB(26, 33, 58), BorderSizePixel = 0,
		}, gui)
		make("UICorner", { CornerRadius = UDim.new(0, 10) }, f)
		local rank = make("TextLabel", {
			Size = UDim2.new(0, 70, 1, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextScaled = true,
			TextColor3 = MEDAL[i] or Color3.fromRGB(245, 247, 255), Text = "#" .. i,
		}, f)
		local avatar = make("ImageLabel", {
			Position = UDim2.fromOffset(76, 4), Size = UDim2.fromOffset(rowH - 12, rowH - 12), BackgroundColor3 = Color3.fromRGB(16, 21, 38),
			BorderSizePixel = 0, Image = "",
		}, f)
		make("UICorner", { CornerRadius = UDim.new(1, 0) }, avatar)
		if MEDAL[i] then
			make("UIStroke", { Color = MEDAL[i], Thickness = 3 }, avatar)
		end
		local nameL = make("TextLabel", {
			Position = UDim2.fromOffset(84 + rowH, 0), Size = UDim2.new(1, -(84 + rowH) - 170, 1, 0), BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold, TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = Color3.fromRGB(245, 247, 255), Text = "",
		}, f)
		local value = make("TextLabel", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 0), Size = UDim2.new(0, 160, 1, 0),
			BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextScaled = true, TextXAlignment = Enum.TextXAlignment.Right,
			TextColor3 = def.Color, Text = "",
		}, f)
		value:SetAttribute("Minutes", key == "playtime")
		rows[i] = { frame = f, avatar = avatar, name = nameL, value = value }
	end
	boards[key] = { rows = rows, sub = sub }
end

local function serverEntries(key)
	local list = {}
	for _, player in ipairs(Players:GetPlayers()) do
		local data = DataService.Get(player)
		if data then
			table.insert(list, { userId = player.UserId, value = DataService.BoardValues(data)[key] or 0 })
		end
	end
	table.sort(list, function(a, b)
		return a.value > b.value
	end)
	return list
end

local function render(key, entries, global)
	local b = boards[key]
	if not b then
		return
	end
	b.sub.Text = global and "GLOBAL" or "SERVER"
	b.sub:SetAttribute("Global", global)
	for i, row in ipairs(b.rows) do
		local e = entries[i]
		row.frame.Visible = e ~= nil
		if e then
			row.name.Text = nameFor(e.userId)
			row.value.Text = (key == "cash" and "$" or "") .. short(e.value) .. (key == "playtime" and " dk" or "")
			row.avatar.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", e.userId)
		end
	end
end

function LeaderboardService.Refresh(key)
	local store = DataService.BoardStore(key)
	local ok, page = false, nil
	if store then
		ok, page = pcall(function()
			return store:GetSortedAsync(false, ROWS):GetCurrentPage()
		end)
	end
	if ok and type(page) == "table" then
		local entries = {}
		for _, item in ipairs(page) do
			local userId = tonumber(item.key)
			if userId then
				table.insert(entries, { userId = userId, value = tonumber(item.value) or 0 })
			end
		end
		render(key, entries, true)
	else
		render(key, serverEntries(key), false)
	end
end

-- Bulvarın iki ucunda, merkeze dönük üç ve iki pano.
function LeaderboardService.Build()
	local folder = Instance.new("Folder")
	folder.Name = "Leaderboards"
	folder.Parent = workspace
	local mid = (Config.PlotRows[1] + Config.PlotRows[2]) / 2
	for i, key in ipairs(Config.BoardOrder) do
		local side = i <= 3 and -1 or 1
		local z = mid + (i <= 3 and i - 2 or i - 4.5) * 44
		local frame = CFrame.new(side * 262, 0, z) * CFrame.Angles(0, side * math.pi / 2, 0)
		buildBoard(folder, key, frame)
		local pad = part(folder, "Podium", Vector3.new(35, 0.4, 10), frame * CFrame.new(0, 0.2, -1), Color3.fromRGB(26,39,61))
		local rim = part(folder, "PodiumTrim", Vector3.new(33, 0.1, 1), frame * CFrame.new(0, 0.43, -5), Config.Boards[key].Color, Enum.Material.Neon)
		pad.CanCollide, rim.CanCollide = false, false
	end
end

function LeaderboardService.Start(dataService)
	DataService = dataService
	LeaderboardService.Build()
	task.spawn(function()
		while true do
			for _, key in ipairs(Config.BoardOrder) do
				pcall(LeaderboardService.Refresh, key)
				task.wait(1)
			end
			task.wait(Config.LeaderboardRefresh)
		end
	end)
end

return LeaderboardService
