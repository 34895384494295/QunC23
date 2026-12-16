-- ESP.lua : ESP (highlight + name/health/distance tag), Car speed, Silent aim, Aimbot, No recoil, Mute gun sounds, Instant reload, Rapid fire, Car color, Instant prompts, Tracer color and Gun sound.
-- Generic: relies only on Players, Humanoid, Head and VehicleSeat/Seat. No game-specific values.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

-- Nothing is written to the console: the script's own messages go nowhere (only Debug() prints, on request).
local function quietLog() end

local Config = {
	Enabled = true, -- ESP
	ToggleKey = Enum.KeyCode.RightShift, -- toggles ESP
	MaxDistance = 1500, -- studs
	HideAllies = true, -- ignored when the game has no teams
	UseTeamColor = true, -- falls back to EnemyColor when the player has no team
	EnemyColor = Color3.fromRGB(255, 60, 60),
	FillTransparency = 0.85, -- lighter body fill: less of the screen covered on a phone
	OutlineTransparency = 0,
	ShowName = true,
	ShowHealth = false, -- health bar removed from the ESP layout
	ShowCornerBox = true,
	ShowDistance = true,
	TextUpdateInterval = 0.1, -- seconds
	TagTextSize = 9, -- pixels: size of the ESP name text (mobile size; was 11)
	TagHeight = 0.4, -- studs above the top of the Head

	-- Police tag. How this game stores a player's role is unknown: the detector below reads the
	-- team name, then player and character attributes, then leaderstats values, and matches any of
	-- them (case-insensitive, substring) against PoliceKeywords. Adjust once the real source is known.
	ShowPolice = true,
	PoliceKeywords = { "police", "policier", "policeman", "cop", "flic", "gendarme", "sheriff" },
	PoliceColor = Color3.fromRGB(70, 140, 255),
	-- Role colours: police blue, criminal red, civilian green. The role is read from the RRRole attribute
	-- ("Police", "Criminal", "Civilian"), else from the detector below (police only).
	RoleColors = {
		Police = Color3.fromRGB(60, 130, 255),
		Criminal = Color3.fromRGB(255, 60, 60),
		Civilian = Color3.fromRGB(60, 220, 90),
	},
	ShowWeapon = true, -- weapon icons (primary + secondary, from the RREq_weapon_0 / _1 attributes) under the distance
	ShowInventory = true, -- inventory centred beneath the equipped weapon icons
	InventoryMaxItems = 12, -- most different items drawn
	ShowMoneyBag = true, -- banknote below the name of a CRIMINAL with cash or estimated bag value above the threshold
	RichThreshold = 50000, -- minimum cash or estimated bag value to show the banknote
	-- Prices are read from the game itself: ReplicatedStorage.RobRushCharacter.Loot -> ITEMS[id].value (seen in the
	-- Mulba_items.lua output). ItemValues only overrides a price by hand: { watch_3 = 2000 }.
	ItemValues = {},
	-- Attribute / leaderstat names to read. "RRRole" is confirmed on this game: the Player attribute
	-- holds "Police", "Civilian" or "Criminal" (seen in the attribute dump you pasted).
	RoleNames = { "RRRole", "Role", "Job", "Team", "Class", "Faction", "Rank", "Occupation" },

	-- Silent aim: shots that pass near an enemy are redirected to his Head; the camera does not move.
	SilentAim = true,
	SilentAimPart = "Head", -- "Head" or "Body" (UpperTorso / Torso / HumanoidRootPart): the part shots are redirected to
	SilentAimRemote = "RobRushWeapons.Combat", -- path (end) of the remote that carries the shot: FireServer("shoot", origin, ..., { direction = ... })
	SilentAimMaxAngle = 180, -- degrees: no practical cap, the FOV circle is the only limit (no panel option)
	SilentAimAutoAngle = false, -- when true, cap SilentAimMaxAngle to what the health-based statistics suggest (off: they can be wrong and block every shot)
	SilentAimRewriteAim = false, -- also turn the "aim" report toward the target (off: it may be what the server rejects)
	SilentAimVisibleOnly = true, -- only redirect to an enemy with a clear line (a wall would stop the shot server-side)
	SilentAimCameraRays = true, -- also redirect the rays a weapon script gets from Camera:ScreenPointToRay / ViewportPointToRay
	SilentAimFixedCenter = true, -- the FOV circle stays at the screen centre; false: it follows the mouse cursor
	SilentAimFov = 500, -- pixels around the cursor: an enemy's head must be inside this circle
	SilentAimShowCircle = true, -- draw that circle around the cursor while Silent aim is on
	SilentAimMaxDistance = 5000, -- studs
	SilentAimThroughCars = true, -- a car on the line: the shot starts just past it, so the server's ray does not hit the car
	SilentAimShiftMax = 4, -- studs: the most a shot's start may be moved past a car/wall. UNKNOWN server tolerance: a refunded round means it is too much (try 2, 4, 8, 15)
	SilentAimLead = 1.0, -- seconds of target movement to lead = ping x this (0 = off). UNCALIBRATED: shared.WrenchEsp.Config.SilentAimLead = 1 to try more
	FreeCam = false, -- detach the camera: look and fly around while the character stays put
	FreeCamSpeed = 60, -- studs per second (mouse wheel changes it while Free cam is on)
	SilentAimSkipPolice = true, -- role rule (aimbot + silent aim): as Police, only Criminals are targeted; as Criminal, everyone
	SilentAimSkipKnocked = true, -- never shoot at a player who is knocked out (KO) on the ground
	-- How the game marks a KO player is not confirmed (guessed names). Only an attribute that is exactly true
	-- counts. RRGround was removed: it is probably not a KO flag and it made every player look KO.
	KnockedAttributes = { "RRDowned", "RRKnocked", "RRKO", "Downed", "Knocked" },
	SilentAimFriendAttributes = { "RRParty", "RRClan" }, -- same value on both players = friendly


	-- Auto shoot: with a weapon out, fires for you when an enemy is inside the silent aim circle.
	MuteWeaponSounds = true, -- on by default: weapon sounds are silenced as soon as the script runs
	RapidFire = true, -- shortens the delay between shots (you still click)
	RapidFireMultiplier = 1.1, -- 1.2 = 20 % faster; fixed unless RapidFireAuto is on
	RapidFireAuto = true, -- watches for refunded rounds: slows down at once on a refund, speeds up slowly when clean
	RapidFireAutoMax = 1.5, -- the auto mode never goes faster than this
	InstantReload = false, -- reload time and reload animation shortened to almost nothing
	InstantReloadTime = 0.1, -- seconds the reload is shortened to
	InstantReloadSafe = true, -- never below the weapon's minCast (the reload time the server seems to enforce), so the magazine and the animation stay in sync
	NoRecoil = true, -- zero the weapons' recoil values in the game's weapon modules
	-- Aimbot: while you aim, the camera locks onto the torso of the enemy nearest to the screen centre inside the FOV.
	Aimbot = false,
	-- The aimbot aims at the torso (UpperTorso, else Torso, else HumanoidRootPart).
	AimbotOnlyWhenAiming = true, -- lock only while the right mouse button (or the gamepad's left trigger) is held
	AimbotSmoothing = 1, -- 1 = instant lock; lower (0.2) = the camera follows more slowly

	TracerColor = "Rainbow", -- Off, a colour of CAR_COLORS, or Rainbow (local only)
	CustomFov = true, -- sets the game camera FOV (local only)
	GameFov = 120, -- degrees, 1 to 120 (Roblox's normal is 70)
	GunSound = "Osu", -- Off or a preset of GUN_SOUNDS: plays on each shot (local only)
	Crosshair = false, -- draws a custom crosshair at the screen centre (local only)
	CrosshairShape = "Cross", -- Cross, Dot, Circle, Square, X
	CrosshairColor = "Green", -- a colour of CAR_COLORS, or Rainbow
	CrosshairSize = 14, -- pixels
	CarColor = "Off", -- Off, or one of the colours in CAR_COLORS (local only)
	CarSpeedEnabled = false,
	CarSpeed = 30, -- studs/s the driving boost climbs to
	CarAcceleration = 40, -- studs/s gained per second while the throttle is held
	SpeedMin = 1,
	SpeedMax = 500,
}

-- Device-specific ESP sizing, calculated once at startup.
-- Touch-only devices use compact visuals; keyboard/mouse devices use larger visuals.
-- The scale function is not serialized by the existing config system.
do
	local mobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled and not UserInputService.MouseEnabled
	local scale = mobile and 0.9 or 1.5
	Config.EspPixel = function(value)
		return math.floor(value * scale + 0.5)
	end
end

-- Re-running the script removes the previous instance first.
local previous = shared.WrenchEsp
if previous and type(previous.Unload) == "function" then
	pcall(previous.Unload)
end

local localPlayer = Players.LocalPlayer

local function resolveContainer()
	local okHui, hui = pcall(function()
		return gethui and gethui() or nil
	end)
	if okHui and typeof(hui) == "Instance" then
		return hui
	end
	local okCore, core = pcall(function()
		local cg = game:GetService("CoreGui")
		local probe = Instance.new("Folder")
		probe.Parent = cg
		probe:Destroy()
		return cg
	end)
	if okCore and core then
		return core
	end
	return localPlayer:WaitForChild("PlayerGui")
end

local rootParent = resolveContainer()

local container = Instance.new("Folder")
container.Name = "WrenchEsp"
container.Parent = rootParent

local globalConnections = {}
local unload -- assigned at the end

------------------------------------------------------------------------------------------------
-- ESP
------------------------------------------------------------------------------------------------

local entries = {} -- [Player] = { Highlight, Gui, Label, Character, Humanoid, Root }
local playerConnections = {} -- [Player] = { RBXScriptConnection }

local cornerGui = Instance.new("ScreenGui")
cornerGui.Name = "WrenchEspCorners"
cornerGui.ResetOnSpawn = false
cornerGui.IgnoreGuiInset = true
cornerGui.DisplayOrder = 996
cornerGui.Parent = rootParent

local function clearVisuals(player)
	local entry = entries[player]
	if not entry then
		return
	end
	entries[player] = nil
	if entry.CornerBox then
		entry.CornerBox:Destroy()
	end
	if entry.Highlight then
		entry.Highlight:Destroy()
	end
	if entry.Gui then
		entry.Gui:Destroy()
	end
	if entry.GuiBottom then
		entry.GuiBottom:Destroy()
	end
	if entry.GuiInv then
		entry.GuiInv:Destroy()
	end
end

local function buildVisuals(player, character)
	clearVisuals(player)

	local humanoid = character:WaitForChild("Humanoid", 5)
	local head = character:WaitForChild("Head", 5)
	local root = character:WaitForChild("HumanoidRootPart", 5)
	if not (humanoid and head and root) or not character.Parent then
		return
	end
	if player.Character ~= character then
		return -- respawned while we were waiting
	end

	local highlight = Instance.new("Highlight")
	highlight.Name = "EspHighlight"
	highlight.Adornee = character
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.FillTransparency = Config.FillTransparency
	highlight.OutlineTransparency = Config.OutlineTransparency
	highlight.Parent = container

	-- Corner box: eight short segments, no full rectangle or fill.
	local cornerBox = Instance.new("Frame")
	cornerBox.Name = "CornerBox"
	cornerBox.BackgroundTransparency = 1
	cornerBox.BorderSizePixel = 0
	cornerBox.Visible = false
	cornerBox.Parent = cornerGui
	local cornerLines = {}
	for index = 1, 8 do
		local line = Instance.new("Frame")
		line.BorderSizePixel = 0
		line.Parent = cornerBox
		cornerLines[index] = line
	end

	-- Top tag: name on the first row, banknote and amount on the second; no health bar.
	local gui = Instance.new("BillboardGui")
	gui.Name = "EspTag"
	gui.Adornee = head
	gui.AlwaysOnTop = true
	gui.Size = UDim2.fromOffset(Config.EspPixel(200), Config.EspPixel(32))
	gui.StudsOffset = Vector3.new(0, head.Size.Y / 2 + Config.TagHeight, 0)
	gui.SizeOffset = Vector2.new(0, 0.5)
	gui.ResetOnSpawn = false
	gui.Parent = container

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromOffset(0, Config.EspPixel(15))
	label.AutomaticSize = Enum.AutomaticSize.X
	label.LayoutOrder = 1
	label.Visible = false
	label.Font = Enum.Font.GothamBold
	label.TextSize = Config.EspPixel(Config.TagTextSize)
	label.TextStrokeTransparency = 0.4
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextYAlignment = Enum.TextYAlignment.Center
	label.Text = ""
	label.Parent = gui

	local topLayout = Instance.new("UIListLayout")
	topLayout.FillDirection = Enum.FillDirection.Vertical
	topLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	topLayout.VerticalAlignment = Enum.VerticalAlignment.Top
	topLayout.SortOrder = Enum.SortOrder.LayoutOrder
	topLayout.Padding = UDim.new(0, 0)
	topLayout.Parent = gui

	local moneyRow = Instance.new("Frame")
	moneyRow.Name = "MoneyRow"
	moneyRow.BackgroundTransparency = 1
	moneyRow.Size = UDim2.new(1, 0, 0, Config.EspPixel(12))
	moneyRow.LayoutOrder = 2
	moneyRow.Visible = false
	moneyRow.Parent = gui
	local moneyLayout = Instance.new("UIListLayout")
	moneyLayout.FillDirection = Enum.FillDirection.Horizontal
	moneyLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	moneyLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	moneyLayout.SortOrder = Enum.SortOrder.LayoutOrder
	moneyLayout.Padding = UDim.new(0, Config.EspPixel(3))
	moneyLayout.Parent = moneyRow

	local moneyIcon = Instance.new("Frame")
	moneyIcon.Name = "BanknoteIcon"
	moneyIcon.BackgroundTransparency = 1
	moneyIcon.Size = UDim2.fromOffset(Config.EspPixel(16), Config.EspPixel(10))
	moneyIcon.LayoutOrder = 1
	moneyIcon.Visible = false
	moneyIcon.Parent = moneyRow

	-- Detailed illustrated banknote fallback while the game's cash sprite is unavailable.
	local note = Instance.new("Frame")
	note.BackgroundTransparency = 1
	note.Size = UDim2.fromScale(1, 1)
	note.Parent = moneyIcon
	local function notePart(parent, x, y, w, h, color)
		local part = Instance.new("Frame")
		part.Position = UDim2.fromScale(x, y)
		part.Size = UDim2.fromScale(w, h)
		part.BackgroundColor3 = color
		part.BorderSizePixel = 0
		part.Parent = parent
		return part
	end
	local dark = Color3.fromRGB(39, 78, 49)
	local paper = Color3.fromRGB(186, 212, 157)
	local rear = notePart(note, 0.06, 0.08, 0.89, 0.76, dark)
	rear.Rotation = -9
	local face = notePart(note, 0.02, 0.18, 0.96, 0.77, dark)
	local inner = notePart(face, 0.06, 0.11, 0.88, 0.78, paper)
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(Color3.fromRGB(239, 248, 213), Color3.fromRGB(139, 185, 113))
	gradient.Rotation = 90
	gradient.Parent = inner
	local seal = notePart(face, 0.36, 0.15, 0.28, 0.70, dark)
	local oval = Instance.new("UICorner")
	oval.CornerRadius = UDim.new(0.5, 0)
	oval.Parent = seal
	local portrait = notePart(seal, 0.30, 0.16, 0.40, 0.34, paper)
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0.5, 0)
	round.Parent = portrait
	local shoulders = notePart(seal, 0.18, 0.57, 0.64, 0.27, paper)
	local roundShoulders = Instance.new("UICorner")
	roundShoulders.CornerRadius = UDim.new(0.5, 0)
	roundShoulders.Parent = shoulders
	for _, x in ipairs({0.12, 0.70}) do
		for _, y in ipairs({0.22, 0.43, 0.64}) do
			notePart(face, x, y, 0.17, 0.075, dark)
		end
	end
	local cashImage = Instance.new("ImageLabel")
	cashImage.BackgroundTransparency = 1
	cashImage.Size = UDim2.fromScale(1, 1)
	cashImage.ScaleType = Enum.ScaleType.Fit
	cashImage.Visible = false
	cashImage.Parent = moneyIcon

	local moneyLabel = Instance.new("TextLabel")
	moneyLabel.BackgroundTransparency = 1
	moneyLabel.Size = UDim2.fromOffset(0, Config.EspPixel(12))
	moneyLabel.AutomaticSize = Enum.AutomaticSize.X
	moneyLabel.LayoutOrder = 2
	moneyLabel.Font = Enum.Font.GothamBold
	moneyLabel.TextSize = Config.EspPixel(Config.TagTextSize)
	moneyLabel.TextStrokeTransparency = 0.4
	moneyLabel.TextColor3 = Color3.fromRGB(105, 220, 130)
	moneyLabel.Text = ""
	moneyLabel.Visible = false
	moneyLabel.Parent = moneyRow

	-- Screen-space bottom tags: keep a constant pixel gap beneath the projected character bounds.
	local guiBottom = Instance.new("Frame")
	guiBottom.Name = "EspTagBottom"
	guiBottom.BackgroundTransparency = 1
	guiBottom.BorderSizePixel = 0
	guiBottom.AnchorPoint = Vector2.new(0.5, 0)
	guiBottom.Size = UDim2.fromOffset(Config.EspPixel(200), Config.EspPixel(22))
	guiBottom.Visible = false
	guiBottom.Parent = cornerGui

	-- Inventory follows exactly the same screen-space anchor.
	local guiInv = Instance.new("Frame")
	guiInv.Name = "EspInventory"
	guiInv.BackgroundTransparency = 1
	guiInv.BorderSizePixel = 0
	guiInv.AnchorPoint = Vector2.new(0.5, 0)
	guiInv.Size = UDim2.fromOffset(Config.EspPixel(200), Config.EspPixel(92))
	guiInv.Visible = false
	guiInv.Parent = cornerGui
	-- black panel behind the items, sized to its content
	local invPanel = Instance.new("Frame")
	invPanel.Name = "Panel"
	invPanel.BackgroundColor3 = Color3.new(0, 0, 0)
	invPanel.BackgroundTransparency = 0.25
	invPanel.BorderSizePixel = 0
	invPanel.AutomaticSize = Enum.AutomaticSize.XY
	invPanel.Size = UDim2.fromOffset(0, 0)
	invPanel.AnchorPoint = Vector2.new(0.5, 0)
	invPanel.Position = UDim2.new(0.5, 0, 0, Config.EspPixel(24))
	invPanel.Visible = false
	invPanel.Parent = guiInv
	local invCorner = Instance.new("UICorner")
	invCorner.CornerRadius = UDim.new(0, Config.EspPixel(4))
	invCorner.Parent = invPanel
	local invPadding = Instance.new("UIPadding")
	invPadding.PaddingTop = UDim.new(0, Config.EspPixel(3))
	invPadding.PaddingBottom = UDim.new(0, Config.EspPixel(3))
	invPadding.PaddingLeft = UDim.new(0, Config.EspPixel(3))
	invPadding.PaddingRight = UDim.new(0, Config.EspPixel(3))
	invPadding.Parent = invPanel
	local invGrid = Instance.new("UIGridLayout")
	invGrid.CellSize = UDim2.fromOffset(Config.EspPixel(13), Config.EspPixel(19))
	invGrid.CellPadding = UDim2.fromOffset(Config.EspPixel(1), Config.EspPixel(1))
	invGrid.FillDirectionMaxCells = 4
	invGrid.HorizontalAlignment = Enum.HorizontalAlignment.Center
	invGrid.SortOrder = Enum.SortOrder.LayoutOrder
	invGrid.Parent = invPanel

	local info = Instance.new("TextLabel")
	info.BackgroundTransparency = 1
	info.Size = UDim2.new(1, 0, 0, Config.EspPixel(11))
	info.Font = Enum.Font.GothamBold
	info.TextSize = Config.EspPixel(math.max(Config.TagTextSize - 1, 7))
	info.TextStrokeTransparency = 0.4
	info.TextColor3 = Color3.new(1, 1, 1)
	info.TextYAlignment = Enum.TextYAlignment.Top
	info.Text = ""
	info.Parent = guiBottom

	-- Weapon icons: the primary (RREq_weapon_0) and secondary (RREq_weapon_1) weapon, drawn from the game's own
	-- sprite sheet (ITEMS[id].sheet + .rect), side by side under the distance line.
	local iconRow = Instance.new("Frame")
	iconRow.BackgroundTransparency = 1
	iconRow.Position = UDim2.fromOffset(0, Config.EspPixel(11))
	iconRow.Size = UDim2.new(1, 0, 0, Config.EspPixel(10))
	iconRow.Parent = guiBottom
	local rowLayout = Instance.new("UIListLayout")
	rowLayout.FillDirection = Enum.FillDirection.Horizontal
	rowLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	rowLayout.Padding = UDim.new(0, Config.EspPixel(3))
	rowLayout.Parent = iconRow
	local icons = {}
	for index = 1, 2 do
		local image = Instance.new("ImageLabel")
		image.BackgroundTransparency = 1
		image.ScaleType = Enum.ScaleType.Fit
		image.Size = UDim2.fromOffset(Config.EspPixel(20), Config.EspPixel(10))
		image.LayoutOrder = index
		image.Visible = false
		image.Parent = iconRow
		icons[index] = image
	end

	entries[player] = {
		Highlight = highlight,
		Gui = gui,
		GuiBottom = guiBottom,
		Label = label,
		Info = info,
		CornerBox = cornerBox,
		CornerLines = cornerLines,
		MoneyRow = moneyRow,
		MoneyIcon = moneyIcon,
		MoneyLabel = moneyLabel,
		BanknoteFallback = note,
		CashImage = cashImage,
		Icons = icons,
		GuiInv = guiInv,
		InvPanel = invPanel,
		Character = character,
		Humanoid = humanoid,
		Root = root,
	}
end

local function trackPlayer(player)
	if player == localPlayer or playerConnections[player] then
		return
	end
	local conns = {}
	playerConnections[player] = conns

	table.insert(conns, player.CharacterAdded:Connect(function(character)
		task.spawn(buildVisuals, player, character)
	end))
	table.insert(conns, player.CharacterRemoving:Connect(function()
		clearVisuals(player)
	end))

	if player.Character then
		task.spawn(buildVisuals, player, player.Character)
	end
end

local function untrackPlayer(player)
	clearVisuals(player)
	local conns = playerConnections[player]
	if conns then
		for _, c in ipairs(conns) do
			c:Disconnect()
		end
		playerConnections[player] = nil
	end
end

local function colorFor(player)
	if Config.UseTeamColor and player.Team then
		return player.TeamColor.Color
	end
	return Config.EnemyColor
end

local function isAlly(player)
	return localPlayer.Team ~= nil and player.Team == localPlayer.Team
end

local function setVisible(entry, visible)
	entry.Highlight.Enabled = visible
	if not visible then entry.CornerBox.Visible = false end
	entry.Gui.Enabled = visible
	if not visible then
		entry.GuiBottom.Visible = false
		entry.GuiInv.Visible = false
	end
end

-- Project the character bounds onto the screen, then draw only short corner strokes.
local function updateCornerBox(entry, camera, color)
	local box = entry.CornerBox
	-- Bounds are still needed when the corner box itself is turned off.
	local cf, size = entry.Character:GetBoundingBox()
	local half = size * 0.5
	local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
	for _, x in ipairs({-1, 1}) do
		for _, y in ipairs({-1, 1}) do
			for _, z in ipairs({-1, 1}) do
				local p = camera:WorldToViewportPoint(cf:PointToWorldSpace(Vector3.new(half.X*x, half.Y*y, half.Z*z)))
				if p.Z <= 0.05 then
					box.Visible = false
					entry.GuiBottom.Visible = false
					entry.GuiInv.Visible = false
					return
				end
				minX, minY = math.min(minX, p.X), math.min(minY, p.Y)
				maxX, maxY = math.max(maxX, p.X), math.max(maxY, p.Y)
			end
		end
	end
	local w, h = math.floor(maxX - minX + 4), math.floor(maxY - minY + 4)
	if w < 4 or h < 4 or maxX < 0 or maxY < 0 or minX > camera.ViewportSize.X or minY > camera.ViewportSize.Y then
		box.Visible = false
		entry.GuiBottom.Visible = false
		entry.GuiInv.Visible = false
		return
	end
	local left, top = math.floor(minX - 2), math.floor(minY - 2)
	local bottomAnchor = UDim2.fromOffset(left + w / 2, top + h + Config.EspPixel(5))
	entry.GuiBottom.Position = bottomAnchor
	entry.GuiInv.Position = bottomAnchor
	entry.GuiBottom.Visible = true
	entry.GuiInv.Visible = Config.ShowInventory
	box.Position = UDim2.fromOffset(left, top)
	box.Size = UDim2.fromOffset(w, h)
	if not Config.ShowCornerBox then
		box.Visible = false
		return
	end
	local t = Config.EspPixel(1)
	local lx = math.max(1, math.floor(w * 0.25))
	local ly = math.max(1, math.floor(h * 0.20))
	local segments = {
		{0,0,lx,t}, {0,0,t,ly},
		{w-lx,0,lx,t}, {w-t,0,t,ly},
		{0,h-t,lx,t}, {0,h-ly,t,ly},
		{w-lx,h-t,lx,t}, {w-t,h-ly,t,ly},
	}
	for index, v in ipairs(segments) do
		local line = entry.CornerLines[index]
		line.Position = UDim2.fromOffset(v[1], v[2])
		line.Size = UDim2.fromOffset(v[3], v[4])
		line.BackgroundColor3 = color
	end
	box.Visible = true
end

-- Role detection (pure lookups, no game-specific names): true when any readable role string of the
-- player matches one of PoliceKeywords.
local function matchesPolice(value)
	if type(value) ~= "string" then
		return false
	end
	local lowered = string.lower(value)
	for _, keyword in ipairs(Config.PoliceKeywords) do
		if string.find(lowered, keyword, 1, true) then
			return true
		end
	end
	return false
end

local function isPolice(player)
	if player.Team and matchesPolice(player.Team.Name) then
		return true
	end

	local character = player.Character
	local leaderstats = player:FindFirstChild("leaderstats")
	for _, name in ipairs(Config.RoleNames) do
		if matchesPolice(player:GetAttribute(name)) then
			return true
		end
		if character and matchesPolice(character:GetAttribute(name)) then
			return true
		end
		local stat = leaderstats and leaderstats:FindFirstChild(name)
		if stat and stat:IsA("ValueBase") and matchesPolice(stat.Value) then
			return true
		end
	end
	return false
end

-- "Police" / "Criminal" / "Civilian" from RRRole (player or character attribute), else police by the detector.
local function roleOf(player)
	local character = player.Character
	for _, name in ipairs(Config.RoleNames) do
		for _, value in ipairs({ player:GetAttribute(name), character and character:GetAttribute(name) }) do
			if type(value) == "string" then
				local lowered = string.lower(value)
				if string.find(lowered, "crimin", 1, true) then
					return "Criminal"
				elseif string.find(lowered, "civil", 1, true) or string.find(lowered, "citoyen", 1, true) then
					return "Civilian"
				elseif matchesPolice(value) then
					return "Police"
				end
			end
		end
	end
	if isPolice(player) then
		return "Police"
	end
	return nil
end

-- Value of what a player carries in his bag. RRInv is "id*number,id,id*number,..." (blank = empty slot).
-- Price per item: ReplicatedStorage.RobRushCharacter.Loot ITEMS[id].value (from your Mulba_items output).
-- The number after "*" is a quantity for stackable items (ITEMS entry has a stack); the cash slot is read from RRDirtyCash; for the
-- others (guns: "dp9_m1*1014") it is not a quantity, so the item counts once. Ammo entries carry a lot size
-- (lot=15, value=30): the price is taken per round. Those readings are inferred from three entries, not confirmed.
local lootItems = nil -- false once the module could not be read
local function itemInfo(id)
	if lootItems == nil then
		lootItems = false
		local root = game:GetService("ReplicatedStorage"):FindFirstChild("RobRushCharacter")
		local module = root and root:FindFirstChild("Loot")
		if module and module:IsA("ModuleScript") then
			local ok, data = pcall(require, module)
			if ok and type(data) == "table" and type(data.ITEMS) == "table" then
				lootItems = data.ITEMS
			end
		end
	end
	return lootItems and lootItems[id] or nil
end

-- Estimate inventory value; use reported cash once, not once per cash slot.
local function bagValue(player, cash)
	local text = player:GetAttribute("RRInv")
	if type(text) ~= "string" then
		return cash or 0, false
	end
	local itemsTotal, fallbackCash = 0, 0
	for slot in string.gmatch(text, "([^,]+)") do
		local id, number = string.match(slot, "^%s*([^*%s]+)%*?(%d*)%s*$")
		if id then
			local info = itemInfo(id)
			local price = Config.ItemValues[id] or (type(info) == "table" and tonumber(info.value)) or nil
			if id == "cash_1" or (type(info) == "table" and info.group == "cash") then
				local count = tonumber(number)
				if count then
					fallbackCash += count * (type(info) == "table" and tonumber(info.value) or 1)
				end
			elseif price and price >= 0 and price < math.huge then
				local quantity = 1
				if type(info) == "table" and info.stack then
					quantity = tonumber(number) or 1
					local lot = tonumber(info.lot)
					if lot and lot > 0 then price = price / lot end
				end
				itemsTotal += price * quantity
			end
		end
	end
	return itemsTotal + (cash or fallbackCash), itemsTotal > 0 or cash == nil
end

-- 950 -> "950", 12950 -> "12.9k", 1250000 -> "1.2M"
local function formatMoney(value)
	if value >= 1000000 then
		return string.format("%.1fM", value / 1000000)
	elseif value >= 1000 then
		return string.format("%.1fk", value / 1000)
	end
	return tostring(math.floor(value))
end

-- Do not infer the real value of the bag from item price guesses.
-- Only use the replicated cash attribute, and do not display a made-up value when it is absent.
local function reportedCash(player)
	local amount = tonumber(player:GetAttribute("RRDirtyCash"))
	if amount == nil or amount ~= amount or amount < 0 or amount == math.huge then
		return nil
	end
	return amount
end

local function formatExactMoney(value)
	local raw = tostring(value)
	local whole, rest = string.match(raw, "^(%d+)(.*)$")
	if not whole then return raw end
	local grouped = string.reverse(whole):gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")
	return grouped .. rest
end

local refreshToggles -- assigned by the panel; keeps the switches in sync with the hotkey
local elapsed = 0
local ROLE_LABEL = { Police = "POLICIER", Criminal = "CRIMINEL", Civilian = "CITOYEN" }

table.insert(globalConnections, RunService.RenderStepped:Connect(function(dt)
	elapsed += dt
	local refreshText = elapsed >= Config.TextUpdateInterval
	if refreshText then
		elapsed = 0
	end

	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local camPos = camera.CFrame.Position
	local now = os.clock()

	for player, entry in pairs(entries) do
		local humanoid, root = entry.Humanoid, entry.Root
		if not Config.Enabled
			or not entry.Character.Parent
			or not root.Parent
			or humanoid.Health <= 0
			or (Config.HideAllies and isAlly(player))
		then
			setVisible(entry, false)
			continue
		end

		local distance = (root.Position - camPos).Magnitude
		if distance ~= distance or distance > Config.MaxDistance then -- NaN or too far
			setVisible(entry, false)
			continue
		end

		setVisible(entry, true)
		if refreshText then
			entry.Role = Config.ShowPolice and roleOf(player) or nil
		end
		local color = entry.Role and Config.RoleColors[entry.Role] or colorFor(player)
		entry.Highlight.FillColor = color
		entry.Highlight.OutlineColor = color
		updateCornerBox(entry, camera, color)

		if refreshText then
			-- Top: player name, then a centered row with banknote and amount.
			entry.Label.Text = Config.ShowName and player.DisplayName or ""
			entry.Label.Visible = Config.ShowName
			entry.Label.TextColor3 = color
			local showMoney = false
			if Config.ShowMoneyBag and entry.Role == "Criminal" then
				local cashAmount = reportedCash(player)
				local worth, estimated = bagValue(player, cashAmount)
				if worth >= Config.RichThreshold and worth < math.huge then
					showMoney = true
					entry.MoneyLabel.Text = (estimated and "≈ " or "") .. formatExactMoney(estimated and math.floor(worth + 0.5) or worth)
					local cash = itemInfo("cash_1")
					local rect = type(cash) == "table" and cash.rect or nil
					local hasImage = type(rect) == "table" and type(cash.sheet) == "string"
						and tonumber(rect[1]) and tonumber(rect[2]) and tonumber(rect[3]) and tonumber(rect[4])
						and rect[3] > 0 and rect[4] > 0
					if hasImage then
						entry.CashImage.Image = cash.sheet
						entry.CashImage.ImageRectOffset = Vector2.new(rect[1], rect[2])
						entry.CashImage.ImageRectSize = Vector2.new(rect[3], rect[4])
					end
					entry.CashImage.Visible = not not hasImage
					entry.BanknoteFallback.Visible = not (hasImage and entry.CashImage.IsLoaded)
				end
			end
			entry.MoneyRow.Visible = showMoney
			entry.Gui:FindFirstChildOfClass("UIListLayout").VerticalAlignment = showMoney and Enum.VerticalAlignment.Top or Enum.VerticalAlignment.Bottom
			entry.MoneyIcon.Visible = showMoney
			entry.MoneyLabel.Visible = showMoney
			-- bottom: distance, then the weapon icons
			local parts = {}
			if Config.ShowDistance then
				table.insert(parts, string.format("%dm", math.floor(distance)))
			end
			entry.Info.Text = table.concat(parts, " | ")
			entry.Info.TextColor3 = color
			-- inventory icons (rebuilt only when the RRInv text changes)
			local invText = Config.ShowInventory and player:GetAttribute("RRInv") or nil
			if invText ~= entry.InvText then
				entry.InvText = invText
				for _, child in ipairs(entry.InvPanel:GetChildren()) do
					if child:IsA("GuiObject") then
						child:Destroy()
					end
				end
				entry.InvPanel.Visible = false
				if type(invText) == "string" then
					local order, counts = {}, {}
					for slot in string.gmatch(invText, "([^,]+)") do
						local id, number = string.match(slot, "^%s*([^*%s]+)%*?(%d*)")
						if id then
							if not counts[id] then
								counts[id] = 0
								table.insert(order, id)
							end
							local info = itemInfo(id)
							local stackable = type(info) == "table" and info.stack ~= nil
							counts[id] += (stackable and tonumber(number)) or 1
						end
					end
					for index, id in ipairs(order) do
						if index > Config.InventoryMaxItems then
							break
						end
						local info = itemInfo(id)
						local cell = Instance.new("Frame")
						cell.BackgroundTransparency = 1
						cell.LayoutOrder = index
						cell.Parent = entry.InvPanel
						entry.InvPanel.Visible = true
						local rect = type(info) == "table" and info.rect or nil
						if rect and type(info.sheet) == "string" and tonumber(rect[3]) and tonumber(rect[4]) then
							local image = Instance.new("ImageLabel")
							image.BackgroundTransparency = 1
							image.ScaleType = Enum.ScaleType.Fit
							image.Size = UDim2.fromOffset(Config.EspPixel(13), Config.EspPixel(10))
							image.Image = info.sheet
							image.ImageRectOffset = Vector2.new(rect[1], rect[2])
							image.ImageRectSize = Vector2.new(rect[3], rect[4])
							image.Parent = cell
						end
						local amount
						if type(info) == "table" and info.group == "cash" then
							amount = formatMoney(tonumber(player:GetAttribute("RRDirtyCash")) or 0)
						elseif counts[id] > 1 then
							amount = tostring(counts[id])
						end
						if amount or not rect then
							local text = Instance.new("TextLabel")
							text.BackgroundTransparency = 1
							text.Position = UDim2.fromOffset(0, Config.EspPixel(rect and 10 or 0))
							text.Size = UDim2.fromOffset(Config.EspPixel(13), Config.EspPixel(rect and 9 or 19))
							text.Font = Enum.Font.GothamBold
							text.TextSize = math.max(7, Config.EspPixel(7))
							text.TextColor3 = Color3.new(1, 1, 1)
							text.TextStrokeTransparency = 0.3
							text.Text = amount or string.sub(id, 1, 3)
							text.Parent = cell
						end
					end
				end
			end
			entry.GuiInv.Visible = Config.ShowInventory and entry.GuiBottom.Visible
			-- weapon icons from the game's sprite sheet (only re-applied when the weapon id changes)
			for index, attribute in ipairs({ "RREq_weapon_0", "RREq_weapon_1" }) do
				local image = entry.Icons[index]
				local id = Config.ShowWeapon and player:GetAttribute(attribute) or nil
				if id ~= entry["IconId" .. index] then
					entry["IconId" .. index] = id
					local info = type(id) == "string" and itemInfo(id) or nil
					local rect = type(info) == "table" and info.rect or nil
					if rect and type(info.sheet) == "string" and tonumber(rect[3]) and tonumber(rect[4]) and rect[4] > 0 then
						image.Image = info.sheet
						image.ImageRectOffset = Vector2.new(rect[1], rect[2])
						image.ImageRectSize = Vector2.new(rect[3], rect[4])
						image.Size = UDim2.fromOffset(Config.EspPixel(math.clamp(math.floor(10 * rect[3] / rect[4]), 12, 30)), Config.EspPixel(10))
						image.Visible = true
					else
						image.Visible = false
					end
				end
			end
		end
	end
end))

table.insert(globalConnections, UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == Config.ToggleKey then
		Config.Enabled = not Config.Enabled
		if refreshToggles then
			refreshToggles()
		end
	end
end))

table.insert(globalConnections, Players.PlayerAdded:Connect(trackPlayer))
table.insert(globalConnections, Players.PlayerRemoving:Connect(untrackPlayer))
for _, p in ipairs(Players:GetPlayers()) do
	trackPlayer(p)
end

------------------------------------------------------------------------------------------------
-- Car speed: while seated and the throttle is held, the horizontal speed climbs gradually
-- (CarAcceleration studs/s per second) up to CarSpeed. Switching between forward and reverse
-- restarts the climb from the actual speed in the new direction, so reversing never snaps
-- to full speed. Throttle: VehicleSeat.ThrottleFloat, or W/S for other seat types.
-- Assumes the seat's front (LookVector) is the vehicle's front: unverified on the target game.
------------------------------------------------------------------------------------------------

local carSign = 0 -- 1 forward, -1 reverse, 0 throttle released
local carSpeedNow = 0 -- current boosted speed along the heading, studs/s

table.insert(globalConnections, RunService.Heartbeat:Connect(function(dt)
	local character = localPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local seat = humanoid and humanoid.SeatPart
	local vehicleRoot = seat and seat.AssemblyRootPart
	if not (Config.CarSpeedEnabled and humanoid and humanoid.Health > 0 and seat and vehicleRoot) then
		carSign = 0
		return
	end

	local typing = UserInputService:GetFocusedTextBox() ~= nil
	local throttle = 0
	if seat:IsA("VehicleSeat") then
		throttle = seat.ThrottleFloat
	elseif not typing then
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then throttle += 1 end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then throttle -= 1 end
	end

	local facing = seat.CFrame.LookVector
	facing = Vector3.new(facing.X, 0, facing.Z)
	if math.abs(throttle) <= 0.05 or facing.Magnitude < 0.01 then
		carSign = 0 -- released: the game's own physics takes over
		return
	end

	local sign = throttle > 0 and 1 or -1
	facing = facing.Unit * sign

	local velocity = vehicleRoot.AssemblyLinearVelocity
	local flat = Vector3.new(velocity.X, 0, velocity.Z)
	local along = math.max(0, flat:Dot(facing)) -- real speed already going the pressed way

	if sign ~= carSign then
		carSign = sign
		carSpeedNow = along -- new direction: start from what the vehicle really does
	end

	local target = Config.CarSpeed * math.min(math.abs(throttle), 1)
	carSpeedNow = math.min(target, math.max(carSpeedNow, along) + Config.CarAcceleration * math.min(dt, 0.1))

	if flat.Magnitude < carSpeedNow then
		local heading = facing
		if flat.Magnitude > 3 and flat:Dot(facing) > 0 then
			heading = flat.Unit -- already moving that way: keep the real heading (steering)
		end
		local boosted = heading * carSpeedNow
		vehicleRoot.AssemblyLinearVelocity = Vector3.new(boosted.X, velocity.Y, boosted.Z)
	end
end))

------------------------------------------------------------------------------------------------
-- Silent aim: while the left mouse button is held (or was released < 0.3 s ago), a world query made
-- by a game script from near our camera / body, long and pointing where the camera looks (a shot),
-- is redirected so it points at the Head of the enemy closest to the cursor inside SilentAimFov.
-- The camera does not move. Works only if the game's weapon aims with workspace:Raycast or the
-- FindPartOnRay family on the client; a server-side shot, or a gun that reads Mouse.Hit, is not
-- touched. Each distinct call the weapon makes while firing is printed once, so the real API shows.
-- One __namecall hook per session (shared.WrenchEspSilent); unload clears its handler.
------------------------------------------------------------------------------------------------

local silentReleasedAt = -math.huge
local gunSoundObjects = {} -- [preset name] = Sound, created at load; played from inside the hook

-- What the silent aim sees, shown in the panel (screenshot-friendly) as well as printed.
local silentStats = { seen = 0, notShot = 0, noTarget = 0, redirected = 0, cameraRays = 0, shoots = 0, shootsRedirected = 0, tooWide = 0, lastAngle = 0 }
local silentLastHead = nil -- last target part, reused for a short time if the target flickers out of the circle / sight
local silentLastAt = -math.huge
-- Calibration: each redirected shot is checked 0.6 s later (did the target lose health?) and counted
-- by how many degrees it was turned, in buckets of 5 degrees.
local silentPending = {}
local reloadTimes = {} -- last reloads: { sent = clock, refill = seconds until RRMag rose, shot = seconds until the next "shoot" }
local silentShots = {} -- the last redirected shots, for the shot report (Report button / shared.WrenchEsp.Report)
local silentPingSeconds = 0.1 -- refreshed twice a second outside the hook (the hook only reads it)
local silentBuckets = {} -- [bucket] = { n = shots, hits = shots that took health }
local silentAutoCap = nil -- widest turn (degrees) still believed to register
local debugLines = {}
local function silentPrint(text)
	quietLog(text)
	table.insert(debugLines, (string.gsub(text, "^%[ESP%] ", "")))
	while #debugLines > 7 do
		table.remove(debugLines, 1)
	end
end
local silentLastPrint = 0
local silentSeen = {}

-- "Firing" for the silent aim: the left mouse button, or on a gamepad the right trigger / right bumper
-- (ButtonR2 / ButtonR1). Triggers are analog, so a value past 0.5 counts as held. padAiming is the left
-- trigger (ButtonL2), used by the aimbot's "only when aiming" option.
local silentPadHeld = false
local padAiming = false

local function padKey(input)
	return input.KeyCode == Enum.KeyCode.ButtonR2 or input.KeyCode == Enum.KeyCode.ButtonR1
end

table.insert(globalConnections, UserInputService.InputBegan:Connect(function(input)
	if padKey(input) then
		silentPadHeld = true
	elseif input.KeyCode == Enum.KeyCode.ButtonL2 then
		padAiming = true
	end
end))

table.insert(globalConnections, UserInputService.InputChanged:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.ButtonR2 then
		local held = input.Position.Z > 0.5
		if silentPadHeld and not held then
			silentReleasedAt = os.clock()
		end
		silentPadHeld = held
	elseif input.KeyCode == Enum.KeyCode.ButtonL2 then
		padAiming = input.Position.Z > 0.5
	end
end))

table.insert(globalConnections, UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		silentReleasedAt = os.clock()
	elseif padKey(input) then
		silentPadHeld = false
		silentReleasedAt = os.clock()
	elseif input.KeyCode == Enum.KeyCode.ButtonL2 then
		padAiming = false
	end
end))

-- Hook-safe (dot-calls and variable reads only).
local function silentFiring()
	return UserInputService.IsMouseButtonPressed(UserInputService, Enum.UserInputType.MouseButton1)
		or silentPadHeld
		or os.clock() - silentReleasedAt < 0.3
end

-- Inside a __namecall hook, calling another Instance method (a:Method()) replaces the "current namecall"
-- the original is about to run, so everything below only uses dot-calls (a.Method(a)), never a:Method().
local silentCoreGui = select(2, pcall(game.GetService, game, "CoreGui"))
local silentCorePackages = select(2, pcall(game.GetService, game, "CorePackages"))
if typeof(silentCoreGui) ~= "Instance" then silentCoreGui = nil end
if typeof(silentCorePackages) ~= "Instance" then silentCorePackages = nil end

local SILENT_QUERY = { Raycast = true, FindPartOnRay = true, FindPartOnRayWithIgnoreList = true, FindPartOnRayWithWhitelist = true }
local SILENT_RESULT = { ScreenPointToRay = true, ViewportPointToRay = true }
local SILENT_LOGGED = { Blockcast = true, Spherecast = true, FireServer = true, InvokeServer = true }

local function silentLog(text)
	if os.clock() - silentLastPrint > 1 then
		silentLastPrint = os.clock()
		silentPrint("[ESP] silent aim: " .. text)
	end
end

-- KO check (dot-calls only: runs inside the hook). Attributes first, then a body lying without control.
local function silentIsKnocked(player, character, humanoid)
	for _, name in ipairs(Config.KnockedAttributes) do
		for _, value in ipairs({ player.GetAttribute(player, name), character and character.GetAttribute(character, name) }) do
			if value == true then
				return true
			end
		end
	end
	if humanoid then
		local state = humanoid.GetState(humanoid)
		if state == Enum.HumanoidStateType.FallingDown or state == Enum.HumanoidStateType.Ragdoll then
			return true
		end
	end
	return false
end

local function silentFriendly(player)
	for _, name in ipairs(Config.SilentAimFriendAttributes) do
		local mine = localPlayer.GetAttribute(localPlayer, name)
		-- an empty party / clan ("" or 0) is not a shared one
		if mine ~= nil and mine ~= "" and mine ~= 0 and mine == player.GetAttribute(player, name) then
			return true
		end
	end
	if Config.SilentAimSkipPolice and localPlayer.GetAttribute(localPlayer, "RRRole") == "Police" then
		-- as Police: lock Criminals only (other Police and Civilians are left alone)
		return player.GetAttribute(player, "RRRole") ~= "Criminal"
	end
	-- as Criminal (or Civilian): everyone outside your party / clan can be targeted
	return false
end

-- Vehicles do not block the line of sight (an enemy sitting in a car, or a car between you and him,
-- is still targetable). A "vehicle" is a small Model (under 80 studs) with a Seat or VehicleSeat and no
-- Humanoid. Dot-calls only: this also runs inside the __namecall hook.
local silentVehicleCache = setmetatable({}, { __mode = "k" })

local function silentVehicleOf(part)
	local current = part
	while current and current ~= workspace do
		if current.IsA(current, "Model") then
			local cached = silentVehicleCache[current]
			if cached == nil then
				cached = false
				if current.FindFirstChildWhichIsA(current, "Humanoid") == nil
					and (current.FindFirstChildWhichIsA(current, "VehicleSeat", true) ~= nil
						or current.FindFirstChildWhichIsA(current, "Seat", true) ~= nil)
				then
					local okSize, size = pcall(current.GetExtentsSize, current)
					cached = okSize and size.Magnitude < 80
				end
				silentVehicleCache[current] = cached
			end
			if cached then
				return current
			end
		end
		current = current.Parent
	end
	return nil
end

-- True when nothing solid (vehicles aside) lies between origin and targetPos.
local function silentLineClear(origin, targetPos, ignore)
	local list = {}
	for _, instance in ipairs(ignore) do
		table.insert(list, instance)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	for _ = 1, 6 do
		params.FilterDescendantsInstances = list
		local result = workspace.Raycast(workspace, origin, targetPos - origin, params)
		if not result then
			return true
		end
		local vehicle = silentVehicleOf(result.Instance)
		if not vehicle then
			return false
		end
		table.insert(list, vehicle)
	end
	return false
end

-- The chosen part (Head or Body) of the enemy nearest to the cursor inside the FOV circle, or nil.
-- First point past the last vehicle standing on the line origin -> targetPos (nil when the line has none).
-- Dot-calls only: this runs inside the __namecall hook.
local function silentPastVehicles(origin, targetPos, ignore)
	local list = {}
	for _, instance in ipairs(ignore) do
		table.insert(list, instance)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local direction = (targetPos - origin).Unit
	local pastPoint = nil
	for _ = 1, 4 do
		params.FilterDescendantsInstances = list
		local result = workspace.Raycast(workspace, origin, targetPos - origin, params)
		if not result then
			break
		end
		local vehicle = silentVehicleOf(result.Instance)
		if not vehicle then
			silentStats.lastBlocker = result.Instance.GetFullName(result.Instance)
			break
		end
		-- Exit point: cast back from the target against this vehicle only.
		local back = RaycastParams.new()
		back.FilterType = Enum.RaycastFilterType.Include
		back.FilterDescendantsInstances = { vehicle }
		local exit = workspace.Raycast(workspace, targetPos, origin - targetPos, back)
		pastPoint = (exit and exit.Position or result.Position) + direction * 0.6
		table.insert(list, vehicle)
	end
	return pastPoint
end

-- Short text of everything solid between origin and targetPos ("car:Spark" for vehicles). Dot-calls only.
local function silentTrace(origin, targetPos, ignore)
	local list = {}
	for _, instance in ipairs(ignore) do
		table.insert(list, instance)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local names = {}
	for _ = 1, 5 do
		params.FilterDescendantsInstances = list
		local result = workspace.Raycast(workspace, origin, targetPos - origin, params)
		if not result then
			break
		end
		local vehicle = silentVehicleOf(result.Instance)
		local label
		if vehicle then
			label = "car:" .. vehicle.Name
			table.insert(list, vehicle)
		else
			local part = result.Instance
			label = part.Name .. "<" .. (part.Parent and part.Parent.Name or "?")
			table.insert(list, part)
		end
		table.insert(names, ("%s@%.0f"):format(label, (result.Position - origin).Magnitude))
	end
	return #names > 0 and table.concat(names, " | ") or "clear"
end

local function silentTarget(camera, origin, forcePart)
	local cursor = Config.SilentAimFixedCenter and camera.ViewportSize / 2 or UserInputService.GetMouseLocation(UserInputService)
	local best, bestPixels = nil, Config.SilentAimFov
	for _, player in ipairs(Players.GetPlayers(Players)) do
		if player == localPlayer or silentFriendly(player) then
			continue
		end
		local character = player.Character
		local humanoid = character and character.FindFirstChildOfClass(character, "Humanoid")
		local head = nil
		if character then
			-- The game's characters carry their own hit parts (RRHitHead, Hitbox_Chest...); aim at those
			-- when they exist, since they are what a shot is most likely checked against.
			if (forcePart or Config.SilentAimPart) == "Body" then
				head = character.FindFirstChild(character, "Hitbox_Chest")
					or character.FindFirstChild(character, "UpperTorso")
					or character.FindFirstChild(character, "Torso")
					or character.FindFirstChild(character, "HumanoidRootPart")
			else
				head = character.FindFirstChild(character, "RRHitHead")
					or character.FindFirstChild(character, "Head")
			end
		end
		if not (humanoid and head) or humanoid.Health <= 0 then
			continue
		end
		if Config.SilentAimSkipKnocked and silentIsKnocked(player, character, humanoid) then
			continue
		end
		if (head.Position - origin).Magnitude > Config.SilentAimMaxDistance then
			continue
		end
		local screen, onScreen = camera.WorldToViewportPoint(camera, head.Position)
		if not onScreen or screen.Z <= 0 then
			continue
		end
		local pixels = (Vector2.new(screen.X, screen.Y) - cursor).Magnitude
		if pixels < bestPixels then
			local visible = true
			if Config.SilentAimVisibleOnly then
				-- A shot toward someone behind a wall would only hit the wall: skip him.
				local ignore = { character }
				if localPlayer.Character then
					table.insert(ignore, localPlayer.Character)
				end
				visible = silentLineClear(origin, head.Position, ignore)
			end
			if visible then
				best, bestPixels = head, pixels
			end
		end
	end
	return best
end

-- Short text for a remote argument, so the log shows what the weapon sends (positions, directions...).
local function silentDescribe(value, depth)
	local kind = typeof(value)
	if kind == "Vector3" then
		return ("V3(%.1f,%.1f,%.1f)"):format(value.X, value.Y, value.Z)
	elseif kind == "CFrame" then
		local position = value.Position
		return ("CF(%.1f,%.1f,%.1f)"):format(position.X, position.Y, position.Z)
	elseif kind == "Instance" then
		return "Inst:" .. value.Name
	elseif kind == "number" then
		return ("%.2f"):format(value)
	elseif kind == "string" then
		return '"' .. string.sub(value, 1, 16) .. '"'
	elseif kind == "boolean" then
		return tostring(value)
	elseif kind == "table" then
		if depth >= 1 then
			return "table"
		end
		local parts, count = {}, 0
		for k, v in pairs(value) do
			count += 1
			if count <= 4 then
				table.insert(parts, tostring(k) .. "=" .. silentDescribe(v, depth + 1))
			end
		end
		return "{" .. table.concat(parts, ",") .. (count > 4 and ",..." or "") .. "}"
	end
	return kind
end

-- Target for the current shot: the best one now, else the one used < 0.6 s ago if it is still alive.
local function silentPickSticky(camera, origin)
	local head = silentTarget(camera, origin)
	if head then
		silentLastHead, silentLastAt = head, os.clock()
		return head
	end
	local last = silentLastHead
	if last and last.Parent and os.clock() - silentLastAt < 0.6 then
		local humanoid = last.Parent.FindFirstChildOfClass(last.Parent, "Humanoid")
		if humanoid and humanoid.Health > 0 then
			return last
		end
	end
	return nil
end

-- Point a shot is sent at: the hit part, moved ahead along the target's velocity (see SilentAimLead).
-- Dot-calls only: this runs inside the __namecall hook.
local function silentAimPoint(head)
	local aimPos = head.Position
	local speed, leadDistance = 0, 0
	if Config.SilentAimLead > 0 then
		local root = head.Parent and head.Parent.FindFirstChild(head.Parent, "HumanoidRootPart")
		local velocity = root and root.AssemblyLinearVelocity
		if velocity and velocity.Magnitude == velocity.Magnitude then
			speed = velocity.Magnitude
			local shift = velocity * (silentPingSeconds * Config.SilentAimLead)
			if shift.Magnitude > 10 then
				shift = shift.Unit * 10
			end
			leadDistance = shift.Magnitude
			aimPos = aimPos + shift
		end
	end
	return aimPos, speed, leadDistance
end

-- The weapon's real shot: FireServer("shoot", origin, nil, nil, nil, { at = ..., direction = Vector3, version = 2 }),
-- seen in the log of this game. The direction in the last table is turned toward the target.
local function silentRewriteShoot(args)
	local origin, info = args[2], args[6]
	if args[1] ~= "shoot" or typeof(origin) ~= "Vector3" or type(info) ~= "table" or typeof(info.direction) ~= "Vector3" then
		return nil
	end
	silentStats.shoots += 1
	local camera = workspace.CurrentCamera
	if not camera then
		return nil
	end
	local head = silentPickSticky(camera, origin)
	if not head then
		silentStats.noTarget += 1
		return nil
	end
	local newInfo = {}
	for key, value in pairs(info) do
		newInfo[key] = value
	end
	local aimPos, speed, leadDistance = silentAimPoint(head)
	local wanted = (aimPos - origin).Unit
	-- Angle between the direction the game was going to send and the one toward the target.
	local angle = math.deg(math.acos(math.clamp(info.direction.Unit:Dot(wanted), -1, 1)))
	silentStats.lastAngle = angle
	local limit = Config.SilentAimMaxAngle
	if Config.SilentAimAutoAngle and silentAutoCap then
		limit = math.min(limit, silentAutoCap)
	end
	if angle > limit then
		silentStats.tooWide += 1 -- too wide a turn: sent as is, a refused shot is worse than a normal one
		return nil
	end
	local targetHumanoid = head.Parent and head.Parent.FindFirstChildOfClass(head.Parent, "Humanoid")
	local ignoreList = { head.Parent }
	if localPlayer.Character then
		table.insert(ignoreList, localPlayer.Character)
	end
	local record = {
		at = os.clock(), target = head.Parent and head.Parent.Name or "?", dist = (head.Position - origin).Magnitude,
		angle = angle, line = silentTrace(origin, head.Position, ignoreList), shifted = 0,
		sit = targetHumanoid ~= nil and targetHumanoid.SeatPart ~= nil, rapid = Config.RapidFire,
		speed = speed, lead = leadDistance,
	}
	table.insert(silentShots, record)
	if #silentShots > 40 then
		table.remove(silentShots, 1)
	end
	if targetHumanoid then
		table.insert(silentPending, {
			at = os.clock(), humanoid = targetHumanoid, health = targetHumanoid.Health, bucket = math.floor(angle / 5),
			record = record,
		})
	end
	newInfo.direction = wanted * info.direction.Magnitude
	local newArgs = table.pack(table.unpack(args, 1, args.n))
	newArgs[6] = newInfo
	if Config.SilentAimThroughCars then
		local ignore = { head.Parent }
		if localPlayer.Character then
			table.insert(ignore, localPlayer.Character)
		end
		local past = silentPastVehicles(origin, head.Position, ignore)
		if past and (past - origin).Magnitude <= Config.SilentAimShiftMax
			and (past - origin).Magnitude < (head.Position - origin).Magnitude then
			newArgs[2] = past
			silentStats.carShifts = (silentStats.carShifts or 0) + 1
			record.shifted = (past - origin).Magnitude
		end
	end
	silentStats.shootsRedirected += 1
	silentLog(("shoot redirected to %s (turn %.1f deg)"):format(head.Parent and head.Parent.Name or "?", angle))
	return newArgs
end

-- The weapon also reports its aim after each shot: FireServer("aim", nil, direction, position). It is kept
-- consistent with the redirected shot, in case the server compares the two.
local function silentRewriteAim(args)
	local direction, position = args[3], args[4]
	if args[1] ~= "aim" or typeof(direction) ~= "Vector3" or typeof(position) ~= "Vector3" then
		return nil
	end
	local camera = workspace.CurrentCamera
	local head = camera and silentPickSticky(camera, position)
	if not head then
		return nil
	end
	local newArgs = table.pack(table.unpack(args, 1, args.n))
	newArgs[3] = (silentAimPoint(head) - position).Unit * direction.Magnitude
	return newArgs
end

-- method, self, args (table.pack of the call's arguments). Returns a new args table, or nil.
local function silentHandler(method, self, args)
	-- Custom gun sound: played the instant the weapon's real shot leaves, so there is no delay.
	if Config.GunSound ~= "Off" and method == "FireServer" and args[1] == "shoot" and typeof(self) == "Instance" then
		local sound = gunSoundObjects[Config.GunSound]
		if sound and string.find(self.GetFullName(self), Config.SilentAimRemote, 1, true) then
			sound.TimePosition = 0
			sound.Play(sound)
		end
	end
	if method == "FireServer" and typeof(self) == "Instance" then
		if args[1] == "reload" then
			table.insert(reloadTimes, { sent = os.clock() })
			if #reloadTimes > 5 then
				table.remove(reloadTimes, 1)
			end
		elseif args[1] == "shoot" then
			local last = reloadTimes[#reloadTimes]
			if last and not last.shot then
				last.shot = os.clock() - last.sent
			end
		end
	end
	if not Config.SilentAim then
		return nil
	end
	local firing = silentFiring()
	if not firing then
		return nil
	end

	local callerName = "?"
	if getcallingscript then
		local ok, caller = pcall(getcallingscript)
		if ok and typeof(caller) == "Instance" then
			callerName = caller.GetFullName(caller)
			-- Roblox's own camera / controls stay untouched. The game's own client scripts may also live in
			-- PlayerScripts, so that folder is NOT excluded as a whole any more (the weapon's remote and
			-- hit scripts were hidden by it): only the PlayerModule and the core GUI are.
			if (silentCoreGui and caller.IsDescendantOf(caller, silentCoreGui))
				or (silentCorePackages and caller.IsDescendantOf(caller, silentCorePackages))
				or string.find(callerName, "PlayerModule", 1, true) then
				return nil
			end
		end
	end

	local targetName = typeof(self) == "Instance" and self.GetFullName(self) or "?"
	if method == "FireServer" or method == "InvokeServer" then
		-- Remotes: log the first 3 calls of each argument layout with their values (the aim data).
		local types, values = {}, {}
		for index = 1, math.min(args.n, 8) do
			types[index] = typeof(args[index])
			values[index] = silentDescribe(args[index], 0)
		end
		local key = method .. "|" .. targetName .. "|" .. table.concat(types, ",")
		silentSeen[key] = (silentSeen[key] or 0) + 1
		if silentSeen[key] <= 3 then
			silentPrint(("[ESP] shot log: %s %s (%s)"):format(method, targetName, table.concat(values, " ")))
		end
		if method == "FireServer" and string.find(targetName, Config.SilentAimRemote, 1, true) then
			if args[1] == "shoot" then
				return silentRewriteShoot(args)
			elseif args[1] == "aim" and Config.SilentAimRewriteAim then
				return silentRewriteAim(args)
			end
		end
	else
		local key = method .. "|" .. targetName .. "|" .. callerName
		if not silentSeen[key] then
			silentSeen[key] = true
			silentPrint(("[ESP] shot log: %s on %s from %s"):format(method, targetName, callerName))
		end
	end

	if not SILENT_QUERY[method] or self ~= workspace then
		return nil
	end
	silentStats.seen += 1

	local origin, direction
	if method == "Raycast" then
		origin, direction = args[1], args[2]
	elseif typeof(args[1]) == "Ray" then
		origin, direction = args[1].Origin, args[1].Direction
	end
	if typeof(origin) ~= "Vector3" or typeof(direction) ~= "Vector3" then
		return nil
	end

	-- A shot starts near the camera / body, is long, and points where the camera looks.
	local camera = workspace.CurrentCamera
	local character = localPlayer.Character
	local root = character and character.FindFirstChild(character, "HumanoidRootPart")
	if not (camera and root) or direction.Magnitude < 30 then
		silentStats.notShot += 1
		return nil
	end
	local nearCamera = (origin - camera.CFrame.Position).Magnitude < 15
	local nearBody = (origin - root.Position).Magnitude < 15
	if not (nearCamera or nearBody) or direction.Unit:Dot(camera.CFrame.LookVector) < 0.9 then
		silentStats.notShot += 1
		return nil
	end

	local head = silentTarget(camera, origin)
	if not head then
		silentStats.noTarget += 1
		return nil
	end
	silentStats.redirected += 1

	local newDirection = (head.Position - origin).Unit * direction.Magnitude
	local newArgs = table.pack(table.unpack(args, 1, args.n))
	if method == "Raycast" then
		newArgs[2] = newDirection
	else
		newArgs[1] = Ray.new(origin, newDirection)
	end
	silentLog(method .. " redirected to " .. (head.Parent and head.Parent.Name or "?") .. ", caller " .. callerName)
	return newArgs
end

-- Camera rays: many weapons build their shot from Camera:ScreenPointToRay / ViewportPointToRay (the ray
-- under the cursor). The original runs first, then its result is turned toward the target.
local function silentRayHandler(self, ray)
	if not (Config.SilentAim and Config.SilentAimCameraRays) or typeof(ray) ~= "Ray" then
		return nil
	end
	local camera = workspace.CurrentCamera
	if self ~= camera then
		return nil
	end
	local firing = silentFiring()
	if not firing then
		return nil
	end

	local callerName = "?"
	if getcallingscript then
		local ok, caller = pcall(getcallingscript)
		if ok and typeof(caller) == "Instance" then
			callerName = caller.GetFullName(caller)
			if (silentCoreGui and caller.IsDescendantOf(caller, silentCoreGui))
				or (silentCorePackages and caller.IsDescendantOf(caller, silentCorePackages))
				or string.find(callerName, "PlayerModule", 1, true) then
				return nil -- Roblox's own scripts (camera, controls) stay untouched
			end
		end
	end

	local key = "CameraRay|" .. callerName
	if not silentSeen[key] then
		silentSeen[key] = true
		silentPrint(("[ESP] shot log: camera ray from %s"):format(callerName))
	end

	silentStats.cameraRays += 1
	local head = silentTarget(camera, ray.Origin)
	if not head then
		silentStats.noTarget += 1
		return nil
	end
	silentStats.redirected += 1
	silentLog("camera ray redirected to " .. (head.Parent and head.Parent.Name or "?") .. ", caller " .. callerName)
	return Ray.new(ray.Origin, (head.Position - ray.Origin).Unit * ray.Direction.Magnitude)
end

-- Compact text of the calibration, e.g. "0-5:3/4 5-10:1/5 | cap 10".
local function silentBucketText()
	local keys = {}
	for bucket in pairs(silentBuckets) do
		table.insert(keys, bucket)
	end
	table.sort(keys)
	local parts = {}
	for _, bucket in ipairs(keys) do
		local entry = silentBuckets[bucket]
		table.insert(parts, ("%d-%d:%d/%d"):format(bucket * 5, bucket * 5 + 5, entry.hits, entry.n))
	end
	local text = #parts > 0 and table.concat(parts, " ") or "no data yet"
	return text .. (silentAutoCap and (" | cap " .. silentAutoCap .. " deg") or "")
end

-- Text report of the last shots (what stood on the line, whether the shot was moved past a car, whether the
-- target lost health). Copied to the clipboard and written to Mulba_report.txt when the executor allows it.
for _, attribute in ipairs({ "RRMag_0", "RRMag_1" }) do
	local previous = localPlayer:GetAttribute(attribute)
	table.insert(globalConnections, localPlayer:GetAttributeChangedSignal(attribute):Connect(function()
		local value = localPlayer:GetAttribute(attribute)
		local last = reloadTimes[#reloadTimes]
		if last and not last.refill and type(value) == "number" and type(previous) == "number" and value > previous + 1 then
			last.refill = os.clock() - last.sent
		end
		previous = value
	end))
end

local function silentReport()
	local out = {}
	local state = shared.WrenchEspSilent
	local ping = "?"
	pcall(function()
		ping = ("%.0f ms"):format(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue())
	end)
	table.insert(out, ("Mulba report %s | ping %s | hook %s | silent %s"):format(os.date("%H:%M:%S"), ping, tostring(state and state.Installed), tostring(Config.SilentAim)))
	table.insert(out, ("settings: part=%s fov=%s maxDist=%s maxAngle=%s visibleOnly=%s throughCars=%s rapid=%s x%s"):format(
		tostring(Config.SilentAimPart), tostring(Config.SilentAimFov), tostring(Config.SilentAimMaxDistance),
		tostring(Config.SilentAimMaxAngle), tostring(Config.SilentAimVisibleOnly), tostring(Config.SilentAimThroughCars),
		tostring(Config.RapidFire), tostring(Config.RapidFireMultiplier)
	))
	table.insert(out, ("counters: SHOOT %d redirected %d tooWide %d noTarget %d carShifts %d | hits by turn: %s | last non-car blocker: %s"):format(
		silentStats.shoots, silentStats.shootsRedirected, silentStats.tooWide, silentStats.noTarget,
		silentStats.carShifts or 0, silentBucketText(), tostring(silentStats.lastBlocker)
	))
	-- Hit rate by distance and by target movement (only shots already judged).
	local groups = {
		{ "0-50", 0, 50 }, { "50-100", 50, 100 }, { "100-150", 100, 150 }, { "150+", 150, math.huge },
	}
	local summary = {}
	for _, group in ipairs(groups) do
		local still, stillHits, moving, movingHits = 0, 0, 0, 0
		for _, shot in ipairs(silentShots) do
			if shot.hit ~= nil and shot.dist >= group[2] and shot.dist < group[3] then
				if (shot.speed or 0) > 2 then
					moving += 1
					movingHits += shot.hit and 1 or 0
				else
					still += 1
					stillHits += shot.hit and 1 or 0
				end
			end
		end
		table.insert(summary, ("%s studs: still %d/%d, moving %d/%d"):format(group[1], stillHits, still, movingHits, moving))
	end
	table.insert(out, "hit rate | " .. table.concat(summary, " | ") .. (" | lead=%s ping=%.0f ms"):format(tostring(Config.SilentAimLead), silentPingSeconds * 1000))
	for index, entry in ipairs(reloadTimes) do
		table.insert(out, ("reload #%d: magazine refilled by the server after %s s | next shot sent after %s s"):format(
			index,
			entry.refill and ("%.2f"):format(entry.refill) or "?",
			entry.shot and ("%.2f"):format(entry.shot) or "?"
		))
	end
	local now = os.clock()
	for index, shot in ipairs(silentShots) do
		table.insert(out, ("#%d -%.0fs %s dist=%.0f turn=%.1f seated=%s rapid=%s shifted=%.1f speed=%.0f lead=%.1f | line: %s | hit=%s dmg=%s"):format(
			index, now - shot.at, shot.target, shot.dist, shot.angle, tostring(shot.sit), tostring(shot.rapid), shot.shifted,
			shot.speed or 0, shot.lead or 0,
			shot.line, shot.hit == nil and "?" or tostring(shot.hit), shot.dmg and ("%.0f"):format(shot.dmg) or "?"
		))
	end
	local text = table.concat(out, "\n")
	print(text)
	if setclipboard then
		pcall(setclipboard, text)
	end
	if writefile then
		pcall(writefile, "Mulba_report.txt", text)
	end
	return text
end

do
	local lastSample = 0
	table.insert(globalConnections, RunService.Heartbeat:Connect(function()
		local now = os.clock()
		if now - lastSample < 0.5 then
			return
		end
		lastSample = now
		local ok, value = pcall(function()
			return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()
		end)
		if ok and type(value) == "number" and value >= 0 and value < 2000 then
			silentPingSeconds = value / 1000
		end
	end))
end

table.insert(globalConnections, RunService.Heartbeat:Connect(function()
	local now = os.clock()
	local changed = false
	for index = #silentPending, 1, -1 do
		local pending = silentPending[index]
		if now - pending.at >= 0.6 then
			table.remove(silentPending, index)
			local humanoid = pending.humanoid
			local hit = humanoid.Parent ~= nil and (humanoid.Health < pending.health - 0.5 or humanoid.Health <= 0)
			local entry = silentBuckets[pending.bucket]
			if not entry then
				entry = { n = 0, hits = 0 }
				silentBuckets[pending.bucket] = entry
			end
			entry.n += 1
			if hit then
				entry.hits += 1
			end
			if pending.record then
				pending.record.hit = hit
				pending.record.dmg = pending.health - humanoid.Health
			end
			changed = true
		end
	end
	if changed then
		-- Lower the cap to the narrowest 5-degree bucket that keeps failing, unless a wider bucket works.
		local widestWorking = -1
		for bucket, entry in pairs(silentBuckets) do
			if entry.n >= 3 and entry.hits / entry.n >= 0.5 and bucket > widestWorking then
				widestWorking = bucket
			end
		end
		-- If no shot ever took health, the health check itself is probably not seeing this game's damage:
		-- then the statistics say nothing and no cap is set.
		local anyHit = false
		for _, entry in pairs(silentBuckets) do
			if entry.hits > 0 then
				anyHit = true
			end
		end
		local cap = nil
		for bucket, entry in pairs(anyHit and silentBuckets or {}) do
			if bucket > widestWorking and entry.n >= 4 and entry.hits / entry.n < 0.34 then
				if not cap or bucket * 5 < cap then
					cap = bucket * 5
				end
			end
		end
		if cap then
			silentAutoCap = math.max(cap, 5)
		end
	end
end))

if shared.WrenchEspBullet2 then
	shared.WrenchEspBullet2.Handler = nil -- an older build's hook, if any, becomes a pass-through
end
local silentState = shared.WrenchEspSilent
if not silentState then
	silentState = {}
	if hookmetamethod and getnamecallmethod and checkcaller then
		local oldNamecall
		local function hook(self, ...)
			local method = getnamecallmethod()
			local handler = silentState.Handler
			if handler and SILENT_RESULT[method] and not checkcaller() then
				-- Run the original first, then adjust its result (nothing below changes the call itself).
				local ray = oldNamecall(self, ...)
				local rayHandler = silentState.RayHandler
				if rayHandler then
					local ok, newRay = pcall(rayHandler, self, ray)
					if ok and newRay then
						return newRay
					end
				end
				return ray
			end
			if handler and (SILENT_QUERY[method] or SILENT_LOGGED[method]) and not checkcaller() then
				local args = table.pack(...)
				local ok, newArgs = pcall(handler, method, self, args)
				if setnamecallmethod then
					setnamecallmethod(method)
				end
				if ok and newArgs then
					return oldNamecall(self, table.unpack(newArgs, 1, newArgs.n))
				end
			end
			return oldNamecall(self, ...)
		end
		local installed = pcall(function()
			oldNamecall = hookmetamethod(game, "__namecall", newcclosure and newcclosure(hook) or hook)
		end)
		silentState.Installed = installed and oldNamecall ~= nil
	end
	shared.WrenchEspSilent = silentState
end
silentState.Handler = silentHandler
silentState.RayHandler = silentRayHandler
silentPrint(("[ESP] silent aim hook installed: %s"):format(tostring(silentState.Installed)))
if not silentState.Installed then
	quietLog("[ESP] silent aim: hookmetamethod unavailable in this executor, option does nothing")
end

------------------------------------------------------------------------------------------------
-- Aimbot: turns the camera toward the torso of the target chosen like the silent aim does (same FOV
-- circle, same friend filter, same wall check). Runs after the game's own camera script each frame.
------------------------------------------------------------------------------------------------

local aimbotLocked = nil -- the head the camera is locked on; kept until it dies, hides or you stop aiming

local function aimbotStillValid(camera, head)
	if not (head and head.Parent) then
		return false
	end
	local humanoid = head.Parent:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return false
	end
	local owner = Players:GetPlayerFromCharacter(head.Parent)
	if Config.SilentAimSkipKnocked and owner and silentIsKnocked(owner, head.Parent, humanoid) then
		return false
	end
	local origin = camera.CFrame.Position
	local offset = head.Position - origin
	if offset.Magnitude > Config.SilentAimMaxDistance then
		return false
	end
	return silentLineClear(origin, head.Position, { localPlayer.Character, head.Parent })
end

RunService:BindToRenderStep("WrenchEspAimbot", Enum.RenderPriority.Camera.Value + 1, function()
	local aiming = not Config.AimbotOnlyWhenAiming
		or padAiming
		or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
	if not Config.Aimbot or not aiming or UserInputService:GetFocusedTextBox() ~= nil then
		aimbotLocked = nil
		return
	end
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	-- Keep the same head while it stays valid (no switching, no sliding); pick a new one only if it is lost.
	if not aimbotStillValid(camera, aimbotLocked) then
		aimbotLocked = silentTarget(camera, camera.CFrame.Position, "Body")
	end
	if not aimbotLocked then
		return
	end
	local current = camera.CFrame
	local wanted = CFrame.lookAt(current.Position, aimbotLocked.Position)
	local smoothing = math.clamp(Config.AimbotSmoothing, 0.02, 1)
	camera.CFrame = smoothing >= 1 and wanted or current:Lerp(wanted, smoothing)
end)
table.insert(globalConnections, {
	Disconnect = function()
		pcall(function()
			RunService:UnbindFromRenderStep("WrenchEspAimbot")
		end)
	end,
})

------------------------------------------------------------------------------------------------
-- No recoil: the game keeps each weapon's recoil in ReplicatedStorage.RobRushWeapons modules
-- (seen in the weapon dump: a number `recoil`, and a `recoil` table with the per-shot pattern `off`
-- and `bullet`). Those values are set to 0 in Config, RRData and GunFeel, and restored when the
-- option is turned off or the script is unloaded. The game may read them only when a weapon is
-- equipped (re-equip it after turning this on), and the server does not use them.
------------------------------------------------------------------------------------------------

local recoilSaved = {} -- { { t = table, k = key, v = original value } }
local recoilApplied = false
local recoilWarned = false

local function applyNoRecoil()
	local root = game:GetService("ReplicatedStorage"):FindFirstChild("RobRushWeapons")
	if not root then
		return false
	end
	local changed, failed = 0, 0
	local function zero(t, k)
		local old = rawget(t, k)
		if type(old) ~= "number" or old == 0 then
			return
		end
		if pcall(function()
			t[k] = 0
		end) then
			table.insert(recoilSaved, { t = t, k = k, v = old })
			changed += 1
		else
			failed += 1
		end
	end
	local seen = {} -- shared by the three modules: a table reachable from two of them is changed once
	for _, name in ipairs({ "Config", "RRData", "GunFeel" }) do
		local module = root:FindFirstChild(name, true)
		if module and module:IsA("ModuleScript") then
			local ok, data = pcall(require, module)
			if ok and type(data) == "table" then
				local function walk(t, depth)
					if seen[t] or depth > 6 then
						return
					end
					seen[t] = true
					for k, v in pairs(t) do
						if k == "recoil" then
							if type(v) == "number" then
								zero(t, k)
							elseif type(v) == "table" then
								for kk, vv in pairs(v) do
									if kk == "off" and type(vv) == "table" then
										for i in pairs(vv) do
											zero(vv, i)
										end
									elseif kk == "bullet" then
										zero(v, kk)
									end
								end
							end
						elseif k == "spread" and type(v) == "table" then
							-- weapon spread tables (aim / hip / move / air ...): every number inside goes to 0
							local function zeroAll(tbl, level)
								if level > 4 then
									return
								end
								for kk, vv in pairs(tbl) do
									if type(vv) == "number" then
										zero(tbl, kk)
									elseif type(vv) == "table" then
										zeroAll(vv, level + 1)
									end
								end
							end
							zeroAll(v, 0)
						elseif (k == "spreadAim" or k == "spreadHip") and type(v) == "number" then
							zero(t, k)
						elseif type(v) == "table" then
							walk(v, depth + 1)
						end
					end
				end
				pcall(walk, data, 0)
			end
		end
	end
	quietLog(("[ESP] no recoil: %d values set to 0, %d refused"):format(changed, failed))
	if failed > 0 and not recoilWarned then
		recoilWarned = true
		quietLog("[ESP] no recoil: some tables are read-only")
	end
	return changed > 0
end

local function restoreRecoil()
	for i = #recoilSaved, 1, -1 do -- last change first, so a value changed twice ends at the original
		local entry = recoilSaved[i]
		pcall(function()
			entry.t[entry.k] = entry.v
		end)
	end
	table.clear(recoilSaved)
	recoilApplied = false
end

local recoilTimer = 0
table.insert(globalConnections, RunService.Heartbeat:Connect(function(dt)
	recoilTimer += dt
	if recoilTimer < 0.5 then
		return
	end
	recoilTimer = 0
	if Config.NoRecoil and not recoilApplied then
		recoilApplied = true -- one attempt per activation
		applyNoRecoil()
	elseif not Config.NoRecoil and recoilApplied then
		restoreRecoil()
	end
end))

------------------------------------------------------------------------------------------------
-- Mute weapon sounds: every Sound whose name (or its parent's name) looks like a gun sound is set to
-- volume 0, in workspace, SoundService and your PlayerGui, including ones the game creates later.
-- This is a name guess (the game's real sound names are unknown): if a gun sound still plays, send me
-- the sound's name; if another sound is muted by mistake, turn the option off. Original volumes are
-- restored when the option is turned off or the script is unloaded.
------------------------------------------------------------------------------------------------

local MUTE_WORDS = {
	"shot", "shoot", "gunshot", "gunfire", "dryfire", "firing", "gun", "reload", "rifle", "pistol",
	"shotgun", "smg", "muzzle", "bullet", "silenc", "weapon", "sfx", "eject", "shell",
}
local muteSaved = {} -- [Sound] = { volume = original, conn = RBXScriptConnection }

local function looksLikeWeaponSound(sound)
	local text = string.lower(sound.Name .. " " .. (sound.Parent and sound.Parent.Name or ""))
	for _, word in ipairs(MUTE_WORDS) do
		if string.find(text, word, 1, true) then
			return true
		end
	end
	return false
end

local function muteSound(sound)
	if muteSaved[sound] or not looksLikeWeaponSound(sound) then
		return
	end
	local entry = { volume = sound.Volume }
	muteSaved[sound] = entry
	sound.Volume = 0
	entry.conn = sound:GetPropertyChangedSignal("Volume"):Connect(function()
		if Config.MuteWeaponSounds and sound.Volume > 0 then
			sound.Volume = 0
		end
	end)
end

local function unmuteAll()
	for sound, entry in pairs(muteSaved) do
		if entry.conn then
			entry.conn:Disconnect()
		end
		pcall(function()
			sound.Volume = entry.volume
		end)
	end
	table.clear(muteSaved)
end

local function muteRoots()
	local roots = { workspace, game:GetService("SoundService") }
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui then
		table.insert(roots, playerGui)
	end
	return roots
end

local function scanSounds()
	for _, root in ipairs(muteRoots()) do
		for _, d in ipairs(root:GetDescendants()) do
			if d:IsA("Sound") then
				muteSound(d)
			end
		end
	end
end

for _, root in ipairs(muteRoots()) do
	table.insert(globalConnections, root.DescendantAdded:Connect(function(d)
		if Config.MuteWeaponSounds and d:IsA("Sound") then
			muteSound(d)
		end
	end))
end

local muteWasOn = false
local muteTimer = 0
table.insert(globalConnections, RunService.Heartbeat:Connect(function(dt)
	muteTimer += dt
	if muteTimer < 0.5 then
		return
	end
	muteTimer = 0
	if Config.MuteWeaponSounds and not muteWasOn then
		muteWasOn = true
		scanSounds()
	elseif not Config.MuteWeaponSounds and muteWasOn then
		muteWasOn = false
		unmuteAll()
	end
end))

------------------------------------------------------------------------------------------------
-- Instant reload: the weapon dump shows `reloadTime = 2.3` and, in `rr`, `cast = 2.3` next to
-- `minCast = 2`. While the option is on, those two values are set to InstantReloadTime in the game's
-- Config, RRData and GunFeel modules (restored when it is turned off), and any playing animation whose
-- name contains "reload" is sped up 20 times, so it ends almost at once.
-- Unknown: whether the game reads these values only when a weapon is equipped (re-equip it), and
-- whether the server enforces its own reload time (minCast looks like such a limit): if it does, the
-- magazine will only be refilled after that time anyway.
------------------------------------------------------------------------------------------------

local reloadSaved = {} -- { { t = table, k = key, v = original value } }
local reloadApplied = false
local reloadAnimSpeed = 20 -- how much faster the reload animation plays (follows the reload time used)

local function applyInstantReload()
	local root = game:GetService("ReplicatedStorage"):FindFirstChild("RobRushWeapons")
	if not root then
		return
	end
	local changed, failed = 0, 0
	-- Safe mode: the shortest reload the game itself allows (minCast, 2 s in your rc556_m2 dump). Going
	-- under it made the gun look reloaded while the server had not refilled it yet (empty clicks, refunds).
	local function target(t)
		local floor = Config.InstantReloadSafe and tonumber(rawget(t, "minCast")) or nil
		return math.max(Config.InstantReloadTime, floor or 0)
	end
	local function set(t, k, wanted)
		local old = rawget(t, k)
		if type(old) ~= "number" or old <= wanted then
			return
		end
		reloadAnimSpeed = math.clamp(old / math.max(wanted, 0.05), 1, 20)
		if pcall(function()
			t[k] = wanted
		end) then
			table.insert(reloadSaved, { t = t, k = k, v = old })
			changed += 1
		else
			failed += 1
		end
	end
	-- reloadTime (top-level weapon entries) has no minCast next to it: use the smallest minCast seen anywhere.
	local safeFloor = 0
	do
		local seenFloor, lowest = {}, nil
		for _, name in ipairs({ "Config", "RRData", "GunFeel" }) do
			local module = root:FindFirstChild(name, true)
			if module and module:IsA("ModuleScript") then
				local ok, data = pcall(require, module)
				if ok and type(data) == "table" then
					local function scan(t, depth)
						if seenFloor[t] or depth > 6 then
							return
						end
						seenFloor[t] = true
						local value = tonumber(rawget(t, "minCast"))
						if value and (not lowest or value < lowest) then
							lowest = value
						end
						for _, v in pairs(t) do
							if type(v) == "table" then
								scan(v, depth + 1)
							end
						end
					end
					pcall(scan, data, 0)
				end
			end
		end
		safeFloor = lowest or 0
	end
	local seen = {} -- shared by the three modules: a table reachable from two of them is changed once
	for _, name in ipairs({ "Config", "RRData", "GunFeel" }) do
		local module = root:FindFirstChild(name, true)
		if module and module:IsA("ModuleScript") then
			local ok, data = pcall(require, module)
			if ok and type(data) == "table" then
				local function walk(t, depth)
					if seen[t] or depth > 6 then
						return
					end
					seen[t] = true
					for k, v in pairs(t) do
						if k == "reloadTime" then
							set(t, k, Config.InstantReloadSafe and math.max(Config.InstantReloadTime, safeFloor) or Config.InstantReloadTime)
						elseif k == "cast" and rawget(t, "minCast") ~= nil then
							set(t, k, target(t))
						elseif type(v) == "table" then
							walk(v, depth + 1)
						end
					end
				end
				pcall(walk, data, 0)
			end
		end
	end
	quietLog(("[ESP] instant reload: %d values set to %s, %d refused"):format(changed, tostring(Config.InstantReloadTime), failed))
end

local function restoreReload()
	for i = #reloadSaved, 1, -1 do -- last change first, so a value changed twice ends at the original
		local entry = reloadSaved[i]
		pcall(function()
			entry.t[entry.k] = entry.v
		end)
	end
	table.clear(reloadSaved)
	reloadApplied = false
	reloadAnimSpeed = 20
end

table.insert(globalConnections, RunService.Heartbeat:Connect(function()
	if Config.InstantReload then
		if not reloadApplied then
			reloadApplied = true -- one attempt per activation
			applyInstantReload()
		end
		local character = localPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
		if animator then
			for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
				local name = string.lower(track.Animation and track.Animation.Name or track.Name)
				if string.find(name, "reload", 1, true) and track.Speed < reloadAnimSpeed then
					track:AdjustSpeed(reloadAnimSpeed)
				end
			end
		end
	elseif reloadApplied then
		restoreReload()
	end
end))

------------------------------------------------------------------------------------------------
-- Rapid fire: the weapon dump shows the real shot interval is `rr.cd = 0.09` (the top-level `rpm`
-- = 666 is just 60 / 0.09). While the option is on, every `cd` that sits next to a `mag` (a weapon's
-- rr table) is divided by RapidFireMultiplier, and `rpm` is multiplied by it, in the game's Config,
-- RRData and GunFeel modules. Values are restored when the option is turned off or the script is
-- unloaded. You still click yourself (or Auto shoot holds the button).
-- Unknown: whether the game reads them only when a weapon is equipped (re-equip it), and whether the
-- server enforces its own interval: if it does, the extra shots are refused and the damage does not rise.
------------------------------------------------------------------------------------------------

local rapidSaved = {} -- { { t = table, k = key, v = original value } }
local rapidAppliedWith = nil -- multiplier the saved values were written with

local function applyRapidFire(multiplier)
	local root = game:GetService("ReplicatedStorage"):FindFirstChild("RobRushWeapons")
	if not root then
		return
	end
	local changed, failed = 0, 0
	local function change(t, k, value)
		local old = rawget(t, k)
		if type(old) ~= "number" then
			return
		end
		if pcall(function()
			t[k] = value(old)
		end) then
			table.insert(rapidSaved, { t = t, k = k, v = old })
			changed += 1
		else
			failed += 1
		end
	end
	local seen = {} -- shared by the three modules: a table reachable from two of them is changed once
	for _, name in ipairs({ "Config", "RRData", "GunFeel" }) do
		local module = root:FindFirstChild(name, true)
		if module and module:IsA("ModuleScript") then
			local ok, data = pcall(require, module)
			if ok and type(data) == "table" then
				local function walk(t, depth)
					if seen[t] or depth > 6 then
						return
					end
					seen[t] = true
					for k, v in pairs(t) do
						if k == "cd" and rawget(t, "mag") ~= nil then
							change(t, k, function(old) return old / multiplier end)
						elseif k == "rpm" then
							change(t, k, function(old) return old * multiplier end)
						elseif type(v) == "table" then
							walk(v, depth + 1)
						end
					end
				end
				pcall(walk, data, 0)
			end
		end
	end
	quietLog(("[ESP] rapid fire x%s: %d values changed, %d refused"):format(tostring(multiplier), changed, failed))
end

local function restoreRapidFire()
	for i = #rapidSaved, 1, -1 do -- last change first, so a value changed twice ends at the original
		local entry = rapidSaved[i]
		pcall(function()
			entry.t[entry.k] = entry.v
		end)
	end
	table.clear(rapidSaved)
	rapidAppliedWith = nil
end

local rapidTimer = 0
table.insert(globalConnections, RunService.Heartbeat:Connect(function(dt)
	rapidTimer += dt
	if rapidTimer < 0.5 then
		return
	end
	rapidTimer = 0
	local wanted = Config.RapidFire and math.max(Config.RapidFireMultiplier, 1) or nil
	if wanted ~= rapidAppliedWith then
		if rapidAppliedWith then
			restoreRapidFire()
		end
		if wanted then
			rapidAppliedWith = wanted
			applyRapidFire(wanted)
		end
	end
end))

------------------------------------------------------------------------------------------------
-- Rapid fire auto-tune: the server refunds the rounds of shots it refuses (your magazine count goes
-- back up after a shot). While Rapid fire and RapidFireAuto are on, the RRMag_* attributes are watched:
-- a drop of 1-2 is a shot, a rise of 1-2 is a refund. Every 24 shots, with no refund the multiplier is
-- raised by 12 % (up to RapidFireAutoMax); with 2 or more refunds it is lowered by 12 % and that level
-- becomes a ceiling. Each decision is printed. Typing a value in the box turns auto-tune off.
-- Unverified guess: that refunds really show up as +1/+2 on RRMag_*, as you described them.
------------------------------------------------------------------------------------------------

local tune = { shots = 0, refunds = 0, ceiling = nil }
local lastMag = {}

-- "Every shot counts" mode: a refunded round means the server refused that shot (no damage), so the
-- multiplier drops at once (-8 %) and that speed is remembered as the ceiling; after 20 shots in a row
-- without a refund it rises by 4 %, but stays under the ceiling found. 1.0 = the weapon's normal rate.
local function tuneSlowDown()
	local m = Config.RapidFireMultiplier
	tune.ceiling = math.min(tune.ceiling or m, m)
	Config.RapidFireMultiplier = math.max(m * 0.92, 1.0)
	tune.shots = 0
end

local function tuneSpeedUp()
	local m = Config.RapidFireMultiplier
	local limit = Config.RapidFireAutoMax
	if tune.ceiling then
		limit = math.min(limit, tune.ceiling * 0.97)
	end
	Config.RapidFireMultiplier = math.max(math.min(m * 1.04, limit), 1.0)
	tune.shots = 0
end

table.insert(globalConnections, localPlayer.AttributeChanged:Connect(function(name)
	if not string.match(name, "^RRMag_%d+$") then
		return
	end
	local value = localPlayer:GetAttribute(name)
	if type(value) ~= "number" then
		return
	end
	local previous = lastMag[name]
	lastMag[name] = value
	if previous == nil or not (Config.RapidFire and Config.RapidFireAuto) then
		return
	end
	local delta = value - previous
	if delta < 0 and delta >= -2 then
		tune.shots += -delta
		if tune.shots >= 20 then
			tuneSpeedUp()
		end
	elseif delta > 0 and delta <= 2 then
		tuneSlowDown() -- a refunded round: that shot did no damage
	end
end))

------------------------------------------------------------------------------------------------
-- Car look (local only: other players keep seeing the car as it is).
-- Car colour: while you sit in a car, its body parts are painted with the chosen colour (parts whose
-- name looks like a wheel, tyre, glass, window or light are skipped; a part with a SurfaceAppearance
-- may only be tinted). "Off" restores the original colours.
-- Guess: the car is the Model around your seat; part names are not known for this game.
------------------------------------------------------------------------------------------------

local CAR_COLORS = {
	Red = Color3.fromRGB(220, 30, 30), Blue = Color3.fromRGB(40, 90, 230), Green = Color3.fromRGB(40, 180, 70),
	Yellow = Color3.fromRGB(245, 215, 40), Black = Color3.fromRGB(15, 15, 15), White = Color3.fromRGB(245, 245, 245),
	Pink = Color3.fromRGB(255, 105, 180), Orange = Color3.fromRGB(255, 140, 30), Purple = Color3.fromRGB(140, 60, 220),
}
local CAR_SKIP = { "wheel", "tire", "tyre", "glass", "window", "windshield", "light", "lamp", "mirror" }
local carPaintSaved = {} -- [part] = original Color3

local function carModel()
	local character = localPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local seat = humanoid and humanoid.SeatPart
	return seat and silentVehicleOf(seat)
end

local function carRestorePaint()
	for part, color in pairs(carPaintSaved) do
		pcall(function()
			part.Color = color
		end)
	end
	table.clear(carPaintSaved)
end

local function carApply()
	local model = carModel()
	local color = CAR_COLORS[Config.CarColor]
	if not color then
		if next(carPaintSaved) then
			carRestorePaint()
		end
	elseif model then
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") and d.Transparency < 0.5 and d.Material ~= Enum.Material.Glass then
				local name = string.lower(d.Name)
				local skip = false
				for _, word in ipairs(CAR_SKIP) do
					if string.find(name, word, 1, true) then
						skip = true
						break
					end
				end
				if not skip then
					if carPaintSaved[d] == nil then
						carPaintSaved[d] = d.Color
					end
					if d.Color ~= color then
						d.Color = color
					end
				end
			end
		end
	end

end

local carFxTimer = 0
table.insert(globalConnections, RunService.Heartbeat:Connect(function(dt)
	carFxTimer += dt
	if carFxTimer < 0.5 then
		return
	end
	carFxTimer = 0
	pcall(carApply)
end))

------------------------------------------------------------------------------------------------
-- Tracer colour (local only: other players see nothing of this).
-- Beams, Trails and parts named like a tracer/bullet that appear within 15 studs of you (the bullets
-- you fire) get the chosen colour ("Rainbow" = the colour at the moment of the shot).
-- Guess: the tracers really are Beam/Trail/part objects; the game's real names are not known.
------------------------------------------------------------------------------------------------

local function lookColor(name)
	if name == "Rainbow" then
		return Color3.fromHSV((os.clock() * 0.5) % 1, 1, 1)
	end
	return CAR_COLORS[name] -- nil for "Off"
end

local function nearMe(position)
	local character = localPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return root ~= nil and (position - root.Position).Magnitude < 15
end

local function paintTracer(d)
	local color = lookColor(Config.TracerColor)
	if not color then
		return
	end
	if d:IsA("Beam") then
		local attachment = d.Attachment0
		if attachment and nearMe(attachment.WorldPosition) then
			d.Color = ColorSequence.new(color)
		end
	elseif d:IsA("Trail") then
		local part = d.Parent
		if part and part:IsA("BasePart") and nearMe(part.Position) then
			d.Color = ColorSequence.new(color)
		end
	elseif d:IsA("BasePart") then
		local name = string.lower(d.Name)
		if (string.find(name, "tracer", 1, true) or string.find(name, "bullet", 1, true)) and nearMe(d.Position) then
			d.Color = color
		end
	end
end

table.insert(globalConnections, workspace.DescendantAdded:Connect(function(d)
	if Config.TracerColor ~= "Off" and (d:IsA("Beam") or d:IsA("Trail") or d:IsA("BasePart")) then
		task.defer(function()
			pcall(paintTracer, d)
		end)
	end
end))

------------------------------------------------------------------------------------------------
-- Custom gun sound (local only): a sound of your choice plays on every shot. The hook above plays it
-- the moment the weapon sends its "shoot" message, so it follows the shot with no delay. Turn
-- "Mute gun sounds" on too, so the original shot sound does not play over it.
-- The audio ids come from public lists found on the web and were not tested here: since 2022 Roblox keeps
-- many older audios private, so a preset may stay silent. If the console prints "did not load", that
-- sound cannot be used in this game: pick another one.
------------------------------------------------------------------------------------------------

local GUN_SOUNDS = {
	Bubble = 5400707471,
	Bruh = 5044897021,
	Osu = 7147454322,
	Vine = 5153845714,
	Click = 12222242,
	Tap = 4545151526,
	Tick = 153713342,
	Chime = 165413153,
	Ping = 12222216,
	Swoosh = 5153954203,
	Buzz = 138080511,
}

do
	local list = {}
	for name, id in pairs(GUN_SOUNDS) do
		local sound = Instance.new("Sound")
		sound.Name = "WrenchPopAudio" .. name
		sound.SoundId = "rbxassetid://" .. id
		sound.Volume = 1
		sound.Parent = game:GetService("SoundService")
		gunSoundObjects[name] = sound
		table.insert(list, sound)
	end
	-- Load them now, so the first shot is not late; report the ones that cannot be loaded.
	task.spawn(function()
		pcall(function()
			game:GetService("ContentProvider"):PreloadAsync(list)
		end)
		for name, sound in pairs(gunSoundObjects) do
			if not sound.IsLoaded then
				quietLog("[ESP] gun sound " .. name .. " did not load (private or removed audio): pick another one")
			end
		end
	end)
end

table.insert(globalConnections, {
	Disconnect = function()
		for _, sound in pairs(gunSoundObjects) do
			pcall(function()
				sound:Destroy()
			end)
		end
		table.clear(gunSoundObjects)
	end,
})

------------------------------------------------------------------------------------------------
-- Game FOV: sets the camera's field of view (Roblox accepts 1 to 120; its normal value is 70). The
-- game's own FOV changes (aiming zoom, sprint...) are kept: they are shifted by the same amount, so
-- the FOV you set is the one you see when walking, and aiming still zooms in. Turning the option off
-- gives the game's own value back. Local only.
------------------------------------------------------------------------------------------------

local fovBase = nil -- the game's own FOV last seen
local fovLast = nil -- the FOV this script wrote last

RunService:BindToRenderStep("WrenchEspFov", Enum.RenderPriority.Camera.Value + 2, function()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local current = camera.FieldOfView
	if fovLast == nil or math.abs(current - fovLast) > 0.001 then
		fovBase = current -- the game changed it (or first frame): that is the new base
	end
	if Config.CustomFov and fovBase then
		local wanted = math.clamp(fovBase + (Config.GameFov - 70), 1, 120)
		camera.FieldOfView = wanted
		fovLast = wanted
	else
		fovLast = current
	end
end)
table.insert(globalConnections, {
	Disconnect = function()
		pcall(function()
			RunService:UnbindFromRenderStep("WrenchEspFov")
		end)
		local camera = workspace.CurrentCamera
		if camera and fovBase and fovLast and math.abs(camera.FieldOfView - fovLast) < 0.001 then
			camera.FieldOfView = fovBase
		end
	end,
})

------------------------------------------------------------------------------------------------
-- Crosshair: a custom sight drawn at the centre of the screen (local only). Shape, colour and size are
-- chosen in the Fast category. The game's own crosshair is not removed.
------------------------------------------------------------------------------------------------

local crosshairGui = Instance.new("ScreenGui")
crosshairGui.Name = "WrenchEspCrosshair"
crosshairGui.ResetOnSpawn = false
crosshairGui.IgnoreGuiInset = true
crosshairGui.DisplayOrder = 997
crosshairGui.Parent = rootParent

local crosshairRoot = Instance.new("Frame")
crosshairRoot.AnchorPoint = Vector2.new(0.5, 0.5)
crosshairRoot.Position = UDim2.fromScale(0.5, 0.5)
crosshairRoot.Size = UDim2.fromOffset(0, 0)
crosshairRoot.BackgroundTransparency = 1
crosshairRoot.Parent = crosshairGui

local crosshairParts = {} -- pieces whose colour follows Config.CrosshairColor
local crosshairSignature = nil

local function crosshairColor()
	if Config.CrosshairColor == "Rainbow" then
		return Color3.fromHSV((os.clock() * 0.5) % 1, 1, 1)
	end
	return CAR_COLORS[Config.CrosshairColor] or Color3.new(1, 1, 1)
end

local function crosshairBar(width, height, x, y, rotation)
	local bar = Instance.new("Frame")
	bar.AnchorPoint = Vector2.new(0.5, 0.5)
	bar.Size = UDim2.fromOffset(width, height)
	bar.Position = UDim2.fromOffset(x, y)
	bar.Rotation = rotation or 0
	bar.BorderSizePixel = 0
	bar.Parent = crosshairRoot
	table.insert(crosshairParts, { object = bar, kind = "fill" })
	return bar
end

local function crosshairRebuild()
	crosshairRoot:ClearAllChildren()
	table.clear(crosshairParts)
	local size = math.max(Config.CrosshairSize, 2)
	local thick = math.max(2, math.floor(size / 8))
	local shape = Config.CrosshairShape
	if shape == "Dot" then
		local dot = crosshairBar(math.max(size / 2, 3), math.max(size / 2, 3), 0, 0)
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(1, 0)
		c.Parent = dot
	elseif shape == "Cross" then
		local gap = math.floor(size / 4)
		local arm = size / 2 - gap
		crosshairBar(thick, arm, 0, -(gap + arm / 2))
		crosshairBar(thick, arm, 0, gap + arm / 2)
		crosshairBar(arm, thick, -(gap + arm / 2), 0)
		crosshairBar(arm, thick, gap + arm / 2, 0)
	elseif shape == "X" then
		crosshairBar(thick, size, 0, 0, 45)
		crosshairBar(thick, size, 0, 0, -45)
	elseif shape == "Circle" or shape == "Square" then
		local ring = Instance.new("Frame")
		ring.AnchorPoint = Vector2.new(0.5, 0.5)
		ring.Size = UDim2.fromOffset(size, size)
		ring.Position = UDim2.fromOffset(0, 0)
		ring.BackgroundTransparency = 1
		ring.BorderSizePixel = 0
		ring.Parent = crosshairRoot
		local stroke = Instance.new("UIStroke")
		stroke.Thickness = math.max(1.5, thick / 2)
		stroke.Parent = ring
		table.insert(crosshairParts, { object = stroke, kind = "stroke" })
		if shape == "Circle" then
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(1, 0)
			c.Parent = ring
		end
	end
end

table.insert(globalConnections, RunService.RenderStepped:Connect(function()
	crosshairGui.Enabled = Config.Crosshair
	if not Config.Crosshair then
		return
	end
	local signature = Config.CrosshairShape .. "|" .. tostring(Config.CrosshairSize)
	if signature ~= crosshairSignature then
		crosshairSignature = signature
		crosshairRebuild()
	end
	local color = crosshairColor()
	for _, piece in ipairs(crosshairParts) do
		if piece.kind == "stroke" then
			piece.object.Color = color
		else
			piece.object.BackgroundColor3 = color
		end
	end
end))

table.insert(globalConnections, {
	Disconnect = function()
		pcall(function()
			crosshairGui:Destroy()
		end)
	end,
})

------------------------------------------------------------------------------------------------
-- Silent aim circle: the area (SilentAimFov pixels around the cursor) where an enemy's head is picked.
------------------------------------------------------------------------------------------------

local circleGui = Instance.new("ScreenGui")
circleGui.Name = "WrenchEspCircle"
circleGui.ResetOnSpawn = false
circleGui.IgnoreGuiInset = true -- GetMouseLocation is in viewport coordinates, inset included
circleGui.DisplayOrder = 998
circleGui.Parent = rootParent

local circle = Instance.new("Frame")
circle.AnchorPoint = Vector2.new(0.5, 0.5)
circle.BackgroundTransparency = 1
circle.BorderSizePixel = 0
circle.Visible = false
circle.Parent = circleGui
local circleCorner = Instance.new("UICorner")
circleCorner.CornerRadius = UDim.new(1, 0)
circleCorner.Parent = circle
local circleStroke = Instance.new("UIStroke")
circleStroke.Color = Color3.fromRGB(255, 255, 255)
circleStroke.Transparency = 0.4
circleStroke.Thickness = 1.5
circleStroke.Parent = circle

table.insert(globalConnections, RunService.RenderStepped:Connect(function()
	circle.Visible = Config.SilentAim and Config.SilentAimShowCircle
	local camera = workspace.CurrentCamera
	if circle.Visible and camera then
		local center = Config.SilentAimFixedCenter and camera.ViewportSize / 2 or UserInputService:GetMouseLocation()
		circle.Position = UDim2.fromOffset(center.X, center.Y)
		-- A FOV wider than the screen would be drawn off-screen (invisible): it is drawn at the largest size
		-- that fits, in yellow, meaning "the real zone is bigger than this, it covers the whole screen".
		local fits = math.min(camera.ViewportSize.X, camera.ViewportSize.Y) / 2 - 4
		local radius = math.min(Config.SilentAimFov, fits)
		circleStroke.Color = Config.SilentAimFov > fits and Color3.fromRGB(255, 220, 60) or Color3.fromRGB(255, 255, 255)
		circle.Size = UDim2.fromOffset(radius * 2, radius * 2)
	end
end))

------------------------------------------------------------------------------------------------
-- Free cam: the camera becomes Scriptable and flies by itself while the character stays where it is.
-- Hold the right mouse button to look, W/A/S/D to move, E up, Q down, Left Shift = x3 speed,
-- mouse wheel changes the speed. The game's own movement controls are switched off meanwhile and
-- switched back on when the option is turned off or the script is unloaded.
------------------------------------------------------------------------------------------------

local freeCam = { active = false, yaw = 0, pitch = 0, position = Vector3.zero, speed = nil, controls = nil, saved = nil }

local function freeCamControls()
	if freeCam.controls ~= nil then
		return freeCam.controls or nil
	end
	local ok, controls = pcall(function()
		return require(localPlayer:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule", 2)):GetControls()
	end)
	freeCam.controls = (ok and controls) or false
	return freeCam.controls or nil
end

local function freeCamStop()
	if not freeCam.active then
		return
	end
	freeCam.active = false
	pcall(RunService.UnbindFromRenderStep, RunService, "WrenchEspFreeCam")
	UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	local camera = workspace.CurrentCamera
	if camera and freeCam.saved then
		camera.CameraType = freeCam.saved.type
		local humanoid = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
		camera.CameraSubject = humanoid or freeCam.saved.subject
	end
	local controls = freeCamControls()
	if controls then
		pcall(controls.Enable, controls)
	end
	freeCam.saved = nil
end

local function freeCamStart()
	local camera = workspace.CurrentCamera
	if freeCam.active or not camera then
		return
	end
	freeCam.active = true
	freeCam.saved = { type = camera.CameraType, subject = camera.CameraSubject }
	freeCam.position = camera.CFrame.Position
	local pitch, yaw = camera.CFrame:ToOrientation()
	freeCam.pitch, freeCam.yaw = pitch, yaw
	freeCam.speed = Config.FreeCamSpeed
	camera.CameraType = Enum.CameraType.Scriptable
	local controls = freeCamControls()
	if controls then
		pcall(controls.Disable, controls)
	end
	RunService:BindToRenderStep("WrenchEspFreeCam", Enum.RenderPriority.Camera.Value + 3, function(dt)
		local cam = workspace.CurrentCamera
		if not (freeCam.active and cam) then
			return
		end
		cam.CameraType = Enum.CameraType.Scriptable
		if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
			UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
			local delta = UserInputService:GetMouseDelta()
			freeCam.yaw -= math.rad(delta.X * 0.25)
			freeCam.pitch = math.clamp(freeCam.pitch - math.rad(delta.Y * 0.25), math.rad(-89), math.rad(89))
		else
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		end
		local rotation = CFrame.fromOrientation(freeCam.pitch, freeCam.yaw, 0)
		local move = Vector3.zero
		local function down(key)
			return UserInputService:IsKeyDown(key)
		end
		if not UserInputService:GetFocusedTextBox() then
			if down(Enum.KeyCode.W) then move += rotation.LookVector end
			if down(Enum.KeyCode.S) then move -= rotation.LookVector end
			if down(Enum.KeyCode.D) then move += rotation.RightVector end
			if down(Enum.KeyCode.A) then move -= rotation.RightVector end
			if down(Enum.KeyCode.E) then move += Vector3.yAxis end
			if down(Enum.KeyCode.Q) then move -= Vector3.yAxis end
		end
		local speed = freeCam.speed or Config.FreeCamSpeed
		if down(Enum.KeyCode.LeftShift) then
			speed *= 3
		end
		if move.Magnitude > 0 then
			freeCam.position += move.Unit * speed * dt
		end
		cam.CFrame = CFrame.new(freeCam.position) * rotation
	end)
end

table.insert(globalConnections, UserInputService.InputChanged:Connect(function(input, processed)
	if freeCam.active and input.UserInputType == Enum.UserInputType.MouseWheel then
		local base = freeCam.speed or Config.FreeCamSpeed
		freeCam.speed = math.clamp(base * (1.15 ^ input.Position.Z), 5, 500)
	end
end))

table.insert(globalConnections, RunService.Heartbeat:Connect(function()
	if Config.FreeCam and not freeCam.active then
		freeCamStart()
	elseif not Config.FreeCam and freeCam.active then
		freeCamStop()
	elseif freeCam.active and freeCam.speed and Config.FreeCamSpeed ~= freeCam.lastBox then
		-- the number box was edited: it sets the speed again
		freeCam.speed = Config.FreeCamSpeed
	end
	freeCam.lastBox = Config.FreeCamSpeed
end))

table.insert(globalConnections, {
	Disconnect = function()
		freeCamStop()
	end,
})

------------------------------------------------------------------------------------------------
-- Saved config: "Save config" writes every on/off, number and text setting to a file with the
-- executor's writefile (Mulba_config.json, in its workspace folder); the file is read back each time the
-- script starts, so your choices come back. "Reset" deletes nothing: it only loads the defaults of this
-- script version for this session. Needs writefile/readfile/isfile in your executor.
------------------------------------------------------------------------------------------------

local CONFIG_FILE = "Mulba_config.json"
local configDefaults = {}
for key, value in pairs(Config) do
	local kind = type(value)
	if kind == "boolean" or kind == "number" or kind == "string" then
		configDefaults[key] = value
	end
end

local function configSave()
	if not (writefile and typeof(writefile) == "function") then
		quietLog("[ESP] config: writefile is not available in this executor")
		return false
	end
	local data = {}
	for key in pairs(configDefaults) do
		data[key] = Config[key]
	end
	local ok, err = pcall(function()
		writefile(CONFIG_FILE, game:GetService("HttpService"):JSONEncode(data))
	end)
	if not ok then
		quietLog("[ESP] config: save failed: " .. tostring(err))
	end
	return ok
end

local function configLoad()
	if not (readfile and isfile and isfile(CONFIG_FILE)) then
		return false
	end
	local ok, data = pcall(function()
		return game:GetService("HttpService"):JSONDecode(readfile(CONFIG_FILE))
	end)
	if not ok or type(data) ~= "table" then
		quietLog("[ESP] config: file unreadable")
		return false
	end
	local count = 0
	for key, value in pairs(data) do
		if configDefaults[key] ~= nil and type(value) == type(configDefaults[key]) then
			Config[key] = value
			count += 1
		end
	end
	quietLog(("[ESP] config: %d saved settings loaded from %s"):format(count, CONFIG_FILE))
	return true
end

local function configReset()
	for key, value in pairs(configDefaults) do
		Config[key] = value
	end
end

configLoad() -- before the panel is built, so its rows show the saved values
Config.FreeCam = false -- never start with the camera detached

------------------------------------------------------------------------------------------------
-- Panel: small, dark, draggable, collapsible.
------------------------------------------------------------------------------------------------

local buttonGui = Instance.new("ScreenGui")
buttonGui.Name = "WrenchEspPanel"
buttonGui.ResetOnSpawn = false
buttonGui.DisplayOrder = 999
buttonGui.Parent = rootParent

local Theme = {
	Panel = Color3.fromRGB(0, 0, 0),
	Row = Color3.fromRGB(18, 18, 18),
	Off = Color3.fromRGB(70, 70, 70),
	Accent = Color3.fromRGB(255, 255, 255),
	Text = Color3.fromRGB(235, 235, 245),
	Muted = Color3.fromRGB(150, 150, 150),
	Danger = Color3.fromRGB(255, 92, 100),
}

local function corner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
	return c
end

local function makeText(parent, text, size, color, font)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Text = text
	t.TextSize = size
	t.TextColor3 = color
	t.Font = font or Enum.Font.GothamMedium
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.Parent = parent
	return t
end

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.Size = UDim2.fromOffset(390, 0)
panel.AutomaticSize = Enum.AutomaticSize.Y
panel.Position = UDim2.new(1, -406, 0, 16)
panel.BackgroundColor3 = Theme.Panel
panel.BorderSizePixel = 0
panel.Parent = buttonGui
corner(panel, 10)

local panelStroke = Instance.new("UIStroke")
panelStroke.Color = Color3.fromRGB(52, 52, 66)
panelStroke.Thickness = 1
panelStroke.Parent = panel

local panelLayout = Instance.new("UIListLayout")
panelLayout.SortOrder = Enum.SortOrder.LayoutOrder
panelLayout.Parent = panel

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 32)
header.BackgroundTransparency = 1
header.LayoutOrder = 1
header.Parent = panel

local accentDot = Instance.new("Frame")
accentDot.Size = UDim2.fromOffset(8, 8)
accentDot.Position = UDim2.fromOffset(12, 12)
accentDot.BackgroundColor3 = Theme.Accent
accentDot.BorderSizePixel = 0
accentDot.Parent = header
corner(accentDot, 4)

local title = makeText(header, "Mulba", 14, Theme.Text, Enum.Font.GothamBold)
title.Position = UDim2.fromOffset(28, 0)
title.Size = UDim2.new(1, -64, 1, 0)

local collapse = Instance.new("TextButton")
collapse.Size = UDim2.fromOffset(24, 24)
collapse.Position = UDim2.new(1, -30, 0, 4)
collapse.BackgroundTransparency = 1
collapse.Text = "-"
collapse.TextSize = 18
collapse.Font = Enum.Font.GothamBold
collapse.TextColor3 = Theme.Muted
collapse.Parent = header

local body = Instance.new("Frame")
body.Size = UDim2.new(1, 0, 0, 0)
body.AutomaticSize = Enum.AutomaticSize.Y
body.BackgroundTransparency = 1
body.LayoutOrder = 2
body.Parent = panel

local bodyLayout = Instance.new("UIListLayout")
bodyLayout.Padding = UDim.new(0, 4)
bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
bodyLayout.Parent = body

local bodyPadding = Instance.new("UIPadding")
bodyPadding.PaddingLeft = UDim.new(0, 8)
bodyPadding.PaddingRight = UDim.new(0, 8)
bodyPadding.PaddingBottom = UDim.new(0, 8)
bodyPadding.Parent = body

local switchSyncs = {}
local rowParent = body -- where addToggle / addNumberBox put their rows (the current tab)
local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

-- boxKey (optional): a small number box on the same row, bound to that Config key.
local function addToggle(order, labelText, configKey, boxKey)
	local row = Instance.new("TextButton")
	row.Size = UDim2.new(1, 0, 0, 28)
	row.BackgroundColor3 = Theme.Row
	row.BorderSizePixel = 0
	row.AutoButtonColor = false
	row.Text = ""
	row.LayoutOrder = order
	row.Parent = rowParent
	corner(row, 7)

	local text = makeText(row, labelText, 13, Theme.Text)
	text.Position = UDim2.fromOffset(10, 0)
	text.Size = UDim2.new(1, -60, 1, 0)

	local track = Instance.new("Frame")
	track.Size = UDim2.fromOffset(32, 16)
	track.Position = UDim2.new(1, -42, 0.5, -8)
	track.BorderSizePixel = 0
	track.Parent = row
	corner(track, 8)

	if boxKey then
		local box = Instance.new("TextBox")
		box.Size = UDim2.fromOffset(40, 20)
		box.Position = UDim2.new(1, -90, 0.5, -10)
		box.BackgroundColor3 = Color3.new(1, 1, 1)
		box.BorderSizePixel = 0
		box.ClearTextOnFocus = true
		box.Text = tostring(Config[boxKey])
		box.TextSize = 12
		box.Font = Enum.Font.GothamBold
		box.TextColor3 = Color3.new(0, 0, 0)
		box.Parent = row
		corner(box, 6)
		box.FocusLost:Connect(function()
			local cleaned = string.gsub(string.gsub(box.Text, ",", "."), "[^%d%.%-]", "")
			local value = tonumber(cleaned)
			if value and value == value then
				Config[boxKey] = math.clamp(value, 1, boxKey == "GameFov" and 120 or Config.SpeedMax)
				if boxKey == "RapidFireMultiplier" then
					Config.RapidFireAuto = false -- a typed value means manual
				end
			end
			box.Text = tostring(Config[boxKey])
		end)
	end

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(12, 12)
	knob.BackgroundColor3 = Color3.new(1, 1, 1)
	knob.BorderSizePixel = 0
	knob.Parent = track
	corner(knob, 6)

	local function sync(animate)
		local on = Config[configKey] == true
		local trackColor = on and Theme.Accent or Theme.Off
		local knobColor = on and Color3.new(0, 0, 0) or Color3.new(1, 1, 1)
		local knobPos = on and UDim2.fromOffset(18, 2) or UDim2.fromOffset(2, 2)
		if animate then
			TweenService:Create(track, tweenInfo, { BackgroundColor3 = trackColor }):Play()
			TweenService:Create(knob, tweenInfo, { Position = knobPos, BackgroundColor3 = knobColor }):Play()
		else
			track.BackgroundColor3 = trackColor
			knob.Position = knobPos
			knob.BackgroundColor3 = knobColor
		end
	end

	row.MouseButton1Click:Connect(function()
		Config[configKey] = not Config[configKey]
		sync(true)
	end)

	sync(false)
	table.insert(switchSyncs, sync)
end

-- Typed number field: Enter or click-away applies it, invalid input reverts to the current value.
local function addNumberBox(order, labelText, configKey)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 28)
	row.BackgroundColor3 = Theme.Row
	row.BorderSizePixel = 0
	row.LayoutOrder = order
	row.Parent = rowParent
	corner(row, 7)

	local text = makeText(row, labelText, 13, Theme.Text)
	text.Position = UDim2.fromOffset(10, 0)
	text.Size = UDim2.new(1, -80, 1, 0)

	local box = Instance.new("TextBox")
	box.Size = UDim2.fromOffset(52, 20)
	box.Position = UDim2.new(1, -60, 0.5, -10)
	box.BackgroundColor3 = Color3.new(1, 1, 1)
	box.BorderSizePixel = 0
	box.ClearTextOnFocus = true
	box.Text = tostring(Config[configKey])
	box.PlaceholderText = "0"
	box.TextSize = 13
	box.Font = Enum.Font.GothamBold
	box.TextColor3 = Color3.new(0, 0, 0)
	box.Parent = row
	corner(box, 6)

	box.FocusLost:Connect(function()
		-- Accept "120", " 120 ", "120,5": keep digits, dot and minus only.
		local cleaned = string.gsub(string.gsub(box.Text, ",", "."), "[^%d%.%-]", "")
		local value = tonumber(cleaned)
		if value and value == value then
			Config[configKey] = math.clamp(value, Config.SpeedMin, Config.SpeedMax)
		end
		box.Text = tostring(Config[configKey])
	end)
end

-- Row with a button that cycles through a fixed list of text values.
local function addChoice(order, labelText, configKey, options)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 28)
	row.BackgroundColor3 = Theme.Row
	row.BorderSizePixel = 0
	row.LayoutOrder = order
	row.Parent = rowParent
	corner(row, 7)

	local text = makeText(row, labelText, 13, Theme.Text)
	text.Position = UDim2.fromOffset(10, 0)
	text.Size = UDim2.new(1, -80, 1, 0)

	local button = Instance.new("TextButton")
	button.Size = UDim2.fromOffset(52, 20)
	button.Position = UDim2.new(1, -60, 0.5, -10)
	button.BackgroundColor3 = Color3.new(1, 1, 1)
	button.BorderSizePixel = 0
	button.AutoButtonColor = true
	button.TextSize = 12
	button.Font = Enum.Font.GothamBold
	button.TextColor3 = Color3.new(0, 0, 0)
	button.Parent = row
	corner(button, 6)

	local function show()
		button.Text = tostring(Config[configKey])
	end
	button.MouseButton1Click:Connect(function()
		local index = table.find(options, Config[configKey]) or 0
		Config[configKey] = options[index % #options + 1]
		show()
	end)
	show()
end

-- A plain button row; the text shows what happened for a moment.
local function addButton(order, labelText, onClick)
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(1, 0, 0, 28)
	button.BackgroundColor3 = Color3.new(1, 1, 1)
	button.BorderSizePixel = 0
	button.AutoButtonColor = true
	button.Text = labelText
	button.TextSize = 13
	button.Font = Enum.Font.GothamBold
	button.TextColor3 = Color3.new(0, 0, 0)
	button.LayoutOrder = order
	button.Parent = rowParent
	corner(button, 7)
	button.MouseButton1Click:Connect(function()
		local ok = onClick()
		button.Text = (ok == false) and "Failed (see console)" or "Done"
		task.delay(1.2, function()
			if button.Parent then
				button.Text = labelText
			end
		end)
	end)
end

-- Categories side by side; each one shows its own options below.
local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, 0, 0, 0)
tabBar.AutomaticSize = Enum.AutomaticSize.Y
tabBar.BackgroundTransparency = 1
tabBar.LayoutOrder = 0
tabBar.Parent = body
local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Wraps = true
tabLayout.Padding = UDim.new(0, 4)
tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabLayout.Parent = tabBar

local tabs = {}
local function selectTab(chosen)
	for _, tab in ipairs(tabs) do
		local on = tab == chosen
		tab.content.Visible = on
		tab.button.BackgroundColor3 = on and Color3.new(1, 1, 1) or Theme.Row
		tab.button.TextColor3 = on and Color3.new(0, 0, 0) or Theme.Text
	end
end

local function addTab(name)
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(0, 0, 0, 24)
	button.AutomaticSize = Enum.AutomaticSize.X
	button.BackgroundColor3 = Theme.Row
	button.BorderSizePixel = 0
	button.AutoButtonColor = false
	button.Text = name
	button.TextSize = 12
	button.Font = Enum.Font.GothamBold
	button.TextColor3 = Theme.Text
	button.LayoutOrder = #tabs + 1
	button.Parent = tabBar
	corner(button, 6)
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 8)
	pad.PaddingRight = UDim.new(0, 8)
	pad.Parent = button

	local content = Instance.new("Frame")
	content.Size = UDim2.new(1, 0, 0, 0)
	content.AutomaticSize = Enum.AutomaticSize.Y
	content.BackgroundTransparency = 1
	content.LayoutOrder = 1
	content.Visible = false
	content.Parent = body
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 4)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = content

	local tab = { button = button, content = content }
	table.insert(tabs, tab)
	button.MouseButton1Click:Connect(function()
		selectTab(tab)
	end)
	rowParent = content
end

addTab("ESP")
addToggle(1, "ESP", "Enabled")
addToggle(2, "Inventory", "ShowInventory")
addToggle(3, "Corner box", "ShowCornerBox")

addTab("Combat")
addToggle(1, "Aimbot", "Aimbot")
addToggle(2, "Silent aim", "SilentAim")
addToggle(3, "Silent aim FOV", "SilentAimShowCircle", "SilentAimFov")
addToggle(4, "No recoil + spread", "NoRecoil")
addToggle(5, "Instant reload", "InstantReload")
addToggle(6, "Rapid fire", "RapidFire", "RapidFireMultiplier")
addToggle(7, "Mute gun sounds", "MuteWeaponSounds")
addChoice(8, "Tracer color", "TracerColor", { "Off", "Red", "Blue", "Green", "Yellow", "Black", "White", "Pink", "Orange", "Purple", "Rainbow" })
addToggle(10, "FOV", "CustomFov", "GameFov")
addChoice(9, "Gun sound", "GunSound", { "Off", "Bubble", "Bruh", "Osu", "Vine", "Click", "Tap", "Tick", "Chime", "Ping", "Swoosh", "Buzz" })

addTab("Fast")
addToggle(2, "Crosshair", "Crosshair", "CrosshairSize")
addChoice(3, "Crosshair shape", "CrosshairShape", { "Cross", "Dot", "Circle", "Square", "X" })
addChoice(4, "Crosshair color", "CrosshairColor", { "Red", "Blue", "Green", "Yellow", "Black", "White", "Pink", "Orange", "Purple", "Rainbow" })
addToggle(5, "Free cam", "FreeCam", "FreeCamSpeed")

addTab("Car")
addToggle(1, "Car speed", "CarSpeedEnabled")
addNumberBox(2, "Car speed value", "CarSpeed")
addChoice(3, "Car color", "CarColor", { "Off", "Red", "Blue", "Green", "Yellow", "Black", "White", "Pink", "Orange", "Purple" })

-- Mobile HUD editor: changes only the local appearance/position of existing game GUI buttons.
-- No input simulation, game remotes, or changes to button actions.
addTab("Mobile HUD")
-- Fonction (et non simple "do") : ses variables locales ont leur propre limite de 200 ; dans le bloc principal elles dépassaient
-- la limite du fichier ("Out of local registers") et le script ne se lançait plus.
;(function()
	local playerGui = localPlayer:WaitForChild("PlayerGui")
	local saved = setmetatable({}, { __mode = "k" })
	local layoutSaved = {} -- chemin du bouton -> réglage courant (tenu à jour en direct, écrit dans le fichier par "Terminer")
	local lockedPaths = {} -- boutons verrouillés (bouton "Verrouiller") : jamais modifiables, sauvegardés dans Mulba_hud.json
	local function pathOf(obj)
		local full = obj:GetFullName()
		local base = playerGui:GetFullName() .. "."
		if string.sub(full, 1, #base) == base then return string.sub(full, #base + 1) end
		return full
	end
	local excluded = setmetatable({}, { __mode = "k" }) -- éléments que le jeu repositionne lui-même : on n'y touche plus du tout
	local handles = {}
	local selected, drag, editing = nil, nil, false
	local overlay = Instance.new("ScreenGui")
	overlay.Name = "WrenchMobileHudEditor"
	overlay.ResetOnSpawn = false
	overlay.IgnoreGuiInset = true
	pcall(function() overlay.ScreenInsets = Enum.ScreenInsets.None end)
	overlay.DisplayOrder = 10000
	overlay.Enabled = false
	overlay.Parent = playerGui

	local layer = Instance.new("Frame")
	layer.Name = "Handles"
	layer.Size = UDim2.fromScale(1, 1)
	layer.BackgroundTransparency = 1
	layer.Parent = overlay

	local toolbar = Instance.new("Frame")
	toolbar.AnchorPoint = Vector2.new(0.5, 0)
	toolbar.Position = UDim2.new(0.5, 0, 0, 48)
	toolbar.Size = UDim2.new(0.96, 0, 0, 115)
	toolbar.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
	toolbar.ZIndex = 20
	toolbar.Parent = layer
	corner(toolbar, 8)
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(500, 115)
	limit.Parent = toolbar

	local status = makeText(toolbar, "Touche un bouton du jeu", 12, Theme.Text, Enum.Font.GothamBold)
	status.Position = UDim2.fromOffset(8, 3)
	status.Size = UDim2.new(1, -44, 0, 20)
	status.TextTruncate = Enum.TextTruncate.AtEnd
	status.ZIndex = 21
	local toolbarItems = { status } -- tout ce qui se cache quand la barre est réduite

	-- Petit bouton pour réduire / rouvrir la barre d'outils (elle cachait l'écran).
	local collapsed = false
	local toggleBar = Instance.new("TextButton")
	toggleBar.Size = UDim2.fromOffset(32, 20)
	toggleBar.Position = UDim2.new(1, -36, 0, 3)
	toggleBar.BackgroundColor3 = Theme.Row
	toggleBar.TextColor3 = Theme.Text
	toggleBar.Text = "-"
	toggleBar.TextSize = 14
	toggleBar.Font = Enum.Font.GothamBold
	toggleBar.ZIndex = 23
	toggleBar.Parent = toolbar
	corner(toggleBar, 5)
	toggleBar.Activated:Connect(function()
		collapsed = not collapsed
		for _, item in ipairs(toolbarItems) do item.Visible = not collapsed end
		toggleBar.Text = collapsed and "+" or "-"
		if collapsed then
			limit.MaxSize = Vector2.new(60, 26)
			toolbar.Size = UDim2.fromOffset(60, 26)
		else
			limit.MaxSize = Vector2.new(500, 115)
			toolbar.Size = UDim2.new(0.96, 0, 0, 115)
		end
	end)

	local function control(text, col, line, callback)
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(1/3, -6, 0, 26)
		b.Position = UDim2.new(col/3, 3, 0, 25 + line*29)
		b.BackgroundColor3 = Theme.Row
		b.TextColor3 = Theme.Text
		b.Text = text
		b.TextSize = 12
		b.Font = Enum.Font.GothamBold
		b.ZIndex = 22
		b.Parent = toolbar
		corner(b, 5)
		b.Activated:Connect(callback)
		table.insert(toolbarItems, b)
	end

	-- Bouton à flèche verte (petit bouton avec une image ou un court texte vert) : il garde sa place d'origine, jamais modifiable.
	-- C'est une détection par la couleur (le vrai nom du bouton n'est pas connu) ; "Verrouiller" sert pour les autres cas.
	local autoCache = setmetatable({}, { __mode = "k" })
	local function isGreen(c)
		return c.G > 0.65 and c.G - c.R > 0.2 and c.G - c.B > 0.35
	end
	local function autoLocked(obj)
		local cached = autoCache[obj]
		if cached ~= nil then return cached end
		if not obj:IsA("GuiButton") then return false end
		local size = obj.AbsoluteSize
		if size.X <= 0 or size.Y <= 0 then return false end -- pas encore dessiné : on ne décide pas
		local found = false
		if size.X <= 110 and size.Y <= 110 then
			local list = obj:GetDescendants()
			table.insert(list, obj)
			for _, d in ipairs(list) do
				if (d:IsA("ImageLabel") or d:IsA("ImageButton")) and isGreen(d.ImageColor3) then
					found = true
					break
				end
				if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" and #d.Text <= 2 and isGreen(d.TextColor3) then
					found = true
					break
				end
			end
		end
		autoCache[obj] = found
		if found then print("[HUD] bouton à flèche verte verrouillé (place d'origine) : " .. pathOf(obj)) end
		return found
	end

	local function isGameButton(obj)
		local lowered = string.lower(obj.Name)
		local movable = obj:IsA("GuiButton")
			or (obj:IsA("GuiObject") and (string.find(lowered, "thumbstick", 1, true) or string.find(lowered, "jump", 1, true)))
		if not movable or excluded[obj] or not obj:IsDescendantOf(playerGui) then return false end
		if lockedPaths[pathOf(obj)] or autoLocked(obj) then
			excluded[obj] = true
			return false
		end
		if obj.AbsoluteSize.X < 8 or obj.AbsoluteSize.Y < 8 then return false end
		local p = obj
		while p and p ~= playerGui do
			if p == overlay or p == buttonGui or p == container or p.Name:match("^Wrench") then return false end
			if p:IsA("GuiObject") and not p.Visible then return false end
			if p:IsA("ScreenGui") then return p.Enabled end
			p = p.Parent
		end
		return false
	end

	-- Valeurs d'origine (transparences) d'un élément, retenues une seule fois.
	local function captureProps(state, item)
		local props = state.props[item] or {}
		state.props[item] = props
		local function capture(key)
			if props[key] == nil then props[key] = item[key] end
		end
		if item:IsA("GuiObject") then capture("BackgroundTransparency") end
		if item:IsA("ImageLabel") or item:IsA("ImageButton") then capture("ImageTransparency") end
		if item:IsA("TextLabel") or item:IsA("TextButton") or item:IsA("TextBox") then
			capture("TextTransparency")
			capture("TextStrokeTransparency")
		end
		if item:IsA("UIStroke") then capture("Transparency") end
	end

	local function remember(obj)
		local state = saved[obj]
		if not state then
			state = { position = obj.Position, size = obj.Size, scale = 1, fade = 0, props = {} }
			saved[obj] = state
		end
		captureProps(state, obj)
		for _, child in ipairs(obj:GetDescendants()) do captureProps(state, child) end
		return state
	end

	-- Tient à jour, en mémoire, le réglage d'un bouton (position, taille, transparence). Si le jeu détruit puis recrée le
	-- bouton (ex. changement d'arme), le réglage est ré-appliqué au nouveau.
	local function record(obj)
		local state = saved[obj]
		if not state then return end
		local path = pathOf(obj)
		if state.wantPos or state.wantSize or state.fade > 0 then
			local rec = { fade = state.fade, scale = state.scale }
			if state.wantPos then
				local v = state.wantPos
				rec.pos = { v.X.Scale, v.X.Offset, v.Y.Scale, v.Y.Offset }
			end
			if state.wantSize then
				local v = state.wantSize
				rec.size = { v.X.Scale, v.X.Offset, v.Y.Scale, v.Y.Offset }
			end
			layoutSaved[path] = rec
		else
			layoutSaved[path] = nil
		end
	end

	local function managed(obj)
		local p = obj.Parent
		return p and (p:FindFirstChildWhichIsA("UIGridStyleLayout") ~= nil
			or p:FindFirstChildWhichIsA("UIPageLayout") ~= nil)
	end

	local function showStatus()
		if not selected or not selected.Parent then
			status.Text = "Touche un bouton du jeu"
			return
		end
		local state = remember(selected)
		status.Text = selected.Name .. " | Transparence +" .. math.floor(state.fade*100 + 0.5) .. "%"
			.. (managed(selected) and " | Position verrouillee" or "")
	end

	local function applyFade(state)
		for item, props in pairs(state.props) do
			if item.Parent then
				for key, original in pairs(props) do
					item[key] = original + (1 - original) * state.fade
				end
			end
		end
	end

	local function fade(amount)
		if not selected or not selected.Parent then return end
		local state = remember(selected)
		state.fade = math.clamp(state.fade + amount, 0, 0.9)
		applyFade(state)
		record(selected)
		showStatus()
	end

	-- Sauvegarde permanente : chemin du bouton (depuis PlayerGui) -> position, taille, transparence, écrite dans Mulba_hud.json
	-- à chaque clic sur "Terminer", relue et ré-appliquée à chaque démarrage et quand le bouton réapparaît (réapparition du perso...).
	local HUD_FILE = "Mulba_hud.json"
	local function loadLayout()
		if not (readfile and isfile and isfile(HUD_FILE)) then return end
		local ok, data = pcall(function() return game:GetService("HttpService"):JSONDecode(readfile(HUD_FILE)) end)
		if ok and type(data) == "table" then
			layoutSaved = data
			if type(data.__locked) == "table" then
				for path, on in pairs(data.__locked) do lockedPaths[path] = on end
			end
			layoutSaved.__locked = lockedPaths
		end
	end
	local function saveLayout()
		layoutSaved.__locked = lockedPaths
		for obj in pairs(saved) do
			if obj.Parent then record(obj) end
		end
		if not (writefile and typeof(writefile) == "function") then
			print("[HUD] writefile indisponible : la disposition ne sera pas gardée après redémarrage")
			return false
		end
		local ok, err = pcall(function() writefile(HUD_FILE, game:GetService("HttpService"):JSONEncode(layoutSaved)) end)
		print(ok and "[HUD] disposition sauvegardée" or ("[HUD] échec de sauvegarde : " .. tostring(err)))
		return ok
	end
	local function applyLayout(obj)
		local rec = layoutSaved[pathOf(obj)]
		if not rec or not obj.Parent or excluded[obj] or lockedPaths[pathOf(obj)] or autoLocked(obj) then return end
		local state = remember(obj)
		if type(rec.size) == "table" and #rec.size == 4 then
			state.wantSize = UDim2.new(rec.size[1], rec.size[2], rec.size[3], rec.size[4])
			state.scale = tonumber(rec.scale) or 1
			obj.Size = state.wantSize
		end
		if type(rec.pos) == "table" and #rec.pos == 4 and not managed(obj) then
			state.wantPos = UDim2.new(rec.pos[1], rec.pos[2], rec.pos[3], rec.pos[4])
			obj.Position = state.wantPos
		end
		if tonumber(rec.fade) and rec.fade > 0 then
			state.fade = math.clamp(rec.fade, 0, 0.9)
			applyFade(state)
		end
	end

	local function restore(obj)
		local state = saved[obj]
		if not state then return end
		state.wantPos, state.wantSize = nil, nil
		if obj.Parent then
			obj.Position = state.position
			obj.Size = state.size
		end
		for item, props in pairs(state.props) do
			if item.Parent then
				for key, original in pairs(props) do item[key] = original end
			end
		end
		layoutSaved[pathOf(obj)] = nil
		saved[obj] = nil
	end

	local function restoreAll()
		for obj in pairs(saved) do restore(obj) end
	end

	local function closeEditor()
		editing, drag, selected = false, nil, nil
		overlay.Enabled = false
		for obj, h in pairs(handles) do h:Destroy(); handles[obj] = nil end
		if panel.Parent then panel.Visible = true end
	end

	-- Taille : le bouton garde son centre ; la valeur est ré-appliquée à chaque image (voir plus bas), donc le jeu / Roblox
	-- ne peut pas la remettre à sa taille d'origine.
	local function resize(factor)
		if not selected or not selected.Parent then return end
		local state = remember(selected)
		state.scale = math.clamp(state.scale * factor, 0.4, 3)
		local base = state.size
		local before = selected.AbsoluteSize
		local newSize = UDim2.new(base.X.Scale * state.scale, base.X.Offset * state.scale,
			base.Y.Scale * state.scale, base.Y.Offset * state.scale)
		selected.Size = newSize
		state.wantSize = newSize
		if not managed(selected) then
			local after = selected.AbsoluteSize
			local anchor = selected.AnchorPoint
			local pos = selected.Position
			local newPos = UDim2.new(pos.X.Scale, pos.X.Offset - (after.X - before.X) * (0.5 - anchor.X),
				pos.Y.Scale, pos.Y.Offset - (after.Y - before.Y) * (0.5 - anchor.Y))
			selected.Position = newPos
			state.wantPos = newPos
		end
		record(selected)
		status.Text = selected.Name .. " | Taille x" .. string.format("%.2f", state.scale)
	end

	control("Moins transparent", 0, 0, function() fade(-0.1) end)
	control("Plus transparent", 1, 0, function() fade(0.1) end)
	control("Terminer", 2, 0, function()
		saveLayout()
		closeEditor()
	end)
	control("Reset touche", 0, 1, function() if selected then restore(selected); showStatus() end end)
	control("Reset tout", 1, 1, function() restoreAll(); showStatus() end)
	control("Desel.", 2, 1, function() selected = nil; showStatus() end)
	control("Plus petit", 0, 2, function() resize(0.9) end)
	control("Plus grand", 1, 2, function() resize(1.1) end)
	control("Verrouiller", 2, 2, function()
		local obj = selected
		if not obj or not obj.Parent then status.Text = "Choisis d'abord un bouton" return end
		local path = pathOf(obj)
		restore(obj) -- retour à la place / taille / transparence d'origine
		lockedPaths[path] = true
		excluded[obj] = true
		if handles[obj] then handles[obj]:Destroy(); handles[obj] = nil end
		selected = nil
		print("[HUD] verrouillé : " .. path)
		status.Text = "Verrouillé : " .. obj.Name
	end)

	local function createHandle(obj)
		local h = Instance.new("TextButton")
		h.BackgroundColor3 = Color3.fromRGB(75, 170, 255)
		h.BackgroundTransparency = 0.83
		h.BorderSizePixel = 0
		h.Text = ""
		h.AutoButtonColor = false
		h.ZIndex = 3
		h.Parent = layer
		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(75, 170, 255)
		stroke.Thickness = 1
		stroke.Parent = h
		h.InputBegan:Connect(function(input)
			if drag or not editing or not isGameButton(obj) then return end
			if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
			if selected ~= obj then print("[HUD] sélection : " .. pathOf(obj)) end
			selected = obj
			remember(obj)
			showStatus()
			if managed(obj) then return end
			local p = obj.Parent
			local parentSize = p:IsA("GuiBase2d") and p.AbsoluteSize or layer.AbsoluteSize
			if parentSize.X <= 0 or parentSize.Y <= 0 then return end
			drag = { input = input, obj = obj, start = input.Position, pos = obj.Position,
				abs = obj.AbsolutePosition - layer.AbsolutePosition, size = obj.AbsoluteSize, parentSize = parentSize }
		end)
		handles[obj] = h
	end

	local function scan()
		for _, obj in ipairs(playerGui:GetDescendants()) do
			if isGameButton(obj) and not handles[obj] then createHandle(obj) end
		end
		for obj, h in pairs(handles) do
			if not isGameButton(obj) then h:Destroy(); handles[obj] = nil end
		end
	end

	local elapsed = 0
	table.insert(globalConnections, RunService.RenderStepped:Connect(function(dt)
		if not editing then return end
		elapsed += dt
		if elapsed >= 0.25 then elapsed = 0; scan() end
		for obj, h in pairs(handles) do
			if obj.Parent then
				local pos, size = obj.AbsolutePosition - layer.AbsolutePosition, obj.AbsoluteSize
				h.Position = UDim2.fromOffset(pos.X, pos.Y)
				h.Size = UDim2.fromOffset(size.X, size.Y)
				h.BackgroundColor3 = obj == selected and Color3.fromRGB(60, 220, 100) or Color3.fromRGB(75, 170, 255)
				h.ZIndex = obj == selected and 12 or math.clamp(obj.ZIndex, 1, 10)
			end
		end
	end))

	table.insert(globalConnections, UserInputService.InputChanged:Connect(function(input)
		local d = drag
		if not editing or not d or not d.obj.Parent then return end
		if d.input.UserInputType == Enum.UserInputType.Touch then
			if input ~= d.input then return end
		elseif input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
		local delta = input.Position - d.start
		local view = layer.AbsoluteSize
		local x = math.clamp(d.abs.X + delta.X, 0, math.max(0, view.X - d.size.X)) - d.abs.X
		local y = math.clamp(d.abs.Y + delta.Y, 0, math.max(0, view.Y - d.size.Y)) - d.abs.Y
		local newPos = UDim2.new(d.pos.X.Scale + x/d.parentSize.X, d.pos.X.Offset,
			d.pos.Y.Scale + y/d.parentSize.Y, d.pos.Y.Offset)
		d.obj.Position = newPos
		local state = saved[d.obj]
		if state then state.wantPos = newPos end
	end))
	table.insert(globalConnections, UserInputService.InputEnded:Connect(function(input)
		if drag and input == drag.input then
			pcall(record, drag.obj)
			drag = nil
		end
	end))

	-- Ré-applique chaque image la position / taille choisies : le bouton de saut officiel de Roblox est replacé par le
	-- script de contrôles de Roblox (changement d'écran, réapparition...), ce qui annulait le déplacement.
	-- Un élément que le jeu replace lui-même en continu (invite "Fermer la porte", icône d'arme, bouton Vue, flèche verte...) ne
	-- doit pas être combattu : si le jeu défait notre réglage plus de 12 fois en 1 s, l'élément est rendu au jeu
	-- (réglage annulé, oublié, plus de poignée), et il est listé dans la console.
	local function giveBack(obj, state)
		excluded[obj] = true
		layoutSaved[pathOf(obj)] = nil
		state.wantPos, state.wantSize = nil, nil
		pcall(function()
			obj.Position = state.position
			obj.Size = state.size
		end)
		for item, props in pairs(state.props) do
			if item.Parent then
				for key, original in pairs(props) do pcall(function() item[key] = original end) end
			end
		end
		saved[obj] = nil
		if handles[obj] then handles[obj]:Destroy(); handles[obj] = nil end
		if selected == obj then selected = nil end
		print("[HUD] élément géré par le jeu, laissé tranquille : " .. pathOf(obj))
	end

	local function pinStep()
		if drag then return end -- pendant un glissement, seul le doigt décide
		local now = os.clock()
		for obj, state in pairs(saved) do
			if not obj.Parent then
				saved[obj] = nil -- détruit par le jeu : son réglage reste dans layoutSaved et sera ré-appliqué au nouveau bouton
			else
				-- éléments apparus dans le bouton depuis (icône d'arme recréée...) : leur transparence d'origine est retenue aussi
				if state.fade and state.fade > 0 and now - (state.scanAt or 0) > 0.2 then
					state.scanAt = now
					for _, d in ipairs(obj:GetDescendants()) do
						if state.props[d] == nil then captureProps(state, d) end
					end
					for item in pairs(state.props) do
						if not item.Parent and item ~= obj then state.props[item] = nil end
					end
				end
				local fixed = false
				if state.wantPos and obj.Position ~= state.wantPos then obj.Position = state.wantPos fixed = true end
				if state.wantSize and obj.Size ~= state.wantSize then obj.Size = state.wantSize fixed = true end
				-- la transparence choisie est ré-imposée aussi : le jeu la remet à zéro quand on appuie sur le bouton
				if state.fade and state.fade > 0 then
					for item, props in pairs(state.props) do
						if item.Parent then
							for key, original in pairs(props) do
								local wanted = original + (1 - original) * state.fade
								if item[key] ~= wanted then item[key] = wanted end
							end
						end
					end
				end
				if fixed then
					if now - (state.window or 0) > 1 then state.window, state.fixes = now, 0 end
					state.fixes = (state.fixes or 0) + 1
					if state.fixes > 12 then giveBack(obj, state) end
				end
			end
		end
	end
	-- pas de BindToRenderStep (un nom déjà pris ferait planter tout le script) : deux connexions protégées
	table.insert(globalConnections, RunService.RenderStepped:Connect(function() pcall(pinStep) end))
	table.insert(globalConnections, RunService.Heartbeat:Connect(function() pcall(pinStep) end))

	loadLayout()
	local function applyAll()
		for _, d in ipairs(playerGui:GetDescendants()) do
			if d:IsA("GuiObject") and layoutSaved[pathOf(d)] then pcall(applyLayout, d) end
		end
	end
	-- l'interface du jeu se charge peu à peu : on ré-applique au démarrage, puis quand un élément apparaît
	task.spawn(function()
		for _, wait in ipairs({ 0.5, 2, 5, 10 }) do
			task.wait(wait)
			pcall(applyAll)
		end
	end)
	table.insert(globalConnections, playerGui.DescendantAdded:Connect(function(d)
		if d:IsA("GuiObject") then
			task.delay(0.2, function()
				if d.Parent and layoutSaved[pathOf(d)] and not saved[d] then pcall(applyLayout, d) end
			end)
		end
	end))

	addButton(1, "Modifier les touches du jeu", function()
		if not UserInputService.TouchEnabled then return false end
		editing = true
		panel.Visible = false
		overlay.Enabled = true
		showStatus()
		scan()
		return true
	end)
	addButton(2, "Reset des touches du jeu", function()
		restoreAll()
		table.clear(lockedPaths)
		table.clear(excluded)
		saveLayout()
		return true
	end)
	local note = makeText(rowParent, "Mobile : selectionne puis glisse les boutons du jeu.", 11, Theme.Muted)
	note.Size = UDim2.new(1, 0, 0, 28)
	note.TextWrapped = true
	note.LayoutOrder = 3
	table.insert(globalConnections, { Disconnect = function()
		editing, drag = false, nil
		restoreAll()
		overlay:Destroy()
	end })
end)()

addTab("Config")
addButton(0, "Copy shot report", function()
	silentReport()
	return true
end)
addButton(1, "Save config", configSave)
addButton(2, "Load saved config", function()
	local ok = configLoad()
	if ok and refreshToggles then
		refreshToggles()
	end
	return ok
end)
addButton(3, "Defaults (this session)", function()
	configReset()
	if refreshToggles then
		refreshToggles()
	end
	return true
end)

-- The menu opens on Combat.
selectTab(tabs[2] or tabs[1])
rowParent = body

-- Open in the middle of the screen: wait for the layout to give the panel its size, then centre it.
task.spawn(function()
	for _ = 1, 3 do
		RunService.Heartbeat:Wait()
	end
	local view = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	local size = panel.AbsoluteSize
	panel.Position = UDim2.fromOffset(math.floor((view.X - size.X) / 2), math.floor((view.Y - size.Y) / 2))
end)

refreshToggles = function()
	for _, sync in ipairs(switchSyncs) do
		sync(true)
	end
end

local unloadButton = Instance.new("TextButton")
unloadButton.Size = UDim2.new(1, 0, 0, 28)
unloadButton.BackgroundColor3 = Color3.new(1, 1, 1)
unloadButton.BorderSizePixel = 0
unloadButton.AutoButtonColor = true
unloadButton.Text = "Unload"
unloadButton.TextSize = 13
unloadButton.Font = Enum.Font.GothamBold
unloadButton.TextColor3 = Color3.new(0, 0, 0)
unloadButton.LayoutOrder = 14
unloadButton.Parent = body
corner(unloadButton, 7)

local hint = makeText(body, string.format("%s: toggle ESP", Config.ToggleKey.Name), 11, Theme.Muted)
hint.Size = UDim2.new(1, 0, 0, 14)
hint.LayoutOrder = 15

unloadButton.MouseButton1Click:Connect(function()
	unload()
end)

-- Collapse hides the whole panel and leaves a small round button where it was, to bring it back.
local reopen = Instance.new("TextButton")
reopen.Name = "Reopen"
reopen.Size = UDim2.fromOffset(30, 30)
reopen.BackgroundColor3 = Theme.Panel
reopen.BackgroundTransparency = 0.55
reopen.BorderSizePixel = 0
reopen.AutoButtonColor = true
reopen.Text = "M"
reopen.TextColor3 = Color3.new(1, 1, 1)
reopen.TextSize = 16
reopen.Font = Enum.Font.GothamBold
reopen.Visible = false
reopen.Parent = buttonGui
corner(reopen, 15)

collapse.MouseButton1Click:Connect(function()
	reopen.Position = UDim2.new(
		panel.Position.X.Scale, panel.Position.X.Offset + panel.AbsoluteSize.X - 30,
		panel.Position.Y.Scale, panel.Position.Y.Offset
	)
	panel.Visible = false
	reopen.Visible = true
end)

-- The round button can be dragged; a click without movement reopens the panel
-- (the panel comes back with its top-right corner where the button was left).
do
	local pressing, moved = false, false
	local pressStart, startPos

	reopen.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			pressing, moved = true, false
			pressStart = input.Position
			startPos = reopen.Position
		end
	end)

	table.insert(globalConnections, UserInputService.InputChanged:Connect(function(input)
		if not pressing then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch
		then
			local delta = input.Position - pressStart
			if moved or delta.Magnitude > 4 then
				moved = true
				reopen.Position = UDim2.new(
					startPos.X.Scale, startPos.X.Offset + delta.X,
					startPos.Y.Scale, startPos.Y.Offset + delta.Y
				)
			end
		end
	end))

	table.insert(globalConnections, UserInputService.InputEnded:Connect(function(input)
		if not pressing then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			pressing = false
			if not moved then
				local pos = reopen.Position
				panel.Position = UDim2.new(
					pos.X.Scale, pos.X.Offset + 30 - panel.AbsoluteSize.X,
					pos.Y.Scale, pos.Y.Offset
				)
				panel.Visible = true
				reopen.Visible = false
			end
		end
	end))
end

-- Drag by the header (mouse and touch).
do
	local dragging = false
	local dragStart, startPos

	header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			dragging = true
			dragStart = input.Position
			startPos = panel.Position
		end
	end)

	table.insert(globalConnections, UserInputService.InputChanged:Connect(function(input)
		if not dragging then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch
		then
			local delta = input.Position - dragStart
			panel.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end))

	table.insert(globalConnections, UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			dragging = false
		end
	end))
end

------------------------------------------------------------------------------------------------
-- Unload: one cleanup path.
------------------------------------------------------------------------------------------------

unload = function()
	carRestorePaint()
	restoreRapidFire()
	restoreReload()
	unmuteAll()
	restoreRecoil()
	if shared.WrenchEspSilent then
		shared.WrenchEspSilent.Handler = nil
	end
	buttonGui:Destroy()
	circleGui:Destroy()
	cornerGui:Destroy()
	for _, c in ipairs(globalConnections) do
		c:Disconnect()
	end
	table.clear(globalConnections)
	for player in pairs(playerConnections) do
		untrackPlayer(player)
	end
	for player in pairs(entries) do
		clearVisuals(player)
	end
	container:Destroy()
	if shared.WrenchEsp and shared.WrenchEsp.Unload == unload then
		shared.WrenchEsp = nil
	end
end

shared.WrenchEsp = {
	Config = Config,
	Unload = unload,
	-- Run shared.WrenchEsp.Debug() in the executor to print the silent aim counters.
	Report = silentReport,
	Debug = function()
		local state = shared.WrenchEspSilent
		print(("[ESP] hook %s | on %s | SHOOT %d redirected %d | tooWide %d | noTarget %d | last turn %.1f deg | hits by turn: %s"):format(
			tostring(state and state.Installed), tostring(Config.SilentAim),
			silentStats.shoots, silentStats.shootsRedirected, silentStats.tooWide, silentStats.noTarget,
			silentStats.lastAngle, silentBucketText()
		))
		print(("[ESP] cars: %d shots started past a car | last non-car blocker: %s"):format(
			silentStats.carShifts or 0, tostring(silentStats.lastBlocker)
		))
	end,
}
