-- Progress (v2.0 Major Update, istemci): REBIRTH, TANKLAR, KOZMETİK, ROBOT ÜSSÜ, INDEX, ÖDÜLLER, GİRİŞ panelleri,
-- nadir robot duyuruları, kutu açılış kartı, tezgâh etiketleri + HUD, sohbet etiketleri, başlık çevirisi.
-- İstemci hiçbir ekonomik karar vermez; yalnız istek gönderir ve state.major'ı gösterir.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local LocalizationService = game:GetService("LocalizationService")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local MarketplaceService = game:GetService("MarketplaceService")
local TextChatService = game:GetService("TextChatService")

local player = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Strings = require(Shared:WaitForChild("Strings"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Request = Remotes:WaitForChild("Request")
local pg = player:WaitForChild("PlayerGui")

local lang = "en"
pcall(function()
	if string.sub(string.lower(LocalizationService.RobloxLocaleId or ""), 1, 2) == "tr" then
		lang = "tr"
	end
end)
local function L(key, ...)
	return Strings.Get(lang, key, ...)
end
local function N(t)
	return type(t) == "table" and (t[lang] or t.en) or tostring(t)
end

local TH = {
	bg = Color3.fromRGB(16, 21, 38),
	panel = Color3.fromRGB(24, 31, 54),
	card = Color3.fromRGB(34, 44, 74),
	cardHi = Color3.fromRGB(50, 64, 104),
	view = Color3.fromRGB(20, 26, 46),
	orange = Color3.fromRGB(255, 146, 38),
	yellow = Color3.fromRGB(255, 204, 52),
	cyan = Color3.fromRGB(70, 200, 255),
	green = Color3.fromRGB(70, 210, 120),
	red = Color3.fromRGB(235, 70, 70),
	purple = Color3.fromRGB(170, 120, 255),
	pink = Color3.fromRGB(255, 120, 190),
	gray = Color3.fromRGB(90, 98, 120),
	text = Color3.fromRGB(245, 247, 255),
	muted = Color3.fromRGB(165, 175, 205),
}
local FONT = Enum.Font.GothamBold
local FONT_REG = Enum.Font.Gotham
local FONT_TITLE = (lang == "tr") and Enum.Font.GothamBlack or Enum.Font.FredokaOne

---------------------------------------------------------------- yardımcılar
local function make(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do
		inst[k] = v
	end
	inst.Parent = parent
	return inst
end
local function corner(inst, r)
	make("UICorner", { CornerRadius = UDim.new(0, r or 12) }, inst)
end
local function stroke(inst, color, th)
	return make("UIStroke", { Color = color, Thickness = th or 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, inst)
end
local function text(parent, props)
	local base = { BackgroundTransparency = 1, Font = FONT, TextColor3 = TH.text, TextSize = 20, TextWrapped = true }
	for k, v in pairs(props) do
		base[k] = v
	end
	return make("TextLabel", base, parent)
end
local function fit(lbl, maxSize, minSize)
	lbl.TextScaled = true
	make("UITextSizeConstraint", { MaxTextSize = maxSize or 18, MinTextSize = minSize or 8 }, lbl)
end
local function textFor(color)
	if color == TH.gray or color == TH.card or color == TH.red or color == TH.purple or color == TH.cardHi then
		return TH.text
	end
	return TH.bg
end
local function setBtn(b, label, color)
	b.Text = label
	b.BackgroundColor3 = color
	b.TextColor3 = textFor(color)
end
local function button(parent, label, color, size, onClick)
	local b = make("TextButton", {
		Size = size, BackgroundColor3 = color, AutoButtonColor = false, Font = FONT, Text = label,
		TextSize = 18, TextColor3 = textFor(color),
	}, parent)
	corner(b, 10)
	local sc = make("UIScale", { Scale = 1 }, b)
	b.MouseButton1Down:Connect(function()
		TweenService:Create(sc, TweenInfo.new(0.08), { Scale = 0.95 }):Play()
	end)
	b.MouseButton1Up:Connect(function()
		TweenService:Create(sc, TweenInfo.new(0.12), { Scale = 1 }):Play()
	end)
	b.MouseLeave:Connect(function()
		sc.Scale = 1
	end)
	if onClick then
		b.Activated:Connect(onClick)
	end
	return b
end
local function clear(frame)
	for _, c in ipairs(frame:GetChildren()) do
		if not c:IsA("UIListLayout") and not c:IsA("UIGridLayout") and not c:IsA("UIPadding") then
			c:Destroy()
		end
	end
end
local function scroller(parent, size, pos)
	return make("ScrollingFrame", {
		Size = size, Position = pos or UDim2.new(), BackgroundTransparency = 1, ScrollBarThickness = 6,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, BorderSizePixel = 0,
	}, parent)
end

local function abbr(n)
	n = tonumber(n) or 0
	local a = math.abs(n)
	local s
	if a >= 1e12 then
		s = string.format("%.1fT", n / 1e12)
	elseif a >= 1e9 then
		s = string.format("%.1fB", n / 1e9)
	elseif a >= 1e6 then
		s = string.format("%.1fM", n / 1e6)
	elseif a >= 1e4 then
		s = string.format("%.1fK", n / 1e3)
	else
		s = tostring(math.floor(n + 0.5))
	end
	s = string.gsub(s, "%.0(%a)$", "%1")
	return s
end
local function num1(x)
	x = tonumber(x) or 0
	if x >= 100 then
		return abbr(x)
	end
	local s = string.format("%.1f", x)
	s = string.gsub(s, "%.0$", "")
	return s
end
local function f2(v)
	local s = string.format("%.2f", tonumber(v) or 0)
	s = string.gsub(s, "0+$", "")
	s = string.gsub(s, "%.$", "")
	return s
end
local function mmss(sec)
	sec = math.max(0, math.floor(sec))
	return string.format("%d:%02d", math.floor(sec / 60), sec % 60)
end
local function pctText(p)
	if lang == "tr" then
		return "%" .. tostring(p)
	end
	return tostring(p) .. "%"
end
local function RC(r)
	local def = Config.Rarities[r]
	return def and def.Color or TH.text
end
local function RN(r)
	local def = Config.Rarities[r]
	return def and N(def.Name) or tostring(r)
end

---------------------------------------------------------------- durum
local state = nil
local recvAt = os.clock()
local EMPTY = {
	power = 0, rebirths = 0, rebirthCost = Config.RebirthCost(0), rebirthMult = 1, powerCashMult = 1,
	nextRebirthMult = Config.RebirthMult(1), tank = "starter", tanks = { starter = true }, bots = {}, placed = {},
	slots = Config.BaseStartSlots, slotsBought = 0, bank = 0, income = 0, indexClaimed = {},
	playtime = { seconds = 0, claimed = {} }, weekly = {}, boosts = {},
}
local function M()
	return (state and state.major) or EMPTY
end
local function cash()
	return state and state.cash or 0
end
local function cosState()
	return state and state.rewards and state.rewards.cosmetics or { Owned = {} }
end
local function equippedPaint()
	local r = cosState()
	local c = r.Paint and Config.Cosmetics[r.Paint]
	if c then
		return c.Color, c.Material or Enum.Material.SmoothPlastic
	end
	return TH.orange, Enum.Material.SmoothPlastic
end
local function hasPass(key)
	return state and state.passes and state.passes[key] == true
end

---------------------------------------------------------------- ekran
local gui = make("ScreenGui", {
	Name = "RescueProgress", ResetOnSpawn = false, IgnoreGuiInset = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 3,
}, pg)
local uiScale = make("UIScale", {}, gui)
local function updateScale()
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local vp = cam.ViewportSize
	local s = math.min(vp.X / 1280, vp.Y / 720)
	local minScale = UserInputService.TouchEnabled and 0.62 or 0.5
	uiScale.Scale = math.min(vp.X / 820, math.clamp(s, minScale, 1.25))
end
updateScale()
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end

-- kısa bildirimler (istek sonuçları, x_bot)
local toastBox = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -130), Size = UDim2.fromOffset(480, 150),
	BackgroundTransparency = 1,
}, gui)
make("UIListLayout", {
	Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Bottom,
	HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder,
}, toastBox)
local toastSeq = 0
local function pToast(msg, color)
	toastSeq = toastSeq + 1
	local f = make("Frame", { Size = UDim2.fromOffset(460, 40), BackgroundColor3 = TH.panel, BackgroundTransparency = 0.05, LayoutOrder = toastSeq }, toastBox)
	corner(f, 12)
	stroke(f, color or TH.yellow, 2)
	local t = text(f, { Size = UDim2.new(1, -16, 1, 0), Position = UDim2.fromOffset(8, 0), TextColor3 = color or TH.text, Text = msg })
	fit(t, 19, 10)
	task.delay(2.8, function()
		if f.Parent then
			TweenService:Create(f, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
			TweenService:Create(t, TweenInfo.new(0.3), { TextTransparency = 1 }):Play()
			task.wait(0.35)
			f:Destroy()
		end
	end)
	local frames = {}
	for _, c in ipairs(toastBox:GetChildren()) do
		if c:IsA("Frame") then
			table.insert(frames, c)
		end
	end
	if #frames > 3 then
		frames[1]:Destroy()
	end
end

local function invoke(action, arg, arg2, cb)
	task.spawn(function()
		local ok, res = pcall(function()
			return Request:InvokeServer(action, arg, arg2)
		end)
		if ok and type(res) == "table" then
			if res.msg then
				local args = type(res.args) == "table" and res.args or {}
				pToast(L(res.msg, unpack(args)), res.ok and TH.green or TH.red)
			end
			if cb then
				cb(res)
			end
		elseif cb then
			cb(nil)
		end
	end)
end

---------------------------------------------------------------- 3D önizleme (ViewportFrame)
local moduleCache = {}
local function getModule(name)
	if moduleCache[name] == nil then
		local ok, mod = pcall(function()
			local m = Shared:FindFirstChild(name)
			return m and require(m) or nil
		end)
		moduleCache[name] = (ok and mod) or false
	end
	return moduleCache[name] or nil
end

local SHAPES = { ball = Enum.PartType.Ball, cylinder = Enum.PartType.Cylinder, block = Enum.PartType.Block }
local function pieceFn(model)
	return function(name, size, x, y, z, color, material, rot, shape)
		local p = Instance.new("Part")
		p.Name = tostring(name or "Part")
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.CastShadow = false
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Size = (typeof(size) == "Vector3") and size or Vector3.new(1, 1, 1)
		p.Color = (typeof(color) == "Color3") and color or Color3.fromRGB(160, 165, 175)
		p.Material = (typeof(material) == "EnumItem") and material or Enum.Material.SmoothPlastic
		if typeof(shape) == "EnumItem" then
			pcall(function()
				p.Shape = shape
			end)
		elseif type(shape) == "string" and SHAPES[string.lower(shape)] then
			p.Shape = SHAPES[string.lower(shape)]
		end
		local cf = CFrame.new(x or 0, y or 0, z or 0)
		if typeof(rot) == "Vector3" then
			cf = cf * CFrame.Angles(math.rad(rot.X), math.rad(rot.Y), math.rad(rot.Z))
		elseif typeof(rot) == "CFrame" then
			cf = cf * rot
		elseif type(rot) == "number" then
			cf = cf * CFrame.Angles(0, math.rad(rot), 0)
		end
		p.CFrame = cf
		p.Parent = model
		return p
	end
end

-- dönen önizlemeler: tek RenderStepped bağlantısı, liste boşalınca kesilir
local spinners = {}
local spinConn = nil
local spinAngle = 0
local function spinStep(dt)
	spinAngle = spinAngle + dt * 0.8
	for _, s in ipairs(spinners) do
		if s.vp.Parent then
			local a = spinAngle + math.pi
			s.cam.CFrame = CFrame.lookAt(s.center + Vector3.new(math.sin(a) * s.dist, s.h, math.cos(a) * s.dist), s.center)
		end
	end
end
local function spinAdd(entry)
	table.insert(spinners, entry)
	if not spinConn then
		spinConn = RunService.RenderStepped:Connect(spinStep)
	end
end
local function spinRemove(owner)
	local keep = {}
	for _, s in ipairs(spinners) do
		if s.owner ~= owner then
			table.insert(keep, s)
		end
	end
	spinners = keep
	if #spinners == 0 and spinConn then
		spinConn:Disconnect()
		spinConn = nil
	end
end

local function buildModel(kind, id, opts)
	local model = Instance.new("Model")
	pcall(function()
		if kind == "tank" then
			local TM = getModule("TankModels")
			if TM then
				TM.Build(id, opts or {}, pieceFn(model))
			end
		else
			local BM = getModule("BotModels")
			if BM then
				BM.Build(id, pieceFn(model))
			end
		end
	end)
	if #model:GetDescendants() == 0 then
		-- model dosyası yoksa renkli kutu
		local piece = pieceFn(model)
		if kind == "tank" then
			local col = opts and opts.paint or TH.orange
			piece("Body", Vector3.new(4, 1.6, 6), 0, 1, 0, col, opts and opts.paintMaterial, nil, nil)
			piece("Turret", Vector3.new(2.2, 1, 2.4), 0, 2.3, 0, col, opts and opts.paintMaterial, nil, nil)
		else
			local b = Config.Bots[id]
			piece("Body", Vector3.new(3, 3.4, 2.6), 0, 1.7, 0, b and b.Color or TH.cyan, nil, nil, nil)
		end
	end
	return model
end

-- ViewportFrame kurar; rotate=true ise döner; silhouette=true ise her parça siyah
local function makeViewport(parent, size, pos, kind, id, opts, rotate, silhouette, owner)
	local vp = make("ViewportFrame", {
		Size = size, Position = pos, BackgroundTransparency = 1,
		Ambient = Color3.fromRGB(160, 160, 170), LightColor = Color3.fromRGB(255, 255, 255),
		LightDirection = Vector3.new(-1, -1.5, -0.8),
	}, parent)
	local model = buildModel(kind, id, opts)
	if silhouette then
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") then
				d.Color = Color3.new(0, 0, 0)
				d.Material = Enum.Material.SmoothPlastic
			elseif d:IsA("Decal") or d:IsA("Texture") or d:IsA("SurfaceAppearance") or d:IsA("ParticleEmitter") or d:IsA("Light") then
				d:Destroy()
			end
		end
	end
	model.Parent = vp
	local cam = make("Camera", { FieldOfView = 35 }, vp)
	vp.CurrentCamera = cam
	local ok, cf, sz = pcall(function()
		local a, b = model:GetBoundingBox()
		return a, b
	end)
	if not ok then
		cf, sz = CFrame.new(), Vector3.new(4, 4, 4)
	end
	local radius = math.max(sz.X, sz.Y, sz.Z, 1)
	local entry = { vp = vp, cam = cam, center = cf.Position, dist = radius * 1.9, h = sz.Y * 0.35 + radius * 0.15, owner = owner }
	local a0 = math.pi + 0.6
	cam.CFrame = CFrame.lookAt(entry.center + Vector3.new(math.sin(a0) * entry.dist, entry.h, math.cos(a0) * entry.dist), entry.center)
	if rotate then
		spinAdd(entry)
	end
	return vp
end

---------------------------------------------------------------- panel iskeleti
local panel = make("Frame", {
	Name = "ProgressPanel", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.53),
	Size = UDim2.fromOffset(800, 500), BackgroundColor3 = TH.panel, Visible = false,
}, gui)
corner(panel, 18)
local panelStroke = stroke(panel, TH.orange, 3)
local panelScale = make("UIScale", { Scale = 1 }, panel)
local panelTitle = text(panel, {
	Position = UDim2.fromOffset(24, 12), Size = UDim2.new(1, -110, 0, 44), TextXAlignment = Enum.TextXAlignment.Left,
	Font = FONT_TITLE, TextSize = 32, TextColor3 = TH.yellow, Text = "",
})
local content = make("Frame", { Position = UDim2.fromOffset(20, 68), Size = UDim2.new(1, -40, 1, -84), BackgroundTransparency = 1 }, panel)

local PANELS = {
	rebirth = { title = "p_title_rebirth", color = TH.purple },
	tanks = { title = "p_title_tanks", color = TH.orange },
	cosmetics = { title = "p_title_cos", color = TH.pink },
	bots = { title = "p_title_bots", color = TH.green },
	index = { title = "p_title_index", color = TH.cyan },
	rewards = { title = "p_title_rewards", color = TH.yellow },
	weekly = { title = "p_title_weekly", color = TH.yellow },
}
local builders = {}
local sigs = {}
local live = {}
local current = nil
local lastSig = nil
local closeToken = 0

local function render()
	if not current then
		return
	end
	spinRemove("panel")
	clear(content)
	if not state then
		text(content, { Size = UDim2.fromScale(1, 1), TextColor3 = TH.muted, Text = L("loading") })
		lastSig = ""
		return
	end
	builders[current](content)
	local sg = sigs[current]
	lastSig = sg and sg() or ""
end

local function closePanel(instant)
	if not current and not panel.Visible then
		return
	end
	current = nil
	spinRemove("panel")
	closeToken = closeToken + 1
	local my = closeToken
	if instant then
		panel.Visible = false
		clear(content)
		return
	end
	TweenService:Create(panelScale, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.9 }):Play()
	task.delay(0.17, function()
		if closeToken == my then
			panel.Visible = false
			clear(content)
		end
	end)
end

local function openPanel(name)
	local meta = PANELS[name]
	if not meta then
		return
	end
	if state and state.run then
		return
	end
	local fresh = (current == nil)
	closeToken = closeToken + 1
	current = name
	local main = pg:FindFirstChild("RescueRobotUI")
	if main then
		main:SetAttribute("CloseMain", os.clock())
	end
	local extras = pg:FindFirstChild("RescueExtras")
	if extras then
		extras:SetAttribute("CloseExtras", os.clock())
	end
	panelStroke.Color = meta.color
	panelTitle.Text = L(meta.title)
	panel.Visible = true
	if fresh then
		panelScale.Scale = 0.9
		TweenService:Create(panelScale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	end
	render()
end

local function toggle(name)
	if current == name then
		closePanel(false)
	else
		openPanel(name)
	end
end

local closeBtn = button(panel, L("close"), TH.red, UDim2.fromOffset(52, 52), function()
	closePanel(false)
end)
closeBtn.AnchorPoint = Vector2.new(1, 0)
closeBtn.Position = UDim2.new(1, -14, 0, 10)

gui:GetAttributeChangedSignal("CloseProgress"):Connect(function()
	closePanel(false)
end)

---------------------------------------------------------------- ödül metinleri (ÖDÜLLER + GİRİŞ ortak)
local function rewardInfo(kind, amount, cosmetic)
	local m = M()
	local scale = Config.RewardScale(m.rebirths or 0)
	if kind == "cash" then
		return "💰", "$" .. abbr(amount * scale), TH.green
	elseif kind == "power" then
		return "⚡", L("p_rw_power", abbr(amount * scale)), TH.orange
	elseif kind == "boost_power" then
		return "⚡", L("p_rw_boost_power", amount), TH.orange
	elseif kind == "boost_cash" then
		return "💰", L("p_rw_boost_cash", amount), TH.green
	elseif kind == "skin_crate" then
		return "📦", L("p_rw_skin_crate"), TH.pink
	elseif kind == "effect_crate" then
		return "✨", L("p_rw_effect_crate"), TH.purple
	elseif kind == "special_crate" then
		return "🎁", L("p_rw_special_crate"), TH.yellow
	elseif kind == "bot_crate" then
		return "🤖", L("p_rw_bot_crate"), TH.cyan
	elseif kind == "weekly_special" then
		local nm = cosmetic and Config.Cosmetics[cosmetic] and N(Config.Cosmetics[cosmetic].Name) or ""
		return "🏆", "$" .. abbr(amount * scale) .. "\n" .. nm, TH.yellow
	end
	return "🎁", tostring(kind), TH.text
end

---------------------------------------------------------------- REBIRTH
builders.rebirth = function(c)
	local m = M()
	local left = make("Frame", { Size = UDim2.fromOffset(380, 416), BackgroundColor3 = TH.card }, c)
	corner(left, 14)
	stroke(left, TH.purple, 2)
	live.rbRefs = {}
	local refs = live.rbRefs
	text(left, { Position = UDim2.fromOffset(16, 10), Size = UDim2.new(1, -32, 0, 38), Font = FONT_TITLE, TextSize = 28, TextColor3 = TH.yellow,
		TextXAlignment = Enum.TextXAlignment.Left, Text = "♻ " .. L("p_rb_count", m.rebirths or 0) })
	refs.power = text(left, { Position = UDim2.fromOffset(16, 56), Size = UDim2.new(1, -32, 0, 28), TextSize = 21, TextColor3 = TH.orange,
		TextXAlignment = Enum.TextXAlignment.Left, Text = "" })
	local back = make("Frame", { Position = UDim2.fromOffset(16, 90), Size = UDim2.new(1, -32, 0, 26), BackgroundColor3 = TH.bg }, left)
	corner(back, 13)
	refs.fill = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = TH.orange }, back)
	corner(refs.fill, 13)
	refs.pct = text(back, { Size = UDim2.fromScale(1, 1), TextSize = 15, ZIndex = 2, Text = "" })
	text(left, { Position = UDim2.fromOffset(16, 130), Size = UDim2.new(1, -32, 0, 34), TextSize = 24, TextColor3 = TH.green,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = L("p_rb_mult", f2(m.rebirthMult or Config.RebirthMult(m.rebirths or 0)), f2(m.nextRebirthMult or Config.RebirthMult((m.rebirths or 0) + 1))) })
	text(left, { Position = UDim2.fromOffset(16, 168), Size = UDim2.new(1, -32, 0, 24), Font = FONT_REG, TextSize = 16, TextColor3 = TH.muted,
		TextXAlignment = Enum.TextXAlignment.Left, Text = L("p_rb_cashmult", f2(m.powerCashMult or 1)) })
	text(left, { Position = UDim2.fromOffset(16, 204), Size = UDim2.new(1, -32, 0, 70), Font = FONT_REG, TextSize = 16, TextColor3 = TH.text,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Text = L("p_rb_reset") })
	refs.btn = button(left, "", TH.gray, UDim2.new(1, -32, 0, 62), function()
		local mm = M()
		if (mm.power or 0) >= (mm.rebirthCost or Config.RebirthCost(mm.rebirths or 0)) then
			invoke("Rebirth")
		end
	end)
	refs.btn.Position = UDim2.new(0, 16, 1, -78)
	refs.btn.TextSize = 24

	-- tezgâh listesi
	text(c, { Position = UDim2.fromOffset(392, 0), Size = UDim2.fromOffset(368, 28), Font = FONT_TITLE, TextSize = 22, TextColor3 = TH.yellow,
		TextXAlignment = Enum.TextXAlignment.Left, Text = L("p_rb_benches") })
	local list = scroller(c, UDim2.fromOffset(368, 380), UDim2.fromOffset(392, 36))
	make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, list)
	local mult = m.rebirthMult or Config.RebirthMult(m.rebirths or 0)
	local tank = Config.Tanks[m.tank or "starter"] or Config.Tanks.starter
	for i, b in ipairs(Config.Benches) do
		local open, status, scol
		if b.Pass then
			open = hasPass(b.Pass)
			status = open and L("p_open") or L("p_bench_premium")
			scol = open and TH.green or TH.pink
		else
			open = (m.rebirths or 0) >= b.Rebirths
			status = open and L("p_open") or L("p_bench_locked", b.Rebirths)
			scol = open and TH.green or TH.muted
		end
		local soon = (not open) and (not b.Pass) and b.Rebirths == (m.rebirths or 0) + 1
		local row = make("Frame", { Size = UDim2.new(1, -8, 0, 56), BackgroundColor3 = TH.card, LayoutOrder = i }, list)
		corner(row, 10)
		stroke(row, soon and TH.yellow or (open and b.Color or TH.gray), soon and 3 or 2)
		local chip = make("Frame", { Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(36, 36), BackgroundColor3 = b.Color, BackgroundTransparency = open and 0 or 0.6 }, row)
		corner(chip, 8)
		text(row, { Position = UDim2.fromOffset(56, 6), Size = UDim2.new(1, -190, 0, 22), TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left,
			Text = L("p_bench_name", i) })
		text(row, { Position = UDim2.fromOffset(56, 28), Size = UDim2.new(1, -190, 0, 20), Font = FONT_REG, TextSize = 15, TextColor3 = TH.cyan,
			TextXAlignment = Enum.TextXAlignment.Left, Text = L("p_bench_gain", abbr(b.Power * mult * tank.PowerMult)) })
		local st = text(row, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(120, 44), TextSize = 15,
			TextColor3 = scol, TextXAlignment = Enum.TextXAlignment.Right, Text = status })
		fit(st, 16, 9)
	end
	live.rebirth()
end
live.rebirth = function()
	local refs = live.rbRefs
	if not refs or not refs.btn or not refs.btn.Parent then
		return
	end
	local m = M()
	local cost = m.rebirthCost or Config.RebirthCost(m.rebirths or 0)
	local power = m.power or 0
	refs.power.Text = L("p_rb_power", abbr(power), abbr(cost))
	refs.fill.Size = UDim2.fromScale(math.clamp(power / math.max(1, cost), 0, 1), 1)
	refs.pct.Text = math.floor(math.clamp(power / math.max(1, cost), 0, 1) * 100) .. "%"
	if power >= cost then
		setBtn(refs.btn, "♻ " .. L("p_rb_go"), TH.green)
	else
		setBtn(refs.btn, L("p_rb_need", abbr(cost - power)), TH.gray)
	end
end
sigs.rebirth = function()
	local m = M()
	local cost = m.rebirthCost or 0
	return table.concat({ m.rebirths or 0, m.tank or "", hasPass("premiumbench") and 1 or 0, (m.power or 0) >= cost and 1 or 0, cost }, ",")
end

---------------------------------------------------------------- TANKLAR
local selTank = nil
local TANK_STATS = {
	{ key = "p_st_speed", color = TH.cyan, max = 1.3, val = function(t) return t.Speed end, txt = function(t) return "x" .. f2(t.Speed) end },
	{ key = "p_st_power", color = TH.orange, max = 3, val = function(t) return t.PowerMult end, txt = function(t) return "x" .. f2(t.PowerMult) end },
	{ key = "p_st_cap", color = TH.green, max = 3, val = function(t) return 1 + t.Capacity end, txt = function(t) return "+" .. t.Capacity end },
	{ key = "p_st_rescue", color = TH.purple, max = 2, val = function(t) return 1 / t.RescueSpeed end, txt = function(t) return "x" .. f2(1 / t.RescueSpeed) end },
	{ key = "p_st_dur", color = TH.yellow, max = 50, val = function(t) return t.Durability end, txt = function(t) return "+" .. t.Durability .. L("p_sec") end },
}
local function tankOwned(m, id)
	return id == "starter" or (m.tanks ~= nil and m.tanks[id] == true)
end
builders.tanks = function(c)
	local m = M()
	local equippedId = m.tank or "starter"
	if not selTank or not Config.Tanks[selTank] then
		selTank = equippedId
	end
	local list = scroller(c, UDim2.fromOffset(280, 416))
	make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, list)
	for i, id in ipairs(Config.TankOrder) do
		local t = Config.Tanks[id]
		local owned = tankOwned(m, id)
		local row = make("TextButton", {
			Size = UDim2.new(1, -10, 0, 56), BackgroundColor3 = (id == selTank) and TH.cardHi or TH.card, AutoButtonColor = false, Text = "", LayoutOrder = i,
		}, list)
		corner(row, 10)
		stroke(row, (id == equippedId) and TH.green or ((id == selTank) and TH.yellow or TH.gray), (id == selTank or id == equippedId) and 3 or 1)
		text(row, { Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -24, 0, 24), TextSize = 19, TextXAlignment = Enum.TextXAlignment.Left, Text = N(t.Name) })
		local status, scol
		if id == equippedId then
			status, scol = L("equipped"), TH.green
		elseif owned then
			status, scol = L("p_owned"), TH.cyan
		elseif t.Robux then
			status, scol = L("p_robux_tank"), TH.pink
		elseif (m.rebirths or 0) < t.Rebirths then
			status, scol = L("p_tk_locked", t.Rebirths), TH.muted
		else
			status, scol = "$" .. abbr(t.Price), (cash() >= t.Price) and TH.yellow or TH.muted
		end
		text(row, { Position = UDim2.fromOffset(12, 30), Size = UDim2.new(1, -24, 0, 20), Font = FONT_REG, TextSize = 15, TextColor3 = scol,
			TextXAlignment = Enum.TextXAlignment.Left, Text = status })
		row.Activated:Connect(function()
			selTank = id
			render()
		end)
	end

	-- sağ taraf: önizleme + özellikler + düğme
	local t = Config.Tanks[selTank]
	local pane = make("Frame", { Position = UDim2.fromOffset(292, 0), Size = UDim2.fromOffset(468, 416), BackgroundTransparency = 1 }, c)
	local holder = make("Frame", { Size = UDim2.fromOffset(468, 170), BackgroundColor3 = TH.view }, pane)
	corner(holder, 14)
	stroke(holder, TH.orange, 2)
	local pcol, pmat = equippedPaint()
	makeViewport(holder, UDim2.fromScale(1, 1), UDim2.new(), "tank", selTank, { drive = "road_wheels", paint = pcol, paintMaterial = pmat }, true, false, "panel")
	text(pane, { Position = UDim2.fromOffset(0, 174), Size = UDim2.fromOffset(468, 32), Font = FONT_TITLE, TextSize = 27, TextColor3 = TH.yellow,
		TextXAlignment = Enum.TextXAlignment.Left, Text = N(t.Name) })
	for i, st in ipairs(TANK_STATS) do
		local y = 210 + (i - 1) * 28
		text(pane, { Position = UDim2.fromOffset(0, y), Size = UDim2.fromOffset(140, 24), TextSize = 16, TextColor3 = TH.muted, TextXAlignment = Enum.TextXAlignment.Left, Text = L(st.key) })
		local back = make("Frame", { Position = UDim2.fromOffset(146, y + 5), Size = UDim2.fromOffset(240, 14), BackgroundColor3 = TH.bg }, pane)
		corner(back, 7)
		local f = make("Frame", { Size = UDim2.fromScale(math.clamp(st.val(t) / st.max, 0.04, 1), 1), BackgroundColor3 = st.color }, back)
		corner(f, 7)
		text(pane, { Position = UDim2.fromOffset(394, y), Size = UDim2.fromOffset(74, 24), TextSize = 17, TextColor3 = st.color, TextXAlignment = Enum.TextXAlignment.Right, Text = st.txt(t) })
	end
	local owned = tankOwned(m, selTank)
	local label, color, fn
	if selTank == equippedId then
		label, color = L("equipped"), TH.gray
	elseif owned then
		label, color = L("equip"), TH.green
		fn = function()
			invoke("EquipTank", selTank)
		end
	elseif t.Robux then
		local prod = Config.Products[t.Robux]
		if state.saveEnabled and prod and prod.Id and prod.Id > 0 then
			label, color = L("buy_robux"), TH.pink
			fn = function()
				if not state or state.saveEnabled ~= true then return end
				MarketplaceService:PromptProductPurchase(player, prod.Id)
			end
		else
			label, color = L("p_soon"), TH.gray
		end
	elseif (m.rebirths or 0) < t.Rebirths then
		label, color = L("p_tk_need_rb", t.Rebirths), TH.gray
	elseif cash() >= t.Price then
		label, color = L("buy") .. "  $" .. abbr(t.Price), TH.orange
		fn = function()
			invoke("BuyTank", selTank)
		end
	else
		label, color = L("p_need_gold", abbr(t.Price)), TH.gray
	end
	local b = button(pane, label, color, UDim2.fromOffset(468, 56), fn)
	b.Position = UDim2.fromOffset(0, 360)
	b.TextSize = 22
end
sigs.tanks = function()
	local m = M()
	local parts = { tostring(selTank), m.tank or "", m.rebirths or 0, tostring(cosState().Paint) }
	for _, id in ipairs(Config.TankOrder) do
		local t = Config.Tanks[id]
		table.insert(parts, tankOwned(m, id) and "1" or "0")
		table.insert(parts, (cash() >= t.Price) and "a" or "n")
	end
	return table.concat(parts, ",")
end

---------------------------------------------------------------- KOZMETİK
local cosTab = "Paint"
local selCos = nil
local cosLists = nil
local function getCosLists()
	if not cosLists then
		cosLists = { Paint = {}, Effect = {} }
		for id, cdef in pairs(Config.Cosmetics) do
			if cosLists[cdef.Kind] then
				table.insert(cosLists[cdef.Kind], id)
			end
		end
		for _, l in pairs(cosLists) do
			table.sort(l, function(a, b)
				local oa, ob = Config.Cosmetics[a].Order or 99, Config.Cosmetics[b].Order or 99
				if oa ~= ob then
					return oa < ob
				end
				return a < b
			end)
		end
	end
	return cosLists
end
local function cosOwned(id)
	local cdef = Config.Cosmetics[id]
	return cosState().Owned[id] == true or (cdef ~= nil and cdef.Source == "default")
end
local function howToGet(id)
	local cdef = Config.Cosmetics[id]
	local parts = {}
	local src = cdef.Source
	if src == "crate" or cdef.Crate then
		table.insert(parts, L("p_src_crate"))
	end
	if Config.SkinPrices[id] then
		table.insert(parts, L("p_src_gold", abbr(Config.SkinPrices[id])))
	end
	if src and src ~= "crate" then
		local line = L("src_" .. src)
		if src == "index" then
			for _, r in ipairs(Config.IndexRewards) do
				if r.Cosmetic == id then
					line = line .. " (" .. pctText(r.Pct) .. ")"
				end
			end
		end
		if line ~= "" and line ~= ("src_" .. src) then
			table.insert(parts, line)
		end
	end
	return table.concat(parts, "\n")
end
builders.cosmetics = function(c)
	local m = M()
	local lists = getCosLists()
	local ids = lists[cosTab]
	local eq = cosState()
	if not selCos or not Config.Cosmetics[selCos] or Config.Cosmetics[selCos].Kind ~= cosTab then
		selCos = eq[cosTab] or ids[1]
	end
	-- sekmeler
	local tabs = make("Frame", { Size = UDim2.fromOffset(496, 40), BackgroundTransparency = 1 }, c)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8) }, tabs)
	for _, tb in ipairs({ { "Paint", "p_tab_skin" }, { "Effect", "p_tab_effect" } }) do
		local on = cosTab == tb[1]
		local b = button(tabs, L(tb[2]), on and TH.pink or TH.card, UDim2.fromOffset(150, 38), function()
			if cosTab ~= tb[1] then
				cosTab = tb[1]
				selCos = nil
				render()
			end
		end)
		b.TextSize = 17
	end
	-- kartlar
	local grid = scroller(c, UDim2.fromOffset(496, 366), UDim2.fromOffset(0, 50))
	make("UIGridLayout", { CellSize = UDim2.fromOffset(112, 104), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
	for i, id in ipairs(ids) do
		local cdef = Config.Cosmetics[id]
		local owned = cosOwned(id)
		local on = eq[cosTab] == id
		local rc = RC(cdef.Rarity or "common")
		local card = make("TextButton", { BackgroundColor3 = (id == selCos) and TH.cardHi or TH.card, AutoButtonColor = false, Text = "", LayoutOrder = i }, grid)
		corner(card, 10)
		stroke(card, rc, (id == selCos) and 4 or 2)
		local sw = make("Frame", { Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 0, 40), BackgroundColor3 = cdef.Color or TH.gray, BackgroundTransparency = owned and 0 or 0.55 }, card)
		corner(sw, 8)
		local nm = text(card, { Position = UDim2.fromOffset(4, 52), Size = UDim2.new(1, -8, 0, 32), TextSize = 14, TextColor3 = owned and TH.text or TH.muted, Text = N(cdef.Name) })
		fit(nm, 14, 8)
		text(card, { Position = UDim2.fromOffset(4, 84), Size = UDim2.new(1, -8, 0, 16), Font = FONT_REG, TextSize = 12, TextColor3 = rc, Text = RN(cdef.Rarity or "common") })
		local mark = on and "✓" or (owned and "" or "🔒")
		if mark ~= "" then
			text(card, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 10), Size = UDim2.fromOffset(24, 24), TextSize = 20,
				TextColor3 = on and TH.green or TH.text, Text = mark })
		end
		card.Activated:Connect(function()
			selCos = id
			render()
		end)
	end
	-- sağ: önizleme
	local cdef = Config.Cosmetics[selCos]
	local pane = make("Frame", { Position = UDim2.fromOffset(508, 0), Size = UDim2.fromOffset(252, 416), BackgroundTransparency = 1 }, c)
	local holder = make("Frame", { Size = UDim2.fromOffset(252, 170), BackgroundColor3 = TH.view }, pane)
	corner(holder, 14)
	stroke(holder, RC(cdef.Rarity or "common"), 2)
	if cosTab == "Paint" then
		makeViewport(holder, UDim2.fromScale(1, 1), UDim2.new(), "tank", m.tank or "starter",
			{ drive = "road_wheels", paint = cdef.Color, paintMaterial = cdef.Material or Enum.Material.SmoothPlastic }, true, false, "panel")
	else
		local orb = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(90, 90), BackgroundColor3 = cdef.Color or TH.gray }, holder)
		corner(orb, 45)
		stroke(orb, TH.text, 2)
	end
	text(pane, { Position = UDim2.fromOffset(0, 176), Size = UDim2.fromOffset(252, 56), Font = FONT_TITLE, TextSize = 24, TextColor3 = TH.yellow, Text = N(cdef.Name) })
	text(pane, { Position = UDim2.fromOffset(0, 230), Size = UDim2.fromOffset(252, 22), TextSize = 17, TextColor3 = RC(cdef.Rarity or "common"), Text = RN(cdef.Rarity or "common") })
	text(pane, { Position = UDim2.fromOffset(0, 256), Size = UDim2.fromOffset(252, 96), Font = FONT_REG, TextSize = 15, TextColor3 = TH.muted,
		TextYAlignment = Enum.TextYAlignment.Top, Text = L("p_how") .. "\n" .. howToGet(selCos) })
	local owned = cosOwned(selCos)
	local label, color, fn
	if eq[cosTab] == selCos then
		label, color = L("equipped"), TH.gray
	elseif owned then
		label, color = L("equip"), TH.green
		fn = function()
			invoke("EquipCosmetic", selCos)
		end
	elseif Config.SkinPrices[selCos] then
		local price = Config.SkinPrices[selCos]
		if cash() >= price then
			label, color = L("buy") .. "  $" .. abbr(price), TH.orange
			fn = function()
				invoke("BuySkin", selCos)
			end
		else
			label, color = L("p_need_gold", abbr(price)), TH.gray
		end
	else
		label, color = "🔒 " .. L("locked"), TH.gray
	end
	local b = button(pane, label, color, UDim2.fromOffset(252, 56), fn)
	b.Position = UDim2.fromOffset(0, 360)
	b.TextSize = 20
	fit(b, 20, 10)
end
sigs.cosmetics = function()
	local eq = cosState()
	local parts = { cosTab, tostring(selCos), tostring(eq.Paint), tostring(eq.Effect), M().tank or "" }
	local n = 0
	for id in pairs(eq.Owned or {}) do
		n = n + 1
	end
	table.insert(parts, n)
	for id, price in pairs(Config.SkinPrices) do
		table.insert(parts, (cash() >= price) and "1" or "0")
	end
	return table.concat(parts, ",")
end

---------------------------------------------------------------- ROBOT ÜSSÜ
local selSlot = nil
local visitOpen = false
local visitList = nil
local function placedCount(m, botId)
	local n = 0
	for _, id in pairs(m.placed or {}) do
		if id == botId then
			n = n + 1
		end
	end
	return n
end
local function usedSlots(m)
	local n = 0
	for _ in pairs(m.placed or {}) do
		n = n + 1
	end
	return n
end
local function firstEmptySlot(m)
	for i = 1, (m.slots or 0) do
		if not (m.placed and m.placed[tostring(i)]) then
			return i
		end
	end
	return nil
end
local function placeBot(botId)
	local m = M()
	local target = selSlot or firstEmptySlot(m)
	if not target then
		pToast(L("p_no_slot"), TH.red)
		return
	end
	selSlot = nil
	invoke("PlaceBot", botId, target)
end
local function bankNow()
	local m = M()
	local income = m.income or 0
	local bank = (m.bank or 0) + income * (os.clock() - recvAt)
	local cap = income * 3600 * Config.BankCapHours
	if cap > 0 then
		bank = math.min(bank, math.max(cap, m.bank or 0))
	end
	return math.floor(bank)
end
builders.bots = function(c)
	local m = M()
	live.botRefs = {}
	local refs = live.botRefs
	-- üs özeti
	local sum = make("Frame", { Size = UDim2.fromOffset(760, 100), BackgroundColor3 = TH.card }, c)
	corner(sum, 12)
	stroke(sum, TH.green, 2)
	text(sum, { Position = UDim2.fromOffset(14, 6), Size = UDim2.fromOffset(200, 28), TextSize = 20, TextColor3 = TH.cyan, TextXAlignment = Enum.TextXAlignment.Left,
		Text = L("p_slots", usedSlots(m), m.slots or 0) })
	text(sum, { Position = UDim2.fromOffset(220, 6), Size = UDim2.fromOffset(200, 28), TextSize = 20, TextColor3 = TH.green, TextXAlignment = Enum.TextXAlignment.Left,
		Text = L("p_income", num1(m.income or 0)) })
	refs.bank = text(sum, { Position = UDim2.fromOffset(430, 6), Size = UDim2.fromOffset(190, 28), TextSize = 20, TextColor3 = TH.yellow, TextXAlignment = Enum.TextXAlignment.Left, Text = "" })
	refs.collect = button(sum, L("p_collect"), TH.gray, UDim2.fromOffset(120, 34), function()
		if bankNow() >= 1 then
			invoke("CollectBase")
		end
	end)
	refs.collect.Position = UDim2.fromOffset(626, 4)
	refs.collect.TextSize = 17
	fit(refs.collect, 17, 9)
	-- ikinci satır
	local price = Config.SlotPrices[(m.slotsBought or 0) + 1]
	local slotLabel, slotColor, slotFn
	if not price then
		slotLabel, slotColor = L("p_slot_max"), TH.gray
	elseif cash() >= price then
		slotLabel, slotColor = L("p_slot_buy", abbr(price)), TH.orange
		slotFn = function()
			invoke("BuySlot")
		end
	else
		slotLabel, slotColor = L("p_slot_buy", abbr(price)), TH.gray
	end
	local b1 = button(sum, slotLabel, slotColor, UDim2.fromOffset(240, 46), slotFn)
	b1.Position = UDim2.fromOffset(14, 44)
	fit(b1, 18, 9)
	local b2 = button(sum, L("p_go_base"), TH.green, UDim2.fromOffset(240, 46), function()
		invoke("VisitBase", nil, nil, function(res)
			if res and res.ok then
				closePanel(false)
			end
		end)
	end)
	b2.Position = UDim2.fromOffset(266, 44)
	fit(b2, 18, 9)
	local b3 = button(sum, L("p_visit"), visitOpen and TH.cyan or TH.card, UDim2.fromOffset(240, 46), function()
		visitOpen = not visitOpen
		if visitOpen then
			visitList = nil
			task.spawn(function()
				local ok, res = pcall(function()
					return Request:InvokeServer("ListBases")
				end)
				if visitOpen then
					visitList = (ok and type(res) == "table" and res.ok and res.bases) or {}
					if current == "bots" then
						render()
					end
				end
			end)
		end
		render()
	end)
	b3.Position = UDim2.fromOffset(518, 44)
	fit(b3, 18, 9)

	-- envanter (sol) ve yerleştirilenler (sağ)
	text(c, { Position = UDim2.fromOffset(0, 106), Size = UDim2.fromOffset(372, 22), Font = FONT_TITLE, TextSize = 18, TextColor3 = TH.yellow,
		TextXAlignment = Enum.TextXAlignment.Left, Text = L("p_inventory") })
	text(c, { Position = UDim2.fromOffset(384, 106), Size = UDim2.fromOffset(376, 22), Font = FONT_TITLE, TextSize = 18, TextColor3 = TH.yellow,
		TextXAlignment = Enum.TextXAlignment.Left, Text = L("p_placed") })
	local inv = scroller(c, UDim2.fromOffset(372, 282), UDim2.fromOffset(0, 132))
	make("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, inv)
	local any = false
	for idx = #Config.BotOrder, 1, -1 do
		local id = Config.BotOrder[idx]
		local count = m.bots and m.bots[id] or 0
		if count > 0 then
			any = true
			local def = Config.Bots[id]
			local free = count - placedCount(m, id)
			local rc = RC(def.Rarity)
			local row = make("Frame", { Size = UDim2.new(1, -10, 0, 54), BackgroundColor3 = TH.card, LayoutOrder = #Config.BotOrder - idx }, inv)
			corner(row, 10)
			stroke(row, rc, 2)
			local chip = make("Frame", { Position = UDim2.fromOffset(8, 9), Size = UDim2.fromOffset(36, 36), BackgroundColor3 = def.Color }, row)
			corner(chip, 8)
			text(row, { Position = UDim2.fromOffset(52, 4), Size = UDim2.new(1, -176, 0, 22), TextSize = 17, TextColor3 = rc, TextXAlignment = Enum.TextXAlignment.Left,
				Text = N(def.Name) })
			text(row, { Position = UDim2.fromOffset(52, 28), Size = UDim2.new(1, -176, 0, 20), Font = FONT_REG, TextSize = 14, TextColor3 = TH.muted, TextXAlignment = Enum.TextXAlignment.Left,
				Text = L("p_free", free, count) .. " · $" .. num1(Config.BotIncome(id)) .. L("p_per_sec") })
			local label, color, fn = L("p_place"), TH.green, function()
				placeBot(id)
			end
			if free <= 0 then
				label, color, fn = L("p_none_free"), TH.gray, nil
			elseif not selSlot and not firstEmptySlot(m) then
				label, color, fn = L("p_no_slot_short"), TH.gray, nil
			end
			local pb = button(row, label, color, UDim2.fromOffset(110, 38), fn)
			pb.AnchorPoint = Vector2.new(1, 0.5)
			pb.Position = UDim2.new(1, -8, 0.5, 0)
			fit(pb, 15, 8)
		end
	end
	if not any then
		text(inv, { Size = UDim2.new(1, -10, 0, 60), Font = FONT_REG, TextSize = 16, TextColor3 = TH.muted, Text = L("p_no_bots") })
	end
	local slotsList = scroller(c, UDim2.fromOffset(376, 282), UDim2.fromOffset(384, 132))
	make("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, slotsList)
	for i = 1, (m.slots or 0) do
		local botId = m.placed and m.placed[tostring(i)]
		local def = botId and Config.Bots[botId]
		local row = make("TextButton", {
			Size = UDim2.new(1, -10, 0, 40), BackgroundColor3 = (selSlot == i) and TH.cardHi or TH.card, AutoButtonColor = false, Text = "", LayoutOrder = i,
		}, slotsList)
		corner(row, 10)
		stroke(row, (selSlot == i) and TH.yellow or (def and RC(def.Rarity) or TH.gray), (selSlot == i) and 3 or 1)
		text(row, { Position = UDim2.fromOffset(10, 0), Size = UDim2.fromOffset(70, 40), TextSize = 16, TextColor3 = TH.muted, TextXAlignment = Enum.TextXAlignment.Left,
			Text = L("p_slot", i) })
		if def then
			text(row, { Position = UDim2.fromOffset(80, 0), Size = UDim2.new(1, -190, 1, 0), TextSize = 16, TextColor3 = RC(def.Rarity), TextXAlignment = Enum.TextXAlignment.Left,
				Text = N(def.Name) .. "  $" .. num1(Config.BotIncome(botId)) .. L("p_per_sec") })
			local rb = button(row, L("p_remove"), TH.red, UDim2.fromOffset(86, 30), function()
				invoke("RemoveBot", i)
			end)
			rb.AnchorPoint = Vector2.new(1, 0.5)
			rb.Position = UDim2.new(1, -6, 0.5, 0)
			fit(rb, 14, 8)
		else
			text(row, { Position = UDim2.fromOffset(80, 0), Size = UDim2.new(1, -90, 1, 0), Font = FONT_REG, TextSize = 15, TextColor3 = TH.muted, TextXAlignment = Enum.TextXAlignment.Left,
				Text = (selSlot == i) and L("p_pick_bot") or L("p_empty") })
		end
		row.Activated:Connect(function()
			selSlot = (selSlot ~= i) and i or nil
			render()
		end)
	end

	-- üs ziyareti listesi (üstte açılır)
	if visitOpen then
		local ov = make("Frame", { Position = UDim2.fromOffset(0, 104), Size = UDim2.fromOffset(760, 312), BackgroundColor3 = TH.panel, ZIndex = 5 }, c)
		corner(ov, 12)
		stroke(ov, TH.cyan, 2)
		text(ov, { Position = UDim2.fromOffset(14, 6), Size = UDim2.fromOffset(500, 28), Font = FONT_TITLE, TextSize = 20, TextColor3 = TH.cyan, ZIndex = 6,
			TextXAlignment = Enum.TextXAlignment.Left, Text = L("p_visit") })
		local cb = button(ov, L("close"), TH.red, UDim2.fromOffset(40, 32), function()
			visitOpen = false
			render()
		end)
		cb.AnchorPoint = Vector2.new(1, 0)
		cb.Position = UDim2.new(1, -10, 0, 6)
		cb.ZIndex = 6
		local vl = scroller(ov, UDim2.new(1, -24, 1, -50), UDim2.fromOffset(12, 42))
		vl.ZIndex = 6
		make("UIListLayout", { Padding = UDim.new(0, 5) }, vl)
		if visitList == nil then
			text(vl, { Size = UDim2.new(1, -10, 0, 30), TextColor3 = TH.muted, ZIndex = 6, Text = L("loading") })
		elseif #visitList == 0 then
			text(vl, { Size = UDim2.new(1, -10, 0, 30), TextColor3 = TH.muted, ZIndex = 6, Text = L("p_no_bases") })
		else
			for _, bs in ipairs(visitList) do
				local vb = button(vl, tostring(bs.name) .. "   (" .. L("p_plot", bs.plot or 0) .. ")", TH.card, UDim2.new(1, -10, 0, 40), function()
					invoke("VisitBase", bs.userId, nil, function(res)
						if res and res.ok then
							closePanel(false)
						end
					end)
				end)
				vb.ZIndex = 6
				vb.TextSize = 17
			end
		end
	end
	live.bots()
end
live.bots = function()
	local refs = live.botRefs
	if not refs or not refs.bank or not refs.bank.Parent then
		return
	end
	local b = bankNow()
	refs.bank.Text = L("p_bank", abbr(b))
	setBtn(refs.collect, L("p_collect"), b >= 1 and TH.yellow or TH.gray)
end
sigs.bots = function()
	local m = M()
	local parts = { m.slots or 0, m.slotsBought or 0, tostring(selSlot), visitOpen and 1 or 0, visitList and #visitList or -1 }
	local price = Config.SlotPrices[(m.slotsBought or 0) + 1]
	table.insert(parts, price and ((cash() >= price) and "a" or "n") or "max")
	for i = 1, (m.slots or 0) do
		table.insert(parts, tostring(m.placed and m.placed[tostring(i)] or "-"))
	end
	for _, id in ipairs(Config.BotOrder) do
		table.insert(parts, m.bots and m.bots[id] or 0)
	end
	table.insert(parts, tostring(m.income or 0))
	return table.concat(parts, ",")
end

---------------------------------------------------------------- INDEX
local function indexStats(m)
	local d = 0
	for _, id in ipairs(Config.BotOrder) do
		if m.bots and (m.bots[id] or 0) > 0 then
			d = d + 1
		end
	end
	local total = #Config.BotOrder
	return d, total, math.floor(d * 100 / math.max(1, total))
end
local function indexRewardText(r)
	local s = "$" .. abbr(r.Cash or 0)
	if r.Cosmetic then
		local cosmetic = Config.Cosmetics[r.Cosmetic]
		s = s .. " + " .. L(cosmetic and cosmetic.Kind == "Effect" and "p_idx_effect" or "p_idx_skin")
	end
	if r.Title then
		s = s .. " + " .. L("p_idx_title")
	end
	return s
end
builders.index = function(c)
	local m = M()
	local d, total, pct = indexStats(m)
	text(c, { Position = UDim2.fromOffset(0, 0), Size = UDim2.fromOffset(320, 26), TextSize = 19, TextColor3 = TH.cyan, TextXAlignment = Enum.TextXAlignment.Left,
		Text = L("p_idx_found", d, total, pctText(pct)) })
	local back = make("Frame", { Position = UDim2.fromOffset(0, 30), Size = UDim2.fromOffset(320, 22), BackgroundColor3 = TH.bg }, c)
	corner(back, 11)
	local fill = make("Frame", { Size = UDim2.fromScale(math.clamp(d / math.max(1, total), 0, 1), 1), BackgroundColor3 = TH.cyan }, back)
	corner(fill, 11)
	for i, r in ipairs(Config.IndexRewards) do
		local claimed = m.indexClaimed and m.indexClaimed[tostring(r.Pct)] == true
		local ready = (not claimed) and pct >= r.Pct
		local label, color, fn
		if claimed then
			label, color = "✓ " .. pctText(r.Pct) .. "\n" .. L("p_claimed"), TH.gray
		elseif ready then
			label, color = L("p_claim") .. " " .. pctText(r.Pct) .. "\n" .. indexRewardText(r), TH.green
			fn = function()
				invoke("ClaimIndex", r.Pct)
			end
		else
			label, color = pctText(r.Pct) .. "\n" .. indexRewardText(r), TH.card
		end
		local b = button(c, label, color, UDim2.fromOffset(100, 52), fn)
		b.Position = UDim2.fromOffset(336 + (i - 1) * 108, 0)
		b.TextSize = 14
		b.TextWrapped = true
		if not ready and not claimed then
			stroke(b, TH.gray, 1)
		end
	end
	local scroll = scroller(c, UDim2.fromOffset(760, 350), UDim2.fromOffset(0, 62))
	make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, scroll)
	for gi, rar in ipairs(Config.RarityOrder) do
		local ids = Config.BotsOfRarity(rar)
		if #ids > 0 then
			local got = 0
			for _, id in ipairs(ids) do
				if m.bots and (m.bots[id] or 0) > 0 then
					got = got + 1
				end
			end
			local group = make("Frame", { Size = UDim2.new(1, -10, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = gi }, scroll)
			make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, group)
			text(group, { Size = UDim2.new(1, 0, 0, 22), LayoutOrder = 1, TextSize = 17, TextColor3 = RC(rar), TextXAlignment = Enum.TextXAlignment.Left,
				Text = RN(rar) .. "  " .. got .. "/" .. #ids .. "  ·  $" .. num1(Config.BaseIncome * Config.Rarities[rar].Income) .. L("p_per_sec") })
			local grid = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2 }, group)
			make("UIGridLayout", { CellSize = UDim2.fromOffset(116, 120), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
			for ci, id in ipairs(ids) do
				local def = Config.Bots[id]
				local count = m.bots and m.bots[id] or 0
				local known = count > 0
				local card = make("Frame", { BackgroundColor3 = TH.card, LayoutOrder = ci }, grid)
				corner(card, 10)
				stroke(card, known and RC(rar) or TH.gray, known and 2 or 1)
				local holder = make("Frame", { Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 0, 66), BackgroundColor3 = Color3.fromRGB(56, 66, 100) }, card)
				corner(holder, 8)
				makeViewport(holder, UDim2.fromScale(1, 1), UDim2.new(), "bot", id, nil, false, not known, "panel")
				local nm = text(card, { Position = UDim2.fromOffset(4, 72), Size = UDim2.new(1, -8, 0, 22), TextSize = 15, TextColor3 = known and RC(rar) or TH.muted,
					Text = known and N(def.Name) or "???" })
				fit(nm, 15, 8)
				text(card, { Position = UDim2.fromOffset(4, 96), Size = UDim2.new(1, -8, 0, 18), Font = FONT_REG, TextSize = 12, TextColor3 = known and TH.green or TH.muted,
					Text = known and ("$" .. num1(Config.BotIncome(id)) .. L("p_per_sec") .. " · x" .. count) or "$?" })
			end
		end
	end
end
sigs.index = function()
	local m = M()
	local parts = {}
	for _, id in ipairs(Config.BotOrder) do
		table.insert(parts, (m.bots and (m.bots[id] or 0) > 0) and "1" or "0")
	end
	for _, r in ipairs(Config.IndexRewards) do
		table.insert(parts, (m.indexClaimed and m.indexClaimed[tostring(r.Pct)]) and "c" or "n")
	end
	return table.concat(parts, "")
end

---------------------------------------------------------------- ÖDÜLLER (günlük oynama süresi)
local function playSeconds()
	local pt = M().playtime or {}
	return (pt.seconds or 0) + (os.clock() - recvAt)
end
local rwRefs = nil
builders.rewards = function(c)
	local m = M()
	local pt = m.playtime or { claimed = {} }
	rwRefs = { cards = {} }
	rwRefs.head = text(c, { Size = UDim2.fromOffset(760, 26), TextSize = 18, TextColor3 = TH.cyan, TextXAlignment = Enum.TextXAlignment.Left, Text = "" })
	for i, r in ipairs(Config.PlaytimeRewards) do
		local col = (i - 1) % 4
		local row = math.floor((i - 1) / 4)
		local emoji, line, lcol = rewardInfo(r.Kind, r.Amount, nil)
		local card = make("TextButton", {
			Position = UDim2.fromOffset(col * 192, 32 + row * 128), Size = UDim2.fromOffset(182, 118), BackgroundColor3 = TH.card, AutoButtonColor = false, Text = "",
		}, c)
		corner(card, 12)
		local st = stroke(card, TH.gray, 2)
		text(card, { Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -20, 0, 20), Font = FONT_REG, TextSize = 14, TextColor3 = TH.muted, TextXAlignment = Enum.TextXAlignment.Left,
			Text = L("p_minutes", r.Minutes) })
		text(card, { Position = UDim2.fromOffset(0, 22), Size = UDim2.new(1, 0, 0, 36), TextSize = 30, Text = emoji })
		local ln = text(card, { Position = UDim2.fromOffset(6, 58), Size = UDim2.new(1, -12, 0, 28), TextSize = 17, TextColor3 = lcol, Text = line })
		fit(ln, 17, 9)
		local status = text(card, { Position = UDim2.fromOffset(6, 88), Size = UDim2.new(1, -12, 0, 26), TextSize = 19, Text = "" })
		card.Activated:Connect(function()
			local cl = M().playtime and M().playtime.claimed
			if not (cl and cl[i]) and playSeconds() >= r.Minutes * 60 then
				invoke("ClaimPlaytime", i)
			end
		end)
		table.insert(rwRefs.cards, { card = card, stroke = st, status = status, state = nil, index = i })
	end
	live.rewards()
end
live.rewards = function()
	if not rwRefs or not rwRefs.head or not rwRefs.head.Parent then
		return
	end
	local m = M()
	local cl = m.playtime and m.playtime.claimed or {}
	local secs = playSeconds()
	rwRefs.head.Text = L("p_rw_head", mmss(secs))
	for _, e in ipairs(rwRefs.cards) do
		local r = Config.PlaytimeRewards[e.index]
		local claimed = cl[e.index] == true
		local left = r.Minutes * 60 - secs
		local stt = claimed and "done" or ((left <= 0) and "ready" or "wait")
		if stt == "wait" then
			e.status.Text = mmss(left)
		end
		if stt ~= e.state then
			e.state = stt
			if e.tween then
				e.tween:Cancel()
				e.tween = nil
			end
			e.stroke.Thickness = 2
			if stt == "done" then
				e.status.Text = "✓"
				e.status.TextColor3 = TH.green
				e.stroke.Color = TH.green
				e.card.BackgroundColor3 = TH.bg
			elseif stt == "ready" then
				e.status.Text = L("p_rw_claim")
				e.status.TextColor3 = TH.yellow
				e.stroke.Color = TH.yellow
				e.card.BackgroundColor3 = TH.cardHi
				e.tween = TweenService:Create(e.stroke, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Thickness = 6 })
				e.tween:Play()
			else
				e.status.TextColor3 = TH.text
				e.stroke.Color = TH.gray
				e.card.BackgroundColor3 = TH.card
			end
		end
	end
end
sigs.rewards = function()
	local m = M()
	local cl = m.playtime and m.playtime.claimed or {}
	local parts = { m.rebirths or 0 }
	for i = 1, #Config.PlaytimeRewards do
		table.insert(parts, cl[i] and "1" or "0")
	end
	return table.concat(parts, ",")
end

---------------------------------------------------------------- GİRİŞ (haftalık)
builders.weekly = function(c)
	local m = M()
	local w = m.weekly or {}
	local day = math.clamp(w.day or 1, 1, 7)
	local avail = w.available == true
	text(c, { Size = UDim2.fromOffset(760, 28), TextSize = 19, TextColor3 = TH.cyan, TextXAlignment = Enum.TextXAlignment.Left,
		Text = L("p_wk_streak", w.streak or 0) })
	for i, r in ipairs(Config.WeeklyRewards) do
		local emoji, line, lcol = rewardInfo(r.Kind, r.Amount, r.Cosmetic)
		local claimed = avail and (i < day) or ((not avail) and i <= day)
		local today = avail and i == day
		local special = (i == #Config.WeeklyRewards)
		local card = make("Frame", { Position = UDim2.fromOffset((i - 1) * 110, 36), Size = UDim2.fromOffset(100, 250), BackgroundColor3 = claimed and TH.bg or (today and TH.cardHi or TH.card) }, c)
		corner(card, 12)
		stroke(card, today and TH.yellow or (special and TH.orange or (claimed and TH.green or TH.gray)), (today or special) and 4 or 2)
		text(card, { Position = UDim2.fromOffset(4, 8), Size = UDim2.new(1, -8, 0, 24), TextSize = 18, TextColor3 = special and TH.orange or TH.yellow, Text = L("p_wk_day", i) })
		text(card, { Position = UDim2.fromOffset(0, 40), Size = UDim2.new(1, 0, 0, 50), TextSize = 40, Text = emoji })
		local ln = text(card, { Position = UDim2.fromOffset(4, 98), Size = UDim2.new(1, -8, 0, 70), TextSize = 16, TextColor3 = lcol, Text = line })
		fit(ln, 16, 8)
		if special then
			text(card, { Position = UDim2.fromOffset(4, 176), Size = UDim2.new(1, -8, 0, 22), TextSize = 14, TextColor3 = TH.orange, Text = L("p_wk_special") })
		end
		local status = claimed and "✓" or (today and L("p_wk_today") or "")
		text(card, { Position = UDim2.fromOffset(4, 212), Size = UDim2.new(1, -8, 0, 30), TextSize = 22, TextColor3 = claimed and TH.green or TH.yellow, Text = status })
	end
	text(c, { Position = UDim2.fromOffset(0, 296), Size = UDim2.fromOffset(760, 24), Font = FONT_REG, TextSize = 15, TextColor3 = TH.muted, Text = L("p_wk_tip") })
	local label, color, fn
	if avail then
		label, color = L("p_wk_claim", day), TH.green
		fn = function()
			invoke("ClaimWeekly")
		end
	else
		label, color = L("p_wk_done"), TH.gray
	end
	local b = button(c, label, color, UDim2.fromOffset(420, 64), fn)
	b.AnchorPoint = Vector2.new(0.5, 0)
	b.Position = UDim2.fromOffset(380, 340)
	b.TextSize = 24
	fit(b, 24, 10)
end
sigs.weekly = function()
	local w = M().weekly or {}
	return table.concat({ tostring(w.available), w.day or 0, w.streak or 0, M().rebirths or 0 }, ",")
end

---------------------------------------------------------------- sol dock + sağ ödül düğmeleri (Main'in çerçevelerine yerleşir)
local dockDots = {}
local function addDot(btn)
	local d = make("Frame", { Name = "Notice", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -4, 0, 4), Size = UDim2.fromOffset(14, 14), BackgroundColor3 = TH.red, Visible = false, ZIndex = 3 }, btn)
	corner(d, 7)
	return d
end
local rewardsBtn, rewardsStroke, weeklyDot, rewardsPulse = nil, nil, nil, nil
local function updateRewardButtons()
	if not rewardsBtn then
		return
	end
	local m = M()
	local cl = m.playtime and m.playtime.claimed or {}
	local secs = playSeconds()
	local ready, bestLeft, allDone = false, nil, true
	for i, r in ipairs(Config.PlaytimeRewards) do
		if not cl[i] then
			allDone = false
			local left = r.Minutes * 60 - secs
			if left <= 0 then
				ready = true
			elseif not bestLeft or left < bestLeft then
				bestLeft = left
			end
		end
	end
	rewardsBtn.Notice.Visible = ready
	if ready then
		setBtn(rewardsBtn, L("p_rewards_claim"), TH.yellow)
		if not rewardsPulse then
			rewardsPulse = TweenService:Create(rewardsStroke, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Thickness = 5 })
			rewardsPulse:Play()
		end
	else
		if rewardsPulse then
			rewardsPulse:Cancel()
			rewardsPulse = nil
			rewardsStroke.Thickness = 0
		end
		if bestLeft then
			setBtn(rewardsBtn, L("p_rewards_in", mmss(bestLeft)), TH.card)
		else
			setBtn(rewardsBtn, L("p_rewards_done"), TH.gray)
		end
	end
	if weeklyDot then
		weeklyDot.Visible = (m.weekly ~= nil and m.weekly.available == true)
	end
end
local function updateDots()
	local m = M()
	if dockDots.bots then
		dockDots.bots.Visible = bankNow() >= 1
	end
	if dockDots.index then
		local _, _, pct = indexStats(m)
		local any = false
		for _, r in ipairs(Config.IndexRewards) do
			if pct >= r.Pct and not (m.indexClaimed and m.indexClaimed[tostring(r.Pct)]) then
				any = true
			end
		end
		dockDots.index.Visible = any
	end
	if dockDots.rebirth then
		dockDots.rebirth.Visible = (m.power or 0) >= (m.rebirthCost or math.huge)
	end
end

task.spawn(function()
	local main = pg:WaitForChild("RescueRobotUI")
	main:GetAttributeChangedSignal("ProgressClose"):Connect(function()
		closePanel(false)
	end)
	local menu = main:WaitForChild("Menu")
	local drawer = menu:WaitForChild("Drawer")
	local dock = drawer:WaitForChild("ProgressDock")
	local quick = menu:WaitForChild("Quick")
	local Hud = require(script.Parent:WaitForChild("RescueHud"))
	local defs = {
		{ "tanks", "p_dock_tanks", TH.orange },
		{ "bots", "p_dock_bots", TH.green },
		{ "rebirth", "p_dock_rebirth", TH.purple },
		{ "cosmetics", "p_dock_cos", TH.pink },
		{ "index", "p_dock_index", TH.cyan },
	}
	for i, d in ipairs(defs) do
		local b = button(d[1] == "rebirth" and quick or dock, L(d[2]), d[3], UDim2.fromOffset(91, 44), function()
			toggle(d[1])
		end)
		b.LayoutOrder = i
		if d[1] == "rebirth" then
			Hud.tile(b, d[1], 4)
		else
			fit(b, 18, 9)
		end
		dockDots[d[1]] = addDot(b)
	end
	local rc = drawer:WaitForChild("RewardCol")
	rewardsBtn = button(rc, L("p_rewards_done"), TH.gray, UDim2.fromOffset(200, 56), function()
		toggle("rewards")
	end)
	addDot(rewardsBtn)
	rewardsBtn.LayoutOrder = 1
	fit(rewardsBtn, 20, 10)
	rewardsStroke = stroke(rewardsBtn, TH.text, 0)
	local wb = button(rc, L("p_weekly_btn"), TH.cyan, UDim2.fromOffset(200, 56), function()
		toggle("weekly")
	end)
	wb.LayoutOrder = 2
	fit(wb, 20, 10)
	weeklyDot = addDot(wb)
	weeklyDot.Position = UDim2.new(1, -6, 0, 6)
	updateRewardButtons()
	updateDots()
end)

---------------------------------------------------------------- tezgâh etiketleri + HUD
local function benchText(i)
	local b = Config.Benches[i]
	if not b then
		return ""
	end
	local m = M()
	local open
	if b.Pass then
		open = hasPass(b.Pass)
		if not open then
			return L("p_bench_premium")
		end
	else
		open = (m.rebirths or 0) >= b.Rebirths
		if not open then
			return L("p_bench_label_locked", b.Rebirths)
		end
	end
	local mult = m.rebirthMult or Config.RebirthMult(m.rebirths or 0)
	local tank = Config.Tanks[m.tank or "starter"] or Config.Tanks.starter
	return L("p_bench_label", i, abbr(b.Power * mult * tank.PowerMult))
end
local function applyBenchLabel(bb)
	local idx = bb:GetAttribute("Bench")
	local label = bb:FindFirstChild("Label")
	if label and label:IsA("TextLabel") and idx then
		label.Text = benchText(idx)
	end
end
local function updateBenchLabels()
	for _, bb in ipairs(CollectionService:GetTagged("BenchLabel")) do
		applyBenchLabel(bb)
	end
end
CollectionService:GetInstanceAddedSignal("BenchLabel"):Connect(function(bb)
	task.defer(applyBenchLabel, bb)
end)

local benchHud = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -24), Size = UDim2.fromOffset(440, 58),
	BackgroundColor3 = TH.panel, BackgroundTransparency = 0.05, Visible = false,
}, gui)
corner(benchHud, 14)
stroke(benchHud, TH.orange, 3)
local benchText1 = text(benchHud, { Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -24, 1, 0), TextSize = 22, TextColor3 = TH.orange, Text = "" })
fit(benchText1, 22, 10)
local lastBenchAt = 0
task.spawn(function()
	local ev = Remotes:WaitForChild("Bench")
	ev.OnClientEvent:Connect(function(info)
		if type(info) ~= "table" or (state and state.run) then
			benchHud.Visible = false
			return
		end
		lastBenchAt = os.clock()
		benchHud.Visible = true
		benchText1.Text = L("p_bench_hud", abbr(info.gain or 0), abbr(info.power or 0))
	end)
end)

---------------------------------------------------------------- nadir robot duyuru şeridi
local banner = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.28, -60), Size = UDim2.fromOffset(660, 62),
	BackgroundColor3 = TH.panel, Visible = false, ZIndex = 10,
}, gui)
corner(banner, 16)
local bannerStroke = stroke(banner, TH.yellow, 4)
local bannerText = text(banner, { Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -28, 1, 0), TextSize = 26, ZIndex = 11, Text = "" })
fit(bannerText, 26, 11)
local bannerSeq = 0
local function showBanner(msg, color)
	bannerSeq = bannerSeq + 1
	local my = bannerSeq
	bannerText.Text = msg
	bannerText.TextColor3 = color
	bannerStroke.Color = color
	banner.Visible = true
	banner.Position = UDim2.new(0.5, 0, 0.28, -60)
	TweenService:Create(banner, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.new(0.5, 0, 0.28, 0) }):Play()
	task.delay(4, function()
		if bannerSeq == my then
			TweenService:Create(banner, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.new(0.5, 0, 0.28, -80) }):Play()
			task.delay(0.32, function()
				if bannerSeq == my then
					banner.Visible = false
				end
			end)
		end
	end)
end

---------------------------------------------------------------- kutu açılış kartı
local crate = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.48), Size = UDim2.fromOffset(380, 340),
	BackgroundColor3 = TH.panel, Visible = false, ZIndex = 20,
}, gui)
corner(crate, 20)
local crateStroke = stroke(crate, TH.yellow, 4)
local crateScale = make("UIScale", { Scale = 1 }, crate)
local crateTitle = text(crate, { Position = UDim2.fromOffset(16, 10), Size = UDim2.new(1, -32, 0, 34), Font = FONT_TITLE, TextSize = 28, TextColor3 = TH.yellow, ZIndex = 21, Text = "" })
local crateView = make("Frame", { Position = UDim2.fromOffset(40, 50), Size = UDim2.fromOffset(300, 120), BackgroundColor3 = TH.view, ZIndex = 21 }, crate)
corner(crateView, 14)
local crateName = text(crate, { Position = UDim2.fromOffset(16, 176), Size = UDim2.new(1, -32, 0, 40), Font = FONT_TITLE, TextSize = 30, ZIndex = 21, Text = "" })
fit(crateName, 30, 12)
local crateRar = text(crate, { Position = UDim2.fromOffset(16, 218), Size = UDim2.new(1, -32, 0, 24), TextSize = 20, ZIndex = 21, Text = "" })
local crateDup = text(crate, { Position = UDim2.fromOffset(16, 244), Size = UDim2.new(1, -32, 0, 26), Font = FONT_REG, TextSize = 16, TextColor3 = TH.muted, ZIndex = 21, Text = "" })
local crateOk = button(crate, L("great"), TH.yellow, UDim2.fromOffset(200, 48), function()
	crate.Visible = false
	spinRemove("crate")
end)
crateOk.AnchorPoint = Vector2.new(0.5, 1)
crateOk.Position = UDim2.new(0.5, 0, 1, -14)
crateOk.ZIndex = 21
local crateSeq = 0
local function showCrate(args)
	local kind, id, rarity, dup = args[1], args[2], args[3], tonumber(args[4]) or 0
	crateSeq = crateSeq + 1
	local my = crateSeq
	spinRemove("crate")
	for _, ch in ipairs(crateView:GetChildren()) do
		ch:Destroy()
	end
	local rc = RC(rarity)
	local name = "?"
	if kind == "bot" and Config.Bots[id] then
		name = N(Config.Bots[id].Name)
	elseif Config.Cosmetics[id] then
		name = N(Config.Cosmetics[id].Name)
	end
	crateTitle.Text = L(kind == "bot" and "p_crate_bot" or (kind == "effect" and "p_crate_effect" or "p_crate_skin"))
	crateName.Text = ""
	crateRar.Text = ""
	crateDup.Text = ""
	crateStroke.Color = TH.yellow
	crate.Visible = true
	crateScale.Scale = 0.6
	crate.Rotation = 0
	TweenService:Create(crateScale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	local q = text(crateView, { Size = UDim2.fromScale(1, 1), TextSize = 70, TextColor3 = TH.yellow, ZIndex = 22, Text = "?" })
	task.spawn(function()
		-- kısa "karıştırma": nadirlik renkleri hızla döner
		local t0 = os.clock()
		local i = 0
		while os.clock() - t0 < 0.9 and crateSeq == my do
			i = i + 1
			local rr = Config.RarityOrder[(i % #Config.RarityOrder) + 1]
			q.TextColor3 = RC(rr)
			crateStroke.Color = RC(rr)
			crate.Rotation = (i % 2 == 0) and 2 or -2
			task.wait(0.07)
		end
		if crateSeq ~= my then
			return
		end
		crate.Rotation = 0
		q:Destroy()
		crateStroke.Color = rc
		crateName.Text = name
		crateName.TextColor3 = rc
		crateRar.Text = RN(rarity)
		crateRar.TextColor3 = rc
		if dup > 0 then
			crateDup.Text = L("p_crate_dup", abbr(dup))
			crateDup.TextColor3 = TH.green
		end
		if kind == "bot" and Config.Bots[id] then
			makeViewport(crateView, UDim2.fromScale(1, 1), UDim2.new(), "bot", id, nil, true, false, "crate")
		elseif kind == "skin" and Config.Cosmetics[id] then
			local cd = Config.Cosmetics[id]
			makeViewport(crateView, UDim2.fromScale(1, 1), UDim2.new(), "tank", M().tank or "starter",
				{ drive = "road_wheels", paint = cd.Color, paintMaterial = cd.Material or Enum.Material.SmoothPlastic }, true, false, "crate")
		else
			local cd = Config.Cosmetics[id]
			local orb = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(80, 80),
				BackgroundColor3 = cd and cd.Color or rc, ZIndex = 22 }, crateView)
			corner(orb, 40)
			stroke(orb, TH.text, 2)
		end
		crateScale.Scale = 1.12
		TweenService:Create(crateScale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		task.wait(10)
		if crateSeq == my then
			crate.Visible = false
			spinRemove("crate")
		end
	end)
end

---------------------------------------------------------------- bildirimler (x_ anahtarları)
Remotes:WaitForChild("Notify").OnClientEvent:Connect(function(key, args)
	args = type(args) == "table" and args or {}
	if key == "x_bot" then
		local def = Config.Bots[args[1]]
		if def then
			local rarity = args[2] or def.Rarity
			local msg = (args[3] == true) and L("p_new_bot", N(def.Name), RN(rarity)) or L("p_bot_again", N(def.Name), RN(rarity))
			pToast(msg, RC(rarity))
		end
	elseif key == "x_rare" then
		local def = Config.Bots[args[2]]
		local rarity = args[3] or (def and def.Rarity) or "legendary"
		showBanner(L("p_rare_announce", tostring(args[1]), RN(rarity), def and N(def.Name) or "?"), RC(rarity))
	elseif key == "x_crate" then
		showCrate(args)
	end
end)

---------------------------------------------------------------- sohbet etiketleri
pcall(function()
	TextChatService.OnIncomingMessage = function(message)
		local src = message.TextSource
		if not src then
			return nil
		end
		local plr = Players:GetPlayerByUserId(src.UserId)
		if not plr then
			return nil
		end
		local prem = plr:GetAttribute("Premium")
		local tag = nil
		if prem == "mvp" then
			tag = '<font color="#50E6FF">[MVP]</font> '
		elseif prem == "vip" then
			tag = '<font color="#FFCD3C">[VIP]</font> '
		end
		if not tag then
			return nil
		end
		local props = Instance.new("TextChatMessageProperties")
		props.PrefixText = tag .. (message.PrefixText or "")
		return props
	end
end)

---------------------------------------------------------------- harita etiketleri (oyuncunun dili)
local function translateBaseLabel(d)
	if not d:IsA("TextLabel") then
		return
	end
	local botId = d:GetAttribute("Bot")
	local base = d:GetAttribute("Base")
	local translated
	if botId then
		local bot = Config.Bots[botId]
		local rarity = bot and Config.Rarities[bot.Rarity]
		if bot and rarity then
			translated = L("base_bot_info", N(bot.Name), N(rarity.Name), tostring(Config.BotIncome(botId)))
		end
	elseif base == "empty" then
		translated = L("base_empty_label")
	elseif base == "owner" then
		translated = L("base_owner_label", d:GetAttribute("Owner") or "")
	end
	if translated and d.Text ~= translated then
		d.Text = translated
	end
end

local function watchBaseLabel(d)
	if not d:IsA("TextLabel") then
		return
	end
	translateBaseLabel(d)
	d:GetAttributeChangedSignal("Bot"):Connect(function()
		translateBaseLabel(d)
	end)
	d:GetAttributeChangedSignal("Base"):Connect(function()
		translateBaseLabel(d)
	end)
	d:GetAttributeChangedSignal("Owner"):Connect(function()
		translateBaseLabel(d)
	end)
	d:GetPropertyChangedSignal("Text"):Connect(function()
		-- Sunucu metni temizlediğinde Bot özniteliği hâlâ durabilir.
		if d.Text ~= "" and d.Text ~= "🔒" then
			translateBaseLabel(d)
		end
	end)
end

task.spawn(function()
	local bases = workspace:WaitForChild("Bases", 60)
	if not bases then
		return
	end
	for _, d in ipairs(bases:GetDescendants()) do
		watchBaseLabel(d)
	end
	bases.DescendantAdded:Connect(function(d)
		task.defer(watchBaseLabel, d)
	end)
end)

---------------------------------------------------------------- liderlik panosu etiketleri
local function translateBoard(d)
	if not d:IsA("TextLabel") then
		return
	end
	if lang == "tr" and d.Name == "Title" then
		local tr = d:GetAttribute("TitleTr")
		if tr then
			d.Text = tr
		end
	elseif d.Name == "Sub" then
		local global = d:GetAttribute("Global")
		if global ~= nil then
			d.Text = L(global and "board_global" or "board_server")
		end
	elseif d:GetAttribute("Minutes") then
		local minutes = string.match(d.Text, "^(.*) dk$")
		if minutes then
			d.Text = L("board_minutes", minutes)
		end
	end
end

local function watchBoardLabel(d)
	if not d:IsA("TextLabel") then
		return
	end
	translateBoard(d)
	d:GetAttributeChangedSignal("TitleTr"):Connect(function()
		translateBoard(d)
	end)
	d:GetAttributeChangedSignal("Global"):Connect(function()
		translateBoard(d)
	end)
	d:GetAttributeChangedSignal("Minutes"):Connect(function()
		translateBoard(d)
	end)
	d:GetPropertyChangedSignal("Text"):Connect(function()
		translateBoard(d)
	end)
end
task.spawn(function()
	local boards = workspace:WaitForChild("Leaderboards", 60)
	if not boards then
		return
	end
	for _, d in ipairs(boards:GetDescendants()) do
		watchBoardLabel(d)
	end
	boards.DescendantAdded:Connect(function(d)
		task.defer(watchBoardLabel, d)
	end)
end)

---------------------------------------------------------------- durum
local function onState(s)
	state = s
	recvAt = os.clock()
	updateBenchLabels()
	updateRewardButtons()
	updateDots()
	if s.run then
		closePanel(true)
		benchHud.Visible = false
		return
	end
	if current then
		local sg = sigs[current]
		if sg and sg() == lastSig then
			if live[current] then
				live[current]()
			end
		else
			render()
		end
	end
end
Remotes:WaitForChild("State").OnClientEvent:Connect(onState)
task.spawn(function()
	for _ = 1, 30 do
		task.wait(2)
		if state then
			return
		end
		local ok, res = pcall(function()
			return Request:InvokeServer("GetState")
		end)
		if ok and type(res) == "table" and res.ok and res.state and not state then
			onState(res.state)
			return
		end
	end
end)

-- saniyelik döngü: geri sayımlar, banka, tezgâh HUD zaman aşımı
task.spawn(function()
	while true do
		task.wait(1)
		if state then
			updateRewardButtons()
			updateDots()
			if current and live[current] then
				live[current]()
			end
		end
		if benchHud.Visible and os.clock() - lastBenchAt > 3 then
			benchHud.Visible = false
		end
	end
end)
