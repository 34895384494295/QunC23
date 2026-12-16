-- =====================================================================
--  MULBA MENU — Version complète
--  Nouvelles options : Noclip props (menu, conducteur) + Silent Aim Cars
-- =====================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local function quietLog() end

local Config = {
	Enabled = true,
	ToggleKey = Enum.KeyCode.RightShift,
	MaxDistance = 1500,
	HideAllies = true,
	UseTeamColor = true,
	EnemyColor = Color3.fromRGB(255, 60, 60),
	FillTransparency = 0.85,
	OutlineTransparency = 0,
	ShowName = true,
	ShowHealth = false,
	ShowHealthPercent = true,
	ShowCornerBox = true,
	ShowDistance = true,
	TextUpdateInterval = 0.1,
	TagTextSize = 9,
	TagHeight = 0.4,

	ShowPolice = true,
	PoliceKeywords = { "police", "policier", "policeman", "cop", "flic", "gendarme", "sheriff" },
	PoliceColor = Color3.fromRGB(70, 140, 255),
	RoleColors = {
		Police = Color3.fromRGB(60, 130, 255),
		Criminal = Color3.fromRGB(255, 60, 60),
		Civilian = Color3.fromRGB(60, 220, 90),
	},
	ShowWeapon = true,
	ShowInventory = true,
	InventoryMaxItems = 12,
	ShowMoneyBag = true,
	RichThreshold = 50000,
	ItemValues = {},
	RoleNames = { "RRRole", "Role", "Job", "Team", "Class", "Faction", "Rank", "Occupation" },

	-- ===== SILENT AIM =====
	SilentAim = true,
	SilentAimPart = "Head",
	SilentAimRemote = "RobRushWeapons.Combat",
	SilentAimMaxAngle = 180,
	SilentAimAutoAngle = false,
	SilentAimRewriteAim = false,
	SilentAimVisibleOnly = true,
	SilentAimCameraRays = true,
	SilentAimFixedCenter = true,
	SilentAimFov = 500,
	SilentAimShowCircle = true,
	SilentAimMaxDistance = 5000,
	SilentAimThroughCars = true,
	SilentAimShiftMax = 4,
	SilentAimLead = 1.0,
	FreeCam = false,
	FreeCamSpeed = 60,
	SilentAimSkipPolice = true,
	SilentAimSkipKnocked = true,
	KnockedAttributes = { "RRDowned", "RRKnocked", "RRKO", "Downed", "Knocked" },
	Blacklist = "",
	SilentAimFriendAttributes = { "RRParty", "RRClan" },

	-- ===== NOUVELLE OPTION : Silent Aim Cars =====
	SilentAimCars = true,  -- accepte les cibles dans les véhicules

	-- ===== NOUVELLE OPTION : Noclip Décor =====
	ProneCarAnim = "Lie", -- animation couchée jouée en véhicule : "Lie" (112199398182860) ou "LieF" (103611557469479), ids mesurés dans tes logs
	ProneCarFreeze = true, -- fige l'animation sur sa dernière image (couché) au lieu de la laisser reboucler
	ProneCarAnimOn = true, -- interrupteur : joue l'animation / emote couchée en véhicule
	ProneCarEmoteId = 123822744060080,  -- id CATALOGUE d'une emote que tu possèdes (jouée avec PlayEmoteAndGetAnimTrackById) ; 0 = non
	ProneCarAnimId = 0,   -- si > 0 : cet id d'animation est utilisé à la place
	ProneReal = false, -- couche TON VRAI personnage (visible par tous), onglet Combat
	ProneRealSpin = false, -- avec ProneReal : il tourne sur lui-même
	ProneFlat = false, -- pose allongé simple, sans boule ni rotation (onglet Combat)
	ProneSpin = false, -- avec la pose : le mannequin tourne dans tous les sens (visuel local, onglet Combat)
	ProneCurl = false, -- avec la pose : recroquevillé en boule (approximation, onglet Combat)
	Prone = false, -- pose "à plat ventre" visuelle, locale (onglet Combat), marche aussi assis dans un véhicule
	ShootThroughCars = false, -- tirer à travers les véhicules (onglet Combat)
	ThroughCarsShift = 10,     -- avance max (studs) de l'origine du tir pour passer derrière un véhicule
	NoTumble = false, -- annule la chute "Tumble" (voiture qui fonce dessus / saut de voiture) côté client, onglet Fast
	GhostVehicles = false, -- les véhicules des autres te traversent (collision locale seulement, onglet Car)
	NoclipDecor = false,   -- noclip poteaux/arbres/bancs, seulement en conduisant (option du menu, onglet Car)
	-- Mots-clés (séparés par des virgules) cherchés dans le nom de la part et de ses parents.
	-- MESURÉ (2 scans) : arbres = LS_Props > Nature > pr_Editor_TreeAcacia / pr_Editor_TreeYucca / pr_TreeYucca_03 ;
	-- poteaux = LS_Props > Nature > pr_roadpole_01. Aucun banc extérieur trouvé : bench/banc ne matchent que des intérieurs (exclus).
	-- Non inclus volontairement : pr_desert_roadsign (panneaux), pr_Pillar_*, pr_cactus_big, pr_Editor_RoadBlocker.
	NoclipKeywords = "tree,roadpole,bench,banc",
	-- Si un de ces mots est dans le nom d'un parent ou de la part, elle n'est JAMAIS touchée (bâtiments, sol, routes).
	NoclipExclude = "build,batiment,bâtiment,house,maison,wall,mur,roof,toit,floor,ground,sidewalk,trottoir,ls_homes,ls_struct,ls_roads",

	-- ===== No ragdoll (client) =====
	NoRagdoll = false,
	-- Mots (séparés par des virgules) : toute animation dont le nom en contient un est stoppée au lancement.
	-- VIDE par défaut : le nom de l'animation de chute de RobRush n'est pas mesuré. Lis la console ("[NO RAGDOLL] anim vue")
	-- après t'être fait renverser ou avoir sauté d'une voiture en roulant, puis mets ici le nom trouvé.
	NoRagdollAnimWords = "",
	-- Ids d'animation (chiffres seulement, séparés par des virgules) à stopper au lancement. Plus fiable que le nom,
	-- car RobRush nomme ses animations "Animation".
	-- 103611557469479 = CANDIDAT (hypothèse, pas confirmé) : seule animation Action2 lancée à 0.0s après avoir quitté le siège
	-- à vitesse 84. Pas vu : 76235404583539 (Movement, vitesse 84, sans doute la course) ni 71805490829841 (Action2 vue en conduisant).
	NoRagdollAnimIds = "103611557469479",
	-- Débloque le personnage pendant 10 s après être descendu d'un véhicule à plus de 25 studs/s (blocage de ~5 s).
	NoExitStun = false,

	MuteWeaponSounds = true,
	RapidFire = true,
	RapidFireMultiplier = 1.1,
	RapidFireAuto = true,
	RapidFireAutoMax = 1.5,
	InstantReload = false,
	InstantReloadTime = 0.1,
	InstantReloadSafe = true,
	NoRecoil = true,
	Aimbot = false,
	AimbotOnlyWhenAiming = true,
	AimbotSmoothing = 1,

	TracerColor = "Rainbow",
	CustomFov = true,
	GameFov = 120,
	GunSound = "Osu",
	Crosshair = false,
	CrosshairShape = "Cross",
	CrosshairColor = "Green",
	CrosshairSize = 14,
	CarColor = "Off",
	CarSpeedEnabled = false,
	CarSpeed = 30,
	CarJump = false,
	CarJumpPower = 30,
	CarAcceleration = 40,
	SpeedMin = 1,
	SpeedMax = 500,
}

-- Device-specific ESP sizing
do
	local mobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled and not UserInputService.MouseEnabled
	local scale = mobile and 0.9 or 1.5
	Config.EspPixel = function(value)
		return math.floor(value * scale + 0.5)
	end
end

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
local unload

------------------------------------------------------------------------------------------------
-- NOCLIP DÉCOR (NOUVEAU)
------------------------------------------------------------------------------------------------

-- Config.NoclipDecor = interrupteur du menu.
-- NOCLIP_DECOR.active = vrai seulement quand l'interrupteur est ON ET que je conduis.
-- Seules les parts dont le nom (ou celui d'un parent) contient un mot de Config.NoclipKeywords
-- et aucun mot de Config.NoclipExclude sont traversables : poteaux, arbres, bancs, pas les bâtiments.
local NOCLIP_DECOR = {
	active = false,
	parts = {},
}

local noclipWords = { keywordsText = nil, excludeText = nil, keywords = {}, exclude = {} }

local function noclipSplit(text)
	local list = {}
	for word in string.gmatch(text or "", "[^,]+") do
		word = string.lower((string.gsub(word, "^%s*(.-)%s*$", "%1")))
		if word ~= "" then table.insert(list, word) end
	end
	return list
end

local function noclipRefreshWords()
	if noclipWords.keywordsText == Config.NoclipKeywords and noclipWords.excludeText == Config.NoclipExclude then return end
	noclipWords.keywordsText = Config.NoclipKeywords
	noclipWords.excludeText = Config.NoclipExclude
	noclipWords.keywords = noclipSplit(Config.NoclipKeywords)
	noclipWords.exclude = noclipSplit(Config.NoclipExclude)
end

-- Le mot doit commencer un "mot" du nom : début de nom, après un non-lettre (Tree_01, big tree),
-- ou sur une majuscule (PalmTree). Évite que "tree" matche dans "Street".
local function noclipNameHasWord(name, word)
	local lowered = string.lower(name)
	local from = 1
	while true do
		local start = string.find(lowered, word, from, true)
		if not start then return false end
		local previous = start > 1 and string.sub(name, start - 1, start - 1) or ""
		local first = string.sub(name, start, start)
		if previous == "" or not string.match(previous, "%a") or string.match(first, "%u") then
			return true
		end
		from = start + 1
	end
end

local function isVehicleOrDecor(obj)
	if not obj or not obj:IsA("BasePart") or obj:IsA("Terrain") then return false end
	-- Ne pas toucher aux personnages
	local model = obj:FindFirstAncestorOfClass("Model")
	if model and model:FindFirstChildOfClass("Humanoid") then
		return false
	end
	noclipRefreshWords()
	if #noclipWords.keywords == 0 then return false end
	local matched = false
	local current = obj
	while current and current ~= workspace do
		local lowered = string.lower(current.Name)
		for _, word in ipairs(noclipWords.exclude) do
			if string.find(lowered, word, 1, true) then return false end
		end
		if not matched then
			for _, word in ipairs(noclipWords.keywords) do
				if noclipNameHasWord(current.Name, word) then
					matched = true
					break
				end
			end
		end
		current = current.Parent
	end
	return matched
end

local function noclipDecorApply()
	if not NOCLIP_DECOR.active then return end
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("BasePart") and obj.CanCollide and isVehicleOrDecor(obj) then
			NOCLIP_DECOR.parts[obj] = true
			obj.CanCollide = false
		end
	end
end

local function noclipDecorRestore()
	for part, _ in pairs(NOCLIP_DECOR.parts) do
		if part and part.Parent then
			pcall(function() part.CanCollide = true end)
		end
	end
	table.clear(NOCLIP_DECOR.parts)
end

-- Détecte les nouveaux objets (seulement pendant que le noclip est actif)
table.insert(globalConnections, workspace.DescendantAdded:Connect(function(obj)
	if NOCLIP_DECOR.active and obj:IsA("BasePart") and obj.CanCollide and isVehicleOrDecor(obj) then
		NOCLIP_DECOR.parts[obj] = true
		obj.CanCollide = false
	end
end))

-- L'état actif est piloté par la boucle "Noclip décor : conducteur uniquement" plus bas.

------------------------------------------------------------------------------------------------
-- ESP
------------------------------------------------------------------------------------------------

local entries = {}
local playerConnections = {}

local cornerGui = Instance.new("ScreenGui")
cornerGui.Name = "WrenchEspCorners"
cornerGui.ResetOnSpawn = false
cornerGui.IgnoreGuiInset = true
cornerGui.DisplayOrder = 996
cornerGui.Parent = rootParent

local function clearVisuals(player)
	local entry = entries[player]
	if not entry then return end
	entries[player] = nil
	if entry.CornerBox then entry.CornerBox:Destroy() end
	if entry.Highlight then entry.Highlight:Destroy() end
	if entry.Gui then entry.Gui:Destroy() end
	if entry.GuiBottom then entry.GuiBottom:Destroy() end
	if entry.GuiInv then entry.GuiInv:Destroy() end
end

local function buildVisuals(player, character)
	clearVisuals(player)
	local humanoid = character:WaitForChild("Humanoid", 5)
	local head = character:WaitForChild("Head", 5)
	local root = character:WaitForChild("HumanoidRootPart", 5)
	if not (humanoid and head and root) or not character.Parent then return end
	if player.Character ~= character then return end

	local highlight = Instance.new("Highlight")
	highlight.Name = "EspHighlight"
	highlight.Adornee = character
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.FillTransparency = Config.FillTransparency
	highlight.OutlineTransparency = Config.OutlineTransparency
	highlight.Parent = container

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

	local guiBottom = Instance.new("Frame")
	guiBottom.Name = "EspTagBottom"
	guiBottom.BackgroundTransparency = 1
	guiBottom.BorderSizePixel = 0
	guiBottom.AnchorPoint = Vector2.new(0.5, 0)
	guiBottom.Size = UDim2.fromOffset(Config.EspPixel(200), Config.EspPixel(22))
	guiBottom.Visible = false
	guiBottom.Parent = cornerGui

	local guiInv = Instance.new("Frame")
	guiInv.Name = "EspInventory"
	guiInv.BackgroundTransparency = 1
	guiInv.BorderSizePixel = 0
	guiInv.AnchorPoint = Vector2.new(0.5, 0)
	guiInv.Size = UDim2.fromOffset(Config.EspPixel(200), Config.EspPixel(92))
	guiInv.Visible = false
	guiInv.Parent = cornerGui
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
		Highlight = highlight, Gui = gui, GuiBottom = guiBottom, Label = label, Info = info,
		CornerBox = cornerBox, CornerLines = cornerLines,
		MoneyRow = moneyRow, MoneyIcon = moneyIcon, MoneyLabel = moneyLabel,
		BanknoteFallback = note, CashImage = cashImage, Icons = icons,
		GuiInv = guiInv, InvPanel = invPanel,
		Character = character, Humanoid = humanoid, Root = root,
	}
end

local function trackPlayer(player)
	if player == localPlayer or playerConnections[player] then return end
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
		for _, c in ipairs(conns) do c:Disconnect() end
		playerConnections[player] = nil
	end
end

local function colorFor(player)
	if Config.UseTeamColor and player.Team then return player.TeamColor.Color end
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

local function updateCornerBox(entry, camera, color)
	local box = entry.CornerBox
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

-- Role detection
local function matchesPolice(value)
	if type(value) ~= "string" then return false end
	local lowered = string.lower(value)
	for _, keyword in ipairs(Config.PoliceKeywords) do
		if string.find(lowered, keyword, 1, true) then return true end
	end
	return false
end

local function isPolice(player)
	if player.Team and matchesPolice(player.Team.Name) then return true end
	local character = player.Character
	local leaderstats = player:FindFirstChild("leaderstats")
	for _, name in ipairs(Config.RoleNames) do
		if matchesPolice(player:GetAttribute(name)) then return true end
		if character and matchesPolice(character:GetAttribute(name)) then return true end
		local stat = leaderstats and leaderstats:FindFirstChild(name)
		if stat and stat:IsA("ValueBase") and matchesPolice(stat.Value) then return true end
	end
	return false
end

local function roleOf(player)
	local character = player.Character
	for _, name in ipairs(Config.RoleNames) do
		for _, value in ipairs({ player:GetAttribute(name), character and character:GetAttribute(name) }) do
			if type(value) == "string" then
				local lowered = string.lower(value)
				if string.find(lowered, "crimin", 1, true) then return "Criminal"
				elseif string.find(lowered, "civil", 1, true) or string.find(lowered, "citoyen", 1, true) then return "Civilian"
				elseif matchesPolice(value) then return "Police" end
			end
		end
	end
	if isPolice(player) then return "Police" end
	return nil
end

local lootItems = nil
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

local function bagValue(player, cash)
	local text = player:GetAttribute("RRInv")
	if type(text) ~= "string" then return cash or 0, false end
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

local function formatMoney(value)
	if value >= 1000000 then return string.format("%.1fM", value / 1000000)
	elseif value >= 1000 then return string.format("%.1fk", value / 1000) end
	return tostring(math.floor(value))
end

local function reportedCash(player)
	local amount = tonumber(player:GetAttribute("RRDirtyCash"))
	if amount == nil or amount ~= amount or amount < 0 or amount == math.huge then return nil end
	return amount
end

local function formatExactMoney(value)
	local raw = tostring(value)
	local whole, rest = string.match(raw, "^(%d+)(.*)$")
	if not whole then return raw end
	local grouped = string.reverse(whole):gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")
	return grouped .. rest
end

local refreshToggles
local elapsed = 0
local ROLE_LABEL = { Police = "POLICIER", Criminal = "CRIMINEL", Civilian = "CITOYEN" }

table.insert(globalConnections, RunService.RenderStepped:Connect(function(dt)
	elapsed += dt
	local refreshText = elapsed >= Config.TextUpdateInterval
	if refreshText then elapsed = 0 end
	local camera = workspace.CurrentCamera
	if not camera then return end
	local camPos = camera.CFrame.Position
	local now = os.clock()

	for player, entry in pairs(entries) do
		local humanoid, root = entry.Humanoid, entry.Root
		if not Config.Enabled or not entry.Character.Parent or not root.Parent
			or humanoid.Health <= 0 or (Config.HideAllies and isAlly(player)) then
			setVisible(entry, false)
			continue
		end
		local distance = (root.Position - camPos).Magnitude
		if distance ~= distance or distance > Config.MaxDistance then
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
			local nameText = Config.ShowName and player.DisplayName or ""
			if Config.ShowHealthPercent then
				local percent = math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1) * 100
				nameText = nameText .. string.format(" %d%%", math.floor(percent + 0.5))
			end
			entry.Label.Text = nameText
			entry.Label.Visible = Config.ShowName or Config.ShowHealthPercent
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
			local parts = {}
			if Config.ShowDistance then
				table.insert(parts, string.format("%dm", math.floor(distance)))
			end
			entry.Info.Text = table.concat(parts, " | ")
			entry.Info.TextColor3 = color
			local invText = Config.ShowInventory and player:GetAttribute("RRInv") or nil
			if invText ~= entry.InvText then
				entry.InvText = invText
				for _, child in ipairs(entry.InvPanel:GetChildren()) do
					if child:IsA("GuiObject") then child:Destroy() end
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
						if index > Config.InventoryMaxItems then break end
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
	if processed then return end
	if input.KeyCode == Config.ToggleKey then
		Config.Enabled = not Config.Enabled
		if refreshToggles then refreshToggles() end
	end
end))

table.insert(globalConnections, Players.PlayerAdded:Connect(trackPlayer))
table.insert(globalConnections, Players.PlayerRemoving:Connect(untrackPlayer))
for _, p in ipairs(Players:GetPlayers()) do trackPlayer(p) end

------------------------------------------------------------------------------------------------
-- Car speed
------------------------------------------------------------------------------------------------

local carSign = 0
local carSpeedNow = 0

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
		carSign = 0
		return
	end
	local sign = throttle > 0 and 1 or -1
	facing = facing.Unit * sign
	local velocity = vehicleRoot.AssemblyLinearVelocity
	local flat = Vector3.new(velocity.X, 0, velocity.Z)
	local along = math.max(0, flat:Dot(facing))
	if sign ~= carSign then
		carSign = sign
		carSpeedNow = along
	end
	local target = Config.CarSpeed * math.min(math.abs(throttle), 1)
	carSpeedNow = math.min(target, math.max(carSpeedNow, along) + Config.CarAcceleration * math.min(dt, 0.1))
	if flat.Magnitude < carSpeedNow then
		local heading = facing
		if flat.Magnitude > 3 and flat:Dot(facing) > 0 then heading = flat.Unit end
		local boosted = heading * carSpeedNow
		vehicleRoot.AssemblyLinearVelocity = Vector3.new(boosted.X, velocity.Y, boosted.Z)
	end
end))

------------------------------------------------------------------------------------------------
-- Silent aim + Silent Aim Cars
------------------------------------------------------------------------------------------------

local silentReleasedAt = -math.huge
local gunSoundObjects = {}

local silentStats = { seen = 0, notShot = 0, noTarget = 0, redirected = 0, cameraRays = 0, shoots = 0, shootsRedirected = 0, tooWide = 0, lastAngle = 0 }
local silentLastHead = nil
local silentLastAt = -math.huge
local silentPending = {}
local reloadTimes = {}
local silentShots = {}
local silentPingSeconds = 0.1
local silentBuckets = {}
local silentAutoCap = nil
local debugLines = {}
local function silentPrint(text)
	quietLog(text)
	table.insert(debugLines, (string.gsub(text, "^%[ESP%] ", "")))
	while #debugLines > 7 do table.remove(debugLines, 1) end
end
local silentLastPrint = 0
local silentSeen = {}

local silentPadHeld = false
local padAiming = false

local function padKey(input)
	return input.KeyCode == Enum.KeyCode.ButtonR2 or input.KeyCode == Enum.KeyCode.ButtonR1
end

table.insert(globalConnections, UserInputService.InputBegan:Connect(function(input)
	if padKey(input) then silentPadHeld = true
	elseif input.KeyCode == Enum.KeyCode.ButtonL2 then padAiming = true end
end))

table.insert(globalConnections, UserInputService.InputChanged:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.ButtonR2 then
		local held = input.Position.Z > 0.5
		if silentPadHeld and not held then silentReleasedAt = os.clock() end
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

local function silentFiring()
	return UserInputService.IsMouseButtonPressed(UserInputService, Enum.UserInputType.MouseButton1)
		or silentPadHeld
		or os.clock() - silentReleasedAt < 0.3
end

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

local function silentIsKnocked(player, character, humanoid)
	for _, name in ipairs(Config.KnockedAttributes) do
		for _, value in ipairs({ player.GetAttribute(player, name), character and character.GetAttribute(character, name) }) do
			if value == true then return true end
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

local blacklist = { text = nil, set = {} }
function blacklist.refresh()
	if blacklist.text == Config.Blacklist then return end
	blacklist.text = Config.Blacklist
	local set = {}
	for name in string.gmatch(Config.Blacklist or "", "[^,]+") do
		name = string.lower((string.gsub(name, "^%s*(.-)%s*$", "%1")))
		if name ~= "" then set[name] = true end
	end
	blacklist.set = set
end
function blacklist.has(player)
	local set = blacklist.set
	return set[string.lower(player.Name)] == true or set[string.lower(player.DisplayName)] == true
end

local function silentFriendly(player)
	if blacklist.has(player) then return true end
	for _, name in ipairs(Config.SilentAimFriendAttributes) do
		local mine = localPlayer.GetAttribute(localPlayer, name)
		if mine ~= nil and mine ~= "" and mine ~= 0 and mine == player.GetAttribute(player, name) then
			return true
		end
	end
	if Config.SilentAimSkipPolice and localPlayer.GetAttribute(localPlayer, "RRRole") == "Police" then
		return player.GetAttribute(player, "RRRole") ~= "Criminal"
	end
	return false
end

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
						or current.FindFirstChildWhichIsA(current, "Seat", true) ~= nil) then
					local okSize, size = pcall(current.GetExtentsSize, current)
					cached = okSize and size.Magnitude < 80
				end
				silentVehicleCache[current] = cached
			end
			if cached then return current end
		end
		current = current.Parent
	end
	return nil
end

local function silentLineClear(origin, targetPos, ignore)
	local list = {}
	for _, instance in ipairs(ignore) do table.insert(list, instance) end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	for _ = 1, 6 do
		params.FilterDescendantsInstances = list
		local result = workspace.Raycast(workspace, origin, targetPos - origin, params)
		if not result then return true end
		local vehicle = silentVehicleOf(result.Instance)
		if not vehicle then return false end
		table.insert(list, vehicle)
	end
	return false
end

local function silentPastVehicles(origin, targetPos, ignore)
	local list = {}
	for _, instance in ipairs(ignore) do table.insert(list, instance) end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local direction = (targetPos - origin).Unit
	local pastPoint = nil
	for _ = 1, 4 do
		params.FilterDescendantsInstances = list
		local result = workspace.Raycast(workspace, origin, targetPos - origin, params)
		if not result then break end
		local vehicle = silentVehicleOf(result.Instance)
		if not vehicle then
			silentStats.lastBlocker = result.Instance.GetFullName(result.Instance)
			break
		end
		local back = RaycastParams.new()
		back.FilterType = Enum.RaycastFilterType.Include
		back.FilterDescendantsInstances = { vehicle }
		local exit = workspace.Raycast(workspace, targetPos, origin - targetPos, back)
		pastPoint = (exit and exit.Position or result.Position) + direction * 0.6
		table.insert(list, vehicle)
	end
	return pastPoint
end

local function silentTrace(origin, targetPos, ignore)
	local list = {}
	for _, instance in ipairs(ignore) do table.insert(list, instance) end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local names = {}
	for _ = 1, 5 do
		params.FilterDescendantsInstances = list
		local result = workspace.Raycast(workspace, origin, targetPos - origin, params)
		if not result then break end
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

-- ===== SILENT TARGET (avec Silent Aim Cars) =====
local function silentTarget(camera, origin, forcePart)
	local cursor = Config.SilentAimFixedCenter and camera.ViewportSize / 2 or UserInputService.GetMouseLocation(UserInputService)
	local best, bestPixels = nil, Config.SilentAimFov
	for _, player in ipairs(Players.GetPlayers(Players)) do
		if player == localPlayer or silentFriendly(player) then continue end
		local character = player.Character
		local humanoid = character and character.FindFirstChildOfClass(character, "Humanoid")
		local head = nil
		if character then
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
		if not (humanoid and head) or humanoid.Health <= 0 then continue end
		if Config.SilentAimSkipKnocked and silentIsKnocked(player, character, humanoid) then continue end
		if (head.Position - origin).Magnitude > Config.SilentAimMaxDistance then continue end
		local screen, onScreen = camera.WorldToViewportPoint(camera, head.Position)
		if not onScreen or screen.Z <= 0 then continue end
		local pixels = (Vector2.new(screen.X, screen.Y) - cursor).Magnitude
		if pixels < bestPixels then
			local visible = true
			if Config.SilentAimVisibleOnly then
				if not (Config.SilentAimCars and humanoid.SeatPart) then
					local ignore = { character }
					if localPlayer.Character then table.insert(ignore, localPlayer.Character) end
					visible = silentLineClear(origin, head.Position, ignore)
				end
			end
			if visible then
				best, bestPixels = head, pixels
			end
		end
	end
	return best
end

-- ===== SILENT TARGET CARS ONLY (fallback) =====
local function silentTargetCarsOnly(camera, origin)
	if not Config.SilentAimCars then return nil end
	local cursor = Config.SilentAimFixedCenter and camera.ViewportSize / 2 or UserInputService.GetMouseLocation(UserInputService)
	local best, bestPixels = nil, Config.SilentAimFov
	for _, player in ipairs(Players.GetPlayers(Players)) do
		if player == localPlayer or silentFriendly(player) then continue end
		local character = player.Character
		local humanoid = character and character.FindFirstChildOfClass(character, "Humanoid")
		if not (humanoid and humanoid.Health > 0) then continue end
		if not humanoid.SeatPart then continue end
		local head = character.FindFirstChild(character, "RRHitHead") or character.FindFirstChild(character, "Head")
		if not head then continue end
		if (head.Position - origin).Magnitude > Config.SilentAimMaxDistance then continue end
		local screen, onScreen = camera.WorldToViewportPoint(camera, head.Position)
		if not onScreen or screen.Z <= 0 then continue end
		local pixels = (Vector2.new(screen.X, screen.Y) - cursor).Magnitude
		if pixels < bestPixels then
			best, bestPixels = head, pixels
		end
	end
	return best
end

local function silentDescribe(value, depth)
	local kind = typeof(value)
	if kind == "Vector3" then return ("V3(%.1f,%.1f,%.1f)"):format(value.X, value.Y, value.Z)
	elseif kind == "CFrame" then
		local position = value.Position
		return ("CF(%.1f,%.1f,%.1f)"):format(position.X, position.Y, position.Z)
	elseif kind == "Instance" then return "Inst:" .. value.Name
	elseif kind == "number" then return ("%.2f"):format(value)
	elseif kind == "string" then return '"' .. string.sub(value, 1, 16) .. '"'
	elseif kind == "boolean" then return tostring(value)
	elseif kind == "table" then
		if depth >= 1 then return "table" end
		local parts, count = {}, 0
		for k, v in pairs(value) do
			count += 1
			if count <= 4 then table.insert(parts, tostring(k) .. "=" .. silentDescribe(v, depth + 1)) end
		end
		return "{" .. table.concat(parts, ",") .. (count > 4 and ",..." or "") .. "}"
	end
	return kind
end

local function silentPickSticky(camera, origin)
	local head = silentTarget(camera, origin)
	if head then
		silentLastHead, silentLastAt = head, os.clock()
		return head
	end
	if Config.SilentAimCars then
		local carHead = silentTargetCarsOnly(camera, origin)
		if carHead then
			silentLastHead, silentLastAt = carHead, os.clock()
			return carHead
		end
	end
	local last = silentLastHead
	if last and last.Parent and os.clock() - silentLastAt < 0.6 then
		local humanoid = last.Parent.FindFirstChildOfClass(last.Parent, "Humanoid")
		if humanoid and humanoid.Health > 0 then return last end
	end
	return nil
end

local function silentAimPoint(head)
	local aimPos = head.Position
	local speed, leadDistance = 0, 0
	if Config.SilentAimLead > 0 then
		local root = head.Parent and head.Parent.FindFirstChild(head.Parent, "HumanoidRootPart")
		local velocity = root and root.AssemblyLinearVelocity
		if velocity and velocity.Magnitude == velocity.Magnitude then
			speed = velocity.Magnitude
			local shift = velocity * (silentPingSeconds * Config.SilentAimLead)
			if shift.Magnitude > 10 then shift = shift.Unit * 10 end
			leadDistance = shift.Magnitude
			aimPos = aimPos + shift
		end
	end
	return aimPos, speed, leadDistance
end

local function silentRewriteShoot(args)
	local origin, info = args[2], args[6]
	if args[1] ~= "shoot" or typeof(origin) ~= "Vector3" or type(info) ~= "table" or typeof(info.direction) ~= "Vector3" then
		return nil
	end
	silentStats.shoots += 1
	local camera = workspace.CurrentCamera
	if not camera then return nil end
	local head = silentPickSticky(camera, origin)
	if not head then
		silentStats.noTarget += 1
		return nil
	end
	local newInfo = {}
	for key, value in pairs(info) do newInfo[key] = value end
	local aimPos, speed, leadDistance = silentAimPoint(head)
	local wanted = (aimPos - origin).Unit
	local angle = math.deg(math.acos(math.clamp(info.direction.Unit:Dot(wanted), -1, 1)))
	silentStats.lastAngle = angle
	local limit = Config.SilentAimMaxAngle
	if Config.SilentAimAutoAngle and silentAutoCap then limit = math.min(limit, silentAutoCap) end
	if angle > limit then
		silentStats.tooWide += 1
		return nil
	end
	local targetHumanoid = head.Parent and head.Parent.FindFirstChildOfClass(head.Parent, "Humanoid")
	local ignoreList = { head.Parent }
	if localPlayer.Character then table.insert(ignoreList, localPlayer.Character) end
	local record = {
		at = os.clock(), target = head.Parent and head.Parent.Name or "?", dist = (head.Position - origin).Magnitude,
		angle = angle, line = silentTrace(origin, head.Position, ignoreList), shifted = 0,
		sit = targetHumanoid ~= nil and targetHumanoid.SeatPart ~= nil, rapid = Config.RapidFire,
		speed = speed, lead = leadDistance,
	}
	table.insert(silentShots, record)
	if #silentShots > 40 then table.remove(silentShots, 1) end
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
		if localPlayer.Character then table.insert(ignore, localPlayer.Character) end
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

local function silentRewriteAim(args)
	local direction, position = args[3], args[4]
	if args[1] ~= "aim" or typeof(direction) ~= "Vector3" or typeof(position) ~= "Vector3" then return nil end
	local camera = workspace.CurrentCamera
	local head = camera and silentPickSticky(camera, position)
	if not head then return nil end
	local newArgs = table.pack(table.unpack(args, 1, args.n))
	newArgs[3] = (silentAimPoint(head) - position).Unit * direction.Magnitude
	return newArgs
end

local function silentHandler(method, self, args)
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
			if #reloadTimes > 5 then table.remove(reloadTimes, 1) end
		elseif args[1] == "shoot" then
			local last = reloadTimes[#reloadTimes]
			if last and not last.shot then last.shot = os.clock() - last.sent end
		end
	end
	if not Config.SilentAim then return nil end
	local firing = silentFiring()
	if not firing then return nil end

	local callerName = "?"
	if getcallingscript then
		local ok, caller = pcall(getcallingscript)
		if ok and typeof(caller) == "Instance" then
			callerName = caller.GetFullName(caller)
			if (silentCoreGui and caller.IsDescendantOf(caller, silentCoreGui))
				or (silentCorePackages and caller.IsDescendantOf(caller, silentCorePackages))
				or string.find(callerName, "PlayerModule", 1, true) then
				return nil
			end
		end
	end

	local targetName = typeof(self) == "Instance" and self.GetFullName(self) or "?"
	if method == "FireServer" or method == "InvokeServer" then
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
			if args[1] == "shoot" then return silentRewriteShoot(args)
			elseif args[1] == "aim" and Config.SilentAimRewriteAim then return silentRewriteAim(args) end
		end
	else
		local key = method .. "|" .. targetName .. "|" .. callerName
		if not silentSeen[key] then
			silentSeen[key] = true
			silentPrint(("[ESP] shot log: %s on %s from %s"):format(method, targetName, callerName))
		end
	end

	if not SILENT_QUERY[method] or self ~= workspace then return nil end
	silentStats.seen += 1
	local origin, direction
	if method == "Raycast" then
		origin, direction = args[1], args[2]
	elseif typeof(args[1]) == "Ray" then
		origin, direction = args[1].Origin, args[1].Direction
	end
	if typeof(origin) ~= "Vector3" or typeof(direction) ~= "Vector3" then return nil end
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
	if method == "Raycast" then newArgs[2] = newDirection
	else newArgs[1] = Ray.new(origin, newDirection) end
	silentLog(method .. " redirected to " .. (head.Parent and head.Parent.Name or "?") .. ", caller " .. callerName)
	return newArgs
end

local function silentRayHandler(self, ray)
	if not (Config.SilentAim and Config.SilentAimCameraRays) or typeof(ray) ~= "Ray" then return nil end
	local camera = workspace.CurrentCamera
	if self ~= camera then return nil end
	local firing = silentFiring()
	if not firing then return nil end
	local callerName = "?"
	if getcallingscript then
		local ok, caller = pcall(getcallingscript)
		if ok and typeof(caller) == "Instance" then
			callerName = caller.GetFullName(caller)
			if (silentCoreGui and caller.IsDescendantOf(caller, silentCoreGui))
				or (silentCorePackages and caller.IsDescendantOf(caller, silentCorePackages))
				or string.find(callerName, "PlayerModule", 1, true) then
				return nil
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

local function silentBucketText()
	local keys = {}
	for bucket in pairs(silentBuckets) do table.insert(keys, bucket) end
	table.sort(keys)
	local parts = {}
	for _, bucket in ipairs(keys) do
		local entry = silentBuckets[bucket]
		table.insert(parts, ("%d-%d:%d/%d"):format(bucket * 5, bucket * 5 + 5, entry.hits, entry.n))
	end
	local text = #parts > 0 and table.concat(parts, " ") or "no data yet"
	return text .. (silentAutoCap and (" | cap " .. silentAutoCap .. " deg") or "")
end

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
	table.insert(out, ("settings: part=%s fov=%s maxDist=%s maxAngle=%s visibleOnly=%s throughCars=%s cars=%s rapid=%s x%s"):format(
		tostring(Config.SilentAimPart), tostring(Config.SilentAimFov), tostring(Config.SilentAimMaxDistance),
		tostring(Config.SilentAimMaxAngle), tostring(Config.SilentAimVisibleOnly), tostring(Config.SilentAimThroughCars),
		tostring(Config.SilentAimCars),
		tostring(Config.RapidFire), tostring(Config.RapidFireMultiplier)
	))
	table.insert(out, ("counters: SHOOT %d redirected %d tooWide %d noTarget %d carShifts %d | hits by turn: %s | last non-car blocker: %s"):format(
		silentStats.shoots, silentStats.shootsRedirected, silentStats.tooWide, silentStats.noTarget,
		silentStats.carShifts or 0, silentBucketText(), tostring(silentStats.lastBlocker)
	))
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
	local now = os.clock()
	for index, shot in ipairs(silentShots) do
		table.insert(out, ("#%d -%.0fs %s dist=%.0f turn=%.1f seated=%s rapid=%s shifted=%.1f speed=%.0f lead=%.1f | line: %s | hit=%s dmg=%s"):format(
			index, now - shot.at, shot.target, shot.dist, shot.angle, tostring(shot.sit), tostring(shot.rapid), shot.shifted,
			shot.speed or 0, shot.lead or 0, shot.line, shot.hit == nil and "?" or tostring(shot.hit),
			shot.dmg and ("%.0f"):format(shot.dmg) or "?"
		))
	end
	local text = table.concat(out, "\n")
	print(text)
	if setclipboard then pcall(setclipboard, text) end
	if writefile then pcall(writefile, "Mulba_report.txt", text) end
	return text
end

do
	local lastSample = 0
	table.insert(globalConnections, RunService.Heartbeat:Connect(function()
		local now = os.clock()
		if now - lastSample < 0.5 then return end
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
	blacklist.refresh()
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
			if hit then entry.hits += 1 end
			if pending.record then
				pending.record.hit = hit
				pending.record.dmg = pending.health - humanoid.Health
			end
			changed = true
		end
	end
	if changed then
		local widestWorking = -1
		for bucket, entry in pairs(silentBuckets) do
			if entry.n >= 3 and entry.hits / entry.n >= 0.5 and bucket > widestWorking then
				widestWorking = bucket
			end
		end
		local anyHit = false
		for _, entry in pairs(silentBuckets) do
			if entry.hits > 0 then anyHit = true end
		end
		local cap = nil
		for bucket, entry in pairs(anyHit and silentBuckets or {}) do
			if bucket > widestWorking and entry.n >= 4 and entry.hits / entry.n < 0.34 then
				if not cap or bucket * 5 < cap then cap = bucket * 5 end
			end
		end
		if cap then silentAutoCap = math.max(cap, 5) end
	end
end))

if shared.WrenchEspBullet2 then
	shared.WrenchEspBullet2.Handler = nil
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
				local ray = oldNamecall(self, ...)
				local rayHandler = silentState.RayHandler
				if rayHandler then
					local ok, newRay = pcall(rayHandler, self, ray)
					if ok and newRay then return newRay end
				end
				return ray
			end
			if handler and (SILENT_QUERY[method] or SILENT_LOGGED[method]) and not checkcaller() then
				local args = table.pack(...)
				local ok, newArgs = pcall(handler, method, self, args)
				if setnamecallmethod then setnamecallmethod(method) end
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
-- Tir à travers les véhicules. Deux parties :
-- 1) côté client : le Raycast du tir ignore les véhicules (le jeu calcule sa touche avec un filtre sans eux) ;
-- 2) le message "shoot" envoyé au serveur : si un véhicule est sur la ligne de tir, l'origine est avancée juste derrière lui
--    (au plus Config.ThroughCarsShift studs, le long de la ligne de tir).
-- Limite : le serveur reste juge. S'il refait son propre tir ou refuse une origine trop éloignée, ça ne passera pas. Non vérifié.
do -- (bloc isolé : limite de 200 variables locales du script)
local function throughCarsRaycast(args)
	local origin, direction = args[1], args[2]
	if typeof(origin) ~= "Vector3" or typeof(direction) ~= "Vector3" or direction.Magnitude < 30 then return nil end
	local camera = workspace.CurrentCamera
	local character = localPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not (camera and root) then return nil end
	if (origin - camera.CFrame.Position).Magnitude > 15 and (origin - root.Position).Magnitude > 15 then return nil end
	if direction.Unit:Dot(camera.CFrame.LookVector) < 0.9 then return nil end
	local list = { character }
	local probe = RaycastParams.new()
	probe.FilterType = Enum.RaycastFilterType.Exclude
	local vehicles = {}
	for _ = 1, 6 do
		probe.FilterDescendantsInstances = list
		local result = workspace.Raycast(workspace, origin, direction, probe)
		if not result then break end
		local vehicle = silentVehicleOf(result.Instance)
		if not vehicle then break end
		table.insert(vehicles, vehicle)
		table.insert(list, vehicle)
	end
	if #vehicles == 0 then return nil end
	local original = args[3]
	local params = RaycastParams.new()
	local filterType, filterList = Enum.RaycastFilterType.Exclude, {}
	if typeof(original) == "RaycastParams" then
		filterType = original.FilterType
		filterList = original.FilterDescendantsInstances
		params.IgnoreWater = original.IgnoreWater
		params.RespectCanCollide = original.RespectCanCollide
		pcall(function() params.CollisionGroup = original.CollisionGroup end)
	end
	params.FilterType = filterType
	local merged = {}
	if filterType == Enum.RaycastFilterType.Exclude then
		for _, item in ipairs(filterList) do table.insert(merged, item) end
		for _, vehicle in ipairs(vehicles) do table.insert(merged, vehicle) end
	else
		for _, item in ipairs(filterList) do
			local drop = false
			for _, vehicle in ipairs(vehicles) do
				if item == vehicle or item:IsDescendantOf(vehicle) then drop = true end
			end
			if not drop then table.insert(merged, item) end
		end
	end
	params.FilterDescendantsInstances = merged
	local newArgs = table.pack(table.unpack(args, 1, args.n))
	newArgs[3] = params
	newArgs.n = math.max(args.n, 3)
	return newArgs
end

local function throughCarsShoot(self, args)
	if args[1] ~= "shoot" or typeof(self) ~= "Instance" or not string.find(self.GetFullName(self), Config.SilentAimRemote, 1, true) then return nil end
	local origin, info = args[2], args[6]
	if typeof(origin) ~= "Vector3" or type(info) ~= "table" or typeof(info.direction) ~= "Vector3" then return nil end
	local character = localPlayer.Character
	if not character then return nil end
	local target = origin + info.direction.Unit * 300
	local past = silentPastVehicles(origin, target, { character })
	if not past then return nil end
	local shift = (past - origin).Magnitude
	if shift > Config.ThroughCarsShift then return nil end
	local newArgs = table.pack(table.unpack(args, 1, args.n))
	newArgs[2] = past
	silentStats.carShifts = (silentStats.carShifts or 0) + 1
	silentLog(("shoot : origine avancée de %.1f studs derrière un véhicule"):format(shift))
	return newArgs
end

local function silentHandlerWithCars(method, self, args)
	local work = args
	local changed = false
	if Config.ShootThroughCars then
		if method == "Raycast" and self == workspace and silentFiring() then
			local ok, modified = pcall(throughCarsRaycast, args)
			if ok and modified then work, changed = modified, true end
		end
	end
	local result = silentHandler(method, self, work)
	if result then return result end
	if Config.ShootThroughCars and method == "FireServer" then
		local ok, shifted = pcall(throughCarsShoot, self, work)
		if ok and shifted then return shifted end
	end
	if changed then return work end
	return nil
end

silentState.Handler = silentHandlerWithCars
end
silentState.RayHandler = silentRayHandler
silentPrint(("[ESP] silent aim hook installed: %s"):format(tostring(silentState.Installed)))
if not silentState.Installed then
	quietLog("[ESP] silent aim: hookmetamethod unavailable in this executor, option does nothing")
end

------------------------------------------------------------------------------------------------
-- Aimbot
------------------------------------------------------------------------------------------------

local aimbotLocked = nil

local function aimbotStillValid(camera, head)
	if not (head and head.Parent) then return false end
	local humanoid = head.Parent:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then return false end
	local owner = Players:GetPlayerFromCharacter(head.Parent)
	if Config.SilentAimSkipKnocked and owner and silentIsKnocked(owner, head.Parent, humanoid) then
		return false
	end
	local origin = camera.CFrame.Position
	local offset = head.Position - origin
	if offset.Magnitude > Config.SilentAimMaxDistance then return false end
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
	if not camera then return end
	if not aimbotStillValid(camera, aimbotLocked) then
		aimbotLocked = silentTarget(camera, camera.CFrame.Position, "Body")
	end
	if not aimbotLocked then return end
	local current = camera.CFrame
	local wanted = CFrame.lookAt(current.Position, aimbotLocked.Position)
	local smoothing = math.clamp(Config.AimbotSmoothing, 0.02, 1)
	camera.CFrame = smoothing >= 1 and wanted or current:Lerp(wanted, smoothing)
end)
table.insert(globalConnections, {
	Disconnect = function()
		pcall(function() RunService:UnbindFromRenderStep("WrenchEspAimbot") end)
	end,
})

------------------------------------------------------------------------------------------------
-- No recoil
------------------------------------------------------------------------------------------------

local recoilSaved = {}
local recoilApplied = false
local recoilWarned = false

local function applyNoRecoil()
	local root = game:GetService("ReplicatedStorage"):FindFirstChild("RobRushWeapons")
	if not root then return false end
	local changed, failed = 0, 0
	local function zero(t, k)
		local old = rawget(t, k)
		if type(old) ~= "number" or old == 0 then return end
		if pcall(function() t[k] = 0 end) then
			table.insert(recoilSaved, { t = t, k = k, v = old })
			changed += 1
		else
			failed += 1
		end
	end
	local seen = {}
	for _, name in ipairs({ "Config", "RRData", "GunFeel" }) do
		local module = root:FindFirstChild(name, true)
		if module and module:IsA("ModuleScript") then
			local ok, data = pcall(require, module)
			if ok and type(data) == "table" then
				local function walk(t, depth)
					if seen[t] or depth > 6 then return end
					seen[t] = true
					for k, v in pairs(t) do
						if k == "recoil" then
							if type(v) == "number" then zero(t, k)
							elseif type(v) == "table" then
								for kk, vv in pairs(v) do
									if kk == "off" and type(vv) == "table" then
										for i in pairs(vv) do zero(vv, i) end
									elseif kk == "bullet" then zero(v, kk) end
								end
							end
						elseif k == "spread" and type(v) == "table" then
							local function zeroAll(tbl, level)
								if level > 4 then return end
								for kk, vv in pairs(tbl) do
									if type(vv) == "number" then zero(tbl, kk)
									elseif type(vv) == "table" then zeroAll(vv, level + 1) end
								end
							end
							zeroAll(v, 0)
						elseif (k == "spreadAim" or k == "spreadHip") and type(v) == "number" then
							zero(t, k)
						elseif type(v) == "table" then walk(v, depth + 1) end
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
	for i = #recoilSaved, 1, -1 do
		local entry = recoilSaved[i]
		pcall(function() entry.t[entry.k] = entry.v end)
	end
	table.clear(recoilSaved)
	recoilApplied = false
end

local recoilTimer = 0
table.insert(globalConnections, RunService.Heartbeat:Connect(function(dt)
	recoilTimer += dt
	if recoilTimer < 0.5 then return end
	recoilTimer = 0
	if Config.NoRecoil and not recoilApplied then
		recoilApplied = true
		applyNoRecoil()
	elseif not Config.NoRecoil and recoilApplied then
		restoreRecoil()
	end
end))

------------------------------------------------------------------------------------------------
-- Mute weapon sounds
------------------------------------------------------------------------------------------------

local MUTE_WORDS = {
	"shot", "shoot", "gunshot", "gunfire", "dryfire", "firing", "gun", "reload", "rifle", "pistol",
	"shotgun", "smg", "muzzle", "bullet", "silenc", "weapon", "sfx", "eject", "shell",
}
local muteSaved = {}

local function looksLikeWeaponSound(sound)
	local text = string.lower(sound.Name .. " " .. (sound.Parent and sound.Parent.Name or ""))
	for _, word in ipairs(MUTE_WORDS) do
		if string.find(text, word, 1, true) then return true end
	end
	return false
end

local function muteSound(sound)
	if muteSaved[sound] or not looksLikeWeaponSound(sound) then return end
	local entry = { volume = sound.Volume }
	muteSaved[sound] = entry
	sound.Volume = 0
	entry.conn = sound:GetPropertyChangedSignal("Volume"):Connect(function()
		if Config.MuteWeaponSounds and sound.Volume > 0 then sound.Volume = 0 end
	end)
end

local function unmuteAll()
	for sound, entry in pairs(muteSaved) do
		if entry.conn then entry.conn:Disconnect() end
		pcall(function() sound.Volume = entry.volume end)
	end
	table.clear(muteSaved)
end

local function muteRoots()
	local roots = { workspace, game:GetService("SoundService") }
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui then table.insert(roots, playerGui) end
	return roots
end

local function scanSounds()
	for _, root in ipairs(muteRoots()) do
		for _, d in ipairs(root:GetDescendants()) do
			if d:IsA("Sound") then muteSound(d) end
		end
	end
end

for _, root in ipairs(muteRoots()) do
	table.insert(globalConnections, root.DescendantAdded:Connect(function(d)
		if Config.MuteWeaponSounds and d:IsA("Sound") then muteSound(d) end
	end))
end

local muteWasOn = false
local muteTimer = 0
table.insert(globalConnections, RunService.Heartbeat:Connect(function(dt)
	muteTimer += dt
	if muteTimer < 0.5 then return end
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
-- Instant reload
------------------------------------------------------------------------------------------------

local reloadSaved = {}
local reloadApplied = false
local reloadAnimSpeed = 20

local function applyInstantReload()
	local root = game:GetService("ReplicatedStorage"):FindFirstChild("RobRushWeapons")
	if not root then return end
	local changed, failed = 0, 0
	local function target(t)
		local floor = Config.InstantReloadSafe and tonumber(rawget(t, "minCast")) or nil
		return math.max(Config.InstantReloadTime, floor or 0)
	end
	local function set(t, k, wanted)
		local old = rawget(t, k)
		if type(old) ~= "number" or old <= wanted then return end
		reloadAnimSpeed = math.clamp(old / math.max(wanted, 0.05), 1, 20)
		if pcall(function() t[k] = wanted end) then
			table.insert(reloadSaved, { t = t, k = k, v = old })
			changed += 1
		else
			failed += 1
		end
	end
	local safeFloor = 0
	do
		local seenFloor, lowest = {}, nil
		for _, name in ipairs({ "Config", "RRData", "GunFeel" }) do
			local module = root:FindFirstChild(name, true)
			if module and module:IsA("ModuleScript") then
				local ok, data = pcall(require, module)
				if ok and type(data) == "table" then
					local function scan(t, depth)
						if seenFloor[t] or depth > 6 then return end
						seenFloor[t] = true
						local value = tonumber(rawget(t, "minCast"))
						if value and (not lowest or value < lowest) then lowest = value end
						for _, v in pairs(t) do
							if type(v) == "table" then scan(v, depth + 1) end
						end
					end
					pcall(scan, data, 0)
				end
			end
		end
		safeFloor = lowest or 0
	end
	local seen = {}
	for _, name in ipairs({ "Config", "RRData", "GunFeel" }) do
		local module = root:FindFirstChild(name, true)
		if module and module:IsA("ModuleScript") then
			local ok, data = pcall(require, module)
			if ok and type(data) == "table" then
				local function walk(t, depth)
					if seen[t] or depth > 6 then return end
					seen[t] = true
					for k, v in pairs(t) do
						if k == "reloadTime" then
							set(t, k, Config.InstantReloadSafe and math.max(Config.InstantReloadTime, safeFloor) or Config.InstantReloadTime)
						elseif k == "cast" and rawget(t, "minCast") ~= nil then
							set(t, k, target(t))
						elseif type(v) == "table" then walk(v, depth + 1) end
					end
				end
				pcall(walk, data, 0)
			end
		end
	end
	quietLog(("[ESP] instant reload: %d values set to %s, %d refused"):format(changed, tostring(Config.InstantReloadTime), failed))
end

local function restoreReload()
	for i = #reloadSaved, 1, -1 do
		local entry = reloadSaved[i]
		pcall(function() entry.t[entry.k] = entry.v end)
	end
	table.clear(reloadSaved)
	reloadApplied = false
	reloadAnimSpeed = 20
end

table.insert(globalConnections, RunService.Heartbeat:Connect(function()
	if Config.InstantReload then
		if not reloadApplied then
			reloadApplied = true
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
-- Rapid fire
------------------------------------------------------------------------------------------------

local rapidSaved = {}
local rapidAppliedWith = nil

local function applyRapidFire(multiplier)
	local root = game:GetService("ReplicatedStorage"):FindFirstChild("RobRushWeapons")
	if not root then return end
	local changed, failed = 0, 0
	local function change(t, k, value)
		local old = rawget(t, k)
		if type(old) ~= "number" then return end
		if pcall(function() t[k] = value(old) end) then
			table.insert(rapidSaved, { t = t, k = k, v = old })
			changed += 1
		else
			failed += 1
		end
	end
	local seen = {}
	for _, name in ipairs({ "Config", "RRData", "GunFeel" }) do
		local module = root:FindFirstChild(name, true)
		if module and module:IsA("ModuleScript") then
			local ok, data = pcall(require, module)
			if ok and type(data) == "table" then
				local function walk(t, depth)
					if seen[t] or depth > 6 then return end
					seen[t] = true
					for k, v in pairs(t) do
						if k == "cd" and rawget(t, "mag") ~= nil then
							change(t, k, function(old) return old / multiplier end)
						elseif k == "rpm" then
							change(t, k, function(old) return old * multiplier end)
						elseif type(v) == "table" then walk(v, depth + 1) end
					end
				end
				pcall(walk, data, 0)
			end
		end
	end
	quietLog(("[ESP] rapid fire x%s: %d values changed, %d refused"):format(tostring(multiplier), changed, failed))
end

local function restoreRapidFire()
	for i = #rapidSaved, 1, -1 do
		local entry = rapidSaved[i]
		pcall(function() entry.t[entry.k] = entry.v end)
	end
	table.clear(rapidSaved)
	rapidAppliedWith = nil
end

local rapidTimer = 0
table.insert(globalConnections, RunService.Heartbeat:Connect(function(dt)
	rapidTimer += dt
	if rapidTimer < 0.5 then return end
	rapidTimer = 0
	local wanted = Config.RapidFire and math.max(Config.RapidFireMultiplier, 1) or nil
	if wanted ~= rapidAppliedWith then
		if rapidAppliedWith then restoreRapidFire() end
		if wanted then
			rapidAppliedWith = wanted
			applyRapidFire(wanted)
		end
	end
end))

local tune = { shots = 0, refunds = 0, ceiling = nil }
local lastMag = {}

local function tuneSlowDown()
	local m = Config.RapidFireMultiplier
	tune.ceiling = math.min(tune.ceiling or m, m)
	Config.RapidFireMultiplier = math.max(m * 0.92, 1.0)
	tune.shots = 0
end

local function tuneSpeedUp()
	local m = Config.RapidFireMultiplier
	local limit = Config.RapidFireAutoMax
	if tune.ceiling then limit = math.min(limit, tune.ceiling * 0.97) end
	Config.RapidFireMultiplier = math.max(math.min(m * 1.04, limit), 1.0)
	tune.shots = 0
end

table.insert(globalConnections, localPlayer.AttributeChanged:Connect(function(name)
	if not string.match(name, "^RRMag_%d+$") then return end
	local value = localPlayer:GetAttribute(name)
	if type(value) ~= "number" then return end
	local previous = lastMag[name]
	lastMag[name] = value
	if previous == nil or not (Config.RapidFire and Config.RapidFireAuto) then return end
	local delta = value - previous
	if delta < 0 and delta >= -2 then
		tune.shots += -delta
		if tune.shots >= 20 then tuneSpeedUp() end
	elseif delta > 0 and delta <= 2 then
		tuneSlowDown()
	end
end))

------------------------------------------------------------------------------------------------
-- Car look
------------------------------------------------------------------------------------------------

local CAR_COLORS = {
	Red = Color3.fromRGB(220, 30, 30), Blue = Color3.fromRGB(40, 90, 230), Green = Color3.fromRGB(40, 180, 70),
	Yellow = Color3.fromRGB(245, 215, 40), Black = Color3.fromRGB(15, 15, 15), White = Color3.fromRGB(245, 245, 245),
	Pink = Color3.fromRGB(255, 105, 180), Orange = Color3.fromRGB(255, 140, 30), Purple = Color3.fromRGB(140, 60, 220),
}
local CAR_SKIP = { "wheel", "tire", "tyre", "glass", "window", "windshield", "light", "lamp", "mirror" }
local carPaintSaved = {}

local function carModel()
	local character = localPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local seat = humanoid and humanoid.SeatPart
	return seat and silentVehicleOf(seat)
end

local function carRestorePaint()
	for part, color in pairs(carPaintSaved) do
		pcall(function() part.Color = color end)
	end
	table.clear(carPaintSaved)
end

local function carApply()
	local model = carModel()
	local color = CAR_COLORS[Config.CarColor]
	if not color then
		if next(carPaintSaved) then carRestorePaint() end
	elseif model then
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") and d.Transparency < 0.5 and d.Material ~= Enum.Material.Glass then
				local name = string.lower(d.Name)
				local skip = false
				for _, word in ipairs(CAR_SKIP) do
					if string.find(name, word, 1, true) then skip = true; break end
				end
				if not skip then
					if carPaintSaved[d] == nil then carPaintSaved[d] = d.Color end
					if d.Color ~= color then d.Color = color end
				end
			end
		end
	end
end

------------------------------------------------------------------------------------------------
-- Noclip décor : conducteur uniquement
------------------------------------------------------------------------------------------------

-- Conducteur = assis sur un VehicleSeat, ou sur un Seat d'un véhicule qui n'a aucun VehicleSeat.
-- (Hypothèse : à confirmer sur RobRush, voir le rapport.)
local function noclipIsDriving()
	local character = localPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local seat = humanoid and humanoid.SeatPart
	if not seat or humanoid.Health <= 0 then return false end
	if seat:IsA("VehicleSeat") then return true end
	if seat:IsA("Seat") then
		local vehicle = silentVehicleOf(seat)
		return vehicle ~= nil and vehicle:FindFirstChildWhichIsA("VehicleSeat", true) == nil
	end
	return false
end

table.insert(globalConnections, RunService.Heartbeat:Connect(function()
	local wanted = Config.NoclipDecor == true and noclipIsDriving()
	if wanted == NOCLIP_DECOR.active then return end
	NOCLIP_DECOR.active = wanted
	if wanted then
		noclipDecorApply()
		local n = 0
		for _ in pairs(NOCLIP_DECOR.parts) do n += 1 end
		print("[NOCLIP DÉCOR] actif (conducteur) — " .. n .. " parties modifiées")
	else
		noclipDecorRestore()
		print("[NOCLIP DÉCOR] inactif — collisions restaurées")
	end
end))

-- Véhicules fantômes : les véhicules proches (sauf celui où tu es assis) n'ont plus de collision avec TOI, côté client.
-- Ton personnage est simulé chez toi, donc une voiture qui te fonce dessus te traverse sur ton écran.
-- Limite : si le serveur te fait tomber par sa propre détection de choc, ça ne l'empêche pas (non vérifié).
do -- (bloc isolé : limite de 200 variables locales du script)
local GHOST = { parts = {}, timer = 0 }

local function ghostRestore()
	for part, original in pairs(GHOST.parts) do
		if part.Parent then pcall(function() part.CanCollide = original end) end
	end
	table.clear(GHOST.parts)
end

table.insert(globalConnections, RunService.Heartbeat:Connect(function(dt)
	GHOST.timer += dt
	if GHOST.timer < 0.1 then return end
	GHOST.timer = 0
	if Config.GhostVehicles ~= true then
		if next(GHOST.parts) then ghostRestore() end
		return
	end
	local character = localPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local ownVehicle = humanoid and humanoid.SeatPart and silentVehicleOf(humanoid.SeatPart) or nil
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local seen = {}
	for _, part in ipairs(workspace:GetPartBoundsInRadius(root.Position, 45, params)) do
		local vehicle = silentVehicleOf(part)
		if vehicle and vehicle ~= ownVehicle then
			seen[part] = true
			if GHOST.parts[part] == nil and part.CanCollide then
				GHOST.parts[part] = true
				part.CanCollide = false
			end
		end
	end
	for part, original in pairs(GHOST.parts) do
		if not seen[part] then
			if part.Parent then pcall(function() part.CanCollide = original end) end
			GHOST.parts[part] = nil
		end
	end
end))

table.insert(globalConnections, { Disconnect = function() ghostRestore() end })
end

-- Journal de choc : quand un véhicule (pas le tien) roulant vite passe tout près de toi, on note pendant 5 s tout ce qui change
-- sur toi (attributs, états du Humanoid, animations, objets ajoutés, propriétés) pour trouver ce qui te met au sol.
-- Mesure seulement : ne modifie rien.
do -- (bloc isolé : limite de 200 variables locales du script)
local HITLOG = { armedUntil = 0, conns = {}, character = nil, timer = 0, t0 = 0, sample = 0, walkWrites = 0 }

local function hitLogSample(character)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	local motors, motorsOn, balls, ballsOn, anims, animsOn = 0, 0, 0, 0, 0, 0
	for _, d in ipairs(character:GetDescendants()) do
		if d:IsA("Motor6D") then
			motors += 1
			if d.Enabled then motorsOn += 1 end
		elseif d:IsA("BallSocketConstraint") then
			balls += 1
			if d.Enabled then ballsOn += 1 end
		elseif d:IsA("AnimationConstraint") then
			anims += 1
			if d.Enabled then animsOn += 1 end
		end
	end
	local k = UserInputService
	print(("[CHOC +%.2fs] mesure : Motor6D %d/%d | BallSocket %d/%d | AnimationConstraint %d/%d | WalkSpeed %.0f | moveDir %.2f | vitesse %.1f | état %s | touches WASD %s%s%s%s | espace %s clic %s saut %.0f/%.1f | écritures WalkSpeed %d"):format(
		os.clock() - HITLOG.t0, motorsOn, motors, ballsOn, balls, animsOn, anims,
		humanoid and humanoid.WalkSpeed or -1, humanoid and humanoid.MoveDirection.Magnitude or -1,
		root and root.AssemblyLinearVelocity.Magnitude or -1, humanoid and humanoid:GetState().Name or "?",
		k:IsKeyDown(Enum.KeyCode.W) and "W" or "-", k:IsKeyDown(Enum.KeyCode.A) and "A" or "-",
		k:IsKeyDown(Enum.KeyCode.S) and "S" or "-", k:IsKeyDown(Enum.KeyCode.D) and "D" or "-",
		k:IsKeyDown(Enum.KeyCode.Space) and "oui" or "non", k:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) and "oui" or "non",
		humanoid and humanoid.JumpPower or -1, humanoid and humanoid.JumpHeight or -1, HITLOG.walkWrites))
	HITLOG.walkWrites = 0
end

local function hitLog(text)
	if os.clock() > HITLOG.armedUntil then return end
	print(("[CHOC +%.2fs] %s"):format(os.clock() - HITLOG.t0, text))
end

local function hitLogDetach()
	for _, c in ipairs(HITLOG.conns) do pcall(function() c:Disconnect() end) end
	table.clear(HITLOG.conns)
	HITLOG.character = nil
end

local function hitLogWatch(instance, label)
	table.insert(HITLOG.conns, instance.AttributeChanged:Connect(function(name)
		hitLog(("attribut %s.%s = %s"):format(label, name, tostring(instance:GetAttribute(name))))
	end))
end

local function hitLogAttach(character)
	hitLogDetach()
	HITLOG.character = character
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	hitLogWatch(localPlayer, "joueur")
	hitLogWatch(character, "perso")
	if humanoid then
		hitLogWatch(humanoid, "humanoid")
		table.insert(HITLOG.conns, humanoid.StateChanged:Connect(function(old, new)
			hitLog(("état %s -> %s"):format(old.Name, new.Name))
		end))
		table.insert(HITLOG.conns, humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
			if os.clock() <= HITLOG.armedUntil then HITLOG.walkWrites += 1 end
		end))
		for _, prop in ipairs({ "PlatformStand", "Sit", "JumpPower", "JumpHeight", "AutoRotate", "Health" }) do
			table.insert(HITLOG.conns, humanoid:GetPropertyChangedSignal(prop):Connect(function()
				hitLog(("Humanoid.%s = %s"):format(prop, tostring(humanoid[prop])))
			end))
		end
		local animator = humanoid:FindFirstChildOfClass("Animator")
		if animator then
			table.insert(HITLOG.conns, animator.AnimationPlayed:Connect(function(track)
				local id = track.Animation and string.match(track.Animation.AnimationId, "%d+") or "?"
				hitLog(("animation id %s priorité %s"):format(id, tostring(track.Priority)))
			end))
		end
	end
	if root then
		hitLogWatch(root, "racine")
		table.insert(HITLOG.conns, root:GetPropertyChangedSignal("Anchored"):Connect(function()
			hitLog("Racine.Anchored = " .. tostring(root.Anchored))
		end))
		table.insert(HITLOG.conns, root.ChildAdded:Connect(function(child)
			hitLog(("objet ajouté sur la racine : %s (%s)"):format(child.Name, child.ClassName))
		end))
	end
	table.insert(HITLOG.conns, character.ChildAdded:Connect(function(child)
		hitLog(("objet ajouté sur le perso : %s (%s)"):format(child.Name, child.ClassName))
	end))
	table.insert(HITLOG.conns, character.DescendantAdded:Connect(function(child)
		if child:IsA("Constraint") or child:IsA("BodyMover") or child:IsA("ForceField") or child:IsA("Script") or child:IsA("LocalScript") then
			hitLog(("ajouté : %s (%s) dans %s"):format(child.Name, child.ClassName, child.Parent and child.Parent.Name or "?"))
		end
	end))
end

table.insert(globalConnections, RunService.Heartbeat:Connect(function(dt)
	HITLOG.timer += dt
	if HITLOG.timer < 0.1 then return end
	HITLOG.timer = 0
	local character = localPlayer.Character
	if character ~= HITLOG.character then
		if character then hitLogAttach(character) else hitLogDetach() end
	end
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if character and os.clock() < HITLOG.armedUntil then
		HITLOG.sample += 1
		if HITLOG.sample % 5 == 0 then hitLogSample(character) end
		return
	end
	if not root then return end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local ownVehicle = humanoid and humanoid.SeatPart and silentVehicleOf(humanoid.SeatPart) or nil
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	for _, part in ipairs(workspace:GetPartBoundsInRadius(root.Position, 14, params)) do
		if not part.Anchored and part.AssemblyLinearVelocity.Magnitude > 25 then
			local vehicle = silentVehicleOf(part)
			if vehicle and vehicle ~= ownVehicle then
				HITLOG.armedUntil = os.clock() + 5
				HITLOG.t0 = os.clock()
				print(("[CHOC] véhicule %s à %.0f studs/s tout près : journal pendant 5 s"):format(vehicle.Name, part.AssemblyLinearVelocity.Magnitude))
				return
			end
		end
	end
end))

table.insert(globalConnections, { Disconnect = function() hitLogDetach() end })
end

-- Anti-chute "Tumble".
-- MESURÉ (log du 06:25, choc avec un Van) : le jeu met l'attribut du perso RRState = "Tumble" et RRLayout = "LieF",
-- joue l'animation 103611557469479 (Action2), met Humanoid.Health -24 et WalkSpeed = 0, puis ~2 s plus tard RRState = nil,
-- RRLayout = "Stand" et WalkSpeed = 13. Ici on remet RRState/RRLayout à la normale tout de suite sur TON client, ce qui fait
-- jouer au script du jeu sa propre sortie de chute, et on coupe l'animation de chute.
-- Limite : c'est local. Si le serveur te considère encore à terre (dégâts, déplacements refusés), ça ne change pas ça (non vérifié).
do -- (bloc isolé : limite de 200 variables locales du script)
local TUMBLE = { conns = {}, character = nil, timer = 0, anim = "103611557469479" }

local function tumbleDetach()
	for _, c in ipairs(TUMBLE.conns) do pcall(function() c:Disconnect() end) end
	table.clear(TUMBLE.conns)
	TUMBLE.character = nil
end

local function tumbleStopAnim(humanoid)
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
	if not animator then return end
	for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
		local id = track.Animation and string.match(track.Animation.AnimationId, "%d+")
		if id == TUMBLE.anim then pcall(function() track:Stop(0) end) end
	end
end

local function tumbleAttach(character)
	tumbleDetach()
	TUMBLE.character = character
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	table.insert(TUMBLE.conns, character:GetAttributeChangedSignal("RRState"):Connect(function()
		if Config.NoTumble ~= true then return end
		if character:GetAttribute("RRState") ~= "Tumble" then return end
		task.defer(function()
			if Config.NoTumble ~= true or character:GetAttribute("RRState") ~= "Tumble" then return end
			character:SetAttribute("RRState", nil)
			if character:GetAttribute("RRLayout") == "LieF" then character:SetAttribute("RRLayout", "Stand") end
			tumbleStopAnim(humanoid)
			print("[NO TUMBLE] chute annulée")
		end)
	end))
	if humanoid then
		local animator = humanoid:FindFirstChildOfClass("Animator")
		if animator then
			table.insert(TUMBLE.conns, animator.AnimationPlayed:Connect(function(track)
				if Config.NoTumble ~= true then return end
				local id = track.Animation and string.match(track.Animation.AnimationId, "%d+")
				if id == TUMBLE.anim then pcall(function() track:Stop(0) end) end
			end))
		end
		table.insert(TUMBLE.conns, humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
			if Config.NoTumble ~= true then return end
			if humanoid.WalkSpeed < 1 and character:GetAttribute("RRState") == nil then
				task.defer(function()
					if humanoid.WalkSpeed < 1 and character:GetAttribute("RRState") == nil then humanoid.WalkSpeed = 13 end
				end)
			end
		end))
	end
end

table.insert(globalConnections, RunService.Heartbeat:Connect(function(dt)
	TUMBLE.timer += dt
	if TUMBLE.timer < 0.2 then return end
	TUMBLE.timer = 0
	local character = localPlayer.Character
	if character ~= TUMBLE.character then
		if character then tumbleAttach(character) else tumbleDetach() end
	end
end))

table.insert(globalConnections, { Disconnect = function() tumbleDetach() end })
end

-- État partagé : animation couchée jouée en véhicule (réplique chez les autres), voir "Allongé RÉEL".
shared.MulbaProneCar = { playing = false, track = nil, animId = "rbxassetid://103611557469479" }

-- Pose "à plat ventre" (VISUELLE, sur ton client seulement : les autres joueurs ne la voient pas).
-- Un mannequin copie de ton avatar est posé à plat sur le sol (ou sur le siège, quand tu es dans un véhicule),
-- ton vrai personnage est masqué localement. Basé sur le script de pose fourni.
do
	local PRONE_CAR = shared.MulbaProneCar
	local preview, owner, rootPart, height
	local hidden, watchers = {}, {}
	local dirty = false
	local lastSeated = false
	local builtBall = false
	local function ballMode() return Config.Prone == true end
	local ground = RaycastParams.new()
	ground.FilterType = Enum.RaycastFilterType.Exclude
	ground.RespectCanCollide = true
	ground.IgnoreWater = true

	local function clearPose()
		for _, connection in ipairs(watchers) do connection:Disconnect() end
		table.clear(watchers)
		for part, old in pairs(hidden) do
			if part.Parent and part.LocalTransparencyModifier == 1 then
				part.LocalTransparencyModifier = old
			end
		end
		table.clear(hidden)
		if preview then preview:Destroy() end
		preview, owner, rootPart, height = nil, nil, nil, nil
		ground.FilterDescendantsInstances = {}
		dirty = false
	end

	local function restFrames(character, root)
		local links, frames = {}, { [root] = CFrame.identity }
		local function link(a, b, offset)
			links[a] = links[a] or {}
			links[a][b] = offset
		end
		for _, joint in ipairs(character:GetDescendants()) do
			local a, b, offset
			if joint:IsA("Motor6D") or joint:IsA("Weld") then
				a, b = joint.Part0, joint.Part1
				offset = joint.C0 * joint.C1:Inverse()
			elseif joint:IsA("AnimationConstraint") then
				local first, second = joint.Attachment0, joint.Attachment1
				if first and second then
					a, b = first.Parent, second.Parent
					offset = first.CFrame * second.CFrame:Inverse()
				end
			end
			if a and b and a:IsDescendantOf(character) and b:IsDescendantOf(character) then
				link(a, b, offset)
				link(b, a, offset:Inverse())
			end
		end
		local queue = { root }
		local index = 1
		while index <= #queue do
			local a = queue[index]
			index = index + 1
			for b, offset in pairs(links[a] or {}) do
				if not frames[b] then
					frames[b] = frames[a] * offset
					table.insert(queue, b)
				end
			end
		end
		return frames
	end

	local function copyPart(part, frame, parent)
		local copy = assert(part:Clone(), "Pièce non copiable : " .. part.Name)
		for _, child in ipairs(copy:GetDescendants()) do
			if not (child:IsA("DataModelMesh") or child:IsA("Decal")
				or child:IsA("SurfaceAppearance") or child:IsA("Attachment")
				or child:IsA("WrapLayer") or child:IsA("WrapTarget")
				or child:IsA("FaceControls")) then
				child:Destroy()
			end
		end
		copy.Anchored = true
		copy.CanCollide = false
		copy.CanTouch = false
		copy.CanQuery = false
		copy.LocalTransparencyModifier = 0
		copy.PivotOffset = CFrame.identity
		copy.CFrame = frame
		copy.Parent = parent
		return copy
	end

	local function buildPose(character, humanoid, root)
		owner, rootPart = character, root
		preview = Instance.new("Model")
		preview.Name = "PoseLocale"
		local frames = restFrames(character, root)
		local depth, accessories = 0, {}
		for _, part in ipairs(character:GetDescendants()) do
			if part:IsA("BasePart") then
				hidden[part] = part.LocalTransparencyModifier
				local accessory = part:FindFirstAncestorOfClass("Accessory")
				if (part.Parent == character or accessory) and (part.Archivable or part == root or part.Name == "Head") then
					local frame = frames[part] or root.CFrame:ToObjectSpace(part.CFrame)
					if part ~= root and not lastSeated and ballMode() then
						-- recroquevillé (pas en véhicule : conducteur et passager = simplement allongé) : membres ramenés vers le centre (x0.5) et basculés vers l'avant
						frame = CFrame.new(frame.Position * 0.5) * CFrame.Angles(math.rad(60), 0, 0) * frame.Rotation
					end
					local parent = preview
					if accessory then
						if not accessories[accessory] then
							local holder = Instance.new("Accessory")
							holder.Name = accessory.Name
							holder.Parent = preview
							accessories[accessory] = holder
						end
						parent = accessories[accessory]
					end
					local copy = copyPart(part, frame, parent)
					if part == root then
						preview.PrimaryPart = copy
					elseif not accessory and part.Transparency < 1 and (frames[part] or part.Name == "Head" or part.Name:find("Torso")) then
						local size = part.Size
						local radius = (math.abs(frame.RightVector.Z) * size.X
							+ math.abs(frame.UpVector.Z) * size.Y
							+ math.abs(frame.LookVector.Z) * size.Z) * 0.5
						depth = math.max(depth, radius - frame.Position.Z)
					end
				end
			end
		end
		assert(preview.PrimaryPart and preview:FindFirstChild("Head") and depth > 0, "Avatar incomplet")
		height = depth
		for _, item in ipairs(character:GetChildren()) do
			if item:IsA("CharacterAppearance") and item.Archivable then
				local copy = item:Clone()
				copy:ClearAllChildren()
				copy.Parent = preview
			end
		end
		local mannequin = Instance.new("Humanoid")
		mannequin.EvaluateStateMachine = false
		mannequin.AutomaticScalingEnabled = false
		mannequin.RequiresNeck = false
		mannequin.BreakJointsOnDeath = false
		mannequin.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		mannequin.RigType = humanoid.RigType
		mannequin.Parent = preview
		ground.FilterDescendantsInstances = { character, preview }
		local function invalidate(item)
			if item:IsA("BasePart") or item:IsA("CharacterAppearance")
				or item:IsA("Motor6D") or item:IsA("Weld") or item:IsA("AnimationConstraint") then
				dirty = true
			end
		end
		table.insert(watchers, character.DescendantAdded:Connect(invalidate))
		table.insert(watchers, character.DescendantRemoving:Connect(invalidate))
	end

	local function poseFrame(hit, look, depth)
		local up = hit.Normal
		local along = look - up * look:Dot(up)
		if along.Magnitude < 0.001 then return nil end
		local forward = along.Unit
		return CFrame.fromMatrix(hit.Position + up * depth, forward:Cross(up), forward, up)
	end

	local function updatePose(character)
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local root = character:FindFirstChild("HumanoidRootPart")
		local seated = humanoid ~= nil and humanoid.SeatPart ~= nil
		if not (humanoid and root and root:IsA("BasePart") and character:FindFirstChild("Head"))
			or humanoid.Health <= 0
			or (not seated and humanoid.Sit) then
			if preview then clearPose() end
			return
		end
		if lastSeated ~= seated then
			lastSeated = seated
			dirty = true -- montée / descente de véhicule : on reconstruit le mannequin
		end
		if dirty or owner ~= character or rootPart ~= root or builtBall ~= ballMode() then
			builtBall = ballMode()
			if preview then clearPose() end
			buildPose(character, humanoid, root)
		end
		local length = root.Size.Y * 0.5 + humanoid.HipHeight + 1
		local leg = character:FindFirstChild("Left Leg")
		if leg and leg:IsA("BasePart") then length = length + leg.Size.Y end
		if seated then length = length + 2 end
		local hit
		if seated then
			-- en véhicule : couché sur le siège, À L'INTÉRIEUR (pas sous le camion), donc caché par la carrosserie
			hit = { Position = root.Position - Vector3.new(0, 0.8, 0), Normal = Vector3.new(0, 1, 0) }
		else
			hit = workspace:Raycast(root.Position, Vector3.new(0, -length, 0), ground)
			if not hit then
				-- en l'air (saut, chute) : la pose reste, à la hauteur où le sol serait sous tes pieds
				hit = { Position = root.Position - Vector3.new(0, length - 1, 0), Normal = Vector3.new(0, 1, 0) }
			end
		end
		local frame = hit and poseFrame(hit, root.CFrame.LookVector, height)
		if frame and not seated then
			frame = frame - hit.Normal * (ballMode() and 1.0 or 2.2) -- sur terre ferme (allongé simple : plus bas) : un peu plus bas (le véhicule n'est pas touché)
			if ballMode() then
				local t = os.clock()
				frame = frame * CFrame.Angles(t * 9, t * 13, t * 7)
			end
		end
		if not frame then
			if preview and preview.Parent then clearPose() end
			return
		end
		preview:PivotTo(frame)
		if not preview.Parent then preview.Parent = workspace end
		for part in pairs(hidden) do
			if part.Parent and part.LocalTransparencyModifier ~= 1 then
				hidden[part] = part.LocalTransparencyModifier
				part.LocalTransparencyModifier = 1
			end
		end
	end

	table.insert(globalConnections, RunService.PreRender:Connect(function()
		local character = localPlayer.Character
		local seatedNow = false
		do
			local h = character and character:FindFirstChildOfClass("Humanoid")
			seatedNow = h ~= nil and h.SeatPart ~= nil
		end
		-- en véhicule, "Allongé réel" ne peut rien faire (tu es soudé au siège) : on affiche alors la pose locale, allongé simple
		local realInCar = (Config.ProneReal == true or Config.ProneRealSpin == true) and seatedNow and not PRONE_CAR.playing
		if Config.Prone ~= true and Config.ProneFlat ~= true and not realInCar then
			if preview then clearPose() end
			return
		end
		if not character or not character.Parent then
			if preview then clearPose() end
			return
		end
		local ok, err = pcall(updatePose, character)
		if not ok then
			Config.Prone = false
			clearPose()
			warn("[POSE] " .. tostring(err))
		end
	end))

	table.insert(globalConnections, { Disconnect = function() clearPose() end })
end

-- Allongé RÉEL : on couche ta vraie HumanoidRootPart (c'est ton client qui la simule, donc sa position/rotation se réplique chez les autres).
-- PlatformStand empêche le Humanoid de te redresser ; on te déplace nous-mêmes avec ta direction de marche (WASD).
-- Limites : pas en véhicule (tu es soudé au siège) ; le serveur du jeu peut te ramener en arrière (Anti-TP) ou ne pas aimer cette pose ;
-- le Humanoid/le jeu peut se battre contre ça. Non vérifié en jeu. Ne pas combiner avec les options "visuel local".
do
	local PRONE_CAR = shared.MulbaProneCar
	local REAL = { active = false, forward = Vector3.new(0, 0, -1), humanoid = nil }

	local function realRestore(character)
		if not REAL.active then return end
		REAL.active = false
		if REAL.align then pcall(function() REAL.align:Destroy() end) end
		if REAL.attachment then pcall(function() REAL.attachment:Destroy() end) end
		REAL.align, REAL.attachment = nil, nil
		REAL.pin = nil
		if REAL.animConn then REAL.animConn:Disconnect() REAL.animConn = nil end
		local humanoid = REAL.humanoid
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if humanoid and humanoid.Parent then
			humanoid.PlatformStand = false
			humanoid.AutoRotate = true
		end
		if root then
			local f = REAL.forward
			root.CFrame = CFrame.lookAt(root.Position + Vector3.new(0, 3, 0), root.Position + Vector3.new(0, 3, 0) + f)
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
		end
		if humanoid and humanoid.Parent then pcall(function() humanoid:ChangeState(Enum.HumanoidStateType.GettingUp) end) end
		print("[ALLONGÉ RÉEL] désactivé")
	end

	local function realStepInner()
		local character = localPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local wanted = (Config.ProneReal == true or Config.ProneRealSpin == true) and humanoid ~= nil and root ~= nil
			and humanoid.Health > 0
		local seat = wanted and humanoid.SeatPart or nil
		-- demandé : uniquement en véhicule. À pied (terre ferme), rien ne se lance.
		if wanted and seat == nil then wanted = false end
		-- EN VÉHICULE (conducteur ou passager) : on joue l'animation de chute "couché à plat ventre" du jeu lui-même
		-- (id 103611557469479, mesurée dans tes logs : RRLayout = LieF). Une animation jouée par ton client se réplique, donc
		-- les autres te voient couché même assis au volant. Priorité maximale pour passer au-dessus de la pose assise.
		do
			local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
			local wantCar = seat ~= nil and animator ~= nil and Config.ProneCarAnimOn ~= false
			local wantedId
			if (tonumber(Config.ProneCarEmoteId) or 0) > 0 then
				wantedId = "emote:" .. string.format("%d", Config.ProneCarEmoteId)
			elseif (tonumber(Config.ProneCarAnimId) or 0) > 0 then
				wantedId = "rbxassetid://" .. string.format("%d", Config.ProneCarAnimId)
			elseif Config.ProneCarAnim == "LieF" then
				wantedId = "rbxassetid://103611557469479"
			else
				wantedId = "rbxassetid://112199398182860"
			end
			if PRONE_CAR.track and PRONE_CAR.animId ~= wantedId then
				pcall(function() PRONE_CAR.track:Stop(0) end)
				PRONE_CAR.track = nil
				PRONE_CAR.failed = nil
			end
			PRONE_CAR.animId = wantedId
			if PRONE_CAR.humanoid ~= humanoid then
				PRONE_CAR.humanoid, PRONE_CAR.track, PRONE_CAR.failed, PRONE_CAR.playing, PRONE_CAR.loading = humanoid, nil, nil, false, false -- nouveau personnage : on recharge
			end
			if PRONE_CAR.loading and os.clock() - (PRONE_CAR.loadingSince or 0) > 3 then
				PRONE_CAR.loading = false -- verrou resté bloqué (chargement interrompu) : on le relâche
			end
			if wantCar and PRONE_CAR.track == nil and PRONE_CAR.failed ~= humanoid and not PRONE_CAR.loading then
				PRONE_CAR.loading = true
				PRONE_CAR.loadingSince = os.clock() -- le chargement peut attendre (yield) : sans ce verrou, les 3 boucles relancent l'emote en parallèle et elle s'annule elle-même
				local ok, result = pcall(function()
					if string.sub(PRONE_CAR.animId, 1, 6) == "emote:" then
						local emoteId = tonumber(string.sub(PRONE_CAR.animId, 7))
						local okEmote, emoteTrack = pcall(function()
							local success, track = humanoid:PlayEmoteAndGetAnimTrackById(emoteId)
							return success and track or nil
						end)
						if not (okEmote and emoteTrack) then
							-- l'id donné n'est pas une emote possédée : on essaie comme id d'animation directe
							print("[ALLONGÉ RÉEL] emote refusée, essai comme id d'animation")
							local animation = Instance.new("Animation")
							animation.AnimationId = "rbxassetid://" .. string.format("%d", emoteId)
							emoteTrack = animator:LoadAnimation(animation)
						end
						emoteTrack.Priority = Enum.AnimationPriority.Action4
						emoteTrack.Looped = true
						return emoteTrack
					end
					local animation = Instance.new("Animation")
					animation.AnimationId = PRONE_CAR.animId
					local track = animator:LoadAnimation(animation)
					track.Priority = Enum.AnimationPriority.Action4
					track.Looped = true
					return track
				end)
				if ok and result and result.Length <= 0 then
					-- la durée est parfois 0 juste après le chargement : on laisse un instant avant de conclure
					task.wait(0.3)
				end
				if not (ok and result) or result.Length <= 0 then
					-- l'id demandé ne se charge pas (ou durée nulle) : repli sur l'animation LieF du jeu, qui marchait chez toi
					print("[ALLONGÉ RÉEL] id demandé inutilisable (" .. tostring(ok and "durée 0" or result) .. "), repli sur LieF")
					ok, result = pcall(function()
						local animation = Instance.new("Animation")
						animation.AnimationId = "rbxassetid://103611557469479"
						local fallback = animator:LoadAnimation(animation)
						fallback.Priority = Enum.AnimationPriority.Action4
						fallback.Looped = true
						return fallback
					end)
				end
				if ok and result then
					PRONE_CAR.track = result
					print(("[ALLONGÉ RÉEL] animation couchée chargée (durée %.2fs)"):format(result.Length))
				else
					PRONE_CAR.failed = humanoid
					print("[ALLONGÉ RÉEL] animation couchée refusée : " .. tostring(result))
				end
				PRONE_CAR.loading = false
			end
			-- ESSAI 2 (HipHeight n'agit pas assis) : on décale la soudure du siège (SeatWeld) vers le haut. Ton client simule
			-- l'ensemble véhicule + perso, donc la position de ton corps part de chez toi ; non vérifié que les autres la voient.
			do
				local weld = PRONE_CAR.weld
				if weld and (not weld.Parent or not (wantCar and seat and weld.Parent == seat)) then
					if weld.Parent then pcall(function() weld.C0 = PRONE_CAR.weldC0 end) end
					PRONE_CAR.weld, PRONE_CAR.weldC0 = nil, nil
					weld = nil
				end
				if wantCar and seat and root and not weld then
					for _, w in ipairs(seat:GetChildren()) do
						if w:IsA("Weld") and (w.Part1 == root or w.Part0 == root) then
							PRONE_CAR.weld, PRONE_CAR.weldC0 = w, w.C0
							print("[ALLONGÉ RÉEL] soudure du siège trouvée : " .. w.Name)
							break
						end
					end
					weld = PRONE_CAR.weld
				end
				if weld and wantCar then
					local up = PRONE_CAR.weldUp or 1.8
					local base = PRONE_CAR.weldC0
					pcall(function()
						if weld.Part1 == root then
							weld.C0 = CFrame.new(0, up, 0) * base -- décalage vers le haut dans le repère du siège
						else
							weld.C0 = base * CFrame.new(0, -up, 0)
						end
					end)
				end
			end
			if seat ~= nil and PRONE_CAR.lastState ~= tostring(wantCar) .. tostring(PRONE_CAR.track ~= nil) then
				PRONE_CAR.lastState = tostring(wantCar) .. tostring(PRONE_CAR.track ~= nil)
				print(("[ALLONGÉ RÉEL] en véhicule : animation voulue=%s, track chargé=%s, échec=%s, chargement=%s"):format(tostring(wantCar), tostring(PRONE_CAR.track ~= nil), tostring(PRONE_CAR.failed ~= nil), tostring(PRONE_CAR.loading)))
			end
			local track = PRONE_CAR.track
			if track then
				if wantCar then
					if not track.IsPlaying then
						track:AdjustSpeed(1)
						track:Play(0.1)
					end
					track:AdjustWeight(1, 0)
					-- fin bloquée : arrivée à la dernière image (couché), l'animation est figée au lieu de reboucler / remonter
					-- 2e méthode (la vitesse 0 avait arrêté l'animation) : la vitesse reste à 1, mais dès qu'on approche de la fin
					-- on remet le curseur 0,3 s en arrière : l'animation reste en lecture et ne finit jamais, donc ne reboucle ni ne s'arrête.
					if Config.ProneCarFreeze ~= false and track.Length > 0.4 then
						-- 3e méthode : ralenti quasi total sur la fin (la pose couchée ne bouge plus à l'œil, plus de saccade),
						-- l'animation reste en lecture ; un saut en arrière n'a lieu que toutes les ~20 s.
						local holdFrom = track.Length * 0.50 -- point de blocage : moitié de l'animation (trop tard à la fin ; dis-moi plus tôt/plus tard)
						if track.TimePosition >= holdFrom then
							if track.Speed > 0.05 then track:AdjustSpeed(0.02) end
							if track.TimePosition >= holdFrom + 0.3 then
								track.TimePosition = holdFrom
								PRONE_CAR.holds = (PRONE_CAR.holds or 0) + 1
								if PRONE_CAR.holds == 1 then
									print(("[ALLONGÉ RÉEL] fin ralentie (curseur ramené à %.2fs sur %.2fs)"):format(track.TimePosition, track.Length))
								end
							end
						elseif track.Speed ~= 1 then
							track:AdjustSpeed(1)
						end
					end
				else
					-- plus en véhicule (ou option coupée) : l'animation couchée est coupée tout de suite, sans fondu, et jetée
					pcall(function() track:AdjustSpeed(1) track:Stop(0) track:Destroy() end)
					PRONE_CAR.track = nil
					PRONE_CAR.holds = 0
					PRONE_CAR.loading = false
					PRONE_CAR.lastState = nil
				end
				PRONE_CAR.playing = wantCar and track.IsPlaying
			else
				PRONE_CAR.playing = false
			end
		end
		-- Passager (siège normal, pas de volant) : on te détache du siège et on te tient couché à sa place, dans le véhicule.
		-- Conducteur (VehicleSeat) : impossible sans perdre le volant, donc seulement la pose locale (les autres ne la voient pas).
		if false and seat and not REAL.pin and seat:IsA("Seat") then
			REAL.pin = { seat = seat, offset = seat.CFrame:ToObjectSpace(root.CFrame) }
			pcall(function() humanoid:ChangeState(Enum.HumanoidStateType.Jumping) end)
			print("[ALLONGÉ RÉEL] détaché du siège passager, tenu couché dans le véhicule")
		elseif seat and not REAL.pin then
			wanted = false -- en véhicule : seule l'animation ci-dessus agit, pas de déplacement du corps
			if REAL.lastSeatLog ~= seat then
				REAL.lastSeatLog = seat
				print(("[ALLONGÉ RÉEL] siège %s (%s) : animation couchée jouée à la place (pas de déplacement du corps)"):format(seat.Name, seat.ClassName))
			end
		end
		if REAL.pin and (not REAL.pin.seat.Parent or not REAL.pin.seat:IsDescendantOf(workspace)) then REAL.pin = nil end
		if not wanted then
			REAL.pin = nil
			if REAL.active then realRestore(character) end
			return
		end
		if not REAL.active then
			REAL.active = true
			REAL.humanoid = humanoid
			local look = root.CFrame.LookVector
			look = Vector3.new(look.X, 0, look.Z)
			REAL.forward = look.Magnitude > 0.01 and look.Unit or Vector3.new(0, 0, -1)
			print("[ALLONGÉ RÉEL] activé")
		end
		humanoid.PlatformStand = true
		humanoid.AutoRotate = false
		-- raide comme le mannequin local : toutes les animations sont coupées, les membres restent en pose de repos
		local animator = humanoid:FindFirstChildOfClass("Animator")
		if animator then
			if REAL.animConn == nil then
				REAL.animConn = animator.AnimationPlayed:Connect(function(track)
					if REAL.active then pcall(function() track:Stop(0) end) end
				end)
			end
			for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
				pcall(function() track:Stop(0) end)
			end
		end
		if humanoid:GetState() ~= Enum.HumanoidStateType.Physics then
			pcall(function() humanoid:ChangeState(Enum.HumanoidStateType.Physics) end) -- coupe la machine à états : elle te redressait
		end
		local move = humanoid.MoveDirection
		local flat = Vector3.new(move.X, 0, move.Z)
		if flat.Magnitude > 0.1 then REAL.forward = flat.Unit end
		local forward = REAL.forward
		-- à plat ventre : le haut du corps pointe vers l'avant, la face vers le sol
		local right = forward:Cross(Vector3.new(0, 1, 0))
		local target = CFrame.fromMatrix(root.Position, right, forward, Vector3.new(0, 1, 0))
		if Config.ProneRealSpin then
			-- "boule" : il roule dans tous les sens, comme le mannequin local (la rotation de la racine se réplique)
			local t = os.clock()
			target = target * CFrame.Angles(t * 9, t * 13, t * 7)
		end
		-- AlignOrientation tient la rotation PENDANT la physique : marcher, courir ou sauter ne te redresse plus
		if not (REAL.align and REAL.align.Parent == root) then
			local attachment = Instance.new("Attachment")
			attachment.Name = "MulbaProneAttachment"
			attachment.Parent = root
			local align = Instance.new("AlignOrientation")
			align.Name = "MulbaProneAlign"
			align.Mode = Enum.OrientationAlignmentMode.OneAttachment
			align.Attachment0 = attachment
			align.RigidityEnabled = true
			align.MaxTorque = math.huge
			align.Responsiveness = 200
			align.Parent = root
			REAL.align, REAL.attachment = align, attachment
		end
		REAL.align.CFrame = target.Rotation
		if REAL.pin then
			local pin = REAL.pin
			local base = pin.seat.CFrame * pin.offset
			root.CFrame = CFrame.new(base.Position - Vector3.new(0, 0.3, 0)) * target.Rotation
			root.AssemblyLinearVelocity = pin.seat.AssemblyLinearVelocity
			root.AssemblyAngularVelocity = Vector3.zero
			return
		end
		-- un peu plus bas : la racine est tenue près du sol (au lieu de reposer dessus)
		local position = root.Position
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { character }
		local hit = workspace:Raycast(position + Vector3.new(0, 1, 0), Vector3.new(0, -7, 0), params)
		local velocityY = root.AssemblyLinearVelocity.Y
		if hit and position.Y - hit.Position.Y < 1.6 then
			if velocityY > 5 then
				-- déjà en train de monter (saut en cours) : on ne touche à rien, sinon on annulait le saut
			elseif UserInputService:IsKeyDown(Enum.KeyCode.Space) then
				velocityY = humanoid.JumpPower > 0 and humanoid.JumpPower or 50 -- saut, toujours allongé
			else
				position = Vector3.new(position.X, hit.Position.Y - 1.2, position.Z)
				velocityY = math.max(velocityY, 0)
			end
		end
		root.CFrame = CFrame.new(position) * target.Rotation
		local speed = math.max(humanoid.WalkSpeed, 8) -- suit ta vitesse (marche / sprint)
		root.AssemblyLinearVelocity = Vector3.new(flat.X * speed, velocityY, flat.Z * speed)
		root.AssemblyAngularVelocity = Vector3.zero
	end
	local function realStep()
		local ok, err = pcall(realStepInner)
		if not ok and PRONE_CAR.lastError ~= tostring(err) then
			PRONE_CAR.lastError = tostring(err)
			print("[ALLONGÉ RÉEL] ERREUR : " .. tostring(err))
		end
	end
	-- avant la physique ET après (c'est après que la position est envoyée aux autres) : le jeu se battait contre une seule des deux
	table.insert(globalConnections, RunService.Stepped:Connect(realStep))
	table.insert(globalConnections, RunService.Heartbeat:Connect(realStep))
	table.insert(globalConnections, RunService.PreRender:Connect(realStep)) -- avant l'affichage : les scripts d'animation / de sprint passent là

	table.insert(globalConnections, { Disconnect = function() realRestore(localPlayer.Character) end })
end

local carFxTimer = 0
table.insert(globalConnections, RunService.Heartbeat:Connect(function(dt)
	carFxTimer += dt
	if carFxTimer < 0.5 then return end
	carFxTimer = 0
	pcall(carApply)
end))

------------------------------------------------------------------------------------------------
-- Tracer colour
------------------------------------------------------------------------------------------------

local function lookColor(name)
	if name == "Rainbow" then return Color3.fromHSV((os.clock() * 0.5) % 1, 1, 1) end
	return CAR_COLORS[name]
end

local function nearMe(position)
	local character = localPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return root ~= nil and (position - root.Position).Magnitude < 15
end

local function paintTracer(d)
	local color = lookColor(Config.TracerColor)
	if not color then return end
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
		task.defer(function() pcall(paintTracer, d) end)
	end
end))

------------------------------------------------------------------------------------------------
-- Custom gun sound
------------------------------------------------------------------------------------------------

local GUN_SOUNDS = {
	Bubble = 5400707471, Bruh = 5044897021, Osu = 7147454322, Vine = 5153845714,
	Click = 12222242, Tap = 4545151526, Tick = 153713342, Chime = 165413153,
	Ping = 12222216, Swoosh = 5153954203, Buzz = 138080511,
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
	task.spawn(function()
		pcall(function() game:GetService("ContentProvider"):PreloadAsync(list) end)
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
			pcall(function() sound:Destroy() end)
		end
		table.clear(gunSoundObjects)
	end,
})

------------------------------------------------------------------------------------------------
-- Game FOV
------------------------------------------------------------------------------------------------

local fovBase = nil
local fovLast = nil

RunService:BindToRenderStep("WrenchEspFov", Enum.RenderPriority.Camera.Value + 2, function()
	local camera = workspace.CurrentCamera
	if not camera then return end
	local current = camera.FieldOfView
	if fovLast == nil or math.abs(current - fovLast) > 0.001 then
		fovBase = current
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
		pcall(function() RunService:UnbindFromRenderStep("WrenchEspFov") end)
		local camera = workspace.CurrentCamera
		if camera and fovBase and fovLast and math.abs(camera.FieldOfView - fovLast) < 0.001 then
			camera.FieldOfView = fovBase
		end
	end,
})

------------------------------------------------------------------------------------------------
-- Crosshair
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

local crosshairParts = {}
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
	if not Config.Crosshair then return end
	local signature = Config.CrosshairShape .. "|" .. tostring(Config.CrosshairSize)
	if signature ~= crosshairSignature then
		crosshairSignature = signature
		crosshairRebuild()
	end
	local color = crosshairColor()
	for _, piece in ipairs(crosshairParts) do
		if piece.kind == "stroke" then piece.object.Color = color
		else piece.object.BackgroundColor3 = color end
	end
end))

table.insert(globalConnections, {
	Disconnect = function() pcall(function() crosshairGui:Destroy() end) end,
})

------------------------------------------------------------------------------------------------
-- Silent aim circle
------------------------------------------------------------------------------------------------

local circleGui = Instance.new("ScreenGui")
circleGui.Name = "WrenchEspCircle"
circleGui.ResetOnSpawn = false
circleGui.IgnoreGuiInset = true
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
		local fits = math.min(camera.ViewportSize.X, camera.ViewportSize.Y) / 2 - 4
		local radius = math.min(Config.SilentAimFov, fits)
		circleStroke.Color = Config.SilentAimFov > fits and Color3.fromRGB(255, 220, 60) or Color3.fromRGB(255, 255, 255)
		circle.Size = UDim2.fromOffset(radius * 2, radius * 2)
	end
end))

------------------------------------------------------------------------------------------------
-- Free cam
------------------------------------------------------------------------------------------------

local freeCam = { active = false, yaw = 0, pitch = 0, position = Vector3.zero, speed = nil, controls = nil, saved = nil }

local function freeCamControls()
	if freeCam.controls ~= nil then return freeCam.controls or nil end
	local ok, controls = pcall(function()
		return require(localPlayer:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule", 2)):GetControls()
	end)
	freeCam.controls = (ok and controls) or false
	return freeCam.controls or nil
end

local function freeCamStop()
	if not freeCam.active then return end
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
	if controls then pcall(controls.Enable, controls) end
	freeCam.saved = nil
end

local function freeCamStart()
	local camera = workspace.CurrentCamera
	if freeCam.active or not camera then return end
	freeCam.active = true
	freeCam.saved = { type = camera.CameraType, subject = camera.CameraSubject }
	freeCam.position = camera.CFrame.Position
	local pitch, yaw = camera.CFrame:ToOrientation()
	freeCam.pitch, freeCam.yaw = pitch, yaw
	freeCam.speed = Config.FreeCamSpeed
	camera.CameraType = Enum.CameraType.Scriptable
	local controls = freeCamControls()
	if controls then pcall(controls.Disable, controls) end
	RunService:BindToRenderStep("WrenchEspFreeCam", Enum.RenderPriority.Camera.Value + 3, function(dt)
		local cam = workspace.CurrentCamera
		if not (freeCam.active and cam) then return end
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
		local function down(key) return UserInputService:IsKeyDown(key) end
		if not UserInputService:GetFocusedTextBox() then
			if down(Enum.KeyCode.W) then move += rotation.LookVector end
			if down(Enum.KeyCode.S) then move -= rotation.LookVector end
			if down(Enum.KeyCode.D) then move += rotation.RightVector end
			if down(Enum.KeyCode.A) then move -= rotation.RightVector end
			if down(Enum.KeyCode.E) then move += Vector3.yAxis end
			if down(Enum.KeyCode.Q) then move -= Vector3.yAxis end
		end
		local speed = freeCam.speed or Config.FreeCamSpeed
		if down(Enum.KeyCode.LeftShift) then speed *= 3 end
		if move.Magnitude > 0 then freeCam.position += move.Unit * speed * dt end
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
	if Config.FreeCam and not freeCam.active then freeCamStart()
	elseif not Config.FreeCam and freeCam.active then freeCamStop()
	elseif freeCam.active and freeCam.speed and Config.FreeCamSpeed ~= freeCam.lastBox then
		freeCam.speed = Config.FreeCamSpeed
	end
	freeCam.lastBox = Config.FreeCamSpeed
end))

table.insert(globalConnections, {
	Disconnect = function() freeCamStop() end,
})

------------------------------------------------------------------------------------------------
-- Car jump
------------------------------------------------------------------------------------------------

do -- (bloc isolé : limite de 200 variables locales du script)
local ContextActionService = game:GetService("ContextActionService")
local carJumpLast = 0
local carJumpUntil = 0

local function carJumpSeat()
	local character = localPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local seat = humanoid and humanoid.SeatPart
	if seat and (seat:IsA("VehicleSeat") or seat:IsA("Seat")) then return seat end
	return nil
end

local function carJumpTry()
	if not Config.CarJump then return end
	local seat = carJumpSeat()
	if not seat then return end
	if os.clock() - carJumpLast < 1 then return end
	local vehicle = silentVehicleOf(seat) or seat:FindFirstAncestorOfClass("Model") or seat
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { vehicle, localPlayer.Character }
	local root = seat.AssemblyRootPart or seat
	if not workspace:Raycast(root.Position, Vector3.new(0, -12, 0), params) then return end
	carJumpLast = os.clock()
	carJumpUntil = os.clock() + 0.12
end

ContextActionService:BindActionAtPriority("WrenchEspCarJump", function()
	if Config.CarJump and carJumpSeat() then return Enum.ContextActionResult.Sink end
	return Enum.ContextActionResult.Pass
end, false, 3000, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)

table.insert(globalConnections, UserInputService.InputBegan:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.ButtonA then
		if UserInputService:GetFocusedTextBox() == nil then carJumpTry() end
	end
end))

table.insert(globalConnections, RunService.Heartbeat:Connect(function()
	if os.clock() > carJumpUntil then return end
	local seat = carJumpSeat()
	local root = seat and (seat.AssemblyRootPart or seat)
	if root then
		local velocity = root.AssemblyLinearVelocity
		if velocity.Y < Config.CarJumpPower then
			root.AssemblyLinearVelocity = Vector3.new(velocity.X, Config.CarJumpPower, velocity.Z)
		end
	end
end))

table.insert(globalConnections, {
	Disconnect = function()
		pcall(ContextActionService.UnbindAction, ContextActionService, "WrenchEspCarJump")
	end,
})
end

------------------------------------------------------------------------------------------------
-- No ragdoll
------------------------------------------------------------------------------------------------

-- Côté client uniquement : désactive les états FallingDown / Ragdoll du Humanoid local, remet PlatformStand à faux,
-- et peut stopper des animations par nom (Config.NoRagdollAnimWords). Si RobRush utilise un ragdoll custom
-- (BallSocketConstraint, animation maison), la console l'indique : ce cas n'est pas encore géré.
do -- (bloc isolé : limite de 200 variables locales du script)
local RAGDOLL_STATES = { Enum.HumanoidStateType.FallingDown, Enum.HumanoidStateType.Ragdoll }
local noRagdoll = { humanoid = nil, conns = {}, applied = false, seenAnims = {}, lastLog = 0, watchUntil = 0, stunUntil = 0, lastControls = 0, boundLogged = true, root = nil }

local function noRagdollKnocked(character)
	for _, name in ipairs(Config.KnockedAttributes) do
		if localPlayer:GetAttribute(name) == true or (character and character:GetAttribute(name) == true) then
			return true
		end
	end
	return false
end

local function noRagdollSpeed(character)
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return root and root.AssemblyLinearVelocity.Magnitude or 0
end

local function noRagdollLog(text)
	if os.clock() - noRagdoll.lastLog > 0.5 then
		noRagdoll.lastLog = os.clock()
		print("[NO RAGDOLL] " .. text)
	end
end

local function noRagdollSetStates(humanoid, enabled)
	for _, state in ipairs(RAGDOLL_STATES) do
		pcall(humanoid.SetStateEnabled, humanoid, state, enabled)
	end
end

local function noRagdollDetach()
	for _, connection in ipairs(noRagdoll.conns) do connection:Disconnect() end
	table.clear(noRagdoll.conns)
	noRagdoll.humanoid = nil
	noRagdoll.applied = false
end

local function noRagdollWatchAnimator(animator, character)
	table.insert(noRagdoll.conns, animator.AnimationPlayed:Connect(function(track)
		local animation = track.Animation
		local name = animation and animation.Name ~= "" and animation.Name or track.Name
		local animId = animation and animation.AnimationId or "?"
		local digits = string.match(animId, "%d+") or "?"
		if Config.NoRagdoll and not noRagdollKnocked(character) then
			local lowered = string.lower(name)
			local hit = false
			for word in string.gmatch(Config.NoRagdollAnimWords or "", "[^,]+") do
				word = string.lower((string.gsub(word, "^%s*(.-)%s*$", "%1")))
				if word ~= "" and string.find(lowered, word, 1, true) then hit = true end
			end
			for id in string.gmatch(Config.NoRagdollAnimIds or "", "%d+") do
				if id == digits then hit = true end
			end
			if hit then
				pcall(function() track:Stop(0) end)
				noRagdollLog(("animation stoppée : %s (%s)"):format(name, digits))
				return
			end
		end
		-- mesure : animations lancées pendant un mouvement rapide ou juste après être descendu d'un siège (une fois par id)
		local speed = noRagdollSpeed(character)
		if not noRagdoll.seenAnims[digits] and (speed > 30 or os.clock() < noRagdoll.watchUntil) then
			noRagdoll.seenAnims[digits] = true
			print(("[NO RAGDOLL] anim vue : %s | id %s | priorité %s | vitesse %.0f | %.1fs après le siège"):format(
				name, digits, tostring(track.Priority), speed, math.max(0, 3 - (noRagdoll.watchUntil - os.clock()))))
		end
	end))
end

local function noRagdollAttach(humanoid, character)
	noRagdoll.humanoid = humanoid
	table.insert(noRagdoll.conns, humanoid.StateChanged:Connect(function(old, new)
		if old == Enum.HumanoidStateType.Seated then
			noRagdoll.watchUntil = os.clock() + 3
			if noRagdollSpeed(character) > 25 then
				noRagdoll.stunUntil = os.clock() + 10
				noRagdoll.boundLogged = false
			end
		end
		if noRagdollSpeed(character) > 25 or old == Enum.HumanoidStateType.Seated then
			noRagdollLog(("état %s -> %s (vitesse %.0f)"):format(old.Name, new.Name, noRagdollSpeed(character)))
		end
	end))
	table.insert(noRagdoll.conns, character.DescendantAdded:Connect(function(d)
		if d:IsA("BallSocketConstraint") then
			noRagdollLog("contrainte ragdoll custom ajoutée : " .. d:GetFullName() .. " (non gérée)")
		end
	end))
	local animator = humanoid:FindFirstChildOfClass("Animator")
	if animator then
		noRagdollWatchAnimator(animator, character)
	else
		table.insert(noRagdoll.conns, humanoid.ChildAdded:Connect(function(child)
			if child:IsA("Animator") then noRagdollWatchAnimator(child, character) end
		end))
	end
end

table.insert(globalConnections, RunService.Heartbeat:Connect(function()
	local character = localPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid ~= noRagdoll.humanoid then
		noRagdollDetach()
		if humanoid then noRagdollAttach(humanoid, character) end
	end
	if not humanoid then return end
	local on = Config.NoRagdoll == true and not noRagdollKnocked(character)
	if on ~= noRagdoll.applied then
		noRagdoll.applied = on
		noRagdollSetStates(humanoid, not on)
	end
	if on then
		local state = humanoid:GetState()
		if state == Enum.HumanoidStateType.FallingDown or state == Enum.HumanoidStateType.Ragdoll then
			humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
		if humanoid.PlatformStand then humanoid.PlatformStand = false end
	end
end))

-- Déblocage après être descendu d'un véhicule en roulant.
-- MESURÉ (log du 04:48) : juste après la sortie du siège, RobRush remet Humanoid.WalkSpeed à 0 à chaque frame
-- (pendant environ 4 s), le reste (Anchored, PlatformStand, AutoRotate, saut) n'était pas touché.
-- On remet WalkSpeed à sa valeur normale AVANT la physique (Stepped) et après (Heartbeat) pour ne pas perdre la course
-- contre le jeu. Les autres mécanismes restent rétablis par sécurité.
local stunBaseline = { walk = 16, jumpPower = 50, jumpHeight = 7.2, autoRotate = true }
local stunLastLog = 0
local stunCounts = {}
local stunWrites = {} -- écritures du jeu sur le Humanoid / la racine pendant la fenêtre (mesure)

local function stunStep()
	local humanoid = noRagdoll.humanoid
	local character = humanoid and humanoid.Parent
	if not (humanoid and character) then return end
	noRagdoll.root = character:FindFirstChild("HumanoidRootPart")
	local now = os.clock()
	if now >= noRagdoll.stunUntil then
		if humanoid.WalkSpeed >= 1 then
			stunBaseline.walk = humanoid.WalkSpeed
			stunBaseline.jumpPower = humanoid.JumpPower
			stunBaseline.jumpHeight = humanoid.JumpHeight
			stunBaseline.autoRotate = humanoid.AutoRotate
		end
		return
	end
	if not Config.NoExitStun or noRagdollKnocked(character) then return end

	local function fixed(name)
		stunCounts[name] = (stunCounts[name] or 0) + 1
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if root and root.Anchored then
		root.Anchored = false
		fixed("Anchored")
	end
	if humanoid.WalkSpeed < 1 and stunBaseline.walk >= 8 then
		humanoid.WalkSpeed = stunBaseline.walk
		fixed("WalkSpeed")
	end
	if humanoid.UseJumpPower then
		if humanoid.JumpPower < 1 and stunBaseline.jumpPower > 0 then
			humanoid.JumpPower = stunBaseline.jumpPower
			fixed("JumpPower")
		end
	elseif humanoid.JumpHeight < 0.1 and stunBaseline.jumpHeight > 0 then
		humanoid.JumpHeight = stunBaseline.jumpHeight
		fixed("JumpHeight")
	end
	if not humanoid.AutoRotate and stunBaseline.autoRotate then
		humanoid.AutoRotate = true
		fixed("AutoRotate")
	end
	if humanoid.PlatformStand then
		humanoid.PlatformStand = false
		fixed("PlatformStand")
	end
	local state = humanoid:GetState()
	if state == Enum.HumanoidStateType.PlatformStanding or state == Enum.HumanoidStateType.Physics then
		humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
		fixed("state " .. state.Name)
	end
	if now - noRagdoll.lastControls > 0.5 and not freeCam.active then
		noRagdoll.lastControls = now
		local controls = freeCamControls()
		if controls then pcall(controls.Enable, controls) end
	end

	-- un résumé par seconde (et pas une ligne par frame)
	if now - stunLastLog > 1 then
		stunLastLog = now
		local parts = {}
		for name, count in pairs(stunCounts) do table.insert(parts, ("%s x%d"):format(name, count)) end
		table.clear(stunCounts)
		local keys = {}
		for _, key in ipairs({ Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D }) do
			if UserInputService:IsKeyDown(key) then table.insert(keys, key.Name) end
		end
		print(("[NO STUN] reste %.1fs | walk=%.1f (normal %.1f) jump=%.1f/%.1f état=%s anchored=%s platformStand=%s autoRotate=%s | touches=%s moveDir=%.2f vitesse=%.1f | corrigé: %s"):format(
			noRagdoll.stunUntil - now, humanoid.WalkSpeed, stunBaseline.walk, humanoid.JumpPower, humanoid.JumpHeight,
			state.Name, tostring(root and root.Anchored), tostring(humanoid.PlatformStand), tostring(humanoid.AutoRotate),
			#keys > 0 and table.concat(keys, "+") or "aucune", humanoid.MoveDirection.Magnitude, noRagdollSpeed(character),
			#parts > 0 and table.concat(parts, ", ") or "rien"))
		-- mesure : contraintes / forces sur le personnage + écritures du jeu sur le Humanoid et la racine
		local ballOn, ballAll, animOn, animAll, lift = 0, 0, 0, 0, "aucune"
		for _, d in ipairs(character:GetDescendants()) do
			if d:IsA("BallSocketConstraint") then
				ballAll += 1
				if d.Enabled then ballOn += 1 end
			elseif d:IsA("AnimationConstraint") then
				animAll += 1
				if d.Enabled then animOn += 1 end
			elseif d:IsA("VectorForce") then
				lift = ("%s Enabled=%s Force=(%.0f,%.0f,%.0f)"):format(d.Name, tostring(d.Enabled), d.Force.X, d.Force.Y, d.Force.Z)
			elseif d:IsA("BodyMover") then
				lift = d.ClassName .. ":" .. d.Name
			end
		end
		local writes = {}
		for name, count in pairs(stunWrites) do table.insert(writes, ("%s x%d"):format(name, count)) end
		table.clear(stunWrites)
		print(("[NO STUN] BallSocket actifs %d/%d | AnimationConstraint actifs %d/%d | force: %s | écritures du jeu: %s | hook __newindex: %s"):format(
			ballOn, ballAll, animOn, animAll, lift, #writes > 0 and table.concat(writes, ", ") or "aucune",
			tostring(shared.WrenchEspNewindex and shared.WrenchEspNewindex.Installed)))
	end
	-- mesure : actions de contrôle liées (priorité), une fois par fenêtre
	if not noRagdoll.boundLogged and now - (noRagdoll.stunUntil - 10) > 0.3 then
		noRagdoll.boundLogged = true
		local ok, info = pcall(function() return game:GetService("ContextActionService"):GetAllBoundActionInfo() end)
		if ok and type(info) == "table" then
			local list = {}
			for name, data in pairs(info) do
				table.insert(list, { name = name, priority = data.priority or 0 })
			end
			table.sort(list, function(x, y) return x.priority > y.priority end)
			local out = {}
			for index, item in ipairs(list) do
				if index > 15 then break end
				table.insert(out, ("%s(%d)"):format(item.name, item.priority))
			end
			print("[NO STUN] actions liées (nom(priorité)) : " .. table.concat(out, ", "))
		end
	end
end

table.insert(globalConnections, RunService.Stepped:Connect(stunStep))
table.insert(globalConnections, RunService.Heartbeat:Connect(stunStep))

-- Le jeu remet WalkSpeed à 0 à chaque frame (mesuré). Écrire plus vite que lui est une course perdue d'avance,
-- donc on ignore ses écritures de WalkSpeed < 1 sur NOTRE Humanoid, seulement pendant la fenêtre après une sortie de véhicule.
-- Les autres écritures du jeu sur le Humanoid / la racine sont seulement comptées (mesure).
local newindexState = shared.WrenchEspNewindex
if not newindexState then
	newindexState = {}
	if false and hookmetamethod and checkcaller then
		local oldNewindex
		local function hook(self, key, value)
			local handler = newindexState.Handler
			if handler and not checkcaller() then
				local ok, block = pcall(handler, self, key, value)
				if ok and block then return end
			end
			return oldNewindex(self, key, value)
		end
		local installed = pcall(function()
			oldNewindex = hookmetamethod(game, "__newindex", newcclosure and newcclosure(hook) or hook)
		end)
		newindexState.Installed = installed and oldNewindex ~= nil
	end
	shared.WrenchEspNewindex = newindexState
end

newindexState.Handler = function(self, key, value)
	if os.clock() >= noRagdoll.stunUntil then return false end
	local humanoid = noRagdoll.humanoid
	if not humanoid then return false end
	if self == humanoid then
		local name = "Humanoid." .. tostring(key)
		stunWrites[name] = (stunWrites[name] or 0) + 1
		if key == "WalkSpeed" and Config.NoExitStun and type(value) == "number" and value < 1
			and not noRagdollKnocked(humanoid.Parent) then
			stunWrites["WalkSpeed ignoré"] = (stunWrites["WalkSpeed ignoré"] or 0) + 1
			return true
		end
	elseif self == noRagdoll.root then
		local name = "Racine." .. tostring(key)
		stunWrites[name] = (stunWrites[name] or 0) + 1
	end
	return false
end

table.insert(globalConnections, {
	Disconnect = function()
		if shared.WrenchEspNewindex then shared.WrenchEspNewindex.Handler = nil end
		if noRagdoll.humanoid then noRagdollSetStates(noRagdoll.humanoid, true) end
		noRagdollDetach()
	end,
})
end

------------------------------------------------------------------------------------------------
-- Saved config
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
	for key in pairs(configDefaults) do data[key] = Config[key] end
	local ok, err = pcall(function()
		writefile(CONFIG_FILE, game:GetService("HttpService"):JSONEncode(data))
	end)
	if not ok then quietLog("[ESP] config: save failed: " .. tostring(err)) end
	return ok
end

local function configLoad()
	if not (readfile and isfile and isfile(CONFIG_FILE)) then return false end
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
	for key, value in pairs(configDefaults) do Config[key] = value end
end

configLoad()
Config.FreeCam = false
Config.ShootThroughCars = false
Config.Prone = false
Config.ProneCurl = false
Config.ProneSpin = false
Config.ProneFlat = false
Config.ProneReal = false
Config.ProneCarEmoteId = 0 -- emote désactivée : on revient à LieF, la seule animation qui s'est vue de l'extérieur en voiture (08:44)
Config.ProneCarAnim = "LieF" -- celle qui t'allongeait vraiment (testée chez toi)
Config.ProneCarAnimOn = true -- l'interrupteur était resté sur OFF dans ta config sauvegardée (rapport du 12:20)
Config.ProneCarFreeze = true
Config.ProneCarAnimId = 0
Config.ProneRealSpin = false
Config.NoTumble = false
-- Ces deux options ont bloqué le perso (marche/saut/tir) : toujours désactivées au chargement, à réactiver à la main dans le menu.
Config.NoRagdoll = false
Config.NoExitStun = false
Config.NoclipDecor = false

------------------------------------------------------------------------------------------------
-- Panel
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
local rowParent = body
local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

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
				if boxKey == "RapidFireMultiplier" then Config.RapidFireAuto = false end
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
		local cleaned = string.gsub(string.gsub(box.Text, ",", "."), "[^%d%.%-]", "")
		local value = tonumber(cleaned)
		if value and value == value then
			Config[configKey] = math.clamp(value, Config.SpeedMin, Config.SpeedMax)
		end
		box.Text = tostring(Config[configKey])
	end)
end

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
			if button.Parent then button.Text = labelText end
		end)
	end)
end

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
	button.MouseButton1Click:Connect(function() selectTab(tab) end)
	rowParent = content
end

addTab("ESP")
addToggle(1, "ESP", "Enabled")

addTab("Combat")
addToggle(1, "Aimbot", "Aimbot")
addToggle(2, "Silent aim", "SilentAim")
addToggle(3, "Silent aim cars", "SilentAimCars")
addNumberBox(4, "Silent aim FOV", "SilentAimFov")
addToggle(5, "No recoil + spread", "NoRecoil")
addToggle(6, "Instant reload", "InstantReload")
addToggle(7, "Rapid fire", "RapidFire", "RapidFireMultiplier")
addToggle(8, "Mute gun sounds", "MuteWeaponSounds")
addChoice(9, "Tracer color", "TracerColor", { "Off", "Red", "Blue", "Green", "Yellow", "Black", "White", "Pink", "Orange", "Purple", "Rainbow" })
addToggle(10, "FOV", "CustomFov", "GameFov")
addChoice(11, "Gun sound", "GunSound", { "Off", "Bubble", "Bruh", "Osu", "Vine", "Click", "Tap", "Tick", "Chime", "Ping", "Swoosh", "Buzz" })
addToggle(12, "Tirer à travers les véhicules", "ShootThroughCars")

addTab("Fast")
addToggle(1, "Crosshair", "Crosshair", "CrosshairSize")
addChoice(2, "Crosshair shape", "CrosshairShape", { "Cross", "Dot", "Circle", "Square", "X" })
addChoice(3, "Crosshair color", "CrosshairColor", { "Red", "Blue", "Green", "Yellow", "Black", "White", "Pink", "Orange", "Purple", "Rainbow" })
addToggle(4, "Free cam", "FreeCam", "FreeCamSpeed")
addToggle(5, "Anti-chute (Tumble)", "NoTumble")

addTab("Car")
addToggle(1, "Car speed", "CarSpeedEnabled")
addNumberBox(2, "Car speed value", "CarSpeed")
addToggle(3, "Car jump", "CarJump", "CarJumpPower")
addChoice(4, "Car color", "CarColor", { "Off", "Red", "Blue", "Green", "Yellow", "Black", "White", "Pink", "Orange", "Purple" })
addToggle(5, "Véhicules fantômes (te traversent)", "GhostVehicles")
addToggle(6, "Ghost seat", "ProneReal")

addTab("Config")
addButton(0, "Copy shot report", function()
	silentReport()
	return true
end)
addButton(1, "Save config", configSave)
addButton(2, "Load saved config", function()
	local ok = configLoad()
	if ok and refreshToggles then refreshToggles() end
	return ok
end)
addButton(10, "Copier rapport allongé", function()
	local car = shared.MulbaProneCar or {}
	local character = localPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local seat = humanoid and humanoid.SeatPart
	local track = car.track
	local lines = {
		("ProneReal=%s ProneRealSpin=%s ProneCarAnimOn=%s ProneCarFreeze=%s"):format(tostring(Config.ProneReal), tostring(Config.ProneRealSpin), tostring(Config.ProneCarAnimOn), tostring(Config.ProneCarFreeze)),
		("ProneCarAnim=%s AnimId=%s EmoteId=%s"):format(tostring(Config.ProneCarAnim), tostring(Config.ProneCarAnimId), tostring(Config.ProneCarEmoteId)),
		("humanoid=%s siège=%s (%s) animator=%s"):format(tostring(humanoid ~= nil), seat and seat.Name or "aucun", seat and seat.ClassName or "-", tostring(humanoid and humanoid:FindFirstChildOfClass("Animator") ~= nil)),
		("animId chargé=%s | track=%s | échec=%s | chargement en cours=%s | joue=%s"):format(tostring(car.animId), tostring(track ~= nil), tostring(car.failed ~= nil), tostring(car.loading), tostring(car.playing)),
		track and ("track : durée %.2f position %.2f vitesse %.2f joue=%s priorité=%s"):format(track.Length, track.TimePosition, track.Speed, tostring(track.IsPlaying), tostring(track.Priority)) or "track : aucun",
		"dernière erreur : " .. tostring(car.lastError),
	}
	local text = table.concat(lines, "\n")
	print("[RAPPORT ALLONGÉ]\n" .. text)
	if setclipboard then pcall(setclipboard, text) end
	return true
end)
addButton(3, "Defaults (this session)", function()
	configReset()
	if refreshToggles then refreshToggles() end
	return true
end)

selectTab(tabs[2] or tabs[1])
rowParent = body

task.spawn(function()
	for _ = 1, 3 do RunService.Heartbeat:Wait() end
	local view = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	local size = panel.AbsoluteSize
	panel.Position = UDim2.fromOffset(math.floor((view.X - size.X) / 2), math.floor((view.Y - size.Y) / 2))
end)

refreshToggles = function()
	for _, sync in ipairs(switchSyncs) do sync(true) end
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

unloadButton.MouseButton1Click:Connect(function() unload() end)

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

do
	local pressing, moved = false, false
	local pressStart, startPos
	reopen.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			pressing, moved = true, false
			pressStart = input.Position
			startPos = reopen.Position
		end
	end)
	table.insert(globalConnections, UserInputService.InputChanged:Connect(function(input)
		if not pressing then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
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
		if not pressing then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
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

do
	local dragging = false
	local dragStart, startPos
	header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = panel.Position
		end
	end)
	table.insert(globalConnections, UserInputService.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local delta = input.Position - dragStart
			panel.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end))
	table.insert(globalConnections, UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))
end

------------------------------------------------------------------------------------------------
-- Unload
------------------------------------------------------------------------------------------------

unload = function()
	carRestorePaint()
	restoreRapidFire()
	restoreReload()
	unmuteAll()
	restoreRecoil()
	NOCLIP_DECOR.active = false
	noclipDecorRestore()
	if shared.WrenchEspSilent then shared.WrenchEspSilent.Handler = nil end
	buttonGui:Destroy()
	circleGui:Destroy()
	for _, c in ipairs(globalConnections) do c:Disconnect() end
	table.clear(globalConnections)
	for player in pairs(playerConnections) do untrackPlayer(player) end
	for player in pairs(entries) do clearVisuals(player) end
	container:Destroy()
	if shared.WrenchEsp and shared.WrenchEsp.Unload == unload then shared.WrenchEsp = nil end
end

shared.WrenchEsp = {
	Config = Config,
	Unload = unload,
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
