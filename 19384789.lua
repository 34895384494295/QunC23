-- =====================================================================
--  MULBA MENU — Version complète (Main / Players / Setting + Mini Map + Player List)
--  LocalScript à placer dans StarterGui
--  MODIF : Ajout de l'option Player List dans Setting
-- =====================================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local player = Players.LocalPlayer

-- ===== Configuration =====
local MENU_NAME = "MULBA"
local FOOTER_TEXT = "discord.gg/mulbaX"
local MUSIC_ID = "rbxassetid://121182335258381"
local CONFIG_FILE = "mulba_config.json"

-- ===== SYSTÈME DE TRADUCTION =====
local TRANSLATIONS = {
	fr = {
		tabs = { main = "Main", players = "Players", setting = "Setting" },
		mainItems = {
			"Catalogue Avatar",
			"Murder Mystery",
			"Murder vs Sheriff",
			"Rivals",
			"Guild Wars",
			"À venir"
		},
		settingItems = {
			"Config",
			"Arrière-plan",
			"Mini Map",
			"Stats",
			"Langue",
			"Unload"
		},
		profileItems = {
			"Loader"
		},
		bgItems = { "Girls", "Black cat", "Par défaut" },
		configItems = { "Sauvegarder Config" },
		catalogueItems = { "Voler Tenue" },
		mmItems = { "ESP" },
		gwItems = {
			"ESP (Nom + Distance + HP)",
			"Sélectionner Cible",
			"Démarrer Glitch"
		},
		ui = {
			loading = "Chargement en cours",
			loaded = "Chargé effectué bonne session !",
			goodbye = "Au revoir Mulba, merci d'être venu, à bientôt !",
			footer = "discord.gg/mulbaX",
			counter = "1/",
			list = "Liste",
			comingSoon = "À VENIR",
			comingSoonToast = "À venir...",
			configSaved = "Config sauvegardée !",
			configError = "Erreur de sauvegarde",
			miniMapOn = "Mini Map ACTIVÉ",
			miniMapOff = "Mini Map DÉSACTIVÉ",
			statsOn = "Stats ACTIVÉ",
			statsOff = "Stats DÉSACTIVÉ",
			playerListOn = "Player List ACTIVÉ",
			playerListOff = "Player List DÉSACTIVÉ",
			background = "Fond : ",
			playerStatus = {
				waiting = "En attente",
				dead = "Mort",
				spectator = "Spectateur",
				afk = "AFK",
				inGame = "En jeu"
			}
		}
	},
	en = {
		tabs = { main = "Main", players = "Players", setting = "Settings" },
		mainItems = {
			"Avatar Catalogue",
			"Murder Mystery",
			"Murder vs Sheriff",
			"Rivals",
			"Guild Wars",
			"Coming Soon"
		},
		settingItems = {
			"Config",
			"Background",
			"Mini Map",
			"Stats",
			"Language",
			"Unload"
		},
		profileItems = {
			"Loader"
		},
		bgItems = { "Girls", "Black cat", "Default" },
		configItems = { "Save Config" },
		catalogueItems = { "Steal Outfit" },
		mmItems = { "ESP" },
		gwItems = {
			"ESP (Name + Distance + HP)",
			"Select Target",
			"Start Glitch"
		},
		ui = {
			loading = "Loading",
			loaded = "Loaded successfully!",
			goodbye = "Goodbye Mulba, thank you for visiting, see you soon!",
			footer = "discord.gg/mulbaX",
			counter = "1/",
			list = "List",
			comingSoon = "COMING SOON",
			comingSoonToast = "Coming soon...",
			configSaved = "Config saved!",
			configError = "Save error",
			miniMapOn = "Mini Map ENABLED",
			miniMapOff = "Mini Map DISABLED",
			statsOn = "Stats ENABLED",
			statsOff = "Stats DISABLED",
			playerListOn = "Player List ENABLED",
			playerListOff = "Player List DISABLED",
			background = "Background: ",
			playerStatus = {
				waiting = "Waiting",
				dead = "Dead",
				spectator = "Spectator",
				afk = "AFK",
				inGame = "In Game"
			}
		}
	}
}

local currentLang = "fr"
local function t(key)
	local keys = {}
	for k in string.gmatch(key, "[^.]+") do
		table.insert(keys, k)
	end
	local value = TRANSLATIONS[currentLang]
	for _, k in ipairs(keys) do
		value = value[k]
		if not value then return key end
	end
	return value
end

local TABS = {
	{
		name = "Main",
		items = {
			{ name = "Catalogue Avatar", comingSoon = false },
			{ name = "Murder Mystery",  comingSoon = false },
			{ name = "Murder vs Sheriff", comingSoon = false },
			{ name = "Rivals",          comingSoon = false },
			{ name = "Guild Wars",      comingSoon = false },
			{ name = "À venir",         comingSoon = true },
		},
	},
	{
		name = "Players",
		items = {},
	},
	{
		name = "Setting",
		items = {
			{ name = "Config", comingSoon = false },
			{ name = "Arrière-plan", comingSoon = false },
			{ name = "Mini Map", comingSoon = false },
			{ name = "Stats", comingSoon = false },
			{ name = "Langue", comingSoon = false },
			{ name = "Unload", comingSoon = false },
		},
	},
	{
		name = "Profile",
		items = {},
	}
}

local CATALOGUE_ITEMS = { { name = "Steal Outfit", comingSoon = false } }
local MM_ITEMS = { { name = "ESP", comingSoon = false } }
local GW_ITEMS = {
	{ name = "ESP (Nom + Distance + HP)", comingSoon = false },
	{ name = "Select Target Player", comingSoon = false },
	{ name = "Start Glitch", comingSoon = false },
}

local BG_ITEMS = {
	{ name = "Girls", comingSoon = false },
	{ name = "Black cat", comingSoon = false },
	{ name = "Par défaut", comingSoon = false },
}

local LANG_ITEMS = {
	{ name = "Français", code = "fr", comingSoon = false },
	{ name = "English", code = "en", comingSoon = false },
}

local CONFIG_ITEMS = {
	{ name = "Save Config", comingSoon = false },
}

-- Couleurs
local PURPLE = Color3.fromRGB(180, 180, 195)
local ROW = Color3.fromRGB(0, 0, 0)
local ROW_SELECTED = ROW
local HEADER_COLOR = Color3.fromRGB(0, 0, 0)
local FOOTER_COLOR = Color3.fromRGB(0, 0, 0)
local FOOTER_LINE = Color3.fromRGB(40, 14, 78)
local TEXT = Color3.new(1, 1, 1)
local SOON_COLOR = Color3.fromRGB(180, 140, 255)

local BG_TRANSPARENCY = 0.15
local ROW_TRANSPARENCY = 0.2
local CORNER = 14
local WIDTH, BANNER_H, HEADER_H, TABS_H, ROW_H, FOOTER_H = 380, 115, 40, 0, 42, 42
local HEIGHT_ROWS = 8

local IMAGE_URLS = {
	["Girls"] = "https://raw.githubusercontent.com/apkillyan-droid/teste1/main/Capture%20d'%C3%A9cran%202026-11-21%20053907.png",
	["Black cat"] = "https://raw.githubusercontent.com/apkillyan-droid/teste1/main/Capture%20d'%C3%A9cran%202026-11-21%20053759.png",
}

-- ===== GESTION DU FICHIER DE CONFIG =====
local config = {
	background = "Par défaut",
	minimap = false,
	stats = false,
	language = "fr",
	music = true,
	volume = 0.5
}

local function loadConfig()
	local ok, content = pcall(readfile, CONFIG_FILE)
	if ok and content and content ~= "" then
		local s, data = pcall(function() return game:GetService("HttpService"):JSONDecode(content) end)
		if s and type(data) == "table" then
			for k, v in pairs(data) do config[k] = v end
		end
	end
end

local function saveConfig()
	local s, content = pcall(function()
		return game:GetService("HttpService"):JSONEncode(config)
	end)
	if s then
		pcall(writefile, CONFIG_FILE, content)
		return true
	end
	return false
end

loadConfig()

local function new(class, props, children)
	local inst = Instance.new(class)
	for k, v in pairs(props) do inst[k] = v end
	for _, child in ipairs(children or {}) do child.Parent = inst end
	return inst
end

local gui = new("ScreenGui", {
	Name = "MulbaMenu",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 999,
	Parent = player:WaitForChild("PlayerGui"),
})

local itemCount = #TABS[1].items
local totalHeight = BANNER_H + HEADER_H + TABS_H + HEIGHT_ROWS * ROW_H + FOOTER_H

-- =========================================================
-- SONS
-- =========================================================
local music = Instance.new("Sound")
music.SoundId = MUSIC_ID
music.Volume = 0.5
music.Parent = SoundService

-- =========================================================
-- LOADER SUPPRIMÉ
-- =========================================================
-- Le loader en bas à droite a été supprimé, on utilise maintenant uniquement le texte intro

-- =========================================================
-- MUSIQUE
-- =========================================================
local music = Instance.new("Sound")
music.SoundId = MUSIC_ID
music.Volume = config.volume
music.Looped = true
music.Parent = SoundService
-- Musique désactivée par défaut
music:Stop()

-- Son du loader (à jouer au démarrage)
local loaderSound = Instance.new("Sound")
loaderSound.Volume = 0.5
loaderSound.Looped = false
loaderSound.Parent = SoundService

-- Charger le son depuis GitHub
task.spawn(function()
	local success, result = pcall(function()
		local url = "https://raw.githubusercontent.com/apkillyan-droid/teste1/main/mulba.mp3"
		local response
		
		if request then
			response = request({Url = url, Method = "GET"})
			if response and response.StatusCode == 200 then
				return response.Body
			end
		elseif http_request then
			response = http_request({Url = url, Method = "GET"})
			return response.Body
		elseif game.HttpGet then
			return game:HttpGet(url, true)
		end
		error("No HTTP method available")
	end)
	
	if success and result then
		local filename = "mulba_loader.mp3"
		writefile(filename, result)
		
		local assetSuccess, asset = pcall(getcustomasset, filename)
		if assetSuccess and asset then
			loaderSound.SoundId = asset
			print("Loader sound loaded successfully!")
		else
			warn("Failed to create custom asset for loader sound")
		end
	else
		warn("Failed to download loader sound:", result)
	end
end)

-- Son alternatif (pour le bouton ?)
local helpSound = Instance.new("Sound")
helpSound.Volume = 0.5
helpSound.Looped = false
helpSound.Parent = SoundService

-- Charger le son alternatif depuis GitHub
task.spawn(function()
	local success, result = pcall(function()
		local url = "https://raw.githubusercontent.com/apkillyan-droid/teste1/main/mulba%2012.mp3"
		local response
		
		if request then
			response = request({Url = url, Method = "GET"})
			if response and response.StatusCode == 200 then
				return response.Body
			end
		elseif http_request then
			response = http_request({Url = url, Method = "GET"})
			return response.Body
		elseif game.HttpGet then
			return game:HttpGet(url, true)
		end
		error("No HTTP method available")
	end)
	
	if success and result then
		local filename = "mulba_help.mp3"
		writefile(filename, result)
		
		local assetSuccess, asset = pcall(getcustomasset, filename)
		if assetSuccess and asset then
			helpSound.SoundId = asset
			print("Help sound loaded successfully!")
		else
			warn("Failed to create custom asset for help sound")
		end
	else
		warn("Failed to download help sound:", result)
	end
end)

-- Son goodbye (pour l'unload)
local goodbyeSound = Instance.new("Sound")
goodbyeSound.Volume = 0.5
goodbyeSound.Looped = false
goodbyeSound.Parent = SoundService

-- Charger le son goodbye depuis GitHub
task.spawn(function()
	local success, result = pcall(function()
		local url = "https://raw.githubusercontent.com/apkillyan-droid/teste1/main/aurevoir.mp3"
		local response
		
		if request then
			response = request({Url = url, Method = "GET"})
			if response and response.StatusCode == 200 then
				return response.Body
			end
		elseif http_request then
			response = http_request({Url = url, Method = "GET"})
			return response.Body
		elseif game.HttpGet then
			return game:HttpGet(url, true)
		end
		error("No HTTP method available")
	end)
	
	if success and result then
		local filename = "mulba_goodbye.mp3"
		writefile(filename, result)
		
		local assetSuccess, asset = pcall(getcustomasset, filename)
		if assetSuccess and asset then
			goodbyeSound.SoundId = asset
			print("Goodbye sound loaded successfully!")
		else
			warn("Failed to create custom asset for goodbye sound")
		end
	else
		warn("Failed to download goodbye sound:", result)
	end
end)

-- =========================================================
-- TEXTE ET BARRES D'INTRO (au démarrage)
-- =========================================================
-- Texte de dialogue (sans bulle, juste le texte)
local introText = new("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 0.9, 0),
	Size = UDim2.new(0.8, 0, 0, 50),
	BackgroundTransparency = 1,
	Text = "",
	Font = Enum.Font.GothamBold,
	TextSize = 20,
	TextColor3 = TEXT,
	TextXAlignment = Enum.TextXAlignment.Center,
	TextYAlignment = Enum.TextYAlignment.Center,
	TextWrapped = true,
	TextTransparency = 1,
	ZIndex = 1001,
	Parent = gui,
})

-- Container pour les barres de son
local introSoundBars = new("Frame", {
	Name = "SoundBars",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0.91, 0),
	Size = UDim2.fromOffset(80, 20),
	BackgroundTransparency = 1,
	Visible = false,
	ZIndex = 1001,
	Parent = gui,
})

-- Créer les barres de son (5 barres plus petites)
local introBars = {}
for i = 1, 5 do
	local bar = new("Frame", {
		Name = "Bar" .. i,
		Position = UDim2.new((i - 1) / 5 + 0.1, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(10, 4),
		BackgroundColor3 = Color3.fromRGB(100, 150, 255),
		BorderSizePixel = 0,
		ZIndex = 1002,
		Parent = introSoundBars,
	}, {
		new("UICorner", { CornerRadius = UDim.new(1, 0) })
	})
	introBars[i] = bar
end

local introThread = nil
local introBarsThread = nil

-- Fonction pour afficher le texte lettre par lettre
local function typewriterEffect(textLabel, fullText, delay)
	textLabel.Text = ""
	for i = 1, #fullText do
		textLabel.Text = fullText:sub(1, i)
		task.wait(delay or 0.03)
	end
end

-- Fonction pour animer les barres de son
local function animateIntroBars()
	while introSoundBars.Visible and loaderSound.IsPlaying do
		for _, bar in ipairs(introBars) do
			local randomHeight = math.random(4, 18)
			TweenService:Create(bar, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Size = UDim2.fromOffset(10, randomHeight)
			}):Play()
		end
		task.wait(0.15)
	end
	
	-- Remettre les barres à leur taille normale quand le son s'arrête
	for _, bar in ipairs(introBars) do
		TweenService:Create(bar, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.fromOffset(10, 4)
		}):Play()
	end
end

-- Fonction pour animer les barres avec le son alternatif
local function animateHelpBars()
	while introSoundBars.Visible and helpSound.IsPlaying do
		for _, bar in ipairs(introBars) do
			local randomHeight = math.random(4, 18)
			TweenService:Create(bar, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Size = UDim2.fromOffset(10, randomHeight)
			}):Play()
		end
		task.wait(0.15)
	end
	
	-- Remettre les barres à leur taille normale
	for _, bar in ipairs(introBars) do
		TweenService:Create(bar, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.fromOffset(10, 4)
		}):Play()
	end
end

-- Fonction pour afficher l'aide (son et texte alternatifs)
local function showHelp()
	-- Positionner le texte en bas
	introText.Position = UDim2.new(0.5, 0, 0.88, 0)
	introText.Text = ""
	introText.TextTransparency = 0
	
	-- Positionner les barres juste en dessous du texte
	introSoundBars.Position = UDim2.new(0.5, 0, 0.93, 0)
	introSoundBars.Visible = true
	
	-- Remettre les barres à leur opacité normale
	for _, bar in ipairs(introBars) do
		bar.BackgroundTransparency = 0
	end
	
	-- Jouer le son alternatif
	if helpSound.SoundId ~= "" then
		helpSound:Play()
	end
	
	-- Animer les barres
	local helpBarsThread = task.spawn(animateHelpBars)
	
	-- Afficher le texte lettre par lettre
	local helpMessage = "Tu croyais que j'allais pouvoir t'aider Mulba ! Y'a tout marqué, arrête de me casser les couilles"
	local helpTextThread = task.spawn(function()
		typewriterEffect(introText, helpMessage, 0.05)
	end)
	
	-- Attendre que le texte soit fini
	task.wait(helpMessage:len() * 0.05 + 0.5)
	
	-- Attendre 3 secondes supplémentaires
	task.wait(3)
	
	-- Faire disparaître le texte et les barres
	local fadeOut = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	TweenService:Create(introText, fadeOut, { TextTransparency = 1 }):Play()
	
	for _, bar in ipairs(introBars) do
		TweenService:Create(bar, fadeOut, { BackgroundTransparency = 1 }):Play()
	end
	
	task.wait(0.5)
	
	-- Cacher les éléments
	introSoundBars.Visible = false
	
	-- Arrêter le son s'il joue encore
	if helpSound.IsPlaying then
		helpSound:Stop()
	end
	
	-- Annuler les threads
	if helpTextThread then
		pcall(function() task.cancel(helpTextThread) end)
	end
	if helpBarsThread then
		pcall(function() task.cancel(helpBarsThread) end)
	end
end

-- Fonction pour unload le menu (goodbye)
local function unloadMenu()
	print("unloadMenu called!")
	
	-- Fermer le menu principal d'abord
	local fadeOut = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	
	-- Faire disparaître le main frame
	local mainTween = TweenService:Create(main, fadeOut, { BackgroundTransparency = 1 })
	mainTween:Play()
	
	-- Faire disparaître tous les éléments visibles
	for _, child in ipairs(main:GetDescendants()) do
		if child:IsA("TextLabel") or child:IsA("TextButton") then
			pcall(function()
				TweenService:Create(child, fadeOut, { TextTransparency = 1 }):Play()
			end)
		elseif child:IsA("ImageLabel") then
			pcall(function()
				TweenService:Create(child, fadeOut, { ImageTransparency = 1 }):Play()
			end)
		elseif child:IsA("Frame") then
			pcall(function()
				TweenService:Create(child, fadeOut, { BackgroundTransparency = 1 }):Play()
			end)
		end
	end
	
	-- Attendre que le menu disparaisse
	mainTween.Completed:Wait()
	
	print("Main menu hidden, starting goodbye animation")
	
	-- Cacher le menu
	main.Visible = false
	
	-- Lancer l'animation goodbye
	task.spawn(function()
		print("Goodbye animation started")
		
		-- Réinitialiser et positionner le texte en bas
		introText.Position = UDim2.new(0.5, 0, 0.88, 0)
		introText.Text = ""
		introText.TextTransparency = 0
		introText.Visible = true
		
		-- Positionner les barres juste en dessous du texte
		introSoundBars.Position = UDim2.new(0.5, 0, 0.93, 0)
		introSoundBars.Visible = true
		
		-- Remettre les barres à leur opacité normale
		for _, bar in ipairs(introBars) do
			bar.BackgroundTransparency = 0
		end
		
		-- Jouer le son goodbye
		if goodbyeSound and goodbyeSound.SoundId ~= "" then
			goodbyeSound:Play()
			print("Goodbye sound playing")
		else
			warn("Goodbye sound not loaded yet")
		end
		
		-- Animer les barres
		task.spawn(function()
			while introSoundBars.Visible do
				for _, bar in ipairs(introBars) do
					local randomHeight = math.random(4, 18)
					TweenService:Create(bar, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						Size = UDim2.fromOffset(10, randomHeight)
					}):Play()
				end
				task.wait(0.15)
				
				-- Arrêter si le son ne joue plus
				if goodbyeSound and not goodbyeSound.IsPlaying then
					break
				end
			end
		end)
		
		-- Afficher le texte lettre par lettre
		local goodbyeMessage = TRANSLATIONS[currentLang].ui.goodbye or "Au revoir Mulba, merci d'être venu, à bientôt !"
		print("Displaying goodbye message:", goodbyeMessage)
		typewriterEffect(introText, goodbyeMessage, 0.05)
		
		-- Attendre que le texte soit fini
		task.wait(goodbyeMessage:len() * 0.05 + 0.5)
		
		-- Attendre 2 secondes supplémentaires
		task.wait(2)
		
		print("Fading out goodbye animation")
		
		-- Faire disparaître le texte et les barres
		local finalFadeOut = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		TweenService:Create(introText, finalFadeOut, { TextTransparency = 1 }):Play()
		
		for _, bar in ipairs(introBars) do
			TweenService:Create(bar, finalFadeOut, { BackgroundTransparency = 1 }):Play()
		end
		
		task.wait(0.5)
		
		-- Cacher les éléments
		introSoundBars.Visible = false
		introText.Visible = false
		
		-- Arrêter le son s'il joue encore
		if goodbyeSound and goodbyeSound.IsPlaying then
			goodbyeSound:Stop()
		end
		
		print("Destroying GUI")
		
		-- Détruire le GUI complètement
		task.wait(0.5)
		gui:Destroy()
		
		print("GUI destroyed!")
	end)
end

-- =========================================================
-- MINI MAP (RADAR)
-- =========================================================
local miniMapContainer = new("Frame", {
	Name = "MiniMap",
	AnchorPoint = Vector2.new(0, 0),
	Position = UDim2.new(0, 20, 0, 20),
	Size = UDim2.fromOffset(150, 150),
	BackgroundColor3 = Color3.fromRGB(10, 10, 10),
	BackgroundTransparency = 0.3,
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 50,
	Parent = gui,
}, {
	new("UICorner", { CornerRadius = UDim.new(1, 0) }),
	new("UIStroke", { Color = PURPLE, Thickness = 2 }),
})

local localDot = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	Size = UDim2.fromOffset(6, 6),
	BackgroundColor3 = Color3.fromRGB(50, 255, 100),
	BorderSizePixel = 0,
	ZIndex = 51,
	Parent = miniMapContainer,
}, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })

local crosshair = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	Size = UDim2.fromOffset(1, 20),
	BackgroundColor3 = Color3.fromRGB(50, 255, 100),
	BackgroundTransparency = 0.5,
	BorderSizePixel = 0,
	ZIndex = 51,
	Parent = miniMapContainer,
})

local radarDots = {}
local radarEnabled = false
local radarConnection = nil
local RADAR_RANGE = 150

local function updateRadar()
	if not radarEnabled then return end
	local myChar = player.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if not myRoot then return end
	
	local cam = workspace.CurrentCamera
	if cam then
		local look = cam.CFrame.LookVector
		local angle = math.atan2(look.X, look.Z)
		crosshair.Rotation = math.deg(angle)
	end
	
	for p, dot in pairs(radarDots) do
		if not p.Parent or not p.Character then
			dot.Visible = false
			continue
		end
		local hrp = p.Character:FindFirstChild("HumanoidRootPart")
		local hum = p.Character:FindFirstChildOfClass("Humanoid")
		if not hrp or not hum or hum.Health <= 0 then
			dot.Visible = false
			continue
		end
		
		local dist = (hrp.Position - myRoot.Position).Magnitude
		if dist > RADAR_RANGE then
			dot.Visible = false
			continue
		end
		
		local relativePos = hrp.Position - myRoot.Position
		local x = relativePos.X
		local z = relativePos.Z
		
		local mapX = 0.5 + (x / RADAR_RANGE) * 0.5
		local mapY = 0.5 + (z / RADAR_RANGE) * 0.5
		
		local dx = mapX - 0.5
		local dy = mapY - 0.5
		local distFromCenter = math.sqrt(dx * dx + dy * dy)
		if distFromCenter > 0.5 then
			mapX = 0.5 + (dx / distFromCenter) * 0.49
			mapY = 0.5 + (dy / distFromCenter) * 0.49
		end
		
		dot.Position = UDim2.new(mapX, 0, mapY, 0)
		dot.Visible = true
	end
end

local function startRadar()
	if radarEnabled then return end
	radarEnabled = true
	miniMapContainer.Visible = true
	
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player and not radarDots[p] then
			local dot = new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				Size = UDim2.fromOffset(5, 5),
				BackgroundColor3 = Color3.fromRGB(255, 50, 50),
				BorderSizePixel = 0,
				ZIndex = 51,
				Parent = miniMapContainer,
			}, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
			radarDots[p] = dot
		end
	end
	
	Players.PlayerAdded:Connect(function(p)
		if radarEnabled and p ~= player and not radarDots[p] then
			local dot = new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				Size = UDim2.fromOffset(5, 5),
				BackgroundColor3 = Color3.fromRGB(255, 50, 50),
				BorderSizePixel = 0,
				ZIndex = 51,
				Parent = miniMapContainer,
			}, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
			radarDots[p] = dot
		end
	end)
	
	Players.PlayerRemoving:Connect(function(p)
		if radarDots[p] then
			radarDots[p]:Destroy()
			radarDots[p] = nil
		end
	end)
	
	radarConnection = RunService.RenderStepped:Connect(function()
		pcall(updateRadar)
	end)
	
	local onText = currentLang == "en" and "Mini Map ENABLED" or "Mini Map ACTIVÉ"
	toast(onText)
end

local function stopRadar()
	if not radarEnabled then return end
	radarEnabled = false
	miniMapContainer.Visible = false
	if radarConnection then
		radarConnection:Disconnect()
		radarConnection = nil
	end
	local offText = currentLang == "en" and "Mini Map DISABLED" or "Mini Map DÉSACTIVÉ"
	toast(offText)
end

-- =========================================================
-- PLAYER LIST (NOUVEAU)
-- =========================================================
local playerListUI = new("ScrollingFrame", {
	Name = "PlayerListUI",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -20, 0, 20),
	Size = UDim2.fromOffset(220, 300),
	BackgroundColor3 = Color3.fromRGB(10, 10, 10),
	BackgroundTransparency = 0.3,
	BorderSizePixel = 0,
	Visible = false,
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = PURPLE,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ZIndex = 50,
	Parent = gui,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 8) }),
	new("UIStroke", { Color = PURPLE, Thickness = 1, Transparency = 0.5 }),
	new("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) })
})

local playerListLayout = new("UIListLayout", {
	Padding = UDim.new(0, 6),
	SortOrder = Enum.SortOrder.LayoutOrder,
	Parent = playerListUI
})

local playerListEnabled = false
local playerListConns = {}
local playerListEntries = {}

local function startPlayerList()
	if playerListEnabled then return end
	playerListEnabled = true
	playerListUI.Visible = true
	
	-- Créer les entrées
	local function createEntry(p)
		if p == player or playerListEntries[p] then return end
		
		-- Container pour chaque joueur
		local entry = new("Frame", {
			Name = p.Name,
			Size = UDim2.new(1, 0, 0, 50),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.5,
			BorderSizePixel = 0,
			ZIndex = 51,
			Parent = playerListUI,
		}, { new("UICorner", { CornerRadius = UDim.new(0, 6) }) })
		
		-- Avatar du joueur
		local avatar = new("ImageLabel", {
			Position = UDim2.fromOffset(8, 8),
			Size = UDim2.fromOffset(34, 34),
			BackgroundColor3 = Color3.fromRGB(30, 30, 30),
			BorderSizePixel = 0,
			Image = "https://www.roblox.com/headshot-thumbnail/image?userId=" .. p.UserId .. "&width=150&height=150&format=png",
			ZIndex = 52,
			Parent = entry,
		}, { new("UICorner", { CornerRadius = UDim.new(0, 6) }) })
		
		-- Nom du joueur
		local nameLabel = new("TextLabel", {
			Position = UDim2.fromOffset(50, 6),
			Size = UDim2.new(1, -140, 0, 18),
			BackgroundTransparency = 1,
			Text = p.DisplayName,
			Font = Enum.Font.GothamBold,
			TextSize = 13,
			TextColor3 = TEXT,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 52,
			Parent = entry,
		})
		
		-- Distance
		local distLabel = new("TextLabel", {
			Position = UDim2.fromOffset(50, 26),
			Size = UDim2.new(1, -140, 0, 16),
			BackgroundTransparency = 1,
			Text = "Distance: ...",
			Font = Enum.Font.Gotham,
			TextSize = 11,
			TextColor3 = Color3.fromRGB(150, 150, 160),
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 52,
			Parent = entry,
		})
		
		-- Bouton menu "<"
		local menuButton = new("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.fromOffset(25, 35),
			BackgroundColor3 = Color3.fromRGB(30, 30, 35),
			BackgroundTransparency = 0.3,
			BorderSizePixel = 0,
			Text = "<",
			Font = Enum.Font.GothamBold,
			TextSize = 16,
			TextColor3 = PURPLE,
			ZIndex = 52,
			Parent = entry,
		}, { 
			new("UICorner", { CornerRadius = UDim.new(0, 6) })
		})
		
		-- Menu déroulant (caché par défaut)
		local dropdownMenu = new("Frame", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -8, 1, 4),
			Size = UDim2.fromOffset(100, 0),
			BackgroundColor3 = Color3.fromRGB(15, 15, 20),
			BackgroundTransparency = 0.1,
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 100,
			ClipsDescendants = true,
			Parent = entry,
		}, {
			new("UICorner", { CornerRadius = UDim.new(0, 8) }),
			new("UIStroke", { Color = PURPLE, Thickness = 2 }),
			new("UIListLayout", {
				Padding = UDim.new(0, 2),
				SortOrder = Enum.SortOrder.LayoutOrder,
			})
		})
		
		-- Options du menu
		local menuOptions = {
			{ name = "Teleport", icon = "🚀", color = Color3.fromRGB(100, 150, 255) },
			{ name = "Spectate", icon = "👁️", color = Color3.fromRGB(180, 180, 195) },
			{ name = "Ride", icon = "�", color = Color3.fromRGB(255, 200, 100) },
			{ name = "Copy Name", icon = "📋", color = Color3.fromRGB(100, 255, 100) },
		}
		
		local menuButtons = {}
		
		for i, option in ipairs(menuOptions) do
			local optionBtn = new("TextButton", {
				Size = UDim2.new(1, 0, 0, 32),
				BackgroundColor3 = Color3.fromRGB(25, 25, 30),
				BackgroundTransparency = 0.2,
				BorderSizePixel = 0,
				Text = "",
				LayoutOrder = i,
				ZIndex = 101,
				Parent = dropdownMenu,
			}, {
				new("UICorner", { CornerRadius = UDim.new(0, 6) })
			})
			
			-- Icône
			local optionIcon = new("TextLabel", {
				Position = UDim2.fromOffset(8, 0),
				Size = UDim2.fromOffset(20, 32),
				BackgroundTransparency = 1,
				Text = option.icon,
				Font = Enum.Font.Gotham,
				TextSize = 16,
				TextColor3 = option.color,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 102,
				Parent = optionBtn,
			})
			
			-- Texte
			local optionLabel = new("TextLabel", {
				Position = UDim2.fromOffset(32, 0),
				Size = UDim2.new(1, -32, 1, 0),
				BackgroundTransparency = 1,
				Text = option.name,
				Font = Enum.Font.GothamMedium,
				TextSize = 11,
				TextColor3 = TEXT,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 102,
				Parent = optionBtn,
			})
			
			-- Hover effect
			optionBtn.MouseEnter:Connect(function()
				optionBtn.BackgroundTransparency = 0
			end)
			
			optionBtn.MouseLeave:Connect(function()
				optionBtn.BackgroundTransparency = 0.2
			end)
			
			menuButtons[option.name] = optionBtn
		end
		
		-- Variables pour le spectate
		local isSpectating = false
		local spectateConnection = nil
		
		-- Actions des options
		menuButtons["Teleport"].MouseButton1Click:Connect(function()
			local targetChar = p.Character
			local myChar = player.Character
			
			if targetChar and myChar then
				local targetRoot = targetChar:FindFirstChild("HumanoidRootPart")
				local myRoot = myChar:FindFirstChild("HumanoidRootPart")
				
				if targetRoot and myRoot then
					myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 3)
					toast("TP → " .. p.DisplayName)
					dropdownMenu.Visible = false
				end
			end
		end)
		
		menuButtons["Spectate"].MouseButton1Click:Connect(function()
			if isSpectating then
				-- Arrêter le spectate
				if spectateConnection then
					spectateConnection:Disconnect()
					spectateConnection = nil
				end
				workspace.CurrentCamera.CameraSubject = player.Character and player.Character:FindFirstChild("Humanoid")
				isSpectating = false
				menuButtons["Spectate"].BackgroundColor3 = Color3.fromRGB(25, 25, 30)
				toast("SPEC OFF")
			else
				-- Démarrer le spectate
				local targetChar = p.Character
				if targetChar then
					local targetHum = targetChar:FindFirstChild("Humanoid")
					if targetHum then
						workspace.CurrentCamera.CameraSubject = targetHum
						isSpectating = true
						menuButtons["Spectate"].BackgroundColor3 = Color3.fromRGB(50, 100, 50)
						toast("SPEC → " .. p.DisplayName)
						
						-- Suivre le joueur
						spectateConnection = targetHum.Died:Connect(function()
							workspace.CurrentCamera.CameraSubject = player.Character and player.Character:FindFirstChild("Humanoid")
							isSpectating = false
							menuButtons["Spectate"].BackgroundColor3 = Color3.fromRGB(25, 25, 30)
						end)
					end
				end
			end
			dropdownMenu.Visible = false
		end)
		
		menuButtons["Copy Name"].MouseButton1Click:Connect(function()
			if setclipboard then
				setclipboard(p.Name)
				toast("Copié: " .. p.Name)
			else
				toast("Clipboard not available")
			end
			dropdownMenu.Visible = false
		end)
		
		-- Toggle menu
		menuButton.MouseButton1Click:Connect(function()
			if dropdownMenu.Visible then
				-- Fermer le menu
				TweenService:Create(dropdownMenu, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
					Size = UDim2.fromOffset(100, 0)
				}):Play()
				task.wait(0.2)
				dropdownMenu.Visible = false
			else
				-- Ouvrir le menu
				dropdownMenu.Visible = true
				TweenService:Create(dropdownMenu, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
					Size = UDim2.fromOffset(100, #menuOptions * 34 + 2)
				}):Play()
			end
		end)
		
		playerListEntries[p] = {
			frame = entry,
			nameLabel = nameLabel,
			distLabel = distLabel,
			menuButton = menuButton,
			dropdownMenu = dropdownMenu
		}
	end
	
	for _, p in ipairs(Players:GetPlayers()) do
		createEntry(p)
	end
	
	local connAdded = Players.PlayerAdded:Connect(function(p) if playerListEnabled then createEntry(p) end end)
	table.insert(playerListConns, connAdded)
	
	local connRemoved = Players.PlayerRemoving:Connect(function(p)
		if playerListEntries[p] then
			playerListEntries[p]:Destroy()
			playerListEntries[p] = nil
		end
	end)
	table.insert(playerListConns, connRemoved)
	
	-- Mise à jour
	local updateThread = task.spawn(function()
		while playerListEnabled do
			task.wait(0.5)
			local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			if not myRoot then continue end
			
			for p, data in pairs(playerListEntries) do
				if not p.Parent then
					data.frame:Destroy()
					playerListEntries[p] = nil
					continue
				end
				
				local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
				if not hrp then
					data.frame.Visible = false
					continue
				end
				
				local dist = (hrp.Position - myRoot.Position).Magnitude
				data.frame.Visible = true
				
				-- Mettre à jour la distance
				if dist < 1000 then
					data.distLabel.Text = math.floor(dist) .. "m"
					
					-- Couleur selon la distance
					if dist < 50 then
						data.distLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
					elseif dist < 150 then
						data.distLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
					else
						data.distLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
					end
				else
					data.distLabel.Text = "Très loin"
					data.distLabel.TextColor3 = Color3.fromRGB(150, 150, 160)
				end
			end
		end
	end)
	
	local onText = currentLang == "en" and "Player List ENABLED" or "Player List ACTIVÉ"
	toast(onText)
end

local function stopPlayerList()
	if not playerListEnabled then return end
	playerListEnabled = false
	playerListUI.Visible = false
	
	for _, conn in ipairs(playerListConns) do
		pcall(function() conn:Disconnect() end)
	end
	playerListConns = {}
	
	for p, data in pairs(playerListEntries) do
		if data.frame then
			data.frame:Destroy()
		end
	end
	playerListEntries = {}
	
	local offText = currentLang == "en" and "Player List DISABLED" or "Player List DÉSACTIVÉ"
	toast(offText)
end

-- =========================================================
-- STATS (FPS & PING)
-- =========================================================
local statsUI = new("Frame", {
	Name = "StatsUI",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -20, 0, 60),
	Size = UDim2.fromOffset(80, 50),
	BackgroundColor3 = Color3.fromRGB(0, 0, 0),
	BackgroundTransparency = 0.3,
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 50,
	Parent = gui,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 8) }),
	new("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingBottom = UDim.new(0, 8) })
})

-- FPS en violet
local fpsLabel = new("TextLabel", {
	Name = "FPS",
	Position = UDim2.fromOffset(0, 0),
	Size = UDim2.new(1, 0, 0, 16),
	BackgroundTransparency = 1,
	Text = "FPS: 60",
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	TextColor3 = PURPLE,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 51,
	Parent = statsUI,
})

-- Ping en blanc/gris
local pingLabel = new("TextLabel", {
	Name = "Ping",
	Position = UDim2.fromOffset(0, 18),
	Size = UDim2.new(1, 0, 0, 16),
	BackgroundTransparency = 1,
	Text = "Ping: 0ms",
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	TextColor3 = TEXT,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 51,
	Parent = statsUI,
})

local statsEnabled = false
local statsConnection = nil

local function startStats()
	if statsEnabled then return end
	statsEnabled = true
	statsUI.Visible = true
	
	-- Variables pour calculer les FPS
	local lastTime = tick()
	local frameCount = 0
	local fps = 0
	
	statsConnection = RunService.RenderStepped:Connect(function()
		-- Calcul des FPS
		frameCount = frameCount + 1
		local currentTime = tick()
		local deltaTime = currentTime - lastTime
		
		if deltaTime >= 1 then
			fps = math.floor(frameCount / deltaTime)
			frameCount = 0
			lastTime = currentTime
			
			-- Mise à jour du FPS (toujours en violet)
			fpsLabel.Text = "FPS: " .. fps
		end
		
		-- Calcul du Ping
		local ping = math.floor(player:GetNetworkPing() * 1000)
		pingLabel.Text = "Ping: " .. ping .. "ms"
	end)
	
	local onText = currentLang == "en" and "Stats ENABLED" or "Stats ACTIVÉ"
	toast(onText)
end

local function stopStats()
	if not statsEnabled then return end
	statsEnabled = false
	statsUI.Visible = false
	
	if statsConnection then
		statsConnection:Disconnect()
		statsConnection = nil
	end
	
	local offText = currentLang == "en" and "Stats DISABLED" or "Stats DÉSACTIVÉ"
	toast(offText)
end

-- =========================================================
-- MENU PRINCIPAL
-- =========================================================
local scale = new("UIScale", { Scale = 0 })
local main = new("Frame", {
	Name = "Main",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(WIDTH, totalHeight),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Visible = false,
	Parent = gui,
}, { scale })

for _, layer in ipairs({
	{ grow = 24, t = 0.93 },
	{ grow = 14, t = 0.88 },
	{ grow = 6, t = 0.8 },
}) do
	new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 4),
		Size = UDim2.new(1, layer.grow, 1, layer.grow),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = layer.t,
		BorderSizePixel = 0,
		ZIndex = 0,
		Parent = main,
	}, { new("UICorner", { CornerRadius = UDim.new(0, CORNER + layer.grow / 2) }) })
end

local backgroundFrame = new("Frame", {
	Name = "Background",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(0, 0, 0),
	BackgroundTransparency = BG_TRANSPARENCY,
	BorderSizePixel = 0,
	ZIndex = 1,
	Parent = main,
}, { new("UICorner", { CornerRadius = UDim.new(0, CORNER) }) })

-- Zone de fond noir sous les boutons (pas transparente)
new("Frame", {
	Name = "ContentBackground",
	Position = UDim2.fromOffset(0, BANNER_H + HEADER_H + TABS_H),
	Size = UDim2.new(1, 0, 0, HEIGHT_ROWS * ROW_H),
	BackgroundColor3 = Color3.fromRGB(0, 0, 0),
	BackgroundTransparency = BG_TRANSPARENCY,
	BorderSizePixel = 0,
	ZIndex = 1,
	Parent = main,
})

-- ===== Bannière =====
local banner = new("Frame", {
	Name = "Banner",
	Size = UDim2.new(1, 0, 0, BANNER_H + CORNER),
	BackgroundColor3 = Color3.new(1, 1, 1),
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 2,
	Parent = main,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, CORNER) }),
	new("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 8, 34)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(5, 3, 10)),
		}),
	}),
})

local rng = Random.new(1313)
for _ = 1, 45 do
	local size = rng:NextInteger(1, 3)
	new("Frame", {
		Size = UDim2.fromOffset(size, size),
		Position = UDim2.fromScale(rng:NextNumber(0, 1), rng:NextNumber(0, 1)),
		BackgroundColor3 = Color3.fromRGB(190, 140, 255),
		BackgroundTransparency = rng:NextNumber(0.75, 0.95),
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = banner,
	}, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
end

new("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.new(0, 0, 0),
	BorderSizePixel = 0,
	ZIndex = 3,
	Parent = banner,
}, {
	new("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.55, 1),
			NumberSequenceKeypoint.new(0.8, 0.35),
			NumberSequenceKeypoint.new(1, 0),
		}),
	}),
})

local titleShadow = new("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 3, 0, BANNER_H / 2 + 3),
	Size = UDim2.new(1, 0, 0, BANNER_H),
	BackgroundTransparency = 1,
	Text = MENU_NAME,
	Font = Enum.Font.Creepster,
	TextSize = 56,
	TextColor3 = Color3.fromRGB(95, 40, 180),
	ZIndex = 4,
	Parent = banner,
})

local titleMain = new("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0, BANNER_H / 2),
	Size = UDim2.new(1, 0, 0, BANNER_H),
	BackgroundTransparency = 1,
	Text = MENU_NAME,
	Font = Enum.Font.Creepster,
	TextSize = 56,
	TextColor3 = TEXT,
	ZIndex = 5,
	Parent = banner,
}, {
	new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1.5, Transparency = 0.3 }),
})

-- ===== Paramètres Image =====
local paramBannerImage = nil
local paramImageAssets = {}

local function ParamLoadImage(name)
	if paramImageAssets[name] then return paramImageAssets[name] end
	local url = IMAGE_URLS[name]
	if not url then return nil end
	
	local ok, body = pcall(function()
		if request then
			local r = request({Url = url, Method = "GET"})
			if r and r.StatusCode == 200 then return r.Body end
			error("http "..tostring(r and r.StatusCode))
		elseif http_request then
			return http_request({Url = url, Method = "GET"}).Body
		elseif game.HttpGet then
			return game:HttpGet(url, true)
		end
		error("no http")
	end)
	if not ok then return nil end
	
	local filename = "mulba_banner_" .. name:gsub("%s+", "_") .. ".png"
	pcall(writefile, filename, body)
	local ok2, a = pcall(getcustomasset, filename)
	if ok2 and a then
		paramImageAssets[name] = a
		return a
	end
	return nil
end

local function ApplyBannerImageDirect(name)
	if name == "Par défaut" then
		RestoreBannerText()
		return
	end
	
	local asset = ParamLoadImage(name)
	if not asset then return end

	if not paramBannerImage then
		paramBannerImage = new("ImageLabel", {
			Name = "ParamBannerImage",
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0, 0),
			BackgroundTransparency = 1,
			ImageTransparency = 0,
			ScaleType = Enum.ScaleType.Crop,
			Image = asset,
			ZIndex = 6,
			Parent = banner,
		})
		new("UICorner", { CornerRadius = UDim.new(0, CORNER) }).Parent = paramBannerImage
	else
		paramBannerImage.Image = asset
		paramBannerImage.Visible = true
	end
	titleShadow.Visible = false
	titleMain.Visible = false
end

local function RestoreBannerText()
	if paramBannerImage then paramBannerImage.Visible = false end
	titleShadow.Visible = true
	titleMain.Visible = true
end

if config.background and config.background ~= "Par défaut" then
	ApplyBannerImageDirect(config.background)
end

-- Activation auto des options sauvegardées
if config.minimap then startRadar() end
if config.playerlist then startPlayerList() end
if config.stats then startStats() end

task.spawn(function()
	while true do
		task.wait(0.25)
		if paramBannerImage and paramBannerImage.Visible then
			if paramBannerImage.Image == "" or paramBannerImage.Image == nil then
				local currentAsset = nil
				for _, a in pairs(paramImageAssets) do currentAsset = a; break end
				if currentAsset then paramBannerImage.Image = currentAsset end
			end
		end
	end
end)

-- ===== Barre de titre =====
local header = new("Frame", {
	Position = UDim2.fromOffset(0, BANNER_H),
	Size = UDim2.new(1, 0, 0, HEADER_H),
	BackgroundColor3 = HEADER_COLOR,
	BorderSizePixel = 0,
	ZIndex = 2,
	Parent = main,
})

local tabButtonsContainer = new("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	ZIndex = 3,
	Parent = header,
}, {
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 10),
	})
})

local headerTabs = {}
for _, tabData in ipairs(TABS) do
	local btn = new("TextButton", {
		Name = tabData.name,
		Size = UDim2.fromOffset(80, 30),
		BackgroundTransparency = 1,
		Text = tabData.name,
		Font = Enum.Font.GothamBold,
		TextSize = 16,
		TextColor3 = TEXT,
		TextTransparency = 0.5,
		ZIndex = 4,
		Parent = tabButtonsContainer,
	})
	headerTabs[tabData.name] = { btn = btn }
end

-- ===== Rows =====
local listTop = BANNER_H + HEADER_H + TABS_H
local rows = {}
local catalogueRows = {}
local mmRows = {}
local gwRows = {}
local paramRows = {}
local bgRows = {}
local configRows = {}
local playerListContainer = nil
local bgContainer = nil
local configContainer = nil
local settingButtons = {}

for i = 1, itemCount do
	local item = TABS[1].items[i]
	local row = new("TextButton", {
		Position = UDim2.fromOffset(0, listTop + (i - 1) * ROW_H),
		Size = UDim2.new(1, 0, 0, ROW_H),
		BackgroundColor3 = ROW,
		BackgroundTransparency = ROW_TRANSPARENCY,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 2,
		Parent = main,
	})
	local bar = new("Frame", {
		Size = UDim2.new(0, 3, 1, 0),
		BackgroundColor3 = PURPLE,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 3,
		Parent = row,
	})
	local label = new("TextLabel", {
		Position = UDim2.fromOffset(18, 0),
		Size = UDim2.new(1, -100, 1, 0),
		BackgroundTransparency = 1,
		Text = item.name,
		Font = Enum.Font.GothamMedium,
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = item.comingSoon and Color3.fromRGB(150, 150, 160) or TEXT,
		ZIndex = 3,
		Parent = row,
	})
	local arrow = new("TextLabel", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(16, 16),
		BackgroundTransparency = 1,
		Text = "<",
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextColor3 = item.comingSoon and Color3.fromRGB(120, 120, 130) or TEXT,
		ZIndex = 3,
		Parent = row,
	})
	local badge
	if item.comingSoon then
		badge = new("TextLabel", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -40, 0.5, 0),
			Size = UDim2.fromOffset(64, 18),
			BackgroundColor3 = Color3.fromRGB(30, 14, 50),
			BorderSizePixel = 0,
			Text = "À VENIR",
			Font = Enum.Font.GothamBold,
			TextSize = 9,
			TextColor3 = SOON_COLOR,
			ZIndex = 3,
			Parent = row,
		}, { new("UICorner", { CornerRadius = UDim.new(0, 6) }) })
	end
	rows[i] = { frame = row, bar = bar, label = label, arrow = arrow, badge = badge, item = item }
end

local function buildSubRows(items, store)
	for i = 1, #items do
		local item = items[i]
		local row = new("TextButton", {
			Position = UDim2.fromOffset(0, listTop + (i - 1) * ROW_H),
			Size = UDim2.new(1, 0, 0, ROW_H),
			BackgroundColor3 = ROW,
			BackgroundTransparency = ROW_TRANSPARENCY,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 2,
			Visible = false,
			Parent = main,
		})
		local bar = new("Frame", {
			Size = UDim2.new(0, 3, 1, 0),
			BackgroundColor3 = PURPLE,
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 3,
			Parent = row,
		})
		local label = new("TextLabel", {
			Position = UDim2.fromOffset(18, 0),
			Size = UDim2.new(1, -100, 1, 0),
			BackgroundTransparency = 1,
			Text = item.name,
			Font = Enum.Font.GothamMedium,
			TextSize = 15,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = TEXT,
			ZIndex = 3,
			Parent = row,
		})
		local arrow = new("TextLabel", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -12, 0.5, 0),
			Size = UDim2.fromOffset(16, 16),
			BackgroundTransparency = 1,
			Text = "<",
			Font = Enum.Font.GothamBold,
			TextSize = 14,
			TextColor3 = TEXT,
			ZIndex = 3,
			Parent = row,
		})
		store[i] = { frame = row, bar = bar, label = label, arrow = arrow, item = item }
	end
end

buildSubRows(CATALOGUE_ITEMS, catalogueRows)
buildSubRows(MM_ITEMS, mmRows)
buildSubRows(GW_ITEMS, gwRows)
buildSubRows(BG_ITEMS, bgRows)
buildSubRows(CONFIG_ITEMS, configRows)

local profileButtons = {}

-- =========================================================
-- LISTE DES JOUEURS (PLAYERS - ONGLET)
-- =========================================================
playerListContainer = new("ScrollingFrame", {
	Name = "PlayerList",
	Position = UDim2.fromOffset(0, listTop),
	Size = UDim2.new(1, 0, 0, HEIGHT_ROWS * ROW_H),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	ScrollBarThickness = 0,
	ScrollBarImageColor3 = PURPLE,
	Visible = false,
	ZIndex = 2,
	Parent = main,
}, {
	new("UIListLayout", {
		Padding = UDim.new(0, 2),
		SortOrder = Enum.SortOrder.LayoutOrder
	})
})

local function getPlayerStatus(p)
	local waiting = currentLang == "en" and "Waiting" or "En attente"
	local dead = currentLang == "en" and "Dead" or "Mort"
	local spectator = currentLang == "en" and "Spectator" or "Spectateur"
	local afk = "AFK"
	local inGame = currentLang == "en" and "In Game" or "En jeu"
	
	if not p or not p.Character then return waiting end
	local hum = p.Character:FindFirstChildOfClass("Humanoid")
	if not hum then return waiting end
	if hum.Health <= 0 then return dead end
	if p == player then return inGame end
	if hum.SeatPart then
		local seat = hum.SeatPart
		if seat:IsA("VehicleSeat") and seat.Name:lower():find("spect") then return spectator end
	end
	local hrp = p.Character:FindFirstChild("HumanoidRootPart")
	if hrp then
		local currentPos = hrp.Position
		if not p:GetAttribute("LastPos") then
			p:SetAttribute("LastPos", currentPos)
			p:SetAttribute("LastMoveTime", tick())
		else
			local lastPos = p:GetAttribute("LastPos")
			local lastTime = p:GetAttribute("LastMoveTime")
			if (currentPos - lastPos).Magnitude > 2 then
				p:SetAttribute("LastPos", currentPos)
				p:SetAttribute("LastMoveTime", tick())
			else
				if tick() - lastTime > 30 then return afk end
			end
		end
	end
	return inGame
end

local function refreshPlayerList()
	-- Variable pour tracker le menu actuellement ouvert
	local currentOpenDropdown = nil
	
	for _, child in ipairs(playerListContainer:GetChildren()) do
		if child:IsA("TextButton") or child:IsA("Frame") then child:Destroy() end
	end
	local allPlayers = Players:GetPlayers()
	table.sort(allPlayers, function(a, b) return a.Name < b.Name end)
	local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	for i, p in ipairs(allPlayers) do
		if p == player then continue end
		local row = new("Frame", {
			Name = p.Name,
			Size = UDim2.new(1, 0, 0, ROW_H),
			BackgroundColor3 = ROW,
			BackgroundTransparency = ROW_TRANSPARENCY,
			BorderSizePixel = 0,
			LayoutOrder = i,
			ZIndex = 2,
			Parent = playerListContainer,
		})
		
		local avatar = new("ImageLabel", {
			Position = UDim2.fromOffset(12, 6),
			Size = UDim2.fromOffset(30, 30),
			BackgroundColor3 = Color3.fromRGB(30, 30, 30),
			BorderSizePixel = 0,
			Image = "https://www.roblox.com/headshot-thumbnail/image?userId=" .. p.UserId .. "&width=150&height=150&format=png",
			ZIndex = 3,
			Parent = row,
		}, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
		
		local nameLabel = new("TextLabel", {
			Position = UDim2.fromOffset(52, 4),
			Size = UDim2.new(1, -100, 0, 16),
			BackgroundTransparency = 1,
			Text = p.DisplayName,
			Font = Enum.Font.GothamBold,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = TEXT,
			ZIndex = 3,
			Parent = row,
		})
		
		local statusLabel = new("TextLabel", {
			Position = UDim2.fromOffset(52, 21),
			Size = UDim2.new(1, -80, 0, 14),
			BackgroundTransparency = 1,
			Text = "En jeu",
			Font = Enum.Font.Gotham,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = Color3.fromRGB(180, 180, 195),
			ZIndex = 3,
			Parent = row,
		})
		
		local distLabel = new("TextLabel", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -35, 0.5, 0),
			Size = UDim2.new(0, 40, 1, 0),
			BackgroundTransparency = 1,
			Text = "",
			Font = Enum.Font.Gotham,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Right,
			TextColor3 = Color3.fromRGB(180, 180, 195),
			ZIndex = 3,
			Parent = row,
		})
		
		-- Bouton menu "<"
		local menuButton = new("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.fromOffset(22, 32),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "<",
			Font = Enum.Font.GothamBold,
			TextSize = 14,
			TextColor3 = PURPLE,
			ZIndex = 10,
			AutoButtonColor = false,
			Parent = row,
		})
		
		-- Menu déroulant (intégré dans la liste, caché par défaut)
		local dropdownMenu = new("Frame", {
			Name = "Dropdown_" .. p.Name,
			Size = UDim2.new(1, 0, 0, 0),
			BackgroundColor3 = ROW,
			BackgroundTransparency = ROW_TRANSPARENCY,
			BorderSizePixel = 0,
			Visible = false,
			ClipsDescendants = true,
			LayoutOrder = i + 0.5,
			ZIndex = 3,
			Parent = playerListContainer,
		}, {
			new("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
			new("UIListLayout", {
				Padding = UDim.new(0, 2),
				SortOrder = Enum.SortOrder.LayoutOrder,
			})
		})
		
		-- Options du menu
		local menuOptions = {
			{ name = "Teleport" },
			{ name = "Spectate" },
			{ name = "Ride" },
			{ name = "Copy Name" },
		}
		
		local menuButtons = {}
		
		for j, option in ipairs(menuOptions) do
			local optionBtn = new("TextButton", {
				Size = UDim2.new(1, 0, 0, 28),
				BackgroundColor3 = ROW,
				BackgroundTransparency = ROW_TRANSPARENCY + 0.1,
				BorderSizePixel = 0,
				Text = option.name,
				Font = Enum.Font.GothamMedium,
				TextSize = 13,
				TextColor3 = TEXT,
				TextXAlignment = Enum.TextXAlignment.Left,
				AutoButtonColor = false,
				LayoutOrder = j,
				ZIndex = 4,
				Parent = dropdownMenu,
			}, {
				new("UIPadding", { PaddingLeft = UDim.new(0, 12) })
			})
			
			-- Hover effect
			optionBtn.MouseEnter:Connect(function()
				optionBtn.BackgroundTransparency = ROW_TRANSPARENCY - 0.1
			end)
			
			optionBtn.MouseLeave:Connect(function()
				optionBtn.BackgroundTransparency = ROW_TRANSPARENCY + 0.1
			end)
			
			menuButtons[option.name] = optionBtn
		end
		
		-- Variables pour le spectate
		local isSpectating = false
		local spectateConnection = nil
		
		-- Variables pour le ride
		local isRiding = false
		local rideLoop = nil
		local rideWeld = nil
		
		-- Actions des options
		menuButtons["Teleport"].MouseButton1Click:Connect(function()
			local targetChar = p.Character
			local myChar = player.Character
			
			if targetChar and myChar then
				local targetRoot = targetChar:FindFirstChild("HumanoidRootPart")
				local myRoot = myChar:FindFirstChild("HumanoidRootPart")
				
				if targetRoot and myRoot then
					myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 3)
					toast("TP → " .. p.DisplayName)
					dropdownMenu.Visible = false
					dropdownMenu.Size = UDim2.new(1, 0, 0, 0)
				end
			end
		end)
		
		menuButtons["Spectate"].MouseButton1Click:Connect(function()
			if isSpectating then
				if spectateConnection then
					spectateConnection:Disconnect()
					spectateConnection = nil
				end
				workspace.CurrentCamera.CameraSubject = player.Character and player.Character:FindFirstChild("Humanoid")
				isSpectating = false
				toast("SPEC OFF")
			else
				local targetChar = p.Character
				if targetChar then
					local targetHum = targetChar:FindFirstChild("Humanoid")
					if targetHum then
						workspace.CurrentCamera.CameraSubject = targetHum
						isSpectating = true
						toast("SPEC → " .. p.DisplayName)
						
						spectateConnection = targetHum.Died:Connect(function()
							workspace.CurrentCamera.CameraSubject = player.Character and player.Character:FindFirstChild("Humanoid")
							isSpectating = false
						end)
					end
				end
			end
			dropdownMenu.Visible = false
			dropdownMenu.Size = UDim2.new(1, 0, 0, 0)
		end)
		
		menuButtons["Copy Name"].MouseButton1Click:Connect(function()
			if setclipboard then
				setclipboard(p.Name)
				toast("Copié: " .. p.Name)
			else
				toast("Clipboard non disponible")
			end
			dropdownMenu.Visible = false
			dropdownMenu.Size = UDim2.new(1, 0, 0, 0)
		end)
		
		menuButtons["Ride"].MouseButton1Click:Connect(function()
			if isRiding then
				-- Arrêter le ride
				if rideLoop then
					rideLoop:Disconnect()
					rideLoop = nil
				end
				if rideWeld then
					rideWeld:Destroy()
					rideWeld = nil
				end
				isRiding = false
				
				-- Remettre le personnage au sol
				local myChar = player.Character
				if myChar then
					local myRoot = myChar:FindFirstChild("HumanoidRootPart")
					if myRoot then
						myRoot.Anchored = false
					end
				end
				
				toast("RIDE OFF")
			else
				-- Démarrer le ride
				local targetChar = p.Character
				local myChar = player.Character
				
				if targetChar and myChar then
					local targetRoot = targetChar:FindFirstChild("HumanoidRootPart")
					local myRoot = myChar:FindFirstChild("HumanoidRootPart")
					local myHum = myChar:FindFirstChild("Humanoid")
					
					if targetRoot and myRoot and myHum then
						isRiding = true
						toast("RIDE → " .. p.DisplayName)
						
						-- Jouer l'emote
						pcall(function()
							local emoteId = "rbxassetid://86052354840008"
							myHum:PlayEmote(emoteId)
						end)
						
						-- TP sur le joueur
						myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 2, 0)
						
						-- Loop pour rester sur les épaules
						rideLoop = RunService.Heartbeat:Connect(function()
							pcall(function()
								if not targetChar or not targetChar.Parent or not myChar or not myChar.Parent then
									if rideLoop then
										rideLoop:Disconnect()
									end
									if rideWeld then
										rideWeld:Destroy()
									end
									isRiding = false
									return
								end
								
								local tRoot = targetChar:FindFirstChild("HumanoidRootPart")
								local mRoot = myChar:FindFirstChild("HumanoidRootPart")
								
								if tRoot and mRoot then
									-- Positionner sur les épaules (2 studs au-dessus)
									mRoot.CFrame = tRoot.CFrame * CFrame.new(0, 2, 0)
									mRoot.Velocity = Vector3.new(0, 0, 0)
								end
							end)
						end)
					end
				end
			end
			dropdownMenu.Visible = false
			dropdownMenu.Size = UDim2.new(1, 0, 0, 0)
		end)
		
		-- Toggle menu
		menuButton.MouseButton1Click:Connect(function()
			-- Fermer l'ancien menu si un autre est ouvert
			if currentOpenDropdown and currentOpenDropdown ~= dropdownMenu and currentOpenDropdown.Visible then
				TweenService:Create(currentOpenDropdown, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
					Size = UDim2.new(1, 0, 0, 0)
				}):Play()
				task.wait(0.2)
				currentOpenDropdown.Visible = false
			end
			
			if dropdownMenu.Visible then
				-- Fermer avec animation
				TweenService:Create(dropdownMenu, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
					Size = UDim2.new(1, 0, 0, 0)
				}):Play()
				task.wait(0.25)
				dropdownMenu.Visible = false
				currentOpenDropdown = nil
			else
				-- Ouvrir avec animation - calcul de la hauteur totale
				local totalHeight = (#menuOptions * 28) + (#menuOptions - 1) * 2 + 8
				dropdownMenu.Visible = true
				currentOpenDropdown = dropdownMenu
				TweenService:Create(dropdownMenu, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
					Size = UDim2.new(1, 0, 0, totalHeight)
				}):Play()
			end
		end)
		
		task.spawn(function()
			while row.Parent do
				task.wait(0.5)
				if p.Character and p.Character:FindFirstChild("HumanoidRootPart") and myRoot then
					local dist = (p.Character.HumanoidRootPart.Position - myRoot.Position).Magnitude
					distLabel.Text = math.floor(dist) .. "m"
				else
					distLabel.Text = "N/A"
				end
				local status = getPlayerStatus(p)
				statusLabel.Text = status
				
				local inGameText = currentLang == "en" and "In Game" or "En jeu"
				local afkText = "AFK"
				local spectatorText = currentLang == "en" and "Spectator" or "Spectateur"
				local deadText = currentLang == "en" and "Dead" or "Mort"
				
				if status == inGameText then
					statusLabel.TextColor3 = Color3.fromRGB(50, 255, 100)
				elseif status == afkText then
					statusLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
				elseif status == spectatorText then
					statusLabel.TextColor3 = Color3.fromRGB(100, 150, 255)
				elseif status == deadText then
					statusLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
				else
					statusLabel.TextColor3 = Color3.fromRGB(180, 180, 195)
				end
			end
		end)
	end
	playerListContainer.CanvasSize = UDim2.new(0, 0, 0, #allPlayers * (ROW_H + 2))
end

-- =========================================================
-- SETTING : BOUTONS
-- =========================================================
for i, item in ipairs(TABS[3].items) do
	local row = new("TextButton", {
		Position = UDim2.fromOffset(0, listTop + (i - 1) * ROW_H),
		Size = UDim2.new(1, 0, 0, ROW_H),
		BackgroundColor3 = ROW,
		BackgroundTransparency = ROW_TRANSPARENCY,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 2,
		Visible = false,
		Parent = main,
	})
	local label = new("TextLabel", {
		Position = UDim2.fromOffset(18, 0),
		Size = UDim2.new(1, -100, 1, 0),
		BackgroundTransparency = 1,
		Text = item.name,
		Font = Enum.Font.GothamMedium,
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = TEXT,
		ZIndex = 3,
		Parent = row,
	})
	local arrow = new("TextLabel", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(16, 16),
		BackgroundTransparency = 1,
		Text = "<",
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextColor3 = TEXT,
		ZIndex = 3,
		Parent = row,
	})
	settingButtons[i] = row
end

-- Debug: Vérifier combien de boutons Setting ont été créés
print("Number of setting buttons created:", #settingButtons)
for i = 1, #settingButtons do
	print("Setting button " .. i .. ":", settingButtons[i].Name, TABS[3].items[i].name)
end

-- Containers pour le Setting
bgContainer = new("Frame", {
	Name = "BGList",
	Position = UDim2.fromOffset(0, listTop),
	Size = UDim2.new(1, 0, 0, HEIGHT_ROWS * ROW_H),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 2,
	Parent = main,
}, {
	new("UIListLayout", {
		Padding = UDim.new(0, 2),
		SortOrder = Enum.SortOrder.LayoutOrder
	})
})

configContainer = new("Frame", {
	Name = "ConfigList",
	Position = UDim2.fromOffset(0, listTop),
	Size = UDim2.new(1, 0, 0, HEIGHT_ROWS * ROW_H),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 2,
	Parent = main,
}, {
	new("UIListLayout", {
		Padding = UDim.new(0, 2),
		SortOrder = Enum.SortOrder.LayoutOrder
	})
})

local langContainer = new("Frame", {
	Name = "LangList",
	Position = UDim2.fromOffset(0, listTop),
	Size = UDim2.new(1, 0, 0, HEIGHT_ROWS * ROW_H),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 2,
	Parent = main,
}, {
	new("UIListLayout", {
		Padding = UDim.new(0, 2),
		SortOrder = Enum.SortOrder.LayoutOrder
	})
})

local function updateAllTranslations()
	-- Update Main tab items
	for i, r in ipairs(rows) do
		if r and r.label and TRANSLATIONS[currentLang] and TRANSLATIONS[currentLang].mainItems then
			r.label.Text = TRANSLATIONS[currentLang].mainItems[i] or r.label.Text
		end
		if r and r.badge and TRANSLATIONS[currentLang] and TRANSLATIONS[currentLang].ui then
			r.badge.Text = TRANSLATIONS[currentLang].ui.comingSoon or "À VENIR"
		end
	end
	
	-- Update Setting tab items
	for i, btn in ipairs(settingButtons) do
		if btn then
			local label = btn:FindFirstChild("TextLabel")
			if label and TRANSLATIONS[currentLang] and TRANSLATIONS[currentLang].settingItems then
				label.Text = TRANSLATIONS[currentLang].settingItems[i] or label.Text
			end
		end
	end
	
	-- Update header tabs
	if headerTabs and TRANSLATIONS[currentLang] and TRANSLATIONS[currentLang].tabs then
		for name, tab in pairs(headerTabs) do
			if tab and tab.btn then
				if name == "Main" then
					tab.btn.Text = TRANSLATIONS[currentLang].tabs.main or "Main"
				elseif name == "Players" then
					tab.btn.Text = TRANSLATIONS[currentLang].tabs.players or "Players"
				elseif name == "Setting" then
					tab.btn.Text = TRANSLATIONS[currentLang].tabs.setting or "Setting"
				end
			end
		end
	end
	
	-- Update catalogue items
	if catalogueRows and TRANSLATIONS[currentLang] and TRANSLATIONS[currentLang].catalogueItems then
		for i, r in ipairs(catalogueRows) do
			if r and r.label then
				r.label.Text = TRANSLATIONS[currentLang].catalogueItems[i] or r.label.Text
			end
		end
	end
	
	-- Update MM items
	if mmRows and TRANSLATIONS[currentLang] and TRANSLATIONS[currentLang].mmItems then
		for i, r in ipairs(mmRows) do
			if r and r.label then
				r.label.Text = TRANSLATIONS[currentLang].mmItems[i] or r.label.Text
			end
		end
	end
	
	-- Update GW items
	if gwRows and TRANSLATIONS[currentLang] and TRANSLATIONS[currentLang].gwItems then
		for i, r in ipairs(gwRows) do
			if r and r.label then
				r.label.Text = TRANSLATIONS[currentLang].gwItems[i] or r.label.Text
			end
		end
	end
	
	-- Update TABS structure
	if TABS and TRANSLATIONS[currentLang] and TRANSLATIONS[currentLang].tabs then
		TABS[1].name = TRANSLATIONS[currentLang].tabs.main or "Main"
		TABS[2].name = TRANSLATIONS[currentLang].tabs.players or "Players"
		TABS[3].name = TRANSLATIONS[currentLang].tabs.setting or "Setting"
	end
	
	if TABS and TRANSLATIONS[currentLang] and TRANSLATIONS[currentLang].mainItems then
		for i = 1, #TABS[1].items do
			TABS[1].items[i].name = TRANSLATIONS[currentLang].mainItems[i] or TABS[1].items[i].name
		end
	end
	
	if TABS and TRANSLATIONS[currentLang] and TRANSLATIONS[currentLang].settingItems then
		for i = 1, #TABS[3].items do
			TABS[3].items[i].name = TRANSLATIONS[currentLang].settingItems[i] or TABS[3].items[i].name
		end
	end
	
	-- Refresh lists
	pcall(refreshBGList)
	pcall(refreshConfigList)
	pcall(refreshLangList)
	
	-- Update tag placeholder
	if tagInput then
		tagInput.PlaceholderText = currentLang == "en" and "Your tag..." or "Votre tag..."
	end
	
	-- Update profile status text
	if profileStatus then
		profileStatus.Text = currentLang == "en" and "Connected" or "Connecté"
	end
end

local function refreshBGList()
	for _, child in ipairs(bgContainer:GetChildren()) do
		if child:IsA("TextButton") then child:Destroy() end
	end
	for i, item in ipairs(BG_ITEMS) do
		local displayName = item.name
		if currentLang == "en" and TRANSLATIONS.en.bgItems[i] then
			displayName = TRANSLATIONS.en.bgItems[i]
		end
		
		local row = new("TextButton", {
			Size = UDim2.new(1, 0, 0, ROW_H),
			BackgroundColor3 = ROW,
			BackgroundTransparency = ROW_TRANSPARENCY,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			LayoutOrder = i,
			ZIndex = 2,
			Parent = bgContainer,
		})
		local label = new("TextLabel", {
			Position = UDim2.fromOffset(18, 0),
			Size = UDim2.new(1, -100, 1, 0),
			BackgroundTransparency = 1,
			Text = displayName,
			Font = Enum.Font.GothamMedium,
			TextSize = 15,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = TEXT,
			ZIndex = 3,
			Parent = row,
		})
		local arrow = new("TextLabel", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -12, 0.5, 0),
			Size = UDim2.fromOffset(16, 16),
			BackgroundTransparency = 1,
			Text = "<",
			Font = Enum.Font.GothamBold,
			TextSize = 14,
			TextColor3 = TEXT,
			ZIndex = 3,
			Parent = row,
		})
		row.MouseButton1Click:Connect(function()
			config.background = item.name
			ApplyBannerImageDirect(item.name)
			local bgText = currentLang == "en" and "Background: " or "Fond : "
			toast(bgText .. displayName)
		end)
	end
end

local function refreshConfigList()
	for _, child in ipairs(configContainer:GetChildren()) do
		if child:IsA("TextButton") then child:Destroy() end
	end
	for i, item in ipairs(CONFIG_ITEMS) do
		local displayName = currentLang == "en" and TRANSLATIONS.en.configItems[i] or TRANSLATIONS.fr.configItems[i]
		
		local row = new("TextButton", {
			Size = UDim2.new(1, 0, 0, ROW_H),
			BackgroundColor3 = ROW,
			BackgroundTransparency = ROW_TRANSPARENCY,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			LayoutOrder = i,
			ZIndex = 2,
			Parent = configContainer,
		})
		local label = new("TextLabel", {
			Position = UDim2.fromOffset(18, 0),
			Size = UDim2.new(1, -100, 1, 0),
			BackgroundTransparency = 1,
			Text = displayName,
			Font = Enum.Font.GothamMedium,
			TextSize = 15,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = TEXT,
			ZIndex = 3,
			Parent = row,
		})
		local arrow = new("TextLabel", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -12, 0.5, 0),
			Size = UDim2.fromOffset(16, 16),
			BackgroundTransparency = 1,
			Text = "<",
			Font = Enum.Font.GothamBold,
			TextSize = 14,
			TextColor3 = TEXT,
			ZIndex = 3,
			Parent = row,
		})
		row.MouseButton1Click:Connect(function()
			if item.name == "Save Config" then
				config.minimap = radarEnabled
				config.stats = statsEnabled
				config.language = currentLang
				config.music = music.IsPlaying
				config.volume = music.Volume
				local savedText = currentLang == "en" and "Config saved!" or "Config sauvegardée !"
				local errorText = currentLang == "en" and "Save error" or "Erreur de sauvegarde"
				if saveConfig() then
					toast(savedText)
				else
					toast(errorText)
				end
			end
		end)
	end
end

local function refreshLangList()
	for _, child in ipairs(langContainer:GetChildren()) do
		if child:IsA("TextButton") then child:Destroy() end
	end
	for i, item in ipairs(LANG_ITEMS) do
		local row = new("TextButton", {
			Size = UDim2.new(1, 0, 0, ROW_H),
			BackgroundColor3 = ROW,
			BackgroundTransparency = ROW_TRANSPARENCY,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			LayoutOrder = i,
			ZIndex = 2,
			Parent = langContainer,
		})
		
		-- Checkmark pour la langue active
		local checkmark = new("TextLabel", {
			Position = UDim2.fromOffset(18, 0),
			Size = UDim2.fromOffset(20, ROW_H),
			BackgroundTransparency = 1,
			Text = (currentLang == item.code) and "✓" or "",
			Font = Enum.Font.GothamBold,
			TextSize = 16,
			TextColor3 = Color3.fromRGB(50, 255, 100),
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 3,
			Parent = row,
		})
		
		local label = new("TextLabel", {
			Position = UDim2.fromOffset(45, 0),
			Size = UDim2.new(1, -120, 1, 0),
			BackgroundTransparency = 1,
			Text = item.name,
			Font = Enum.Font.GothamMedium,
			TextSize = 15,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = TEXT,
			ZIndex = 3,
			Parent = row,
		})
		local arrow = new("TextLabel", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -12, 0.5, 0),
			Size = UDim2.fromOffset(16, 16),
			BackgroundTransparency = 1,
			Text = "<",
			Font = Enum.Font.GothamBold,
			TextSize = 14,
			TextColor3 = TEXT,
			ZIndex = 3,
			Parent = row,
		})
		row.MouseButton1Click:Connect(function()
			currentLang = item.code
			config.language = item.code
			toast(item.name .. " " .. (item.code == "fr" and "sélectionné" or "selected"))
			updateAllTranslations()
		end)
	end
end

refreshBGList()
refreshConfigList()
refreshLangList()

-- =========================================================
-- PROFILE : BOUTONS
-- =========================================================
for i, item in ipairs(TABS[4].items) do
	local row = new("TextButton", {
		Position = UDim2.fromOffset(0, listTop + (i - 1) * ROW_H),
		Size = UDim2.new(1, 0, 0, ROW_H),
		BackgroundColor3 = ROW,
		BackgroundTransparency = ROW_TRANSPARENCY,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 2,
		Visible = false,
		Parent = main,
	})
	local label = new("TextLabel", {
		Position = UDim2.fromOffset(18, 0),
		Size = UDim2.new(1, -100, 1, 0),
		BackgroundTransparency = 1,
		Text = item.name,
		Font = Enum.Font.GothamMedium,
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = TEXT,
		ZIndex = 3,
		Parent = row,
	})
	local arrow = new("TextLabel", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(16, 16),
		BackgroundTransparency = 1,
		Text = "<",
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextColor3 = TEXT,
		ZIndex = 3,
		Parent = row,
	})
	profileButtons[i] = row
end

-- =========================================================
-- PROFILE : AFFICHAGE DU PROFIL
-- =========================================================
local profileContainer = new("Frame", {
	Name = "ProfileContainer",
	Position = UDim2.fromOffset(0, listTop),
	Size = UDim2.new(1, 0, 0, HEIGHT_ROWS * ROW_H),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 2,
	Parent = main,
})

-- Photo de profil (avatar) - Plus petite
local profileAvatar = new("ImageLabel", {
	Name = "Avatar",
	Position = UDim2.fromOffset(20, 20),
	Size = UDim2.fromOffset(50, 50),
	BackgroundColor3 = Color3.fromRGB(30, 30, 30),
	BorderSizePixel = 0,
	Image = "https://www.roblox.com/headshot-thumbnail/image?userId=" .. player.UserId .. "&width=150&height=150&format=png",
	ZIndex = 3,
	Parent = profileContainer,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 10) }),
	new("UIStroke", { Color = PURPLE, Thickness = 2, Transparency = 0.5 })
})

-- Container pour les infos (à droite de l'avatar)
local profileInfoContainer = new("Frame", {
	Name = "InfoContainer",
	Position = UDim2.fromOffset(85, 20),
	Size = UDim2.new(1, -105, 0, 50),
	BackgroundTransparency = 1,
	ZIndex = 3,
	Parent = profileContainer,
})

-- Pseudo en blanc
local profileName = new("TextLabel", {
	Name = "DisplayName",
	Position = UDim2.fromOffset(0, 0),
	Size = UDim2.new(1, -80, 0, 22),
	BackgroundTransparency = 1,
	Text = player.DisplayName,
	Font = Enum.Font.GothamBold,
	TextSize = 16,
	TextColor3 = TEXT,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	ZIndex = 4,
	Parent = profileInfoContainer,
})

-- "Connecté" en vert à droite
local profileStatus = new("TextLabel", {
	Name = "Status",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, 0, 0, 0),
	Size = UDim2.fromOffset(80, 22),
	BackgroundTransparency = 1,
	Text = "Connecté",
	Font = Enum.Font.GothamBold,
	TextSize = 12,
	TextColor3 = Color3.fromRGB(50, 255, 100),
	TextXAlignment = Enum.TextXAlignment.Right,
	TextYAlignment = Enum.TextYAlignment.Top,
	ZIndex = 4,
	Parent = profileInfoContainer,
})

-- Temps en ligne
local profileOnlineTime = new("TextLabel", {
	Name = "OnlineTime",
	Position = UDim2.fromOffset(0, 28),
	Size = UDim2.new(1, 0, 0, 18),
	BackgroundTransparency = 1,
	Text = "En ligne depuis: 0s",
	Font = Enum.Font.GothamMedium,
	TextSize = 12,
	TextColor3 = Color3.fromRGB(150, 150, 160),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	ZIndex = 4,
	Parent = profileInfoContainer,
})

-- Ligne de séparation
local profileSeparator = new("Frame", {
	Name = "Separator",
	Position = UDim2.fromOffset(20, 85),
	Size = UDim2.new(1, -40, 0, 1),
	BackgroundColor3 = Color3.fromRGB(60, 60, 70),
	BackgroundTransparency = 0.5,
	BorderSizePixel = 0,
	ZIndex = 3,
	Parent = profileContainer,
})

-- =========================================================
-- TAG PERSONNALISABLE
-- =========================================================

-- Première ligne : Tag, Icône, Couleur (tout sur une ligne)
local tagLabel = new("TextLabel", {
	Name = "TagLabel",
	Position = UDim2.fromOffset(20, 100),
	Size = UDim2.fromOffset(35, 30),
	BackgroundTransparency = 1,
	Text = "Tag:",
	Font = Enum.Font.GothamBold,
	TextSize = 12,
	TextColor3 = TEXT,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Center,
	ZIndex = 3,
	Parent = profileContainer,
})

-- Zone de texte pour le tag (plus petite)
local tagInput = new("TextBox", {
	Name = "TagInput",
	Position = UDim2.fromOffset(60, 100),
	Size = UDim2.fromOffset(100, 30),
	BackgroundColor3 = Color3.fromRGB(20, 20, 25),
	BackgroundTransparency = 0.3,
	BorderSizePixel = 0,
	Text = "",
	PlaceholderText = currentLang == "en" and "Your tag..." or "Votre tag...",
	Font = Enum.Font.Gotham,
	TextSize = 12,
	TextColor3 = TEXT,
	PlaceholderColor3 = Color3.fromRGB(100, 100, 110),
	TextXAlignment = Enum.TextXAlignment.Left,
	ClearTextOnFocus = false,
	ZIndex = 3,
	Parent = profileContainer,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 6) }),
	new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) })
})

-- Bouton Icône
local iconButton = new("TextButton", {
	Name = "IconButton",
	Position = UDim2.fromOffset(170, 100),
	Size = UDim2.fromOffset(30, 30),
	BackgroundColor3 = Color3.fromRGB(20, 20, 25),
	BackgroundTransparency = 0.3,
	BorderSizePixel = 0,
	Text = "😀",
	Font = Enum.Font.Gotham,
	TextSize = 18,
	TextColor3 = TEXT,
	ZIndex = 3,
	Parent = profileContainer,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 6) })
})

-- Label "Couleur:" (après icône)
local colorLabel = new("TextLabel", {
	Name = "ColorLabel",
	Position = UDim2.fromOffset(210, 100),
	Size = UDim2.fromOffset(20, 30),
	BackgroundTransparency = 1,
	Text = "C:",
	Font = Enum.Font.GothamBold,
	TextSize = 11,
	TextColor3 = TEXT,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Center,
	ZIndex = 3,
	Parent = profileContainer,
})

-- Container pour la palette de couleurs (mini)
local colorPalette = new("Frame", {
	Name = "ColorPalette",
	Position = UDim2.fromOffset(235, 103),
	Size = UDim2.fromOffset(120, 24),
	BackgroundTransparency = 1,
	ZIndex = 3,
	Parent = profileContainer,
}, {
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
	})
})

-- Deuxième ligne : Police
local fontLabel = new("TextLabel", {
	Name = "FontLabel",
	Position = UDim2.fromOffset(20, 145),
	Size = UDim2.fromOffset(50, 30),
	BackgroundTransparency = 1,
	Text = "Police:",
	Font = Enum.Font.GothamBold,
	TextSize = 12,
	TextColor3 = TEXT,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Center,
	ZIndex = 3,
	Parent = profileContainer,
})

-- Container pour les polices
local fontPalette = new("Frame", {
	Name = "FontPalette",
	Position = UDim2.fromOffset(75, 147),
	Size = UDim2.new(1, -95, 0, 26),
	BackgroundTransparency = 1,
	ZIndex = 3,
	Parent = profileContainer,
}, {
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
	})
})

-- =========================================================
-- GALERIE D'ICÔNES
-- =========================================================
local iconPicker = new("Frame", {
	Name = "IconPicker",
	Position = UDim2.fromOffset(20, 190),
	Size = UDim2.new(1, -40, 0, 80),
	BackgroundColor3 = Color3.fromRGB(15, 15, 20),
	BackgroundTransparency = 0.3,
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 10,
	Parent = profileContainer,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 8) }),
	new("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) })
})

local iconGrid = new("Frame", {
	Name = "IconGrid",
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	ZIndex = 11,
	Parent = iconPicker,
}, {
	new("UIGridLayout", {
		CellSize = UDim2.fromOffset(30, 30),
		CellPadding = UDim2.fromOffset(4, 4),
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
})

-- Liste d'icônes disponibles
local availableIcons = {
	"😀", "😎", "🔥", "⭐", "👑", "💎", "⚡", "🎮",
	"🎯", "🏆", "💀", "👻", "🐉", "🦁", "🐺", "🦅",
	"❤️", "💜", "💙", "💚", "💛", "🧡", "✨", "💫"
}

local selectedIcon = ""

-- Créer les boutons d'icônes
for i, icon in ipairs(availableIcons) do
	local iconBtn = new("TextButton", {
		Name = "Icon" .. i,
		Size = UDim2.fromOffset(30, 30),
		BackgroundColor3 = Color3.fromRGB(30, 30, 35),
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		Text = icon,
		Font = Enum.Font.Gotham,
		TextSize = 18,
		TextColor3 = TEXT,
		LayoutOrder = i,
		ZIndex = 12,
		Parent = iconGrid,
	}, {
		new("UICorner", { CornerRadius = UDim.new(0, 6) })
	})
	
	iconBtn.MouseButton1Click:Connect(function()
		selectedIcon = icon
		iconButton.Text = icon
		iconPicker.Visible = false
		updateTag()
	end)
end

-- Toggle icon picker
iconButton.MouseButton1Click:Connect(function()
	iconPicker.Visible = not iconPicker.Visible
end)

-- Couleurs disponibles pour le tag
local tagColors = {
	Color3.fromRGB(255, 255, 255),   -- Blanc
	Color3.fromRGB(255, 100, 100),   -- Rouge
	Color3.fromRGB(100, 200, 255),   -- Bleu
	Color3.fromRGB(100, 255, 100),   -- Vert
	Color3.fromRGB(255, 255, 100),   -- Jaune
	Color3.fromRGB(255, 150, 255),   -- Rose
	Color3.fromRGB(180, 180, 195),   -- Violet (PURPLE)
	Color3.fromRGB(255, 180, 100),   -- Orange
	"rainbow"                         -- Multicolore (arc-en-ciel)
}

local selectedTagColor = tagColors[1]
local isRainbow = false
local tagBillboard = nil
local colorButtons = {}
local rainbowConnection = nil

-- Créer les boutons de couleur (plus petits)
for i, color in ipairs(tagColors) do
	local isRainbowBtn = (color == "rainbow")
	
	local colorBtn = new("TextButton", {
		Name = "Color" .. i,
		Size = UDim2.fromOffset(18, 18),
		BackgroundColor3 = isRainbowBtn and Color3.fromRGB(255, 100, 100) or color,
		BorderSizePixel = 0,
		Text = "",
		LayoutOrder = i,
		ZIndex = 4,
		Parent = colorPalette,
	}, {
		new("UICorner", { CornerRadius = UDim.new(1, 0) }),
		new("UIStroke", { 
			Color = Color3.fromRGB(255, 255, 255), 
			Thickness = i == 1 and 2 or 0,
			Transparency = i == 1 and 0 or 1
		})
	})
	
	colorButtons[i] = colorBtn
	
	-- Animation arc-en-ciel pour le bouton multicolore
	if isRainbowBtn then
		task.spawn(function()
			local hue = 0
			while colorBtn.Parent do
				hue = (hue + 1) % 360
				colorBtn.BackgroundColor3 = Color3.fromHSV(hue / 360, 1, 1)
				task.wait(0.05)
			end
		end)
	end
	
	-- Sélection de couleur
	colorBtn.MouseButton1Click:Connect(function()
		if isRainbowBtn then
			isRainbow = true
			selectedTagColor = Color3.fromRGB(255, 100, 100)
		else
			isRainbow = false
			selectedTagColor = color
			
			-- Arrêter l'animation arc-en-ciel si elle existe
			if rainbowConnection then
				rainbowConnection:Disconnect()
				rainbowConnection = nil
			end
		end
		
		-- Mettre à jour les bordures
		for j, btn in ipairs(colorButtons) do
			if j == i then
				btn.UIStroke.Thickness = 2
				btn.UIStroke.Transparency = 0
			else
				btn.UIStroke.Thickness = 0
				btn.UIStroke.Transparency = 1
			end
		end
		
		-- Mettre à jour le tag si il existe
		updateTag()
	end)
end

-- =========================================================
-- POLICES DISPONIBLES
-- =========================================================
local availableFonts = {
	{ name = "Gotham", font = Enum.Font.GothamBold },
	{ name = "Cartoon", font = Enum.Font.Cartoon },
	{ name = "Arcade", font = Enum.Font.Arcade },
	{ name = "Fantasy", font = Enum.Font.Fantasy },
	{ name = "SciFi", font = Enum.Font.SciFi },
}

local selectedFont = Enum.Font.GothamBold
local fontButtons = {}

-- Créer les boutons de police
for i, fontData in ipairs(availableFonts) do
	local fontBtn = new("TextButton", {
		Name = "Font" .. i,
		Size = UDim2.fromOffset(60, 26),
		BackgroundColor3 = Color3.fromRGB(20, 20, 25),
		BackgroundTransparency = i == 1 and 0.2 or 0.5,
		BorderSizePixel = 0,
		Text = fontData.name,
		Font = fontData.font,
		TextSize = 11,
		TextColor3 = TEXT,
		LayoutOrder = i,
		ZIndex = 4,
		Parent = fontPalette,
	}, {
		new("UICorner", { CornerRadius = UDim.new(0, 6) }),
		new("UIStroke", { 
			Color = PURPLE, 
			Thickness = i == 1 and 2 or 0,
			Transparency = i == 1 and 0.5 or 1
		})
	})
	
	fontButtons[i] = fontBtn
	
	-- Sélection de police
	fontBtn.MouseButton1Click:Connect(function()
		selectedFont = fontData.font
		
		-- Mettre à jour les bordures
		for j, btn in ipairs(fontButtons) do
			if j == i then
				btn.BackgroundTransparency = 0.2
				btn.UIStroke.Thickness = 2
				btn.UIStroke.Transparency = 0.5
			else
				btn.BackgroundTransparency = 0.5
				btn.UIStroke.Thickness = 0
				btn.UIStroke.Transparency = 1
			end
		end
		
		-- Mettre à jour le tag
		updateTag()
	end)
end

-- Fonction pour créer/mettre à jour le tag au-dessus du personnage
local function updateTag()
	local character = player.Character
	if not character then return end
	
	local head = character:FindFirstChild("Head")
	if not head then return end
	
	local tagText = tagInput.Text
	local iconText = selectedIcon or ""
	
	-- Si le texte est vide, supprimer le tag
	if tagText == "" or tagText == nil then
		if tagBillboard then
			tagBillboard:Destroy()
			tagBillboard = nil
		end
		
		-- Arrêter l'animation arc-en-ciel
		if rainbowConnection then
			rainbowConnection:Disconnect()
			rainbowConnection = nil
		end
		return
	end
	
	-- Ajouter l'icône au texte si elle existe
	local fullText = tagText
	if iconText ~= "" then
		fullText = iconText .. " " .. tagText
	end
	
	-- Créer ou mettre à jour le BillboardGui
	if not tagBillboard or not tagBillboard.Parent then
		tagBillboard = Instance.new("BillboardGui")
		tagBillboard.Name = "CustomTag"
		tagBillboard.Adornee = head
		tagBillboard.Size = UDim2.new(0, 200, 0, 50)
		tagBillboard.StudsOffset = Vector3.new(0, 2.5, 0)
		tagBillboard.AlwaysOnTop = true
		tagBillboard.Parent = head
		
		local textLabel = Instance.new("TextLabel")
		textLabel.Size = UDim2.new(1, 0, 1, 0)
		textLabel.BackgroundTransparency = 1
		textLabel.Font = selectedFont
		textLabel.TextSize = 20
		textLabel.TextColor3 = selectedTagColor
		textLabel.TextStrokeTransparency = 0.5
		textLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
		textLabel.Text = fullText
		textLabel.Parent = tagBillboard
	else
		tagBillboard.TextLabel.Text = fullText
		tagBillboard.TextLabel.Font = selectedFont
		tagBillboard.TextLabel.TextColor3 = selectedTagColor
	end
	
	-- Gérer l'animation arc-en-ciel
	if isRainbow then
		-- Arrêter l'ancienne connection si elle existe
		if rainbowConnection then
			rainbowConnection:Disconnect()
		end
		
		-- Créer une nouvelle animation arc-en-ciel
		rainbowConnection = RunService.RenderStepped:Connect(function()
			if tagBillboard and tagBillboard.Parent and tagBillboard:FindFirstChild("TextLabel") then
				local hue = (tick() * 100) % 360
				tagBillboard.TextLabel.TextColor3 = Color3.fromHSV(hue / 360, 1, 1)
			else
				if rainbowConnection then
					rainbowConnection:Disconnect()
					rainbowConnection = nil
				end
			end
		end)
	else
		-- Arrêter l'animation arc-en-ciel si elle existe
		if rainbowConnection then
			rainbowConnection:Disconnect()
			rainbowConnection = nil
		end
	end
end

-- Mettre à jour le tag quand le texte change
tagInput.FocusLost:Connect(function()
	updateTag()
end)

-- Mettre à jour le tag quand le personnage spawn
player.CharacterAdded:Connect(function(character)
	task.wait(0.5)
	updateTag()
end)

-- Variables pour le temps en ligne
local sessionStartTime = tick()
local onlineTimeThread = nil

-- Fonction pour formater le temps
local function formatTime(seconds)
	local hours = math.floor(seconds / 3600)
	local minutes = math.floor((seconds % 3600) / 60)
	local secs = math.floor(seconds % 60)
	
	if hours > 0 then
		return string.format("%dh %02dm %02ds", hours, minutes, secs)
	elseif minutes > 0 then
		return string.format("%dm %02ds", minutes, secs)
	else
		return string.format("%ds", secs)
	end
end

-- Fonction pour démarrer le compteur de temps
local function startOnlineTimer()
	if onlineTimeThread then return end
	
	onlineTimeThread = task.spawn(function()
		while profileContainer.Visible do
			local timeOnline = tick() - sessionStartTime
			local timeText = formatTime(timeOnline)
			
			if currentLang == "en" then
				profileOnlineTime.Text = "Online for: " .. timeText
				profileStatus.Text = "Connected"
			else
				profileOnlineTime.Text = "En ligne depuis: " .. timeText
				profileStatus.Text = "Connecté"
			end
			
			task.wait(1)
		end
	end)
end

-- Fonction pour arrêter le compteur
local function stopOnlineTimer()
	if onlineTimeThread then
		pcall(function() task.cancel(onlineTimeThread) end)
		onlineTimeThread = nil
	end
end

-- ===== Footer =====
local footerTop = listTop + HEIGHT_ROWS * ROW_H
local footer = new("Frame", {
	Position = UDim2.fromOffset(0, footerTop),
	Size = UDim2.new(1, 0, 0, FOOTER_H),
	BackgroundColor3 = FOOTER_COLOR,
	BackgroundTransparency = BG_TRANSPARENCY,
	BorderSizePixel = 0,
	ZIndex = 2,
	Parent = main,
}, { new("UICorner", { CornerRadius = UDim.new(0, CORNER) }) })
new("Frame", {
	Size = UDim2.new(1, 0, 0, 2),
	BackgroundColor3 = FOOTER_LINE,
	BorderSizePixel = 0,
	ZIndex = 3,
	Parent = footer,
})

local BLURPLE = Color3.fromRGB(88, 101, 242)

-- Bouton d'aide "?" à la place du logo Discord
local helpButton = new("TextButton", {
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 12, 0.5, 1),
	Size = UDim2.fromOffset(24, 24),
	BackgroundColor3 = Color3.fromRGB(40, 35, 60),
	BorderSizePixel = 0,
	Text = "?",
	Font = Enum.Font.GothamBold,
	TextSize = 16,
	TextColor3 = PURPLE,
	ZIndex = 4,
	Parent = footer,
}, {
	new("UICorner", { CornerRadius = UDim.new(1, 0) }),
	new("UIStroke", { Color = PURPLE, Thickness = 2, Transparency = 0.3 })
})

-- Animation au survol
helpButton.MouseEnter:Connect(function()
	TweenService:Create(helpButton, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(28, 28)
	}):Play()
	TweenService:Create(helpButton.UIStroke, TweenInfo.new(0.2), { Transparency = 0 }):Play()
end)

helpButton.MouseLeave:Connect(function()
	TweenService:Create(helpButton, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(24, 24)
	}):Play()
	TweenService:Create(helpButton.UIStroke, TweenInfo.new(0.2), { Transparency = 0.3 }):Play()
end)

-- Clic sur le bouton d'aide
helpButton.MouseButton1Click:Connect(function()
	task.spawn(showHelp)
end)

new("TextLabel", {
	Position = UDim2.fromOffset(40, 0),
	Size = UDim2.new(0.7, -28, 1, 0),
	BackgroundTransparency = 1,
	Text = FOOTER_TEXT,
	Font = Enum.Font.Gotham,
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextColor3 = TEXT,
	ZIndex = 3,
	Parent = footer,
})
local counter = new("TextLabel", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -12, 0, 0),
	Size = UDim2.new(0.3, 0, 1, 0),
	BackgroundTransparency = 1,
	Text = "1/" .. itemCount,
	Font = Enum.Font.Gotham,
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Right,
	TextColor3 = TEXT,
	ZIndex = 3,
	Parent = footer,
})

-- ===== Toast =====
local toastFrame = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 1, 16),
	Size = UDim2.fromOffset(0, 30),
	AutomaticSize = Enum.AutomaticSize.X,
	BackgroundColor3 = Color3.new(0, 0, 0),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 10,
	Parent = main,
}, {
	new("UICorner", { CornerRadius = UDim.new(1, 0) }),
	new("UIPadding", { PaddingLeft = UDim.new(0, 18), PaddingRight = UDim.new(0, 18) }),
})
local toastLabel = new("TextLabel", {
	Size = UDim2.fromOffset(0, 30),
	AutomaticSize = Enum.AutomaticSize.X,
	BackgroundTransparency = 1,
	Text = "",
	Font = Enum.Font.GothamMedium,
	TextSize = 13,
	TextColor3 = TEXT,
	TextTransparency = 1,
	ZIndex = 11,
	Parent = toastFrame,
})
local toastToken = 0
local function toast(text)
	toastToken += 1
	local token = toastToken
	toastLabel.Text = text
	local info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(toastFrame, info, { BackgroundTransparency = 0.2, Position = UDim2.new(0.5, 0, 1, 10) }):Play()
	TweenService:Create(toastLabel, info, { TextTransparency = 0 }):Play()
	task.delay(1.6, function()
		if token ~= toastToken then return end
		local out = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		TweenService:Create(toastFrame, out, { BackgroundTransparency = 1, Position = UDim2.new(0.5, 0, 1, 16) }):Play()
		TweenService:Create(toastLabel, out, { TextTransparency = 1 }):Play()
	end)
end

-- =========================================================
-- LOGIQUE DU MENU
-- =========================================================
local currentView = "main"
local selected, lastSelected = 0, 1

local function hideAllSubRows()
	for _, r in ipairs(rows) do r.frame.Visible = false end
	for _, r in ipairs(catalogueRows) do r.frame.Visible = false end
	for _, r in ipairs(mmRows) do r.frame.Visible = false end
	for _, r in ipairs(gwRows) do r.frame.Visible = false end
	for _, r in ipairs(bgRows) do r.frame.Visible = false end
	for _, r in ipairs(configRows) do r.frame.Visible = false end
	for _, r in ipairs(settingButtons) do r.Visible = false end
	for _, r in ipairs(profileButtons) do r.Visible = false end
	if playerListContainer then playerListContainer.Visible = false end
	if profileContainer then profileContainer.Visible = false; stopOnlineTimer() end
	if bgContainer then bgContainer.Visible = false end
	if configContainer then configContainer.Visible = false end
	if langContainer then langContainer.Visible = false end
end

local function showMainRows() for _, r in ipairs(rows) do r.frame.Visible = true end end
local function showRows(store) for _, r in ipairs(store) do r.frame.Visible = true end end

local function renderStore(store, total)
	for i, r in ipairs(store) do
		local isSel = (i == selected)
		r.frame.BackgroundColor3 = isSel and ROW_SELECTED or ROW
		r.frame.BackgroundTransparency = ROW_TRANSPARENCY
		local targetX = isSel and 28 or 18
		TweenService:Create(r.label, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(targetX, 0) }):Play()
		TweenService:Create(r.arrow, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.new(1, isSel and -20 or -12, 0.5, 0) }):Play()
	end
	if selected > 0 then lastSelected = selected end
	counter.Text = lastSelected .. "/" .. total
end

local function renderMain() renderStore(rows, itemCount) end
local function renderCatalogue() renderStore(catalogueRows, #CATALOGUE_ITEMS) end
local function renderMM() renderStore(mmRows, #MM_ITEMS) end
local function renderGW() renderStore(gwRows, #GW_ITEMS) end

local function updateHeaderTabs(activeTabName)
	for name, tab in pairs(headerTabs) do
		if name == activeTabName then
			tab.btn.TextTransparency = 0
		else
			tab.btn.TextTransparency = 0.5
		end
	end
end

local function goTo(view)
	currentView = view
	selected = 0
	hideAllSubRows()
	
	if view == "main" then
		updateHeaderTabs("Main")
		showMainRows()
		renderMain()
	elseif view == "players" then
		updateHeaderTabs("Players")
		playerListContainer.Visible = true
		refreshPlayerList()
		counter.Text = (currentLang == "en" and "List" or "Liste")
	elseif view == "catalogue" then
		updateHeaderTabs("Main")
		showRows(catalogueRows)
		renderCatalogue()
	elseif view == "mm" then
		updateHeaderTabs("Main")
		showRows(mmRows)
		renderMM()
	elseif view == "gw" then
		updateHeaderTabs("Main")
		showRows(gwRows)
		renderGW()
	elseif view == "param" then
		updateHeaderTabs("Setting")
		for _, r in ipairs(settingButtons) do r.Visible = true end
		counter.Text = (currentLang == "en" and "Settings" or "Setting")
	elseif view == "profile" then
		updateHeaderTabs("Profile")
		profileContainer.Visible = true
		startOnlineTimer()
		counter.Text = "Profile"
	end
end

-- Actions
local mainActions = {
	["Catalogue Avatar"] = function() goTo("catalogue") end,
	["Avatar Catalogue"] = function() goTo("catalogue") end,
	["Murder Mystery"]   = function() goTo("mm") end,
	["Murder vs Sheriff"] = function() toast("Murder vs Sheriff") end,
	["Rivals"]           = function() toast("Rivals") end,
	["Guild Wars"]       = function() goTo("gw") end,
}

headerTabs["Main"].btn.MouseButton1Click:Connect(function() goTo("main") end)
headerTabs["Players"].btn.MouseButton1Click:Connect(function() goTo("players") end)
headerTabs["Setting"].btn.MouseButton1Click:Connect(function() goTo("param") end)
headerTabs["Profile"].btn.MouseButton1Click:Connect(function() goTo("profile") end)

local function activateMain()
	if selected == 0 then return end
	local item = TABS[1].items[selected]
	local comingSoonText = currentLang == "en" and "Coming soon..." or "À venir..."
	if item.comingSoon then toast(comingSoonText); return end
	local fn = mainActions[item.name]
	if fn then fn() else toast(item.name) end
end

local function wireStore(store, viewName, activator)
	for i, r in ipairs(store) do
		r.frame.MouseEnter:Connect(function()
			if currentView ~= viewName then return end
			selected = i
			if viewName == "main" then renderMain() end
		end)
		r.frame.MouseLeave:Connect(function()
			if currentView ~= viewName then return end
			if selected == i then
				selected = 0
				if viewName == "main" then renderMain() end
			end
		end)
		r.frame.MouseButton1Click:Connect(function()
			if currentView ~= viewName then return end
			selected = i
			if viewName == "main" then renderMain() end
			activator()
		end)
	end
end

wireStore(rows, "main", activateMain)

-- Wiring Setting
settingButtons[1].MouseButton1Click:Connect(function()
	hideAllSubRows()
	configContainer.Visible = true
	counter.Text = "Config"
end)

settingButtons[2].MouseButton1Click:Connect(function()
	hideAllSubRows()
	bgContainer.Visible = true
	counter.Text = (currentLang == "en" and "Background" or "Fond")
end)

settingButtons[3].MouseButton1Click:Connect(function()
	if radarEnabled then stopRadar() else startRadar() end
end)

-- Bouton Stats
settingButtons[4].MouseButton1Click:Connect(function()
	if statsEnabled then stopStats() else startStats() end
end)

-- Bouton Langue
settingButtons[5].MouseButton1Click:Connect(function()
	hideAllSubRows()
	langContainer.Visible = true
	counter.Text = (currentLang == "en" and "Language" or "Langue")
end)

-- Bouton Unload
settingButtons[6].MouseButton1Click:Connect(function()
	print("=== UNLOAD CLICKED ===")
	unloadMenu()
end)

-- =========================================================
-- MISE À JOUR AUTO ET DRAG
-- =========================================================

-- Mise à jour auto
Players.PlayerAdded:Connect(function()
	if currentView == "players" then refreshPlayerList() end
end)
Players.PlayerRemoving:Connect(function(p)
	if currentView == "players" then refreshPlayerList() end
	if radarDots[p] then radarDots[p]:Destroy(); radarDots[p] = nil end
end)

-- Drag
local dragging, dragStart, startPos
banner.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging, dragStart, startPos = true, input.Position, main.Position
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local d = input.Position - dragStart
		local vp = gui.AbsoluteSize
		local limitX = math.max(0, vp.X / 2 - WIDTH / 2)
		local limitY = math.max(0, vp.Y / 2 - totalHeight / 2)
		local x = math.clamp(startPos.X.Offset + d.X, -limitX, limitX)
		local y = math.clamp(startPos.Y.Offset + d.Y, -limitY, limitY)
		TweenService:Create(main, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.new(startPos.X.Scale, x, startPos.Y.Scale, y),
		}):Play()
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

-- Intro

local function playIntro()
	for i, r in ipairs(rows) do
		r.label.TextTransparency = 1
		r.arrow.TextTransparency = 1
		if r.badge then r.badge.TextTransparency = 1 end
		r.label.Position = UDim2.fromOffset(2, 0)
		local info = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.12 + (i - 1) * 0.045)
		TweenService:Create(r.label, info, { Position = UDim2.fromOffset(18, 0), TextTransparency = 0 }):Play()
		TweenService:Create(r.arrow, info, { TextTransparency = 0 }):Play()
		if r.badge then TweenService:Create(r.badge, info, { TextTransparency = 0 }):Play() end
	end
end

local isOpen = true
local function setOpen(open)
	if open then
		main.Visible = true
		selected = 0
		if currentView == "main" then renderMain() end
		playIntro()
	end
	local tw = TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Back, open and Enum.EasingDirection.Out or Enum.EasingDirection.In), { Scale = open and 1 or 0 })
	tw:Play()
	if not open then tw.Completed:Wait(); main.Visible = false end
end

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.RightShift then
		isOpen = not isOpen
		setOpen(isOpen)
	end
end)

-- Lancement
task.spawn(function()
	-- Cacher le menu au démarrage
	main.Visible = false
	scale.Scale = 0
	
	-- Afficher le texte intro avec effet fondu
	introText.Text = ""
	introText.TextTransparency = 0
	
	-- Afficher les barres de son
	introSoundBars.Visible = true
	
	-- Jouer le son du loader
	local soundPlayed = false
	if loaderSound.SoundId ~= "" then
		loaderSound:Play()
		soundPlayed = true
	end
	
	-- Animer les barres de son
	introBarsThread = task.spawn(animateIntroBars)
	
	-- Afficher le texte lettre par lettre
	local dialogueMessage = "Salut Mulba ! Ton menu est enfin prêt, si tu as besoin je suis toujours là"
	introThread = task.spawn(function()
		typewriterEffect(introText, dialogueMessage, 0.05)
	end)
	
	-- Attendre que le texte soit fini d'être écrit
	if introThread then
		task.wait(dialogueMessage:len() * 0.05 + 0.5)
	end
	
	-- Attendre 3 secondes supplémentaires après l'écriture
	task.wait(3)
	
	-- Faire disparaître le texte et les barres
	local fadeOut = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	TweenService:Create(introText, fadeOut, { TextTransparency = 1 }):Play()
	
	for _, bar in ipairs(introBars) do
		TweenService:Create(bar, fadeOut, { BackgroundTransparency = 1 }):Play()
	end
	
	task.wait(0.5)
	
	-- Cacher les éléments intro
	introSoundBars.Visible = false
	
	-- Arrêter le son s'il joue encore
	if loaderSound.IsPlaying then
		loaderSound:Stop()
	end
	
	-- Annuler les threads
	if introThread then
		pcall(function() task.cancel(introThread) end)
		introThread = nil
	end
	if introBarsThread then
		pcall(function() task.cancel(introBarsThread) end)
		introBarsThread = nil
	end
	
	-- Ne pas démarrer la musique automatiquement
	-- if config.music then
	-- 	music:Play()
	-- end
	
	-- Charger la langue depuis la config
	if config.language then
		currentLang = config.language
		updateAllTranslations()
	end
	
	-- Ouvrir le menu
	goTo("main")
	setOpen(true)
end)
