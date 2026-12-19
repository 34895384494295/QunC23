-- ESP.lua : ESP (highlight + name/health/distance tag), Car speed, Silent aim, Aimbot, No recoil, Mute gun sounds, Instant reload, Rapid fire, Car color, Instant prompts, Tracer color and Gun sound.
-- Generic: relies only on Players, Humanoid, Head and VehicleSeat/Seat. No game-specific values.
-- Lancement automatique : mets ce fichier tel quel dans le dossier "autoexec" de ton exécuteur, il attend la fin du chargement de la
-- partie (jeu, joueur, interface) avant de démarrer. Lancé à la main depuis le jeu, il démarre tout de suite.
do
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end
	local playersService = game:GetService("Players")
	while not playersService.LocalPlayer do
		task.wait(0.1)
	end
	if os.clock() < 60 then
		task.wait(3) -- tout début de partie : laisse le jeu finir de charger son interface
	end
end

-- Licence par clé : chaque clé est liée à UN compte Roblox (son UserId) et a une date de fin (1 jour, 1 semaine, 1 mois ou à vie). Elle
-- est mémorisée dans "Mulba_key.txt" : tant qu'elle est valable, plus rien n'est demandé. Expirée ou faite pour un autre compte : la fenêtre
-- de saisie revient. Les clés se génèrent dans l'onglet « Admin », qui n'existe que sur le PC où se trouve le fichier "Mulba_admin.txt".
-- Limite : tout est vérifié DANS ce fichier (le secret aussi) ; sans serveur, ce n'est qu'un verrou simple, pas une vraie sécurité.
shared.MulbaKeyOk = false
shared.MulbaKeyTools = nil
do
	local SECRET = "c09904199fd13405ee4844b8"
	local ADMIN_CODE = "6F6F5B127FAC3626"
	local KEY_FILE = "Mulba_key.txt"
	local ADMIN_FILE = "Mulba_admin.txt"
	local lp = game:GetService("Players").LocalPlayer
	local function mix(text, seed)
		local h = seed
		for i = 1, #text do
			h = (bit32.bxor(h, string.byte(text, i)) * 65599 + i) % 4294967296
		end
		h = bit32.bxor(h, bit32.rshift(h, 15))
		h = (h * 1103515 + 12345) % 4294967296
		return string.format("%08X", bit32.bxor(h, bit32.rshift(h, 13)))
	end
	local function tagOf(a, b)
		local payload = a .. "|" .. b
		return mix(SECRET .. payload, 5381) .. mix(payload .. SECRET, 33)
	end
	local DIGITS = "0123456789abcdefghijklmnopqrstuvwxyz"
	local function b36(n)
		if n == 0 then return "0" end
		local out = ""
		while n > 0 do
			local d = n % 36
			out = string.sub(DIGITS, d + 1, d + 1) .. out
			n = (n - d) / 36
		end
		return out
	end
	local function nowMin()
		local okT, t = pcall(function() return workspace:GetServerTimeNow() end)
		return math.floor(((okT and t) or os.time()) / 60)
	end
	-- renvoie ok, raison
	local function check(text)
		text = string.gsub(tostring(text or ""), "%s", "")
		local a, b, tag = string.match(text, "^[Mm][Uu][Ll][Bb][Aa]%-(%w+)%-(%w+)%-(%x+)$")
		if not a then return false, "Clé invalide" end
		if string.upper(tag) ~= tagOf(string.lower(a), string.lower(b)) then return false, "Clé invalide" end
		local boundId = tonumber(string.lower(a), 36)
		if boundId ~= 0 and boundId ~= lp.UserId then return false, "Clé faite pour un autre compte (id " .. tostring(boundId) .. ", le tien : " .. tostring(lp.UserId) .. ")" end
		local expiry = tonumber(string.lower(b), 36)
		if expiry ~= 0 and nowMin() > expiry then return false, "Clé expirée" end
		return true, "ok"
	end
	local DURATIONS = { ["1 jour"] = 1440, ["1 semaine"] = 10080, ["1 mois"] = 43200, ["A vie"] = 0 }
	local function make(userId, durationName)
		local minutes = DURATIONS[durationName]
		if minutes == nil or not userId then return nil end
		local a = b36(userId)
		local b = b36(minutes == 0 and 0 or (nowMin() + minutes))
		return "MULBA-" .. a .. "-" .. b .. "-" .. tagOf(a, b)
	end
	local okAdmin, adminText = pcall(function()
		return readfile and isfile and isfile(ADMIN_FILE) and readfile(ADMIN_FILE) or nil
	end)
	local isAdmin = okAdmin and adminText ~= nil and string.gsub(adminText, "%s", "") == ADMIN_CODE
	if isAdmin then
		shared.MulbaKeyTools = { make = make, check = check }
		shared.MulbaKeyOk = true
	else
		local okRead, saved = pcall(function() return readfile and isfile and isfile(KEY_FILE) and readfile(KEY_FILE) or nil end)
		if okRead and saved and check(saved) then
			shared.MulbaKeyOk = true
		else
			local result = nil -- "ok" ou "quit"
			local okGui = pcall(function()
				local parent
				local okHui, hui = pcall(function() return gethui and gethui() or nil end)
				if okHui and typeof(hui) == "Instance" then parent = hui end
				if not parent then
					local okCore, core = pcall(function() return game:GetService("CoreGui") end)
					if okCore then parent = core end
				end
				if not parent then parent = lp:WaitForChild("PlayerGui") end
				local gui = Instance.new("ScreenGui")
				gui.Name = "MulbaKey"
				gui.ResetOnSpawn = false
				gui.IgnoreGuiInset = true
				gui.DisplayOrder = 1000
				gui.Parent = parent
				local frame = Instance.new("Frame")
				frame.Size = UDim2.fromOffset(300, 170)
				frame.Position = UDim2.new(0.5, -150, 0.5, -85)
				frame.BackgroundColor3 = Color3.fromRGB(18, 14, 28)
				frame.BorderSizePixel = 0
				frame.Parent = gui
				local fc = Instance.new("UICorner") fc.CornerRadius = UDim.new(0, 10) fc.Parent = frame
				local fs = Instance.new("UIStroke") fs.Color = Color3.fromRGB(150, 70, 235) fs.Thickness = 2 fs.Parent = frame
				local function label(text, y, size, color)
					local l = Instance.new("TextLabel")
					l.BackgroundTransparency = 1
					l.Size = UDim2.new(1, -20, 0, 20)
					l.Position = UDim2.fromOffset(10, y)
					l.Font = Enum.Font.GothamBold
					l.TextSize = size
					l.TextColor3 = color
					l.Text = text
					l.Parent = frame
					return l
				end
				label("Mulba - Activation", 8, 16, Color3.fromRGB(215, 140, 255))
				local status = label("Entre ta clé", 32, 12, Color3.fromRGB(200, 200, 215))
				local box = Instance.new("TextBox")
				box.Size = UDim2.new(1, -30, 0, 32)
				box.Position = UDim2.fromOffset(15, 62)
				box.BackgroundColor3 = Color3.fromRGB(34, 28, 52)
				box.BorderSizePixel = 0
				box.ClearTextOnFocus = false
				box.PlaceholderText = "Clé"
				box.Text = ""
				box.Font = Enum.Font.Gotham
				box.TextSize = 14
				box.TextColor3 = Color3.new(1, 1, 1)
				box.PlaceholderColor3 = Color3.fromRGB(140, 130, 160)
				box.Parent = frame
				local bc = Instance.new("UICorner") bc.CornerRadius = UDim.new(0, 6) bc.Parent = box
				local function button(text, x, w, color)
					local b = Instance.new("TextButton")
					b.Size = UDim2.fromOffset(w, 32)
					b.Position = UDim2.fromOffset(x, 112)
					b.BackgroundColor3 = color
					b.BorderSizePixel = 0
					b.Font = Enum.Font.GothamBold
					b.TextSize = 14
					b.TextColor3 = Color3.new(1, 1, 1)
					b.Text = text
					b.Parent = frame
					local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 6) c.Parent = b
					return b
				end
				local activate = button("Activer", 15, 170, Color3.fromRGB(120, 55, 205))
				local quit = button("Quitter", 195, 90, Color3.fromRGB(70, 60, 90))
				local function try()
					local okKey, why = check(box.Text)
					if okKey then
						pcall(function() if writefile then writefile(KEY_FILE, (string.gsub(box.Text, "%s", ""))) end end)
						result = "ok"
					else
						status.Text = why
						status.TextColor3 = Color3.fromRGB(255, 110, 110)
					end
				end
				activate.MouseButton1Click:Connect(try)
				box.FocusLost:Connect(function(enter) if enter then try() end end)
				quit.MouseButton1Click:Connect(function() result = "quit" end)
				while not result do task.wait(0.1) end
				gui:Destroy()
			end)
			shared.MulbaKeyOk = okGui and result == "ok"
		end
	end
end
if not shared.MulbaKeyOk then return end

-- Diagnostic de lancement : une notification à l'écran dit que le script démarre, et la première erreur (rouge en console)
-- des 25 premières secondes s'affiche aussi à l'écran. Si rien ne s'affiche du tout, le script n'a pas pu démarrer.
do
	pcall(function()
		local StarterGui = game:GetService("StarterGui")
		local LogService = game:GetService("LogService")
		local function note(text)
			pcall(function() StarterGui:SetCore("SendNotification", { Title = "Mulba", Text = text, Duration = 7 }) end)
		end
		note("Script lance, chargement...")
		local t0, shown, conn = os.clock(), 0, nil
		conn = LogService.MessageOut:Connect(function(message, kind)
			if os.clock() - t0 > 25 then conn:Disconnect() return end
			if kind == Enum.MessageType.MessageError and shown < 2 then
				shown = shown + 1
				note("Erreur : " .. string.sub(tostring(message), 1, 190))
			end
		end)
	end)
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

-- Nothing is written to the console: the script's own messages go nowhere (only Debug() prints, on request).
local function quietLog() end

local Config = {
	Debug = false, -- true : le script écrit ses messages dans la console (sinon rien n'est affiché)
	Enabled = true, -- ESP
	ToggleKey = Enum.KeyCode.RightShift, -- toggles ESP
	Intro = true, -- effet de lancement : un contour violet fait le tour de l'écran, puis le menu s'ouvre (false = désactivé)
	MaxDistance = 5000, -- studs : au-delà, plus d'ESP ni de chams (réglable dans le menu)
	StreamRadius = 2000, -- téléphone : rayon de chargement demandé (studs)
	HideAllies = false, -- true : cache les coéquipiers ; false (défaut) : ils s'affichent en blanc
	TeamSplit = false, -- (calculé par le script) vrai quand le jeu a plusieurs équipes Roblox
	UseTeamColor = true, -- falls back to EnemyColor when the player has no team
	EnemyColor = Color3.fromRGB(255, 60, 60),
	FillTransparency = 0.85, -- lighter body fill: less of the screen covered on a phone
	OutlineTransparency = 0,
	ShowName = true,
	BarWidth = 2, -- épaisseur des barres vie / armure, en pixels
	BarGap = 5, -- écart entre la box et les barres, en pixels (monte pour les décaler plus à gauche)
	ShowBars = true, -- barres sur le côté gauche de la box : vie (verte) et armure (bleue)
	ArmorAttribute = "", -- nom exact de l'attribut d'armure du jeu (vide = détection automatique par le nom)
	ShowHealth = false, -- health bar removed from the ESP layout
	ShowCornerBox = true,
	ShowSkeleton = true, -- squelette dessiné sur le corps (os reliés, couleur du rôle)
	ShowCardIcon = true, -- pictogramme avec gilet au centre de la fiche
	BoxFixed = false, -- true : la box garde TOUJOURS la même taille à l'écran (de près comme de loin) ; false : elle grossit de près et rétrécit de loin
	BoxFixedPc = 48, -- hauteur de la box en pixels sur PC quand BoxFixed = true
	BoxFixedMobile = 37, -- idem sur téléphone
	ChamsColor = "Role", -- couleur des chams : Role (celle du rôle) ou un nom de la palette
	SkeletonColor = "Violet", -- couleur du squelette : Role ou un nom de la palette
	UserSkel = 1, -- réglage du menu : épaisseur du squelette en pixels
	UserBoxW = 1, -- réglage du menu : taille de la box (x)
	UserBoxH = 1, -- réglage du menu : hauteur de la box (x)
	UserTracer = 1, -- réglage du menu : épaisseur du tracer (x)
	BoxScalePc = 1.0, -- PC : 1 = la box épouse le joueur (tête aux pieds, petite marge) ; plus haut = plus grande
	BoxScaleMobile = 1.0, -- idem sur téléphone -- PC : la box fait ce nombre de fois la taille du perso à l'écran (monte pour agrandir, descend pour réduire)
	BoxHeightRatioMobile = 0.72, -- idem sur téléphone (1 = comme avant ; plus bas = moins haute)
	BoxHeightRatio = 0.8, -- hauteur de la box par rapport à avant (1 = comme avant ; plus bas = moins haute, la largeur ne change pas)
	BoxMinPc = 30, -- PC : hauteur minimale de la box (un joueur très loin garde une petite box lisible)
	BoxMinMobile = 32, -- idem sur téléphone
	BoxHeight = 4000, -- plafond (très haut : la box suit le joueur sans être bloquée de près) -- hauteur MAXIMALE de la box ESP sur PC, en pixels (de loin elle suit la taille du perso, de près elle ne dépasse pas ça)
	BoxHeightMobile = 4000, -- idem sur téléphone
	ShowCard = true, -- (toujours actif, plus d'option dans le menu) fiche joueur : REMPLACE l'ancien ESP (surbrillance, nom, distance, icônes, inventaire) ; décocher pour le retrouver : cadre plein, [RÔLE] [état] au-dessus, arme en dessous, pictogramme au centre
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
		Civilian = Color3.fromRGB(175, 70, 255), -- citoyen : violet (celui de base)
	},
	-- Rôles : afficher / cacher chaque groupe + choisir sa couleur (menu ESP). Palette = { clair, foncé } pour l'effet animé.
	ShowRoleCriminal = true, ShowRoleCivilian = true, ShowRolePolice = true, ShowRoleTeam = true,
	ShowChams = false, -- chams : le perso est rempli de la couleur de son rôle, visible à travers les murs
	ChamsFill = 0.1, -- transparence du remplissage des chams (0 = opaque, 1 = invisible)
	ShowTracer = false, -- ligne du bas de l'écran vers chaque joueur
	NameTracer = "Role", -- "Role" (couleur du rôle) ou un nom de RolePalette
	NameHealth = "Vert", -- couleur de la barre de vie
	NameRoleCriminal = "Rouge", NameRoleCivilian = "Violet", NameRolePolice = "Bleu", NameRoleTeam = "Blanc",
	RolePalette = {
		Violet = { Color3.fromRGB(215, 140, 255), Color3.fromRGB(110, 35, 200) },
		Bleu = { Color3.fromRGB(150, 200, 255), Color3.fromRGB(20, 70, 200) },
		Rouge = { Color3.fromRGB(255, 140, 140), Color3.fromRGB(190, 15, 15) },
		Vert = { Color3.fromRGB(150, 255, 170), Color3.fromRGB(10, 140, 50) },
		Jaune = { Color3.fromRGB(255, 245, 150), Color3.fromRGB(200, 150, 0) },
		Orange = { Color3.fromRGB(255, 200, 130), Color3.fromRGB(210, 90, 0) },
		Rose = { Color3.fromRGB(255, 170, 225), Color3.fromRGB(200, 40, 130) },
		Cyan = { Color3.fromRGB(150, 255, 255), Color3.fromRGB(0, 130, 170) },
		Blanc = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(95, 105, 130) },
	},
	ShowWeapon = true, -- weapon icons (primary + secondary, from the RREq_weapon_0 / _1 attributes) under the distance
	ShowInventory = false, -- (option retirée du menu) inventory centred beneath the equipped weapon icons
	InventoryMaxItems = 12, -- most different items drawn
	MoneyItemsScale = 0.4, -- multiplicateur de la part « objets » de l'estimation (1 = valeur brute du jeu, plus bas = estimation plus basse)
	MoneyIncludeItems = true, -- true : estimation = argent liquide + valeur des objets de l'inventaire (approximatif) ; false : argent liquide seulement (exact, mais rien d'affiché si le joueur n'a pas de liquide)
	ShowMoneyEstimate = true, -- estimation de l'argent de l'inventaire au-dessus du pseudo (tous les rôles)
	MoneyMin = 1, -- montant minimal affiché (1 = tout ce qui n'est pas vide)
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
	TankModelId = 0, -- id d'un modèle de char du catalogue Roblox (Creator Store, gratuit) ; 0 = char dessiné par le script
	TankModelYaw = 0, -- rotation du modèle en degrés si son canon ne pointe pas vers l'avant (180 = demi-tour)
	SkyId = 112182890716234, -- ciel du catalogue "Strawberry Cream Cloudlight Sky" (local) ; 0 = ciel d'origine
	-- Si l'asset ne se charge pas : les 6 ids d'images des faces du ciel (dans Studio : sélectionner le Sky > Properties > Skybox*).
	-- Quand les 6 sont renseignés (> 0), le script construit le ciel directement avec eux.
	SkyFaces = { Bk = 0, Dn = 0, Ft = 0, Lf = 0, Rt = 0, Up = 0 },
	SpinSkin = false, -- (plus d'option dans le menu : coupé) -- ton perso tourne sur lui-même à l'écran (visuel local, ta direction réelle ne change pas)
	SpinReal = false, -- le spin tourne ton vrai corps (HumanoidRootPart) : les autres joueurs le voient, mais ta direction change aussi
	SpinStopAnims = true, -- pendant le spin, coupe les animations jouées sur ton perso (sinon une animation de caméra/visée remet le corps droit, seul le sac tourne)
	SpinOnlyIdle = true, -- le vrai spin ne tourne que quand tu ne marches pas : en marchant, le serveur te recale en arrière
	SpinSpeed = 28, -- radians par seconde (28 = environ 4,5 tours par seconde)
	DarkGame = true, -- assombrit légèrement le jeu (filtre d'image local, rien n'est envoyé au serveur)
	CarSoundId = 0, -- id audio du nouveau bruit de voiture (Creator Store, ex. un moteur de char) ; 0 = bruit d'origine
	CarSoundPreset = "Buzz", -- son de secours quand CarSoundId = 0 : un preset de GUN_SOUNDS (Buzz, Bruh, Osu, Vine, Bubble, Tick...) ; "Off" = bruit d'origine
	CarSoundVolume = 1.2, -- volume du nouveau bruit
	VehicleStyle = "Char", -- style du véhicule vu chez toi : Char, Sport, Camion, Fourgon ou Mix (un style par véhicule)
	FlyCar = false, -- vol du véhicule dans lequel tu es assis (Espace = monter, Ctrl gauche = descendre)
	FlyCarTurn = true, -- la voiture tourne avec la caméra pendant le fly
	FlyCarSpeed = 90, -- vitesse de vol en studs par seconde
	FlyFoot = false, -- vol à pied (Espace / saut = monter, Ctrl gauche = descendre), même vitesse que le vol véhicule
	FlyFootSpeed = 90, -- studs par seconde
	FlipSelf = false, -- perso retourné à l'envers pour les autres joueurs ; toi, tu te vois normal (copie locale de ton perso)
	FlipMaxSpeed = 25, -- plafond de vitesse de ta copie pendant le flip (studs par seconde)
	FlipSprintMult = 1.85, -- sprint pendant le flip : si le jeu n'accélère pas ton vrai perso, la copie va à (vitesse normale x ceci) tant que Maj / L3 est tenu
	FlipSpin = true, -- le perso retourné tourne sur lui-même (vu par les autres)
	FlipSpinSpeed = 16, -- radians par seconde
	FlipLift = -2.1, -- hauteur du perso à l'envers par rapport à la position debout (négatif = la tête s'enfonce dans le sol, vu par les autres)
	KoCar = false, -- quand tu es KO (attribut RRState = "Knocked") : ta voiture est placée à côté de toi ; une fois assis, le fly véhicule s'active
	FlyNoclip = true, -- pendant le vol à pied : traverser les murs (collision du perso coupée, côté client)
	UiMode = "Auto", -- plateforme : Auto (détectée), PC (menu à gauche au milieu) ou Mobile (menu plus petit, au milieu de l'écran) ; même interface
	MobileScale = nil, -- taille du menu sur mobile (ex. 0.45) ; nil = automatique, plus petit qu'avant
	CarGalaxy = true, -- la voiture (vraie voiture, ou char/sport/camion dessiné) est recouverte de la texture galaxie
	TankCar = false, -- (désactivé par défaut) quand tu es dans un véhicule, tu le vois comme un char d'assaut (visuel local, le serveur ne reçoit rien)
	StayUpright = false, -- (plus d'option dans le menu) -- ton perso reste droit (pas d'inclinaison de course/saut) : visuel local, le serveur ne reçoit rien
	-- parties du bundle catalogue "Monkey" (roblox.com/bundles/1600602) : jambe G, torse, bras G, jambe D, bras D, tête dynamique.
	-- Vide ({}) = corps de singe dessiné par le script.
	PigeonSuitId = 81740219970457, -- "Streetwear Drip Pigeon Suit" (catalogue Roblox) : prioritaire sur le singe ; 0 = singe
	MonkeyHeadAssetId = 82172756125814, -- "Monkey - Dynamic Head" : sa première pièce mesh est posée sur ta tête, quel que soit son nom
	MonkeyAssetIds = { 77785391542216, 102017677756094, 140291542106279, 124813394693038, 87098788979192, 82172756125814 },
	SkinColor = "Galaxy", -- couleur du skin local : Galaxy (animé), Noir, Violet, Rouge, Bleu, Vert, Blanc, Or, Rose, Arc-en-ciel
	GalaxyHideAccessories = true, -- skin Galaxy : casque, cheveux et accessoires cachés chez toi (ils faisaient des blocs)
	GalaxyOnlyBody = true, -- skin Galaxy : seul le corps est visible (gilet, plaques, sac et objets collés au perso cachés chez toi)
	GalaxyTextureId = 0, -- (facultatif) id d'une image de galaxie déjà envoyée sur Roblox ; 0 = image intégrée au script
	BlackSkin = false, -- (plus d'option dans le menu : coupé) -- ton skin entier passe au noir (local) : un Highlight noir opaque recouvre ton perso
	BodySkin = "Normal", -- corps vu chez toi (local) : Normal ou Femme (bundle Roblox "Woman") ; le skin Galaxy se pose par-dessus
	MonkeySkin = false, -- skin de singe original, local (fourrure brune, museau, oreilles, queue) : appliqué dès le lancement
	SelfGhost = false, -- (plus d'option dans le menu) -- rend ton propre perso transparent avec une teinte violet/noir (visible seulement chez toi)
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
Config.Log = function(...)
	if Config.Debug == true then print(...) end
end

-- Device-specific ESP sizing, calculated once at startup.
-- Touch-only devices use compact visuals; keyboard/mouse devices use larger visuals.
-- The scale function is not serialized by the existing config system.
do
	local mobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled and not UserInputService.MouseEnabled
	local scale = mobile and 0.9 or 1.5
	Config.EspMobile = mobile -- téléphone détecté (sert à réduire la box)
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
Config.Log("[ESP] etape 1/4 : demarrage")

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
	if entry.TracerLine then
		entry.TracerLine:Destroy()
	end
	if entry.ChamsHl then pcall(function() entry.ChamsHl:Destroy() end) entry.ChamsHl = nil end
	if entry.ChamsMap then
		for _, ad in pairs(entry.ChamsMap) do pcall(function() ad:Destroy() end) end
		entry.ChamsMap = nil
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
	if entry.SkelFrame then
		entry.SkelFrame:Destroy()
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

	-- Fiche joueur (style de la capture) : cadre plein + fond léger, étiquette [RÔLE] [état] au-dessus, nom de l'arme
	-- dessous, petit pictogramme de personnage au centre. Le pictogramme est dessiné ici avec des rectangles (ce n'est pas
	-- l'image du jeu).
	local cardFill = Instance.new("Frame")
	cardFill.Name = "CardFill"
	cardFill.Size = UDim2.fromScale(1, 1)
	cardFill.BackgroundTransparency = 1 -- intérieur vide : aucune couleur dedans, seulement le contour
	cardFill.BackgroundColor3 = Color3.new(1, 1, 1)
	cardFill.BorderSizePixel = 0
	cardFill.Visible = false
	cardFill.Parent = cornerBox
	local cardStroke = Instance.new("UIStroke")
	cardStroke.Thickness = 2
	cardStroke.Color = Color3.new(1, 1, 1) -- la couleur vient du dégradé (même effet que le cercle FOV et les boutons)
	cardStroke.Transparency = 0
	cardStroke.Parent = cardFill
	local cardEdge = Instance.new("UIGradient")
	cardEdge.Name = "CardEdge"
	cardEdge.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(215, 140, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(110, 35, 200)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(215, 140, 255)),
	})
	cardEdge.Parent = cardStroke

	-- Barres sur le côté gauche de la box : vie (verte) et armure (bleue), remplies de bas en haut, avec un dégradé animé dedans.
	local function makeBar(slot, light, dark)
		local width, gap = math.max(1, tonumber(Config.BarWidth) or 2), math.max(0, tonumber(Config.BarGap) or 5) -- barres fines (Config.BarWidth) ; écart avec la box (Config.BarGap), en pixels
		local bar = Instance.new("Frame")
		bar.AnchorPoint = Vector2.new(0, 0)
		bar.Size = UDim2.new(0, width, 1, 0)
		bar.Position = UDim2.new(0, -(gap + slot * width + (slot - 1) * 2), 0, 0)
		bar.BackgroundColor3 = Color3.new(0, 0, 0)
		bar.BackgroundTransparency = 0.35
		bar.BorderSizePixel = 0
		bar.ClipsDescendants = true
		bar.Visible = false
		bar.Parent = cornerBox
		local fill = Instance.new("Frame")
		fill.AnchorPoint = Vector2.new(0, 1)
		fill.Position = UDim2.new(0, 0, 1, 0)
		fill.Size = UDim2.new(1, 0, 1, 0)
		fill.BackgroundColor3 = Color3.new(1, 1, 1) -- la couleur vient du dégradé
		fill.BorderSizePixel = 0
		fill.Parent = bar
		local grad = Instance.new("UIGradient")
		grad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, light),
			ColorSequenceKeypoint.new(0.5, dark),
			ColorSequenceKeypoint.new(1, light),
		})
		grad.Parent = fill
		return bar, fill, grad
	end
	local healthBar, healthFill, healthGrad = makeBar(1, Color3.fromRGB(150, 255, 170), Color3.fromRGB(20, 150, 60))
	local armorBar, armorFill, armorGrad = makeBar(2, Color3.fromRGB(150, 210, 255), Color3.fromRGB(20, 80, 210))

	local function cardTag(anchor, position)
		local tag = Instance.new("TextLabel")
		tag.AnchorPoint = anchor
		tag.Position = position
		tag.AutomaticSize = Enum.AutomaticSize.XY
		tag.Size = UDim2.fromOffset(0, 0)
		tag.BackgroundTransparency = 1 -- pas de fond noir (comme la fiche verte)
		tag.TextStrokeTransparency = 0.25
		tag.BorderSizePixel = 0
		tag.Font = Enum.Font.GothamBold
		tag.TextSize = Config.EspPixel(9)
		tag.Text = ""
		tag.Visible = false
		tag.Parent = cornerBox
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = UDim.new(0, Config.EspPixel(3))
		pad.PaddingRight = UDim.new(0, Config.EspPixel(3))
		pad.PaddingTop = UDim.new(0, Config.EspPixel(1))
		pad.PaddingBottom = UDim.new(0, Config.EspPixel(1))
		pad.Parent = tag
		return tag
	end
	local cardTop = cardTag(Vector2.new(0, 1), UDim2.new(0, Config.EspPixel(15), 0, -Config.EspPixel(2)))
	-- pastille à gauche de l'étiquette (comme sur la capture)
	local cardBadge = Instance.new("Frame")
	cardBadge.AnchorPoint = Vector2.new(0, 1)
	cardBadge.Position = UDim2.new(0, 0, 0, -Config.EspPixel(2))
	cardBadge.Size = UDim2.fromOffset(Config.EspPixel(13), Config.EspPixel(13))
	cardBadge.BackgroundColor3 = Color3.new(0, 0, 0)
	cardBadge.BackgroundTransparency = 0.3
	cardBadge.BorderSizePixel = 0
	cardBadge.Visible = false
	cardBadge.Parent = cornerBox
	local cardBadgeStroke = Instance.new("UIStroke")
	cardBadgeStroke.Thickness = 1
	cardBadgeStroke.Parent = cardBadge
	local cardBadgeDot = Instance.new("Frame")
	cardBadgeDot.AnchorPoint = Vector2.new(0.5, 0.5)
	cardBadgeDot.Position = UDim2.fromScale(0.5, 0.5)
	cardBadgeDot.Size = UDim2.fromScale(0.45, 0.45)
	cardBadgeDot.BorderSizePixel = 0
	cardBadgeDot.Parent = cardBadge
	local cardBadgeCorner = Instance.new("UICorner")
	cardBadgeCorner.CornerRadius = UDim.new(0.5, 0)
	cardBadgeCorner.Parent = cardBadgeDot
	-- distance juste sous la box (même dégradé animé que le pseudo, selon le rôle) ; le nom de l'arme passe en dessous
	local cardDist = cardTag(Vector2.new(0.5, 0), UDim2.new(0.5, 0, 1, Config.EspPixel(2)))
	cardDist.TextSize = Config.EspPixel(7)
	cardDist.TextColor3 = Color3.new(1, 1, 1)
	local distEdge = Instance.new("UIGradient")
	distEdge.Name = "DistEdge"
	distEdge.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(215, 140, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(150, 70, 235)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(215, 140, 255)),
	})
	distEdge.Parent = cardDist
	local cardWeapon = cardTag(Vector2.new(0.5, 0), UDim2.new(0.5, 0, 1, Config.EspPixel(2) + Config.EspPixel(11)))
	cardWeapon.TextColor3 = Color3.fromRGB(185, 90, 255)
	cardWeapon.TextSize = Config.EspPixel(7)
	-- image de l'arme (feuille d'images du jeu) à gauche du nom, sous la box
	local cardWeaponImg = Instance.new("ImageLabel")
	cardWeaponImg.AnchorPoint = Vector2.new(1, 0.5)
	cardWeaponImg.Position = UDim2.new(0, -Config.EspPixel(3), 0.5, 0)
	cardWeaponImg.Size = UDim2.fromOffset(Config.EspPixel(20), Config.EspPixel(11))
	cardWeaponImg.BackgroundTransparency = 1
	cardWeaponImg.ScaleType = Enum.ScaleType.Fit
	cardWeaponImg.Visible = false
	cardWeaponImg.Parent = cardWeapon

	local cardIcon = Instance.new("Frame")
	cardIcon.Name = "CardIcon"
	cardIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	cardIcon.Position = UDim2.fromScale(0.5, 0.5)
	cardIcon.BackgroundTransparency = 1
	cardIcon.Visible = false
	cardIcon.Parent = cornerBox
	local cardIconParts = {}
	-- pictogramme gilet pare-balles en traits fins (couleur du rôle), dessiné ici ; les traits sont placés dans updateCornerBox
	local cardVestParts = {}
	local cardIconSegs = {
		{ 0.18, 0.04, 0.38, 0.04 }, { 0.38, 0.04, 0.50, 0.22 }, { 0.50, 0.22, 0.62, 0.04 }, { 0.62, 0.04, 0.82, 0.04 },
		{ 0.18, 0.04, 0.10, 0.40 }, { 0.82, 0.04, 0.90, 0.40 }, { 0.10, 0.40, 0.50, 0.96 }, { 0.90, 0.40, 0.50, 0.96 },
		{ 0.50, 0.22, 0.50, 0.96 }, { 0.30, 0.52, 0.50, 0.78 }, { 0.70, 0.52, 0.50, 0.78 },
	}
	for _ = 1, #cardIconSegs do
		local line = Instance.new("Frame")
		line.AnchorPoint = Vector2.new(0.5, 0.5)
		line.BorderSizePixel = 0
		line.Parent = cardIcon
		table.insert(cardVestParts, line)
	end

	-- Pseudo bien au-dessus du perso (au-dessus de l'étiquette [RÔLE] [état]).
	local cardName = Instance.new("TextLabel")
	cardName.AnchorPoint = Vector2.new(0.5, 1)
	cardName.Position = UDim2.new(0.5, 0, 0, -Config.EspPixel(3))
	cardName.AutomaticSize = Enum.AutomaticSize.XY
	cardName.Size = UDim2.fromOffset(0, 0)
	cardName.TextXAlignment = Enum.TextXAlignment.Center
	cardName.BackgroundTransparency = 1
	cardName.Font = Enum.Font.GothamBold
	cardName.TextSize = Config.EspPixel(7)
	cardName.TextStrokeTransparency = 0.3
	cardName.TextColor3 = Color3.new(1, 1, 1) -- la couleur vient du dégradé animé (selon le rôle), comme la box
	local nameEdge = Instance.new("UIGradient")
	nameEdge.Name = "NameEdge"
	nameEdge.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(215, 140, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(110, 35, 200)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(215, 140, 255)),
	})
	nameEdge.Parent = cardName
	cardName.Text = ""
	cardName.Visible = false
	cardName.Parent = cornerBox

	-- estimation de l'argent de l'inventaire, juste au-dessus du pseudo (pas d'icône, même dégradé animé que la box)
	local cardMoney = cardTag(Vector2.new(0.5, 1), UDim2.new(0.5, 0, 0, -(Config.EspPixel(3) + Config.EspPixel(11))))
	cardMoney.TextSize = Config.EspPixel(7)
	cardMoney.TextColor3 = Color3.new(1, 1, 1)
	local moneyEdge = Instance.new("UIGradient")
	moneyEdge.Name = "MoneyEdge"
	moneyEdge.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(215, 140, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(150, 70, 235)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(215, 140, 255)),
	})
	moneyEdge.Parent = cardMoney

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
		CardFill = cardFill,
		CardStroke = cardStroke,
		HealthBar = healthBar, HealthFill = healthFill, HealthGrad = healthGrad,
		ArmorBar = armorBar, ArmorFill = armorFill, ArmorGrad = armorGrad,
		Player = player,
		CardTop = cardTop,
		CardWeapon = cardWeapon,
		CardDist = cardDist,
		CardMoney = cardMoney,
		CardIcon = cardIcon,
		CardIconParts = cardIconParts,
		CardName = cardName,
		CardVestParts = cardVestParts,
		CardWeaponImg = cardWeaponImg,
		CardIconSegs = cardIconSegs,
		CardBadge = cardBadge,
		CardBadgeStroke = cardBadgeStroke,
		CardBadgeDot = cardBadgeDot,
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

	-- Construit l'ESP d'un perso sans doublon ; une erreur est affichée et sera retentée par la surveillance plus bas.
	conns.kick = function(character)
		if conns.busy then
			return
		end
		conns.busy = true
		task.spawn(function()
			local ok, err = pcall(buildVisuals, player, character)
			conns.busy = nil
			if not ok then
				Config.Log("[ESP] fiche de " .. player.Name .. " : " .. tostring(err))
			end
		end)
	end

	table.insert(conns, player.CharacterAdded:Connect(function(character)
		conns.kick(character)
	end))
	table.insert(conns, player.CharacterRemoving:Connect(function()
		clearVisuals(player)
	end))

	if player.Character then
		conns.kick(player.Character)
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

-- Coéquipier : même équipe Roblox (seulement quand le jeu a vraiment plusieurs équipes : Config.TeamSplit, tenu à jour
-- plus bas) ou même groupe / clan (RRParty, RRClan : mêmes attributs que pour le silent aim).
local function isAlly(player)
	if Config.TeamSplit and localPlayer.Team ~= nil and player.Team == localPlayer.Team then
		return true
	end
	for _, name in ipairs(Config.SilentAimFriendAttributes) do
		local mine = localPlayer:GetAttribute(name)
		if mine ~= nil and mine ~= "" and mine ~= 0 and mine == player:GetAttribute(name) then
			return true
		end
	end
	return false
end

local chamsDraw = function(entry, root, vivid) -- (hors de la boucle principale : trop de variables locales sinon)
		-- silhouette : un volume par pièce du corps (forme du perso). Si seule la racine d'un joueur lointain est chargée,
		-- une silhouette humaine (tête, torse, bras, jambes) est dessinée autour de la racine. Tout est sous workspace (visible à travers les murs)
		local camParent = workspace.CurrentCamera or workspace
		if entry.Highlight.Parent ~= camParent and not entry.HlMoved then
			entry.HlMoved = pcall(function() entry.Highlight.Parent = camParent end)
		end
		-- deuxième Highlight rangé DANS le perso (méthode la plus fiable : il colore le modèle qui le contient)
		local hl = entry.ChamsHl
		if not hl or not hl.Parent then
			hl = Instance.new("Highlight")
			hl.Name = "EspChamsHl"
			hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			entry.ChamsHl = hl
			if not entry.ChamsLogged then
				entry.ChamsLogged = true
				Config.Log("[ESP] chams : highlight cree pour " .. tostring(entry.Player and entry.Player.Name))
			end
		end
		if entry.Character and hl.Parent ~= entry.Character then hl.Parent = entry.Character end
		hl.Adornee = entry.Character
		hl.FillColor = vivid
		hl.OutlineColor = vivid
		hl.FillTransparency = math.clamp(tonumber(Config.ChamsFill) or 0.1, 0, 1)
		hl.OutlineTransparency = 0
		hl.Enabled = true
		local want, nParts = {}, 0
		local ch = entry.Character
		if ch then
			for _, p in ipairs(ch:GetChildren()) do
				if p:IsA("BasePart") and p ~= root and p.Name ~= "HumanoidRootPart" then
					nParts = nParts + 1
					want[p] = { p, p.Size, CFrame.new() }
				end
			end
		end
		if nParts >= 3 then
			-- corps chargé : le vrai chams (Highlight, suit tous les détails du perso) suffit ; les volumes ne servent qu'aux joueurs lointains
			if entry.ChamsMap then
				for _, ad in pairs(entry.ChamsMap) do pcall(function() ad:Destroy() end) end
				entry.ChamsMap = nil
			end
			return
		end
		if nParts < 3 then
			want = {
				tete = { root, Vector3.new(1.2, 1.2, 1.2), CFrame.new(0, 1.7, 0) },
				torse = { root, Vector3.new(2, 2, 1), CFrame.new(0, 0, 0) },
				brasG = { root, Vector3.new(1, 2, 1), CFrame.new(-1.5, 0, 0) },
				brasD = { root, Vector3.new(1, 2, 1), CFrame.new(1.5, 0, 0) },
				jambeG = { root, Vector3.new(1, 2, 1), CFrame.new(-0.5, -2, 0) },
				jambeD = { root, Vector3.new(1, 2, 1), CFrame.new(0.5, -2, 0) },
			}
		end
		local map = entry.ChamsMap
		if not map then map = {} entry.ChamsMap = map end
		for key, ad in pairs(map) do
			if not want[key] then pcall(function() ad:Destroy() end) map[key] = nil end
		end
		local ctransp = math.clamp(math.max(tonumber(Config.ChamsFill) or 0.1, 0.15), 0, 1)
		for key, spec in pairs(want) do
			local ad = map[key]
			if not ad then
				ad = Instance.new("BoxHandleAdornment")
				ad.Name = "EspChams"
				ad.AlwaysOnTop = true
				ad.ZIndex = 1
				map[key] = ad
			end
			if ad.Parent ~= camParent then ad.Parent = camParent end
			ad.Adornee = spec[1]
			-- taille d'écran fixe : au-delà de 60 studs la silhouette grandit avec la distance, donc elle garde l'apparence qu'elle a à 60 studs
			local f = math.clamp((tonumber(entry.LastDist) or 60) / 60, 1, 60)
			ad.Size = spec[2] * f
			ad.CFrame = CFrame.new(spec[3].Position * f)
			ad.Color3 = vivid
			ad.Transparency = ctransp
			ad.Visible = true
		end
end

local function setVisible(entry, visible)
	local card = Config.ShowCard == true and entry.CardFill ~= nil
	if not visible and entry.SkelFrame then entry.SkelFrame.Visible = false end
	entry.Highlight.Enabled = visible and (Config.ShowChams == true or not card)
	if not visible then entry.CornerBox.Visible = false end
	if not visible and entry.TracerLine then entry.TracerLine.Visible = false end
	if not visible and entry.ChamsMap then for _, ad in pairs(entry.ChamsMap) do ad.Visible = false end end
	if not visible and entry.ChamsHl then entry.ChamsHl.Enabled = false end
	entry.Gui.Enabled = visible and not card
	if not visible then
		entry.GuiBottom.Visible = false
		entry.GuiInv.Visible = false
	end
end

-- Project the character bounds onto the screen, then draw only short corner strokes.
local function updateCornerBox(entry, camera, color)
	local box = entry.CornerBox
	local card = Config.ShowCard == true and entry.CardFill ~= nil
	local left, top, w, h
	if card then
		-- fiche : box centrée sur le perso, à la taille réelle du perso (plafonnée).
		-- Seul le centre du perso est projeté : plus de box qui disparaît quand un coin de ses dimensions passe derrière la caméra.
		local rootPos = entry.Root.Position
		local p = camera:WorldToViewportPoint(rootPos)
		local view = camera.ViewportSize
		-- Hauteur = taille réelle du perso à l'écran (tête -> pieds), mais jamais au-dessus d'un plafond fixe :
		-- la box suit le perso de loin et ne devient jamais énorme de près (BoxHeight / BoxHeightMobile = plafond, en pixels).
		local maxH = math.max(12, math.floor(Config.EspMobile and (tonumber(Config.BoxHeightMobile) or 4000) or (tonumber(Config.BoxHeight) or 4000)))
		local bh = maxH
		local topP = camera:WorldToViewportPoint(rootPos + Vector3.new(0, 3.2, 0))
		local botP = camera:WorldToViewportPoint(rootPos - Vector3.new(0, 3.4, 0))
		if Config.BoxFixed ~= false then
			bh = math.max(12, math.floor(Config.EspMobile and (tonumber(Config.BoxFixedMobile) or 80) or (tonumber(Config.BoxFixedPc) or 200)))
		elseif topP.Z > 0.05 and botP.Z > 0.05 then
			bh = math.clamp(math.floor(math.abs(botP.Y - topP.Y) * (Config.EspMobile and (tonumber(Config.BoxScaleMobile) or 1) or (tonumber(Config.BoxScalePc) or 1)) + 0.5), math.min(maxH, Config.EspMobile and (tonumber(Config.BoxMinMobile) or 32) or (tonumber(Config.BoxMinPc) or 30)), maxH) -- suit la taille du perso, avec un minimum et un plafond
		end
		if p.Z <= 0.05 or p.X < -bh or p.Y < -bh or p.X > view.X + bh or p.Y > view.Y + bh then
			box.Visible = false
			entry.GuiBottom.Visible = false
			entry.GuiInv.Visible = false
			return
		end
		bh = math.max(8, math.floor(bh * (tonumber(Config.UserBoxW) or 1) + 0.5)) -- réglage « Taille box » du menu
		-- hauteur = bh x BoxHeightRatio (box moins haute) ; la largeur, elle, garde la taille calculée sur bh (inchangée)
		h = math.max(8, math.floor(bh * (Config.EspMobile and (tonumber(Config.BoxHeightRatioMobile) or 0.65) or (tonumber(Config.BoxHeightRatio) or 0.8)) * (tonumber(Config.UserBoxH) or 1) + 0.5))
		-- rectangle en hauteur ; plus étroit pour les petites boxes (joueurs lointains) : elles se chevauchent moins entre elles
		w = math.max(3, math.floor(bh * (0.46 + 0.12 * math.clamp((bh - 60) / 100, 0, 1)))) -- 0,46 pour les petites boxes, 0,58 à partir de 160 px (progressif : pas de saut)
		left = math.floor(p.X - w / 2)
		top = math.floor(p.Y - h / 2)
	else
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
		w, h = math.floor(maxX - minX + 4), math.floor(maxY - minY + 4)
		if w < 4 or h < 4 or maxX < 0 or maxY < 0 or minX > camera.ViewportSize.X or minY > camera.ViewportSize.Y then
			box.Visible = false
			entry.GuiBottom.Visible = false
			entry.GuiInv.Visible = false
			return
		end
		left, top = math.floor(minX - 2), math.floor(minY - 2)
	end
	-- avec la fiche, le nom de l'arme occupe la ligne sous le cadre : la distance et l'inventaire descendent d'autant
	local bottomAnchor = UDim2.fromOffset(left + w / 2, top + h + Config.EspPixel(5))
	entry.GuiBottom.Position = bottomAnchor
	entry.GuiInv.Position = bottomAnchor
	entry.GuiBottom.Visible = not card
	entry.GuiInv.Visible = Config.ShowInventory and not card
	box.Position = UDim2.fromOffset(left, top)
	box.Size = UDim2.fromOffset(w, h)
	for _, line in ipairs(entry.CornerLines) do line.Visible = not card end
	entry.CardFill.Visible = card
	-- fiche réduite à la box violet/noir : textes, pastille et pictogramme masqués
	entry.CardIcon.Visible = false
	entry.CardName.Visible = card and Config.ShowName ~= false and entry.CardName.Text ~= ""
	entry.CardBadge.Visible = false
	entry.CardTop.Visible = false
	entry.CardWeapon.Visible = card and entry.CardWeapon.Text ~= ""
	if card then
		local edge = entry.CardStroke:FindFirstChild("CardEdge")
		if edge then
			edge.Rotation = (os.clock() * 150) % 360 -- le dégradé tourne (150°/s), comme le cercle FOV
			local grp = entry.IsAlly and "Team" or entry.Role == "Police" and "Police" or entry.Role == "Criminal" and "Criminal" or "Civilian"
			local roleKey = grp .. tostring(Config["NameRole" .. grp])
			if entry.CardRoleKey ~= roleKey then
				entry.CardRoleKey = roleKey
				-- police : bleu ; criminel : rouge ; citoyen (et sans rôle) : violet. Même effet animé pour les trois.
				local pal = Config.RolePalette[Config["NameRole" .. grp]] or Config.RolePalette.Violet
				local light, dark = pal[1], pal[2]
				edge.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, light),
					ColorSequenceKeypoint.new(0.5, dark),
					ColorSequenceKeypoint.new(1, light),
				})
				-- même couleur et même effet pour le pseudo (milieu un peu éclairci pour rester lisible)
				local nameEdge = entry.CardName:FindFirstChild("NameEdge")
				local distEdge = entry.CardDist:FindFirstChild("DistEdge")
				local moneyEdge = entry.CardMoney:FindFirstChild("MoneyEdge")
				local mid = dark:Lerp(light, 0.35)
				local fadeSeq = ColorSequence.new({
					ColorSequenceKeypoint.new(0, light),
					ColorSequenceKeypoint.new(0.5, mid),
					ColorSequenceKeypoint.new(1, light),
				})
				if nameEdge then nameEdge.Color = fadeSeq end
				if distEdge then distEdge.Color = fadeSeq end
				if moneyEdge then moneyEdge.Color = fadeSeq end
			end
			local nameEdge = entry.CardName:FindFirstChild("NameEdge")
			if nameEdge then nameEdge.Rotation = edge.Rotation end
			local distEdge = entry.CardDist:FindFirstChild("DistEdge")
			if distEdge then distEdge.Rotation = edge.Rotation end
			local moneyEdge = entry.CardMoney:FindFirstChild("MoneyEdge")
			if moneyEdge then moneyEdge.Rotation = edge.Rotation end
		end
		if entry.CardColor ~= color then
			entry.CardColor = color
			entry.CardStroke.Color = Color3.new(1, 1, 1)
			for _, part in ipairs(entry.CardVestParts) do part.BackgroundColor3 = color end
			entry.CardBadgeStroke.Color = color
			entry.CardBadgeDot.BackgroundColor3 = color
		end
		-- distance sous la box
		local distText = string.format("%dm", math.floor((camera.CFrame.Position - entry.Root.Position).Magnitude))
		if entry.CardDist.Text ~= distText then entry.CardDist.Text = distText end
		entry.CardDist.Visible = Config.ShowDistance ~= false
		entry.CardMoney.Visible = Config.ShowMoneyEstimate ~= false and entry.CardMoney.Text ~= ""
		-- barres vie / armure
		local showBars = Config.ShowBars ~= false
		entry.HealthBar.Visible = showBars
		entry.ArmorBar.Visible = false
		if showBars then
			local clock = os.clock()
			local hum = entry.Humanoid
			local maxHp = hum.MaxHealth > 0 and hum.MaxHealth or 100
			entry.HealthFill.Size = UDim2.new(1, 0, math.clamp(hum.Health / maxHp, 0, 1), 0)
			entry.HealthGrad.Rotation = (clock * 150) % 360
			if entry.HealthColorName ~= Config.NameHealth then
				entry.HealthColorName = Config.NameHealth
				local pal = Config.RolePalette[Config.NameHealth] or Config.RolePalette.Vert
				entry.HealthGrad.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, pal[1]),
					ColorSequenceKeypoint.new(0.5, pal[2]),
					ColorSequenceKeypoint.new(1, pal[1]),
				})
			end
			-- armure : l'attribut numérique dont le nom contient armor / armour / shield / kevlar / vest (sur le perso, l'humanoïde
			-- ou le joueur), ou celui nommé dans Config.ArmorAttribute. Aucune valeur inventée : sans attribut trouvé, pas de barre bleue.
			if clock - (entry.ArmorScan or 0) > 2 then
				entry.ArmorScan = clock
				entry.ArmorSrc, entry.ArmorName, entry.ArmorMax = nil, nil, nil
				local custom = tostring(Config.ArmorAttribute or "")
				for _, src in ipairs({ entry.Character, hum, entry.Player }) do
					if src and not entry.ArmorName then
						for name, value in pairs(src:GetAttributes()) do
							local lowered = string.lower(name)
							local match = custom ~= "" and name == custom
								or (custom == "" and type(value) == "number" and not string.find(lowered, "max", 1, true)
									and (string.find(lowered, "armor", 1, true) or string.find(lowered, "armour", 1, true)
										or string.find(lowered, "shield", 1, true) or string.find(lowered, "kevlar", 1, true)
										or string.find(lowered, "vest", 1, true)))
							if match and type(value) == "number" then
								entry.ArmorSrc, entry.ArmorName = src, name
								entry.ArmorMax = tonumber(src:GetAttribute(name .. "Max") or src:GetAttribute("Max" .. name))
								break
							end
						end
					end
				end
			end
			if not entry.ArmorName and not Config.ArmorDumped then
				-- une seule fois : liste des attributs lisibles, pour repérer le nom de l'armure (à mettre dans Config.ArmorAttribute)
				Config.ArmorDumped = true
				for label, src in pairs({ perso = entry.Character, humanoide = hum, joueur = entry.Player }) do
					local names = {}
					for name, value in pairs(src:GetAttributes()) do
						if type(value) == "number" then table.insert(names, name .. "=" .. tostring(value)) end
					end
					Config.Log("[ESP] attributs numeriques (" .. label .. ", " .. entry.Player.Name .. ") : " .. table.concat(names, ", "))
				end
			end
			if entry.ArmorName and entry.ArmorSrc and entry.ArmorSrc.Parent then
				local value = tonumber(entry.ArmorSrc:GetAttribute(entry.ArmorName)) or 0
				local maxValue = entry.ArmorMax or ((value <= 1 and 1) or 100)
				entry.ArmorFill.Size = UDim2.new(1, 0, math.clamp(value / maxValue, 0, 1), 0)
				entry.ArmorGrad.Rotation = (clock * 150) % 360
				entry.ArmorBar.Visible = true
			end
		end
		local iconH = math.clamp(math.floor(h * 0.55), 16, Config.EspPixel(70))
		if entry.CardIconH ~= iconH then
			entry.CardIconH = iconH
			local iw = math.floor(iconH * 0.5)
			entry.CardIcon.Size = UDim2.fromOffset(iw, iconH)
			for i, seg in ipairs(entry.CardIconSegs) do
				local line = entry.CardVestParts[i]
				local x1, y1, x2, y2 = seg[1] * iw, seg[2] * iconH, seg[3] * iw, seg[4] * iconH
				local dx, dy = x2 - x1, y2 - y1
				line.Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2)
				line.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy), 1.5)
				line.Rotation = math.deg(math.atan2(dy, dx))
			end
		end
		box.Visible = true
		-- option « Box » : coupée, seul le cadre (contour) disparaît ; pseudo, distance, argent, arme et barres restent
		entry.CardStroke.Enabled = Config.ShowCornerBox ~= false
		return
	end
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

-- Squelette : os reliés entre les articulations réelles du perso (R15 : tête, cou, épaules, coudes, poignets, hanches, genoux,
-- chevilles ; R6 : tête, torse, bras, jambes). Chaque os est un trait 2D dessiné entre deux points projetés à l'écran.
local function updateSkeleton(entry, camera, color)
	local frame = entry.SkelFrame
	if not frame then
		frame = Instance.new("Frame")
		frame.Name = "Skeleton"
		frame.BackgroundTransparency = 1
		frame.BorderSizePixel = 0
		frame.Size = UDim2.fromScale(1, 1)
		frame.Parent = cornerGui
		entry.SkelFrame = frame
		entry.SkelLines = {}
	end
	local c = entry.SkelCache
	if not (c and c.head.Parent) then
		local ch = entry.Character
		local head = ch:FindFirstChild("Head")
		if not head then frame.Visible = false return end
		c = { head = head }
		if ch:FindFirstChild("UpperTorso") then
			c.r15 = true
			for _, n in ipairs({ "UpperTorso", "LowerTorso", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm", "RightHand",
				"LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot" }) do
				c[n] = ch:FindFirstChild(n)
			end
		elseif ch:FindFirstChild("Torso") then
			for _, n in ipairs({ "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg" }) do c[n] = ch:FindFirstChild(n) end
		else
			frame.Visible = false
			return
		end
		entry.SkelCache = c
	end
	local function top(part, k) return part and part.CFrame:PointToWorldSpace(Vector3.new(0, part.Size.Y * (k or 0.45), 0)) end
	local function bottom(part) return part and part.CFrame:PointToWorldSpace(Vector3.new(0, -part.Size.Y * 0.45, 0)) end
	local bones = {}
	local function bone(a, b) if a and b then bones[#bones + 1] = { a, b } end end
	if c.r15 then
		local neck = top(c.UpperTorso, 0.4)
		local pelvis = c.LowerTorso and c.LowerTorso.Position
		bone(c.head.Position, neck)
		bone(neck, pelvis)
		for _, side in ipairs({ "Left", "Right" }) do
			local shoulder = top(c[side .. "UpperArm"])
			local elbow = top(c[side .. "LowerArm"])
			local wrist = top(c[side .. "Hand"], 0.3)
			bone(neck, shoulder)
			bone(shoulder, elbow)
			bone(elbow, wrist)
			bone(wrist, c[side .. "Hand"] and c[side .. "Hand"].Position)
			local hip = top(c[side .. "UpperLeg"])
			local knee = top(c[side .. "LowerLeg"])
			local ankle = top(c[side .. "Foot"], 0.3)
			bone(pelvis, hip)
			bone(hip, knee)
			bone(knee, ankle)
			bone(ankle, c[side .. "Foot"] and c[side .. "Foot"].Position)
		end
	else
		local neck = top(c.Torso, 0.5)
		local pelvis = bottom(c.Torso)
		bone(c.head.Position, neck)
		bone(neck, pelvis)
		for _, side in ipairs({ "Left", "Right" }) do
			local arm, leg = c[side .. " Arm"], c[side .. " Leg"]
			bone(neck, top(arm, 0.5))
			bone(top(arm, 0.5), bottom(arm))
			bone(pelvis, top(leg, 0.5))
			bone(top(leg, 0.5), bottom(leg))
		end
	end
	local thickness = math.clamp(tonumber(Config.UserSkel) or 1, 1, 8) -- épaisseur du trait (réglage « Taille du squelette », 1 px par défaut)
	local torso = c.LowerTorso or c.Torso
	local center = torso and camera:WorldToViewportPoint(torso.Position)
	if center and center.Z <= 0.05 then center = nil end
	local lines = entry.SkelLines
	-- facteur d'agrandissement : jamais sous x1.5 en hauteur, et plus fort de loin (marge fixe comme la box)
	local fx, fy = 1.2, 1.5
	do
		local minY, maxY = math.huge, -math.huge
		for _, b in ipairs(bones) do
			for k = 1, 2 do
				local q = camera:WorldToViewportPoint(b[k])
				minY, maxY = math.min(minY, q.Y), math.max(maxY, q.Y)
			end
		end
		local hs = maxY - minY
		if hs > 1 then
			fy = math.max(1.5, (hs * 1.1 + 14) / hs)
			fx = math.max(1.2, fy * 0.8)
		end
	end
	frame.Visible = true
	for index = 1, math.max(#bones, #lines) do
		local line = lines[index]
		local b = bones[index]
		if b then
			if not line then
				line = Instance.new("Frame")
				line.AnchorPoint = Vector2.new(0.5, 0.5)
				line.BorderSizePixel = 0
				line.Parent = frame
				lines[index] = line
			end
			local pa = camera:WorldToViewportPoint(b[1])
			local pb = camera:WorldToViewportPoint(b[2])
			if pa.Z > 0.05 and pb.Z > 0.05 and center then
				-- squelette agrandi (x1.2 en largeur, x1.5 en hauteur) autour du centre du torse : même rapport à toute distance
				local ax, ay = center.X + (pa.X - center.X) * fx, center.Y + (pa.Y - center.Y) * fy
				local bx, by = center.X + (pb.X - center.X) * fx, center.Y + (pb.Y - center.Y) * fy
				local dx, dy = bx - ax, by - ay
				line.Position = UDim2.fromOffset((ax + bx) / 2, (ay + by) / 2)
				line.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy), thickness)
				line.Rotation = math.deg(math.atan2(dy, dx))
				if line.BackgroundColor3 ~= color then line.BackgroundColor3 = color end
				line.BackgroundTransparency = 0.3 -- plus discret : le trait ne peut pas descendre sous 1 px
				line.Visible = true
			else
				line.Visible = false
			end
		elseif line then
			line.Visible = false
		end
	end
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
local function bagValue(player, cash, cashOnly)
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
			elseif price and price >= 0 and price < math.huge and not cashOnly then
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
			-- perso déchargé par le jeu (streaming) : on note à quelle distance, pour comprendre la coupure
			if Config.Enabled and entry.LastDist and humanoid.Health > 0 and (not entry.Character.Parent or not root.Parent) and now - (Config.StreamLogAt or 0) > 5 then
				Config.StreamLogAt = now
				Config.Log(string.format("[ESP] %s decharge par le jeu (streaming) vers %d m", player.Name, math.floor(entry.LastDist)))
			end
			setVisible(entry, false)
			continue
		end

		local distance = (root.Position - camPos).Magnitude
		if distance ~= distance or distance > Config.MaxDistance then -- NaN or too far
			setVisible(entry, false)
			continue
		end

		entry.LastDist = distance
		setVisible(entry, true)
		if refreshText then
			entry.Role = Config.ShowPolice and roleOf(player) or nil
		end
		if refreshText then entry.IsAlly = isAlly(player) end
		local grp = entry.IsAlly and "Team" or entry.Role == "Police" and "Police" or entry.Role == "Criminal" and "Criminal" or "Civilian"
		if Config["ShowRole" .. grp] == false then
			setVisible(entry, false)
			continue
		end
		local color = (Config.RolePalette[Config["NameRole" .. grp]] or Config.RolePalette.Violet)[1]
		if Config.ShowChams then
			-- chams : tout le perso d'une couleur vive du rôle (rouge criminel, bleu policier...), visible à travers les murs
			local cpal = Config.RolePalette[Config["NameRole" .. grp]] or Config.RolePalette.Violet
			local chosen = Config.RolePalette[Config.ChamsColor]
			if chosen then cpal = chosen end -- couleur choisie dans le menu (sinon : couleur du rôle)
			local vivid = cpal[2]:Lerp(cpal[1], 0.3)
			entry.Highlight.FillColor = vivid
			entry.Highlight.OutlineColor = vivid
			entry.Highlight.FillTransparency = math.clamp(tonumber(Config.ChamsFill) or 0.1, 0, 1)
			entry.Highlight.OutlineTransparency = 0
			chamsDraw(entry, root, vivid)
		else
			entry.Highlight.FillColor = color
			entry.Highlight.OutlineColor = color
			entry.Highlight.FillTransparency = Config.FillTransparency
			entry.Highlight.OutlineTransparency = Config.OutlineTransparency
			if entry.ChamsMap then for _, ad in pairs(entry.ChamsMap) do ad.Visible = false end end
			if entry.ChamsHl then entry.ChamsHl.Enabled = false end
		end
		updateCornerBox(entry, camera, color)
		-- tracer : ligne du bas de l'écran vers le joueur ; couleur = celle du rôle (« Role ») ou la couleur choisie
		if Config.ShowTracer then
			local line = entry.TracerLine
			if not line then
				line = Instance.new("Frame")
				line.Name = "Tracer"
				line.AnchorPoint = Vector2.new(0.5, 0.5)
				line.BorderSizePixel = 0
				line.Visible = false
				line.BackgroundColor3 = Color3.new(1, 1, 1) -- la couleur vient du dégradé animé
				local tg = Instance.new("UIGradient")
				tg.Name = "TracerEdge"
				tg.Parent = line
				line.Parent = cornerGui
				entry.TracerLine = line
			end
			local tp = camera:WorldToViewportPoint(root.Position)
			if tp.Z > 0.05 then
				local view = camera.ViewportSize
				local x1, y1 = view.X / 2, view.Y
				local dx, dy = tp.X - x1, tp.Y - y1
				line.Position = UDim2.fromOffset((x1 + tp.X) / 2, (y1 + tp.Y) / 2)
				line.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy), (Config.EspMobile and 1 or 2) * math.clamp(tonumber(Config.UserTracer) or 1, 0.5, 6))
				line.Rotation = math.deg(math.atan2(dy, dx))
				local tName = Config.NameTracer
				local pal = Config.RolePalette[tName]
				if tName == "Role" or not pal then
					pal = Config.RolePalette[Config["NameRole" .. (entry.IsAlly and "Team" or entry.Role == "Police" and "Police" or entry.Role == "Criminal" and "Criminal" or "Civilian")]]
						or Config.RolePalette.Violet
				end
				-- même effet que la box : dégradé clair -> foncé -> clair, une bande sombre qui défile le long de la ligne
				local tg = line:FindFirstChild("TracerEdge")
				if tg then
					if entry.TracerPal ~= pal then
						entry.TracerPal = pal
						tg.Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, pal[1]),
							ColorSequenceKeypoint.new(0.5, pal[2]),
							ColorSequenceKeypoint.new(1, pal[1]),
						})
					end
					tg.Offset = Vector2.new(((os.clock() * 0.8) % 2) - 1, 0)
				else
					line.BackgroundColor3 = pal[1]
				end
				line.Visible = true
			else
				line.Visible = false
			end
		elseif entry.TracerLine then
			entry.TracerLine.Visible = false
		end
		if Config.ShowSkeleton then
			local skp = Config.RolePalette[Config.SkeletonColor]
			if Config.SkeletonColor == "Role" then skp = Config.RolePalette[Config["NameRole" .. grp]] end
			updateSkeleton(entry, camera, skp and skp[1] or Color3.fromRGB(185, 90, 255))
		elseif entry.SkelFrame then
			entry.SkelFrame.Visible = false
		end

		if refreshText then
			-- Top: player name, then a centered row with banknote and amount.
			entry.Label.Text = Config.ShowName and player.DisplayName or ""
			entry.Label.Visible = Config.ShowName
			entry.Label.TextColor3 = color
			-- estimation affichée au-dessus du pseudo : valeur des objets de l'inventaire (prix lus dans le jeu) + argent déclaré
			-- par RRDirtyCash ; « ≈ » quand une partie est estimée. Rien n'est affiché si le total est nul.
			local moneyText = ""
			if Config.ShowMoneyEstimate ~= false then
				-- par défaut : seulement l'argent liquide (RRDirtyCash, ou billets de l'inventaire). Les objets (armes, munitions...)
				-- gonflaient le total ; Config.MoneyIncludeItems = true les ajoute de nouveau.
				local cashNow = reportedCash(player)
				local worthAll, estimatedAll = bagValue(player, cashNow, Config.MoneyIncludeItems ~= true)
				if Config.MoneyIncludeItems == true then
					-- la part « objets » est multipliée par MoneyItemsScale (l'argent liquide, lui, reste exact)
					local cashPart = bagValue(player, cashNow, true)
					worthAll = cashPart + math.max(0, worthAll - cashPart) * (tonumber(Config.MoneyItemsScale) or 1)
				end
				if worthAll >= (tonumber(Config.MoneyMin) or 1) and worthAll < math.huge then
					moneyText = (estimatedAll and "≈ " or "") .. formatExactMoney(math.floor(worthAll + 0.5)) .. " $"
				end
			end
			if entry.CardMoney.Text ~= moneyText then entry.CardMoney.Text = moneyText end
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
			-- fiche : [RÔLE] [état] au-dessus du cadre, nom de l'arme dessous
			if Config.ShowCard and entry.CardTop then
				local topText = entry.Role and ("[" .. ROLE_LABEL[entry.Role] .. "]") or ""
				local stateText = nil
				if humanoid.SeatPart ~= nil then
					stateText = "Drive"
				elseif entry.Character:GetAttribute("RRState") == "Tumble" then
					stateText = "Tumble"
				elseif player:GetAttribute("RRSprint") == true or entry.Character:GetAttribute("RRSprint") == true then
					stateText = "Sprint"
				end
				if stateText then
					topText = topText .. (topText ~= "" and " " or "") .. "[" .. stateText .. "]"
				end
				-- pseudo + état entre parenthèses : (Drive) en voiture, (KO) à terre
				local nameText = player.DisplayName
				if stateText == "Drive" then
					nameText = nameText .. " (Drive)"
				elseif stateText == "Tumble" then
					nameText = nameText .. " (KO)"
				end
				if entry.CardName.Text ~= nameText then entry.CardName.Text = nameText end
				if entry.CardTop.Text ~= topText then entry.CardTop.Text = topText end
				if entry.CardTop.TextColor3 ~= color then entry.CardTop.TextColor3 = color end
				-- arme équipée : emplacement principal (RREq_weapon_0), sinon secondaire (RREq_weapon_1)
				local weaponId = player:GetAttribute("RREq_weapon_0") or player:GetAttribute("RREq_weapon_1")
				local weaponInfo = type(weaponId) == "string" and itemInfo(weaponId) or nil
				local weaponName = type(weaponInfo) == "table" and (weaponInfo.name or weaponInfo.displayName or weaponInfo.label) or nil
				local weaponText = type(weaponId) == "string" and string.upper(tostring(weaponName or weaponId)) or ""
				if entry.CardWeapon.Text ~= weaponText then entry.CardWeapon.Text = weaponText end
				local wRect = type(weaponInfo) == "table" and weaponInfo.rect or nil
				local wImg = entry.CardWeaponImg
				if type(wRect) == "table" and type(weaponInfo.sheet) == "string" and tonumber(wRect[1]) and tonumber(wRect[2])
					and tonumber(wRect[3]) and tonumber(wRect[4]) and wRect[3] > 0 and wRect[4] > 0 then
					if wImg.Image ~= weaponInfo.sheet then wImg.Image = weaponInfo.sheet end
					wImg.ImageRectOffset = Vector2.new(wRect[1], wRect[2])
					wImg.ImageRectSize = Vector2.new(wRect[3], wRect[4])
					wImg.Visible = true
				else
					wImg.Visible = false
				end
			end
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
			entry.GuiInv.Visible = Config.ShowInventory and entry.GuiBottom.Visible and not (Config.ShowCard and entry.CardFill ~= nil)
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
-- Surveillance : au lancement (surtout sur téléphone, où les persos des autres joueurs arrivent en retard) ou après une
-- construction ratée, un perso sans ESP est retenté toutes les 1,5 s au lieu d'attendre qu'il réapparaisse.
do
	local sinceCheck = 0
	table.insert(globalConnections, RunService.Heartbeat:Connect(function(dt)
		sinceCheck = sinceCheck + dt
		if sinceCheck < 1.5 then
			return
		end
		sinceCheck = 0
		-- plusieurs équipes Roblox dans la partie ? (sinon « même équipe » ne voudrait rien dire : tout le monde l'est)
		local mine, split = localPlayer.Team, false
		if mine ~= nil then
			for _, other in ipairs(Players:GetPlayers()) do
				if other ~= localPlayer and other.Team ~= mine then
					split = true
					break
				end
			end
		end
		Config.TeamSplit = split
		for player, conns in pairs(playerConnections) do
			local character = player.Character
			if character and character.Parent and conns.kick then
				local entry = entries[player]
				if not entry or entry.Character ~= character or not entry.Root.Parent or not entry.Humanoid.Parent then
					conns.kick(character)
				end
			end
		end
	end))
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
	-- même équipe Roblox (seulement si la partie a plusieurs équipes) : jamais visé, ni par l'aimbot ni par le silent aim
	if Config.TeamSplit and localPlayer.Team ~= nil and player.Team == localPlayer.Team then
		return true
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
	Config.Log(text)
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
circle.BackgroundTransparency = 1 -- intérieur vide : seulement le cercle (contour)
circle.BorderSizePixel = 0
circle.Visible = false
circle.Parent = circleGui
local circleCorner = Instance.new("UICorner")
circleCorner.CornerRadius = UDim.new(1, 0)
circleCorner.Parent = circle
local circleStroke = Instance.new("UIStroke")
circleStroke.Color = Color3.new(1, 1, 1) -- la couleur vient du dégradé (même effet que le contour des boutons)
circleStroke.Transparency = 0
circleStroke.Thickness = 2
circleStroke.Parent = circle
do
	local edge = Instance.new("UIGradient")
	edge.Name = "CircleEdge"
	edge.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(215, 140, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(110, 35, 200)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(215, 140, 255)),
	})
	edge.Parent = circleStroke
end

table.insert(globalConnections, RunService.RenderStepped:Connect(function(dt)
	circle.Visible = Config.SilentAim and Config.SilentAimShowCircle
	local camera = workspace.CurrentCamera
	if circle.Visible and camera then
		local center = Config.SilentAimFixedCenter and camera.ViewportSize / 2 or UserInputService:GetMouseLocation()
		circle.Position = UDim2.fromOffset(center.X, center.Y)
		-- A FOV wider than the screen would be drawn off-screen (invisible): it is drawn at the largest size
		-- that fits, in yellow, meaning "the real zone is bigger than this, it covers the whole screen".
		local fits = math.min(camera.ViewportSize.X, camera.ViewportSize.Y) / 2 - 4
		local radius = math.min(Config.SilentAimFov, fits)
		local edge = circleStroke:FindFirstChild("CircleEdge")
		if edge then
			edge.Enabled = not (Config.SilentAimFov > fits) -- FOV plus grand que l'écran : cercle jaune fixe
			edge.Rotation = (edge.Rotation + 150 * dt) % 360 -- le dégradé tourne comme sur les boutons
		end
		circleStroke.Color = Config.SilentAimFov > fits and Color3.fromRGB(255, 220, 60) or Color3.new(1, 1, 1)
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
		-- les réglages de box (Box*) ne viennent jamais du fichier : un ancien « Save config » ramenait une ancienne taille
		-- ou le mode « suit la distance » (BoxFixed = false) par-dessus les valeurs du script
		if string.sub(key, 1, 3) ~= "Box" and configDefaults[key] ~= nil and type(value) == type(configDefaults[key]) then
			Config[key] = value
			count += 1
		end
	end
	-- options retirées du menu : jamais reprises du fichier (voir plus bas)
	Config.ShowCard, Config.SelfGhost, Config.StayUpright = true, false, false
	Config.HideAllies = false -- les coéquipiers s'affichent en blanc, jamais cachés
	Config.TankCar = false -- la voiture reste la vraie à l'entrée (le char local se réactive à la main dans le menu)
	Config.FlyFoot = false -- le fly à pied a été retiré
	Config.KoCar = false -- option KO retirée du menu
	Config.BodySkin = "Normal" -- option retirée du menu
	Config.FlyCar = false -- le vol véhicule ne reste jamais activé d'une session à l'autre (il gelait / déplaçait la voiture à chaque montée)
	Config.SpinSkin, Config.SpinReal, Config.BlackSkin, Config.MonkeySkin = false, false, false, false
	quietLog(("[ESP] config: %d saved settings loaded from %s"):format(count, CONFIG_FILE))
	return true
end

local function configReset()
	for key, value in pairs(configDefaults) do
		Config[key] = value
	end
end

configLoad() -- before the panel is built, so its rows show the saved values
-- Options retirées du menu : leur ancienne valeur enregistrée (Mulba_config.json de ce appareil) ne doit plus jamais compter.
-- Sur téléphone, un ancien « Save config » avec la fiche décochée gardait l'ancien ESP alors que le PC avait le nouveau.
Config.ShowCard = true
Config.SelfGhost = false
Config.StayUpright = false
Config.SpinSkin = false
Config.SpinReal = false
Config.BlackSkin = false
Config.MonkeySkin = false
Config.Log("[ESP] box : " .. (Config.BoxFixed ~= false and ("taille fixe " .. tostring(Config.EspMobile and Config.BoxFixedMobile or Config.BoxFixedPc) .. " px, la meme de pres comme de loin") or "taille suivant la distance"))
-- Téléphone : essaie d'élargir le rayon de chargement des joueurs (le jeu / le moteur peut refuser : alors rien ne change)
if Config.EspMobile then
	task.spawn(function()
		local reported = false
		while true do
			local ws = game:GetService("Workspace")
			local okSet, errSet = pcall(function()
				ws.StreamingTargetRadius = Config.StreamRadius
				ws.StreamingMinRadius = math.min(Config.StreamRadius, 1000)
			end)
			if not reported then
				reported = true
				local okGet, now = pcall(function() return ws.StreamingTargetRadius end)
				Config.Log("[ESP] rayon de chargement : " .. (okSet and "reglage envoye" or ("refuse (" .. tostring(errSet) .. ")")) .. ", valeur actuelle " .. tostring(okGet and now or "?"))
			end
			task.wait(10)
		end
	end)
end
Config.FreeCam = false -- never start with the camera detached

------------------------------------------------------------------------------------------------
-- Panel: small, dark, draggable, collapsible.
------------------------------------------------------------------------------------------------

Config.Log("[ESP] etape 2/4 : ESP et combat charges, construction du menu")
local buttonGui = Instance.new("ScreenGui")
buttonGui.Name = "WrenchEspPanel"
buttonGui.ResetOnSpawn = false
buttonGui.DisplayOrder = 999
buttonGui.Parent = rootParent

local Theme = {
	Panel = Color3.fromRGB(0, 0, 0),
	Row = Color3.fromRGB(18, 18, 18),
	Off = Color3.fromRGB(0, 0, 0),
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
title.Visible = false -- texte "Mulba" supprimé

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
local trackGrads = {} -- dégradés violets animés des interrupteurs
table.insert(globalConnections, RunService.RenderStepped:Connect(function(dt)
	for _, g in ipairs(trackGrads) do
		if g.Enabled then g.Rotation = (g.Rotation + 150 * dt) % 360 end
	end
end))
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
	local trackStroke = Instance.new("UIStroke")
	trackStroke.Color = Color3.fromRGB(235, 235, 245)
	trackStroke.Transparency = 0.55
	trackStroke.Thickness = 1
	trackStroke.Parent = track
	-- interrupteur éteint : le contour a l'effet violet animé (l'intérieur reste noir)
	local strokeGrad = Instance.new("UIGradient")
	strokeGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(215, 140, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(110, 35, 200)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(215, 140, 255)),
	})
	strokeGrad.Parent = trackStroke
	table.insert(trackGrads, strokeGrad)
	local trackGrad = Instance.new("UIGradient")
	trackGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(205, 120, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(110, 35, 200)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(205, 120, 255)),
	})
	trackGrad.Enabled = false
	trackGrad.Parent = track
	table.insert(trackGrads, trackGrad)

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
		local trackColor = on and Color3.new(1, 1, 1) or Theme.Off
		local knobColor = Color3.new(1, 1, 1)
		trackGrad.Enabled = on
		strokeGrad.Enabled = not on
		trackStroke.Color = on and Color3.fromRGB(215, 150, 255) or Color3.new(1, 1, 1)
		trackStroke.Transparency = on and 0.55 or 0
		trackStroke.Thickness = on and 1 or 1.5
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
local function addNumberBox(order, labelText, configKey, minV, maxV)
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
			Config[configKey] = math.clamp(value, minV or Config.SpeedMin, maxV or Config.SpeedMax)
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
	tabs.current = chosen
	for i, tab in ipairs(tabs) do
		if tab == chosen then buttonGui:SetAttribute("TabIndex", i) end
	end
	for _, tab in ipairs(tabs) do
		local on = tab == chosen
		tab.content.Visible = on
		if buttonGui:GetAttribute("Pc") == true then
			-- PC : boutons noirs transparents ; l'onglet actif est plus opaque avec un liseré blanc
			tab.button.BackgroundColor3 = Color3.new(0, 0, 0)
			tab.button.BackgroundTransparency = 1
			tab.button.TextColor3 = Color3.new(1, 1, 1)
			tab.button.TextTransparency = on and 0 or 0.5
			if tab.stroke then tab.stroke.Enabled = false end
			if tab.bar then tab.bar.Visible = false end
		else
			if tab.bar then tab.bar.Visible = false end
			tab.button.TextTransparency = 0
			tab.button.BackgroundTransparency = 0
			tab.button.BackgroundColor3 = on and Color3.new(1, 1, 1) or Theme.Row
			tab.button.TextColor3 = on and Color3.new(0, 0, 0) or Theme.Text
			if tab.setIcon then tab.setIcon(on and Color3.new(0, 0, 0) or Color3.new(1, 1, 1)) end
		end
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

	local tab = { button = button, content = content, name = name }
	table.insert(tabs, tab)
	button.MouseButton1Click:Connect(function()
		selectTab(tab)
	end)
	rowParent = content
end

addTab("ESP")
tabs[#tabs].button.Text = "Visuelle"
addToggle(1, "ESP", "Enabled")
addToggle(11, "Box", "ShowCornerBox")
addToggle(14, "Chams", "ShowChams")
addToggle(12, "Squelette", "ShowSkeleton")
addNumberBox(15, "Distance d'affichage (m)", "MaxDistance", 10, 20000)
addNumberBox(16, "Taille de la box (1 = normal)", "UserBoxW", 0.3, 4)
addNumberBox(17, "Hauteur de la box (1 = normal)", "UserBoxH", 0.3, 3)
addNumberBox(18, "Épaisseur du tracer (1 = normal)", "UserTracer", 0.5, 6)
addNumberBox(19, "Transparence chams (0 à 1)", "ChamsFill", 0, 1)
addNumberBox(20, "Taille du squelette (px)", "UserSkel", 1, 8)
-- Rôles : une ligne chacun (interrupteur à droite + bouton couleur juste à gauche de l'interrupteur)
do
	local names = { "Violet", "Bleu", "Rouge", "Vert", "Jaune", "Orange", "Rose", "Cyan", "Blanc" }
	for index, info in ipairs({ { "Criminel", "Criminal" }, { "Policier", "Police" }, { "Citoyen", "Civilian" }, { "Team", "Team" }, { "Vie", "Health" }, { "Tracer", "Tracer" } }) do
		addToggle(1 + index, info[1], info[2] == "Health" and "ShowBars" or info[2] == "Tracer" and "ShowTracer" or ("ShowRole" .. info[2]))
		for _, row in ipairs(rowParent:GetChildren()) do
			if row:IsA("GuiObject") and row.LayoutOrder == 1 + index then
				local text = row:FindFirstChildWhichIsA("TextLabel")
				if text then text.Size = UDim2.new(1, -125, 1, 0) end
				local button = Instance.new("TextButton")
				button.Size = UDim2.fromOffset(62, 20)
				button.Position = UDim2.new(1, -112, 0.5, -10)
				button.BorderSizePixel = 0
				button.AutoButtonColor = true
				button.TextSize = 12
				button.Font = Enum.Font.GothamBold
				button.Parent = row
				corner(button, 6)
				local key = info[2] == "Health" and "NameHealth" or info[2] == "Tracer" and "NameTracer" or ("NameRole" .. info[2])
				local list = names
				if info[2] == "Tracer" then
					list = { "Role" }
					for _, n in ipairs(names) do list[#list + 1] = n end
				end
				button.ZIndex = row.ZIndex + 3
				button.TextStrokeTransparency = 0.4
				button.TextTransparency = 0
				local function show()
					local pal = Config.RolePalette[Config[key]] or (Config[key] == "Role" and { Color3.new(1, 1, 1), Color3.fromRGB(70, 70, 85) }) or Config.RolePalette.Violet
					button.Text = tostring(Config[key])
					button.BackgroundColor3 = pal[2]
					button.TextColor3 = Color3.new(1, 1, 1)
				end
				button.MouseButton1Click:Connect(function()
					Config[key] = list[((table.find(list, Config[key]) or 0) % #list) + 1]
					show()
				end)
				show()
			end
		end
	end
end
-- bouton couleur à gauche de l'interrupteur, comme les lignes de rôle : Squelette (SkeletonColor) et Chams (ChamsColor)
do
	local names = { "Role", "Violet", "Bleu", "Rouge", "Vert", "Jaune", "Orange", "Rose", "Cyan", "Blanc" }
	for _, info in ipairs({ { 12, "SkeletonColor" }, { 14, "ChamsColor" } }) do
		for _, row in ipairs(rowParent:GetChildren()) do
			if row:IsA("GuiObject") and row.LayoutOrder == info[1] then
				local text = row:FindFirstChildWhichIsA("TextLabel")
				if text then text.Size = UDim2.new(1, -125, 1, 0) end
				local button = Instance.new("TextButton")
				button.Size = UDim2.fromOffset(62, 20)
				button.Position = UDim2.new(1, -112, 0.5, -10)
				button.BorderSizePixel = 0
				button.AutoButtonColor = true
				button.TextSize = 12
				button.Font = Enum.Font.GothamBold
				button.ZIndex = row.ZIndex + 3
				button.TextStrokeTransparency = 0.4
				button.Parent = row
				corner(button, 6)
				local key = info[2]
				local function show()
					local pal = Config.RolePalette[Config[key]] or { Color3.new(1, 1, 1), Color3.fromRGB(70, 70, 85) }
					button.Text = tostring(Config[key])
					button.BackgroundColor3 = pal[2]
					button.TextColor3 = Color3.new(1, 1, 1)
				end
				button.MouseButton1Click:Connect(function()
					Config[key] = names[((table.find(names, Config[key]) or 0) % #names) + 1]
					show()
				end)
				show()
			end
		end
	end
end
-- petite flèche avant l'interrupteur ESP : déplie / replie les lignes Criminel, Policier, Citoyen, Team, Vie, Tracer
do
	local espRow, subRows = nil, {}
	for _, row in ipairs(rowParent:GetChildren()) do
		if row:IsA("GuiObject") then
			if row.LayoutOrder == 1 then espRow = row end
			if (row.LayoutOrder >= 2 and row.LayoutOrder <= 7) or (row.LayoutOrder >= 11 and row.LayoutOrder <= 21) then table.insert(subRows, row) end
		end
	end
	if espRow then
		local label = espRow:FindFirstChildWhichIsA("TextLabel")
		if label then label.Size = UDim2.new(1, -100, 1, 0) end
		local arrow = Instance.new("TextButton")
		arrow.Size = UDim2.fromOffset(22, 22)
		arrow.Position = UDim2.new(1, -72, 0.5, -11)
		arrow.BackgroundTransparency = 1
		arrow.BorderSizePixel = 0
		arrow.Font = Enum.Font.GothamBold
		arrow.TextSize = 14
		arrow.Text = ">"
		arrow.TextColor3 = Color3.fromRGB(215, 140, 255)
		arrow.ZIndex = espRow.ZIndex + 3
		arrow.Parent = espRow
		local open, busy = false, 0
		local anim = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		for _, row in ipairs(subRows) do
			row.Visible = false
			row.ClipsDescendants = true
		end
		arrow.MouseButton1Click:Connect(function()
			open = not open
			busy = busy + 1
			local mine = busy
			TweenService:Create(arrow, anim, { Rotation = open and 90 or 0 }):Play()
			for index, row in ipairs(subRows) do
				if open then
					row.Size = UDim2.new(1, 0, 0, 0)
					row.Visible = true
				end
				local tw = TweenService:Create(row, anim, { Size = UDim2.new(1, 0, 0, open and 28 or 0) })
				tw:Play()
				if not open then
					tw.Completed:Connect(function()
						if busy == mine and not open then row.Visible = false end
					end)
				end
			end
		end)
	end
end
addToggle(31, "Jeu un peu sombre", "DarkGame")
addToggle(35, "Véhicule galaxy", "CarGalaxy")

addTab("Combat")
addToggle(1, "Aimbot", "Aimbot")
addToggle(2, "Silent aim", "SilentAim")
addToggle(3, "Silent aim FOV", "SilentAimShowCircle", "SilentAimFov")
addNumberBox(12, "Distance max du tir (m)", "SilentAimMaxDistance", 10, 20000)
addToggle(4, "No recoil + spread", "NoRecoil")
addToggle(5, "Instant reload", "InstantReload")
addToggle(6, "Rapid fire", "RapidFire", "RapidFireMultiplier")
addToggle(7, "Mute gun sounds", "MuteWeaponSounds")
addChoice(8, "Tracer color", "TracerColor", { "Off", "Red", "Blue", "Green", "Yellow", "Black", "White", "Pink", "Orange", "Purple", "Rainbow" })
addToggle(10, "FOV", "CustomFov", "GameFov")
addToggle(11, "Flip (les autres te voient à l'envers)", "FlipSelf")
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
addToggle(4, "Fly véhicule", "FlyCar")
addNumberBox(5, "Vitesse du fly", "FlyCarSpeed")
addToggle(6, "Noclip (dans le fly)", "FlyNoclip")
addToggle(7, "Fly : tourner avec la caméra", "FlyCarTurn")

-- Mobile HUD editor: changes only the local appearance/position of existing game GUI buttons.
-- No input simulation, game remotes, or changes to button actions.
addTab("Mobile HUD")
-- Fonction (et non simple "do") : ses variables locales ont leur propre limite de 200 ; dans le bloc principal elles dépassaient
-- la limite du fichier ("Out of local registers") et le script ne se lançait plus.
do
local hudOk, hudErr = pcall(function()
	local playerGui = localPlayer:WaitForChild("PlayerGui")
	local saved = setmetatable({}, { __mode = "k" })
	local layoutNames = {} -- noms des boutons ayant un réglage : filtre bon marché avant tout calcul de chemin
	local layoutSaved = {} -- chemin du bouton -> réglage courant (tenu à jour en direct, écrit dans le fichier par "Terminer")
	local lockedPaths = {} -- boutons verrouillés (bouton "Verrouiller") : jamais modifiables, sauvegardés dans Mulba_hud.json
	-- Chemin unique d'un élément depuis PlayerGui. Deux éléments frères de même nom (cases d'une barre, boutons clonés...)
	-- avaient le MÊME chemin : le réglage de l'un s'appliquait aussi aux autres, d'où des touches qui bougeaient « toutes
	-- seules ». Ils reçoivent maintenant un numéro (Nom#2) ; un nom unique garde son chemin d'avant (fichier compatible).
	local pathCache = setmetatable({}, { __mode = "k" })
	local function segOf(obj)
		local parent = obj.Parent
		if not parent then return obj.Name end
		local idx, same = 0, 0
		for _, c in ipairs(parent:GetChildren()) do
			if c.Name == obj.Name then
				same = same + 1
				if c == obj then idx = same end
			end
		end
		if same > 1 then return obj.Name .. "#" .. idx end
		return obj.Name
	end
	local function pathOf(obj)
		local now = os.clock()
		local cached = pathCache[obj]
		local parent = obj.Parent
		if cached and cached.parent == parent and now - cached.t < 3 then return cached.path end
		local path
		if parent == playerGui then
			path = segOf(obj)
		elseif parent and obj:IsDescendantOf(playerGui) then
			path = pathOf(parent) .. "." .. segOf(obj)
		else
			path = obj:GetFullName()
		end
		pathCache[obj] = { parent = parent, path = path, t = now }
		return path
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
		if found then Config.Log("[HUD] bouton à flèche verte verrouillé (place d'origine) : " .. pathOf(obj)) end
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
			-- un élément qui apparaît dans le bouton (icône recréée au changement d'arme...) est retenu tout de suite, avant
			-- d'être affiché : sa transparence est imposée dès la première image (avant, 0,2 s d'opacité pleine = « l'opacité se remet »)
			state.conn = obj.DescendantAdded:Connect(function(d)
				pcall(function()
					captureProps(state, d)
					for _, x in ipairs(d:GetDescendants()) do captureProps(state, x) end
				end)
			end)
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
			layoutNames[obj.Name] = true
		else
			layoutSaved[path] = nil
		end
	end

	local function managed(obj)
		local p = obj.Parent
		return p and (p:FindFirstChildWhichIsA("UIGridStyleLayout") ~= nil
			or p:FindFirstChildWhichIsA("UIPageLayout") ~= nil)
	end

	-- Un bouton rangé dans un cadre qui « coupe » ce qui dépasse (ClipsDescendants, ex. la case Bag de la barre d'inventaire)
	-- disparaissait peu à peu quand on le glissait hors de sa case : seule la partie restée dans la case était visible.
	-- Pendant la modification, le découpage des cadres parents est désactivé (rétabli par les resets et au déchargement).
	local clipped = setmetatable({}, { __mode = "k" })
	local function unclip(obj)
		local p = obj.Parent
		while p and p ~= playerGui do
			if p:IsA("GuiObject") and p.ClipsDescendants then
				clipped[p] = true
				p.ClipsDescendants = false
			end
			p = p.Parent
		end
	end
	local function reclipAll()
		for p in pairs(clipped) do
			if p.Parent then p.ClipsDescendants = true end
			clipped[p] = nil
		end
	end

	-- Bouton rangé par un UIListLayout / UIGridLayout / UIPageLayout (ex. barre d'inventaire) : sa position est imposée par le
	-- layout et ne peut pas être changée. On déplace alors le premier conteneur au-dessus qui n'est pas rangé par un layout.
	local moveOf = setmetatable({}, { __mode = "k" }) -- bouton choisi -> conteneur réellement déplacé
	local function moveTarget(obj)
		local t = obj
		while t and t:IsA("GuiObject") and managed(t) do t = t.Parent end
		if not (t and t ~= obj and t:IsA("GuiObject")) then return nil end
		-- seulement si le bouton est seul dans ce conteneur : sinon d'autres touches bougeraient avec lui
		local count = 0
		for _, c in ipairs(t:GetDescendants()) do
			if c:IsA("GuiObject") and c.Visible and c ~= obj and not obj:IsAncestorOf(c) and not c:IsAncestorOf(obj) then
				count = count + 1
			end
		end
		if count > 0 then return nil end
		return t
	end

	local function showStatus()
		if not selected or not selected.Parent then
			status.Text = "Touche un bouton du jeu"
			return
		end
		local state = remember(selected)
		status.Text = selected.Name .. " | Transparence +" .. math.floor(state.fade*100 + 0.5) .. "%"
			.. (managed(selected) and " | Case rangee par le jeu" or "")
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
			for path in pairs(layoutSaved) do
				if path ~= "__locked" then layoutNames[((string.match(path, "([^%.]+)$") or path):gsub("#%d+$", ""))] = true end
			end
		end
	end
	local function saveLayout()
		layoutSaved.__locked = lockedPaths
		for obj in pairs(saved) do
			if obj.Parent then record(obj) end
		end
		if not (writefile and typeof(writefile) == "function") then
			Config.Log("[HUD] writefile indisponible : la disposition ne sera pas gardée après redémarrage")
			return false
		end
		local ok, err = pcall(function() writefile(HUD_FILE, game:GetService("HttpService"):JSONEncode(layoutSaved)) end)
		Config.Log(ok and "[HUD] disposition sauvegardée" or ("[HUD] échec de sauvegarde : " .. tostring(err)))
		return ok
	end
	local function applyLayout(obj)
		local rec = layoutSaved[pathOf(obj)]
		if not rec or not obj.Parent or excluded[obj] or lockedPaths[pathOf(obj)] or autoLocked(obj) then return end
		local state = remember(obj)
		unclip(obj)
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
		if state.conn then state.conn:Disconnect() state.conn = nil end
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
		reclipAll()
		-- aussi les réglages mémorisés (fichier chargé) des boutons qui n'existent pas en ce moment : sinon ils se
		-- ré-appliquaient tout seuls quand le bouton réapparaissait, et le reset ne servait à rien
		for path in pairs(layoutSaved) do
			if path ~= "__locked" then layoutSaved[path] = nil end
		end
		table.clear(layoutNames)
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
	control("Reset touche", 0, 1, function()
		if selected then
			local moved = moveOf[selected]
			if moved then restore(moved); moveOf[selected] = nil end
			restore(selected)
			showStatus()
		end
	end)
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
		Config.Log("[HUD] verrouillé : " .. path)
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
			if selected ~= obj then Config.Log("[HUD] sélection : " .. pathOf(obj)) end
			selected = obj
			remember(obj)
			showStatus()
			local target = obj
			if managed(obj) then
				target = moveTarget(obj)
				if not target then status.Text = obj.Name .. " | Position imposee par le jeu" return end
				remember(target)
				moveOf[obj] = target
				status.Text = obj.Name .. " | Deplace son cadre : " .. target.Name
			else
				moveOf[obj] = nil
			end
			unclip(target)
			local p = target.Parent
			local parentSize = p and p:IsA("GuiBase2d") and p.AbsoluteSize or layer.AbsoluteSize
			if parentSize.X <= 0 or parentSize.Y <= 0 then return end
			drag = { input = input, obj = target, start = input.Position, pos = target.Position,
				abs = target.AbsolutePosition - layer.AbsolutePosition, size = target.AbsoluteSize, parentSize = parentSize }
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
				-- le plus petit bouton est au-dessus : un petit bouton posé sur un grand cadre se choisit lui, pas le cadre
				local area = size.X * size.Y
				h.ZIndex = obj == selected and 12 or (area < 4000 and 10 or area < 10000 and 8 or area < 30000 and 6 or area < 100000 and 4 or 2)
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
		if state.conn then state.conn:Disconnect() state.conn = nil end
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
		Config.Log("[HUD] élément géré par le jeu, laissé tranquille : " .. pathOf(obj))
	end

	local function pinStep()
		if drag then return end -- pendant un glissement, seul le doigt décide
		local now = os.clock()
		for obj, state in pairs(saved) do
			if not obj.Parent then
				if state.conn then state.conn:Disconnect() state.conn = nil end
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
					-- le jeu défait notre réglage à chaque image pendant longtemps = il gère lui-même cet élément. Seuil large
					-- (400 corrections en 10 s) : avant, 12 en 1 s suffisaient, et un bouton tenu appuyé (tir, saut) était
					-- « rendu au jeu », donc remis à sa place d'origine tout seul.
					if now - (state.window or 0) > 10 then state.window, state.fixes = now, 0 end
					state.fixes = (state.fixes or 0) + 1
					if state.fixes > 400 then giveBack(obj, state) end
				end
			end
		end
	end
	-- pas de BindToRenderStep (un nom déjà pris ferait planter tout le script) : deux connexions protégées
	table.insert(globalConnections, RunService.RenderStepped:Connect(function()
		if next(saved) ~= nil then pcall(pinStep) end
	end))

	loadLayout()
	local function applyAll()
		for _, d in ipairs(playerGui:GetDescendants()) do
			if layoutNames[d.Name] and d:IsA("GuiObject") and layoutSaved[pathOf(d)] then pcall(applyLayout, d) end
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
		if layoutNames[d.Name] and d:IsA("GuiObject") then -- seulement les noms qui ont un réglage : le jeu crée beaucoup d'éléments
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
end)
if not hudOk then Config.Log("[HUD] erreur au chargement (le menu continue sans le Mobile HUD) : " .. tostring(hudErr)) end
end

addTab("Config")
addToggle(1, "Debug console (messages du script)", "Debug")
addButton(0, "Copy shot report", function()
	silentReport()
	return true
end)
-- (fonction dans le bouton : elle ne compte pas parmi les variables locales du script)
addButton(4, "Rapport argent (copie)", function()
	-- Rapport détaillé du calcul d'argent : pour chaque joueur, l'inventaire brut (RRInv), chaque objet avec les valeurs lues dans
	-- le jeu (value / stack / lot / group), et le total estimé. Imprimé en console et copié dans le presse-papiers si possible.
	-- Sert à comparer avec la vraie valeur et à trouver quelle règle de calcul est fausse.
	local function moneyReportFn()
		local lines = { "[ESP] RAPPORT ARGENT" }
		for _, p in ipairs(Players:GetPlayers()) do
			local text = p:GetAttribute("RRInv")
			local cash = reportedCash(p)
			table.insert(lines, string.format("-- %s | role=%s | RRDirtyCash=%s | RRInv=%s", p.Name, tostring(roleOf(p)), tostring(cash), tostring(text)))
			if type(text) == "string" then
				for slot in string.gmatch(text, "([^,]+)") do
					local id, number = string.match(slot, "^%s*([^*%s]+)%*?(%d*)%s*$")
					if id then
						local info = itemInfo(id)
						local inf = type(info) == "table" and info or {}
						table.insert(lines, string.format("   %s x%s | value=%s stack=%s lot=%s group=%s%s", id, number ~= "" and number or "-",
							tostring(inf.value), tostring(inf.stack), tostring(inf.lot), tostring(inf.group),
							(inf.value == nil and Config.ItemValues[id] == nil) and "  <-- PAS DE PRIX (compte 0)" or ""))
					end
				end
			end
			local worth, estimated = bagValue(p, cash)
			local cashWorth = bagValue(p, cash, true)
			table.insert(lines, string.format("   TOTAL avec objets = %s%s | ARGENT LIQUIDE SEUL = %s", tostring(worth), estimated and " (estime)" or "", tostring(cashWorth)))
		end
		local report = table.concat(lines, "\n")
		Config.Log(report)
		if setclipboard then pcall(setclipboard, report) end
		return report
	end

	moneyReportFn()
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

-- Onglet « Admin » : n'existe que si la licence a reconnu le PC administrateur (fichier Mulba_admin.txt). Génère des clés liées à un compte.
if shared.MulbaKeyTools then
	addTab("Admin")
	Config.AdminDuration = Config.AdminDuration or "1 jour"
	local targetBox, outBox
	local function textRow(order, placeholder)
		local box = Instance.new("TextBox")
		box.Size = UDim2.new(1, 0, 0, 28)
		box.BackgroundColor3 = Color3.fromRGB(34, 28, 52)
		box.BorderSizePixel = 0
		box.ClearTextOnFocus = false
		box.PlaceholderText = placeholder
		box.PlaceholderColor3 = Color3.fromRGB(150, 140, 175)
		box.Text = ""
		box.TextSize = 13
		box.Font = Enum.Font.GothamBold
		box.TextColor3 = Color3.new(1, 1, 1)
		box.LayoutOrder = order
		box.Parent = rowParent
		corner(box, 7)
		return box
	end
	targetBox = textRow(1, "Pseudo / UserId (vide = n'importe quel compte)")
	addChoice(2, "Durée de la clé", "AdminDuration", { "1 jour", "1 semaine", "1 mois", "A vie" })
	addButton(3, "Générer la clé (copie)", function()
		local text = string.gsub(targetBox.Text, "%s", "")
		local userId = 0 -- pseudo vide : la clé marche sur n'importe quel compte
		if text ~= "" then userId = tonumber(text) end
		if text ~= "" and not userId then
			local okId, id = pcall(function() return Players:GetUserIdFromNameAsync(text) end)
			if not okId or not id then outBox.Text = "Pseudo introuvable" return false end
			userId = id
		end
		local key = shared.MulbaKeyTools.make(userId, Config.AdminDuration)
		if not key then return false end
		outBox.Text = key
		if setclipboard then pcall(setclipboard, key) end
		return true
	end)
	outBox = textRow(4, "La clé générée apparaît ici")
end

Config.Log("[ESP] etape 3/4 : onglets construits")
-- The menu opens on Combat.
selectTab(tabs[2] or tabs[1])
rowParent = body

-- (la position du menu — gauche au milieu sur PC, centre sur mobile — est réglée dans setLayout)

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
hint.Visible = false -- texte du bas supprimé

unloadButton.MouseButton1Click:Connect(function()
	unload()
end)

-- Deux interfaces : PC = rectangle en hauteur, fond noir, coins arrondis, onglets sur le côté gauche ; Mobile = panneau compact
-- d'origine. "Auto" choisit selon l'appareil ; le bouton PC/MOB dans l'en-tête permet de basculer.
-- Le bloc est exécuté dans une fonction protégée : ses ~60 variables locales ne comptent plus dans la limite du script
-- (200 par fonction) et une erreur d'interface s'affiche en console au lieu d'empêcher tout le script de démarrer.
do local okUi, errUi = pcall(function()
	local side, main = nil, nil
	-- Vraies icônes dessinées en formes (aucune image ni emoji) : œil, viseur, éclair, voiture, téléphone.
	-- Chaque fonction renvoie un conteneur 24x24 et une fonction qui change la couleur de l'icône.
	local function makeIcon(kind, parent)
		local box = Instance.new("Frame")
		box.Size = UDim2.fromOffset(24, 24)
		box.BackgroundTransparency = 1
		box.Parent = parent
		local fills, strokes = {}, {}
		local function shape(x, y, w, h, round, mode, thick)
			local f = Instance.new("Frame")
			f.Position = UDim2.fromOffset(x, y)
			f.Size = UDim2.fromOffset(w, h)
			f.BorderSizePixel = 0
			f.BackgroundColor3 = Color3.new(1, 1, 1)
			if mode == "line" then
				f.BackgroundTransparency = 1
				local st = Instance.new("UIStroke")
				st.Thickness = thick or 2
				st.Color = Color3.new(1, 1, 1)
				st.Parent = f
				table.insert(strokes, st)
			else
				table.insert(fills, f)
			end
			if round then
				local c = Instance.new("UICorner")
				c.CornerRadius = UDim.new(0, round)
				c.Parent = f
			end
			f.Parent = box
			return f
		end
		if kind == "ESP" then
			shape(1, 6, 22, 12, 6, "line", 2)
			shape(9, 9, 6, 6, 3)
		elseif kind == "Combat" then
			shape(4, 4, 16, 16, 8, "line", 2)
			shape(11, 0, 2, 6, 0)
			shape(11, 18, 2, 6, 0)
			shape(0, 11, 6, 2, 0)
			shape(18, 11, 6, 2, 0)
			shape(10, 10, 4, 4, 2)
		elseif kind == "Fast" then
			local a = shape(11, 1, 5, 12, 1)
			a.Rotation = 28
			shape(6, 10, 12, 3, 1)
			local c = shape(8, 11, 5, 12, 1)
			c.Rotation = 28
		elseif kind == "Car" then
			shape(1, 11, 22, 7, 3)
			shape(6, 5, 12, 7, 3)
			shape(4, 16, 6, 6, 3)
			shape(14, 16, 6, 6, 3)
		else -- "Mobile HUD" et autres : téléphone
			shape(6, 1, 12, 22, 3, "line", 2)
			shape(10, 18, 4, 2, 1)
		end
		return box, function(color)
			for _, f in ipairs(fills) do f.BackgroundColor3 = color end
			for _, st in ipairs(strokes) do st.Color = color end
		end
	end
	-- contour violet animé : un dégradé violet/noir qui tourne autour du cadre
	local outline = Instance.new("UIGradient")
	outline.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(175, 70, 255)),
		ColorSequenceKeypoint.new(0.35, Color3.fromRGB(12, 6, 24)),
		ColorSequenceKeypoint.new(0.65, Color3.fromRGB(110, 40, 210)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(175, 70, 255)),
	})
	outline.Enabled = false
	outline.Parent = panelStroke
	table.insert(globalConnections, RunService.RenderStepped:Connect(function(dt)
		if outline.Enabled then outline.Rotation = (outline.Rotation + 140 * dt) % 360 end
	end))
	local panelCorner = panel:FindFirstChildOfClass("UICorner")
	-- Même interface partout ; la plateforme décide seulement de la position et de la taille :
	-- PC = taille normale, à gauche au milieu ; mobile = plus petit, au milieu de l'écran. Config.UiMode : "Auto" / "PC" / "Mobile".
	local function isMobile()
		local mode = Config.UiMode
		if mode == "Mobile" then return true end
		if mode == "PC" then return false end
		return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	end
	local function wantPc() return true end
	-- En PC, ces fonds doivent rester invisibles : si quelque chose (clic, AutoButtonColor, jeu) les change, on les remet à 1.
	local function guard(obj, alpha)
		obj:SetAttribute("PcAlpha", alpha)
		if obj:GetAttribute("PcGuard") then return end
		obj:SetAttribute("PcGuard", true)
		obj:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function()
			if buttonGui:GetAttribute("Pc") == true and obj.BackgroundTransparency ~= obj:GetAttribute("PcAlpha") then
				obj.BackgroundTransparency = obj:GetAttribute("PcAlpha")
			end
		end)
	end
	local ROW_ALPHA = 0.2 -- lignes d'options : noir légèrement transparent, comme le modèle
	local function styleRows(pc)
		for _, tab in ipairs(tabs) do
			guard(tab.button, 1)
			if tab.button:IsA("TextButton") then tab.button.AutoButtonColor = false end
			for _, row in ipairs(tab.content:GetChildren()) do
				if row:IsA("GuiObject") and (row.Size.Y.Offset == 28 or row:GetAttribute("PcRow")) then
					row:SetAttribute("PcRow", true)
					guard(row, ROW_ALPHA)
					if row:IsA("TextButton") then
						row.AutoButtonColor = not pc
						if row.Text ~= "" then row.TextColor3 = pc and Color3.new(1, 1, 1) or Color3.new(0, 0, 0) end
					end
					local st = row:FindFirstChild("PcRowStroke")
					if st then st.Enabled = false end
					-- petites cases de valeurs (chiffres, choix) : en PC plus de fond blanc, juste le texte avec l'effet violet animé
					for _, c in ipairs(row:GetChildren()) do
						if c:IsA("TextBox") or c:IsA("TextButton") then
							local fx = c:FindFirstChild("PcTextFx")
							if pc then
								c.BackgroundTransparency = 1
								c.TextColor3 = Color3.new(1, 1, 1)
								if not fx then
									fx = Instance.new("UIGradient")
									fx.Name = "PcTextFx"
									fx.Color = ColorSequence.new({
										ColorSequenceKeypoint.new(0, Color3.fromRGB(232, 185, 255)),
										ColorSequenceKeypoint.new(0.5, Color3.fromRGB(150, 70, 240)),
										ColorSequenceKeypoint.new(1, Color3.fromRGB(232, 185, 255)),
									})
									fx.Parent = c
									table.insert(trackGrads, fx)
								end
								fx.Enabled = true
							else
								c.BackgroundTransparency = 0
								c.TextColor3 = Color3.new(0, 0, 0)
								if fx then fx.Enabled = false end
							end
						end
					end
					local rc = row:FindFirstChildOfClass("UICorner")
					local lbl = row:FindFirstChildOfClass("TextLabel")
					if lbl then lbl.Position = UDim2.fromOffset(pc and 18 or 10, 0) end
					if pc then
						row.Size = UDim2.new(1, 0, 0, 42)
						row.BackgroundColor3 = Color3.new(0, 0, 0)
						row.BackgroundTransparency = ROW_ALPHA
						if rc then rc.CornerRadius = UDim.new(0, 0) end
					else
						row.Size = UDim2.new(1, 0, 0, 28)
						row.BackgroundColor3 = Theme.Row
						row.BackgroundTransparency = 0
						if rc then rc.CornerRadius = UDim.new(0, 7) end
					end
				end
			end
		end
		guard(unloadButton, ROW_ALPHA)
		unloadButton.AutoButtonColor = not pc
		local ust = unloadButton:FindFirstChild("PcRowStroke")
		if ust then ust.Enabled = false end
		local uc = unloadButton:FindFirstChildOfClass("UICorner")
		if pc then
			unloadButton.BackgroundColor3 = Color3.new(0, 0, 0)
			unloadButton.BackgroundTransparency = ROW_ALPHA
			unloadButton.TextColor3 = Color3.new(1, 1, 1)
			if uc then uc.CornerRadius = UDim.new(0, 0) end
		else
			unloadButton.BackgroundColor3 = Color3.new(1, 1, 1)
			unloadButton.BackgroundTransparency = 0
			unloadButton.TextColor3 = Color3.new(0, 0, 0)
			if uc then uc.CornerRadius = UDim.new(0, 7) end
		end
	end
	-- Police plus grande et plus nette en mode PC (Montserrat) ; les petites cases de valeurs gardent leur taille.
	local function styleFonts(pc)
		for _, d in ipairs(panel:GetDescendants()) do
			if (d:IsA("TextLabel") or (d:IsA("TextButton") and d ~= collapse and d.Text ~= "")) and not d:GetAttribute("NoFont") then
				if d:GetAttribute("BaseSize") == nil then
					d:SetAttribute("BaseSize", d.TextSize)
					d:SetAttribute("BaseFont", d.Font.Name)
				end
				local base = d:GetAttribute("BaseSize")
				local isTab = false
				for _, tab in ipairs(tabs) do if tab.button == d then isTab = true end end
				local isRowLabel = d:IsA("TextLabel")
				local isUnload = (d == unloadButton)
				if pc and (isRowLabel or isTab or isUnload) then
					-- Enum.Font.MontserratBold n'existe pas (erreur qui coupait tout le script) : on passe par FontFace
					local okFace, face = pcall(function()
						return Font.fromName("Montserrat", (base >= 14) and Enum.FontWeight.Bold or Enum.FontWeight.SemiBold)
					end)
					if okFace and face then d.FontFace = face else d.Font = Enum.Font.GothamBold end
					if isTab then d.TextSize = 14 else d.TextSize = base + 2 end
				elseif not pc then
					pcall(function() d.Font = Enum.Font[d:GetAttribute("BaseFont")] end)
					d.TextSize = base
				end
			end
		end
	end
	local function setLayout(pc)
		buttonGui:SetAttribute("Pc", pc)
		if pc then
			if not main then
				main = Instance.new("ScrollingFrame")
				main.Name = "PcMain"
				main.Size = UDim2.new(1, 0, 1, -40)
				main.BackgroundTransparency = 1
				main.BorderSizePixel = 0
				main.ScrollBarThickness = 0 -- barre de défilement violette cachée (la molette marche toujours)
				main.ScrollBarImageColor3 = Color3.fromRGB(150, 60, 230)
				main.AutomaticCanvasSize = Enum.AutomaticSize.Y
				main.CanvasSize = UDim2.new()
				main.LayoutOrder = 2
				local mainList = Instance.new("UIListLayout")
				mainList.Padding = UDim.new(0, 2)
				mainList.SortOrder = Enum.SortOrder.LayoutOrder
				mainList.Parent = main
			end
			local view = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
			panel.AutomaticSize = Enum.AutomaticSize.None
			if Config.PcBig then
				panel.Size = UDim2.fromOffset(math.clamp(view.X - 80, 380, 560), math.clamp(view.Y - 20, 540, 860))
			else
				panel.Size = UDim2.fromOffset(380, buttonGui:GetAttribute("Mobile") and 533 or math.min(533, math.max(420, view.Y - 40))) -- 115 + 40 + 8 x 42 + 42
			end
			panel.BackgroundColor3 = Color3.new(0, 0, 0)
			panel.BackgroundTransparency = 0.15 -- fond noir du modèle (presque opaque)
			if panelCorner then panelCorner.CornerRadius = UDim.new(0, 14) end
			panel.ClipsDescendants = false
			panelStroke.Transparency = 1 -- le modèle n'a pas de contour
			panelStroke.Thickness = 0
			outline.Enabled = false
			body.AutomaticSize = Enum.AutomaticSize.None
			body.Size = UDim2.new(1, 0, 1, -(115 + 42)) -- bannière 115 + pied de page 42
			bodyLayout.FillDirection = Enum.FillDirection.Vertical
			bodyLayout.Padding = UDim.new(0, 0)
			bodyPadding.PaddingLeft, bodyPadding.PaddingRight, bodyPadding.PaddingBottom = UDim.new(0, 0), UDim.new(0, 0), UDim.new(0, 0)
			main.Parent = body
			tabBar.Parent = body
			tabBar.AutomaticSize = Enum.AutomaticSize.None
			tabBar.Size = UDim2.new(1, 0, 0, 40)
			tabBar.BackgroundColor3 = Color3.new(0, 0, 0)
			tabBar.BackgroundTransparency = 0
			tabBar.LayoutOrder = 0
			tabLayout.FillDirection = Enum.FillDirection.Horizontal
			tabLayout.Wraps = false
			tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
			tabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
			tabLayout.Padding = UDim.new(0, 12)
			for _, tab in ipairs(tabs) do
				tab.button.AutomaticSize = Enum.AutomaticSize.X
				tab.button.Size = UDim2.new(0, 0, 0, 30)
				tab.button.TextXAlignment = Enum.TextXAlignment.Center
				tab.button.TextSize = 14
				local pad = tab.button:FindFirstChildOfClass("UIPadding")
				if pad then pad.PaddingLeft = UDim.new(0, 3) pad.PaddingRight = UDim.new(0, 3) end
				if tab.iconBox then tab.iconBox.Visible = false end
				if not tab.stroke then
					tab.stroke = Instance.new("UIStroke")
					tab.stroke.Color = Color3.fromRGB(235, 235, 245)
					tab.stroke.Transparency = 0.45
					tab.stroke.Thickness = 1.5
					tab.stroke.Parent = tab.button
					tab.grad = Instance.new("UIGradient")
					tab.grad.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(150, 110, 215))
					tab.grad.Parent = tab.button
				end
				tab.stroke.Enabled = false
				tab.grad.Enabled = false
				if not tab.bar then
					-- soulignement violet sous l'onglet actif
					tab.bar = Instance.new("Frame")
					tab.bar.AnchorPoint = Vector2.new(0, 1)
					tab.bar.Size = UDim2.new(1, 0, 0, 2)
					tab.bar.Position = UDim2.new(0, 0, 1, 0)
					tab.bar.BackgroundColor3 = Color3.fromRGB(190, 110, 255)
					tab.bar.BorderSizePixel = 0
					tab.bar.Visible = false
					tab.bar.Parent = tab.button
					corner(tab.bar, 1)
				end
				local tl = tab.content:FindFirstChildOfClass("UIListLayout")
				if tl then tl.Padding = UDim.new(0, 2) end
				tab.content.Parent = main
			end
			unloadButton.Parent, hint.Parent = main, body
			unloadButton.LayoutOrder = 100
			unloadButton.Size = UDim2.new(1, 0, 0, 42)
			hint.TextWrapped = true
		else
			panel.AutomaticSize = Enum.AutomaticSize.Y
			panel.Size = UDim2.fromOffset(390, 0)
			panel.BackgroundColor3 = Theme.Panel
			panel.BackgroundTransparency = 0
			if panelCorner then panelCorner.CornerRadius = UDim.new(0, 10) end
			panelStroke.Color = Color3.fromRGB(52, 52, 66)
			panelStroke.Transparency = 0
			panelStroke.Thickness = 1
			outline.Enabled = false
			body.AutomaticSize = Enum.AutomaticSize.Y
			body.Size = UDim2.new(1, 0, 0, 0)
			bodyLayout.FillDirection = Enum.FillDirection.Vertical
			bodyLayout.Padding = UDim.new(0, 4)
			bodyPadding.PaddingLeft, bodyPadding.PaddingRight, bodyPadding.PaddingBottom = UDim.new(0, 8), UDim.new(0, 8), UDim.new(0, 8)
			tabBar.Parent = body
			tabBar.AutomaticSize = Enum.AutomaticSize.Y
			tabBar.Size = UDim2.new(1, 0, 0, 0)
			tabBar.BackgroundTransparency = 1
			tabBar.LayoutOrder = 0
			tabLayout.FillDirection = Enum.FillDirection.Horizontal
			tabLayout.Wraps = true
			tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
			tabLayout.VerticalAlignment = Enum.VerticalAlignment.Top
			tabLayout.Padding = UDim.new(0, 4)
			for _, tab in ipairs(tabs) do
				tab.button.AutomaticSize = Enum.AutomaticSize.X
				tab.button.Size = UDim2.new(0, 0, 0, 24)
				tab.button.TextXAlignment = Enum.TextXAlignment.Center
				tab.button.TextSize = 12
				local pad = tab.button:FindFirstChildOfClass("UIPadding")
				if pad then pad.PaddingLeft = UDim.new(0, 8) pad.PaddingRight = UDim.new(0, 8) end
				if tab.iconBox then tab.iconBox.Visible = false end
				if tab.stroke then tab.stroke.Enabled = false end
				if tab.grad then tab.grad.Enabled = false end
				if tab.bar then tab.bar.Visible = false end
				local tl = tab.content:FindFirstChildOfClass("UIListLayout")
				if tl then tl.Padding = UDim.new(0, 4) end
				tab.content.Parent = body
			end
			unloadButton.Parent, hint.Parent = body, body
			unloadButton.LayoutOrder = 14
			unloadButton.Size = UDim2.new(1, 0, 0, 28)
			hint.TextWrapped = false
			hint.Size = UDim2.new(1, 0, 0, 14)
			if main then main.Parent = nil end
		end
		local okRows, errRows = pcall(styleRows, pc)
		if not okRows then Config.Log("[ESP] styleRows : " .. tostring(errRows)) end
		local okFonts, errFonts = pcall(styleFonts, pc)
		if not okFonts then Config.Log("[ESP] styleFonts : " .. tostring(errFonts)) end
		selectTab(tabs.current or tabs[2] or tabs[1]) -- remet les couleurs des icônes selon l'onglet choisi
		task.defer(function()
			local view = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
			local w, h = panel.Size.X.Offset, panel.Size.Y.Offset
			local ps = panel:FindFirstChild("PanelScale")
			if not ps then
				ps = Instance.new("UIScale")
				ps.Name = "PanelScale"
				ps.Parent = panel
			end
			local mobile = buttonGui:GetAttribute("Mobile") == true
			local sc = 1
			if mobile then sc = math.clamp(math.min((view.Y - 24) / h, (view.X - 24) / w) * 0.85, 0.4, 0.66) end -- mobile : plus petit (Config.MobileScale pour régler)
			if mobile and tonumber(Config.MobileScale) then sc = math.clamp(tonumber(Config.MobileScale), 0.25, 1) end
			ps.Scale = sc
			if mobile then
				panel.Position = UDim2.fromOffset(math.max(0, math.floor((view.X - w * sc) / 2)), math.max(0, math.floor((view.Y - h * sc) / 2)))
			else
				panel.Position = UDim2.fromOffset(20, math.max(0, math.floor((view.Y - h) / 2))) -- à gauche, au milieu
			end
		end)
	end
	-- Bannière « Girls » en haut du menu PC (image téléchargée une fois puis gardée en fichier). Sert aussi de poignée pour déplacer.
	local BANNER_URL = "https://raw.githubusercontent.com/apkillyan-droid/teste1/main/Capture%20d'%C3%A9cran%202026-11-21%20053907.png"
	local banner = Instance.new("Frame")
	banner.Name = "PcBanner"
	banner.Size = UDim2.new(1, 0, 0, 115)
	banner.BackgroundTransparency = 1
	banner.BorderSizePixel = 0
	banner.ClipsDescendants = true
	banner.LayoutOrder = 1
	banner.Visible = false
	banner.Parent = panel
	-- fond de repli : plus haut que la bannière (14 px) pour que seuls les coins du haut soient arrondis
	local bannerBg = Instance.new("Frame")
	bannerBg.Size = UDim2.new(1, 0, 0, 129)
	bannerBg.BackgroundColor3 = Color3.new(1, 1, 1)
	bannerBg.BorderSizePixel = 0
	bannerBg.Parent = banner
	corner(bannerBg, 14)
	local bannerGrad = Instance.new("UIGradient")
	bannerGrad.Rotation = 90
	bannerGrad.Color = ColorSequence.new(Color3.fromRGB(18, 8, 34), Color3.fromRGB(5, 3, 10))
	bannerGrad.Parent = bannerBg
	local bannerTitle = makeText(banner, "MULBA", 52, Color3.new(1, 1, 1), Enum.Font.Creepster)
	bannerTitle.AnchorPoint = Vector2.new(0.5, 0.5)
	bannerTitle.Position = UDim2.new(0.5, 0, 0, 57)
	bannerTitle.Size = UDim2.new(1, 0, 0, 115)
	bannerTitle.TextXAlignment = Enum.TextXAlignment.Center
	bannerTitle.ZIndex = 2
	local bannerImg = Instance.new("ImageLabel")
	bannerImg.Size = UDim2.new(1, 0, 0, 129)
	bannerImg.BackgroundTransparency = 1
	bannerImg.ScaleType = Enum.ScaleType.Crop
	bannerImg.ZIndex = 3
	bannerImg.Visible = false
	bannerImg.Parent = banner
	corner(bannerImg, 14)
	task.spawn(function()
		local file = "Mulba_banner_girls.png"
		local ok, asset = pcall(function()
			if not (isfile and isfile(file)) then
				local body
				if request then
					local r = request({ Url = BANNER_URL, Method = "GET" })
					if r and r.StatusCode == 200 then body = r.Body end
				elseif http_request then
					body = http_request({ Url = BANNER_URL, Method = "GET" }).Body
				elseif game.HttpGet then
					body = game:HttpGet(BANNER_URL, true)
				end
				assert(body and #body > 100, "image non reçue")
				writefile(file, body)
			end
			return getcustomasset(file)
		end)
		if ok and asset and bannerImg.Parent then
			bannerImg.Image = asset
			bannerImg.Visible = true
			bannerTitle.Visible = false
		else
			Config.Log("[ESP] banniere Girls : " .. tostring(asset))
		end
	end)
	-- déplacement du menu en tirant la bannière
	do
		local bDrag, bStart, bPos = false, nil, nil
		banner.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				bDrag, bStart, bPos = true, input.Position, panel.Position
			end
		end)
		table.insert(globalConnections, UserInputService.InputChanged:Connect(function(input)
			if bDrag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				local d = input.Position - bStart
				panel.Position = UDim2.new(bPos.X.Scale, bPos.X.Offset + d.X, bPos.Y.Scale, bPos.Y.Offset + d.Y)
			end
		end))
		table.insert(globalConnections, UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				bDrag = false
			end
		end))
	end

	-- Trait sous la barre d'onglets, sur toute la largeur, avec le même effet violet animé que les interrupteurs activés.
	local tabLine = Instance.new("Frame")
	tabLine.Name = "TabLine"
	tabLine.Size = UDim2.new(1, 0, 0, 2)
	tabLine.BackgroundColor3 = Color3.new(1, 1, 1)
	tabLine.BorderSizePixel = 0
	tabLine.LayoutOrder = 1
	tabLine.Visible = false
	tabLine.Parent = body
	local tabLineGrad = Instance.new("UIGradient")
	tabLineGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(205, 120, 255)),
		ColorSequenceKeypoint.new(0.25, Color3.fromRGB(110, 35, 200)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(205, 120, 255)),
		ColorSequenceKeypoint.new(0.75, Color3.fromRGB(110, 35, 200)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(205, 120, 255)),
	})
	tabLineGrad.Parent = tabLine
	table.insert(globalConnections, RunService.RenderStepped:Connect(function()
		if tabLine.Visible then tabLineGrad.Offset = Vector2.new(math.sin(os.clock() * 1.6) * 0.5, 0) end
	end))

	-- Fine ligne violette animée sous l'en-tête (PC)
	local headLine = Instance.new("Frame")
	headLine.Size = UDim2.new(1, -28, 0, 2)
	headLine.Position = UDim2.new(0, 14, 1, -3)
	headLine.ZIndex = 6
	headLine.BackgroundColor3 = Color3.new(1, 1, 1)
	headLine.BorderSizePixel = 0
	headLine.Visible = false
	headLine.Parent = header
	local headGrad = Instance.new("UIGradient")
	headGrad.Color = ColorSequence.new(Color3.fromRGB(200, 120, 255), Color3.fromRGB(120, 50, 220))
	headGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.1), NumberSequenceKeypoint.new(1, 1),
	})
	headGrad.Parent = headLine
	table.insert(globalConnections, RunService.RenderStepped:Connect(function()
		if headLine.Visible then headGrad.Offset = Vector2.new(math.sin(os.clock() * 1.3) * 0.45, 0) end
	end))

	-- Pied de page du modèle : filet violet foncé, texte à gauche, compteur d'onglet à droite.
	local footer = Instance.new("Frame")
	footer.Name = "Profile"
	footer.Size = UDim2.new(1, 0, 0, 42)
	footer.BackgroundColor3 = Color3.new(0, 0, 0)
	footer.BackgroundTransparency = 0.15
	footer.BorderSizePixel = 0
	footer.LayoutOrder = 3
	footer.Parent = panel
	corner(footer, 14)
	local footLine = Instance.new("Frame")
	footLine.Size = UDim2.new(0.5, 0, 0, 2) -- trait court, centré
	footLine.AnchorPoint = Vector2.new(0.5, 0)
	footLine.Position = UDim2.new(0.5, 0, 0, 0)
	footLine.BackgroundColor3 = Color3.new(1, 1, 1)
	footLine.BorderSizePixel = 0
	footLine.ZIndex = 2
	footLine.Parent = footer
	-- même effet violet animé que le trait des onglets
	local footGrad = Instance.new("UIGradient")
	footGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(205, 120, 255)),
		ColorSequenceKeypoint.new(0.25, Color3.fromRGB(110, 35, 200)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(205, 120, 255)),
		ColorSequenceKeypoint.new(0.75, Color3.fromRGB(110, 35, 200)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(205, 120, 255)),
	})
	footGrad.Parent = footLine
	table.insert(globalConnections, RunService.RenderStepped:Connect(function()
		if footer.Visible then footGrad.Offset = Vector2.new(math.sin(os.clock() * 1.6) * 0.5, 0) end
	end))
	local footText = makeText(footer, "discord.gg/mulbaX", 12, Color3.new(1, 1, 1), Enum.Font.Gotham)
	footText.Position = UDim2.fromOffset(14, 0)
	footText.Size = UDim2.new(0.7, -28, 1, 0)
	footText.ZIndex = 3
	footText:SetAttribute("NoFont", true)
	local footCount = makeText(footer, "1/" .. #tabs, 12, Color3.new(1, 1, 1), Enum.Font.Gotham)
	footCount.AnchorPoint = Vector2.new(1, 0)
	footCount.Position = UDim2.new(1, -14, 0, 0)
	footCount.Size = UDim2.new(0.3, 0, 1, 0)
	footCount.TextXAlignment = Enum.TextXAlignment.Right
	footCount.ZIndex = 3
	footCount:SetAttribute("NoFont", true)
	local function updateCount()
		local idx = buttonGui:GetAttribute("TabIndex") or 1
		footCount.Text = idx .. "/" .. #tabs
	end
	buttonGui:GetAttributeChangedSignal("TabIndex"):Connect(updateCount)
	updateCount()

	-- Boutons de fenêtre façon Windows (PC) : _ réduire, carré agrandir/réduire, croix fermer (décharge le script).
	local function winButton(xOff)
		local b = Instance.new("TextButton")
		b.Size = UDim2.fromOffset(30, 24)
		b.Position = UDim2.new(1, xOff, 0, 4)
		b.BackgroundColor3 = Color3.new(1, 1, 1)
		b.BackgroundTransparency = 1
		b.Text = ""
		b.AutoButtonColor = false
		b.Parent = header
		corner(b, 6)
		b.BackgroundColor3 = Color3.new(0, 0, 0)
		b.BackgroundTransparency = 0.45
		b.ZIndex = 8
		b.MouseEnter:Connect(function() b.BackgroundTransparency = 0.15 end)
		b.MouseLeave:Connect(function() b.BackgroundTransparency = buttonGui:GetAttribute("Pc") and 0.45 or 1 end)
		return b
	end
	local function bar(parent, w, h, rot)
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromScale(0.5, 0.5)
		f.Size = UDim2.fromOffset(w, h)
		f.BackgroundColor3 = Color3.new(1, 1, 1)
		f.BorderSizePixel = 0
		f.Rotation = rot or 0
		f.Parent = parent
		return f
	end
	corner(collapse, 6)
	collapse.MouseEnter:Connect(function() if buttonGui:GetAttribute("Pc") then collapse.BackgroundTransparency = 0.15 end end)
	collapse.MouseLeave:Connect(function() collapse.BackgroundTransparency = buttonGui:GetAttribute("Pc") and 0.45 or 1 end)
	local maxBtn = winButton(-70)
	local box = Instance.new("Frame")
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.Position = UDim2.fromScale(0.5, 0.5)
	box.Size = UDim2.fromOffset(11, 11)
	box.BackgroundTransparency = 1
	box.Parent = maxBtn
	local boxStroke = Instance.new("UIStroke")
	boxStroke.Color = Color3.new(1, 1, 1)
	boxStroke.Thickness = 1.5
	boxStroke.Parent = box
	local closeBtn = winButton(-40)
	bar(closeBtn, 15, 2, 45)
	bar(closeBtn, 15, 2, -45)
	local minGlyph = bar(collapse, 12, 2, 0)
	minGlyph.Position = UDim2.new(0.5, 0, 0.5, 4)
	closeBtn.MouseButton1Click:Connect(function() unload() end)
	maxBtn.MouseButton1Click:Connect(function()
		Config.PcBig = not Config.PcBig
		setLayout(wantPc())
	end)
	local function refresh()
		local pc = true
		local mobile = isMobile()
		buttonGui:SetAttribute("Mobile", mobile)
		maxBtn.Visible, closeBtn.Visible = false, false -- plus de boutons _ □ ✕ en haut à droite
		banner.Visible = pc
		headLine.Visible = false
		tabLine.Visible = false -- trait sous les onglets supprimé
		footer.Visible = pc
		headLine.Parent = pc and banner or header
		header.Size = pc and UDim2.new(1, 0, 0, 0) or UDim2.new(1, 0, 0, 32)
		header.LayoutOrder = 0
		header.ZIndex = 6
		accentDot.Visible = not pc
		collapse.ZIndex = 8
		collapse.BackgroundColor3 = Color3.new(0, 0, 0)
		collapse.BackgroundTransparency = 0.45
		minGlyph.Visible = false
		collapse.Visible = mobile -- sur mobile seulement : bouton pour cacher le menu (il n'y a pas de touche)
		collapse.Text = "-"
		collapse.TextColor3 = Color3.new(1, 1, 1)
		collapse.Size = UDim2.fromOffset(30, 24)
		collapse.Position = UDim2.new(1, -36, 0, 4)
		setLayout(pc)
	end
	refresh()

	-- Touche pour cacher / rouvrir le menu (il n'y a plus de bouton _ en PC).
	table.insert(globalConnections, UserInputService.InputBegan:Connect(function(input, processed)
		if processed then return end
		if input.KeyCode == Enum.KeyCode.RightControl and buttonGui:GetAttribute("Pc") == true then
			panel.Visible = not panel.Visible
		end
	end))

	-- Ombre douce derrière le menu PC (3 couches noires comme dans le modèle). Frère du menu : suit sa position et sa taille.
	local shadows = {}
	for _, layer in ipairs({ { 24, 0.93 }, { 14, 0.88 }, { 6, 0.8 } }) do
		local f = Instance.new("Frame")
		f.Name = "PcShadow"
		f.BackgroundColor3 = Color3.new(0, 0, 0)
		f.BackgroundTransparency = layer[2]
		f.BorderSizePixel = 0
		f.ZIndex = 0
		f.Visible = false
		f.Parent = buttonGui
		corner(f, 14 + layer[1] / 2)
		shadows[#shadows + 1] = { f = f, grow = layer[1] }
	end
	table.insert(globalConnections, RunService.RenderStepped:Connect(function()
		local show = panel.Visible and buttonGui:GetAttribute("Pc") == true
		for _, sh in ipairs(shadows) do
			sh.f.Visible = show
			if show then
				local g = sh.grow
				sh.f.Position = UDim2.new(panel.Position.X.Scale, panel.Position.X.Offset - g / 2, panel.Position.Y.Scale, panel.Position.Y.Offset - g / 2 + 4)
				sh.f.Size = UDim2.fromOffset(panel.AbsoluteSize.X + g, panel.AbsoluteSize.Y + g)
			end
		end
	end))

	-- Effet de lancement : un contour violet (même effet que les boutons) fait le tour de l'écran en se remplissant,
	-- puis le menu s'ouvre. Tout est protégé par pcall : si quelque chose échoue, le menu s'affiche quand même.
	if Config.Intro ~= false and buttonGui:GetAttribute("Pc") == true then -- PC seulement : sur mobile le menu s'ouvre tout de suite
		panel.Visible = false
		task.spawn(function()
			local okIntro, errIntro = pcall(function()
				local inset = game:GetService("GuiService"):GetGuiInset()
				local intro = Instance.new("Frame")
				intro.Name = "WrenchIntro"
				intro.BackgroundTransparency = 1
				intro.Position = UDim2.fromOffset(0, -inset.Y)
				intro.Size = UDim2.new(1, 0, 1, inset.Y)
				intro.ZIndex = 50
				intro.Parent = buttonGui
				-- 1) fond noir transparent qui apparaît sur tout l'écran
				local dim = Instance.new("Frame")
				dim.BackgroundColor3 = Color3.new(0, 0, 0)
				dim.BackgroundTransparency = 1
				dim.BorderSizePixel = 0
				dim.Size = UDim2.fromScale(1, 1)
				dim.ZIndex = 49
				dim.Parent = intro
				TweenService:Create(dim, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0.45 }):Play()
				task.wait(0.55)
				-- 2) un trait violet (même effet que les boutons) fait le tour de l'écran SANS se remplir : un segment qui court sur les bords
				local W, H = intro.AbsoluteSize.X, intro.AbsoluteSize.Y
				local T, P = 2, 2 * (W + H)
				local L = P * 0.2 -- longueur du segment
				local segs = {}
				for i = 1, 8 do
					local f = Instance.new("Frame")
					f.BackgroundColor3 = Color3.new(1, 1, 1)
					f.BorderSizePixel = 0
					f.ZIndex = 51
					f.Visible = false
					f.Parent = intro
					local g = Instance.new("UIGradient")
					g.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(215, 140, 255)),
						ColorSequenceKeypoint.new(0.5, Color3.fromRGB(110, 35, 200)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(215, 140, 255)),
					})
					g.Parent = f
					table.insert(trackGrads, g)
					segs[i] = f
				end
				-- côtés dans le sens des aiguilles d'une montre : haut, droite, bas, gauche (position le long du périmètre)
				local sides = { { 0, W }, { W, W + H }, { W + H, 2 * W + H }, { 2 * W + H, P } }
				local lapTime, laps, t0 = 1.5, 2, os.clock()
				while true do
					local el = os.clock() - t0
					if el >= lapTime * laps then break end
					local sHead = el / lapTime * P
					local h = sHead % P
					local idx = 0
					for si, sd in ipairs(sides) do
						for k = 0, 1 do
							idx = idx + 1
							local f = segs[idx]
							local lo = math.max(h - L + k * P, sd[1])
							local hi = math.min(h + k * P, sd[2])
							if k == 1 and sHead < P then hi = lo end -- 1er tour : le segment sort du coin
							if hi > lo then
								f.Visible = true
								if si == 1 then
									f.Position, f.Size = UDim2.fromOffset(lo, 0), UDim2.fromOffset(hi - lo, T)
								elseif si == 2 then
									f.Position, f.Size = UDim2.fromOffset(W - T, lo - W), UDim2.fromOffset(T, hi - lo)
								elseif si == 3 then
									f.Position, f.Size = UDim2.fromOffset(W - (hi - (W + H)), H - T), UDim2.fromOffset(hi - lo, T)
								else
									f.Position, f.Size = UDim2.fromOffset(0, H - (hi - (2 * W + H))), UDim2.fromOffset(T, hi - lo)
								end
							else
								f.Visible = false
							end
						end
					end
					RunService.RenderStepped:Wait()
				end
				-- 3) le trait s'efface
				for _, f in ipairs(segs) do
					TweenService:Create(f, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { BackgroundTransparency = 1 }):Play()
				end
				task.wait(0.45)
				-- 4) le menu apparaît pendant que le fond noir s'efface
				local sc = panel:FindFirstChild("PanelScale")
				local target = sc and sc.Scale or 1
				if sc then sc.Scale = target * 0.85 end
				panel.Visible = true
				if sc then TweenService:Create(sc, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = target }):Play() end
				TweenService:Create(dim, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { BackgroundTransparency = 1 }):Play()
				task.wait(0.65)
				intro:Destroy()
			end)
			if not okIntro then
				Config.Log("[ESP] intro : " .. tostring(errIntro))
				pcall(function() panel.Visible = true end)
			end
		end)
	end
	Config.Log("[ESP] interface prete")
end) if not okUi then Config.Log("[ESP] interface : " .. tostring(errUi)) pcall(function() panel.Visible = true end) end end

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

-- Mon perso transparent : parts en transparence locale + Highlight violet/noir. Rien n'est envoyé au serveur
-- (les autres joueurs te voient normalement). Désactivé automatiquement en vue à la première personne.
do
	local highlight, cachedChar, parts, lastScan, applied = nil, nil, {}, 0, false
	local function restore()
		if highlight then
			highlight:Destroy()
			highlight = nil
		end
		for _, part in ipairs(parts) do
			if part.Parent then part.LocalTransparencyModifier = 0 end
		end
		applied = false
	end
	shared.WrenchEspSelfRestore = restore
	table.insert(globalConnections, RunService.RenderStepped:Connect(function()
		local character = localPlayer.Character
		local camera = workspace.CurrentCamera
		if not Config.SelfGhost or Config.MonkeySkin or not character or not camera then
			if applied then restore() end
			return
		end
		if character ~= cachedChar or os.clock() - lastScan > 1 then
			cachedChar, lastScan = character, os.clock()
			parts = {}
			for _, d in ipairs(character:GetDescendants()) do
				if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then table.insert(parts, d) end
			end
		end
		local head = character:FindFirstChild("Head")
		if head and (camera.CFrame.Position - head.Position).Magnitude < 2 then
			-- première personne : on laisse le jeu gérer
			if highlight then highlight.Enabled = false end
			return
		end
		-- skin violet/noir (comme l'ESP et le FOV), quasi invisible : remplissage violet par-dessus les couleurs (cheveux, vêtements) du perso
		if not highlight or highlight.Parent ~= character then
			if highlight then highlight:Destroy() end
			highlight = Instance.new("Highlight")
			highlight.Adornee = character
			highlight.FillColor = Color3.fromRGB(150, 50, 235)
			highlight.FillTransparency = 0.75
			highlight.OutlineColor = Color3.fromRGB(20, 0, 40)
			highlight.OutlineTransparency = 0.2
			highlight.DepthMode = Enum.HighlightDepthMode.Occluded
			highlight.Parent = character
		end
		highlight.Enabled = true
		for _, part in ipairs(parts) do
			if part.Parent then part.LocalTransparencyModifier = 0.98 end -- quasi invisible : seul le blanc du Highlight reste
		end
		applied = true
	end))
end

-- Perso droit : à chaque image, la rotation (inclinaison) des articulations du tronc et du cou est remise à zéro après
-- l'animation. Seule la rotation est supprimée, la position des articulations reste ; les jambes et les bras continuent
-- d'être animés. C'est un réglage d'affichage local : le serveur ne reçoit pas ces modifications.
do
	local cachedChar, joints, lastScan = nil, {}, 0
	local TRUNK = { Root = true, RootJoint = true, Waist = true, Neck = true }
	-- jambes : plus de cycle de marche/course (hanches, genoux, chevilles remis droits) ; les bras gardent leur animation
	local function isRigid(name)
		return TRUNK[name] or name:find("Hip") ~= nil or name:find("Knee") ~= nil or name:find("Ankle") ~= nil
	end
	local function straighten()
		if not Config.StayUpright then return end
		local character = localPlayer.Character
		if not character then return end
		if character ~= cachedChar or os.clock() - lastScan > 1 then
			cachedChar, lastScan = character, os.clock()
			joints = {}
			for _, d in ipairs(character:GetDescendants()) do
				if d:IsA("Motor6D") and isRigid(d.Name) then table.insert(joints, d) end
			end
		end
		for _, joint in ipairs(joints) do
			if joint.Parent then
				joint.Transform = CFrame.new(joint.Transform.Position)
			end
		end
	end
	-- Scan + blocage des animations de déplacement : chaque animation jouée sur ton perso est listée une fois dans la
	-- console ([ANIM] nom, id, priorité), et celles de marche/course/saut/chute/escalade/nage/repos sont arrêtées
	-- (par mot du nom, ou par priorité Core/Idle/Movement). Local : les animations d'arme (priorité Action) ne sont pas touchées.
	local seenAnims = {}
	local MOVE_WORDS = { "walk", "run", "jump", "fall", "climb", "swim", "idle", "sprint", "land", "sit", "toolnone" }
	local MOVE_PRIORITY = { [Enum.AnimationPriority.Core] = true, [Enum.AnimationPriority.Idle] = true, [Enum.AnimationPriority.Movement] = true }
	local function blockMoveAnims()
		if not Config.StayUpright then return end
		local character = localPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
		if not animator then return end
		for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
			local animation = track.Animation
			local id = animation and animation.AnimationId or "?"
			local name = string.lower(track.Name)
			local block = MOVE_PRIORITY[track.Priority] == true
			for _, word in ipairs(MOVE_WORDS) do
				if string.find(name, word, 1, true) then block = true break end
			end
			if not seenAnims[id] then
				seenAnims[id] = true
				Config.Log(("[ANIM] %s | %s | priorite %s | %s"):format(track.Name, tostring(id), tostring(track.Priority), block and "BLOQUEE" or "laissee"))
			end
			if block then track:Stop(0) end
		end
	end
	table.insert(globalConnections, RunService.Heartbeat:Connect(blockMoveAnims))
	-- plusieurs points d'accroche : l'animation est appliquée à un moment variable de l'image, la dernière écriture gagne
	table.insert(globalConnections, RunService.Stepped:Connect(straighten))
	table.insert(globalConnections, RunService.Heartbeat:Connect(straighten))
	table.insert(globalConnections, RunService.RenderStepped:Connect(straighten))
	pcall(function()
		RunService:BindToRenderStep("WrenchEspUpright", Enum.RenderPriority.Last.Value, straighten)
	end)
end

-- Skin de singe (local) : vrai corps de singe (membres arrondis, tête, oreilles, queue) collé sur ton perso, dont le corps
-- d'origine est rendu invisible chez toi. Tout est fait côté client : rien n'est envoyé au serveur, les autres joueurs
-- te voient avec ton vrai skin. Désactiver l'option (ou décharger le script) remet tout en place.
do
	local undo, extra, cachedChar, lastCheck, active = {}, {}, nil, 0, false
	local warnedFix = false
	local FUR, TAN = Color3.fromRGB(112, 70, 38), Color3.fromRGB(214, 172, 128)
	local function restore()
		for _, fn in ipairs(undo) do pcall(fn) end
		for _, part in ipairs(extra) do pcall(part.Destroy, part) end
		undo, extra, active = {}, {}, false
	end
	shared.WrenchEspMonkeyRestore = restore
	local function attach(base, shape, size, color, offset)
		local part = Instance.new("Part")
		part.Shape = shape
		part.Size = size
		part.Color = color
		part.Material = Enum.Material.Fabric
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.Massless = true
		part.CastShadow = false
		part.CFrame = base.CFrame * offset
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = base
		weld.Part1 = part
		weld.Parent = part
		part.Parent = base
		table.insert(extra, part)
	end
	local function monkeyHead(head)
		local hs = head.Size
		-- tête : boule de fourrure, masque clair, museau, yeux, sourcils, oreilles
		attach(head, Enum.PartType.Ball, Vector3.new(hs.X * 1.15, hs.Y * 1.1, hs.Z * 1.15), FUR, CFrame.new())
		attach(head, Enum.PartType.Ball, Vector3.new(hs.X * 0.85, hs.Y * 0.7, hs.Z * 0.45), TAN, CFrame.new(0, -hs.Y * 0.05, -hs.Z * 0.42))
		attach(head, Enum.PartType.Ball, Vector3.new(hs.X * 0.6, hs.Y * 0.42, hs.Z * 0.4), TAN, CFrame.new(0, -hs.Y * 0.25, -hs.Z * 0.6))
		attach(head, Enum.PartType.Ball, Vector3.new(hs.Y * 0.16, hs.Y * 0.1, hs.Y * 0.08), Color3.fromRGB(40, 25, 15), CFrame.new(0, -hs.Y * 0.15, -hs.Z * 0.8))
		for _, x in ipairs({ -1, 1 }) do
			attach(head, Enum.PartType.Ball, Vector3.new(hs.Y * 0.22, hs.Y * 0.22, hs.Y * 0.1), Color3.new(1, 1, 1), CFrame.new(x * hs.X * 0.22, hs.Y * 0.18, -hs.Z * 0.62))
			attach(head, Enum.PartType.Ball, Vector3.new(hs.Y * 0.12, hs.Y * 0.12, hs.Y * 0.1), Color3.new(0, 0, 0), CFrame.new(x * hs.X * 0.22, hs.Y * 0.18, -hs.Z * 0.67))
			attach(head, Enum.PartType.Ball, Vector3.new(hs.X * 0.3, hs.Y * 0.1, hs.Z * 0.15), FUR, CFrame.new(x * hs.X * 0.22, hs.Y * 0.35, -hs.Z * 0.6))
			attach(head, Enum.PartType.Ball, Vector3.new(hs.X * 0.5, hs.X * 0.5, hs.Z * 0.2), FUR, CFrame.new(x * hs.X * 0.68, hs.Y * 0.1, 0))
			attach(head, Enum.PartType.Ball, Vector3.new(hs.X * 0.32, hs.X * 0.32, hs.Z * 0.2), TAN, CFrame.new(x * hs.X * 0.68, hs.Y * 0.1, -hs.Z * 0.08))
		end
	end
	-- Vrai corps de singe : ton perso d'origine est rendu invisible (localement) et un corps de singe, fait de formes
	-- arrondies, est collé membre par membre. Il suit donc tes animations et tes déplacements.
	local function apply(character, head, torso)
		active = true
		local hs = head.Size
		for _, child in ipairs(character:GetChildren()) do
			if child:IsA("BasePart") and child.Name ~= "HumanoidRootPart" then
				child.LocalTransparencyModifier = 1
				table.insert(undo, function() child.LocalTransparencyModifier = 0 end)
				if child ~= head then
					local sz, nm = child.Size, child.Name
					local isHand = nm:find("Hand") ~= nil or nm:find("Foot") ~= nil
					local isArm = nm:find("Arm") ~= nil
					local isTorso = child == torso or nm == "LowerTorso"
					local color = isHand and TAN or FUR
					local scale = isHand and Vector3.new(1.25, 1.3, 1.5) or isArm and Vector3.new(1.0, 1.25, 1.0) or isTorso and Vector3.new(1.05, 1.0, 1.2) or Vector3.new(1.1, 1.05, 1.1)
					attach(child, Enum.PartType.Ball, Vector3.new(sz.X * scale.X, sz.Y * scale.Y, sz.Z * scale.Z), color, CFrame.new(0, 0, isHand and -sz.Z * 0.15 or 0))
				end
			end
		end
		for _, d in ipairs(character:GetDescendants()) do
			if d:IsA("Accessory") then
				for _, part in ipairs(d:GetDescendants()) do
					if part:IsA("BasePart") then
						part.LocalTransparencyModifier = 1
						table.insert(undo, function() part.LocalTransparencyModifier = 0 end)
					end
				end
			end
		end
		monkeyHead(head)
		-- ventre clair et queue
		local t = torso.Size
		attach(torso, Enum.PartType.Ball, Vector3.new(t.X * 0.75, t.Y * 0.85, t.Z * 0.5), TAN, CFrame.new(0, 0, -t.Z * 0.45))
		local base = character:FindFirstChild("LowerTorso") or torso
		local bs = base.Size
		for i = 1, 7 do
			local d = hs.Y * (0.42 - i * 0.03)
			attach(base, Enum.PartType.Ball, Vector3.new(d, d, d), FUR, CFrame.new(0, -bs.Y * 0.2 + i * i * hs.Y * 0.035, bs.Z * 0.6 + i * hs.Y * 0.26))
		end
	end
	-- Skin du corps "Femme" : bundle officiel Roblox "Woman" (id 239), ses 6 pièces sont posées comme celles du singe
	local WOMAN_IDS = { 86499666, 86499698, 86499716, 86499753, 86499793, 10725626210 }
	local WOMAN_HEAD = 10725626210
	local SKIN_TONE = Color3.fromRGB(234, 184, 146)
	local lastPreset = nil
	local function femme() return Config.BodySkin == "Femme" end
	local function wanted() return Config.MonkeySkin or femme() end
	local function pigeonId() return femme() and 0 or (tonumber(Config.PigeonSuitId) or 0) end
	local function assetIds() return femme() and WOMAN_IDS or Config.MonkeyAssetIds end
	local function headId() return femme() and WOMAN_HEAD or Config.MonkeyHeadAssetId end
	table.insert(globalConnections, RunService.Heartbeat:Connect(function()
		local character = localPlayer.Character
		if cachedChar and lastPreset ~= Config.BodySkin then
			if active then restore() end
			cachedChar = nil
		end
		lastPreset = Config.BodySkin
		if not wanted() or not character then
			if active then restore() end
			cachedChar = nil
			return
		end
		if character ~= cachedChar then
			if active then restore() end
			cachedChar = nil
			local head = character:FindFirstChild("Head")
			local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if head and torso and humanoid then
				cachedChar = character
				if pigeonId() > 0 then
					active = true
					-- costume du catalogue : chargé avec ses vrais mesh et textures (ids affichés dans la console), puis porté
					-- ton corps reste visible : on remet d'abord à zéro toute transparence locale laissée par une version précédente
					for _, d in ipairs(character:GetDescendants()) do
						if d:IsA("BasePart") then d.LocalTransparencyModifier = 0 end
					end
					task.spawn(function()
						local built = 0
						local ok, err = pcall(function()
							local objects = game:GetObjects("rbxassetid://" .. tostring(Config.PigeonSuitId))
							for _, root in ipairs(objects) do
								for _, d in ipairs(root:GetDescendants()) do
									if d:IsA("LuaSourceContainer") then d:Destroy() end -- jamais de script venu d'un modèle
								end
								local list = root:GetDescendants()
								table.insert(list, root)
								for _, d in ipairs(list) do
									if d:IsA("MeshPart") then
										Config.Log(("[Costume] MeshPart %s | mesh=%s | texture=%s"):format(d.Name, tostring(d.MeshId), tostring(d.TextureID)))
									elseif d:IsA("SpecialMesh") then
										Config.Log(("[Costume] SpecialMesh %s | mesh=%s | texture=%s"):format(d.Name, tostring(d.MeshId), tostring(d.TextureId)))
									elseif d:IsA("SurfaceAppearance") then
										Config.Log(("[Costume] SurfaceAppearance | color=%s | normal=%s"):format(tostring(d.ColorMap), tostring(d.NormalMap)))
									end
								end
								if root:IsA("Accessory") then
									humanoid:AddAccessory(root)
									table.insert(extra, root)
									built += 1
								else
									for _, mesh in ipairs(list) do
										local limb = mesh:IsA("MeshPart") and character:FindFirstChild(mesh.Name) or nil
										if limb and limb:IsA("BasePart") and limb.Name ~= "HumanoidRootPart" then
											local clone = mesh:Clone()
											for _, child in ipairs(clone:GetChildren()) do
												if child:IsA("JointInstance") or child:IsA("WeldConstraint") or child:IsA("Weld") then child:Destroy() end
											end
											clone.Anchored, clone.CanCollide, clone.CanQuery, clone.CanTouch, clone.Massless = false, false, false, false, true
											clone.CFrame = limb.CFrame
											local weld = Instance.new("WeldConstraint")
											weld.Part0, weld.Part1, weld.Parent = limb, clone, clone
											clone.Parent = limb
											table.insert(extra, clone)
											limb.LocalTransparencyModifier = 1
											table.insert(undo, function() limb.LocalTransparencyModifier = 0 end)
											built += 1
										end
									end
									if built == 0 then root:Destroy() end
								end
							end
							assert(built > 0, "aucune pièce du costume n'a pu être posée")
						end)
						if ok then
							Config.Log("[Costume] costume pose : " .. built .. " element(s)")
						else
							Config.Log("[Costume] impossible : " .. tostring(err))
						end
					end)
				elseif type(assetIds()) == "table" and #assetIds() > 0 then
					active = true
					-- vraies parties du catalogue : chargées avec leurs mesh et textures, collées sur tes membres (même nom),
					-- ton corps d'origine est rendu invisible chez toi
					task.spawn(function()
						local built, headBuilt = 0, false
						local ok, err = pcall(function()
							for _, assetId in ipairs(assetIds()) do
								local objects = game:GetObjects("rbxassetid://" .. tostring(assetId))
								for _, root in ipairs(objects) do
									for _, d in ipairs(root:GetDescendants()) do
										if d:IsA("LuaSourceContainer") then d:Destroy() end -- jamais de script venu d'un modèle
									end
									local list = root:GetDescendants()
									table.insert(list, root)
									for _, mesh in ipairs(list) do
										local limb = mesh:IsA("MeshPart") and character:FindFirstChild(mesh.Name) or nil
										if assetId == headId() then
											local detail = ""
											if mesh:IsA("MeshPart") then detail = " | mesh=" .. tostring(mesh.MeshId) .. " | texture=" .. tostring(mesh.TextureID)
											elseif mesh:IsA("SpecialMesh") then detail = " | mesh=" .. tostring(mesh.MeshId) .. " | texture=" .. tostring(mesh.TextureId) end
											Config.Log(("[Singe] contenu tete : %s %s%s"):format(mesh.ClassName, mesh.Name, detail))
											-- la tête peut être un MeshPart ou une Part avec SpecialMesh, de n'importe quel nom : on prend la première
											if not headBuilt and mesh:IsA("BasePart") and mesh.Parent ~= nil and (mesh:IsA("MeshPart") or mesh:FindFirstChildOfClass("SpecialMesh")) then
												limb = head
											end
										end
										if mesh:IsA("MeshPart") and not limb then Config.Log("[Singe] piece sans membre correspondant : " .. mesh.Name) end
										if mesh:IsA("MeshPart") and mesh.MeshId == "" and limb then
											Config.Log("[Singe] piece sans mesh ignoree (ton membre d'origine reste visible) : " .. mesh.Name)
										elseif limb and limb:IsA("BasePart") and limb.Name ~= "HumanoidRootPart" and mesh:IsA("BasePart") then
											local clone = mesh:Clone()
											for _, child in ipairs(clone:GetChildren()) do
												if child:IsA("JointInstance") or child:IsA("WeldConstraint") or child:IsA("Weld") then child:Destroy() end
											end
											clone.Anchored = false
											clone.CanCollide = false
											clone.CanQuery = false
											clone.CanTouch = false
											clone.Massless = true
											clone.CastShadow = false
											-- même échelle que ton membre (proportions du mesh conservées), centré dessus
											local fit = limb.Size.Magnitude / math.max(clone.Size.Magnitude, 0.001)
											clone.Size = clone.Size * math.clamp(fit, 0.3, 3)
											clone.CFrame = limb.CFrame
											-- sans texture ni apparence de surface le mesh sort noir : on lui donne la fourrure
											local isMeshPart = clone:IsA("MeshPart")
											local hasLook = clone:FindFirstChildOfClass("SurfaceAppearance") ~= nil or (isMeshPart and clone.TextureID ~= "") or clone:FindFirstChildOfClass("SpecialMesh") ~= nil
											if not hasLook then clone.Color = femme() and SKIN_TONE or FUR end
											Config.Log(("[Singe] pose %s (%s) | surface=%s"):format(clone.Name, clone.ClassName, tostring(clone:FindFirstChildOfClass("SurfaceAppearance") ~= nil)))
											local weld = Instance.new("WeldConstraint")
											weld.Part0 = limb
											weld.Part1 = clone
											weld.Parent = clone
											clone.Parent = limb
											table.insert(extra, clone)
											limb.LocalTransparencyModifier = 1
											table.insert(undo, function() limb.LocalTransparencyModifier = 0 end)
											built += 1
											if limb.Name == "Head" then headBuilt = true end
										end
									end
									root:Destroy()
								end
							end
							assert(built > 0, "aucune partie du bundle ne correspond aux membres de ton perso")
							if not headBuilt then
								if femme() then
									Config.Log("[Singe] tete du bundle introuvable : ta tete d'origine reste visible")
									head.LocalTransparencyModifier = 0
								else
									Config.Log("[Singe] tete du bundle introuvable : tete de singe dessinee a la place")
									monkeyHead(head)
								end
							end
						end)
						if ok and cachedChar == character then
							for _, d in ipairs(character:GetDescendants()) do
								if d:IsA("Accessory") then
									for _, part in ipairs(d:GetDescendants()) do
										if part:IsA("BasePart") then
											part.LocalTransparencyModifier = 1
											table.insert(undo, function() part.LocalTransparencyModifier = 0 end)
										end
									end
								end
							end
							Config.Log("[Singe] vrai skin du catalogue pose : " .. built .. " parties")
						elseif not ok then
							Config.Log("[Singe] skin du catalogue impossible (" .. tostring(err) .. ") : corps de singe dessine a la place")
							if cachedChar == character and wanted() and head.Parent and torso.Parent then
								restore()
								apply(character, head, torso)
							end
						end
					end)
				else
					apply(character, head, torso)
				end
			end
		elseif pigeonId() > 0 and os.clock() - lastCheck > 0.5 then
			lastCheck = os.clock()
			-- mode costume : ton corps doit rester visible, quoi qu'ait laissé une autre fonction ou le jeu
			local fixed = 0
			for _, d in ipairs(character:GetDescendants()) do
				if d:IsA("BasePart") and d.LocalTransparencyModifier ~= 0 then
					d.LocalTransparencyModifier = 0
					fixed += 1
				end
			end
			if fixed > 0 and not warnedFix then
				warnedFix = true
				Config.Log(("[Costume] %d partie(s) de ton corps etaient rendues invisibles : remises visibles (SelfGhost=%s, StayUpright=%s)"):format(fixed, tostring(Config.SelfGhost), tostring(Config.StayUpright)))
			end
		elseif #extra > 0 and os.clock() - lastCheck > 0.5 then
			lastCheck = os.clock()
			-- le jeu peut remettre la transparence : on la rétablit
			for _, child in ipairs(character:GetChildren()) do
				if child:IsA("BasePart") and child.Name ~= "HumanoidRootPart" and child.LocalTransparencyModifier ~= 1 then child.LocalTransparencyModifier = 1 end
				if child:IsA("Accessory") then
					for _, part in ipairs(child:GetDescendants()) do
						if part:IsA("BasePart") and part.LocalTransparencyModifier ~= 1 then part.LocalTransparencyModifier = 1 end
					end
				end
			end
		end
	end))
end

-- Véhicule en char d'assaut (local) : dès que tu es assis dans un véhicule, ses pièces sont rendues invisibles chez toi et un char
-- (chenilles, caisse, tourelle, canon) fait de pièces sans collision est collé sur le siège. Les autres joueurs voient la vraie voiture.
do
	local tankParts, hidden, currentModel = {}, {}, nil
	local mine = {}
	local builtStyle, builtCfg = nil, nil
	local function removeTank()
		for _, part in ipairs(tankParts) do pcall(part.Destroy, part) end
		for part in pairs(hidden) do
			if part.Parent then part.LocalTransparencyModifier = 0 end
		end
		tankParts, hidden, mine, currentModel, builtStyle, builtCfg = {}, {}, {}, nil, nil, nil
	end
	shared.WrenchEspTankRestore = removeTank
	shared.WrenchTankActive = function() return currentModel ~= nil end
	local function addPart(seat, shape, size, color, cf)
		local part = Instance.new("Part")
		part.Shape = shape
		part.Size = size
		part.Color = color
		part.Material = Enum.Material.Metal
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.Massless = true
		part.CastShadow = true
		part.CFrame = cf
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = seat
		weld.Part1 = part
		weld.Parent = part
		part.Parent = seat
		mine[part] = true
		table.insert(tankParts, part)
		return part
	end
	local function buildTank(seat, model)
		currentModel = model
		builtCfg = Config.VehicleStyle
		builtStyle = builtCfg
		if builtStyle == "Mix" then
			local list = { "Char", "Sport", "Camion", "Fourgon" }
			builtStyle = list[math.random(1, #list)]
		end
		local model_ = model
		local box, size = model:GetBoundingBox()
		-- le char : plus court que la première version (x1.25 en longueur), large (x1.5) et haut (x2.2), posé au même niveau du sol
		local L, W, H = math.max(size.X, size.Z) * 1.25, math.min(size.X, size.Z) * 1.5, size.Y * 2.2
		local up = seat.CFrame.UpVector
		local pos = box.Position - up * (size.Y / 2) + up * (H / 2)
		local base = CFrame.fromMatrix(pos, seat.CFrame.RightVector, up) -- le siège regarde vers l'avant (-Z)
		local function procedural()
			local OLIVE, GREEN = Color3.fromRGB(20, 20, 22), Color3.fromRGB(13, 13, 15) -- char tout noir (nuances très sombres pour garder les détails visibles)
			local TAN, DARK, STEEL = Color3.fromRGB(30, 30, 32), Color3.fromRGB(6, 6, 7), Color3.fromRGB(38, 38, 42)
			local block, cyl = Enum.PartType.Block, Enum.PartType.Cylinder
			local function box_(sx, sy, sz, color, cf) return addPart(seat, block, Vector3.new(sx, sy, sz), color, base * cf) end
			local function cylX(len, dia, color, cf) addPart(seat, cyl, Vector3.new(len, dia, dia), color, base * cf) end
			local function cylY(len, dia, color, cf) addPart(seat, cyl, Vector3.new(len, dia, dia), color, base * cf * CFrame.Angles(0, 0, math.pi / 2)) end
			local function cylZ(len, dia, color, cf) addPart(seat, cyl, Vector3.new(len, dia, dia), color, base * cf * CFrame.Angles(0, math.pi / 2, 0)) end
			-- chenilles, galets, barbotin et roue de tension
			for _, x in ipairs({ -1, 1 }) do
				local tx = x * W * 0.4
				box_(W * 0.2, H * 0.3, L * 0.96, DARK, CFrame.new(tx, -H * 0.33, 0)) -- chenille
				for i = 0, 5 do
					local wz = -L * 0.36 + i * L * 0.144
					cylX(W * 0.2, H * 0.26, DARK, CFrame.new(tx + x * W * 0.01, -H * 0.36, wz)) -- pneu du galet
					cylX(W * 0.22, H * 0.14, STEEL, CFrame.new(tx + x * W * 0.02, -H * 0.36, wz)) -- moyeu
				end
				for i = 0, 2 do
					cylX(W * 0.16, H * 0.08, STEEL, CFrame.new(tx, -H * 0.2, -L * 0.2 + i * L * 0.2)) -- rouleaux porteurs
				end
				cylX(W * 0.22, H * 0.34, STEEL, CFrame.new(tx + x * W * 0.02, -H * 0.32, L * 0.46)) -- barbotin
				cylX(W * 0.22, H * 0.3, STEEL, CFrame.new(tx + x * W * 0.02, -H * 0.34, -L * 0.47)) -- roue de tension
				box_(W * 0.24, H * 0.03, L * 0.98, GREEN, CFrame.new(tx, -H * 0.12, 0)) -- garde-boue
				for i = 0, 2 do
					cylX(W * 0.05, H * 0.07, DARK, CFrame.new(tx + x * W * 0.13, -H * 0.1, -L * 0.28 + i * L * 0.28)) -- caisse de rangement
				end
			end
			-- caisse, glacis, pont moteur
			box_(W * 0.62, H * 0.24, L * 0.9, OLIVE, CFrame.new(0, -H * 0.2, 0))
			box_(W * 0.62, H * 0.07, L * 0.26, OLIVE, CFrame.new(0, -H * 0.07, -L * 0.37) * CFrame.Angles(math.rad(-28), 0, 0)) -- glacis avant
			box_(W * 0.6, H * 0.05, L * 0.62, OLIVE, CFrame.new(0, -H * 0.075, L * 0.08)) -- pont
			box_(W * 0.46, H * 0.035, L * 0.2, STEEL, CFrame.new(0, -H * 0.045, L * 0.36)) -- grilles moteur
			for _, x in ipairs({ -1, 1 }) do
				box_(W * 0.1, H * 0.05, L * 0.04, TAN, CFrame.new(x * W * 0.24, -H * 0.14, -L * 0.455)) -- phares
			end
			-- flancs de caisse inclinés, trappe du pilote, câbles de remorquage, chenilles de rechange, bidons, feux arrière
			for _, x in ipairs({ -1, 1 }) do
				box_(W * 0.07, H * 0.18, L * 0.86, OLIVE, CFrame.new(x * W * 0.32, -H * 0.11, 0) * CFrame.Angles(0, 0, x * math.rad(-14)))
				cylZ(L * 0.7, W * 0.014, DARK, CFrame.new(x * W * 0.3, -H * 0.03, -L * 0.04)) -- câble de remorquage
				box_(W * 0.06, H * 0.025, L * 0.012, Color3.fromRGB(150, 20, 20), CFrame.new(x * W * 0.3, -H * 0.1, L * 0.455)) -- feu arrière
				cylY(H * 0.1, W * 0.1, GREEN, CFrame.new(x * W * 0.14, -H * 0.02, L * 0.4)) -- bidon
			end
			cylY(H * 0.025, W * 0.14, STEEL, CFrame.new(0, -H * 0.045, -L * 0.28)) -- trappe du pilote
			for i = -1, 1 do
				box_(W * 0.1, H * 0.012, L * 0.03, STEEL, CFrame.new(i * W * 0.14, -H * 0.075, -L * 0.36) * CFrame.Angles(math.rad(-28), 0, 0)) -- chenilles de rechange
			end
			-- maillons de chenille sur le dessus, jupes latérales, garde-boue arrière
			for _, x in ipairs({ -1, 1 }) do
				for i = 0, 11 do
					box_(W * 0.2, H * 0.014, L * 0.05, STEEL, CFrame.new(x * W * 0.4, -H * 0.178, -L * 0.45 + i * L * 0.082))
				end
				box_(W * 0.025, H * 0.17, L * 0.78, GREEN, CFrame.new(x * W * 0.53, -H * 0.27, 0))
				cylZ(L * 0.06, W * 0.05, STEEL, CFrame.new(x * W * 0.2, -H * 0.2, L * 0.5)) -- échappement
				box_(W * 0.2, H * 0.1, L * 0.012, DARK, CFrame.new(x * W * 0.4, -H * 0.3, L * 0.49)) -- bavette
			end
			-- camouflage
			box_(W * 0.26, H * 0.006, L * 0.28, GREEN, CFrame.new(-W * 0.14, -H * 0.045, -L * 0.05))
			box_(W * 0.22, H * 0.006, L * 0.22, TAN, CFrame.new(W * 0.17, -H * 0.045, L * 0.1))
			-- tourelle, masque, coupole, mitrailleuse, antenne, lance-fumigènes
			local ty = H * 0.04
			cylY(H * 0.13, W * 0.52, OLIVE, CFrame.new(0, ty, -L * 0.02))
			cylY(H * 0.06, W * 0.42, GREEN, CFrame.new(0, ty + H * 0.09, L * 0.0))
			box_(W * 0.3, H * 0.13, L * 0.09, STEEL, CFrame.new(0, ty + H * 0.01, -L * 0.17)) -- masque du canon
			cylY(H * 0.04, W * 0.14, STEEL, CFrame.new(W * 0.14, ty + H * 0.14, L * 0.05)) -- coupole du chef de char
			for k = 0, 5 do
				local a = k * math.pi / 3
				box_(W * 0.025, H * 0.025, W * 0.025, DARK, CFrame.new(W * 0.14 + math.cos(a) * W * 0.065, ty + H * 0.175, L * 0.05 + math.sin(a) * W * 0.065)) -- périscopes
			end
			cylY(H * 0.025, W * 0.13, GREEN, CFrame.new(-W * 0.12, ty + H * 0.125, L * 0.05)) -- trappe du chargeur
			box_(W * 0.44, H * 0.12, L * 0.14, OLIVE, CFrame.new(0, ty, L * 0.15)) -- coffre arrière de tourelle
			box_(W * 0.1, H * 0.05, L * 0.07, DARK, CFrame.new(W * 0.1, ty + H * 0.02, L * 0.22)) -- caisse de rangement
			cylZ(L * 0.12, W * 0.022, DARK, CFrame.new(W * 0.1, ty + H * 0.18, -L * 0.02)) -- mitrailleuse
			cylY(H * 0.32, W * 0.012, DARK, CFrame.new(-W * 0.18, ty + H * 0.22, L * 0.12)) -- antenne
			for i = -1, 1 do
				cylZ(L * 0.04, W * 0.03, DARK, CFrame.new(-W * 0.27, ty + H * 0.05 + i * H * 0.015, -L * 0.1 + i * L * 0.02)) -- lance-fumigènes
			end
			-- flancs de tourelle biseautés, plaques d'immatriculation, anneau de la mitrailleuse
			for _, x in ipairs({ -1, 1 }) do
				box_(W * 0.12, H * 0.13, L * 0.2, OLIVE, CFrame.new(x * W * 0.2, ty + H * 0.005, -L * 0.1) * CFrame.Angles(0, x * math.rad(28), 0))
				local plate = box_(W * 0.004, H * 0.1, L * 0.14, TAN, CFrame.new(x * W * 0.262, ty, L * 0.03))
				local gui = Instance.new("SurfaceGui")
				gui.Face = x == 1 and Enum.NormalId.Right or Enum.NormalId.Left
				gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
				gui.PixelsPerStud = 40
				gui.Parent = plate
				local label = Instance.new("TextLabel")
				label.Size = UDim2.fromScale(1, 1)
				label.BackgroundTransparency = 1
				label.Font = Enum.Font.GothamBlack
				label.Text = "MULBA MENU"
				label.TextScaled = true
				label.TextColor3 = Color3.fromRGB(205, 150, 255)
				label.Parent = gui
			end
			cylY(H * 0.012, W * 0.19, STEEL, CFrame.new(W * 0.14, ty + H * 0.165, L * 0.05)) -- anneau de la mitrailleuse
			-- plaque arrière "MULBA MENU" : fond sombre, cadre néon violet, texte en dégradé
		do
			local frame = box_(W * 0.4, H * 0.095, L * 0.008, Color3.fromRGB(175, 70, 255), CFrame.new(0, -H * 0.17, L * 0.5)) -- cadre néon derrière la plaque
			frame.Material = Enum.Material.Neon
			local rear = box_(W * 0.37, H * 0.075, L * 0.012, Color3.fromRGB(12, 8, 20), CFrame.new(0, -H * 0.17, L * 0.505))
			local gui = Instance.new("SurfaceGui")
			gui.Face = Enum.NormalId.Back
			gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			gui.PixelsPerStud = 40
			gui.Parent = rear
			local bg = Instance.new("Frame")
			bg.Size = UDim2.fromScale(1, 1)
			bg.BackgroundColor3 = Color3.fromRGB(12, 8, 20)
			bg.BorderSizePixel = 0
			bg.Parent = gui
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0.12, 0)
			corner.Parent = bg
			local stroke = Instance.new("UIStroke")
			stroke.Color = Color3.fromRGB(175, 70, 255)
			stroke.Thickness = 3
			stroke.Parent = bg
			local label = Instance.new("TextLabel")
			label.Size = UDim2.fromScale(0.9, 0.62)
			label.Position = UDim2.fromScale(0.05, 0.19)
			label.BackgroundTransparency = 1
			label.Font = Enum.Font.GothamBlack
			label.Text = "MULBA MENU"
			label.TextScaled = true
			label.TextColor3 = Color3.new(1, 1, 1)
			label.Parent = bg
			local grad = Instance.new("UIGradient")
			grad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(235, 170, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(140, 50, 230)),
			})
			grad.Rotation = 90
			grad.Parent = label
		end
		-- canon : fût, manchon, frein de bouche
			cylZ(L * 0.95, W * 0.06, DARK, CFrame.new(0, ty + H * 0.015, -L * 0.62))
			cylZ(L * 0.16, W * 0.095, STEEL, CFrame.new(0, ty + H * 0.015, -L * 0.28))
			cylZ(L * 0.12, W * 0.085, DARK, CFrame.new(0, ty + H * 0.015, -L * 0.75)) -- évacuateur de fumées
			for i = 0, 2 do
				cylZ(L * 0.02, W * 0.073, STEEL, CFrame.new(0, ty + H * 0.015, -L * (0.45 + i * 0.12))) -- bagues du manchon
			end
			cylZ(L * 0.07, W * 0.085, DARK, CFrame.new(0, ty + H * 0.015, -L * 1.07))
		end
		-- autres styles de véhicule (tous noirs avec néon violet, même plaque arrière "MULBA MENU")
		local function plate(w, h, y, z)
			local frame = addPart(seat, Enum.PartType.Block, Vector3.new(w * 1.08, h * 1.25, L * 0.008), Color3.fromRGB(175, 70, 255), base * CFrame.new(0, y, z))
			frame.Material = Enum.Material.Neon
			local rear = addPart(seat, Enum.PartType.Block, Vector3.new(w, h, L * 0.012), Color3.fromRGB(12, 8, 20), base * CFrame.new(0, y, z + L * 0.005))
			local gui = Instance.new("SurfaceGui")
			gui.Face = Enum.NormalId.Back
			gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			gui.PixelsPerStud = 40
			gui.Parent = rear
			local bg = Instance.new("Frame")
			bg.Size = UDim2.fromScale(1, 1)
			bg.BackgroundColor3 = Color3.fromRGB(12, 8, 20)
			bg.BorderSizePixel = 0
			bg.Parent = gui
			local stroke = Instance.new("UIStroke")
			stroke.Color = Color3.fromRGB(175, 70, 255)
			stroke.Thickness = 3
			stroke.Parent = bg
			local label = Instance.new("TextLabel")
			label.Size = UDim2.fromScale(0.9, 0.62)
			label.Position = UDim2.fromScale(0.05, 0.19)
			label.BackgroundTransparency = 1
			label.Font = Enum.Font.GothamBlack
			label.Text = "MULBA MENU"
			label.TextScaled = true
			label.TextColor3 = Color3.new(1, 1, 1)
			label.Parent = bg
			local grad = Instance.new("UIGradient")
			grad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(235, 170, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(140, 50, 230)),
			})
			grad.Rotation = 90
			grad.Parent = label
		end
		local function styled()
			local BODY, TRIM, STEEL, DARK = Color3.fromRGB(14, 14, 17), Color3.fromRGB(26, 26, 30), Color3.fromRGB(40, 40, 46), Color3.fromRGB(6, 6, 7)
			local VIOLET = Color3.fromRGB(175, 70, 255)
			local block, cyl = Enum.PartType.Block, Enum.PartType.Cylinder
			local function box_(sx, sy, sz, color, cf, material)
				local p = addPart(seat, block, Vector3.new(sx, sy, sz), color, base * cf)
				if material then p.Material = material end
				return p
			end
			local function glass(sx, sy, sz, cf)
				local p = box_(sx, sy, sz, Color3.fromRGB(10, 14, 24), cf, Enum.Material.Glass)
				p.Transparency = 0.25
				return p
			end
			local function neon(sx, sy, sz, color, cf) return box_(sx, sy, sz, color, cf, Enum.Material.Neon) end
			local function wheel(x, z, dia, width)
				local y = -H / 2 + dia / 2
				addPart(seat, cyl, Vector3.new(width, dia, dia), DARK, base * CFrame.new(x, y, z))
				addPart(seat, cyl, Vector3.new(width * 1.05, dia * 0.55, dia * 0.55), STEEL, base * CFrame.new(x + math.sign(x) * width * 0.03, y, z))
				addPart(seat, cyl, Vector3.new(width * 1.08, dia * 0.2, dia * 0.2), VIOLET, base * CFrame.new(x + math.sign(x) * width * 0.04, y, z)).Material = Enum.Material.Neon
			end
			local function lights(y, zFront, zRear, w)
				for _, x in ipairs({ -1, 1 }) do
					neon(w * 0.16, H * 0.035, L * 0.012, Color3.fromRGB(235, 235, 255), CFrame.new(x * w * 0.36, y, zFront)) -- phares
					neon(w * 0.18, H * 0.03, L * 0.012, Color3.fromRGB(255, 30, 40), CFrame.new(x * w * 0.36, y, zRear)) -- feux arrière
				end
			end
			local style = builtStyle
			if style == "Sport" then
				local gy = -H / 2
				box_(W * 0.92, H * 0.16, L * 0.96, BODY, CFrame.new(0, gy + H * 0.26, 0)) -- caisse basse
				box_(W * 0.86, H * 0.08, L * 0.34, BODY, CFrame.new(0, gy + H * 0.33, -L * 0.3)) -- capot
				box_(W * 0.7, H * 0.17, L * 0.38, TRIM, CFrame.new(0, gy + H * 0.43, L * 0.06)) -- habitacle
				glass(W * 0.66, H * 0.13, L * 0.005, CFrame.new(0, gy + H * 0.43, -L * 0.13)) -- pare-brise
				glass(W * 0.66, H * 0.12, L * 0.005, CFrame.new(0, gy + H * 0.43, L * 0.25)) -- lunette
				for _, x in ipairs({ -1, 1 }) do
					glass(W * 0.005, H * 0.11, L * 0.3, CFrame.new(x * W * 0.351, gy + H * 0.43, L * 0.06)) -- vitres latérales
					neon(W * 0.012, H * 0.012, L * 0.8, VIOLET, CFrame.new(x * W * 0.47, gy + H * 0.2, 0)) -- bas de caisse néon
					box_(W * 0.03, H * 0.1, L * 0.02, STEEL, CFrame.new(x * W * 0.3, gy + H * 0.55, L * 0.38)) -- jambes d'aileron
				end
				box_(W * 0.96, H * 0.025, L * 0.12, DARK, CFrame.new(0, gy + H * 0.6, L * 0.4)) -- aileron
				box_(W * 0.94, H * 0.04, L * 0.08, TRIM, CFrame.new(0, gy + H * 0.2, -L * 0.5)) -- becquet avant
				lights(gy + H * 0.3, -L * 0.48, L * 0.48, W * 0.9)
				for _, x in ipairs({ -1, 1 }) do
					wheel(x * W * 0.46, -L * 0.3, H * 0.3, W * 0.14)
					wheel(x * W * 0.46, L * 0.3, H * 0.32, W * 0.16)
				end
				plate(W * 0.34, H * 0.07, gy + H * 0.27, L * 0.486)
			elseif style == "Camion" then
				local gy = -H / 2
				box_(W * 0.9, H * 0.08, L * 0.96, DARK, CFrame.new(0, gy + H * 0.26, 0)) -- châssis
				box_(W * 0.9, H * 0.44, L * 0.27, BODY, CFrame.new(0, gy + H * 0.52, -L * 0.34)) -- cabine
				box_(W * 0.9, H * 0.05, L * 0.27, TRIM, CFrame.new(0, gy + H * 0.76, -L * 0.34)) -- toit
				glass(W * 0.8, H * 0.18, L * 0.005, CFrame.new(0, gy + H * 0.58, -L * 0.475)) -- pare-brise
				box_(W * 0.88, H * 0.1, L * 0.012, STEEL, CFrame.new(0, gy + H * 0.3, -L * 0.49)) -- pare-chocs
				box_(W * 0.92, H * 0.5, L * 0.58, BODY, CFrame.new(0, gy + H * 0.55, L * 0.17)) -- benne fermée
				for i = 0, 3 do
					box_(W * 0.94, H * 0.5, L * 0.012, TRIM, CFrame.new(0, gy + H * 0.55, -L * 0.1 + i * L * 0.18)) -- nervures
				end
				neon(W * 0.94, H * 0.02, L * 0.58, VIOLET, CFrame.new(0, gy + H * 0.81, L * 0.17)) -- liseré néon du toit de benne
				for _, x in ipairs({ -1, 1 }) do
					addPart(seat, cyl, Vector3.new(H * 0.45, W * 0.05, W * 0.05), STEEL, base * CFrame.new(x * W * 0.4, gy + H * 0.62, -L * 0.2) * CFrame.Angles(0, 0, math.pi / 2)) -- cheminée
					wheel(x * W * 0.46, -L * 0.34, H * 0.3, W * 0.16)
					wheel(x * W * 0.46, L * 0.12, H * 0.3, W * 0.16)
					wheel(x * W * 0.46, L * 0.3, H * 0.3, W * 0.16)
				end
				lights(gy + H * 0.34, -L * 0.492, L * 0.48, W * 0.9)
				plate(W * 0.34, H * 0.08, gy + H * 0.33, L * 0.486)
			elseif style == "Fourgon" then
				local gy = -H / 2
				box_(W * 0.9, H * 0.52, L * 0.96, BODY, CFrame.new(0, gy + H * 0.5, 0)) -- caisse
				box_(W * 0.9, H * 0.12, L * 0.25, BODY, CFrame.new(0, gy + H * 0.3, -L * 0.44)) -- nez
				box_(W * 0.9, H * 0.04, L * 0.96, TRIM, CFrame.new(0, gy + H * 0.77, 0)) -- toit
				glass(W * 0.8, H * 0.2, L * 0.005, CFrame.new(0, gy + H * 0.6, -L * 0.48)) -- pare-brise
				for _, x in ipairs({ -1, 1 }) do
					glass(W * 0.005, H * 0.16, L * 0.22, CFrame.new(x * W * 0.451, gy + H * 0.6, -L * 0.3)) -- vitres de cabine
					neon(W * 0.012, H * 0.012, L * 0.9, VIOLET, CFrame.new(x * W * 0.452, gy + H * 0.36, 0)) -- bande néon
					wheel(x * W * 0.46, -L * 0.3, H * 0.28, W * 0.15)
					wheel(x * W * 0.46, L * 0.3, H * 0.28, W * 0.15)
				end
				for i = -1, 1, 2 do
					box_(W * 0.88, H * 0.02, L * 0.02, STEEL, CFrame.new(0, gy + H * 0.8, i * L * 0.3)) -- barres de toit
				end
				lights(gy + H * 0.31, -L * 0.57, L * 0.48, W * 0.9)
				plate(W * 0.34, H * 0.08, gy + H * 0.32, L * 0.486)
			end
		end
		local assetId = tonumber(Config.TankModelId) or 0
		if builtStyle ~= "Char" then
			styled()
		elseif assetId > 0 then
			-- vrai modèle du catalogue : chargé, mis à l'échelle de la voiture, sans script, collé sur le siège
			task.spawn(function()
				local ok, err = pcall(function()
					local objects = game:GetObjects("rbxassetid://" .. tostring(assetId))
					local root = objects[1]
					assert(root, "asset vide")
					local model = root
					if not root:IsA("Model") then
						model = Instance.new("Model")
						for _, o in ipairs(objects) do o.Parent = model end
					end
					for _, d in ipairs(model:GetDescendants()) do
						if d:IsA("LuaSourceContainer") then d:Destroy() end -- jamais de script venu d'un modèle
					end
					local cf0, size0 = model:GetBoundingBox()
					model:ScaleTo(L / math.max(math.max(size0.X, size0.Z), 0.001))
					local cf1 = model:GetBoundingBox()
					local offset = model:GetPivot():ToObjectSpace(cf1)
					model:PivotTo(base * CFrame.Angles(0, math.rad(tonumber(Config.TankModelYaw) or 0), 0) * offset:Inverse())
					for _, d in ipairs(model:GetDescendants()) do
						if d:IsA("BasePart") then
							d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.Massless = false, false, false, false, true
							local weld = Instance.new("WeldConstraint")
							weld.Part0, weld.Part1, weld.Parent = seat, d, d
							mine[d] = true
						end
					end
					if currentModel ~= model_ then
						model:Destroy()
						return
					end
					model.Parent = seat
					table.insert(tankParts, model)
				end)
				if not ok then
					Config.Log("[Char] modele du catalogue impossible (" .. tostring(err) .. ") : char dessine a la place")
					if currentModel == model_ then procedural() end
				else
					Config.Log("[Char] modele du catalogue pose : " .. tostring(assetId))
				end
			end)
		else
			procedural()
		end
		-- galaxie sur le véhicule dessiné : mêmes images que le skin, posées en dalles sur chaque face (plaque, vitres et néons exclus)
		if Config.CarGalaxy and not (builtStyle == "Char" and assetId > 0) then
			local getContent = shared.WrenchGalaxyContent
			local okC, content = pcall(function() return getContent and getContent() end)
			if okC and content then
				for _, part in ipairs(tankParts) do
					if part:IsA("Part") and part.Material ~= Enum.Material.Neon and part.Material ~= Enum.Material.Glass
						and not part:FindFirstChildOfClass("SurfaceGui") and part.Color ~= Color3.fromRGB(12, 8, 20) then
						part.Material = Enum.Material.SmoothPlastic
						for _, face in ipairs(Enum.NormalId:GetEnumItems()) do
							local tex = Instance.new("Texture")
							tex.Texture = content
							tex.Face = face
							tex.StudsPerTileU, tex.StudsPerTileV = 10, 10
							tex.Parent = part
						end
					end
				end
			end
		end
		-- la voiture d'origine est rendue invisible chez toi
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") and not mine[d] then
				d.LocalTransparencyModifier = 1
				hidden[d] = true
			end
		end
	end
	local lastCheck, warnedNoModel = 0, false
	table.insert(globalConnections, RunService.Heartbeat:Connect(function()
		local character = localPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local seat = humanoid and humanoid.SeatPart
		if not Config.TankCar or not seat or not seat.Parent then
			if currentModel then removeTank() end
			return
		end
		-- la voiture = le plus haut Model au-dessus du siège, sans traverser un dossier (Folder) du jeu
		local model, cursor = nil, seat.Parent
		while cursor and cursor ~= workspace do
			if cursor:IsA("Model") and cursor ~= character then
				model = cursor
			elseif cursor:IsA("Folder") then
				break
			end
			cursor = cursor.Parent
		end
		if not model then
			if currentModel then removeTank() end
			if not warnedNoModel then
				warnedNoModel = true
				Config.Log("[Char] siege " .. seat:GetFullName() .. " : aucun Model de voiture trouve")
			end
			return
		end
		if model ~= currentModel or builtCfg ~= Config.VehicleStyle then
			removeTank()
			Config.Log("[Char] voiture detectee : " .. model:GetFullName() .. " (siege " .. seat.Name .. ")")
			buildTank(seat, model)
		elseif os.clock() - lastCheck > 0.5 then
			lastCheck = os.clock()
			-- les pièces apparues ou remises visibles par le jeu sont recachées
			for _, d in ipairs(model:GetDescendants()) do
				if d:IsA("BasePart") and not mine[d] and d.LocalTransparencyModifier ~= 1 then
					d.LocalTransparencyModifier = 1
					hidden[d] = true
				end
			end
		end
	end))
end

-- Texture de galaxie (image générée pour ce script, 512x512 PNG sans raccord : nébuleuses et étoiles) : écrite sur le disque de l'exécuteur puis chargée avec
-- getcustomasset. Sans writefile/getcustomasset, le skin Galaxy retombe sur l'effet de couleur animé.
local GALAXY_B64 = [=[
iVBORw0KGgoAAAANSUhEUgAAAgAAAAIACAMAAADDpiTIAAAB4FBMVEX26fzXrPralf2vk/rYhP29hPuZgvjQc/i+cPeqcfaScv+SbuF4b+2+YPO6XMmlXdqR
YPKSWsp6Y/F6Wet6WshmXOlhWbyrUMSkR7CYS8OYR6CNUMWMR7uMRZx5UNh5T714R8J6SKx6Rpl6P5lkT9NkTrtkRLtUTcNTRLlCRrtfRKdfQ5JKQ6hKRIw6
QpyWOIaJNYOANYN1OZp1OHx1LnJnO55nNJloN3xoMXVmLHhmKV5bOaRSOaVYOJBQN49UMpNSLI9WMnVXK2tVJ21VJlZDO6BCNZ9BNolJLoQ+L4xEKYIzNo4o
NZMvK4YjKoVCL3BCKnBBKG4/JnE/JV8tL3AqKm8oKG4uJWgeJWlaIVVQH1VKIGJKHUVEIWVDG1pDHEI6IW04IWA6GmI7HUQ6GT85FToyIGYxIFsyG2MwG1ou
HVQvHEcvGUkuFVcvFEMyFTItFDAtECsjIGsdIGgkH1UdH1UoGE4fGVUlFE4jGkMjFkIkFEAfFD0hEkIhEjQjD0cgDz0cEDocDDskDykcDy0fDCMaCyMUHVMW
F08TGD4RFDkYEDcPEjUVDyoMDyoXDDIVDCsUDCcWCx4NCyULCx4SCCgOCCESCBcMBxwLBhUHBxgHBRQGBA8FAw4DAw0CAgouSbsGAAEAAElEQVR42rSdh0OV
x9LG3wNKohCUSFBRVFDRgBgVI4oVxYbRQ7EkVggqgr0hXYlYEkIEC4oU/9Vv6u7sew5q7r3fphmjRs7z29nZ2SlR3ZG9eTv37jlypK6urrGxsRlW/jVY7bDo
b7///ntJs6zfW+C7bnby6uhob29puQDrwIEDNTU1O3bs2O3XNlw/w9qCqxjX8mXL8hYuXLhg2bJVtFbCvy9YMG+Brjxay4qLf/559+6amgP1Fy40XbzY2tp6
+fKVK1du84JvXW69dOn82bNna2ur86Jo+9atlZWbeVUu2bq1urq6tvbs+fPnL8FqxZ99+86dp0+fPnv67Bn8486d25fhO5tgJXEdOXJkz549u8rKyrLX0lqP
a4Mu+HZZ6iotXblyZX7+irzshQvnwfp27ty53+I3Eguzs/Pz8zPXlpVXHE4mT548derU6dOnf/311/svZL18+eeff/71999//4PrzZs37969Gx0dfRVfo6Pw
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
]=]
local galaxyContent = nil
local function getGalaxyContent()
	if galaxyContent then return galaxyContent end
	if tonumber(Config.GalaxyTextureId) and tonumber(Config.GalaxyTextureId) > 0 then
		galaxyContent = "rbxassetid://" .. tostring(math.floor(tonumber(Config.GalaxyTextureId)))
		return galaxyContent
	end
	local wf, gca = rawget(getfenv and getfenv() or _G, "writefile") or writefile, getcustomasset or getsynasset
	if not wf or not gca then return nil end
	local ok, content = pcall(function()
		local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
		local map = {}
		for i = 1, #alphabet do map[alphabet:byte(i)] = i - 1 end
		local clean = GALAXY_B64:gsub("[^%w%+/]", "")
		local out, n = {}, 0
		for i = 1, #clean, 4 do
			local a, b, c, d = clean:byte(i, i + 3)
			local v = map[a] * 262144 + map[b] * 4096 + (c and map[c] or 0) * 64 + (d and map[d] or 0)
			n = n + 1
			local b1, b2, b3 = math.floor(v / 65536), math.floor(v / 256) % 256, v % 256
			if not c then
				out[n] = string.char(b1)
			elseif not d then
				out[n] = string.char(b1, b2)
			else
				out[n] = string.char(b1, b2, b3)
			end
		end
		wf("Mulba_galaxy3.png", table.concat(out))
		return gca("Mulba_galaxy3.png")
	end)
	if ok and content and content ~= "" then
		galaxyContent = content
		return content
	end
	Config.Log("[Galaxy] texture impossible (" .. tostring(content) .. ") : effet de couleur a la place")
	return nil
end
shared.WrenchGalaxyContent = getGalaxyContent -- utilisé aussi par le véhicule (bloc plus haut dans le fichier)

-- Skin tout noir (local) : un Highlight noir opaque sur ton perso (vêtements, cheveux et accessoires compris).
-- Rien n'est envoyé au serveur ; couper l'option ou décharger le script le retire.
do
	local blackLight, stars = nil, nil
	local PALETTES = {
		Noir = { Color3.fromRGB(0, 0, 0) },
		Violet = { Color3.fromRGB(150, 50, 235) },
		Rouge = { Color3.fromRGB(210, 25, 35) },
		Bleu = { Color3.fromRGB(35, 90, 235) },
		Vert = { Color3.fromRGB(30, 190, 80) },
		Blanc = { Color3.fromRGB(245, 245, 250) },
		Or = { Color3.fromRGB(235, 185, 40) },
		Rose = { Color3.fromRGB(245, 90, 175) },
		-- galaxy : bleu nuit -> violet -> magenta -> bleu profond, en boucle lente
		["Nébuleuse"] = {
			Color3.fromRGB(12, 8, 48), Color3.fromRGB(70, 25, 140), Color3.fromRGB(150, 45, 190),
			Color3.fromRGB(40, 25, 120), Color3.fromRGB(8, 6, 30),
		},
		Galaxy = {
			Color3.fromRGB(12, 8, 48), Color3.fromRGB(70, 25, 140), Color3.fromRGB(150, 45, 190),
			Color3.fromRGB(40, 25, 120), Color3.fromRGB(8, 6, 30),
		},
	}
	local restoreList, addedList = {}, {}
	local galaxyFailed, lastApply, handled = false, 0, {}
	local function removeTexture()
		for _, fn in ipairs(restoreList) do pcall(fn) end
		for _, inst in ipairs(addedList) do pcall(inst.Destroy, inst) end
		restoreList, addedList, handled = {}, {}, {}
	end
	-- remplace l'apparence du corps par l'image de galaxie : meshes (R15), faces des pièces (R6), vêtements retirés chez toi
	local BODY = {}
	for _, n in ipairs({ "Head", "UpperTorso", "LowerTorso", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm",
		"RightHand", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot", "Torso", "Left Arm",
		"Right Arm", "Left Leg", "Right Leg", "HumanoidRootPart" }) do
		BODY[n] = true
	end
	-- les cheveux restent visibles (et reçoivent la galaxie) ; casques et autres accessoires sont cachés
	local function isHair(inst)
		local acc = inst:IsA("Accessory") and inst or inst:FindFirstAncestorOfClass("Accessory")
		if not acc then return false end
		return acc.AccessoryType == Enum.AccessoryType.Hair or acc.Name:lower():find("hair") ~= nil
	end
	local function applyTexture(character, content)
		if not handled["dump"] then
			handled["dump"] = true
			local count = 0
			for _, part in ipairs(character:GetDescendants()) do
				if part:IsA("BasePart") and count < 70 then
					count = count + 1
					Config.Log(("[Galaxy-DUMP] %s | %s | transp %.2f | taille %.1f %.1f %.1f"):format(part.ClassName, part:GetFullName(), part.Transparency, part.Size.X, part.Size.Y, part.Size.Z))
				end
			end
		end
		local function remember(fn) table.insert(restoreList, fn) end
		-- si le perso n'a pas les noms de membres standard (corps personnalisé), on ne cache rien pour ne pas le faire disparaître
		local bodyHits = 0
		for _, part in ipairs(character:GetChildren()) do
			if part:IsA("BasePart") and BODY[part.Name] then bodyHits = bodyHits + 1 end
		end
		local onlyBody = Config.GalaxyOnlyBody and bodyHits >= 5
		if Config.GalaxyOnlyBody and not onlyBody then
			Config.Log("[Galaxy] membres standard introuvables (" .. bodyHits .. ") : rien n'est cache")
		end
		-- objets collés à ton corps mais rangés hors du perso (sac, accessoires du jeu) : cachés aussi, sauf en véhicule
		local hum = character:FindFirstChildOfClass("Humanoid")
		if onlyBody and hum and hum.SeatPart == nil then
			pcall(function()
			for _, part in ipairs(character:GetDescendants()) do
				if part:IsA("BasePart") then
					local okJ, joints = pcall(part.GetJoints, part)
					for _, j in ipairs(okJ and joints or {}) do
						-- GetJoints renvoie aussi des contraintes (Attachment0/1, pas Part0/Part1) : seules les soudures et moteurs comptent
						local other = nil
						if j:IsA("JointInstance") or j:IsA("WeldConstraint") then
							other = (j.Part0 == part) and j.Part1 or j.Part0
						end
						if other and other:IsA("BasePart") and not handled[other] and not other:IsDescendantOf(character) and not other.Anchored
							and other.Size.Magnitude < 8 and not other.Parent:FindFirstChildOfClass("Humanoid")
							and not other.Name:lower():find("seat") then
							handled[other] = true
							local t = other.Transparency
							if t < 1 then
								other.Transparency = 1
								remember(function() other.Transparency = t end)
								Config.Log("[Galaxy] objet colle au perso cache : " .. other:GetFullName())
							end
						end
					end
				end
			end
			end)
		end
		for _, d in ipairs(character:GetDescendants()) do
			local skip = handled[d]
			handled[d] = true
			if skip then
				-- déjà traité lors d'un passage précédent
			elseif d:IsA("Shirt") or d:IsA("Pants") or d:IsA("ShirtGraphic") or d:IsA("SurfaceAppearance") then
				local parent = d.Parent
				d.Parent = nil
				remember(function() d.Parent = parent end)
			elseif d:IsA("BasePart") and onlyBody and not BODY[d.Name] and not isHair(d) then
				-- gilet, plaques, casque, hitbox visibles : tout ce qui n'est pas un membre du corps est caché chez toi
				local t = d.Transparency
				if t < 1 then
					d.Transparency = 1
					remember(function() d.Transparency = t end)
				end
			elseif (d:IsA("Decal") or d:IsA("Texture")) and d.Name ~= "WrenchGalaxy" then
				-- logos, visage et autocollants : masqués, sinon ils restent visibles par-dessus la galaxie
				local t = d.Transparency
				d.Transparency = 1
				remember(function() d.Transparency = t end)
			elseif d:IsA("Accessory") and Config.GalaxyHideAccessories and not isHair(d) then
				-- casque, cheveux, épaulettes : rendus invisibles chez toi (Transparency locale), sinon ils font des blocs
				for _, part in ipairs(d:GetDescendants()) do
					if part:IsA("BasePart") then
						local t = part.Transparency
						part.Transparency = 1
						remember(function() part.Transparency = t end)
					end
				end
			elseif d:IsA("SpecialMesh") and d.Parent and d.Parent:IsA("BasePart") then
				local old = d.TextureId
				d.TextureId = content
				remember(function() d.TextureId = old end)
			elseif d:IsA("MeshPart") and d.Name ~= "HumanoidRootPart" then
				local old, oldColor = d.TextureID, d.Color
				d.TextureID = content
				d.Color = Color3.new(1, 1, 1)
				remember(function() d.TextureID = old d.Color = oldColor end)
			elseif d:IsA("UnionOperation") then
				local oldColor, oldMat = d.Color, d.Material
				d.Color, d.Material = Color3.fromRGB(70, 30, 150), Enum.Material.Neon
				remember(function() d.Color = oldColor d.Material = oldMat end)
				Config.Log("[Galaxy] union colore : " .. d:GetFullName())
			elseif d:IsA("Part") and d.Name ~= "HumanoidRootPart" and not d:FindFirstChildOfClass("SpecialMesh") then
				if d.Parent ~= character then Config.Log("[Galaxy] piece habillee : " .. d:GetFullName()) end
				for _, face in ipairs(Enum.NormalId:GetEnumItems()) do
					local decal = Instance.new("Decal")
					decal.Name = "WrenchGalaxy"
					decal.Texture = content
					decal.Face = face
					decal.Parent = d
					table.insert(addedList, decal)
				end
				local oldColor = d.Color
				d.Color = Color3.new(1, 1, 1)
				remember(function() d.Color = oldColor end)
			end
		end
	end
	local function removeBlack()
		galaxyFailed = false
		removeTexture()
		if blackLight then
			pcall(blackLight.Destroy, blackLight)
			blackLight = nil
		end
		if stars then
			pcall(stars.Destroy, stars)
			stars = nil
		end
	end
	shared.WrenchEspBlackRestore = removeBlack
	local function colorAt(name)
		if name == "Arc-en-ciel" then return Color3.fromHSV((os.clock() * 0.2) % 1, 0.85, 0.9) end
		local list = PALETTES[name] or PALETTES.Galaxy
		if #list == 1 then return list[1] end
		local t = (os.clock() * 0.35) % #list
		local i = math.floor(t)
		return list[i + 1]:Lerp(list[(i + 1) % #list + 1], t - i)
	end
	table.insert(globalConnections, RunService.Heartbeat:Connect(function()
		local character = localPlayer.Character
		if not Config.BlackSkin or not character then
			removeBlack()
			return
		end
		local name = Config.SkinColor or "Galaxy"
		if not blackLight or blackLight.Parent ~= character then
			removeBlack()
			blackLight = Instance.new("Highlight")
			blackLight.Adornee = character
			blackLight.FillTransparency = 0
			blackLight.OutlineTransparency = 1
			blackLight.DepthMode = Enum.HighlightDepthMode.Occluded
			blackLight.Parent = character
		end
		local color = colorAt(name)
		blackLight.FillColor = color
		local content = name == "Galaxy" and getGalaxyContent() or nil
		if content then
			blackLight.FillTransparency = 1 -- l'image de galaxie est visible, le Highlight ne garde que le contour
			-- repassé chaque seconde : l'avatar, les vêtements et les objets du jeu arrivent après l'apparition du perso
			if not galaxyFailed and os.clock() - lastApply > 1 then
				lastApply = os.clock()
				if not handled[content] then
					handled[content] = true
					Config.Log("[Galaxy] texture chargee : " .. tostring(content))
				end
				local okA, errA = pcall(applyTexture, character, content)
				if not okA then
					galaxyFailed = true
					Config.Log("[Galaxy] erreur d'application : " .. tostring(errA))
					removeTexture()
				end
			end
			if galaxyFailed then blackLight.FillTransparency = 0 end
		else
			blackLight.FillTransparency = 0
			if #restoreList > 0 or #addedList > 0 then removeTexture() end
		end
		if name == "Galaxy" or name == "Nébuleuse" then
			blackLight.OutlineColor = Color3.fromRGB(190, 130, 255)
			blackLight.OutlineTransparency = 0.45
			-- petites étoiles qui flottent autour du corps (local)
			local hrp = character:FindFirstChild("HumanoidRootPart")
			if hrp and (not stars or stars.Parent ~= hrp) then
				if stars then pcall(stars.Destroy, stars) end
				stars = Instance.new("ParticleEmitter")
				stars.Rate = 18
				stars.Lifetime = NumberRange.new(0.8, 1.6)
				stars.Speed = NumberRange.new(0.3, 1.2)
				stars.SpreadAngle = Vector2.new(180, 180)
				stars.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0) })
				stars.LightEmission = 1
				stars.Color = ColorSequence.new(Color3.fromRGB(215, 190, 255), Color3.fromRGB(120, 160, 255))
				stars.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
				stars.Parent = hrp
			end
		else
			blackLight.OutlineTransparency = 1
			if stars then
				pcall(stars.Destroy, stars)
				stars = nil
			end
		end
	end))
end

-- Jeu un peu plus sombre : un ColorCorrectionEffect local dans Lighting (luminosité légèrement réduite, contraste un peu plus fort).
do
	local effect = nil
	local function removeDark()
		if effect then
			pcall(effect.Destroy, effect)
			effect = nil
		end
	end
	shared.WrenchEspDarkRestore = removeDark
	table.insert(globalConnections, RunService.Heartbeat:Connect(function()
		if not Config.DarkGame then
			removeDark()
			return
		end
		if not effect or effect.Parent ~= game:GetService("Lighting") then
			removeDark()
			effect = Instance.new("ColorCorrectionEffect")
			effect.Name = "WrenchDark"
			effect.Brightness = -0.1
			effect.Contrast = 0.08
			effect.Saturation = 0
			effect.Parent = game:GetService("Lighting")
		end
	end))
end

-- Bruit de voiture (local) : dans un véhicule, les sons d'origine de la voiture sont coupés chez toi et un son en boucle choisi
-- (CarSoundId) joue à la place, plus aigu quand tu vas vite. Les autres joueurs entendent toujours le vrai bruit.
do
	local custom, muted, carModel = nil, {}, nil
	local function stopCarSound()
		if custom then
			pcall(custom.Destroy, custom)
			custom = nil
		end
		for sound, volume in pairs(muted) do
			if sound.Parent then sound.Volume = volume end
		end
		muted, carModel = {}, nil
	end
	shared.WrenchEspCarSoundRestore = stopCarSound
	table.insert(globalConnections, RunService.Heartbeat:Connect(function()
		local character = localPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local seat = humanoid and humanoid.SeatPart
		local id = tonumber(Config.CarSoundId) or 0
		if id <= 0 then id = GUN_SOUNDS[Config.CarSoundPreset] or 0 end
		if id <= 0 or not seat or not seat.Parent then
			if custom or next(muted) then stopCarSound() end
			return
		end
		local model, cursor = nil, seat.Parent
		while cursor and cursor ~= workspace do
			if cursor:IsA("Model") and cursor ~= character then
				model = cursor
			elseif cursor:IsA("Folder") then
				break
			end
			cursor = cursor.Parent
		end
		if not model then return end
		if model ~= carModel or not custom or custom.Parent ~= seat then
			stopCarSound()
			carModel = model
			for _, d in ipairs(model:GetDescendants()) do
				if d:IsA("Sound") then
					muted[d] = d.Volume
					d.Volume = 0
				end
			end
			custom = Instance.new("Sound")
			custom.Name = "WrenchCarSound"
			custom.SoundId = "rbxassetid://" .. tostring(id)
			custom.Looped = true
			custom.RollOffMaxDistance = 250
			custom.Parent = seat
			custom:Play()
		end
		-- les sons d'origine apparus ensuite sont coupés aussi
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("Sound") and d ~= custom and d.Volume > 0 and muted[d] == nil then
				muted[d] = d.Volume
				d.Volume = 0
			end
		end
		custom.Volume = tonumber(Config.CarSoundVolume) or 1.2
		custom.PlaybackSpeed = math.clamp(0.7 + seat.AssemblyLinearVelocity.Magnitude / 80, 0.6, 2)
	end))
end

-- Ciel du catalogue (local) : le Sky de l'asset remplace celui du jeu, chez toi seulement. Les ciels d'origine sont retirés de
-- Lighting le temps que le script tourne, puis remis quand tu coupes l'option ou décharges le script.
do
	local Lighting = game:GetService("Lighting")
	local mySky, removedSkies, loading, loadedId, lastCheck = nil, {}, false, nil, 0
	local function restoreSky()
		if mySky then
			pcall(mySky.Destroy, mySky)
			mySky = nil
		end
		for _, sky in ipairs(removedSkies) do
			if sky then pcall(function() sky.Parent = Lighting end) end
		end
		removedSkies, loadedId = {}, nil
	end
	shared.WrenchEspSkyRestore = restoreSky
	table.insert(globalConnections, RunService.Heartbeat:Connect(function()
		local id = tonumber(Config.SkyId) or 0
		if id <= 0 then
			if mySky then restoreSky() end
			return
		end
		if loadedId ~= id and not loading then
			loading = true
			task.spawn(function()
				local ok, err = pcall(function()
					local f = Config.SkyFaces
					if type(f) == "table" and (tonumber(f.Bk) or 0) > 0 and (tonumber(f.Dn) or 0) > 0 and (tonumber(f.Ft) or 0) > 0
						and (tonumber(f.Lf) or 0) > 0 and (tonumber(f.Rt) or 0) > 0 and (tonumber(f.Up) or 0) > 0 then
						-- ciel construit directement avec les 6 images
						local sky = Instance.new("Sky")
						sky.Name = "WrenchSky"
						sky.SkyboxBk, sky.SkyboxDn, sky.SkyboxFt = "rbxassetid://" .. f.Bk, "rbxassetid://" .. f.Dn, "rbxassetid://" .. f.Ft
						sky.SkyboxLf, sky.SkyboxRt, sky.SkyboxUp = "rbxassetid://" .. f.Lf, "rbxassetid://" .. f.Rt, "rbxassetid://" .. f.Up
						if mySky then pcall(mySky.Destroy, mySky) end
						for _, other in ipairs(Lighting:GetChildren()) do
							if other:IsA("Sky") then
								table.insert(removedSkies, other)
								other.Parent = nil
							end
						end
						sky.Parent = Lighting
						mySky = sky
						return
					end
					local found
					local roots = game:GetObjects("rbxassetid://" .. tostring(id))
					Config.Log("[Ciel] asset charge : " .. #roots .. " objet(s)")
					for _, root in ipairs(roots) do
						Config.Log("[Ciel] contenu : " .. root.ClassName .. " " .. root.Name)
						for _, d in ipairs(root:GetDescendants()) do Config.Log("[Ciel]   - " .. d.ClassName .. " " .. d.Name) end
						if root:IsA("Sky") then found = root end
						if not found then found = root:FindFirstChildWhichIsA("Sky", true) end
						if found then break end
					end
					assert(found, "aucun ciel (Sky) dans cet asset")
					Config.Log(("[Ciel] faces : Bk=%s Dn=%s Ft=%s Lf=%s Rt=%s Up=%s"):format(found.SkyboxBk, found.SkyboxDn, found.SkyboxFt, found.SkyboxLf, found.SkyboxRt, found.SkyboxUp))
					local sky = found:Clone()
					if mySky then pcall(mySky.Destroy, mySky) end
					for _, other in ipairs(Lighting:GetChildren()) do
						if other:IsA("Sky") then
							table.insert(removedSkies, other)
							other.Parent = nil
						end
					end
					sky.Name = "WrenchSky"
					sky.Parent = Lighting
					mySky, loadedId = sky, id
				end)
				Config.Log(ok and ("[Ciel] ciel du catalogue pose : " .. tostring(id)) or ("[Ciel] impossible : " .. tostring(err)))
				loadedId = id -- une seule tentative par id, succès ou échec (pas de boucle)
				loading = false
			end)
		elseif mySky and os.clock() - lastCheck > 1 then
			lastCheck = os.clock()
			-- si le jeu remet un autre ciel ou retire le nôtre, on le rétablit
			if mySky.Parent ~= Lighting then mySky.Parent = Lighting end
			for _, other in ipairs(Lighting:GetChildren()) do
				if other:IsA("Sky") and other ~= mySky then
					table.insert(removedSkies, other)
					other.Parent = nil
				end
			end
		end
	end))
end

-- Perso en spin (local) : la rotation de l'articulation racine de ton corps est augmentée à chaque image, donc ton perso
-- tourne sur lui-même à l'écran. C'est de l'affichage : ton orientation réelle, tes tirs et ta caméra ne changent pas,
-- et les autres joueurs ne voient pas ce spin.
do
	local angle, cachedChar, root, lastWritten, base = 0, nil, nil, nil, CFrame.new()
	-- Heartbeat et non RenderStepped : le moteur écrit l'animation dans Transform avant la simulation (PreAnimation), donc une
	-- écriture faite pendant RenderStepped est écrasée avant l'affichage. Après la simulation, elle est bien affichée.
	table.insert(globalConnections, RunService.Heartbeat:Connect(function(dt)
		if not Config.SpinSkin or Config.SpinReal then return end
		local character = localPlayer.Character
		if not character then return end
		local hum1 = character:FindFirstChildOfClass("Humanoid")
		if hum1 and (hum1.SeatPart ~= nil or hum1.Sit) then return end
		if character ~= cachedChar or not root or not root.Parent then
			cachedChar = character
			root, lastWritten = nil, nil
			for _, d in ipairs(character:GetDescendants()) do
				if d:IsA("Motor6D") and (d.Name == "Root" or d.Name == "RootJoint") then
					root = d
					break
				end
			end
		end
		if not root then return end
		-- l'animation réécrit Transform à chaque image ; si la valeur est celle qu'on a écrite, c'est qu'elle n'a pas changé
		if root.Transform ~= lastWritten then base = root.Transform end
		angle = (angle + (tonumber(Config.SpinSpeed) or 10) * dt) % (math.pi * 2)
		lastWritten = base * CFrame.Angles(0, angle, 0)
		root.Transform = lastWritten
	end))
end

-- Spin visible par tous : on tourne le vrai HumanoidRootPart de ton perso. Ton client en est le propriétaire physique, donc
-- la rotation est répliquée aux autres joueurs comme n'importe quel mouvement. Conséquences : ta direction réelle change
-- (tirs/visée au curseur ok, mais "avant" du perso tourne), et le serveur du jeu peut le détecter ou le corriger.
do
	local wasSpinning, humRef, heading = false, nil, nil
	local seenTracks = {}
	-- Le corps est animé par l'Animator (rejoué sur tous les clients) : une animation qui recale le corps face à la caméra
	-- annule la rotation du HumanoidRootPart, et seul le sac (collé au HRP) suit. On coupe donc les pistes en cours.
	local c0Base, animateOff = {}, {}
	-- Articulations du tronc : si le jeu ou une animation décale C0/Transform pour garder le corps face à la caméra,
	-- on remet la valeur d'origine (mémorisée au début du spin) et on l'affiche une fois en console.
	local function lockJoints(character)
		for _, d in ipairs(character:GetDescendants()) do
			if d:IsA("Motor6D") and (d.Name == "Root" or d.Name == "RootJoint" or d.Name == "Waist" or d.Name == "Neck") then
				local base = c0Base[d]
				if not base then
					c0Base[d] = d.C0
				else
					if d.C0 ~= base then
						if not seenTracks["C0" .. d.Name] then
							seenTracks["C0" .. d.Name] = true
							Config.Log("[SPIN-JOINT] " .. d:GetFullName() .. " : C0 modifie par le jeu, remis a l'origine")
						end
						d.C0 = base
					end
					if d.Name == "Root" or d.Name == "RootJoint" then
						-- Waist/Neck gardent leur animation de tête ; seul le tronc est remis droit
						d.Transform = CFrame.new()
					end
				end
			end
		end
		-- script d'animation de base (marche/saut/chute) : désactivé pendant le spin, réactivé après
		local animate = character:FindFirstChild("Animate")
		if animate and animate:IsA("LocalScript") and not animate.Disabled then
			animate.Disabled = true
			animateOff[animate] = true
			Config.Log("[SPIN-ANIM] script Animate desactive pendant le spin")
		end
	end
	local function stopTracks(hum)
		if not Config.SpinStopAnims then return end
		local character = hum.Parent
		if character then lockJoints(character) end
		local animator = hum:FindFirstChildOfClass("Animator")
		if not animator then return end
		for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
			local id = track.Animation and track.Animation.AnimationId or "?"
			if not seenTracks[id] then
				seenTracks[id] = true
				Config.Log(("[SPIN-ANIM] %s | %s | priorite %s | COUPEE"):format(tostring(track.Name), tostring(id), tostring(track.Priority)))
			end
			pcall(function() track:Stop(0) end)
		end
	end
	-- Cap absolu : on ne repart plus de l'orientation actuelle (le script de caméra/visée du jeu la remet face à l'écran à
	-- chaque image et annulait le spin). On garde notre propre angle et on le réécrit à plusieurs moments de l'image,
	-- dont le tout dernier avant l'affichage et juste avant la physique, pour passer après le jeu.
	local function applySpin()
		local on = Config.SpinSkin and Config.SpinReal
		local character = localPlayer.Character
		local hum = character and character:FindFirstChildOfClass("Humanoid")
		local hrp = character and character:FindFirstChild("HumanoidRootPart")
		if not on or not hum or not hrp or hum.Health <= 0 or hum.SeatPart ~= nil or hum.Sit or character:GetAttribute("RRState") == "Tumble"
			or (Config.SpinOnlyIdle and hum.MoveDirection.Magnitude > 0.1) then
			if wasSpinning and humRef then
				pcall(function() humRef.AutoRotate = true end)
				if hrp then pcall(function() hrp.AssemblyAngularVelocity = Vector3.zero end) end
			end
			wasSpinning, heading = false, nil
			for scr in pairs(animateOff) do pcall(function() scr.Disabled = false end) end
			animateOff = {}
			return false
		end
		if not wasSpinning then
			wasSpinning, humRef = true, hum
			local _, yaw = hrp.CFrame:ToEulerAnglesYXZ()
			heading = yaw
		end
		hum.AutoRotate = false
		stopTracks(hum)
		hrp.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(0, heading, 0)
		-- on annonce aussi la vitesse de rotation : le réseau envoie CFrame + vitesse, et les autres clients prolongent la
		-- rotation entre deux paquets au lieu de la voir par à-coups
		hrp.AssemblyAngularVelocity = Vector3.new(0, tonumber(Config.SpinSpeed) or 10, 0)
		return true
	end
	local lastSet, lastDiag = nil, 0
	table.insert(globalConnections, RunService.Heartbeat:Connect(function(dt)
		-- diagnostic : si l'orientation lue n'est plus celle qu'on a écrite à l'image précédente, le jeu la réécrit
		local char0 = localPlayer.Character
		local hrp0 = char0 and char0:FindFirstChild("HumanoidRootPart")
		local hum0 = char0 and char0:FindFirstChildOfClass("Humanoid")
		if heading and lastSet and hrp0 and hum0 and os.clock() - lastDiag > 2 then
			local _, yawNow = hrp0.CFrame:ToEulerAnglesYXZ()
			local _, yawSet = lastSet:ToEulerAnglesYXZ()
			local diff = math.abs(math.atan2(math.sin(yawNow - yawSet), math.cos(yawNow - yawSet)))
			if diff > 0.05 then
				lastDiag = os.clock()
				Config.Log(("[SPIN-DIAG] orientation reecrite par le jeu (ecart %.2f rad) | etat %s | deplacement %.2f"):format(diff, tostring(hum0:GetState()), hum0.MoveDirection.Magnitude))
			end
		end
		if heading then heading = (heading + (tonumber(Config.SpinSpeed) or 10) * dt) % (math.pi * 2) end
		applySpin()
		lastSet = hrp0 and heading and hrp0.CFrame or nil
	end))
	table.insert(globalConnections, RunService.Stepped:Connect(function() if heading then applySpin() end end))
	pcall(RunService.UnbindFromRenderStep, RunService, "WrenchEspSpin")
	RunService:BindToRenderStep("WrenchEspSpin", Enum.RenderPriority.Last.Value + 1, function()
		if heading then applySpin() end
	end)
	-- Au déchargement : on rend au perso tout ce que le spin avait bloqué (rotation auto, script d'animation, articulations).
	shared.WrenchEspSpinRestore = function()
		heading, wasSpinning = nil, false
		pcall(function() if humRef then humRef.AutoRotate = true end end)
		local char = localPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if hrp then pcall(function() hrp.AssemblyAngularVelocity = Vector3.zero end) end
		for scr in pairs(animateOff) do pcall(function() scr.Disabled = false end) end
		animateOff = {}
		for joint, c0 in pairs(c0Base) do pcall(function() joint.C0 = c0 end) end
	end
end

-- Vol du véhicule : tant que tu es assis, la vitesse de la voiture est fixée dans la direction de ta caméra et la gravité
-- est annulée. Les autres joueurs voient la voiture bouger seulement si ton client en a le contrôle physique (c'est le cas du
-- conducteur) ; le jeu peut aussi te recaler ou te sanctionner, et rien ici ne cache ou ne contourne ça.
do
	local UIS = game:GetService("UserInputService")
	local carGhost = {} -- pièces dont la collision est coupée (noclip du vol véhicule) : part -> true
	local function carUnghost()
		for part in pairs(carGhost) do
			if part.Parent then pcall(function() part.CanCollide = true end) end
			carGhost[part] = nil
		end
	end
	shared.WrenchEspCarFlyRestore = carUnghost
	local flyLastYaw = nil
	local function fly()
		if not Config.FlyCar or not Config.FlyNoclip then carUnghost() end
		if not Config.FlyCar then flyLastYaw = nil return end
		local character = localPlayer.Character
		local hum = character and character:FindFirstChildOfClass("Humanoid")
		local seat = hum and hum.SeatPart
		local root = seat and seat.AssemblyRootPart
		local camera = workspace.CurrentCamera
		if not root or not camera then flyLastYaw = nil return end
		local look = Vector3.new(camera.CFrame.LookVector.X, 0, camera.CFrame.LookVector.Z)
		local rightV = Vector3.new(camera.CFrame.RightVector.X, 0, camera.CFrame.RightVector.Z)
		if look.Magnitude < 0.01 then return end
		look, rightV = look.Unit, rightV.Magnitude > 0.01 and rightV.Unit or Vector3.xAxis
		local md = hum.MoveDirection
		local f, r = md:Dot(look), md:Dot(rightV)
		local throttle = 0
		if seat:IsA("VehicleSeat") then throttle = seat.ThrottleFloat end
		if f == 0 and r == 0 and throttle ~= 0 then f = throttle end
		local up = 0
		if UIS:IsKeyDown(Enum.KeyCode.Space) then up = up + 1 end
		if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then up = up - 1 end
		local speed = tonumber(Config.FlyCarSpeed) or 90
		-- noclip : collision coupée sur la voiture (toutes ses pièces liées) et sur ton perso
		if Config.FlyNoclip then
			local function ghost(part)
				if part:IsA("BasePart") and part.CanCollide then
					carGhost[part] = true
					part.CanCollide = false
				end
			end
			for _, part in ipairs(root:GetConnectedParts(true)) do ghost(part) end
			for _, part in ipairs(character:GetDescendants()) do ghost(part) end
			local model = seat:FindFirstAncestorOfClass("Model")
			if model then
				for _, part in ipairs(model:GetDescendants()) do ghost(part) end
			end
		end
		-- la voiture suit la caméra vers le haut / le bas : regarder en haut en avançant la fait monter
		local dir = camera.CFrame.LookVector * f + rightV * r
		local vel = dir * speed + Vector3.new(0, up * speed * 0.6, 0)
		root.AssemblyLinearVelocity = vel
		root.AssemblyAngularVelocity = Vector3.zero
		-- virage : si l'option est active, la voiture tourne de l'angle dont la caméra a tourné (cap horizontal seulement)
		local yaw = math.atan2(-camera.CFrame.LookVector.X, -camera.CFrame.LookVector.Z)
		if Config.FlyCarTurn ~= false and flyLastYaw then
			local d = (yaw - flyLastYaw + math.pi) % (2 * math.pi) - math.pi
			if d ~= 0 then
				local cf = root.CFrame
				root.CFrame = CFrame.new(cf.Position) * CFrame.Angles(0, d, 0) * (cf - cf.Position)
			end
		end
		flyLastYaw = yaw
	end
	table.insert(globalConnections, RunService.Stepped:Connect(fly))
	table.insert(globalConnections, RunService.Heartbeat:Connect(fly))
	table.insert(globalConnections, RunService.RenderStepped:Connect(fly))
end

-- Vol à pied : la vitesse du perso est fixée dans la direction de la caméra (gravité annulée). Aucun contournement du serveur :
-- s'il te recale ou si tu retombes de haut, tu subis ce que le jeu décide (dégâts de chute compris).
do
	local UIS = game:GetService("UserInputService")
	local stood = nil -- humanoïde mis en PlatformStand par le vol (pour le rendre à la coupure)
	local ghosted = {} -- pièces dont la collision a été coupée par le noclip : part -> CanCollide d'origine
	local function unghost()
		for part, old in pairs(ghosted) do
			if part.Parent then pcall(function() part.CanCollide = old end) end
			ghosted[part] = nil
		end
	end
	shared.WrenchEspFlyRestore = function()
		unghost()
		if stood then pcall(function() stood.PlatformStand = false end) stood = nil end
	end
	local function flyFoot()
		if not Config.FlyFoot then
			unghost()
			if stood then
				local h = stood
				stood = nil
				pcall(function() h.PlatformStand = false end)
			end
			return
		end
		if not Config.FlyNoclip then unghost() end
		local character = localPlayer.Character
		local hum = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local camera = workspace.CurrentCamera
		if not hum or not root or not camera or hum.Health <= 0 or hum.SeatPart then return end
		-- PlatformStand : le sol / la marche ne reprennent plus la vitesse verticale, tu suis la caméra vers le haut comme vers le bas
		if not hum.PlatformStand then hum.PlatformStand = true end
		stood = hum
		if Config.FlyNoclip then
			for _, part in ipairs(character:GetDescendants()) do
				if part:IsA("BasePart") and part.CanCollide then
					ghosted[part] = true
					part.CanCollide = false
				end
			end
		end
		local cf = camera.CFrame
		local md = hum.MoveDirection
		local flat = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
		local f, r = 0, 0
		if flat.Magnitude > 0.01 then
			flat = flat.Unit
			f = md:Dot(flat)
			r = md:Dot(Vector3.new(cf.RightVector.X, 0, cf.RightVector.Z).Unit)
		end
		local move = cf.LookVector * f + cf.RightVector * r
		if UIS:IsKeyDown(Enum.KeyCode.Space) or hum.Jump then move = move + Vector3.yAxis end
		if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then move = move - Vector3.yAxis end
		local speed = tonumber(Config.FlyFootSpeed) or 90
		root.AssemblyLinearVelocity = move.Magnitude > 0.01 and move.Unit * speed or Vector3.zero
	end
	table.insert(globalConnections, RunService.Stepped:Connect(flyFoot))
	table.insert(globalConnections, RunService.Heartbeat:Connect(flyFoot))
	table.insert(globalConnections, RunService.RenderStepped:Connect(flyFoot))
end

-- KO : le scan a montré RRState = "Knocked" sur ton perso quand tu es à terre, et RROwnerId (ou RROwner) = ton UserId sur le modèle
-- de ta voiture dans Workspace.Cars. Ici : au passage en KO, la voiture la plus proche qui est à toi est placée à côté de toi (côté
-- client : si le serveur ne te rend pas le contrôle de la voiture, les autres ne la voient pas bouger) ; quand tu t'assois dedans
-- pendant le KO, le fly véhicule s'active. Le jeu garde la main sur l'accès au siège.
do
	local wasKo, armed, lastPlace, warned, hadSeat, autoFly = false, false, 0, false, false, false
	local function mine(model)
		local id = tostring(localPlayer.UserId)
		return tostring(model:GetAttribute("RROwnerId")) == id or tostring(model:GetAttribute("RROwner")) == id
	end
	table.insert(globalConnections, RunService.Heartbeat:Connect(function()
		if not Config.KoCar then
			if autoFly then autoFly, Config.FlyCar = false, false end
			wasKo, armed, hadSeat = false, false, false
			return
		end
		local character = localPlayer.Character
		local hum = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not hum or not root then return end
		local ko = character:GetAttribute("RRState") == "Knocked"
		if not ko then
			-- KO fini : le vol véhicule démarré par cette option est coupé, la voiture redevient normale
			if autoFly then autoFly, Config.FlyCar = false, false end
			wasKo, armed, hadSeat = false, false, false
			return
		end
		if not wasKo then
			wasKo, armed, warned, hadSeat = true, true, false, false
		end
		local seat = hum.SeatPart
		if seat then
			hadSeat = true
			if armed then
				armed = false
				if not Config.FlyCar then autoFly = true end
				Config.FlyCar = true -- assis pendant le KO : le vol du véhicule démarre (coupé à la fin du KO)
				Config.Log("[ESP] KO : fly vehicule active")
			end
			return
		end
		local now = os.clock()
		if now - lastPlace < (hadSeat and 0.15 or 1) then return end -- éjecté du siège pendant le KO : on se rassoit tout de suite
		lastPlace = now
		local cars = workspace:FindFirstChild("Cars")
		local best, bestDist
		for _, model in ipairs(cars and cars:GetChildren() or {}) do
			if model:IsA("Model") and mine(model) then
				local dist = (model:GetPivot().Position - root.Position).Magnitude
				if not bestDist or dist < bestDist then best, bestDist = model, dist end
			end
		end
		if not best then
			if not warned then
				warned = true
				Config.Log("[ESP] KO : aucune voiture a toi trouvee dans Workspace.Cars (RROwnerId / RROwner = " .. tostring(localPlayer.UserId) .. ")")
			end
			return
		end
		if bestDist > 14 then
			local flat = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
			flat = flat.Magnitude > 0.01 and flat.Unit or Vector3.zAxis
			local target = root.Position + root.CFrame.RightVector * 9 + Vector3.new(0, 3, 0)
			best:PivotTo(CFrame.lookAt(target, target + flat))
			for _, part in ipairs(best:GetDescendants()) do
				if part:IsA("BasePart") then
					part.AssemblyLinearVelocity = Vector3.zero
					part.AssemblyAngularVelocity = Vector3.zero
				end
			end
			Config.Log("[ESP] KO : voiture " .. best.Name .. " placee a cote de toi (etait a " .. math.floor(bestDist) .. " m)")
		end
		-- monter dedans : place conducteur ; on demande au siège d'asseoir le perso, sinon on pose le perso sur le siège
		local driver = best:FindFirstChild("DriverSeat", true) or best:FindFirstChildWhichIsA("VehicleSeat", true)
		if driver and driver:IsA("Seat") or driver and driver:IsA("VehicleSeat") then
			local sat = pcall(function() driver:Sit(hum) end)
			if not sat or hum.SeatPart == nil then
				root.CFrame = driver.CFrame * CFrame.new(0, 2, 0)
				hum.Sit = true
			end
			Config.Log("[ESP] KO : tentative de monter dans " .. best.Name)
		end
	end))
end

-- Flip : ton vrai perso (celui que les autres voient) est retourné à l'envers, relevé de Config.FlipLift, et tourne sur lui-même ;
-- toi, tu vois une copie locale de ton perso, debout, à l'endroit où tu serais, et la caméra la suit. Ton vrai perso est invisible
-- chez toi seulement. Le serveur / le jeu peut te recaler ou refuser l'orientation : rien ici ne le cache ni ne le contourne.
-- Le flip s'arrête quand tu t'assois dans un véhicule et repart quand tu en sors.
do
	local buildFlip = function() -- (fonction à part : ses variables ne comptent pas dans la limite de 200 locals du fichier)
	local UIS = game:GetService("UserInputService")
	local active, wasSeat, prevOn = false, false, false
	local align, attach, clone, cloneHum, cloneHrp, cloneAnimator
	local baseRotation, spinAngle, hideList, hideAt, animOff, charRef = CFrame.identity, 0, {}, 0, nil, nil
	local controls, controlsTried = nil, false
	local baseWalk = 16 -- vitesse de marche normale (WalkSpeed quand Maj n'est pas tenu)
	-- direction voulue (monde, à plat) : MoveDirection du vrai Humanoid, sinon le vecteur du module de contrôles Roblox (clavier, tactile,
	-- manette), sinon le stick gauche de la manette lu directement
	local function moveInput(hum)
		local v = hum.MoveDirection
		if v.Magnitude >= 0.05 then return v end
		local cam = workspace.CurrentCamera
		if not cam then return v end
		if not controlsTried then
			controlsTried = true
			pcall(function()
				local module = require(localPlayer:WaitForChild("PlayerScripts", 2):WaitForChild("PlayerModule", 2))
				controls = module:GetControls()
			end)
		end
		if controls then
			local ok, mv = pcall(function() return controls:GetMoveVector() end)
			if ok and mv and mv.Magnitude >= 0.05 then
				local w = cam.CFrame:VectorToWorldSpace(mv)
				local flat = Vector3.new(w.X, 0, w.Z)
				if flat.Magnitude > 0.01 then return flat.Magnitude > 1 and flat.Unit or flat end
			end
		end
		local okPad, states = pcall(function() return UIS:GetGamepadState(Enum.UserInputType.Gamepad1) end)
		if okPad and states then
			for _, st in ipairs(states) do
				if st.KeyCode == Enum.KeyCode.Thumbstick1 and st.Position.Magnitude > 0.15 then
					local w = cam.CFrame:VectorToWorldSpace(Vector3.new(st.Position.X, 0, -st.Position.Y))
					local flat = Vector3.new(w.X, 0, w.Z)
					if flat.Magnitude > 0.01 then return flat.Unit * math.min(st.Position.Magnitude, 1) end
				end
			end
		end
		return v
	end
	local mirrored = {} -- animations jouées par le jeu sur le vrai perso (armes, poses...) : id -> piste de la copie
	local mirrorAt = 0
	local lastTry = 0 -- dernier essai de démarrage (un essai par seconde au plus)
	local tracks, curTrack, curKey = {}, nil, nil
	local ghosted, spinRotNow = {}, CFrame.identity -- pièces du vrai perso dont la collision est coupée pendant le flip ; rotation à l'envers + tour actuelle
	local function playKey(key, speed)
		local track = tracks[key]
		if not track then return end
		if curKey ~= key then
			if curTrack then pcall(function() curTrack:Stop(0.12) end) end
			curTrack, curKey = track, key
			pcall(function() track:Play(0.12) end)
		end
		if speed then pcall(function() track:AdjustSpeed(speed) end) end
	end
	local function stop()
		local wasActive = active
		active = false
		if align then pcall(function() align:Destroy() end) align = nil end
		if attach then pcall(function() attach:Destroy() end) attach = nil end
		for _, part in ipairs(hideList) do pcall(function() part.LocalTransparencyModifier = 0 end) end
		hideList = {}
		for part in pairs(ghosted) do pcall(function() part.CanCollide = true end) ghosted[part] = nil end
		local char = localPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local camera = workspace.CurrentCamera
		local landing = cloneHrp and cloneHrp.Parent and cloneHrp.CFrame or nil -- où ta copie jouable se trouve : ton vrai perso y est remis debout
		if camera and hum and cloneHum and camera.CameraSubject == cloneHum then camera.CameraSubject = hum end
		if clone then pcall(function() clone:Destroy() end) end
		clone, cloneHum, cloneHrp, cloneAnimator, tracks, curTrack, curKey, mirrored = nil, nil, nil, nil, {}, nil, nil, {}
		if wasActive then
			if hum then hum.AutoRotate = true hum.PlatformStand = false end
			-- assis dans une voiture : on ne touche ni à la position ni à la vitesse (le perso fait partie de la voiture, la bouger la déplacerait)
			if hrp and not (hum and hum.SeatPart) then
				if landing then
					local _, ry = landing:ToOrientation()
					hrp.CFrame = CFrame.new(landing.Position) * CFrame.Angles(0, ry, 0)
				end
				hrp.AssemblyLinearVelocity = Vector3.zero
				hrp.AssemblyAngularVelocity = Vector3.zero
			end
			local animate = char and char:FindFirstChild("Animate")
			if animate and animOff ~= nil then animate.Disabled = animOff end
		end
	end
	shared.WrenchEspFlipRestore = stop
	local function start()
		if active then return end
		local char = localPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local camera = workspace.CurrentCamera
		if not hum or not hrp or hum.SeatPart or hum.Health <= 0 or not camera then return end
		charRef = char
		-- animations du jeu (script Animate) : lues sur le vrai perso avant de le figer
		local animate = char:FindFirstChild("Animate")
		local ids = {}
		for _, key in ipairs({ "idle", "walk", "run", "jump", "fall" }) do
			local folder = animate and animate:FindFirstChild(key)
			local anim = folder and folder:FindFirstChildWhichIsA("Animation")
			if anim then ids[key] = anim end
		end
		-- ids de secours (animations R15 par défaut de Roblox) si le script Animate n'est pas lisible : non vérifiés sur ce jeu
		local DEFAULTS = { idle = "rbxassetid://507766666", walk = "rbxassetid://507777826", run = "rbxassetid://507767714", jump = "rbxassetid://507765000", fall = "rbxassetid://507767968" }
		-- copie jouable : un vrai perso local (physique, collisions, saut normaux), sans scripts, que tu pilotes à la place du vrai
		local oldArch = char.Archivable
		char.Archivable = true
		local okClone, copy = pcall(function() return char:Clone() end)
		char.Archivable = oldArch
		if not okClone or not copy then return end
		for _, d in ipairs(copy:GetDescendants()) do
			if d:IsA("LuaSourceContainer") then
				d:Destroy()
			elseif d:IsA("BasePart") then
				d.LocalTransparencyModifier = 0
				d.Anchored = false
			end
		end
		local chrp = copy:FindFirstChild("HumanoidRootPart")
		local ch = copy:FindFirstChildOfClass("Humanoid")
		if not chrp or not ch then copy:Destroy() return end
		copy.Name = "WrenchFlipClone"
		ch.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		ch.BreakJointsOnDeath = false
		ch.RequiresNeck = false
		ch.AutoRotate = true
		ch.PlatformStand = false
		ch.WalkSpeed, ch.JumpPower, ch.JumpHeight, ch.UseJumpPower = hum.WalkSpeed, hum.JumpPower, hum.JumpHeight, hum.UseJumpPower
		copy.PrimaryPart = chrp
		copy:PivotTo(hrp.CFrame)
		copy.Parent = workspace
		clone, cloneHum, cloneHrp = copy, ch, chrp
		cloneAnimator = ch:FindFirstChildOfClass("Animator")
		if not cloneAnimator then
			cloneAnimator = Instance.new("Animator")
			cloneAnimator.Parent = ch
		end
		tracks, curTrack, curKey = {}, nil, nil
		for key, fallback in pairs(DEFAULTS) do
			local anim = ids[key]
			if not anim then
				anim = Instance.new("Animation")
				anim.AnimationId = fallback
			end
			local okTrack, track = pcall(function() return cloneAnimator:LoadAnimation(anim) end)
			if okTrack and track then
				track.Looped = key ~= "jump"
				tracks[key] = track
			end
		end
		mirrored = {}
		playKey("idle")
		-- vrai perso (celui que voient les autres) : à l'envers, animations coupées, il suit ta copie
		active = true
		if animate then animOff = animate.Disabled animate.Disabled = true end
		local animator = hum:FindFirstChildOfClass("Animator")
		if animator then for _, track in ipairs(animator:GetPlayingAnimationTracks()) do pcall(function() track:Stop(0) end) end end
		hum.AutoRotate = false
		baseRotation = hrp.CFrame.Rotation * CFrame.Angles(math.rad(180), 0, 0)
		attach = Instance.new("Attachment")
		attach.Name = "WrenchFlipAttachment"
		attach.Parent = hrp
		align = Instance.new("AlignOrientation")
		align.Name = "WrenchFlipAlign"
		align.Mode = Enum.OrientationAlignmentMode.OneAttachment
		align.Attachment0 = attach
		align.RigidityEnabled = true
		align.MaxTorque = math.huge
		align.Responsiveness = 200
		align.CFrame = baseRotation
		align.Parent = hrp
		spinAngle = 0
		camera.CameraSubject = ch -- la caméra suit ta copie
	end
	table.insert(globalConnections, RunService.Heartbeat:Connect(function(dt)
		local char = localPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if active and (char ~= charRef or not hum or not hrp or hum.Health <= 0 or not clone or not clone.Parent) then stop() end
		local on = Config.FlipSelf == true and not Config.FlyFoot
		if not on then
			if active then stop() end
			prevOn, wasSeat = false, false
			return
		end
		if not hum or not hrp then return end
		if hum.SeatPart or (hum.Sit and active) then
			if active then stop() end
			wasSeat, prevOn = true, true
			return
		end
		if not active and os.clock() - lastTry > 1 then
			lastTry = os.clock()
			local okStart, errStart = pcall(start)
			if not okStart then
				Config.Log("[ESP] flip : demarrage impossible : " .. tostring(errStart))
			elseif active then
				Config.Log("[ESP] flip : actif (les autres te voient a l'envers)")
			end
		end
		wasSeat, prevOn = false, true
		if not active or not cloneHum or not cloneHrp then return end
		if hum.AutoRotate then hum.AutoRotate = false end
		if not hum.PlatformStand then hum.PlatformStand = true end
		-- ce que les autres voient : à l'envers + tour sur lui-même
		spinAngle = spinAngle + (Config.FlipSpin and dt * (tonumber(Config.FlipSpinSpeed) or 16) or 0)
		spinRotNow = baseRotation * CFrame.Angles(0, spinAngle, 0)
		if align and align.Parent == hrp then align.CFrame = spinRotNow end
		-- toi : tu joues avec ta copie, vraie physique de Humanoid (murs, sol, saut, vitesse du jeu)
		-- sprint : si le jeu change WalkSpeed sur ton vrai perso, on le suit ; sinon (le jeu ne voit pas de course car le vrai perso
		-- est figé), Maj / L3 multiplie ta vitesse normale par Config.FlipSprintMult
		local sprintKey = UIS:IsKeyDown(Enum.KeyCode.LeftShift) or UIS:IsKeyDown(Enum.KeyCode.RightShift)
			or UIS:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, Enum.KeyCode.ButtonL3)
		if not sprintKey then baseWalk = hum.WalkSpeed end
		local walk = hum.WalkSpeed
		if sprintKey and walk <= baseWalk * 1.05 then walk = baseWalk * (tonumber(Config.FlipSprintMult) or 1.85) end
		walk = math.min(walk, tonumber(Config.FlipMaxSpeed) or 25)
		cloneHum.WalkSpeed, cloneHum.JumpPower, cloneHum.JumpHeight, cloneHum.UseJumpPower = walk, hum.JumpPower, hum.JumpHeight, hum.UseJumpPower
		local md = moveInput(hum)
		cloneHum:Move(md, false)
		-- hum.Jump reste vrai tout seul quand le vrai Humanoid est en PlatformStand : on le consomme
		local wantJump = UIS:IsKeyDown(Enum.KeyCode.Space) or UIS:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, Enum.KeyCode.ButtonA)
		if hum.Jump then
			wantJump = true
			hum.Jump = false
		end
		cloneHum.Jump = wantJump
		-- animations de la copie d'après son état réel
		local state = cloneHum:GetState()
		local flat = Vector3.new(cloneHrp.AssemblyLinearVelocity.X, 0, cloneHrp.AssemblyLinearVelocity.Z).Magnitude
		if state == Enum.HumanoidStateType.Jumping then
			playKey("jump")
		elseif state == Enum.HumanoidStateType.Freefall then
			playKey("fall")
		elseif flat > 0.75 then
			playKey(tracks.walk and "walk" or "run", flat / 16)
		else
			playKey("idle")
		end
		-- animations jouées par le jeu sur ton vrai perso (arme en main, poses...) : reprises sur la copie, pour que tu te voies comme d'habitude
		if os.clock() - mirrorAt > 0.15 and cloneAnimator then
			mirrorAt = os.clock()
			local animator = hum:FindFirstChildOfClass("Animator")
			local seen = {}
			for _, track in ipairs(animator and animator:GetPlayingAnimationTracks() or {}) do
				local anim = track.Animation
				local id = anim and anim.AnimationId
				if id and id ~= "" then
					seen[id] = true
					local mine = mirrored[id]
					if not mine then
						local okLoad, loaded = pcall(function() return cloneAnimator:LoadAnimation(anim) end)
						if okLoad and loaded then
							loaded.Priority = track.Priority
							loaded.Looped = track.Looped
							mirrored[id] = loaded
							mine = loaded
							pcall(function() loaded:Play(0.1, math.max(track.WeightCurrent, 0.01), track.Speed) end)
						end
					elseif not mine.IsPlaying then
						pcall(function() mine:Play(0.1, math.max(track.WeightCurrent, 0.01), track.Speed) end)
					end
				end
			end
			for id, mine in pairs(mirrored) do
				if not seen[id] then
					pcall(function() mine:Stop(0.1) end)
					mirrored[id] = nil
				end
			end
		end
	end))
	-- pose du vrai perso : à l'envers + tour, sous la copie (Config.FlipLift), réécrite à chaque étape de la frame (le tour ne s'arrête plus)
	local function applyPuppet()
		if not active or not cloneHrp or not cloneHrp.Parent then return end
		local char = localPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local hum2 = char and char:FindFirstChildOfClass("Humanoid")
		if not hrp or (hum2 and (hum2.SeatPart or hum2.Sit)) then return end -- dans une voiture : le flip ne touche à rien
		for _, d in ipairs(char:GetDescendants()) do
			if d:IsA("BasePart") and d.CanCollide then
				ghosted[d] = true
				d.CanCollide = false
			end
		end
		hrp.CFrame = CFrame.new(cloneHrp.Position + Vector3.new(0, tonumber(Config.FlipLift) or -2.1, 0)) * spinRotNow
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
	end
	table.insert(globalConnections, RunService.Stepped:Connect(applyPuppet))
	table.insert(globalConnections, RunService.Heartbeat:Connect(applyPuppet))
	-- à chaque image : vrai perso invisible chez toi
	table.insert(globalConnections, RunService.RenderStepped:Connect(function()
		if not active then return end
		applyPuppet()
		local char = localPlayer.Character
		if not char then return end
		local now = os.clock()
		if now - hideAt > 1 then
			hideAt = now
			hideList = {}
			for _, d in ipairs(char:GetDescendants()) do
				if d:IsA("BasePart") then hideList[#hideList + 1] = d end
			end
		end
		for _, part in ipairs(hideList) do part.LocalTransparencyModifier = 1 end
	end))
	end
	buildFlip()
end

-- Flip, spin et voiture : assis dans un véhicule, les options Flip et spin (tour du perso) sont coupées ; quand tu descends, elles
-- reprennent la valeur qu'elles avaient en montant. (Ce qui est activé à la main pendant que tu es assis démarre à ta sortie.)
do
	local saved = nil
	local KEYS = { "FlipSelf", "FlipSpin", "SpinSkin", "SpinReal" }
	table.insert(globalConnections, RunService.Heartbeat:Connect(function()
		local character = localPlayer.Character
		local hum = character and character:FindFirstChildOfClass("Humanoid")
		local seated = hum ~= nil and hum.SeatPart ~= nil
		if seated then
			if not saved then saved = {} end
			for _, key in ipairs(KEYS) do
				if Config[key] then
					saved[key] = true
					Config[key] = false
				elseif saved[key] == nil then
					saved[key] = false
				end
			end
		elseif saved then
			for key, value in pairs(saved) do
				if value then Config[key] = true end
			end
			saved = nil
		end
	end))
end

-- Vraie voiture en galaxie (local) : quand tu es assis et que le char dessiné n'est pas affiché, les pièces de la vraie voiture
-- reçoivent l'image de galaxie (mesh : texture remplacée ; pièces simples et unions : dalles sur chaque face). Vitres, néons et
-- pièces transparentes sont laissés. Les autres joueurs voient la voiture d'origine.
do
	local undoList, handled, lastScan, curModel = {}, {}, 0, nil
	local function restoreCar()
		for _, fn in ipairs(undoList) do pcall(fn) end
		undoList, handled, curModel = {}, {}, nil
	end
	shared.WrenchEspCarGalaxyRestore = restoreCar
	local function addTex(d, content)
		for _, face in ipairs(Enum.NormalId:GetEnumItems()) do
			local tex = Instance.new("Texture")
			tex.Name = "WrenchCarGalaxy"
			tex.Texture = content
			tex.Face = face
			tex.StudsPerTileU, tex.StudsPerTileV = 12, 12
			tex.Parent = d
			handled[tex] = true -- sinon le passage suivant les prend pour des autocollants du jeu et les rend invisibles
			table.insert(undoList, function() tex:Destroy() end)
		end
	end
	local function paint(model, content)
		local character = localPlayer.Character
		for _, d in ipairs(model:GetDescendants()) do
			if not handled[d] and not (character and d:IsDescendantOf(character)) then
				handled[d] = true
				if d:IsA("SurfaceAppearance") then
					local parent = d.Parent
					d.Parent = nil
					table.insert(undoList, function() d.Parent = parent end)
				elseif (d:IsA("Decal") or d:IsA("Texture")) and d.Name ~= "WrenchCarGalaxy" then
					local t = d.Transparency
					d.Transparency = 1
					table.insert(undoList, function() d.Transparency = t end)
				elseif d:IsA("SpecialMesh") then
					-- même problème que les meshes : texture d'origine retirée, galaxie projetée sur la pièce qui porte le mesh
					local old = d.TextureId
					d.TextureId = ""
					table.insert(undoList, function() d.TextureId = old end)
					local host = d.Parent
					if host and host:IsA("BasePart") then
						local oldColor = host.Color
						host.Color = Color3.fromRGB(45, 22, 95)
						table.insert(undoList, function() host.Color = oldColor end)
						addTex(host, content)
					end
				elseif d:IsA("MeshPart") and d.Transparency < 0.5 and d.Material ~= Enum.Material.Glass and d.Material ~= Enum.Material.Neon then
					-- la texture d'origine d'un mesh de voiture est un atlas : y mettre la galaxie ne donne qu'un aplat violet. On
					-- la retire et on projette la galaxie par faces (comme sur les pièces simples), sur une base violet très sombre.
					local old, oldColor = d.TextureID, d.Color
					d.TextureID = ""
					d.Color = Color3.fromRGB(45, 22, 95)
					table.insert(undoList, function() d.TextureID = old d.Color = oldColor end)
					addTex(d, content)
				elseif d:IsA("BasePart") and not d:IsA("MeshPart") and d.Transparency < 0.5 and d.Material ~= Enum.Material.Glass
					and d.Material ~= Enum.Material.Neon and not d:FindFirstChildOfClass("SpecialMesh") and not d:FindFirstChildOfClass("SurfaceGui")
					and d.Size.Magnitude > 0.4 then
					addTex(d, content)
					local oldColor = d.Color
					d.Color = Color3.fromRGB(45, 22, 95)
					table.insert(undoList, function() d.Color = oldColor end)
				end
			end
		end
	end
	table.insert(globalConnections, RunService.Heartbeat:Connect(function()
		local character = localPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local seat = humanoid and humanoid.SeatPart
		local tankShown = shared.WrenchTankActive and shared.WrenchTankActive()
		if not Config.CarGalaxy or not seat or not seat.Parent or tankShown then
			if curModel then restoreCar() end
			return
		end
		local model, cursor = nil, seat.Parent
		while cursor and cursor ~= workspace do
			if cursor:IsA("Model") and cursor ~= character then
				model = cursor
			elseif cursor:IsA("Folder") then
				break
			end
			cursor = cursor.Parent
		end
		if not model then return end
		if model ~= curModel then
			restoreCar()
			curModel = model
		end
		if os.clock() - lastScan > 1 then
			lastScan = os.clock()
			local getContent = shared.WrenchGalaxyContent
			local okC, content = pcall(function() return getContent and getContent() end)
			if okC and content then
				local okP, errP = pcall(paint, model, content)
				if not okP then Config.Log("[Voiture-galaxy] erreur : " .. tostring(errP)) end
			end
		end
	end))
end

unload = function()
	-- Chaque étape est protégée : une erreur dans l'une n'empêche plus de fermer le menu ni de couper le reste.
	local function safe(name, fn, ...)
		local ok, err = pcall(fn, ...)
		if not ok then Config.Log("[ESP] unload (" .. name .. ") : " .. tostring(err)) end
	end
	for _, key in ipairs({ "WrenchEspCarGalaxyRestore", "WrenchEspSkyRestore", "WrenchEspCarSoundRestore", "WrenchEspDarkRestore",
		"WrenchEspBlackRestore", "WrenchEspTankRestore", "WrenchEspMonkeyRestore", "WrenchEspSpinRestore", "WrenchEspFlyRestore", "WrenchEspCarFlyRestore", "WrenchEspFlipRestore" }) do
		if shared[key] then safe(key, shared[key]) shared[key] = nil end
	end
	safe("unbind upright", RunService.UnbindFromRenderStep, RunService, "WrenchEspUpright")
	safe("unbind spin", RunService.UnbindFromRenderStep, RunService, "WrenchEspSpin")
	if shared.WrenchEspSelfRestore then safe("self", shared.WrenchEspSelfRestore) shared.WrenchEspSelfRestore = nil end
	safe("carRestorePaint", carRestorePaint)
	safe("restoreRapidFire", restoreRapidFire)
	safe("restoreReload", restoreReload)
	safe("unmuteAll", unmuteAll)
	safe("restoreRecoil", restoreRecoil)
	if shared.WrenchEspSilent then
		shared.WrenchEspSilent.Handler = nil
	end
	safe("menu", function() buttonGui:Destroy() end)
	safe("cercle", function() circleGui:Destroy() end)
	safe("coins", function() cornerGui:Destroy() end)
	for _, c in ipairs(globalConnections) do
		safe("connexion", function() c:Disconnect() end)
	end
	table.clear(globalConnections)
	safe("joueurs", function()
		for player in pairs(playerConnections) do
			untrackPlayer(player)
		end
		for player in pairs(entries) do
			clearVisuals(player)
		end
	end)
	safe("container", function() container:Destroy() end)
	if shared.WrenchEsp and shared.WrenchEsp.Unload == unload then
		shared.WrenchEsp = nil
	end
	Config.Log("[ESP] decharge")
end

Config.Log("[ESP] etape 4/4 : script charge jusqu'a la fin (menu pret)")
pcall(function() game:GetService("StarterGui"):SetCore("SendNotification", { Title = "Mulba", Text = "Script charge, menu pret", Duration = 5 }) end)

shared.WrenchEsp = {
	Config = Config,
	Unload = unload,
	-- Run shared.WrenchEsp.Debug() in the executor to print the silent aim counters.
	Report = silentReport,
	Debug = function()
		local state = shared.WrenchEspSilent
		Config.Log(("[ESP] hook %s | on %s | SHOOT %d redirected %d | tooWide %d | noTarget %d | last turn %.1f deg | hits by turn: %s"):format(
			tostring(state and state.Installed), tostring(Config.SilentAim),
			silentStats.shoots, silentStats.shootsRedirected, silentStats.tooWide, silentStats.noTarget,
			silentStats.lastAngle, silentBucketText()
		))
		Config.Log(("[ESP] cars: %d shots started past a car | last non-car blocker: %s"):format(
			silentStats.carShifts or 0, tostring(silentStats.lastBlocker)
		))
	end,
}
