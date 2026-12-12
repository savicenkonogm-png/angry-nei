local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local VirtualUser = game:GetService("VirtualUser")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

local AI_API_TOKEN = "AQ.Ab8RN6KZVdzCvv7gRHI4J1jqKxzTZOIZ5y6I9HqzFufxLzFQ9ww1zfxlzAq"
local AI_ENDPOINT = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=" .. AI_API_TOKEN

local function safeSetParent(inst, targetParent)
	if not inst or not targetParent then
		return
	end
	if inst == targetParent then
		return
	end
	if targetParent:IsDescendantOf(inst) then
		return
	end
	inst.Parent = targetParent
end

for _, name in ipairs({ "SaverServersGui", "OpenSaverBtnGui" }) do
	local old = playerGui:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end

local savedConfig = {
	autoShowGui = false,
	aimbot = false,
	esp = false,
	eggEsp = false,
	autoSteal = false,
	antiAfk = false,
	fly = false,
	noclip = false,
	speedJump = false,
	autoPickup = false,
	antiKb = false,
	antiKill = false,
	antiBoss = false,
	flySpeed = 60,
	walkSpeed = 32,
	jumpPower = 75,
	lang = "uk",
	theme = "blue"
}

local function loadSavedState()
	local okSetting, rawSetting = pcall(function()
		return TeleportService:GetTeleportSetting("EggStealCheatState")
	end)
	if okSetting and type(rawSetting) == "string" and rawSetting ~= "" then
		local okDecode, decoded = pcall(function()
			return HttpService:JSONDecode(rawSetting)
		end)
		if okDecode and type(decoded) == "table" then
			for k, v in pairs(decoded) do
				savedConfig[k] = v
			end
		end
	end

	local okData, tData = pcall(function()
		return TeleportService:GetLocalPlayerTeleportData()
	end)
	if okData and type(tData) == "table" and type(tData.EggStealCheatState) == "table" then
		for k, v in pairs(tData.EggStealCheatState) do
			savedConfig[k] = v
		end
	end

	savedConfig.autoShowGui = false
	savedConfig.aimbot = false
	savedConfig.esp = false
	savedConfig.eggEsp = false
	savedConfig.autoSteal = false
	savedConfig.antiAfk = false
	savedConfig.fly = false
	savedConfig.noclip = false
	savedConfig.speedJump = false
	savedConfig.autoPickup = false
	savedConfig.antiKb = false
	savedConfig.antiKill = false
	savedConfig.antiBoss = false
end

loadSavedState()

local themes = {
	blue = {
		accent = Color3.fromRGB(82, 134, 245),
		activeTab = Color3.fromRGB(56, 108, 228),
		stroke = Color3.fromRGB(70, 84, 118),
		nameUk = "Синій",
		nameEn = "Blue"
	},
	red = {
		accent = Color3.fromRGB(224, 68, 92),
		activeTab = Color3.fromRGB(185, 58, 82),
		stroke = Color3.fromRGB(115, 66, 78),
		nameUk = "Червоний",
		nameEn = "Red"
	},
	emerald = {
		accent = Color3.fromRGB(52, 186, 128),
		activeTab = Color3.fromRGB(40, 148, 102),
		stroke = Color3.fromRGB(60, 105, 88),
		nameUk = "Смарагд",
		nameEn = "Emerald"
	},
	purple = {
		accent = Color3.fromRGB(154, 96, 238),
		activeTab = Color3.fromRGB(124, 72, 206),
		stroke = Color3.fromRGB(92, 74, 122),
		nameUk = "Фіолет",
		nameEn = "Purple"
	}
}

local i18n = {
	uk = {
		title = "NEXUS SAVER & CHEAT GUI [E]",
		reopen = "ВІДКРИТИ МЕНЮ [E]",
		loadingTitle = "ЗАВАНТАЖЕННЯ МЕНЮ...",
		loadStep1 = "Ініціалізація інтерфейсу...",
		loadStep2 = "Підготовка сейверів, анти-лагу та ШІ...",
		loadStep3 = "Готово! Усі функції ВИМК",
		tabSavers = "СЕЙВЕРИ",
		tabCheats = "ЧИТИ",
		tabMove = "РУХ/ТП",
		tabAi = "ШІ / AI",
		tabSettings = "НАЛАШТ",
		pingPlayers = "Пінг: %d ms | Гравців: %d/%d%s",
		onePlayer = " [1 ГРАВЕЦЬ]",
		zeroSlots = " [0/9]",
		refresh = "ОНОВИТИ",
		zeroNine = "ДЕ 0/9",
		tpPlayer = "ТП ГРАВЕЦЬ",
		escape = "ВТЕЧА!",
		statusReady = "Статус: усі функції ВИМК (анти-лаг)",
		cheatInfo = "Клавіша E: меню | Усі модулі стартують ВИМК",
		autoGuiTitle = "АВТО-ГУІ ПРИ ПЕРЕЗАХОДІ",
		autoGuiDesc = "ГУІ автоматично з'являється після перезаходу",
		autoPickupTitle = "АВТО-ПІДБІР (Auto Egg/Loot)",
		autoPickupDesc = "Активує ближні ProximityPrompt без просідання FPS",
		autoStealTitle = "АВТО-КРАДІЖКА (Auto Egg Steal)",
		autoStealDesc = "Швидко підбирає цілі поруч і вмикає захист від босів",
		eggEspTitle = "ЕСП ЯЄЦЬ / ЦІЛЕЙ (Egg ESP)",
		eggEspDesc = "Підсвічує яєчні та цільові об'єкти з дистанцією",
		antiAfkTitle = "АНТИ-АФК (Anti-AFK)",
		antiAfkDesc = "Запобігає виходу з сервера за бездіяльність",
		aimbotTitle = "АЇМБОТ (Aimbot)",
		aimbotDesc = "Наводить камеру на найближчого гравця",
		espTitle = "ЕСП (ESP Box + Нік)",
		espDesc = "Підсвітка гравців крізь стіни та дистанція",
		antiKbTitle = "АНТИ-ВІДКИД (No Knockback)",
		antiKbDesc = "Прибирає відкидання та сторонні імпульси",
		antiKillTitle = "АНТИ-ВБИВСТВО (Anti-Kill)",
		antiKillDesc = "Захист від смерті, HP та падіння/Ragdoll",
		antiBossTitle = "АНТИ-БОСИ (Egg Thief Safe)",
		antiBossDesc = "Боси не чіпають при крадіжці яєць і втечі",
		flyTitle = "ФЛАЙ (Fly)",
		flyDesc = "Політ за камерою (WASD / джойстик)",
		noclipTitle = "НОУКЛІП (Noclip)",
		noclipDesc = "Проходження крізь стіни та перешкоди",
		speedJumpTitle = "ШВИДКИЙ БІГ + СТРИБОК",
		speedJumpDesc = "Підвищує швидкість пересування і висоту стрибка",
		flySpeedLabel = "Швидкість Fly: %d",
		dashBtnTitle = "РИВОК ВПЕРЕД [T] (Dash TP)",
		dashBtnDesc = "Миттєвий стрибок уперед по напрямку камери",
		dashBtnText = "РИВОК [T]",
		baseTpTitle = "ШВИДКИЙ ТП НА СЕЙВЕР 1",
		baseTpDesc = "Телепорт до зони Сейвера 1 або стартової точки",
		baseTpText = "ТП СЕЙВЕР 1",
		aiTitle = "ШІ-АСИСТЕНТ (Питання та підказки)",
		aiHint = "Токен підключено • Запитайте про сейвери, FPS, чити або гру",
		aiPlaceholder = "Напишіть ваше запитання...",
		aiSend = "ЗАПИТАТИ",
		aiClear = "ОЧИСТИТИ",
		aiThinking = "ШІ думає над відповіддю...",
		aiWelcome = "Привіт! Я ШІ-асистент. Натисніть швидку кнопку нижче або введіть своє запитання.",
		aiEmptyPrompt = "Спочатку введіть запитання у поле вище.",
		aiLocalFallback = "Прямий HTTP-запит з клієнта зараз недоступний, тому ось коротка підказка:\n• Щоб не було лагів — тримайте зайві функції ВИМК і вимикайте ESP за потреби.\n• Для пошуку вільної зони натисніть «ДЕ 0/9» або «ВТЕЧА!» на вкладці сейверів.\n• Мову та колір меню можна змінити у вкладці «НАЛАШТ».",
		q1Label = "ДЕ 0/9?",
		q1Prompt = "Як швидко знайти вільний сейвер 0/9 або безпечно змінити сервер?",
		q2Label = "МЕНШЕ ЛАГІВ",
		q2Prompt = "Які налаштування обрати, щоб підняти FPS і прибрати лаги?",
		q3Label = "ТЕМА / МОВА",
		q3Prompt = "Як змінити мову інтерфейсу та акцентний колір меню?",
		footer = "E — меню • T — ривок • Усі чити ВИМК за замовчуванням",
		on = "УВІМК",
		off = "ВИМК",
		langCardTitle = "МОВА ІНТЕРФЕЙСУ / LANGUAGE",
		langCardDesc = "Перемикання мови меню між українською та англійською",
		themeCardTitle = "КОЛІР ГУІ / GUI COLOR",
		themeCardDesc = "Оберіть акцентний колір вікна та рамок",
		resetCardTitle = "ВИМКНУТИ ВСІ ЧИТИ",
		resetCardDesc = "Миттєво вимикає всі активні функції для підняття FPS",
		resetBtn = "ВИМК ВСІ",
		saverLine1 = "Сейвер %s (%s) • %s",
		saverLine2 = "Пінг: %d ms | Гравців: %d/%d",
		mapObj = "Об'єкт мапи",
		autoCoord = "Авто-координата",
		freeZone = "0 інших (вільно)",
		nearOthers = "Інших поруч: %d",
		tpFree = "ТП (0/9)",
		tpBtn = "ТП",
		hopLine1 = "Інший сервер • Перехід на новий сервер",
		hopLine2 = "Зараз на сервері: %d/%d",
		hopBtn = "ЗМІНИТИ",
		saversLoaded = "Статус: сейвери 1-7 + 100 готові (на мапі: %d)",
		charNotReady = "Статус: персонаж не готовий",
		tpSaverDone = "Статус: ТП на Сейвер %s",
		noOtherPlayers = "Статус: інших гравців немає",
		tpToPlayer = "Статус: ТП до %s",
		hoppingServer = "Статус: перехід на інший сервер...",
		allOffDone = "Статус: усі чити вимкнено (FPS збережено)"
	},
	en = {
		title = "NEXUS SAVER & CHEAT GUI [E]",
		reopen = "OPEN MENU [E]",
		loadingTitle = "LOADING MENU...",
		loadStep1 = "Initializing user interface...",
		loadStep2 = "Preparing savers, anti-lag cache, and AI...",
		loadStep3 = "Ready! All features start OFF",
		tabSavers = "SAVERS",
		tabCheats = "CHEATS",
		tabMove = "MOVE/TP",
		tabAi = "AI CHAT",
		tabSettings = "SETTINGS",
		pingPlayers = "Ping: %d ms | Players: %d/%d%s",
		onePlayer = " [1 PLAYER]",
		zeroSlots = " [0/9]",
		refresh = "REFRESH",
		zeroNine = "FIND 0/9",
		tpPlayer = "TP PLAYER",
		escape = "ESCAPE!",
		statusReady = "Status: all features OFF (anti-lag)",
		cheatInfo = "Key E: menu | All modules start OFF",
		autoGuiTitle = "AUTO-GUI ON REJOIN",
		autoGuiDesc = "GUI opens automatically after rejoining",
		autoPickupTitle = "AUTO-PICKUP (Auto Egg/Loot)",
		autoPickupDesc = "Triggers nearby ProximityPrompts with low FPS impact",
		autoStealTitle = "AUTO EGG STEAL",
		autoStealDesc = "Quickly grabs nearby targets and enables boss safety",
		eggEspTitle = "EGG & LOOT ESP",
		eggEspDesc = "Highlights egg and loot targets with live distance",
		antiAfkTitle = "ANTI-AFK",
		antiAfkDesc = "Prevents idle kicks without extra camera jitter",
		aimbotTitle = "AIMBOT",
		aimbotDesc = "Smoothly aims camera toward nearest player",
		espTitle = "ESP (Highlight + Tag)",
		espDesc = "Shows players through walls with HP and distance",
		antiKbTitle = "ANTI-KNOCKBACK",
		antiKbDesc = "Removes knockback and external velocity impulses",
		antiKillTitle = "ANTI-KILL",
		antiKillDesc = "Protects against death, low HP, and ragdoll",
		antiBossTitle = "ANTI-BOSS (Egg Thief Safe)",
		antiBossDesc = "Prevents bosses from hitting while stealing eggs",
		flyTitle = "FLY",
		flyDesc = "Camera-relative flight (WASD / mobile stick)",
		noclipTitle = "NOCLIP",
		noclipDesc = "Walk through walls and map obstacles",
		speedJumpTitle = "SPEED + JUMP BOOST",
		speedJumpDesc = "Increases movement speed and jump power",
		flySpeedLabel = "Fly Speed: %d",
		dashBtnTitle = "DASH FORWARD [T] (Dash TP)",
		dashBtnDesc = "Instant forward jump along your camera direction",
		dashBtnText = "DASH [T]",
		baseTpTitle = "QUICK TP TO SAVER 1",
		baseTpDesc = "Teleports to Saver 1 zone or fallback spawn",
		baseTpText = "TP SAVER 1",
		aiTitle = "AI ASSISTANT (Questions & Help)",
		aiHint = "Token connected • Ask about savers, FPS, cheats, or gameplay",
		aiPlaceholder = "Type your question...",
		aiSend = "ASK AI",
		aiClear = "CLEAR",
		aiThinking = "AI is generating an answer...",
		aiWelcome = "Hi! I am your AI assistant. Tap a quick button below or type your own question.",
		aiEmptyPrompt = "Please enter a question in the box above first.",
		aiLocalFallback = "Direct client HTTP is unavailable right now, so here is a quick tip:\n• Keep unused modules OFF and disable ESP when needed to protect FPS.\n• Tap «FIND 0/9» or «ESCAPE!» in SAVERS to locate free areas or server-hop.\n• Change language and GUI color inside «SETTINGS».",
		q1Label = "FIND 0/9?",
		q1Prompt = "How do I quickly find a free 0/9 saver or hop to another server?",
		q2Label = "LESS LAG",
		q2Prompt = "Which settings help boost FPS and reduce lag the most?",
		q3Label = "THEME / LANG",
		q3Prompt = "How do I switch the interface language and menu accent color?",
		footer = "E — menu • T — dash • All cheats start OFF by default",
		on = "ON",
		off = "OFF",
		langCardTitle = "GUI LANGUAGE / МОВА",
		langCardDesc = "Switch interface language between Ukrainian and English",
		themeCardTitle = "GUI COLOR / КОЛІР",
		themeCardDesc = "Choose accent color for header, tabs, and borders",
		resetCardTitle = "TURN OFF ALL CHEATS",
		resetCardDesc = "Immediately disables every active cheat to boost FPS",
		resetBtn = "ALL OFF",
		saverLine1 = "Saver %s (%s) • %s",
		saverLine2 = "Ping: %d ms | Players: %d/%d",
		mapObj = "Map object",
		autoCoord = "Auto coord",
		freeZone = "0 others (free)",
		nearOthers = "Nearby: %d",
		tpFree = "TP (0/9)",
		tpBtn = "TP",
		hopLine1 = "Other server • Hop to a new server",
		hopLine2 = "Current players: %d/%d",
		hopBtn = "HOP",
		saversLoaded = "Status: savers 1-7 + 100 ready (on map: %d)",
		charNotReady = "Status: character is not ready",
		tpSaverDone = "Status: TP to Saver %s",
		noOtherPlayers = "Status: no other players found",
		tpToPlayer = "Status: TP to %s",
		hoppingServer = "Status: hopping to another server...",
		allOffDone = "Status: all cheats turned OFF"
	}
}

local currentLang = (savedConfig.lang == "en") and "en" or "uk"
local currentThemeKey = themes[savedConfig.theme] and savedConfig.theme or "blue"

local function tr(key)
	local dict = i18n[currentLang] or i18n.uk
	return dict[key] or i18n.uk[key] or key
end

local gui = Instance.new("ScreenGui")
gui.Name = "SaverServersGui"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
safeSetParent(gui, playerGui)

local reopenGui = Instance.new("ScreenGui")
reopenGui.Name = "OpenSaverBtnGui"
reopenGui.ResetOnSpawn = false
reopenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
safeSetParent(reopenGui, playerGui)

local reopenBtn = Instance.new("TextButton")
reopenBtn.Name = "ReopenBtn"
reopenBtn.Size = UDim2.new(0, 156, 0, 36)
reopenBtn.Position = UDim2.new(0, 14, 0.5, -18)
reopenBtn.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
reopenBtn.BackgroundTransparency = 0.05
reopenBtn.BorderSizePixel = 0
reopenBtn.Text = tr("reopen")
reopenBtn.TextColor3 = Color3.fromRGB(245, 248, 255)
reopenBtn.TextSize = 11
reopenBtn.Font = Enum.Font.GothamBold
reopenBtn.Visible = false
safeSetParent(reopenBtn, reopenGui)

local reopenCorner = Instance.new("UICorner")
reopenCorner.CornerRadius = UDim.new(0, 10)
safeSetParent(reopenCorner, reopenBtn)

local reopenStroke = Instance.new("UIStroke")
reopenStroke.Color = Color3.fromRGB(88, 138, 245)
reopenStroke.Thickness = 1.4
safeSetParent(reopenStroke, reopenBtn)

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 372, 0, 565)
mainFrame.Position = UDim2.new(0.5, -186, 0.5, -282)
mainFrame.BackgroundColor3 = Color3.fromRGB(16, 19, 26)
mainFrame.BackgroundTransparency = 0.04
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Visible = true
safeSetParent(mainFrame, gui)

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 14)
safeSetParent(mainCorner, mainFrame)

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(70, 84, 118)
mainStroke.Thickness = 1.2
safeSetParent(mainStroke, mainFrame)

local topBar = Instance.new("Frame")
topBar.Name = "TopBar"
topBar.Size = UDim2.new(1, 0, 0, 44)
topBar.BackgroundColor3 = Color3.fromRGB(23, 27, 37)
topBar.BackgroundTransparency = 0.05
topBar.BorderSizePixel = 0
safeSetParent(topBar, mainFrame)

local topCorner = Instance.new("UICorner")
topCorner.CornerRadius = UDim.new(0, 14)
safeSetParent(topCorner, topBar)

local topFix = Instance.new("Frame")
topFix.Size = UDim2.new(1, 0, 0, 12)
topFix.Position = UDim2.new(0, 0, 1, -12)
topFix.BackgroundColor3 = Color3.fromRGB(23, 27, 37)
topFix.BackgroundTransparency = 0.05
topFix.BorderSizePixel = 0
safeSetParent(topFix, topBar)

local accentLine = Instance.new("Frame")
accentLine.Size = UDim2.new(1, 0, 0, 2)
accentLine.Position = UDim2.new(0, 0, 1, -2)
accentLine.BackgroundColor3 = Color3.fromRGB(82, 134, 245)
accentLine.BorderSizePixel = 0
safeSetParent(accentLine, topBar)

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -92, 1, 0)
titleLabel.Position = UDim2.new(0, 14, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = tr("title")
titleLabel.TextColor3 = Color3.fromRGB(242, 246, 255)
titleLabel.TextSize = 12
titleLabel.Font = Enum.Font.GothamBlack
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
safeSetParent(titleLabel, topBar)

local minBtn = Instance.new("TextButton")
minBtn.Name = "MinimizeBtn"
minBtn.Size = UDim2.new(0, 30, 0, 28)
minBtn.Position = UDim2.new(1, -74, 0.5, -14)
minBtn.BackgroundColor3 = Color3.fromRGB(40, 46, 62)
minBtn.BorderSizePixel = 0
minBtn.Text = "_"
minBtn.TextColor3 = Color3.fromRGB(240, 245, 255)
minBtn.TextSize = 15
minBtn.Font = Enum.Font.GothamBold
safeSetParent(minBtn, topBar)

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 8)
safeSetParent(minCorner, minBtn)

local closeBtn = Instance.new("TextButton")
closeBtn.Name = "CloseBtn"
closeBtn.Size = UDim2.new(0, 30, 0, 28)
closeBtn.Position = UDim2.new(1, -38, 0.5, -14)
closeBtn.BackgroundColor3 = Color3.fromRGB(178, 48, 64)
closeBtn.BorderSizePixel = 0
closeBtn.Text = "×"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.TextSize = 17
closeBtn.Font = Enum.Font.GothamBold
safeSetParent(closeBtn, topBar)

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 8)
safeSetParent(closeCorner, closeBtn)

local tabsBar = Instance.new("Frame")
tabsBar.Size = UDim2.new(1, -20, 0, 34)
tabsBar.Position = UDim2.new(0, 10, 0, 50)
tabsBar.BackgroundColor3 = Color3.fromRGB(22, 26, 35)
tabsBar.BorderSizePixel = 0
safeSetParent(tabsBar, mainFrame)

local tabsCorner = Instance.new("UICorner")
tabsCorner.CornerRadius = UDim.new(0, 10)
safeSetParent(tabsCorner, tabsBar)

local function makeTabBtn(xScale, xOffset, wScale, wOffset)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(wScale, wOffset, 1, -6)
	b.Position = UDim2.new(xScale, xOffset, 0, 3)
	b.BackgroundColor3 = Color3.fromRGB(32, 37, 49)
	b.BorderSizePixel = 0
	b.Text = ""
	b.TextColor3 = Color3.fromRGB(195, 206, 230)
	b.TextSize = 8
	b.Font = Enum.Font.GothamBold
	safeSetParent(b, tabsBar)

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 8)
	safeSetParent(c, b)
	return b
end

local saversTabBtn = makeTabBtn(0, 2, 0.21, -2)
local cheatsTabBtn = makeTabBtn(0.21, 1, 0.18, -2)
local moveTabBtn = makeTabBtn(0.39, 1, 0.20, -2)
local aiTabBtn = makeTabBtn(0.59, 1, 0.18, -2)
local settingsTabBtn = makeTabBtn(0.77, 1, 0.23, -3)

local saversPage = Instance.new("Frame")
saversPage.Name = "SaversPage"
saversPage.Size = UDim2.new(1, -20, 1, -118)
saversPage.Position = UDim2.new(0, 10, 0, 90)
saversPage.BackgroundTransparency = 1
saversPage.ClipsDescendants = true
safeSetParent(saversPage, mainFrame)

local cheatsPage = Instance.new("Frame")
cheatsPage.Name = "CheatsPage"
cheatsPage.Size = UDim2.new(1, -20, 1, -118)
cheatsPage.Position = UDim2.new(0, 10, 0, 90)
cheatsPage.BackgroundTransparency = 1
cheatsPage.ClipsDescendants = true
cheatsPage.Visible = false
safeSetParent(cheatsPage, mainFrame)

local movePage = Instance.new("Frame")
movePage.Name = "MovePage"
movePage.Size = UDim2.new(1, -20, 1, -118)
movePage.Position = UDim2.new(0, 10, 0, 90)
movePage.BackgroundTransparency = 1
movePage.ClipsDescendants = true
movePage.Visible = false
safeSetParent(movePage, mainFrame)

local aiPage = Instance.new("Frame")
aiPage.Name = "AiPage"
aiPage.Size = UDim2.new(1, -20, 1, -118)
aiPage.Position = UDim2.new(0, 10, 0, 90)
aiPage.BackgroundTransparency = 1
aiPage.ClipsDescendants = true
aiPage.Visible = false
safeSetParent(aiPage, mainFrame)

local settingsPage = Instance.new("Frame")
settingsPage.Name = "SettingsPage"
settingsPage.Size = UDim2.new(1, -20, 1, -118)
settingsPage.Position = UDim2.new(0, 10, 0, 90)
settingsPage.BackgroundTransparency = 1
settingsPage.ClipsDescendants = true
settingsPage.Visible = false
safeSetParent(settingsPage, mainFrame)

local loadingOverlay = Instance.new("Frame")
loadingOverlay.Name = "LoadingOverlay"
loadingOverlay.Size = UDim2.new(1, -16, 1, -56)
loadingOverlay.Position = UDim2.new(0, 8, 0, 48)
loadingOverlay.BackgroundColor3 = Color3.fromRGB(16, 19, 26)
loadingOverlay.BackgroundTransparency = 0.02
loadingOverlay.BorderSizePixel = 0
loadingOverlay.ZIndex = 20
safeSetParent(loadingOverlay, mainFrame)

local loadCard = Instance.new("Frame")
loadCard.Size = UDim2.new(1, -24, 0, 170)
loadCard.Position = UDim2.new(0, 12, 0.5, -85)
loadCard.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
loadCard.BorderSizePixel = 0
loadCard.ZIndex = 21
safeSetParent(loadCard, loadingOverlay)

local loadCardCorner = Instance.new("UICorner")
loadCardCorner.CornerRadius = UDim.new(0, 12)
safeSetParent(loadCardCorner, loadCard)

local loadCardStroke = Instance.new("UIStroke")
loadCardStroke.Color = Color3.fromRGB(82, 134, 245)
loadCardStroke.Thickness = 1.2
safeSetParent(loadCardStroke, loadCard)

local loadHeaderLabel = Instance.new("TextLabel")
loadHeaderLabel.Size = UDim2.new(1, -24, 0, 26)
loadHeaderLabel.Position = UDim2.new(0, 12, 0, 18)
loadHeaderLabel.BackgroundTransparency = 1
loadHeaderLabel.Text = tr("loadingTitle")
loadHeaderLabel.TextColor3 = Color3.fromRGB(245, 248, 255)
loadHeaderLabel.TextSize = 14
loadHeaderLabel.Font = Enum.Font.GothamBlack
loadHeaderLabel.TextXAlignment = Enum.TextXAlignment.Center
loadHeaderLabel.ZIndex = 22
safeSetParent(loadHeaderLabel, loadCard)

local loadSubLabel = Instance.new("TextLabel")
loadSubLabel.Size = UDim2.new(1, -24, 0, 22)
loadSubLabel.Position = UDim2.new(0, 12, 0, 50)
loadSubLabel.BackgroundTransparency = 1
loadSubLabel.Text = tr("loadStep1")
loadSubLabel.TextColor3 = Color3.fromRGB(178, 192, 222)
loadSubLabel.TextSize = 11
loadSubLabel.Font = Enum.Font.GothamSemibold
loadSubLabel.TextXAlignment = Enum.TextXAlignment.Center
loadSubLabel.ZIndex = 22
safeSetParent(loadSubLabel, loadCard)

local progressTrack = Instance.new("Frame")
progressTrack.Size = UDim2.new(1, -32, 0, 14)
progressTrack.Position = UDim2.new(0, 16, 0, 88)
progressTrack.BackgroundColor3 = Color3.fromRGB(36, 42, 56)
progressTrack.BorderSizePixel = 0
progressTrack.ZIndex = 22
safeSetParent(progressTrack, loadCard)

local progressTrackCorner = Instance.new("UICorner")
progressTrackCorner.CornerRadius = UDim.new(0, 7)
safeSetParent(progressTrackCorner, progressTrack)

local progressFill = Instance.new("Frame")
progressFill.Size = UDim2.new(0, 0, 1, 0)
progressFill.Position = UDim2.new(0, 0, 0, 0)
progressFill.BackgroundColor3 = Color3.fromRGB(82, 134, 245)
progressFill.BorderSizePixel = 0
progressFill.ZIndex = 23
safeSetParent(progressFill, progressTrack)

local progressFillCorner = Instance.new("UICorner")
progressFillCorner.CornerRadius = UDim.new(0, 7)
safeSetParent(progressFillCorner, progressFill)

local loadPercentLabel = Instance.new("TextLabel")
loadPercentLabel.Size = UDim2.new(1, -24, 0, 24)
loadPercentLabel.Position = UDim2.new(0, 12, 0, 114)
loadPercentLabel.BackgroundTransparency = 1
loadPercentLabel.Text = "0%"
loadPercentLabel.TextColor3 = Color3.fromRGB(115, 232, 168)
loadPercentLabel.TextSize = 13
loadPercentLabel.Font = Enum.Font.GothamBold
loadPercentLabel.TextXAlignment = Enum.TextXAlignment.Center
loadPercentLabel.ZIndex = 22
safeSetParent(loadPercentLabel, loadCard)

local activeTabName = "savers"

local function refreshTabsVisual()
	local th = themes[currentThemeKey] or themes.blue
	saversPage.Visible = (activeTabName == "savers")
	cheatsPage.Visible = (activeTabName == "cheats")
	movePage.Visible = (activeTabName == "move")
	aiPage.Visible = (activeTabName == "ai")
	settingsPage.Visible = (activeTabName == "settings")

	local allTabs = {
		{ btn = saversTabBtn, key = "savers" },
		{ btn = cheatsTabBtn, key = "cheats" },
		{ btn = moveTabBtn, key = "move" },
		{ btn = aiTabBtn, key = "ai" },
		{ btn = settingsTabBtn, key = "settings" }
	}

	for _, item in ipairs(allTabs) do
		local isSel = (item.key == activeTabName)
		item.btn.BackgroundColor3 = isSel and th.activeTab or Color3.fromRGB(32, 37, 49)
		item.btn.TextColor3 = isSel and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(195, 206, 230)
	end
end

local function selectTab(activeName)
	activeTabName = activeName
	refreshTabsVisual()
end

saversTabBtn.MouseButton1Click:Connect(function() selectTab("savers") end)
cheatsTabBtn.MouseButton1Click:Connect(function() selectTab("cheats") end)
moveTabBtn.MouseButton1Click:Connect(function() selectTab("move") end)
aiTabBtn.MouseButton1Click:Connect(function() selectTab("ai") end)
settingsTabBtn.MouseButton1Click:Connect(function() selectTab("settings") end)

local statsCard = Instance.new("Frame")
statsCard.Size = UDim2.new(1, 0, 0, 56)
statsCard.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
statsCard.BorderSizePixel = 0
safeSetParent(statsCard, saversPage)

local statsCorner = Instance.new("UICorner")
statsCorner.CornerRadius = UDim.new(0, 10)
safeSetParent(statsCorner, statsCard)

local statsStroke = Instance.new("UIStroke")
statsStroke.Color = Color3.fromRGB(52, 62, 86)
statsStroke.Thickness = 1
safeSetParent(statsStroke, statsCard)

local pingPlayersLabel = Instance.new("TextLabel")
pingPlayersLabel.Size = UDim2.new(1, -14, 0, 22)
pingPlayersLabel.Position = UDim2.new(0, 8, 0, 5)
pingPlayersLabel.BackgroundTransparency = 1
pingPlayersLabel.Text = ""
pingPlayersLabel.TextColor3 = Color3.fromRGB(115, 232, 168)
pingPlayersLabel.TextSize = 12
pingPlayersLabel.Font = Enum.Font.GothamBold
pingPlayersLabel.TextXAlignment = Enum.TextXAlignment.Left
safeSetParent(pingPlayersLabel, statsCard)

local serverInfoLabel = Instance.new("TextLabel")
serverInfoLabel.Size = UDim2.new(1, -14, 0, 20)
serverInfoLabel.Position = UDim2.new(0, 8, 0, 29)
serverInfoLabel.BackgroundTransparency = 1
serverInfoLabel.Text = "Place: " .. tostring(game.PlaceId)
serverInfoLabel.TextColor3 = Color3.fromRGB(178, 192, 222)
serverInfoLabel.TextSize = 10
serverInfoLabel.Font = Enum.Font.Gotham
serverInfoLabel.TextXAlignment = Enum.TextXAlignment.Left
serverInfoLabel.TextTruncate = Enum.TextTruncate.AtEnd
safeSetParent(serverInfoLabel, statsCard)

local actionBar = Instance.new("Frame")
actionBar.Size = UDim2.new(1, 0, 0, 32)
actionBar.Position = UDim2.new(0, 0, 0, 62)
actionBar.BackgroundTransparency = 1
safeSetParent(actionBar, saversPage)

local function makeQuickBtn(parentObj, color3, xScale, wScale)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(wScale, -4, 1, 0)
	b.Position = UDim2.new(xScale, 2, 0, 0)
	b.BackgroundColor3 = color3
	b.BorderSizePixel = 0
	b.Text = ""
	b.TextColor3 = Color3.fromRGB(255, 255, 255)
	b.TextSize = 9
	b.Font = Enum.Font.GothamBold
	safeSetParent(b, parentObj)

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 8)
	safeSetParent(c, b)
	return b
end

local refreshBtn = makeQuickBtn(actionBar, Color3.fromRGB(42, 134, 92), 0, 0.25)
local zeroNineBtn = makeQuickBtn(actionBar, Color3.fromRGB(52, 122, 210), 0.25, 0.25)
local tpPlayerBtn = makeQuickBtn(actionBar, Color3.fromRGB(168, 112, 36), 0.50, 0.25)
local escapeBtn = makeQuickBtn(actionBar, Color3.fromRGB(182, 48, 72), 0.75, 0.25)

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, 0, 0, 18)
statusLabel.Position = UDim2.new(0, 0, 0, 98)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = ""
statusLabel.TextColor3 = Color3.fromRGB(228, 192, 114)
statusLabel.TextSize = 11
statusLabel.Font = Enum.Font.GothamSemibold
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.TextTruncate = Enum.TextTruncate.AtEnd
safeSetParent(statusLabel, saversPage)

local saversScroll = Instance.new("ScrollingFrame")
saversScroll.Size = UDim2.new(1, 0, 1, -120)
saversScroll.Position = UDim2.new(0, 0, 0, 120)
saversScroll.BackgroundColor3 = Color3.fromRGB(22, 26, 35)
saversScroll.BackgroundTransparency = 0.15
saversScroll.BorderSizePixel = 0
saversScroll.ScrollBarThickness = 4
saversScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
safeSetParent(saversScroll, saversPage)

local scrollCorner = Instance.new("UICorner")
scrollCorner.CornerRadius = UDim.new(0, 10)
safeSetParent(scrollCorner, saversScroll)

local scrollLayout = Instance.new("UIListLayout")
scrollLayout.Padding = UDim.new(0, 6)
safeSetParent(scrollLayout, saversScroll)

local scrollPadding = Instance.new("UIPadding")
scrollPadding.PaddingTop = UDim.new(0, 6)
scrollPadding.PaddingBottom = UDim.new(0, 6)
scrollPadding.PaddingLeft = UDim.new(0, 6)
scrollPadding.PaddingRight = UDim.new(0, 6)
safeSetParent(scrollPadding, saversScroll)

local cheatStatusLabel = Instance.new("TextLabel")
cheatStatusLabel.Size = UDim2.new(1, 0, 0, 20)
cheatStatusLabel.Position = UDim2.new(0, 0, 0, 0)
cheatStatusLabel.BackgroundTransparency = 1
cheatStatusLabel.Text = ""
cheatStatusLabel.TextColor3 = Color3.fromRGB(228, 192, 114)
cheatStatusLabel.TextSize = 10
cheatStatusLabel.Font = Enum.Font.GothamBold
cheatStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
safeSetParent(cheatStatusLabel, cheatsPage)

local cheatsScroll = Instance.new("ScrollingFrame")
cheatsScroll.Size = UDim2.new(1, 0, 1, -24)
cheatsScroll.Position = UDim2.new(0, 0, 0, 24)
cheatsScroll.BackgroundTransparency = 1
cheatsScroll.BorderSizePixel = 0
cheatsScroll.ScrollBarThickness = 4
cheatsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
safeSetParent(cheatsScroll, cheatsPage)

local cheatsLayout = Instance.new("UIListLayout")
cheatsLayout.Padding = UDim.new(0, 6)
safeSetParent(cheatsLayout, cheatsScroll)

local moveScroll = Instance.new("ScrollingFrame")
moveScroll.Size = UDim2.new(1, 0, 1, 0)
moveScroll.Position = UDim2.new(0, 0, 0, 0)
moveScroll.BackgroundTransparency = 1
moveScroll.BorderSizePixel = 0
moveScroll.ScrollBarThickness = 4
moveScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
safeSetParent(moveScroll, movePage)

local moveLayout = Instance.new("UIListLayout")
moveLayout.Padding = UDim.new(0, 6)
safeSetParent(moveLayout, moveScroll)

local aiHeaderCard = Instance.new("Frame")
aiHeaderCard.Size = UDim2.new(1, 0, 0, 46)
aiHeaderCard.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
aiHeaderCard.BorderSizePixel = 0
safeSetParent(aiHeaderCard, aiPage)

local aiHeaderCorner = Instance.new("UICorner")
aiHeaderCorner.CornerRadius = UDim.new(0, 10)
safeSetParent(aiHeaderCorner, aiHeaderCard)

local aiTitleLabel = Instance.new("TextLabel")
aiTitleLabel.Size = UDim2.new(1, -16, 0, 20)
aiTitleLabel.Position = UDim2.new(0, 10, 0, 4)
aiTitleLabel.BackgroundTransparency = 1
aiTitleLabel.Text = ""
aiTitleLabel.TextColor3 = Color3.fromRGB(242, 246, 255)
aiTitleLabel.TextSize = 12
aiTitleLabel.Font = Enum.Font.GothamBold
aiTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
safeSetParent(aiTitleLabel, aiHeaderCard)

local aiHintLabel = Instance.new("TextLabel")
aiHintLabel.Size = UDim2.new(1, -16, 0, 18)
aiHintLabel.Position = UDim2.new(0, 10, 0, 24)
aiHintLabel.BackgroundTransparency = 1
aiHintLabel.Text = ""
aiHintLabel.TextColor3 = Color3.fromRGB(168, 182, 210)
aiHintLabel.TextSize = 10
aiHintLabel.Font = Enum.Font.Gotham
aiHintLabel.TextXAlignment = Enum.TextXAlignment.Left
aiHintLabel.TextTruncate = Enum.TextTruncate.AtEnd
safeSetParent(aiHintLabel, aiHeaderCard)

local quickPromptsRow = Instance.new("Frame")
quickPromptsRow.Name = "QuickPromptsRow"
quickPromptsRow.Size = UDim2.new(1, 0, 0, 28)
quickPromptsRow.Position = UDim2.new(0, 0, 0, 50)
quickPromptsRow.BackgroundTransparency = 1
safeSetParent(quickPromptsRow, aiPage)

local function makeQuickAskBtn(xScale, wScale)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(wScale, -4, 1, 0)
	btn.Position = UDim2.new(xScale, 2, 0, 0)
	btn.BackgroundColor3 = Color3.fromRGB(34, 41, 56)
	btn.BorderSizePixel = 0
	btn.Text = ""
	btn.TextColor3 = Color3.fromRGB(235, 242, 255)
	btn.TextSize = 9
	btn.Font = Enum.Font.GothamBold
	safeSetParent(btn, quickPromptsRow)

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 7)
	safeSetParent(corner, btn)
	return btn
end

local qBtn1 = makeQuickAskBtn(0, 0.26)
local qBtn2 = makeQuickAskBtn(0.26, 0.26)
local qBtn3 = makeQuickAskBtn(0.52, 0.26)
local qClearBtn = makeQuickAskBtn(0.78, 0.22)
qClearBtn.BackgroundColor3 = Color3.fromRGB(120, 48, 62)

local aiChatScroll = Instance.new("ScrollingFrame")
aiChatScroll.Size = UDim2.new(1, 0, 1, -128)
aiChatScroll.Position = UDim2.new(0, 0, 0, 82)
aiChatScroll.BackgroundColor3 = Color3.fromRGB(22, 26, 35)
aiChatScroll.BackgroundTransparency = 0.1
aiChatScroll.BorderSizePixel = 0
aiChatScroll.ScrollBarThickness = 4
aiChatScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
safeSetParent(aiChatScroll, aiPage)

local aiChatCorner = Instance.new("UICorner")
aiChatCorner.CornerRadius = UDim.new(0, 10)
safeSetParent(aiChatCorner, aiChatScroll)

local aiChatLayout = Instance.new("UIListLayout")
aiChatLayout.Padding = UDim.new(0, 6)
safeSetParent(aiChatLayout, aiChatScroll)

local aiChatPadding = Instance.new("UIPadding")
aiChatPadding.PaddingTop = UDim.new(0, 6)
aiChatPadding.PaddingBottom = UDim.new(0, 6)
aiChatPadding.PaddingLeft = UDim.new(0, 6)
aiChatPadding.PaddingRight = UDim.new(0, 6)
safeSetParent(aiChatPadding, aiChatScroll)

local aiInputBar = Instance.new("Frame")
aiInputBar.Size = UDim2.new(1, 0, 0, 38)
aiInputBar.Position = UDim2.new(0, 0, 1, -40)
aiInputBar.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
aiInputBar.BorderSizePixel = 0
safeSetParent(aiInputBar, aiPage)

local aiInputCorner = Instance.new("UICorner")
aiInputCorner.CornerRadius = UDim.new(0, 9)
safeSetParent(aiInputCorner, aiInputBar)

local aiInputBox = Instance.new("TextBox")
aiInputBox.Size = UDim2.new(0.72, -8, 1, -6)
aiInputBox.Position = UDim2.new(0, 6, 0, 3)
aiInputBox.BackgroundColor3 = Color3.fromRGB(16, 19, 26)
aiInputBox.BorderSizePixel = 0
aiInputBox.Text = ""
aiInputBox.PlaceholderText = ""
aiInputBox.PlaceholderColor3 = Color3.fromRGB(125, 140, 170)
aiInputBox.TextColor3 = Color3.fromRGB(245, 248, 255)
aiInputBox.TextSize = 11
aiInputBox.Font = Enum.Font.Gotham
aiInputBox.TextXAlignment = Enum.TextXAlignment.Left
aiInputBox.ClearTextOnFocus = false
safeSetParent(aiInputBox, aiInputBar)

local aiBoxCorner = Instance.new("UICorner")
aiBoxCorner.CornerRadius = UDim.new(0, 7)
safeSetParent(aiBoxCorner, aiInputBox)

local aiSendBtn = Instance.new("TextButton")
aiSendBtn.Size = UDim2.new(0.26, -4, 1, -6)
aiSendBtn.Position = UDim2.new(0.73, 0, 0, 3)
aiSendBtn.BackgroundColor3 = Color3.fromRGB(56, 108, 228)
aiSendBtn.BorderSizePixel = 0
aiSendBtn.Text = ""
aiSendBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
aiSendBtn.TextSize = 10
aiSendBtn.Font = Enum.Font.GothamBold
safeSetParent(aiSendBtn, aiInputBar)

local aiSendCorner = Instance.new("UICorner")
aiSendCorner.CornerRadius = UDim.new(0, 7)
safeSetParent(aiSendCorner, aiSendBtn)

local settingsScroll = Instance.new("ScrollingFrame")
settingsScroll.Size = UDim2.new(1, 0, 1, 0)
settingsScroll.Position = UDim2.new(0, 0, 0, 0)
settingsScroll.BackgroundTransparency = 1
settingsScroll.BorderSizePixel = 0
settingsScroll.ScrollBarThickness = 4
settingsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
safeSetParent(settingsScroll, settingsPage)

local settingsLayout = Instance.new("UIListLayout")
settingsLayout.Padding = UDim.new(0, 8)
safeSetParent(settingsLayout, settingsScroll)

local function createToggleCard(parentFrame)
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, -6, 0, 62)
	card.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
	card.BorderSizePixel = 0
	safeSetParent(card, parentFrame)

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	safeSetParent(corner, card)

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(48, 57, 78)
	stroke.Thickness = 1
	safeSetParent(stroke, card)

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(0.66, -8, 0, 22)
	title.Position = UDim2.new(0, 10, 0, 6)
	title.BackgroundTransparency = 1
	title.Text = ""
	title.TextColor3 = Color3.fromRGB(242, 246, 255)
	title.TextSize = 12
	title.Font = Enum.Font.GothamBold
	title.TextXAlignment = Enum.TextXAlignment.Left
	safeSetParent(title, card)

	local desc = Instance.new("TextLabel")
	desc.Size = UDim2.new(0.66, -8, 0, 26)
	desc.Position = UDim2.new(0, 10, 0, 28)
	desc.BackgroundTransparency = 1
	desc.Text = ""
	desc.TextColor3 = Color3.fromRGB(168, 182, 210)
	desc.TextSize = 10
	desc.Font = Enum.Font.Gotham
	desc.TextXAlignment = Enum.TextXAlignment.Left
	desc.TextWrapped = true
	safeSetParent(desc, card)

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.30, -6, 0, 34)
	btn.Position = UDim2.new(0.69, 0, 0.5, -17)
	btn.BackgroundColor3 = Color3.fromRGB(52, 59, 75)
	btn.BorderSizePixel = 0
	btn.Text = ""
	btn.TextColor3 = Color3.fromRGB(238, 243, 255)
	btn.TextSize = 11
	btn.Font = Enum.Font.GothamBold
	safeSetParent(btn, card)

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 8)
	safeSetParent(btnCorner, btn)

	return btn, title, desc
end

local autoGuiBtn, autoGuiTitle, autoGuiDesc = createToggleCard(cheatsScroll)
local autoPickupBtn, autoPickupTitle, autoPickupDesc = createToggleCard(cheatsScroll)
local autoStealBtn, autoStealTitle, autoStealDesc = createToggleCard(cheatsScroll)
local eggEspBtn, eggEspTitle, eggEspDesc = createToggleCard(cheatsScroll)
local antiAfkBtn, antiAfkTitle, antiAfkDesc = createToggleCard(cheatsScroll)
local aimbotBtn, aimbotTitle, aimbotDesc = createToggleCard(cheatsScroll)
local espBtn, espTitle, espDesc = createToggleCard(cheatsScroll)
local antiKbBtn, antiKbTitle, antiKbDesc = createToggleCard(cheatsScroll)
local antiKillBtn, antiKillTitle, antiKillDesc = createToggleCard(cheatsScroll)
local antiBossBtn, antiBossTitle, antiBossDesc = createToggleCard(cheatsScroll)

local flyBtn, flyTitle, flyDesc = createToggleCard(moveScroll)
local noclipBtn, noclipTitle, noclipDesc = createToggleCard(moveScroll)
local speedJumpBtn, speedJumpTitle, speedJumpDesc = createToggleCard(moveScroll)
local dashBtn, dashTitle, dashDesc = createToggleCard(moveScroll)
local baseTpBtn, baseTpTitle, baseTpDesc = createToggleCard(moveScroll)

local speedBox = Instance.new("Frame")
speedBox.Size = UDim2.new(1, -6, 0, 50)
speedBox.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
speedBox.BorderSizePixel = 0
safeSetParent(speedBox, moveScroll)

local speedCorner = Instance.new("UICorner")
speedCorner.CornerRadius = UDim.new(0, 10)
safeSetParent(speedCorner, speedBox)

local flySpeedLabel = Instance.new("TextLabel")
flySpeedLabel.Size = UDim2.new(0.54, -8, 1, 0)
flySpeedLabel.Position = UDim2.new(0, 10, 0, 0)
flySpeedLabel.BackgroundTransparency = 1
flySpeedLabel.Text = ""
flySpeedLabel.TextColor3 = Color3.fromRGB(226, 236, 255)
flySpeedLabel.TextSize = 12
flySpeedLabel.Font = Enum.Font.GothamBold
flySpeedLabel.TextXAlignment = Enum.TextXAlignment.Left
safeSetParent(flySpeedLabel, speedBox)

local speedDownBtn = Instance.new("TextButton")
speedDownBtn.Size = UDim2.new(0.2, -4, 0, 32)
speedDownBtn.Position = UDim2.new(0.56, 0, 0.5, -16)
speedDownBtn.BackgroundColor3 = Color3.fromRGB(48, 54, 70)
speedDownBtn.BorderSizePixel = 0
speedDownBtn.Text = "-15"
speedDownBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
speedDownBtn.TextSize = 11
speedDownBtn.Font = Enum.Font.GothamBold
safeSetParent(speedDownBtn, speedBox)

local sdCorner = Instance.new("UICorner")
sdCorner.CornerRadius = UDim.new(0, 7)
safeSetParent(sdCorner, speedDownBtn)

local speedUpBtn = Instance.new("TextButton")
speedUpBtn.Size = UDim2.new(0.2, -4, 0, 32)
speedUpBtn.Position = UDim2.new(0.78, 0, 0.5, -16)
speedUpBtn.BackgroundColor3 = Color3.fromRGB(56, 108, 228)
speedUpBtn.BorderSizePixel = 0
speedUpBtn.Text = "+15"
speedUpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
speedUpBtn.TextSize = 11
speedUpBtn.Font = Enum.Font.GothamBold
safeSetParent(speedUpBtn, speedBox)

local suCorner = Instance.new("UICorner")
suCorner.CornerRadius = UDim.new(0, 7)
safeSetParent(suCorner, speedUpBtn)

local langCard = Instance.new("Frame")
langCard.Size = UDim2.new(1, -6, 0, 84)
langCard.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
langCard.BorderSizePixel = 0
safeSetParent(langCard, settingsScroll)

local langCorner = Instance.new("UICorner")
langCorner.CornerRadius = UDim.new(0, 10)
safeSetParent(langCorner, langCard)

local langTitle = Instance.new("TextLabel")
langTitle.Size = UDim2.new(1, -20, 0, 20)
langTitle.Position = UDim2.new(0, 10, 0, 6)
langTitle.BackgroundTransparency = 1
langTitle.Text = ""
langTitle.TextColor3 = Color3.fromRGB(242, 246, 255)
langTitle.TextSize = 12
langTitle.Font = Enum.Font.GothamBold
langTitle.TextXAlignment = Enum.TextXAlignment.Left
safeSetParent(langTitle, langCard)

local langDesc = Instance.new("TextLabel")
langDesc.Size = UDim2.new(1, -20, 0, 18)
langDesc.Position = UDim2.new(0, 10, 0, 26)
langDesc.BackgroundTransparency = 1
langDesc.Text = ""
langDesc.TextColor3 = Color3.fromRGB(168, 182, 210)
langDesc.TextSize = 10
langDesc.Font = Enum.Font.Gotham
langDesc.TextXAlignment = Enum.TextXAlignment.Left
langDesc.TextTruncate = Enum.TextTruncate.AtEnd
safeSetParent(langDesc, langCard)

local ukLangBtn = Instance.new("TextButton")
ukLangBtn.Size = UDim2.new(0.47, -4, 0, 28)
ukLangBtn.Position = UDim2.new(0.02, 0, 0, 48)
ukLangBtn.BackgroundColor3 = Color3.fromRGB(56, 108, 228)
ukLangBtn.BorderSizePixel = 0
ukLangBtn.Text = "УКРАЇНСЬКА (UKR)"
ukLangBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ukLangBtn.TextSize = 10
ukLangBtn.Font = Enum.Font.GothamBold
safeSetParent(ukLangBtn, langCard)

local ukCorner = Instance.new("UICorner")
ukCorner.CornerRadius = UDim.new(0, 7)
safeSetParent(ukCorner, ukLangBtn)

local enLangBtn = Instance.new("TextButton")
enLangBtn.Size = UDim2.new(0.47, -4, 0, 28)
enLangBtn.Position = UDim2.new(0.51, 0, 0, 48)
enLangBtn.BackgroundColor3 = Color3.fromRGB(48, 54, 70)
enLangBtn.BorderSizePixel = 0
enLangBtn.Text = "ENGLISH (ENG)"
enLangBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
enLangBtn.TextSize = 10
enLangBtn.Font = Enum.Font.GothamBold
safeSetParent(enLangBtn, langCard)

local enCorner = Instance.new("UICorner")
enCorner.CornerRadius = UDim.new(0, 7)
safeSetParent(enCorner, enLangBtn)

local themeCard = Instance.new("Frame")
themeCard.Size = UDim2.new(1, -6, 0, 116)
themeCard.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
themeCard.BorderSizePixel = 0
safeSetParent(themeCard, settingsScroll)

local themeCorner = Instance.new("UICorner")
themeCorner.CornerRadius = UDim.new(0, 10)
safeSetParent(themeCorner, themeCard)

local themeTitle = Instance.new("TextLabel")
themeTitle.Size = UDim2.new(1, -20, 0, 20)
themeTitle.Position = UDim2.new(0, 10, 0, 6)
themeTitle.BackgroundTransparency = 1
themeTitle.Text = ""
themeTitle.TextColor3 = Color3.fromRGB(242, 246, 255)
themeTitle.TextSize = 12
themeTitle.Font = Enum.Font.GothamBold
themeTitle.TextXAlignment = Enum.TextXAlignment.Left
safeSetParent(themeTitle, themeCard)

local themeDesc = Instance.new("TextLabel")
themeDesc.Size = UDim2.new(1, -20, 0, 18)
themeDesc.Position = UDim2.new(0, 10, 0, 26)
themeDesc.BackgroundTransparency = 1
themeDesc.Text = ""
themeDesc.TextColor3 = Color3.fromRGB(168, 182, 210)
themeDesc.TextSize = 10
themeDesc.Font = Enum.Font.Gotham
themeDesc.TextXAlignment = Enum.TextXAlignment.Left
themeDesc.TextTruncate = Enum.TextTruncate.AtEnd
safeSetParent(themeDesc, themeCard)

local function makeThemeSwatchBtn(xScale, yPos, colorVal)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0.47, -4, 0, 28)
	b.Position = UDim2.new(xScale, 0, 0, yPos)
	b.BackgroundColor3 = colorVal
	b.BorderSizePixel = 0
	b.Text = ""
	b.TextColor3 = Color3.fromRGB(255, 255, 255)
	b.TextSize = 10
	b.Font = Enum.Font.GothamBold
	safeSetParent(b, themeCard)

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 7)
	safeSetParent(c, b)
	return b
end

local blueThemeBtn = makeThemeSwatchBtn(0.02, 48, Color3.fromRGB(56, 108, 228))
local redThemeBtn = makeThemeSwatchBtn(0.51, 48, Color3.fromRGB(185, 58, 82))
local emeraldThemeBtn = makeThemeSwatchBtn(0.02, 81, Color3.fromRGB(40, 148, 102))
local purpleThemeBtn = makeThemeSwatchBtn(0.51, 81, Color3.fromRGB(124, 72, 206))

local resetBtn, resetTitle, resetDesc = createToggleCard(settingsScroll)
resetBtn.Parent.Size = UDim2.new(1, -6, 0, 62)

local footerBar = Instance.new("Frame")
footerBar.Size = UDim2.new(1, -20, 0, 22)
footerBar.Position = UDim2.new(0, 10, 1, -26)
footerBar.BackgroundTransparency = 1
safeSetParent(footerBar, mainFrame)

local footerLabel = Instance.new("TextLabel")
footerLabel.Size = UDim2.new(1, 0, 1, 0)
footerLabel.BackgroundTransparency = 1
footerLabel.Text = ""
footerLabel.TextColor3 = Color3.fromRGB(132, 148, 180)
footerLabel.TextSize = 10
footerLabel.Font = Enum.Font.GothamMedium
footerLabel.TextXAlignment = Enum.TextXAlignment.Center
safeSetParent(footerLabel, footerBar)

task.wait()
cheatsScroll.CanvasSize = UDim2.new(0, 0, 0, cheatsLayout.AbsoluteContentSize.Y + 10)
moveScroll.CanvasSize = UDim2.new(0, 0, 0, moveLayout.AbsoluteContentSize.Y + 10)
settingsScroll.CanvasSize = UDim2.new(0, 0, 0, settingsLayout.AbsoluteContentSize.Y + 10)

local autoShowGuiEnabled = false
local autoPickupEnabled = false
local autoStealEnabled = false
local eggEspEnabled = false
local antiAfkEnabled = false
local speedJumpEnabled = false
local noclipEnabled = false
local aimbotEnabled = false
local espEnabled = false
local flyEnabled = false
local antiKbEnabled = false
local antiKillEnabled = false
local antiBossEnabled = false
local flySpeed = tonumber(savedConfig.flySpeed) or 60
local customWalkSpeed = tonumber(savedConfig.walkSpeed) or 32
local customJumpPower = tonumber(savedConfig.jumpPower) or 75

local function syncStateToTeleport()
	local statePayload = {
		autoShowGui = false,
		autoPickup = autoPickupEnabled,
		autoSteal = autoStealEnabled,
		eggEsp = eggEspEnabled,
		antiAfk = antiAfkEnabled,
		speedJump = speedJumpEnabled,
		noclip = noclipEnabled,
		aimbot = aimbotEnabled,
		esp = espEnabled,
		fly = flyEnabled,
		antiKb = antiKbEnabled,
		antiKill = antiKillEnabled,
		antiBoss = antiBossEnabled,
		flySpeed = flySpeed,
		walkSpeed = customWalkSpeed,
		jumpPower = customJumpPower,
		lang = currentLang,
		theme = currentThemeKey
	}
	savedConfig = statePayload

	pcall(function()
		TeleportService:SetTeleportSetting("EggStealCheatState", HttpService:JSONEncode(statePayload))
	end)

	return statePayload
end

local function showGuiNow()
	if gui and gui.Parent then
		reopenBtn.Visible = false
		mainFrame.Visible = true
	end
end

local function setToggleVisual(btn, state)
	if state then
		btn.BackgroundColor3 = Color3.fromRGB(45, 152, 98)
		btn.Text = tr("on")
	else
		btn.BackgroundColor3 = Color3.fromRGB(52, 59, 75)
		btn.Text = tr("off")
	end
end

local function refreshAllTextsAndTheme()
	local th = themes[currentThemeKey] or themes.blue
	accentLine.BackgroundColor3 = th.accent
	mainStroke.Color = th.stroke
	reopenStroke.Color = th.accent
	loadCardStroke.Color = th.accent
	progressFill.BackgroundColor3 = th.accent
	aiSendBtn.BackgroundColor3 = th.activeTab

	titleLabel.Text = tr("title")
	reopenBtn.Text = tr("reopen")
	loadHeaderLabel.Text = tr("loadingTitle")
	saversTabBtn.Text = tr("tabSavers")
	cheatsTabBtn.Text = tr("tabCheats")
	moveTabBtn.Text = tr("tabMove")
	aiTabBtn.Text = tr("tabAi")
	settingsTabBtn.Text = tr("tabSettings")

	refreshBtn.Text = tr("refresh")
	zeroNineBtn.Text = tr("zeroNine")
	tpPlayerBtn.Text = tr("tpPlayer")
	escapeBtn.Text = tr("escape")
	cheatStatusLabel.Text = tr("cheatInfo")
	footerLabel.Text = tr("footer")

	aiTitleLabel.Text = tr("aiTitle")
	aiHintLabel.Text = tr("aiHint")
	aiInputBox.PlaceholderText = tr("aiPlaceholder")
	aiSendBtn.Text = tr("aiSend")
	qBtn1.Text = tr("q1Label")
	qBtn2.Text = tr("q2Label")
	qBtn3.Text = tr("q3Label")
	qClearBtn.Text = tr("aiClear")

	autoGuiTitle.Text = tr("autoGuiTitle")
	autoGuiDesc.Text = tr("autoGuiDesc")
	autoPickupTitle.Text = tr("autoPickupTitle")
	autoPickupDesc.Text = tr("autoPickupDesc")
	autoStealTitle.Text = tr("autoStealTitle")
	autoStealDesc.Text = tr("autoStealDesc")
	eggEspTitle.Text = tr("eggEspTitle")
	eggEspDesc.Text = tr("eggEspDesc")
	antiAfkTitle.Text = tr("antiAfkTitle")
	antiAfkDesc.Text = tr("antiAfkDesc")
	aimbotTitle.Text = tr("aimbotTitle")
	aimbotDesc.Text = tr("aimbotDesc")
	espTitle.Text = tr("espTitle")
	espDesc.Text = tr("espDesc")
	antiKbTitle.Text = tr("antiKbTitle")
	antiKbDesc.Text = tr("antiKbDesc")
	antiKillTitle.Text = tr("antiKillTitle")
	antiKillDesc.Text = tr("antiKillDesc")
	antiBossTitle.Text = tr("antiBossTitle")
	antiBossDesc.Text = tr("antiBossDesc")

	flyTitle.Text = tr("flyTitle")
	flyDesc.Text = tr("flyDesc")
	noclipTitle.Text = tr("noclipTitle")
	noclipDesc.Text = tr("noclipDesc")
	speedJumpTitle.Text = tr("speedJumpTitle")
	speedJumpDesc.Text = tr("speedJumpDesc")
	flySpeedLabel.Text = string.format(tr("flySpeedLabel"), flySpeed)

	dashTitle.Text = tr("dashBtnTitle")
	dashDesc.Text = tr("dashBtnDesc")
	dashBtn.Text = tr("dashBtnText")
	dashBtn.BackgroundColor3 = th.activeTab

	baseTpTitle.Text = tr("baseTpTitle")
	baseTpDesc.Text = tr("baseTpDesc")
	baseTpBtn.Text = tr("baseTpText")
	baseTpBtn.BackgroundColor3 = Color3.fromRGB(45, 145, 95)

	langTitle.Text = tr("langCardTitle")
	langDesc.Text = tr("langCardDesc")
	themeTitle.Text = tr("themeCardTitle")
	themeDesc.Text = tr("themeCardDesc")
	resetTitle.Text = tr("resetCardTitle")
	resetDesc.Text = tr("resetCardDesc")
	resetBtn.Text = tr("resetBtn")
	resetBtn.BackgroundColor3 = Color3.fromRGB(178, 48, 64)

	blueThemeBtn.Text = (currentLang == "en") and themes.blue.nameEn or themes.blue.nameUk
	redThemeBtn.Text = (currentLang == "en") and themes.red.nameEn or themes.red.nameUk
	emeraldThemeBtn.Text = (currentLang == "en") and themes.emerald.nameEn or themes.emerald.nameUk
	purpleThemeBtn.Text = (currentLang == "en") and themes.purple.nameEn or themes.purple.nameUk

	ukLangBtn.BackgroundColor3 = (currentLang == "uk") and th.activeTab or Color3.fromRGB(48, 54, 70)
	enLangBtn.BackgroundColor3 = (currentLang == "en") and th.activeTab or Color3.fromRGB(48, 54, 70)

	setToggleVisual(autoGuiBtn, autoShowGuiEnabled)
	setToggleVisual(autoPickupBtn, autoPickupEnabled)
	setToggleVisual(autoStealBtn, autoStealEnabled)
	setToggleVisual(eggEspBtn, eggEspEnabled)
	setToggleVisual(antiAfkBtn, antiAfkEnabled)
	setToggleVisual(aimbotBtn, aimbotEnabled)
	setToggleVisual(espBtn, espEnabled)
	setToggleVisual(antiKbBtn, antiKbEnabled)
	setToggleVisual(antiKillBtn, antiKillEnabled)
	setToggleVisual(antiBossBtn, antiBossEnabled)
	setToggleVisual(flyBtn, flyEnabled)
	setToggleVisual(noclipBtn, noclipEnabled)
	setToggleVisual(speedJumpBtn, speedJumpEnabled)

	refreshTabsVisual()
end

local function clearAiChat()
	for _, child in ipairs(aiChatScroll:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
	aiChatScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
end

local function appendAiMessage(senderLabel, bodyText, isUser)
	local bubble = Instance.new("Frame")
	bubble.Size = UDim2.new(1, 0, 0, 56)
	bubble.AutomaticSize = Enum.AutomaticSize.Y
	bubble.BackgroundColor3 = isUser and Color3.fromRGB(38, 52, 82) or Color3.fromRGB(29, 34, 46)
	bubble.BorderSizePixel = 0
	safeSetParent(bubble, aiChatScroll)

	local bCorner = Instance.new("UICorner")
	bCorner.CornerRadius = UDim.new(0, 8)
	safeSetParent(bCorner, bubble)

	local bPad = Instance.new("UIPadding")
	bPad.PaddingTop = UDim.new(0, 6)
	bPad.PaddingBottom = UDim.new(0, 6)
	bPad.PaddingLeft = UDim.new(0, 8)
	bPad.PaddingRight = UDim.new(0, 8)
	safeSetParent(bPad, bubble)

	local bLayout = Instance.new("UIListLayout")
	bLayout.Padding = UDim.new(0, 2)
	safeSetParent(bLayout, bubble)

	local whoLbl = Instance.new("TextLabel")
	whoLbl.Size = UDim2.new(1, 0, 0, 16)
	whoLbl.BackgroundTransparency = 1
	whoLbl.Text = senderLabel
	whoLbl.TextColor3 = isUser and Color3.fromRGB(145, 195, 255) or Color3.fromRGB(115, 232, 168)
	whoLbl.TextSize = 10
	whoLbl.Font = Enum.Font.GothamBold
	whoLbl.TextXAlignment = Enum.TextXAlignment.Left
	safeSetParent(whoLbl, bubble)

	local msgLbl = Instance.new("TextLabel")
	msgLbl.Size = UDim2.new(1, 0, 0, 20)
	msgLbl.AutomaticSize = Enum.AutomaticSize.Y
	msgLbl.BackgroundTransparency = 1
	msgLbl.Text = bodyText
	msgLbl.TextColor3 = Color3.fromRGB(238, 243, 255)
	msgLbl.TextSize = 11
	msgLbl.Font = Enum.Font.Gotham
	msgLbl.TextXAlignment = Enum.TextXAlignment.Left
	msgLbl.TextYAlignment = Enum.TextYAlignment.Top
	msgLbl.TextWrapped = true
	safeSetParent(msgLbl, bubble)

	task.wait()
	aiChatScroll.CanvasSize = UDim2.new(0, 0, 0, aiChatLayout.AbsoluteContentSize.Y + 14)
	aiChatScroll.CanvasPosition = Vector2.new(0, math.max(0, aiChatScroll.CanvasSize.Y.Offset - aiChatScroll.AbsoluteWindowSize.Y))
	return bubble
end

local aiBusy = false

local function queryAiAssistant(promptText)
	if aiBusy then
		return
	end
	local trimmed = string.gsub(promptText or "", "^%s*(.-)%s*$", "%1")
	if trimmed == "" then
		appendAiMessage("AI", tr("aiEmptyPrompt"), false)
		return
	end

	aiBusy = true
	aiInputBox.Text = ""
	appendAiMessage(player.DisplayName, trimmed, true)
	local thinkingBubble = appendAiMessage("AI", tr("aiThinking"), false)

	task.spawn(function()
		local replyText = nil

		local payload = {
			contents = {
				{
					parts = {
						{
							text = "Відповідай коротко, чітко та корисно мовою запиту (" .. currentLang .. "). Допомагай з питаннями по грі, налаштуванням та функціям: " .. trimmed
						}
					}
				}
			}
		}

		local okReq, res = pcall(function()
			return HttpService:RequestAsync({
				Url = AI_ENDPOINT,
				Method = "POST",
				Headers = {
					["Content-Type"] = "application/json"
				},
				Body = HttpService:JSONEncode(payload)
			})
		end)

		if okReq and type(res) == "table" and res.Success and type(res.Body) == "string" then
			local okJson, decoded = pcall(function()
				return HttpService:JSONDecode(res.Body)
			end)
			if okJson and type(decoded) == "table" and type(decoded.candidates) == "table" and decoded.candidates[1] then
				local content = decoded.candidates[1].content
				if type(content) == "table" and type(content.parts) == "table" and content.parts[1] and type(content.parts[1].text) == "string" then
					replyText = content.parts[1].text
				end
			end
		end

		if thinkingBubble and thinkingBubble.Parent then
			thinkingBubble:Destroy()
		end

		if replyText and replyText ~= "" then
			appendAiMessage("AI", replyText, false)
		else
			appendAiMessage("AI", tr("aiLocalFallback"), false)
		end

		aiBusy = false
	end)
end

qBtn1.MouseButton1Click:Connect(function()
	queryAiAssistant(tr("q1Prompt"))
end)

qBtn2.MouseButton1Click:Connect(function()
	queryAiAssistant(tr("q2Prompt"))
end)

qBtn3.MouseButton1Click:Connect(function()
	queryAiAssistant(tr("q3Prompt"))
end)

qClearBtn.MouseButton1Click:Connect(function()
	clearAiChat()
	appendAiMessage("AI", tr("aiWelcome"), false)
end)

aiSendBtn.MouseButton1Click:Connect(function()
	queryAiAssistant(aiInputBox.Text)
end)

aiInputBox.FocusLost:Connect(function(enterPressed)
	if enterPressed then
		queryAiAssistant(aiInputBox.Text)
	end
end)

local function playLoadingAnimation()
	loadingOverlay.Visible = true
	loadingOverlay.BackgroundTransparency = 0.02
	progressFill.Size = UDim2.new(0, 0, 1, 0)
	loadPercentLabel.Text = "0%"
	loadSubLabel.Text = tr("loadStep1")

	local t1 = TweenService:Create(progressFill, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.new(0.42, 0, 1, 0)
	})
	t1:Play()
	for i = 1, 42 do
		loadPercentLabel.Text = tostring(i) .. "%"
		task.wait(0.01)
	end

	loadSubLabel.Text = tr("loadStep2")
	local t2 = TweenService:Create(progressFill, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.new(0.82, 0, 1, 0)
	})
	t2:Play()
	for i = 43, 82 do
		loadPercentLabel.Text = tostring(i) .. "%"
		task.wait(0.01)
	end

	loadSubLabel.Text = tr("loadStep3")
	local t3 = TweenService:Create(progressFill, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.new(1, 0, 1, 0)
	})
	t3:Play()
	for i = 83, 100 do
		loadPercentLabel.Text = tostring(i) .. "%"
		task.wait(0.008)
	end

	local fadeOverlay = TweenService:Create(loadingOverlay, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundTransparency = 1
	})
	local fadeCard = TweenService:Create(loadCard, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundTransparency = 1
	})
	fadeOverlay:Play()
	fadeCard:Play()
	task.wait(0.32)
	loadingOverlay.Visible = false
	loadingOverlay:Destroy()
end

speedDownBtn.MouseButton1Click:Connect(function()
	flySpeed = math.max(15, flySpeed - 15)
	customWalkSpeed = math.max(16, customWalkSpeed - 6)
	flySpeedLabel.Text = string.format(tr("flySpeedLabel"), flySpeed)
	syncStateToTeleport()
end)

speedUpBtn.MouseButton1Click:Connect(function()
	flySpeed = math.min(300, flySpeed + 15)
	customWalkSpeed = math.min(120, customWalkSpeed + 8)
	flySpeedLabel.Text = string.format(tr("flySpeedLabel"), flySpeed)
	syncStateToTeleport()
end)

local cachedBossParts = {}
local cachedPrompts = {}
local cachedCharParts = {}
local eggEspObjects = {}

local function rebuildCharacterPartsCache(char)
	cachedCharParts = {}
	if not char then
		return
	end
	for _, child in ipairs(char:GetChildren()) do
		if child:IsA("BasePart") then
			table.insert(cachedCharParts, child)
		end
	end
end

if player.Character then
	rebuildCharacterPartsCache(player.Character)
end

local function isBossRelatedName(nameStr)
	local lower = string.lower(nameStr or "")
	local keywords = {
		"boss", "бос", "enemy", "guard", "monster", "mutant",
		"thief", "steal", "охорон", "ворог", "монстр"
	}
	for _, kw in ipairs(keywords) do
		if string.find(lower, kw, 1, true) then
			return true
		end
	end
	return false
end

local function isEggRelatedName(nameStr)
	local lower = string.lower(nameStr or "")
	local keywords = {
		"egg", "яйц", "nest", "loot", "prize", "reward"
	}
	for _, kw in ipairs(keywords) do
		if string.find(lower, kw, 1, true) then
			return true
		end
	end
	return false
end

local function clearEggEsp()
	for _, entry in ipairs(eggEspObjects) do
		if entry.highlight and entry.highlight.Parent then
			entry.highlight:Destroy()
		end
		if entry.tag and entry.tag.Parent then
			entry.tag:Destroy()
		end
	end
	eggEspObjects = {}
end

local function refreshEggEsp()
	clearEggEsp()
	if not eggEspEnabled then
		return
	end
	local myChar = player.Character
	local count = 0
	for _, desc in ipairs(workspace:GetDescendants()) do
		if count >= 25 then
			break
		end
		if desc:IsA("BasePart") and (not myChar or not desc:IsDescendantOf(myChar)) then
			if isEggRelatedName(desc.Name) then
				local hl = Instance.new("Highlight")
				hl.Name = "EggEspHighlight"
				hl.FillColor = Color3.fromRGB(255, 204, 64)
				hl.OutlineColor = Color3.fromRGB(255, 255, 255)
				hl.FillTransparency = 0.5
				hl.OutlineTransparency = 0
				hl.Adornee = desc
				safeSetParent(hl, desc)

				local bb = Instance.new("BillboardGui")
				bb.Name = "EggEspTag"
				bb.Size = UDim2.new(0, 120, 0, 26)
				bb.StudsOffset = Vector3.new(0, 2.2, 0)
				bb.AlwaysOnTop = true
				bb.Adornee = desc
				safeSetParent(bb, desc)

				local lbl = Instance.new("TextLabel")
				lbl.Name = "EggInfo"
				lbl.Size = UDim2.new(1, 0, 1, 0)
				lbl.BackgroundTransparency = 1
				lbl.Text = desc.Name
				lbl.TextColor3 = Color3.fromRGB(255, 232, 120)
				lbl.TextStrokeTransparency = 0.35
				lbl.TextSize = 10
				lbl.Font = Enum.Font.GothamBold
				safeSetParent(lbl, bb)

				table.insert(eggEspObjects, {
					part = desc,
					highlight = hl,
					tag = bb,
					label = lbl,
					baseName = desc.Name
				})
				count += 1
			end
		end
	end
end

local function refreshWorldCaches()
	if antiBossEnabled or autoStealEnabled then
		local newBossList = {}
		local myChar = player.Character
		for _, desc in ipairs(workspace:GetDescendants()) do
			if desc:IsA("BasePart") and (not myChar or not desc:IsDescendantOf(myChar)) then
				local parentModel = desc:FindFirstAncestorOfClass("Model")
				local isBossModel = false
				if parentModel and parentModel ~= workspace then
					if parentModel:FindFirstChildOfClass("Humanoid") ~= nil or isBossRelatedName(parentModel.Name) then
						isBossModel = true
					end
				end
				if isBossModel or isBossRelatedName(desc.Name) then
					table.insert(newBossList, desc)
				end
			end
		end
		cachedBossParts = newBossList
	else
		cachedBossParts = {}
	end

	if autoPickupEnabled or autoStealEnabled then
		local newPromptList = {}
		for _, desc in ipairs(workspace:GetDescendants()) do
			if desc:IsA("ProximityPrompt") then
				table.insert(newPromptList, desc)
			end
		end
		cachedPrompts = newPromptList
	else
		cachedPrompts = {}
	end

	if eggEspEnabled then
		refreshEggEsp()
	end
end

local function neutralizeNearbyBossParts(rootPos)
	if not rootPos or #cachedBossParts == 0 then
		return
	end
	for _, part in ipairs(cachedBossParts) do
		if part and part.Parent and part.CanTouch then
			if (part.Position - rootPos).Magnitude <= 45 then
				part.CanTouch = false
			end
		end
	end
end

local function triggerNearbyPrompts(rootPos)
	if not rootPos or #cachedPrompts == 0 then
		return
	end
	for _, prompt in ipairs(cachedPrompts) do
		if prompt and prompt.Parent and prompt.Enabled then
			local parentObj = prompt.Parent
			local pos = nil
			if parentObj:IsA("BasePart") then
				pos = parentObj.Position
			elseif parentObj:IsA("Model") and parentObj.PrimaryPart then
				pos = parentObj.PrimaryPart.Position
			end
			if pos and (pos - rootPos).Magnitude <= (prompt.MaxActivationDistance + 9) then
				pcall(function()
					fireproximityprompt(prompt)
				end)
			end
		end
	end
end

local espObjects = {}

local function clearEspForPlayer(plr)
	if espObjects[plr] then
		for _, obj in ipairs(espObjects[plr]) do
			if obj and obj.Parent then
				obj:Destroy()
			end
		end
		espObjects[plr] = nil
	end
end

local function clearAllEsp()
	for plr, _ in pairs(espObjects) do
		clearEspForPlayer(plr)
	end
end

local function applyEspToCharacter(plr, char)
	if not espEnabled or plr == player or not char then
		return
	end
	clearEspForPlayer(plr)

	local created = {}

	local hl = Instance.new("Highlight")
	hl.Name = "CheatEspHighlight"
	hl.FillColor = Color3.fromRGB(255, 65, 85)
	hl.OutlineColor = Color3.fromRGB(255, 235, 120)
	hl.FillTransparency = 0.55
	hl.OutlineTransparency = 0
	hl.Adornee = char
	safeSetParent(hl, char)
	table.insert(created, hl)

	local head = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
	if head then
		local bb = Instance.new("BillboardGui")
		bb.Name = "CheatEspTag"
		bb.Size = UDim2.new(0, 140, 0, 36)
		bb.StudsOffset = Vector3.new(0, 2.8, 0)
		bb.AlwaysOnTop = true
		bb.Adornee = head
		safeSetParent(bb, head)

		local lbl = Instance.new("TextLabel")
		lbl.Name = "Info"
		lbl.Size = UDim2.new(1, 0, 1, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = plr.DisplayName
		lbl.TextColor3 = Color3.fromRGB(255, 240, 140)
		lbl.TextStrokeTransparency = 0.3
		lbl.TextSize = 12
		lbl.Font = Enum.Font.GothamBold
		safeSetParent(lbl, bb)

		table.insert(created, bb)
	end

	espObjects[plr] = created
end

local function refreshAllEsp()
	clearAllEsp()
	if not espEnabled then
		return
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player and plr.Character then
			applyEspToCharacter(plr, plr.Character)
		end
	end
end

for _, plr in ipairs(Players:GetPlayers()) do
	if plr ~= player then
		plr.CharacterAdded:Connect(function(char)
			task.wait(0.2)
			if espEnabled then
				applyEspToCharacter(plr, char)
			end
		end)
	end
end

Players.PlayerAdded:Connect(function(plr)
	if plr ~= player then
		plr.CharacterAdded:Connect(function(char)
			task.wait(0.2)
			if espEnabled then
				applyEspToCharacter(plr, char)
			end
		end)
	end
end)

Players.PlayerRemoving:Connect(function(plr)
	clearEspForPlayer(plr)
end)

player.Idled:Connect(function()
	if antiAfkEnabled then
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end
end)

local flyBv = nil
local flyBg = nil

local function stopFly()
	if flyBv then
		flyBv:Destroy()
		flyBv = nil
	end
	if flyBg then
		flyBg:Destroy()
		flyBg = nil
	end
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.PlatformStand = false
	end
end

local function startFly()
	stopFly()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not root or not hum then
		return
	end

	hum.PlatformStand = true

	flyBv = Instance.new("BodyVelocity")
	flyBv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
	flyBv.Velocity = Vector3.zero
	safeSetParent(flyBv, root)

	flyBg = Instance.new("BodyGyro")
	flyBg.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
	flyBg.P = 9000
	flyBg.CFrame = root.CFrame
	safeSetParent(flyBg, root)
end

local function disableAllCheats()
	autoShowGuiEnabled = false
	autoPickupEnabled = false
	autoStealEnabled = false
	eggEspEnabled = false
	antiAfkEnabled = false
	speedJumpEnabled = false
	noclipEnabled = false
	aimbotEnabled = false
	espEnabled = false
	flyEnabled = false
	antiKbEnabled = false
	antiKillEnabled = false
	antiBossEnabled = false

	clearAllEsp()
	clearEggEsp()
	stopFly()
	cachedBossParts = {}
	cachedPrompts = {}

	for _, part in ipairs(cachedCharParts) do
		if part and part.Parent then
			part.CanCollide = true
		end
	end

	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = 16
		hum.JumpPower = 50
		hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
		hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
		hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
	end

	refreshAllTextsAndTheme()
	syncStateToTeleport()
	statusLabel.Text = tr("allOffDone")
	cheatStatusLabel.Text = tr("allOffDone")
end

autoGuiBtn.MouseButton1Click:Connect(function()
	autoShowGuiEnabled = not autoShowGuiEnabled
	setToggleVisual(autoGuiBtn, autoShowGuiEnabled)
	if autoShowGuiEnabled then
		showGuiNow()
	end
	syncStateToTeleport()
end)

autoPickupBtn.MouseButton1Click:Connect(function()
	autoPickupEnabled = not autoPickupEnabled
	setToggleVisual(autoPickupBtn, autoPickupEnabled)
	refreshWorldCaches()
	syncStateToTeleport()
end)

autoStealBtn.MouseButton1Click:Connect(function()
	autoStealEnabled = not autoStealEnabled
	setToggleVisual(autoStealBtn, autoStealEnabled)
	if autoStealEnabled then
		antiBossEnabled = true
		antiKbEnabled = true
		setToggleVisual(antiBossBtn, true)
		setToggleVisual(antiKbBtn, true)
	end
	refreshWorldCaches()
	syncStateToTeleport()
end)

eggEspBtn.MouseButton1Click:Connect(function()
	eggEspEnabled = not eggEspEnabled
	setToggleVisual(eggEspBtn, eggEspEnabled)
	if eggEspEnabled then
		refreshEggEsp()
	else
		clearEggEsp()
	end
	syncStateToTeleport()
end)

antiAfkBtn.MouseButton1Click:Connect(function()
	antiAfkEnabled = not antiAfkEnabled
	setToggleVisual(antiAfkBtn, antiAfkEnabled)
	syncStateToTeleport()
end)

speedJumpBtn.MouseButton1Click:Connect(function()
	speedJumpEnabled = not speedJumpEnabled
	setToggleVisual(speedJumpBtn, speedJumpEnabled)
	if not speedJumpEnabled then
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.WalkSpeed = 16
			hum.JumpPower = 50
		end
	end
	syncStateToTeleport()
end)

noclipBtn.MouseButton1Click:Connect(function()
	noclipEnabled = not noclipEnabled
	setToggleVisual(noclipBtn, noclipEnabled)
	rebuildCharacterPartsCache(player.Character)
	if not noclipEnabled then
		for _, part in ipairs(cachedCharParts) do
			if part and part.Parent then
				part.CanCollide = true
			end
		end
	end
	syncStateToTeleport()
end)

espBtn.MouseButton1Click:Connect(function()
	espEnabled = not espEnabled
	setToggleVisual(espBtn, espEnabled)
	refreshAllEsp()
	syncStateToTeleport()
end)

aimbotBtn.MouseButton1Click:Connect(function()
	aimbotEnabled = not aimbotEnabled
	setToggleVisual(aimbotBtn, aimbotEnabled)
	syncStateToTeleport()
end)

flyBtn.MouseButton1Click:Connect(function()
	flyEnabled = not flyEnabled
	setToggleVisual(flyBtn, flyEnabled)
	if flyEnabled then
		startFly()
	else
		stopFly()
	end
	syncStateToTeleport()
end)

antiKbBtn.MouseButton1Click:Connect(function()
	antiKbEnabled = not antiKbEnabled
	setToggleVisual(antiKbBtn, antiKbEnabled)
	syncStateToTeleport()
end)

antiKillBtn.MouseButton1Click:Connect(function()
	antiKillEnabled = not antiKillEnabled
	setToggleVisual(antiKillBtn, antiKillEnabled)
	syncStateToTeleport()
end)

antiBossBtn.MouseButton1Click:Connect(function()
	antiBossEnabled = not antiBossEnabled
	setToggleVisual(antiBossBtn, antiBossEnabled)
	refreshWorldCaches()
	syncStateToTeleport()
end)

resetBtn.MouseButton1Click:Connect(function()
	disableAllCheats()
end)

local function applyLanguage(newLang)
	if currentLang == newLang then
		return
	end
	currentLang = newLang
	refreshAllTextsAndTheme()
	syncStateToTeleport()
	if rebuildSaversList then
		rebuildSaversList()
	end
end

local function applyTheme(newTheme)
	if not themes[newTheme] then
		return
	end
	currentThemeKey = newTheme
	refreshAllTextsAndTheme()
	syncStateToTeleport()
end

ukLangBtn.MouseButton1Click:Connect(function() applyLanguage("uk") end)
enLangBtn.MouseButton1Click:Connect(function() applyLanguage("en") end)
blueThemeBtn.MouseButton1Click:Connect(function() applyTheme("blue") end)
redThemeBtn.MouseButton1Click:Connect(function() applyTheme("red") end)
emeraldThemeBtn.MouseButton1Click:Connect(function() applyTheme("emerald") end)
purpleThemeBtn.MouseButton1Click:Connect(function() applyTheme("purple") end)

player.CharacterAdded:Connect(function(newChar)
	task.wait(0.3)
	rebuildCharacterPartsCache(newChar)
	if autoShowGuiEnabled then
		showGuiNow()
	end
	if espEnabled then
		refreshAllEsp()
	end
	if flyEnabled then
		startFly()
	end
	if antiBossEnabled or autoPickupEnabled or autoStealEnabled or eggEspEnabled then
		refreshWorldCaches()
	end
end)

local function getClosestTargetHead()
	local bestHead = nil
	local bestDist = math.huge
	local viewportCenter = Vector2.new(camera.ViewportSize.X * 0.5, camera.ViewportSize.Y * 0.5)

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player and plr.Character then
			local hum = plr.Character:FindFirstChildOfClass("Humanoid")
			local head = plr.Character:FindFirstChild("Head")
			if hum and hum.Health > 0 and head then
				local screenPos, onScreen = camera:WorldToViewportPoint(head.Position)
				if onScreen then
					local dist = (Vector2.new(screenPos.X, screenPos.Y) - viewportCenter).Magnitude
					if dist < bestDist and dist < 320 then
						bestDist = dist
						bestHead = head
					end
				end
			end
		end
	end

	return bestHead
end

local function getPingMs()
	local ok, pingSec = pcall(function()
		return player:GetNetworkPing()
	end)
	if ok and type(pingSec) == "number" then
		return math.max(1, math.floor(pingSec * 1000))
	end
	return 0
end

local function getMaxSlots()
	if Players.MaxPlayers > 0 then
		return Players.MaxPlayers
	end
	return 9
end

local function updateStats()
	local pingMs = getPingMs()
	local count = #Players:GetPlayers()
	local maxPlr = getMaxSlots()
	local tag = (count == 1) and tr("onePlayer") or ((count == 0) and tr("zeroSlots") or "")
	pingPlayersLabel.Text = string.format(tr("pingPlayers"), pingMs, count, maxPlr, tag)
	serverInfoLabel.Text = "Place: " .. tostring(game.PlaceId) .. " | JobId: " .. (game.JobId ~= "" and game.JobId or "Studio")

	local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if espEnabled and myRoot then
		for plr, objs in pairs(espObjects) do
			local char = plr.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			for _, obj in ipairs(objs) do
				if obj:IsA("BillboardGui") then
					local info = obj:FindFirstChild("Info")
					if info and root then
						local dist = math.floor((root.Position - myRoot.Position).Magnitude)
						local hp = hum and math.floor(hum.Health) or 0
						info.Text = plr.DisplayName .. " [" .. tostring(hp) .. " HP | " .. tostring(dist) .. "m]"
					end
				end
			end
		end
	end

	if eggEspEnabled and myRoot then
		for _, entry in ipairs(eggEspObjects) do
			if entry.part and entry.part.Parent and entry.label then
				local dist = math.floor((entry.part.Position - myRoot.Position).Magnitude)
				entry.label.Text = entry.baseName .. " [" .. tostring(dist) .. "m]"
			end
		end
	end
end

local statsAccum = 0
local cacheAccum = 0
local promptAccum = 0

RunService.Heartbeat:Connect(function(dt)
	if not gui.Parent then
		return
	end

	statsAccum += dt
	if statsAccum >= 1 then
		statsAccum = 0
		updateStats()
	end

	if antiBossEnabled or autoPickupEnabled or autoStealEnabled or eggEspEnabled then
		cacheAccum += dt
		if cacheAccum >= 2.5 then
			cacheAccum = 0
			refreshWorldCaches()
		end
	end

	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")

	if noclipEnabled and #cachedCharParts > 0 then
		for _, part in ipairs(cachedCharParts) do
			if part and part.Parent and part.CanCollide then
				part.CanCollide = false
			end
		end
	end

	if speedJumpEnabled and hum then
		if hum.WalkSpeed ~= customWalkSpeed then
			hum.WalkSpeed = customWalkSpeed
		end
		hum.UseJumpPower = true
		if hum.JumpPower ~= customJumpPower then
			hum.JumpPower = customJumpPower
		end
	end

	if (autoPickupEnabled or autoStealEnabled) and root then
		promptAccum += dt
		if promptAccum >= 0.2 then
			promptAccum = 0
			triggerNearbyPrompts(root.Position)
		end
	end

	if (antiBossEnabled or autoStealEnabled) and root then
		neutralizeNearbyBossParts(root.Position)
		if hum and hum.MaxHealth > 0 and hum.Health < hum.MaxHealth then
			hum.Health = hum.MaxHealth
		end
		if not speedJumpEnabled and hum and hum.WalkSpeed < 22 then
			hum.WalkSpeed = 24
		end
		if not flyEnabled and root.AssemblyLinearVelocity.Magnitude > 90 then
			root.AssemblyLinearVelocity = Vector3.new(0, math.clamp(root.AssemblyLinearVelocity.Y, -55, 25), 0)
		end
	end

	if antiKbEnabled and root then
		for _, obj in ipairs(root:GetChildren()) do
			if obj:IsA("BodyVelocity") or obj:IsA("BodyThrust") or obj:IsA("LinearVelocity") or obj:IsA("VectorForce") then
				if not flyEnabled or obj ~= flyBv then
					obj:Destroy()
				end
			end
		end
		if not flyEnabled and root.AssemblyLinearVelocity.Magnitude > 85 then
			root.AssemblyLinearVelocity = Vector3.new(0, math.clamp(root.AssemblyLinearVelocity.Y, -60, 20), 0)
		end
		root.AssemblyAngularVelocity = Vector3.zero
	end

	if antiKillEnabled and hum then
		if hum.MaxHealth > 0 and hum.Health < hum.MaxHealth then
			hum.Health = hum.MaxHealth
		end
		hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
		hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
		hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
		if hum:GetState() == Enum.HumanoidStateType.Dead or hum:GetState() == Enum.HumanoidStateType.Ragdoll then
			hum:ChangeState(Enum.HumanoidStateType.Running)
		end
		if not flyEnabled then
			hum.PlatformStand = false
		end
	end
end)

RunService.RenderStepped:Connect(function()
	if not gui.Parent then
		return
	end

	if aimbotEnabled then
		local isTouch = UserInputService.TouchEnabled
		local isRmb = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
		if isTouch or isRmb then
			local targetHead = getClosestTargetHead()
			if targetHead then
				local goalCf = CFrame.new(camera.CFrame.Position, targetHead.Position)
				camera.CFrame = camera.CFrame:Lerp(goalCf, 0.35)
			end
		end
	end

	if flyEnabled then
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if root and hum and flyBv and flyBg then
			local moveVec = Vector3.zero
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then
				moveVec += camera.CFrame.LookVector
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then
				moveVec -= camera.CFrame.LookVector
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then
				moveVec -= camera.CFrame.RightVector
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then
				moveVec += camera.CFrame.RightVector
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
				moveVec += Vector3.new(0, 1, 0)
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
				moveVec -= Vector3.new(0, 1, 0)
			end

			if moveVec.Magnitude == 0 and hum.MoveDirection.Magnitude > 0 then
				local camForward = camera.CFrame.LookVector
				local camRight = camera.CFrame.RightVector
				local flatForward = Vector3.new(camForward.X, 0, camForward.Z)
				local flatRight = Vector3.new(camRight.X, 0, camRight.Z)
				if flatForward.Magnitude > 0 and flatRight.Magnitude > 0 then
					flatForward = flatForward.Unit
					flatRight = flatRight.Unit
					local forwardAmount = hum.MoveDirection:Dot(flatForward)
					local rightAmount = hum.MoveDirection:Dot(flatRight)
					moveVec = (camForward * forwardAmount) + (camRight * rightAmount)
				end
			end

			if moveVec.Magnitude > 0 then
				flyBv.Velocity = moveVec.Unit * flySpeed
			else
				flyBv.Velocity = Vector3.zero
			end
			flyBg.CFrame = camera.CFrame
		end
	end
end)

local function getRootPart(char)
	if not char then
		return nil
	end
	return char:FindFirstChild("HumanoidRootPart")
end

local function teleportToCFrame(targetCf)
	if not targetCf then
		return false
	end
	local char = player.Character
	local myRoot = getRootPart(char)
	if char and myRoot then
		if flyEnabled and flyBv then
			flyBv.Velocity = Vector3.zero
		end
		myRoot.AssemblyLinearVelocity = Vector3.zero
		myRoot.AssemblyAngularVelocity = Vector3.zero
		char:PivotTo(targetCf + Vector3.new(0, 3.5, 0))
		return true
	end
	return false
end

local function performDashForward()
	local char = player.Character
	local root = getRootPart(char)
	if not char or not root then
		statusLabel.Text = tr("charNotReady")
		return
	end
	local look = camera.CFrame.LookVector
	local flatLook = Vector3.new(look.X, 0, look.Z)
	if flatLook.Magnitude < 0.01 then
		flatLook = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
	end
	if flatLook.Magnitude > 0 then
		local dist = math.clamp(flySpeed * 0.25, 10, 45)
		local targetPos = root.Position + flatLook.Unit * dist + Vector3.new(0, 1.5, 0)
		char:PivotTo(CFrame.new(targetPos, targetPos + flatLook.Unit))
	end
end

dashBtn.MouseButton1Click:Connect(function()
	performDashForward()
end)

local saverListIds = { 1, 2, 3, 4, 5, 6, 7, 100 }

local function getFallbackSaverCFrame(index)
	local baseCf = CFrame.new(0, 8, 0)
	local spawnObj = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
	if spawnObj then
		baseCf = spawnObj.CFrame + Vector3.new(0, 4, 0)
	else
		local myRoot = getRootPart(player.Character)
		if myRoot then
			baseCf = CFrame.new(myRoot.Position.X, math.max(myRoot.Position.Y, 6), myRoot.Position.Z)
		end
	end

	local angle = (index / 100) * math.pi * 2
	local radius = 14 + ((index % 7) * 6)
	local offset = Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
	return baseCf + offset
end

local function findSaverObject(index)
	local namesToCheck = {
		"Saver" .. tostring(index),
		"Saver_" .. tostring(index),
		"Saver " .. tostring(index),
		"Сейвер" .. tostring(index),
		"Сейвер_" .. tostring(index),
		"Сейвер " .. tostring(index),
		"Zone" .. tostring(index),
		"Base" .. tostring(index),
		"Slot" .. tostring(index),
		tostring(index)
	}

	for _, name in ipairs(namesToCheck) do
		local found = workspace:FindFirstChild(name, true)
		if found then
			if found:IsA("BasePart") then
				return found.CFrame, true
			elseif found:IsA("Model") then
				if found.PrimaryPart then
					return found.PrimaryPart.CFrame, true
				end
				local part = found:FindFirstChildWhichIsA("BasePart", true)
				if part then
					return part.CFrame, true
				end
			end
		end
	end

	return getFallbackSaverCFrame(index), false
end

baseTpBtn.MouseButton1Click:Connect(function()
	local targetCf = findSaverObject(1)
	if teleportToCFrame(targetCf) then
		statusLabel.Text = string.format(tr("tpSaverDone"), "1")
	else
		statusLabel.Text = tr("charNotReady")
	end
end)

local function countOtherPlayersNear(cf, radius)
	if not cf then
		return 0
	end
	local nearCount = 0
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player then
			local root = getRootPart(plr.Character)
			if root and (root.Position - cf.Position).Magnitude <= radius then
				nearCount += 1
			end
		end
	end
	return nearCount
end

local function hopToNewServer()
	local payload = syncStateToTeleport()
	statusLabel.Text = tr("hoppingServer")

	local options = Instance.new("TeleportOptions")
	options:SetTeleportData({
		EggStealCheatState = payload
	})

	local ok = pcall(function()
		TeleportService:TeleportAsync(game.PlaceId, { player }, options)
	end)
	if not ok then
		local okFallback, errFallback = pcall(function()
			TeleportService:Teleport(game.PlaceId, player)
		end)
		if not okFallback then
			statusLabel.Text = tostring(errFallback)
		end
	end
end

function rebuildSaversList()
	for _, child in ipairs(saversScroll:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end

	local realFoundCount = 0
	local maxPlr = getMaxSlots()
	local currentCount = #Players:GetPlayers()
	local pingMs = getPingMs()

	for _, saverId in ipairs(saverListIds) do
		local cf, isRealObject = findSaverObject(saverId)
		if isRealObject then
			realFoundCount += 1
		end

		local nearOthers = countOtherPlayersNear(cf, 35)
		local isEmptyZone = (nearOthers == 0)

		local row = Instance.new("Frame")
		row.Name = "SaverRow_" .. tostring(saverId)
		row.Size = UDim2.new(1, 0, 0, 46)
		row.BackgroundColor3 = (saverId == 100) and Color3.fromRGB(48, 42, 68) or (isEmptyZone and Color3.fromRGB(32, 48, 44) or Color3.fromRGB(35, 40, 52))
		row.BorderSizePixel = 0
		safeSetParent(row, saversScroll)

		local rowCorner = Instance.new("UICorner")
		rowCorner.CornerRadius = UDim.new(0, 8)
		safeSetParent(rowCorner, row)

		local infoLbl = Instance.new("TextLabel")
		infoLbl.Name = "InfoLabel"
		infoLbl.Size = UDim2.new(0.68, -6, 1, -4)
		infoLbl.Position = UDim2.new(0, 8, 0, 2)
		infoLbl.BackgroundTransparency = 1
		infoLbl.TextColor3 = Color3.fromRGB(238, 243, 255)
		infoLbl.TextSize = 10
		infoLbl.Font = Enum.Font.GothamSemibold
		infoLbl.TextXAlignment = Enum.TextXAlignment.Left
		infoLbl.TextYAlignment = Enum.TextYAlignment.Center
		infoLbl.TextTruncate = Enum.TextTruncate.AtEnd

		local zoneStatus = isEmptyZone and tr("freeZone") or string.format(tr("nearOthers"), nearOthers)
		local modeTag = isRealObject and tr("mapObj") or tr("autoCoord")
		local line1 = string.format(tr("saverLine1"), tostring(saverId), modeTag, zoneStatus)
		local line2 = string.format(tr("saverLine2"), pingMs, currentCount, maxPlr)
		infoLbl.Text = line1 .. "\n" .. line2
		safeSetParent(infoLbl, row)

		local goBtn = Instance.new("TextButton")
		goBtn.Name = "TeleportSaverBtn_" .. tostring(saverId)
		goBtn.Size = UDim2.new(0.30, -4, 0, 32)
		goBtn.Position = UDim2.new(0.69, 0, 0.5, -16)
		goBtn.BackgroundColor3 = (saverId == 100) and Color3.fromRGB(165, 80, 215) or (isEmptyZone and Color3.fromRGB(45, 145, 95) or Color3.fromRGB(56, 108, 228))
		goBtn.BorderSizePixel = 0
		goBtn.Text = isEmptyZone and tr("tpFree") or tr("tpBtn")
		goBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		goBtn.TextSize = 10
		goBtn.Font = Enum.Font.GothamBold
		safeSetParent(goBtn, row)

		local goCorner = Instance.new("UICorner")
		goCorner.CornerRadius = UDim.new(0, 7)
		safeSetParent(goCorner, goBtn)

		goBtn.MouseButton1Click:Connect(function()
			local targetCf = findSaverObject(saverId)
			if teleportToCFrame(targetCf) then
				statusLabel.Text = string.format(tr("tpSaverDone"), tostring(saverId))
			else
				statusLabel.Text = tr("charNotReady")
			end
		end)
	end

	local hopRow = Instance.new("Frame")
	hopRow.Name = "ServerHopRow"
	hopRow.Size = UDim2.new(1, 0, 0, 46)
	hopRow.BackgroundColor3 = Color3.fromRGB(42, 35, 58)
	hopRow.BorderSizePixel = 0
	safeSetParent(hopRow, saversScroll)

	local hopCorner = Instance.new("UICorner")
	hopCorner.CornerRadius = UDim.new(0, 8)
	safeSetParent(hopCorner, hopRow)

	local hopLbl = Instance.new("TextLabel")
	hopLbl.Size = UDim2.new(0.68, -6, 1, -4)
	hopLbl.Position = UDim2.new(0, 8, 0, 2)
	hopLbl.BackgroundTransparency = 1
	hopLbl.Text = tr("hopLine1") .. "\n" .. string.format(tr("hopLine2"), currentCount, maxPlr)
	hopLbl.TextColor3 = Color3.fromRGB(215, 192, 255)
	hopLbl.TextSize = 10
	hopLbl.Font = Enum.Font.GothamSemibold
	hopLbl.TextXAlignment = Enum.TextXAlignment.Left
	hopLbl.TextYAlignment = Enum.TextYAlignment.Center
	safeSetParent(hopLbl, hopRow)

	local hopBtn = Instance.new("TextButton")
	hopBtn.Name = "ServerHopBtn"
	hopBtn.Size = UDim2.new(0.30, -4, 0, 32)
	hopBtn.Position = UDim2.new(0.69, 0, 0.5, -16)
	hopBtn.BackgroundColor3 = Color3.fromRGB(130, 85, 210)
	hopBtn.BorderSizePixel = 0
	hopBtn.Text = tr("hopBtn")
	hopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	hopBtn.TextSize = 10
	hopBtn.Font = Enum.Font.GothamBold
	safeSetParent(hopBtn, hopRow)

	local hopBtnCorner = Instance.new("UICorner")
	hopBtnCorner.CornerRadius = UDim.new(0, 7)
	safeSetParent(hopBtnCorner, hopBtn)

	hopBtn.MouseButton1Click:Connect(function()
		hopToNewServer()
	end)

	task.wait()
	saversScroll.CanvasSize = UDim2.new(0, 0, 0, scrollLayout.AbsoluteContentSize.Y + 12)
	updateStats()
	statusLabel.Text = string.format(tr("saversLoaded"), realFoundCount)
end

local function teleportToEmptySaverOrServer(labelText)
	for _, saverId in ipairs(saverListIds) do
		local cf = findSaverObject(saverId)
		if cf and countOtherPlayersNear(cf, 35) == 0 then
			if teleportToCFrame(cf) then
				statusLabel.Text = labelText .. " -> " .. tostring(saverId)
				return
			end
		end
	end

	hopToNewServer()
end

tpPlayerBtn.MouseButton1Click:Connect(function()
	local myRoot = getRootPart(player.Character)
	if not myRoot then
		statusLabel.Text = tr("charNotReady")
		return
	end
	local closestRoot = nil
	local closestDist = math.huge
	local closestName = nil
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player and plr.Character then
			local otherRoot = getRootPart(plr.Character)
			if otherRoot then
				local d = (otherRoot.Position - myRoot.Position).Magnitude
				if d < closestDist then
					closestDist = d
					closestRoot = otherRoot
					closestName = plr.DisplayName
				end
			end
		end
	end
	if closestRoot then
		teleportToCFrame(closestRoot.CFrame * CFrame.new(0, 0, -4))
		statusLabel.Text = string.format(tr("tpToPlayer"), tostring(closestName))
	else
		statusLabel.Text = tr("noOtherPlayers")
	end
end)

escapeBtn.MouseButton1Click:Connect(function()
	antiBossEnabled = true
	antiKbEnabled = true
	antiKillEnabled = true
	setToggleVisual(antiBossBtn, true)
	setToggleVisual(antiKbBtn, true)
	setToggleVisual(antiKillBtn, true)
	refreshWorldCaches()
	syncStateToTeleport()
	teleportToEmptySaverOrServer(tr("escape"))
end)

zeroNineBtn.MouseButton1Click:Connect(function()
	teleportToEmptySaverOrServer(tr("zeroNine"))
end)

refreshBtn.MouseButton1Click:Connect(function()
	rebuildSaversList()
end)

TeleportService.TeleportInitFailed:Connect(function(plr, teleportResult)
	if plr == player then
		statusLabel.Text = tostring(teleportResult.Name)
	end
end)

local function toggleMenuByKey()
	if not gui.Parent then
		return
	end
	if reopenBtn.Visible then
		reopenBtn.Visible = false
		mainFrame.Visible = true
	else
		mainFrame.Visible = not mainFrame.Visible
	end
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end
	if input.KeyCode == Enum.KeyCode.E then
		toggleMenuByKey()
	elseif input.KeyCode == Enum.KeyCode.T then
		performDashForward()
	end
end)

minBtn.MouseButton1Click:Connect(function()
	mainFrame.Visible = false
	reopenBtn.Visible = true
end)

reopenBtn.MouseButton1Click:Connect(function()
	reopenBtn.Visible = false
	mainFrame.Visible = true
end)

closeBtn.MouseButton1Click:Connect(function()
	disableAllCheats()
	gui:Destroy()
	reopenGui:Destroy()
end)

local dragging = false
local dragInput = nil
local dragStart = nil
local startPos = nil

topBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = mainFrame.Position

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

topBar.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		local delta = input.Position - dragStart
		mainFrame.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)

Players.PlayerAdded:Connect(rebuildSaversList)
Players.PlayerRemoving:Connect(rebuildSaversList)

refreshAllTextsAndTheme()
appendAiMessage("AI", tr("aiWelcome"), false)
rebuildSaversList()
statusLabel.Text = tr("statusReady")
task.spawn(playLoadingAnimation)
