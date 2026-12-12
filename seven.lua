local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")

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
	flySpeed = 36,
	walkSpeed = 22,
	jumpPower = 56,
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
		title = "NEXUS SAFE GUI [E]",
		reopen = "ВІДКРИТИ МЕНЮ [E]",
		loadingTitle = "ЗАВАНТАЖЕННЯ БЕЗПЕЧНОГО GUI...",
		loadStep1 = "Перевірка анти-кік захисту та анімацій...",
		loadStep2 = "Підготовка сейверів, інструментів та ШІ...",
		loadStep3 = "Готово! Усі модулі ВИМК",
		tabSavers = "СЕЙВ",
		tabCheats = "ЧИТИ",
		tabMove = "РУХ",
		tabAi = "ШІ",
		tabTools = "ТУЛЗ",
		tabInfo = "ІНФО",
		tabSettings = "НАЛ",
		pingPlayers = "Пінг: %d ms | Гравців: %d/%d%s",
		onePlayer = " [1 ГРАВЕЦЬ]",
		zeroSlots = " [0/9]",
		refresh = "ОНОВИТИ",
		zeroNine = "ДЕ 0/9",
		tpPlayer = "ДО ГРАВЦЯ",
		escape = "ВТЕЧА!",
		statusReady = "Статус: Safe Mode активний (без кіку)",
		cheatInfo = "Описи модулів • Клавіша E: меню • Усі модулі стартують ВИМК",
		autoGuiTitle = "АВТО-ГУІ ПРИ ПЕРЕЗАХОДІ",
		autoGuiDesc = "Опис: автоматично показує меню після зміни персонажа або перезаходу.",
		autoPickupTitle = "АВТО-ПІДБІР (Safe Prompt)",
		autoPickupDesc = "Опис: м'яко активує сусідні ProximityPrompt раз на 0.35с без спаму та просідання FPS.",
		autoStealTitle = "АВТО-КРАДІЖКА (Safe Steal)",
		autoStealDesc = "Опис: допомагає швидко підбирати цільові підказки поруч у безпечному темпі без різких стрибків.",
		eggEspTitle = "ЕСП ЯЄЦЬ / ЦІЛЕЙ (Egg ESP)",
		eggEspDesc = "Опис: підсвічує об'єкти з яєцями/лутом і показує відстань у метрах без зміни властивостей світу.",
		antiAfkTitle = "АНТИ-АФК (Anti-AFK)",
		antiAfkDesc = "Опис: запобігає серверному виходу за бездіяльність при тривалому очікуванні.",
		aimbotTitle = "АЇМБОТ (Soft Aim)",
		aimbotDesc = "Опис: плавно підводить камеру до найближчого гравця в центрі екрана (ПКМ або тач).",
		espTitle = "ЕСП (ESP Box + Нік)",
		espDesc = "Опис: показує гравців крізь стіни, їхнє HP та дистанцію; радимо вимикати на слабких ПК.",
		antiKbTitle = "СТАБІЛІЗАЦІЯ (Soft Anti-KB)",
		antiKbDesc = "Опис: м'яко пригашує надмірну швидкість від відкидання, не втручаючись у фізику сервера.",
		antiKillTitle = "ЗАХИСТ ВІД ВТЕЧІ (Safe Guard)",
		antiKillDesc = "Опис: якщо HP падає нижче 45%, плавно веде персонажа до найближчого вільного сейвера 0/9.",
		antiBossTitle = "УНИКНЕННЯ БОСІВ (Safe Avoid)",
		antiBossDesc = "Опис: відводить персонажа в безпечний бік, коли бос або ворог наближається ближче 16 студів.",
		flyTitle = "ПЛАВНИЙ ФЛАЙ (Safe Fly)",
		flyDesc = "Опис: політ у напрямку камери (WASD/джойстик + Space/Ctrl) на безпечній швидкості.",
		noclipTitle = "НОУКЛІП (Noclip)",
		noclipDesc = "Опис: вимикає колізії частин вашого персонажа для проходження крізь стіни.",
		speedJumpTitle = "БЕЗПЕЧНИЙ БІГ + СТРИБОК",
		speedJumpDesc = "Опис: помірне прискорення бігу (16-26) та стрибка (50-62), щоб уникати тригерів античіту.",
		flySpeedLabel = "Швидкість руху: %d",
		dashBtnTitle = "ПЛАВНИЙ РИВОК [T] (Safe Dash)",
		dashBtnDesc = "Опис: коротке плавне зміщення вперед по погляду камери без миттєвого телепорт-кіку.",
		dashBtnText = "РИВОК [T]",
		baseTpTitle = "ПЛАВНИЙ ПЕРЕХІД НА СЕЙВЕР 1",
		baseTpDesc = "Опис: плавно переміщує персонажа до зони Сейвера 1 або стартової позиції.",
		baseTpText = "ДО СЕЙВЕРА 1",
		aiTitle = "ШІ-АСИСТЕНТ (Питання та підказки)",
		aiHint = "Safe Mode • Запитайте про сейвери, FPS, описи або налаштування",
		aiPlaceholder = "Напишіть ваше запитання...",
		aiSend = "ЗАПИТАТИ",
		aiClear = "ОЧИСТИТИ",
		aiThinking = "ШІ думає над відповіддю...",
		aiWelcome = "Привіт! Увімкнено Safe Mode з анімаціями, розділом «ТУЛЗ» та «ІНФО». Натисніть швидку кнопку або запитайте.",
		aiEmptyPrompt = "Спочатку введіть запитання у поле вище.",
		aiLocalFallback = "Прямий HTTP-запит зараз недоступний:\n• У Safe Mode телепорти замінено на плавний рух, щоб уникнути кіку.\n• Тримайте швидкість у межах 22-40.\n• Натисніть «ДЕ 0/9» для переходу у вільну зону.",
		q1Label = "ЧОМУ КІКАЛО?",
		q1Prompt = "Чому в Roblox викидає з гри при телепорті або великій швидкості і як це виправлено?",
		q2Label = "ДЕ 0/9?",
		q2Prompt = "Як безпечно дістатися до вільного сейвера 0/9 без кіку?",
		q3Label = "МЕНШЕ ЛАГІВ",
		q3Prompt = "Які модулі найкраще тримати увімкненими для стабільного FPS?",
		toolsHeaderTitle = "ШВИДКІ ІНСТРУМЕНТИ ТА ДІАГНОСТИКА",
		toolsHeaderDesc = "Корисні утиліти для камери, плавного ривка та перевірки стану.",
		camFixTitle = "ВІДНОВИТИ КАМЕРУ (Camera Fix)",
		camFixDesc = "Опис: повертає камеру до персонажа у режим Custom, якщо вона заблокувалась.",
		camFixBtn = "ФІКС КАМЕРИ",
		safeDashToolTitle = "БЕЗПЕЧНИЙ РИВОК-ТЕСТ",
		safeDashToolDesc = "Опис: виконує короткий плавний ривок уперед і перевіряє готовність персонажа.",
		safeDashToolBtn = "ТЕСТ РИВКА",
		diagReportTitle = "ЗВІТ СТАНУ У ШІ-ЧАТ",
		diagReportDesc = "Опис: виводить у вкладку «ШІ» короткий звіт про пінг, гравців та активні модулі.",
		diagReportBtn = "ЗВІТ",
		infoHeaderTitle = "ДОВІДНИК ТА КЕРУВАННЯ NEXUS SAFE GUI",
		infoHeaderDesc = "Короткі правила безпечної гри, гарячі клавіші та огляд модулів.",
		infoHotkeysTitle = "ГАРЯЧІ КЛАВІШІ ТА КЕРУВАННЯ",
		infoHotkeysBody = "• [E] — відкрити або згорнути головне вікно меню.\n• [T] — виконати короткий плавний ривок уперед за камерою.\n• Перетягування за верхню панель — переміщення вікна по екрану.\n• Кнопка [_] — компактне згортання, [×] — приховання з кнопкою повернення.",
		infoSafeModeTitle = "ЧОМУ УВІМКНЕНО SAFE MODE (ANTI-KICK)",
		infoSafeModeBody = "• Замість миттєвого телепорту використовується плавний Tween-рух.\n• Швидкість руху та стрибка обмежено помірними значеннями.\n• Скрипт не змінює CanTouch на частинах мапи та не ламає стани персонажа.",
		infoTipsTitle = "ПОРАДИ ДЛЯ EGG STEAL ТА ВИСОКОГО FPS",
		infoTipsBody = "• Для пошуку вільної бази натисніть «ДЕ 0/9» або «ВТЕЧА!» на вкладці СЕЙВ.\n• Увімкніть «ЗАХИСТ ВІД ВТЕЧІ» та «УНИКНЕННЯ БОСІВ» перед виходом у небезпечну зону.\n• Вимикайте ESP, коли не шукаєте цілі, щоб зберегти плавний FPS.",
		footer = "E — меню • T — ривок • 7 розділів • Safe Mode активний",
		on = "УВІМК",
		off = "ВИМК",
		langCardTitle = "МОВА ІНТЕРФЕЙСУ / LANGUAGE",
		langCardDesc = "Перемикання мови меню між українською та англійською",
		themeCardTitle = "КОЛІР ГУІ / GUI COLOR",
		themeCardDesc = "Оберіть акцентний колір вікна та рамок",
		resetCardTitle = "ВИМКНУТИ ВСІ МОДУЛІ",
		resetCardDesc = "Миттєво вимикає всі активні функції",
		resetBtn = "ВИМК ВСІ",
		saverLine1 = "Сейвер %s (%s) • %s",
		saverLine2 = "Пінг: %d ms | Гравців: %d/%d",
		mapObj = "Об'єкт мапи",
		autoCoord = "Авто-координата",
		freeZone = "0 інших (вільно)",
		nearOthers = "Інших поруч: %d",
		tpFree = "ЙТИ (0/9)",
		tpBtn = "ЙТИ",
		hopLine1 = "Інший сервер • Перехід на новий сервер",
		hopLine2 = "Зараз на сервері: %d/%d",
		hopBtn = "ЗМІНИТИ",
		saversLoaded = "Статус: сейвери 1-7 + 100 готові (на мапі: %d)",
		charNotReady = "Статус: персонаж не готовий",
		tpSaverDone = "Статус: плавний рух до Сейвера %s",
		noOtherPlayers = "Статус: інших гравців немає",
		tpToPlayer = "Статус: плавний рух до %s",
		hoppingServer = "Статус: перехід на інший сервер...",
		allOffDone = "Статус: усі модулі вимкнено",
		camFixedStatus = "Статус: камеру відновлено (Custom)",
		diagSentStatus = "Статус: звіт надіслано у вкладку ШІ"
	},
	en = {
		title = "NEXUS SAFE GUI [E]",
		reopen = "OPEN MENU [E]",
		loadingTitle = "LOADING SAFE GUI...",
		loadStep1 = "Checking anti-kick protection & animations...",
		loadStep2 = "Preparing savers, tools & AI...",
		loadStep3 = "Ready! All modules start OFF",
		tabSavers = "SAVERS",
		tabCheats = "CHEATS",
		tabMove = "MOVE",
		tabAi = "AI",
		tabTools = "TOOLS",
		tabInfo = "INFO",
		tabSettings = "SET",
		pingPlayers = "Ping: %d ms | Players: %d/%d%s",
		onePlayer = " [1 PLAYER]",
		zeroSlots = " [0/9]",
		refresh = "REFRESH",
		zeroNine = "FIND 0/9",
		tpPlayer = "TO PLAYER",
		escape = "ESCAPE!",
		statusReady = "Status: Safe Mode active (anti-kick)",
		cheatInfo = "Module descriptions • Key E: menu • All start OFF",
		autoGuiTitle = "AUTO-GUI ON REJOIN",
		autoGuiDesc = "Desc: automatically shows the menu after character spawn or rejoin.",
		autoPickupTitle = "AUTO-PICKUP (Safe Prompt)",
		autoPickupDesc = "Desc: smoothly triggers nearby ProximityPrompts every 0.35s with low FPS load.",
		autoStealTitle = "AUTO EGG STEAL (Safe)",
		autoStealDesc = "Desc: grabs nearby target prompts at a safe pace without abrupt jumps.",
		eggEspTitle = "EGG & LOOT ESP",
		eggEspDesc = "Desc: highlights egg/loot objects and distance in meters without altering map parts.",
		antiAfkTitle = "ANTI-AFK",
		antiAfkDesc = "Desc: prevents idle disconnects during long sessions.",
		aimbotTitle = "AIMBOT (Soft Aim)",
		aimbotDesc = "Desc: smoothly guides camera toward nearest player near screen center (RMB/touch).",
		espTitle = "ESP (Highlight + Tag)",
		espDesc = "Desc: shows players through walls with HP and distance; disable if FPS drops.",
		antiKbTitle = "STABILIZER (Soft Anti-KB)",
		antiKbDesc = "Desc: gently dampens excessive knockback velocity without server physics conflicts.",
		antiKillTitle = "LOW-HP ESCAPE GUARD",
		antiKillDesc = "Desc: moves smoothly toward a free 0/9 saver when HP drops below 45%.",
		antiBossTitle = "BOSS AVOIDANCE (Safe)",
		antiBossDesc = "Desc: steps smoothly away when a boss or enemy gets within 16 studs.",
		flyTitle = "SMOOTH FLY (Safe Fly)",
		flyDesc = "Desc: camera-relative flight (WASD/stick + Space/Ctrl) at safe speed.",
		noclipTitle = "NOCLIP",
		noclipDesc = "Desc: disables collisions on your character parts to pass through walls.",
		speedJumpTitle = "SAFE SPEED + JUMP",
		speedJumpDesc = "Desc: moderate walk (16-26) and jump (50-62) boost to avoid anti-cheat triggers.",
		flySpeedLabel = "Move Speed: %d",
		dashBtnTitle = "SMOOTH DASH [T] (Safe Dash)",
		dashBtnDesc = "Desc: short smooth forward glide along camera look without teleport kicks.",
		dashBtnText = "DASH [T]",
		baseTpTitle = "SMOOTH MOVE TO SAVER 1",
		baseTpDesc = "Desc: glides smoothly toward Saver 1 zone or fallback spawn.",
		baseTpText = "TO SAVER 1",
		aiTitle = "AI ASSISTANT (Questions & Help)",
		aiHint = "Safe Mode • Ask about savers, FPS, descriptions, or settings",
		aiPlaceholder = "Type your question...",
		aiSend = "ASK AI",
		aiClear = "CLEAR",
		aiThinking = "AI is generating an answer...",
		aiWelcome = "Hi! Safe Mode with animations, «TOOLS» tab, and «INFO» tab is active. Tap a quick button or ask.",
		aiEmptyPrompt = "Please enter a question in the box above first.",
		aiLocalFallback = "Direct client HTTP is unavailable right now:\n• Teleports were replaced with smooth movement in Safe Mode.\n• Keep movement speed between 22 and 40.\n• Tap «FIND 0/9» to move to a free zone.",
		q1Label = "WHY KICKED?",
		q1Prompt = "Why does Roblox kick on instant teleports or high speed and how is it fixed?",
		q2Label = "FIND 0/9?",
		q2Prompt = "How do I safely reach a free 0/9 saver without getting kicked?",
		q3Label = "LESS LAG",
		q3Prompt = "Which modules are best to keep on for stable FPS?",
		toolsHeaderTitle = "QUICK TOOLS & DIAGNOSTICS",
		toolsHeaderDesc = "Helpful utilities for camera recovery, smooth dash test, and status report.",
		camFixTitle = "RESTORE CAMERA (Camera Fix)",
		camFixDesc = "Desc: resets camera subject and type back to Custom if it gets stuck.",
		camFixBtn = "FIX CAMERA",
		safeDashToolTitle = "SAFE DASH TEST",
		safeDashToolDesc = "Desc: runs a short smooth forward dash and checks character readiness.",
		safeDashToolBtn = "TEST DASH",
		diagReportTitle = "SEND STATUS TO AI TAB",
		diagReportDesc = "Desc: posts a quick snapshot of ping, players, and active toggles to AI chat.",
		diagReportBtn = "REPORT",
		infoHeaderTitle = "NEXUS SAFE GUI GUIDE & CONTROLS",
		infoHeaderDesc = "Safe gameplay notes, hotkeys, and module overview.",
		infoHotkeysTitle = "HOTKEYS & WINDOW CONTROLS",
		infoHotkeysBody = "• [E] — toggle or restore the main GUI window.\n• [T] — perform a short smooth dash along your camera direction.\n• Drag the top bar to move the window anywhere.\n• Use [_] to collapse and [×] to hide with quick reopen button.",
		infoSafeModeTitle = "WHY SAFE MODE (ANTI-KICK) IS ENABLED",
		infoSafeModeBody = "• Uses smooth Tween movement instead of instant long-range teleports.\n• Keeps walk speed and jump power within moderate ranges.\n• Avoids mutating CanTouch on map parts or breaking humanoid states.",
		infoTipsTitle = "TIPS FOR EGG STEAL & HIGH FPS",
		infoTipsBody = "• Tap «FIND 0/9» or «ESCAPE!» in SAVERS to find an empty zone.\n• Enable «LOW-HP ESCAPE GUARD» and «BOSS AVOIDANCE» in risky areas.\n• Turn off ESP when not needed to keep frame rate smooth.",
		footer = "E — menu • T — dash • 7 tabs • Safe Mode active",
		on = "ON",
		off = "OFF",
		langCardTitle = "GUI LANGUAGE / МОВА",
		langCardDesc = "Switch interface language between Ukrainian and English",
		themeCardTitle = "GUI COLOR / КОЛІР",
		themeCardDesc = "Choose accent color for header, tabs, and borders",
		resetCardTitle = "TURN OFF ALL MODULES",
		resetCardDesc = "Immediately disables every active feature",
		resetBtn = "ALL OFF",
		saverLine1 = "Saver %s (%s) • %s",
		saverLine2 = "Ping: %d ms | Players: %d/%d",
		mapObj = "Map object",
		autoCoord = "Auto coord",
		freeZone = "0 others (free)",
		nearOthers = "Nearby: %d",
		tpFree = "GO (0/9)",
		tpBtn = "GO",
		hopLine1 = "Other server • Hop to a new server",
		hopLine2 = "Current players: %d/%d",
		hopBtn = "HOP",
		saversLoaded = "Status: savers 1-7 + 100 ready (on map: %d)",
		charNotReady = "Status: character is not ready",
		tpSaverDone = "Status: moving smoothly to Saver %s",
		noOtherPlayers = "Status: no other players found",
		tpToPlayer = "Status: moving smoothly to %s",
		hoppingServer = "Status: hopping to another server...",
		allOffDone = "Status: all modules turned OFF",
		camFixedStatus = "Status: camera reset to Custom",
		diagSentStatus = "Status: status report sent to AI tab"
	}
}

local currentLang = (savedConfig.lang == "en") and "en" or "uk"
local currentThemeKey = themes[savedConfig.theme] and savedConfig.theme or "blue"

local function tr(key)
	local dict = i18n[currentLang] or i18n.uk
	return dict[key] or i18n.uk[key] or key
end

local function animateButtonPress(btn)
	if not btn or not btn:IsA("GuiObject") then
		return
	end
	local origSize = btn.Size
	local shrinkSize = UDim2.new(origSize.X.Scale, origSize.X.Offset * 0.96, origSize.Y.Scale, origSize.Y.Offset * 0.94)
	local tDown = TweenService:Create(btn, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = shrinkSize })
	local tUp = TweenService:Create(btn, TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = origSize })
	tDown:Play()
	tDown.Completed:Connect(function()
		tUp:Play()
	end)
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
mainFrame.Size = UDim2.new(0, 382, 0, 580)
mainFrame.Position = UDim2.new(0.5, -191, 0.5, -290)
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
tabsBar.Size = UDim2.new(1, -16, 0, 34)
tabsBar.Position = UDim2.new(0, 8, 0, 50)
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

local saversTabBtn = makeTabBtn(0, 2, 0.16, -2)
local cheatsTabBtn = makeTabBtn(0.16, 1, 0.15, -2)
local moveTabBtn = makeTabBtn(0.31, 1, 0.13, -2)
local aiTabBtn = makeTabBtn(0.44, 1, 0.11, -2)
local toolsTabBtn = makeTabBtn(0.55, 1, 0.15, -2)
local infoTabBtn = makeTabBtn(0.70, 1, 0.14, -2)
local settingsTabBtn = makeTabBtn(0.84, 1, 0.16, -3)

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

local toolsPage = Instance.new("Frame")
toolsPage.Name = "ToolsPage"
toolsPage.Size = UDim2.new(1, -20, 1, -118)
toolsPage.Position = UDim2.new(0, 10, 0, 90)
toolsPage.BackgroundTransparency = 1
toolsPage.ClipsDescendants = true
toolsPage.Visible = false
safeSetParent(toolsPage, mainFrame)

local infoPage = Instance.new("Frame")
infoPage.Name = "InfoPage"
infoPage.Size = UDim2.new(1, -20, 1, -118)
infoPage.Position = UDim2.new(0, 10, 0, 90)
infoPage.BackgroundTransparency = 1
infoPage.ClipsDescendants = true
infoPage.Visible = false
safeSetParent(infoPage, mainFrame)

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

local function animatePageEntrance(pageFrame)
	if not pageFrame then
		return
	end
	pageFrame.Position = UDim2.new(0, 10, 0, 98)
	local tw = TweenService:Create(
		pageFrame,
		TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Position = UDim2.new(0, 10, 0, 90) }
	)
	tw:Play()
end

local function refreshTabsVisual(animateSelected)
	local th = themes[currentThemeKey] or themes.blue
	saversPage.Visible = (activeTabName == "savers")
	cheatsPage.Visible = (activeTabName == "cheats")
	movePage.Visible = (activeTabName == "move")
	aiPage.Visible = (activeTabName == "ai")
	toolsPage.Visible = (activeTabName == "tools")
	infoPage.Visible = (activeTabName == "info")
	settingsPage.Visible = (activeTabName == "settings")

	local allTabs = {
		{ btn = saversTabBtn, key = "savers", page = saversPage },
		{ btn = cheatsTabBtn, key = "cheats", page = cheatsPage },
		{ btn = moveTabBtn, key = "move", page = movePage },
		{ btn = aiTabBtn, key = "ai", page = aiPage },
		{ btn = toolsTabBtn, key = "tools", page = toolsPage },
		{ btn = infoTabBtn, key = "info", page = infoPage },
		{ btn = settingsTabBtn, key = "settings", page = settingsPage }
	}

	for _, item in ipairs(allTabs) do
		local isSel = (item.key == activeTabName)
		local targetColor = isSel and th.activeTab or Color3.fromRGB(32, 37, 49)
		TweenService:Create(
			item.btn,
			TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ BackgroundColor3 = targetColor }
		):Play()
		item.btn.TextColor3 = isSel and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(195, 206, 230)
		if isSel and animateSelected then
			animatePageEntrance(item.page)
		end
	end
end

local function selectTab(activeName)
	activeTabName = activeName
	refreshTabsVisual(true)
end

saversTabBtn.MouseButton1Click:Connect(function() animateButtonPress(saversTabBtn); selectTab("savers") end)
cheatsTabBtn.MouseButton1Click:Connect(function() animateButtonPress(cheatsTabBtn); selectTab("cheats") end)
moveTabBtn.MouseButton1Click:Connect(function() animateButtonPress(moveTabBtn); selectTab("move") end)
aiTabBtn.MouseButton1Click:Connect(function() animateButtonPress(aiTabBtn); selectTab("ai") end)
toolsTabBtn.MouseButton1Click:Connect(function() animateButtonPress(toolsTabBtn); selectTab("tools") end)
infoTabBtn.MouseButton1Click:Connect(function() animateButtonPress(infoTabBtn); selectTab("info") end)
settingsTabBtn.MouseButton1Click:Connect(function() animateButtonPress(settingsTabBtn); selectTab("settings") end)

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
cheatsLayout.Padding = UDim.new(0, 7)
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
moveLayout.Padding = UDim.new(0, 7)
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

local toolsScroll = Instance.new("ScrollingFrame")
toolsScroll.Size = UDim2.new(1, 0, 1, 0)
toolsScroll.Position = UDim2.new(0, 0, 0, 0)
toolsScroll.BackgroundTransparency = 1
toolsScroll.BorderSizePixel = 0
toolsScroll.ScrollBarThickness = 4
toolsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
safeSetParent(toolsScroll, toolsPage)

local toolsLayout = Instance.new("UIListLayout")
toolsLayout.Padding = UDim.new(0, 8)
safeSetParent(toolsLayout, toolsScroll)

local function createToolActionCard(heightPx)
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, -6, 0, heightPx)
	card.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
	card.BorderSizePixel = 0
	safeSetParent(card, toolsScroll)

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	safeSetParent(corner, card)

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(48, 57, 78)
	stroke.Thickness = 1
	safeSetParent(stroke, card)

	local tLbl = Instance.new("TextLabel")
	tLbl.Size = UDim2.new(0.67, -8, 0, 20)
	tLbl.Position = UDim2.new(0, 10, 0, 6)
	tLbl.BackgroundTransparency = 1
	tLbl.Text = ""
	tLbl.TextColor3 = Color3.fromRGB(242, 246, 255)
	tLbl.TextSize = 11
	tLbl.Font = Enum.Font.GothamBold
	tLbl.TextXAlignment = Enum.TextXAlignment.Left
	safeSetParent(tLbl, card)

	local dLbl = Instance.new("TextLabel")
	dLbl.Size = UDim2.new(0.67, -8, 0, 40)
	dLbl.Position = UDim2.new(0, 10, 0, 27)
	dLbl.BackgroundTransparency = 1
	dLbl.Text = ""
	dLbl.TextColor3 = Color3.fromRGB(168, 182, 210)
	dLbl.TextSize = 10
	dLbl.Font = Enum.Font.Gotham
	dLbl.TextXAlignment = Enum.TextXAlignment.Left
	dLbl.TextYAlignment = Enum.TextYAlignment.Top
	dLbl.TextWrapped = true
	safeSetParent(dLbl, card)

	local actBtn = Instance.new("TextButton")
	actBtn.Size = UDim2.new(0.29, -4, 0, 34)
	actBtn.Position = UDim2.new(0.70, 0, 0.5, -17)
	actBtn.BackgroundColor3 = Color3.fromRGB(56, 108, 228)
	actBtn.BorderSizePixel = 0
	actBtn.Text = ""
	actBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	actBtn.TextSize = 9
	actBtn.Font = Enum.Font.GothamBold
	safeSetParent(actBtn, card)

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 8)
	safeSetParent(btnCorner, actBtn)

	return tLbl, dLbl, actBtn
end

local toolsHeadTitle, toolsHeadDesc, toolsHeadDummyBtn = createToolActionCard(56)
toolsHeadTitle.Parent.Size = UDim2.new(1, -6, 0, 56)
if toolsHeadDummyBtn then
	toolsHeadDummyBtn:Destroy()
end
toolsHeadTitle.Size = UDim2.new(1, -18, 0, 20)
toolsHeadDesc.Size = UDim2.new(1, -18, 0, 20)

local camFixTitle, camFixDesc, camFixBtn = createToolActionCard(74)
local safeDashToolTitle, safeDashToolDesc, safeDashToolBtn = createToolActionCard(74)
local diagReportTitle, diagReportDesc, diagReportBtn = createToolActionCard(74)

local infoScroll = Instance.new("ScrollingFrame")
infoScroll.Size = UDim2.new(1, 0, 1, 0)
infoScroll.Position = UDim2.new(0, 0, 0, 0)
infoScroll.BackgroundTransparency = 1
infoScroll.BorderSizePixel = 0
infoScroll.ScrollBarThickness = 4
infoScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
safeSetParent(infoScroll, infoPage)

local infoLayout = Instance.new("UIListLayout")
infoLayout.Padding = UDim.new(0, 8)
safeSetParent(infoLayout, infoScroll)

local function createInfoSectionCard(heightPx)
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, -6, 0, heightPx)
	card.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
	card.BorderSizePixel = 0
	safeSetParent(card, infoScroll)

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	safeSetParent(corner, card)

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(48, 57, 78)
	stroke.Thickness = 1
	safeSetParent(stroke, card)

	local hLbl = Instance.new("TextLabel")
	hLbl.Size = UDim2.new(1, -18, 0, 20)
	hLbl.Position = UDim2.new(0, 10, 0, 7)
	hLbl.BackgroundTransparency = 1
	hLbl.Text = ""
	hLbl.TextColor3 = Color3.fromRGB(242, 246, 255)
	hLbl.TextSize = 12
	hLbl.Font = Enum.Font.GothamBold
	hLbl.TextXAlignment = Enum.TextXAlignment.Left
	safeSetParent(hLbl, card)

	local bLbl = Instance.new("TextLabel")
	bLbl.Size = UDim2.new(1, -18, 1, -32)
	bLbl.Position = UDim2.new(0, 10, 0, 28)
	bLbl.BackgroundTransparency = 1
	bLbl.Text = ""
	bLbl.TextColor3 = Color3.fromRGB(178, 192, 222)
	bLbl.TextSize = 10
	bLbl.Font = Enum.Font.Gotham
	bLbl.TextXAlignment = Enum.TextXAlignment.Left
	bLbl.TextYAlignment = Enum.TextYAlignment.Top
	bLbl.TextWrapped = true
	safeSetParent(bLbl, card)

	return hLbl, bLbl
end

local infoTopTitle, infoTopDesc = createInfoSectionCard(56)
local infoHotkeysTitle, infoHotkeysBody = createInfoSectionCard(96)
local infoSafeTitle, infoSafeBody = createInfoSectionCard(86)
local infoTipsTitle, infoTipsBody = createInfoSectionCard(86)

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
	card.Size = UDim2.new(1, -6, 0, 74)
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
	title.Size = UDim2.new(0.67, -8, 0, 20)
	title.Position = UDim2.new(0, 10, 0, 6)
	title.BackgroundTransparency = 1
	title.Text = ""
	title.TextColor3 = Color3.fromRGB(242, 246, 255)
	title.TextSize = 11
	title.Font = Enum.Font.GothamBold
	title.TextXAlignment = Enum.TextXAlignment.Left
	safeSetParent(title, card)

	local desc = Instance.new("TextLabel")
	desc.Size = UDim2.new(0.67, -8, 0, 40)
	desc.Position = UDim2.new(0, 10, 0, 27)
	desc.BackgroundTransparency = 1
	desc.Text = ""
	desc.TextColor3 = Color3.fromRGB(168, 182, 210)
	desc.TextSize = 10
	desc.Font = Enum.Font.Gotham
	desc.TextXAlignment = Enum.TextXAlignment.Left
	desc.TextYAlignment = Enum.TextYAlignment.Top
	desc.TextWrapped = true
	safeSetParent(desc, card)

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.29, -4, 0, 34)
	btn.Position = UDim2.new(0.70, 0, 0.5, -17)
	btn.BackgroundColor3 = Color3.fromRGB(52, 59, 75)
	btn.BorderSizePixel = 0
	btn.Text = ""
	btn.TextColor3 = Color3.fromRGB(238, 243, 255)
	btn.TextSize = 10
	btn.Font = Enum.Font.GothamBold
	safeSetParent(btn, card)

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 8)
	safeSetParent(btnCorner, btn)

	return btn, title, desc, card, stroke
end

local autoGuiBtn, autoGuiTitle, autoGuiDesc, autoGuiCard, autoGuiStroke = createToggleCard(cheatsScroll)
local autoPickupBtn, autoPickupTitle, autoPickupDesc, autoPickupCard, autoPickupStroke = createToggleCard(cheatsScroll)
local autoStealBtn, autoStealTitle, autoStealDesc, autoStealCard, autoStealStroke = createToggleCard(cheatsScroll)
local eggEspBtn, eggEspTitle, eggEspDesc, eggEspCard, eggEspStroke = createToggleCard(cheatsScroll)
local antiAfkBtn, antiAfkTitle, antiAfkDesc, antiAfkCard, antiAfkStroke = createToggleCard(cheatsScroll)
local aimbotBtn, aimbotTitle, aimbotDesc, aimbotCard, aimbotStroke = createToggleCard(cheatsScroll)
local espBtn, espTitle, espDesc, espCard, espStroke = createToggleCard(cheatsScroll)
local antiKbBtn, antiKbTitle, antiKbDesc, antiKbCard, antiKbStroke = createToggleCard(cheatsScroll)
local antiKillBtn, antiKillTitle, antiKillDesc, antiKillCard, antiKillStroke = createToggleCard(cheatsScroll)
local antiBossBtn, antiBossTitle, antiBossDesc, antiBossCard, antiBossStroke = createToggleCard(cheatsScroll)

local flyBtn, flyTitle, flyDesc, flyCard, flyStroke = createToggleCard(moveScroll)
local noclipBtn, noclipTitle, noclipDesc, noclipCard, noclipStroke = createToggleCard(moveScroll)
local speedJumpBtn, speedJumpTitle, speedJumpDesc, speedJumpCard, speedJumpStroke = createToggleCard(moveScroll)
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
speedDownBtn.Text = "-6"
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
speedUpBtn.Text = "+6"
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
resetBtn.Parent.Size = UDim2.new(1, -6, 0, 66)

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
toolsScroll.CanvasSize = UDim2.new(0, 0, 0, toolsLayout.AbsoluteContentSize.Y + 10)
infoScroll.CanvasSize = UDim2.new(0, 0, 0, infoLayout.AbsoluteContentSize.Y + 10)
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
local flySpeed = math.clamp(tonumber(savedConfig.flySpeed) or 36, 18, 60)
local customWalkSpeed = math.clamp(tonumber(savedConfig.walkSpeed) or 22, 16, 26)
local customJumpPower = math.clamp(tonumber(savedConfig.jumpPower) or 56, 50, 62)

local activeMoveTween = nil

local function cancelSmoothMove()
	if activeMoveTween then
		pcall(function()
			activeMoveTween:Cancel()
		end)
		activeMoveTween = nil
	end
end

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

local function setToggleVisual(btn, state, cardFrame, cardStroke)
	local targetColor = state and Color3.fromRGB(45, 152, 98) or Color3.fromRGB(52, 59, 75)
	TweenService:Create(
		btn,
		TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ BackgroundColor3 = targetColor }
	):Play()
	btn.Text = state and tr("on") or tr("off")

	if cardFrame then
		TweenService:Create(
			cardFrame,
			TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ BackgroundColor3 = state and Color3.fromRGB(27, 36, 44) or Color3.fromRGB(24, 28, 38) }
		):Play()
	end
	if cardStroke then
		TweenService:Create(
			cardStroke,
			TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Color = state and Color3.fromRGB(52, 186, 128) or Color3.fromRGB(48, 57, 78) }
		):Play()
	end
end

local function refreshAllTextsAndTheme()
	local th = themes[currentThemeKey] or themes.blue
	TweenService:Create(accentLine, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundColor3 = th.accent }):Play()
	TweenService:Create(mainStroke, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Color = th.stroke }):Play()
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
	toolsTabBtn.Text = tr("tabTools")
	infoTabBtn.Text = tr("tabInfo")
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

	toolsHeadTitle.Text = tr("toolsHeaderTitle")
	toolsHeadDesc.Text = tr("toolsHeaderDesc")
	camFixTitle.Text = tr("camFixTitle")
	camFixDesc.Text = tr("camFixDesc")
	camFixBtn.Text = tr("camFixBtn")
	camFixBtn.BackgroundColor3 = th.activeTab
	safeDashToolTitle.Text = tr("safeDashToolTitle")
	safeDashToolDesc.Text = tr("safeDashToolDesc")
	safeDashToolBtn.Text = tr("safeDashToolBtn")
	safeDashToolBtn.BackgroundColor3 = Color3.fromRGB(45, 145, 95)
	diagReportTitle.Text = tr("diagReportTitle")
	diagReportDesc.Text = tr("diagReportDesc")
	diagReportBtn.Text = tr("diagReportBtn")
	diagReportBtn.BackgroundColor3 = Color3.fromRGB(132, 76, 208)

	infoTopTitle.Text = tr("infoHeaderTitle")
	infoTopDesc.Text = tr("infoHeaderDesc")
	infoHotkeysTitle.Text = tr("infoHotkeysTitle")
	infoHotkeysBody.Text = tr("infoHotkeysBody")
	infoSafeTitle.Text = tr("infoSafeModeTitle")
	infoSafeBody.Text = tr("infoSafeModeBody")
	infoTipsTitle.Text = tr("infoTipsTitle")
	infoTipsBody.Text = tr("infoTipsBody")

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

	setToggleVisual(autoGuiBtn, autoShowGuiEnabled, autoGuiCard, autoGuiStroke)
	setToggleVisual(autoPickupBtn, autoPickupEnabled, autoPickupCard, autoPickupStroke)
	setToggleVisual(autoStealBtn, autoStealEnabled, autoStealCard, autoStealStroke)
	setToggleVisual(eggEspBtn, eggEspEnabled, eggEspCard, eggEspStroke)
	setToggleVisual(antiAfkBtn, antiAfkEnabled, antiAfkCard, antiAfkStroke)
	setToggleVisual(aimbotBtn, aimbotEnabled, aimbotCard, aimbotStroke)
	setToggleVisual(espBtn, espEnabled, espCard, espStroke)
	setToggleVisual(antiKbBtn, antiKbEnabled, antiKbCard, antiKbStroke)
	setToggleVisual(antiKillBtn, antiKillEnabled, antiKillCard, antiKillStroke)
	setToggleVisual(antiBossBtn, antiBossEnabled, antiBossCard, antiBossStroke)
	setToggleVisual(flyBtn, flyEnabled, flyCard, flyStroke)
	setToggleVisual(noclipBtn, noclipEnabled, noclipCard, noclipStroke)
	setToggleVisual(speedJumpBtn, speedJumpEnabled, speedJumpCard, speedJumpStroke)

	refreshTabsVisual(false)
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

qBtn1.MouseButton1Click:Connect(function() animateButtonPress(qBtn1); queryAiAssistant(tr("q1Prompt")) end)
qBtn2.MouseButton1Click:Connect(function() animateButtonPress(qBtn2); queryAiAssistant(tr("q2Prompt")) end)
qBtn3.MouseButton1Click:Connect(function() animateButtonPress(qBtn3); queryAiAssistant(tr("q3Prompt")) end)
qClearBtn.MouseButton1Click:Connect(function()
	animateButtonPress(qClearBtn)
	clearAiChat()
	appendAiMessage("AI", tr("aiWelcome"), false)
end)

aiSendBtn.MouseButton1Click:Connect(function() animateButtonPress(aiSendBtn); queryAiAssistant(aiInputBox.Text) end)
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

	local t1 = TweenService:Create(progressFill, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.new(0.45, 0, 1, 0)
	})
	t1:Play()
	for i = 1, 45 do
		loadPercentLabel.Text = tostring(i) .. "%"
		task.wait(0.008)
	end

	loadSubLabel.Text = tr("loadStep2")
	local t2 = TweenService:Create(progressFill, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.new(0.85, 0, 1, 0)
	})
	t2:Play()
	for i = 46, 85 do
		loadPercentLabel.Text = tostring(i) .. "%"
		task.wait(0.008)
	end

	loadSubLabel.Text = tr("loadStep3")
	local t3 = TweenService:Create(progressFill, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.new(1, 0, 1, 0)
	})
	t3:Play()
	for i = 86, 100 do
		loadPercentLabel.Text = tostring(i) .. "%"
		task.wait(0.006)
	end

	local fadeOverlay = TweenService:Create(loadingOverlay, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundTransparency = 1
	})
	local fadeCard = TweenService:Create(loadCard, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundTransparency = 1
	})
	fadeOverlay:Play()
	fadeCard:Play()
	task.wait(0.27)
	loadingOverlay.Visible = false
	loadingOverlay:Destroy()
end

speedDownBtn.MouseButton1Click:Connect(function()
	animateButtonPress(speedDownBtn)
	flySpeed = math.max(18, flySpeed - 6)
	customWalkSpeed = math.max(16, customWalkSpeed - 2)
	flySpeedLabel.Text = string.format(tr("flySpeedLabel"), flySpeed)
	syncStateToTeleport()
end)

speedUpBtn.MouseButton1Click:Connect(function()
	animateButtonPress(speedUpBtn)
	flySpeed = math.min(60, flySpeed + 6)
	customWalkSpeed = math.min(26, customWalkSpeed + 2)
	flySpeedLabel.Text = string.format(tr("flySpeedLabel"), flySpeed)
	syncStateToTeleport()
end)

local cachedPrompts = {}
local cachedCharParts = {}
local cachedBossRoots = {}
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
		if count >= 20 then
			break
		end
		if desc:IsA("BasePart") and (not myChar or not desc:IsDescendantOf(myChar)) then
			if isEggRelatedName(desc.Name) then
				local hl = Instance.new("Highlight")
				hl.Name = "EggEspHighlight"
				hl.FillColor = Color3.fromRGB(255, 204, 64)
				hl.OutlineColor = Color3.fromRGB(255, 255, 255)
				hl.FillTransparency = 0.55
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
	if antiBossEnabled then
		local newBossRoots = {}
		local myChar = player.Character
		for _, desc in ipairs(workspace:GetDescendants()) do
			if desc:IsA("Model") and desc ~= workspace and (not myChar or desc ~= myChar) then
				if not Players:GetPlayerFromCharacter(desc) and isBossRelatedName(desc.Name) then
					local bRoot = desc:FindFirstChild("HumanoidRootPart") or desc.PrimaryPart or desc:FindFirstChildWhichIsA("BasePart")
					if bRoot then
						table.insert(newBossRoots, bRoot)
					end
				end
			end
		end
		cachedBossRoots = newBossRoots
	else
		cachedBossRoots = {}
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

local function triggerNearbyPrompts(rootPos)
	if not rootPos or #cachedPrompts == 0 or type(fireproximityprompt) ~= "function" then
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
			if pos and (pos - rootPos).Magnitude <= (prompt.MaxActivationDistance + 4) then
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
			local vu = game:GetService("VirtualUser")
			vu:CaptureController()
			vu:ClickButton2(Vector2.new())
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
	cancelSmoothMove()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not root or not hum then
		return
	end

	hum.PlatformStand = true

	flyBv = Instance.new("BodyVelocity")
	flyBv.MaxForce = Vector3.new(4e4, 4e4, 4e4)
	flyBv.Velocity = Vector3.zero
	safeSetParent(flyBv, root)

	flyBg = Instance.new("BodyGyro")
	flyBg.MaxTorque = Vector3.new(4e4, 4e4, 4e4)
	flyBg.P = 4500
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

	cancelSmoothMove()
	clearAllEsp()
	clearEggEsp()
	stopFly()
	cachedBossRoots = {}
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
	end

	refreshAllTextsAndTheme()
	syncStateToTeleport()
	statusLabel.Text = tr("allOffDone")
	cheatStatusLabel.Text = tr("allOffDone")
end

autoGuiBtn.MouseButton1Click:Connect(function()
	animateButtonPress(autoGuiBtn)
	autoShowGuiEnabled = not autoShowGuiEnabled
	setToggleVisual(autoGuiBtn, autoShowGuiEnabled, autoGuiCard, autoGuiStroke)
	if autoShowGuiEnabled then
		showGuiNow()
	end
	syncStateToTeleport()
end)

autoPickupBtn.MouseButton1Click:Connect(function()
	animateButtonPress(autoPickupBtn)
	autoPickupEnabled = not autoPickupEnabled
	setToggleVisual(autoPickupBtn, autoPickupEnabled, autoPickupCard, autoPickupStroke)
	refreshWorldCaches()
	syncStateToTeleport()
end)

autoStealBtn.MouseButton1Click:Connect(function()
	animateButtonPress(autoStealBtn)
	autoStealEnabled = not autoStealEnabled
	setToggleVisual(autoStealBtn, autoStealEnabled, autoStealCard, autoStealStroke)
	refreshWorldCaches()
	syncStateToTeleport()
end)

eggEspBtn.MouseButton1Click:Connect(function()
	animateButtonPress(eggEspBtn)
	eggEspEnabled = not eggEspEnabled
	setToggleVisual(eggEspBtn, eggEspEnabled, eggEspCard, eggEspStroke)
	if eggEspEnabled then
		refreshEggEsp()
	else
		clearEggEsp()
	end
	syncStateToTeleport()
end)

antiAfkBtn.MouseButton1Click:Connect(function()
	animateButtonPress(antiAfkBtn)
	antiAfkEnabled = not antiAfkEnabled
	setToggleVisual(antiAfkBtn, antiAfkEnabled, antiAfkCard, antiAfkStroke)
	syncStateToTeleport()
end)

speedJumpBtn.MouseButton1Click:Connect(function()
	animateButtonPress(speedJumpBtn)
	speedJumpEnabled = not speedJumpEnabled
	setToggleVisual(speedJumpBtn, speedJumpEnabled, speedJumpCard, speedJumpStroke)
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
	animateButtonPress(noclipBtn)
	noclipEnabled = not noclipEnabled
	setToggleVisual(noclipBtn, noclipEnabled, noclipCard, noclipStroke)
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
	animateButtonPress(espBtn)
	espEnabled = not espEnabled
	setToggleVisual(espBtn, espEnabled, espCard, espStroke)
	refreshAllEsp()
	syncStateToTeleport()
end)

aimbotBtn.MouseButton1Click:Connect(function()
	animateButtonPress(aimbotBtn)
	aimbotEnabled = not aimbotEnabled
	setToggleVisual(aimbotBtn, aimbotEnabled, aimbotCard, aimbotStroke)
	syncStateToTeleport()
end)

flyBtn.MouseButton1Click:Connect(function()
	animateButtonPress(flyBtn)
	flyEnabled = not flyEnabled
	setToggleVisual(flyBtn, flyEnabled, flyCard, flyStroke)
	if flyEnabled then
		startFly()
	else
		stopFly()
	end
	syncStateToTeleport()
end)

antiKbBtn.MouseButton1Click:Connect(function()
	animateButtonPress(antiKbBtn)
	antiKbEnabled = not antiKbEnabled
	setToggleVisual(antiKbBtn, antiKbEnabled, antiKbCard, antiKbStroke)
	syncStateToTeleport()
end)

antiKillBtn.MouseButton1Click:Connect(function()
	animateButtonPress(antiKillBtn)
	antiKillEnabled = not antiKillEnabled
	setToggleVisual(antiKillBtn, antiKillEnabled, antiKillCard, antiKillStroke)
	syncStateToTeleport()
end)

antiBossBtn.MouseButton1Click:Connect(function()
	animateButtonPress(antiBossBtn)
	antiBossEnabled = not antiBossEnabled
	setToggleVisual(antiBossBtn, antiBossEnabled, antiBossCard, antiBossStroke)
	refreshWorldCaches()
	syncStateToTeleport()
end)

resetBtn.MouseButton1Click:Connect(function()
	animateButtonPress(resetBtn)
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

ukLangBtn.MouseButton1Click:Connect(function() animateButtonPress(ukLangBtn); applyLanguage("uk") end)
enLangBtn.MouseButton1Click:Connect(function() animateButtonPress(enLangBtn); applyLanguage("en") end)
blueThemeBtn.MouseButton1Click:Connect(function() animateButtonPress(blueThemeBtn); applyTheme("blue") end)
redThemeBtn.MouseButton1Click:Connect(function() animateButtonPress(redThemeBtn); applyTheme("red") end)
emeraldThemeBtn.MouseButton1Click:Connect(function() animateButtonPress(emeraldThemeBtn); applyTheme("emerald") end)
purpleThemeBtn.MouseButton1Click:Connect(function() animateButtonPress(purpleThemeBtn); applyTheme("purple") end)

player.CharacterAdded:Connect(function(newChar)
	task.wait(0.3)
	cancelSmoothMove()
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
					if dist < bestDist and dist < 280 then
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

local function getRootPart(char)
	if not char then
		return nil
	end
	return char:FindFirstChild("HumanoidRootPart")
end

local function smoothMoveToCFrame(targetCf)
	if not targetCf then
		return false
	end
	local char = player.Character
	local myRoot = getRootPart(char)
	if not char or not myRoot then
		return false
	end

	cancelSmoothMove()
	local goalCf = targetCf + Vector3.new(0, 3, 0)
	local distance = (goalCf.Position - myRoot.Position).Magnitude
	if distance < 2 then
		return true
	end

	local travelSpeed = math.max(flySpeed, 38)
	local duration = math.clamp(distance / travelSpeed, 0.25, 3.5)

	myRoot.AssemblyLinearVelocity = Vector3.zero
	myRoot.AssemblyAngularVelocity = Vector3.zero

	activeMoveTween = TweenService:Create(
		myRoot,
		TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
		{ CFrame = CFrame.new(goalCf.Position) * (myRoot.CFrame - myRoot.Position) }
	)
	activeMoveTween:Play()
	return true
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
		local dist = math.clamp(flySpeed * 0.35, 8, 18)
		local targetPos = root.Position + flatLook.Unit * dist
		smoothMoveToCFrame(CFrame.new(targetPos))
	end
end

dashBtn.MouseButton1Click:Connect(function()
	animateButtonPress(dashBtn)
	performDashForward()
end)

camFixBtn.MouseButton1Click:Connect(function()
	animateButtonPress(camFixBtn)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	camera.CameraType = Enum.CameraType.Custom
	if hum then
		camera.CameraSubject = hum
	end
	statusLabel.Text = tr("camFixedStatus")
end)

safeDashToolBtn.MouseButton1Click:Connect(function()
	animateButtonPress(safeDashToolBtn)
	performDashForward()
end)

diagReportBtn.MouseButton1Click:Connect(function()
	animateButtonPress(diagReportBtn)
	local activeList = {}
	local checks = {
		{ name = "Fly", on = flyEnabled },
		{ name = "Noclip", on = noclipEnabled },
		{ name = "SpeedJump", on = speedJumpEnabled },
		{ name = "ESP", on = espEnabled },
		{ name = "EggESP", on = eggEspEnabled },
		{ name = "Aimbot", on = aimbotEnabled },
		{ name = "AntiAFK", on = antiAfkEnabled },
		{ name = "AntiKB", on = antiKbEnabled },
		{ name = "SafeGuard", on = antiKillEnabled },
		{ name = "BossAvoid", on = antiBossEnabled }
	}
	for _, item in ipairs(checks) do
		if item.on then
			table.insert(activeList, item.name)
		end
	end
	local activeStr = (#activeList > 0) and table.concat(activeList, ", ") or "none (all OFF)"
	local reportMsg = string.format(
		"Ping: %d ms | Players: %d/%d | Speed: %d | Active: %s",
		getPingMs(),
		#Players:GetPlayers(),
		getMaxSlots(),
		flySpeed,
		activeStr
	)
	appendAiMessage("TOOLS", reportMsg, false)
	statusLabel.Text = tr("diagSentStatus")
	selectTab("ai")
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
	animateButtonPress(baseTpBtn)
	local targetCf = findSaverObject(1)
	if smoothMoveToCFrame(targetCf) then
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

local function moveToEmptySaverOrServer(labelText)
	for _, saverId in ipairs(saverListIds) do
		local cf = findSaverObject(saverId)
		if cf and countOtherPlayersNear(cf, 35) == 0 then
			if smoothMoveToCFrame(cf) then
				statusLabel.Text = labelText .. " -> " .. tostring(saverId)
				return
			end
		end
	end

	hopToNewServer()
end

local statsAccum = 0
local cacheAccum = 0
local promptAccum = 0
local guardCooldown = 0

RunService.Heartbeat:Connect(function(dt)
	if not gui.Parent then
		return
	end

	statsAccum += dt
	if statsAccum >= 1 then
		statsAccum = 0
		updateStats()
	end

	if guardCooldown > 0 then
		guardCooldown -= dt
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
		if promptAccum >= 0.35 then
			promptAccum = 0
			triggerNearbyPrompts(root.Position)
		end
	end

	if antiKbEnabled and root then
		if not flyEnabled and root.AssemblyLinearVelocity.Magnitude > 65 then
			root.AssemblyLinearVelocity = root.AssemblyLinearVelocity * 0.65
		end
	end

	if antiKillEnabled and hum and guardCooldown <= 0 then
		if hum.MaxHealth > 0 and hum.Health > 0 and hum.Health < (hum.MaxHealth * 0.45) then
			guardCooldown = 4
			moveToEmptySaverOrServer(tr("escape"))
		end
	end

	if antiBossEnabled and root and guardCooldown <= 0 and #cachedBossRoots > 0 then
		for _, bRoot in ipairs(cachedBossRoots) do
			if bRoot and bRoot.Parent then
				local offset = root.Position - bRoot.Position
				if offset.Magnitude < 16 then
					guardCooldown = 2.5
					local safeDir = Vector3.new(offset.X, 0, offset.Z)
					if safeDir.Magnitude < 0.1 then
						safeDir = Vector3.new(1, 0, 0)
					end
					smoothMoveToCFrame(CFrame.new(root.Position + safeDir.Unit * 18))
					break
				end
			end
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
				camera.CFrame = camera.CFrame:Lerp(goalCf, 0.25)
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
			animateButtonPress(goBtn)
			local targetCf = findSaverObject(saverId)
			if smoothMoveToCFrame(targetCf) then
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
	hopLbl.TextColor3 = Color3.fromRGB(242, 232, 255)
	hopLbl.TextSize = 10
	hopLbl.Font = Enum.Font.GothamSemibold
	hopLbl.TextXAlignment = Enum.TextXAlignment.Left
	hopLbl.TextYAlignment = Enum.TextYAlignment.Center
	hopLbl.TextTruncate = Enum.TextTruncate.AtEnd
	hopLbl.Text = tr("hopLine1") .. "\n" .. string.format(tr("hopLine2"), currentCount, maxPlr)
	safeSetParent(hopLbl, hopRow)

	local hopBtn = Instance.new("TextButton")
	hopBtn.Name = "ServerHopBtn"
	hopBtn.Size = UDim2.new(0.30, -4, 0, 32)
	hopBtn.Position = UDim2.new(0.69, 0, 0.5, -16)
	hopBtn.BackgroundColor3 = Color3.fromRGB(145, 65, 200)
	hopBtn.BorderSizePixel = 0
	hopBtn.Text = tr("hopBtn")
	hopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	hopBtn.TextSize = 10
	hopBtn.Font = Enum.Font.GothamBold
	safeSetParent(hopBtn, hopRow)

	local hopCorner = Instance.new("UICorner")
	hopCorner.CornerRadius = UDim.new(0, 7)
	safeSetParent(hopCorner, hopBtn)

	hopBtn.MouseButton1Click:Connect(function()
		animateButtonPress(hopBtn)
		hopToNewServer()
	end)

	task.wait()
	saversScroll.CanvasSize = UDim2.new(0, 0, 0, scrollLayout.AbsoluteContentSize.Y + 14)
	statusLabel.Text = string.format(tr("saversLoaded"), realFoundCount)
end

refreshBtn.MouseButton1Click:Connect(function()
	animateButtonPress(refreshBtn)
	updateStats()
	rebuildSaversList()
end)

zeroNineBtn.MouseButton1Click:Connect(function()
	animateButtonPress(zeroNineBtn)
	moveToEmptySaverOrServer(tr("zeroNine"))
end)

tpPlayerBtn.MouseButton1Click:Connect(function()
	animateButtonPress(tpPlayerBtn)
	local targetPlr = nil
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player and plr.Character and getRootPart(plr.Character) then
			targetPlr = plr
			break
		end
	end
	if not targetPlr then
		statusLabel.Text = tr("noOtherPlayers")
		return
	end
	local targetRoot = getRootPart(targetPlr.Character)
	if smoothMoveToCFrame(targetRoot.CFrame) then
		statusLabel.Text = string.format(tr("tpToPlayer"), targetPlr.DisplayName)
	else
		statusLabel.Text = tr("charNotReady")
	end
end)

escapeBtn.MouseButton1Click:Connect(function()
	animateButtonPress(escapeBtn)
	moveToEmptySaverOrServer(tr("escape"))
end)

local isMinimized = false
local fullSize = mainFrame.Size
local minSize = UDim2.new(0, 382, 0, 44)

minBtn.MouseButton1Click:Connect(function()
	animateButtonPress(minBtn)
	isMinimized = not isMinimized
	if isMinimized then
		TweenService:Create(mainFrame, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = minSize }):Play()
		tabsBar.Visible = false
		saversPage.Visible = false
		cheatsPage.Visible = false
		movePage.Visible = false
		aiPage.Visible = false
		toolsPage.Visible = false
		infoPage.Visible = false
		settingsPage.Visible = false
		footerBar.Visible = false
		minBtn.Text = "+"
	else
		TweenService:Create(mainFrame, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = fullSize }):Play()
		tabsBar.Visible = true
		footerBar.Visible = true
		minBtn.Text = "_"
		refreshTabsVisual(true)
	end
end)

closeBtn.MouseButton1Click:Connect(function()
	animateButtonPress(closeBtn)
	cancelSmoothMove()
	mainFrame.Visible = false
	reopenBtn.Visible = true
end)

reopenBtn.MouseButton1Click:Connect(function()
	animateButtonPress(reopenBtn)
	isMinimized = false
	mainFrame.Size = fullSize
	tabsBar.Visible = true
	footerBar.Visible = true
	minBtn.Text = "_"
	mainFrame.Visible = true
	reopenBtn.Visible = false
	refreshTabsVisual(true)
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end
	if input.KeyCode == Enum.KeyCode.E then
		if not mainFrame.Visible then
			isMinimized = false
			mainFrame.Size = fullSize
			tabsBar.Visible = true
			footerBar.Visible = true
			minBtn.Text = "_"
			mainFrame.Visible = true
			reopenBtn.Visible = false
			refreshTabsVisual(true)
		else
			mainFrame.Visible = false
			reopenBtn.Visible = true
		end
	elseif input.KeyCode == Enum.KeyCode.T then
		performDashForward()
	end
end)

local function makeDraggable(frame, dragHandle)
	local dragging = false
	local dragInput = nil
	local dragStart = nil
	local startPos = nil

	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
			dragInput = input

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	dragHandle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and input == dragInput then
			local delta = input.Position - dragStart
			frame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

makeDraggable(mainFrame, topBar)
makeDraggable(reopenBtn, reopenBtn)

refreshAllTextsAndTheme()
clearAiChat()
appendAiMessage("AI", tr("aiWelcome"), false)
updateStats()
rebuildSaversList()
statusLabel.Text = tr("statusReady")
cheatStatusLabel.Text = tr("cheatInfo")
playLoadingAnimation()
