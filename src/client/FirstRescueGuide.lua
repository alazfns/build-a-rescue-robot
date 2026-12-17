-- The guide reads the public HUD state and the player's own parked vehicle.
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local player = Players.LocalPlayer

local WINDOW_SECONDS = 180
local copy = {
	en = {
		find = "Follow the arrow to your vehicle.",
		away = "Find the parking bay at your base.",
		board = "Choose “Board vehicle”.",
		move = "Drive forward to reach Mars.",
		scan = "Drive toward a stronger signal.",
		dig = "Move closer and choose “Excavate”.",
		deliver = "Use “Deliver” at the green tower.",
		place = "Pick a robot below. Use an empty stand at your base.",
		close = "Hide tips",
	},
	tr = {
		find = "Oku takip edip aracına git.",
		away = "Adının yazdığı üssün park yerini bul.",
		board = "“Araca bin” düğmesine bas.",
		move = "Mars’a gitmek için ileri sür.",
		scan = "Sinyal güçlenene kadar ilerle.",
		dig = "Biraz daha yaklaş ve kazı yap.",
		deliver = "Robotu yeşil kulede teslim et.",
		place = "Alttan bir robot seç. Üssünde boş bir standa koy.",
		close = "İpuçlarını gizle",
	},
}

local Guide = {}

function Guide.mount(gui, lang, theme, read)
	local words = copy[lang] or copy.en
	local deadline = os.clock() + WINDOW_SECONDS
	local eligible, closed = nil, false
	local card = Instance.new("Frame")
	card.Name = "FirstRescueGuide"
	card.AnchorPoint = Vector2.new(0.5, 0)
	card.Size = UDim2.fromOffset(484, 60)
	card.BackgroundColor3 = theme.bg
	card.BackgroundTransparency = 0.12
	card.Visible = false
	card.Parent = gui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = card

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromOffset(14, 0)
	label.Size = UDim2.new(1, -70, 1, 0)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextWrapped = true
	label.TextSize = 21
	label.Font = Enum.Font.GothamBold
	label.TextColor3 = theme.text
	label.Parent = card

	local arrow = Instance.new("TextLabel")
	arrow.Name = "Direction"
	arrow.Size = UDim2.fromOffset(36, 36)
	arrow.Position = UDim2.fromOffset(8, 12)
	arrow.BackgroundTransparency = 1
	arrow.TextColor3 = theme.cyan
	arrow.TextSize = 30
	arrow.Font = Enum.Font.GothamBold
	arrow.Text = "↑"
	arrow.Parent = card

	local close = Instance.new("TextButton")
	close.Name = words.close
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.fromScale(1, 0)
	close.Size = UDim2.fromOffset(60, 60)
	close.BackgroundTransparency = 1
	close.Text = "×"
	close.TextSize = 32
	close.TextColor3 = theme.muted
	close.Parent = card

	local marker = Instance.new("Highlight")
	marker.Name = "ParkedVehicleGuide"
	marker.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	marker.FillTransparency = 1
	marker.OutlineColor = theme.cyan
	marker.Enabled = false
	marker.Parent = workspace

	local function finish()
		if closed then return end
		closed = true
		card:Destroy()
		marker:Destroy()
	end
	close.Activated:Connect(finish)

	local function isEligible(state)
		if eligible == nil and state then
			local placed = state.major and state.major.placed
			eligible = (state.totalRescued or 0) == 0 and (state.missionsCompleted or 0) == 0
				and (not placed or next(placed) == nil)
		end
		return eligible == true
	end

	local function refresh()
		local state, covered, top = read()
		if not state then return end
		local placed = state.major and state.major.placed
		if not isEligible(state) or (placed and next(placed) ~= nil) then
			finish()
			return
		end

		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local stage, vehicle
		if not covered and root and humanoid and humanoid.Health > 0 then
			local run = state.run
			if run then
				if run.missionId == "rubble_run" and not run.completed then
					if run.carrying > 0 then
						stage = "deliver"
					else
						stage = player:GetAttribute("MarsSignal") == 3 and "dig" or "scan"
					end
				end
			elseif state.boarded then
				stage = "move"
			elseif (state.totalRescued or 0) > 0 then
				stage = "place"
			else
				stage = "away"
				for _, chassis in ipairs(CollectionService:GetTagged("ParkedVehicle")) do
					if chassis:IsDescendantOf(workspace) and chassis:GetAttribute("OwnerId") == player.UserId then
						if (root.Position - chassis.Position).Magnitude <= 10 then
							stage = "board"
						else
							stage, vehicle = "find", chassis
						end
						break
					end
				end
			end
		end

		-- Yön oku yalnız kendi aracına bakar. Kazı noktaları istemciye gelmez.
		local camera = workspace.CurrentCamera
		arrow.Visible = vehicle ~= nil and camera ~= nil
		if arrow.Visible then
			local delta = vehicle.Position - root.Position
			local look = camera.CFrame.LookVector
			local yaw = math.atan2(delta.X, -delta.Z) - math.atan2(look.X, -look.Z)
			arrow.Rotation = math.deg(yaw)
		end
		marker.Adornee = vehicle and vehicle.Parent
		marker.Enabled = vehicle ~= nil
		card.Visible = stage ~= nil
		if stage then
			card.Position = UDim2.new(0.5, 0, 0, top + 6)
			local inset = arrow.Visible and 52 or 14
			label.Position = UDim2.fromOffset(inset, 0)
			label.Size = UDim2.new(1, -inset - 62, 1, 0)
			label.Text = words[stage]
		end
	end

	task.spawn(function()
		while not closed and os.clock() < deadline do
			refresh()
			if not closed then task.wait(0.2) end
		end
		finish()
	end)

	return function()
		-- Keep the two old tutorial toasts quiet during this window, including after dismissal.
		return os.clock() < deadline and isEligible(read())
	end
end

return Guide
