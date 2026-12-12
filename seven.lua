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
	if inst == targetParent or targetParent:IsDescendantOf(inst) then
		return
	end
	inst.Parent = targetParent
end

local function addCorner(parentObj, radiusPx)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radiusPx or 8)
	safeSetParent(c, parentObj)
	return c
end

local function addStroke(parentObj, color3, thicknessVal)
	local s = Instance.new("UIStroke")
	s.Color = color3
	s.Thickness = thicknessVal or 1
	safeSetParent(s, parentObj)
	return s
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

do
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
		playerSearchPlaceholder = "Нік (@username) або UserId гравця...",
		playerFindBtn = "ЗНАЙТИ",
		playerJoinBtn = "ПРИЄДНАТИСЯ",
		playerGoBtn = "ПІДІЙТИ",
		playerNotFound = "Гравця не знайдено",
		playerSearching = "Пошук гравця...",
		playerScanningServers = "Пошук гри та сервера %s...",
		playerServerFound = "Сервер знайдено! Підключення...",
		playerInServer = "На цьому сервері • Натисніть ПІДІЙТИ",
		playerOtherServer = "Знайдено у грі • Натисніть ПРИЄДНАТИСЯ",
		playerReadyToJoin = "Готово • Натисніть ПРИЄДНАТИСЯ для входу",
		playerPrivateOrOffline = "Не вдалося отримати сесію (приватний сервер / офлайн)",
		playerInfoFormat = "%s (@%s) • ID: %d",
		joiningPlayerServer = "Перехід до гри гравця %s...",
		statusReady = "Статус: Safe Mode активний (без кіку)",
		cheatInfo = "Описи модулів • Клавіша E: меню • Усі модулі стартують ВИМК",
		autoGuiTitle = "АВТО-ГУІ ПРИ ПЕРЕЗАХОДІ",
		autoGuiDesc = "Опис: автоматично показує меню після зміни персонажа або перезаходу.",
		autoPickupTitle = "АВТО-ПІДБІР (Safe Prompt)",
		autoPickupDesc = "Опис: м'яко активує сусідні ProximityPrompt раз на 0.35с без спаму та просідання FPS.",
		autoStealTitle = "АВТО-КРАДІЖКА (Safe Steal)",
		autoStealDesc = "Опис: допомагає швидко підбирати цільові підказки поруч у безпечному темпі без різких стрибків.",
		eggEspTitle = "ЕСП ЯЄЦЬ / ЦІЛЕЙ (Egg ESP)",
		eggEspDesc = "Опис: підсвічує об'єкти з яєцями/лутом і покає відстань у метрах без зміни властивостей світу.",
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
		playerSearchPlaceholder = "Enter username or UserId...",
		playerFindBtn = "FIND",
		playerJoinBtn = "JOIN",
		playerGoBtn = "GO TO",
		playerNotFound = "Player not found",
		playerSearching = "Searching player...",
		playerScanningServers = "Locating %s's game & server...",
		playerServerFound = "Server located! Joining...",
		playerInServer = "In current server • Tap GO TO",
		playerOtherServer = "In game • Tap JOIN to enter",
		playerReadyToJoin = "Ready • Tap JOIN to connect",
		playerPrivateOrOffline = "Unable to join session (private server / offline)",
		playerInfoFormat = "%s (@%s) • ID: %d",
		joiningPlayerServer = "Joining game for %s...",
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

local ui = {}

ui.gui = Instance.new("ScreenGui")
ui.gui.Name = "SaverServersGui"
ui.gui.ResetOnSpawn = false
ui.gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
safeSetParent(ui.gui, playerGui)

ui.reopenGui = Instance.new("ScreenGui")
ui.reopenGui.Name = "OpenSaverBtnGui"
ui.reopenGui.ResetOnSpawn = false
ui.reopenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
safeSetParent(ui.reopenGui, playerGui)

ui.reopenBtn = Instance.new("TextButton")
ui.reopenBtn.Name = "ReopenBtn"
ui.reopenBtn.Size = UDim2.new(0, 156, 0, 36)
ui.reopenBtn.Position = UDim2.new(0, 14, 0.5, -18)
ui.reopenBtn.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
ui.reopenBtn.BackgroundTransparency = 0.05
ui.reopenBtn.BorderSizePixel = 0
ui.reopenBtn.Text = tr("reopen")
ui.reopenBtn.TextColor3 = Color3.fromRGB(245, 248, 255)
ui.reopenBtn.TextSize = 11
ui.reopenBtn.Font = Enum.Font.GothamBold
ui.reopenBtn.Visible = false
safeSetParent(ui.reopenBtn, ui.reopenGui)
addCorner(ui.reopenBtn, 10)
ui.reopenStroke = addStroke(ui.reopenBtn, Color3.fromRGB(88, 138, 245), 1.4)

ui.mainFrame = Instance.new("Frame")
ui.mainFrame.Name = "MainFrame"
ui.mainFrame.Size = UDim2.new(0, 382, 0, 580)
ui.mainFrame.Position = UDim2.new(0.5, -191, 0.5, -290)
ui.mainFrame.BackgroundColor3 = Color3.fromRGB(16, 19, 26)
ui.mainFrame.BackgroundTransparency = 0.04
ui.mainFrame.BorderSizePixel = 0
ui.mainFrame.Active = true
ui.mainFrame.Visible = true
safeSetParent(ui.mainFrame, ui.gui)
addCorner(ui.mainFrame, 14)
ui.mainStroke = addStroke(ui.mainFrame, Color3.fromRGB(70, 84, 118), 1.2)

ui.topBar = Instance.new("Frame")
ui.topBar.Name = "TopBar"
ui.topBar.Size = UDim2.new(1, 0, 0, 44)
ui.topBar.BackgroundColor3 = Color3.fromRGB(23, 27, 37)
ui.topBar.BackgroundTransparency = 0.05
ui.topBar.BorderSizePixel = 0
safeSetParent(ui.topBar, ui.mainFrame)
addCorner(ui.topBar, 14)

do
	local topFix = Instance.new("Frame")
	topFix.Size = UDim2.new(1, 0, 0, 12)
	topFix.Position = UDim2.new(0, 0, 1, -12)
	topFix.BackgroundColor3 = Color3.fromRGB(23, 27, 37)
	topFix.BackgroundTransparency = 0.05
	topFix.BorderSizePixel = 0
	safeSetParent(topFix, ui.topBar)
end

ui.accentLine = Instance.new("Frame")
ui.accentLine.Size = UDim2.new(1, 0, 0, 2)
ui.accentLine.Position = UDim2.new(0, 0, 1, -2)
ui.accentLine.BackgroundColor3 = Color3.fromRGB(82, 134, 245)
ui.accentLine.BorderSizePixel = 0
safeSetParent(ui.accentLine, ui.topBar)

ui.titleLabel = Instance.new("TextLabel")
ui.titleLabel.Size = UDim2.new(1, -92, 1, 0)
ui.titleLabel.Position = UDim2.new(0, 14, 0, 0)
ui.titleLabel.BackgroundTransparency = 1
ui.titleLabel.Text = tr("title")
ui.titleLabel.TextColor3 = Color3.fromRGB(242, 246, 255)
ui.titleLabel.TextSize = 12
ui.titleLabel.Font = Enum.Font.GothamBlack
ui.titleLabel.TextXAlignment = Enum.TextXAlignment.Left
safeSetParent(ui.titleLabel, ui.topBar)

ui.minBtn = Instance.new("TextButton")
ui.minBtn.Name = "MinimizeBtn"
ui.minBtn.Size = UDim2.new(0, 30, 0, 28)
ui.minBtn.Position = UDim2.new(1, -74, 0.5, -14)
ui.minBtn.BackgroundColor3 = Color3.fromRGB(40, 46, 62)
ui.minBtn.BorderSizePixel = 0
ui.minBtn.Text = "_"
ui.minBtn.TextColor3 = Color3.fromRGB(240, 245, 255)
ui.minBtn.TextSize = 15
ui.minBtn.Font = Enum.Font.GothamBold
safeSetParent(ui.minBtn, ui.topBar)
addCorner(ui.minBtn, 8)

ui.closeBtn = Instance.new("TextButton")
ui.closeBtn.Name = "CloseBtn"
ui.closeBtn.Size = UDim2.new(0, 30, 0, 28)
ui.closeBtn.Position = UDim2.new(1, -38, 0.5, -14)
ui.closeBtn.BackgroundColor3 = Color3.fromRGB(178, 48, 64)
ui.closeBtn.BorderSizePixel = 0
ui.closeBtn.Text = "×"
ui.closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ui.closeBtn.TextSize = 17
ui.closeBtn.Font = Enum.Font.GothamBold
safeSetParent(ui.closeBtn, ui.topBar)
addCorner(ui.closeBtn, 8)

ui.tabsBar = Instance.new("Frame")
ui.tabsBar.Size = UDim2.new(1, -16, 0, 34)
ui.tabsBar.Position = UDim2.new(0, 8, 0, 50)
ui.tabsBar.BackgroundColor3 = Color3.fromRGB(22, 26, 35)
ui.tabsBar.BorderSizePixel = 0
safeSetParent(ui.tabsBar, ui.mainFrame)
addCorner(ui.tabsBar, 10)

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
	safeSetParent(b, ui.tabsBar)
	addCorner(b, 8)
	return b
end

ui.saversTabBtn = makeTabBtn(0, 2, 0.16, -2)
ui.cheatsTabBtn = makeTabBtn(0.16, 1, 0.15, -2)
ui.moveTabBtn = makeTabBtn(0.31, 1, 0.13, -2)
ui.aiTabBtn = makeTabBtn(0.44, 1, 0.11, -2)
ui.toolsTabBtn = makeTabBtn(0.55, 1, 0.15, -2)
ui.infoTabBtn = makeTabBtn(0.70, 1, 0.14, -2)
ui.settingsTabBtn = makeTabBtn(0.84, 1, 0.16, -3)

local function makePageFrame(nameStr, isVisible)
	local f = Instance.new("Frame")
	f.Name = nameStr
	f.Size = UDim2.new(1, -20, 1, -118)
	f.Position = UDim2.new(0, 10, 0, 90)
	f.BackgroundTransparency = 1
	f.ClipsDescendants = true
	f.Visible = isVisible
	safeSetParent(f, ui.mainFrame)
	return f
end

ui.saversPage = makePageFrame("SaversPage", true)
ui.cheatsPage = makePageFrame("CheatsPage", false)
ui.movePage = makePageFrame("MovePage", false)
ui.aiPage = makePageFrame("AiPage", false)
ui.toolsPage = makePageFrame("ToolsPage", false)
ui.infoPage = makePageFrame("InfoPage", false)
ui.settingsPage = makePageFrame("SettingsPage", false)

ui.loadingOverlay = Instance.new("Frame")
ui.loadingOverlay.Name = "LoadingOverlay"
ui.loadingOverlay.Size = UDim2.new(1, -16, 1, -56)
ui.loadingOverlay.Position = UDim2.new(0, 8, 0, 48)
ui.loadingOverlay.BackgroundColor3 = Color3.fromRGB(16, 19, 26)
ui.loadingOverlay.BackgroundTransparency = 0.02
ui.loadingOverlay.BorderSizePixel = 0
ui.loadingOverlay.ZIndex = 20
safeSetParent(ui.loadingOverlay, ui.mainFrame)

ui.loadCard = Instance.new("Frame")
ui.loadCard.Size = UDim2.new(1, -24, 0, 170)
ui.loadCard.Position = UDim2.new(0, 12, 0.5, -85)
ui.loadCard.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
ui.loadCard.BorderSizePixel = 0
ui.loadCard.ZIndex = 21
safeSetParent(ui.loadCard, ui.loadingOverlay)
addCorner(ui.loadCard, 12)
ui.loadCardStroke = addStroke(ui.loadCard, Color3.fromRGB(82, 134, 245), 1.2)

ui.loadHeaderLabel = Instance.new("TextLabel")
ui.loadHeaderLabel.Size = UDim2.new(1, -24, 0, 26)
ui.loadHeaderLabel.Position = UDim2.new(0, 12, 0, 18)
ui.loadHeaderLabel.BackgroundTransparency = 1
ui.loadHeaderLabel.Text = tr("loadingTitle")
ui.loadHeaderLabel.TextColor3 = Color3.fromRGB(245, 248, 255)
ui.loadHeaderLabel.TextSize = 14
ui.loadHeaderLabel.Font = Enum.Font.GothamBlack
ui.loadHeaderLabel.TextXAlignment = Enum.TextXAlignment.Center
ui.loadHeaderLabel.ZIndex = 22
safeSetParent(ui.loadHeaderLabel, ui.loadCard)

ui.loadSubLabel = Instance.new("TextLabel")
ui.loadSubLabel.Size = UDim2.new(1, -24, 0, 22)
ui.loadSubLabel.Position = UDim2.new(0, 12, 0, 50)
ui.loadSubLabel.BackgroundTransparency = 1
ui.loadSubLabel.Text = tr("loadStep1")
ui.loadSubLabel.TextColor3 = Color3.fromRGB(178, 192, 222)
ui.loadSubLabel.TextSize = 11
ui.loadSubLabel.Font = Enum.Font.GothamSemibold
ui.loadSubLabel.TextXAlignment = Enum.TextXAlignment.Center
ui.loadSubLabel.ZIndex = 22
safeSetParent(ui.loadSubLabel, ui.loadCard)

do
	local progressTrack = Instance.new("Frame")
	progressTrack.Size = UDim2.new(1, -32, 0, 14)
	progressTrack.Position = UDim2.new(0, 16, 0, 88)
	progressTrack.BackgroundColor3 = Color3.fromRGB(36, 42, 56)
	progressTrack.BorderSizePixel = 0
	progressTrack.ZIndex = 22
	safeSetParent(progressTrack, ui.loadCard)
	addCorner(progressTrack, 7)

	ui.progressFill = Instance.new("Frame")
	ui.progressFill.Size = UDim2.new(0, 0, 1, 0)
	ui.progressFill.Position = UDim2.new(0, 0, 0, 0)
	ui.progressFill.BackgroundColor3 = Color3.fromRGB(82, 134, 245)
	ui.progressFill.BorderSizePixel = 0
	ui.progressFill.ZIndex = 23
	safeSetParent(ui.progressFill, progressTrack)
	addCorner(ui.progressFill, 7)
end

ui.loadPercentLabel = Instance.new("TextLabel")
ui.loadPercentLabel.Size = UDim2.new(1, -24, 0, 24)
ui.loadPercentLabel.Position = UDim2.new(0, 12, 0, 114)
ui.loadPercentLabel.BackgroundTransparency = 1
ui.loadPercentLabel.Text = "0%"
ui.loadPercentLabel.TextColor3 = Color3.fromRGB(115, 232, 168)
ui.loadPercentLabel.TextSize = 13
ui.loadPercentLabel.Font = Enum.Font.GothamBold
ui.loadPercentLabel.TextXAlignment = Enum.TextXAlignment.Center
ui.loadPercentLabel.ZIndex = 22
safeSetParent(ui.loadPercentLabel, ui.loadCard)

local activeTabName = "savers"

local function animatePageEntrance(pageFrame)
	if not pageFrame then
		return
	end
	pageFrame.Position = UDim2.new(0, 10, 0, 98)
	TweenService:Create(
		pageFrame,
		TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Position = UDim2.new(0, 10, 0, 90) }
	):Play()
end

local function refreshTabsVisual(animateSelected)
	local th = themes[currentThemeKey] or themes.blue
	ui.saversPage.Visible = (activeTabName == "savers")
	ui.cheatsPage.Visible = (activeTabName == "cheats")
	ui.movePage.Visible = (activeTabName == "move")
	ui.aiPage.Visible = (activeTabName == "ai")
	ui.toolsPage.Visible = (activeTabName == "tools")
	ui.infoPage.Visible = (activeTabName == "info")
	ui.settingsPage.Visible = (activeTabName == "settings")

	local allTabs = {
		{ btn = ui.saversTabBtn, key = "savers", page = ui.saversPage },
		{ btn = ui.cheatsTabBtn, key = "cheats", page = ui.cheatsPage },
		{ btn = ui.moveTabBtn, key = "move", page = ui.movePage },
		{ btn = ui.aiTabBtn, key = "ai", page = ui.aiPage },
		{ btn = ui.toolsTabBtn, key = "tools", page = ui.toolsPage },
		{ btn = ui.infoTabBtn, key = "info", page = ui.infoPage },
		{ btn = ui.settingsTabBtn, key = "settings", page = ui.settingsPage }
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

ui.saversTabBtn.MouseButton1Click:Connect(function() animateButtonPress(ui.saversTabBtn); selectTab("savers") end)
ui.cheatsTabBtn.MouseButton1Click:Connect(function() animateButtonPress(ui.cheatsTabBtn); selectTab("cheats") end)
ui.moveTabBtn.MouseButton1Click:Connect(function() animateButtonPress(ui.moveTabBtn); selectTab("move") end)
ui.aiTabBtn.MouseButton1Click:Connect(function() animateButtonPress(ui.aiTabBtn); selectTab("ai") end)
ui.toolsTabBtn.MouseButton1Click:Connect(function() animateButtonPress(ui.toolsTabBtn); selectTab("tools") end)
ui.infoTabBtn.MouseButton1Click:Connect(function() animateButtonPress(ui.infoTabBtn); selectTab("info") end)
ui.settingsTabBtn.MouseButton1Click:Connect(function() animateButtonPress(ui.settingsTabBtn); selectTab("settings") end)

do
	local statsCard = Instance.new("Frame")
	statsCard.Size = UDim2.new(1, 0, 0, 50)
	statsCard.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
	statsCard.BorderSizePixel = 0
	safeSetParent(statsCard, ui.saversPage)
	addCorner(statsCard, 10)
	addStroke(statsCard, Color3.fromRGB(52, 62, 86), 1)

	ui.pingPlayersLabel = Instance.new("TextLabel")
	ui.pingPlayersLabel.Size = UDim2.new(1, -14, 0, 20)
	ui.pingPlayersLabel.Position = UDim2.new(0, 8, 0, 4)
	ui.pingPlayersLabel.BackgroundTransparency = 1
	ui.pingPlayersLabel.Text = ""
	ui.pingPlayersLabel.TextColor3 = Color3.fromRGB(115, 232, 168)
	ui.pingPlayersLabel.TextSize = 11
	ui.pingPlayersLabel.Font = Enum.Font.GothamBold
	ui.pingPlayersLabel.TextXAlignment = Enum.TextXAlignment.Left
	safeSetParent(ui.pingPlayersLabel, statsCard)

	ui.serverInfoLabel = Instance.new("TextLabel")
	ui.serverInfoLabel.Size = UDim2.new(1, -14, 0, 18)
	ui.serverInfoLabel.Position = UDim2.new(0, 8, 0, 26)
	ui.serverInfoLabel.BackgroundTransparency = 1
	ui.serverInfoLabel.Text = "Place: " .. tostring(game.PlaceId)
	ui.serverInfoLabel.TextColor3 = Color3.fromRGB(178, 192, 222)
	ui.serverInfoLabel.TextSize = 10
	ui.serverInfoLabel.Font = Enum.Font.Gotham
	ui.serverInfoLabel.TextXAlignment = Enum.TextXAlignment.Left
	ui.serverInfoLabel.TextTruncate = Enum.TextTruncate.AtEnd
	safeSetParent(ui.serverInfoLabel, statsCard)

	local searchBar = Instance.new("Frame")
	searchBar.Size = UDim2.new(1, 0, 0, 32)
	searchBar.Position = UDim2.new(0, 0, 0, 54)
	searchBar.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
	searchBar.BorderSizePixel = 0
	safeSetParent(searchBar, ui.saversPage)
	addCorner(searchBar, 8)
	addStroke(searchBar, Color3.fromRGB(48, 57, 78), 1)

	ui.playerLookupBox = Instance.new("TextBox")
	ui.playerLookupBox.Size = UDim2.new(0.67, -6, 1, -6)
	ui.playerLookupBox.Position = UDim2.new(0, 4, 0, 3)
	ui.playerLookupBox.BackgroundColor3 = Color3.fromRGB(16, 19, 26)
	ui.playerLookupBox.BorderSizePixel = 0
	ui.playerLookupBox.Text = ""
	ui.playerLookupBox.PlaceholderText = ""
	ui.playerLookupBox.PlaceholderColor3 = Color3.fromRGB(125, 140, 170)
	ui.playerLookupBox.TextColor3 = Color3.fromRGB(245, 248, 255)
	ui.playerLookupBox.TextSize = 10
	ui.playerLookupBox.Font = Enum.Font.Gotham
	ui.playerLookupBox.TextXAlignment = Enum.TextXAlignment.Left
	ui.playerLookupBox.ClearTextOnFocus = false
	safeSetParent(ui.playerLookupBox, searchBar)
	addCorner(ui.playerLookupBox, 6)

	ui.playerClearSearchBtn = Instance.new("TextButton")
	ui.playerClearSearchBtn.Size = UDim2.new(0.08, -2, 1, -6)
	ui.playerClearSearchBtn.Position = UDim2.new(0.68, 0, 0, 3)
	ui.playerClearSearchBtn.BackgroundColor3 = Color3.fromRGB(48, 54, 70)
	ui.playerClearSearchBtn.BorderSizePixel = 0
	ui.playerClearSearchBtn.Text = "×"
	ui.playerClearSearchBtn.TextColor3 = Color3.fromRGB(225, 232, 248)
	ui.playerClearSearchBtn.TextSize = 13
	ui.playerClearSearchBtn.Font = Enum.Font.GothamBold
	safeSetParent(ui.playerClearSearchBtn, searchBar)
	addCorner(ui.playerClearSearchBtn, 6)

	ui.playerFindBtn = Instance.new("TextButton")
	ui.playerFindBtn.Size = UDim2.new(0.22, -4, 1, -6)
	ui.playerFindBtn.Position = UDim2.new(0.77, 0, 0, 3)
	ui.playerFindBtn.BackgroundColor3 = Color3.fromRGB(56, 108, 228)
	ui.playerFindBtn.BorderSizePixel = 0
	ui.playerFindBtn.Text = ""
	ui.playerFindBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	ui.playerFindBtn.TextSize = 9
	ui.playerFindBtn.Font = Enum.Font.GothamBold
	safeSetParent(ui.playerFindBtn, searchBar)
	addCorner(ui.playerFindBtn, 6)

	ui.playerResultCard = Instance.new("Frame")
	ui.playerResultCard.Size = UDim2.new(1, 0, 0, 62)
	ui.playerResultCard.Position = UDim2.new(0, 0, 0, 90)
	ui.playerResultCard.BackgroundColor3 = Color3.fromRGB(27, 33, 46)
	ui.playerResultCard.BorderSizePixel = 0
	ui.playerResultCard.Visible = false
	safeSetParent(ui.playerResultCard, ui.saversPage)
	addCorner(ui.playerResultCard, 9)
	ui.playerCardStroke = addStroke(ui.playerResultCard, Color3.fromRGB(70, 92, 138), 1.2)

	ui.playerAvatarImg = Instance.new("ImageLabel")
	ui.playerAvatarImg.Size = UDim2.new(0, 48, 0, 48)
	ui.playerAvatarImg.Position = UDim2.new(0, 7, 0.5, -24)
	ui.playerAvatarImg.BackgroundColor3 = Color3.fromRGB(18, 22, 30)
	ui.playerAvatarImg.BorderSizePixel = 0
	ui.playerAvatarImg.Image = ""
	safeSetParent(ui.playerAvatarImg, ui.playerResultCard)
	addCorner(ui.playerAvatarImg, 9)
	addStroke(ui.playerAvatarImg, Color3.fromRGB(82, 134, 245), 1)

	ui.playerNameLbl = Instance.new("TextLabel")
	ui.playerNameLbl.Size = UDim2.new(0.44, -6, 0, 22)
	ui.playerNameLbl.Position = UDim2.new(0, 61, 0, 8)
	ui.playerNameLbl.BackgroundTransparency = 1
	ui.playerNameLbl.Text = ""
	ui.playerNameLbl.TextColor3 = Color3.fromRGB(245, 248, 255)
	ui.playerNameLbl.TextSize = 10
	ui.playerNameLbl.Font = Enum.Font.GothamBold
	ui.playerNameLbl.TextXAlignment = Enum.TextXAlignment.Left
	ui.playerNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
	safeSetParent(ui.playerNameLbl, ui.playerResultCard)

	ui.playerServerStatusLbl = Instance.new("TextLabel")
	ui.playerServerStatusLbl.Size = UDim2.new(0.44, -6, 0, 20)
	ui.playerServerStatusLbl.Position = UDim2.new(0, 61, 0, 32)
	ui.playerServerStatusLbl.BackgroundTransparency = 1
	ui.playerServerStatusLbl.Text = ""
	ui.playerServerStatusLbl.TextColor3 = Color3.fromRGB(115, 232, 168)
	ui.playerServerStatusLbl.TextSize = 9
	ui.playerServerStatusLbl.Font = Enum.Font.GothamSemibold
	ui.playerServerStatusLbl.TextXAlignment = Enum.TextXAlignment.Left
	ui.playerServerStatusLbl.TextTruncate = Enum.TextTruncate.AtEnd
	safeSetParent(ui.playerServerStatusLbl, ui.playerResultCard)

	ui.playerJoinBtn = Instance.new("TextButton")
	ui.playerJoinBtn.Size = UDim2.new(0.28, -4, 0, 36)
	ui.playerJoinBtn.Position = UDim2.new(0.71, 0, 0.5, -18)
	ui.playerJoinBtn.BackgroundColor3 = Color3.fromRGB(45, 145, 95)
	ui.playerJoinBtn.BorderSizePixel = 0
	ui.playerJoinBtn.Text = ""
	ui.playerJoinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	ui.playerJoinBtn.TextSize = 8
	ui.playerJoinBtn.Font = Enum.Font.GothamBold
	safeSetParent(ui.playerJoinBtn, ui.playerResultCard)
	addCorner(ui.playerJoinBtn, 7)

	ui.actionBar = Instance.new("Frame")
	ui.actionBar.Size = UDim2.new(1, 0, 0, 30)
	ui.actionBar.Position = UDim2.new(0, 0, 0, 90)
	ui.actionBar.BackgroundTransparency = 1
	safeSetParent(ui.actionBar, ui.saversPage)

	local function makeQuickBtn(color3, xScale, wScale)
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(wScale, -4, 1, 0)
		b.Position = UDim2.new(xScale, 2, 0, 0)
		b.BackgroundColor3 = color3
		b.BorderSizePixel = 0
		b.Text = ""
		b.TextColor3 = Color3.fromRGB(255, 255, 255)
		b.TextSize = 9
		b.Font = Enum.Font.GothamBold
		safeSetParent(b, ui.actionBar)
		addCorner(b, 8)
		return b
	end

	ui.refreshBtn = makeQuickBtn(Color3.fromRGB(42, 134, 92), 0, 0.25)
	ui.zeroNineBtn = makeQuickBtn(Color3.fromRGB(52, 122, 210), 0.25, 0.25)
	ui.tpPlayerBtn = makeQuickBtn(Color3.fromRGB(168, 112, 36), 0.50, 0.25)
	ui.escapeBtn = makeQuickBtn(Color3.fromRGB(182, 48, 72), 0.75, 0.25)
end

ui.statusLabel = Instance.new("TextLabel")
ui.statusLabel.Size = UDim2.new(1, 0, 0, 18)
ui.statusLabel.Position = UDim2.new(0, 0, 0, 124)
ui.statusLabel.BackgroundTransparency = 1
ui.statusLabel.Text = ""
ui.statusLabel.TextColor3 = Color3.fromRGB(228, 192, 114)
ui.statusLabel.TextSize = 10
ui.statusLabel.Font = Enum.Font.GothamSemibold
ui.statusLabel.TextXAlignment = Enum.TextXAlignment.Left
ui.statusLabel.TextTruncate = Enum.TextTruncate.AtEnd
safeSetParent(ui.statusLabel, ui.saversPage)

ui.saversScroll = Instance.new("ScrollingFrame")
ui.saversScroll.Size = UDim2.new(1, 0, 1, -144)
ui.saversScroll.Position = UDim2.new(0, 0, 0, 144)
ui.saversScroll.BackgroundColor3 = Color3.fromRGB(22, 26, 35)
ui.saversScroll.BackgroundTransparency = 0.15
ui.saversScroll.BorderSizePixel = 0
ui.saversScroll.ScrollBarThickness = 4
ui.saversScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
safeSetParent(ui.saversScroll, ui.saversPage)
addCorner(ui.saversScroll, 10)

local function syncSaversLayoutPositions()
	if ui.playerResultCard.Visible then
		ui.actionBar.Position = UDim2.new(0, 0, 0, 156)
		ui.statusLabel.Position = UDim2.new(0, 0, 0, 190)
		ui.saversScroll.Position = UDim2.new(0, 0, 0, 210)
		ui.saversScroll.Size = UDim2.new(1, 0, 1, -210)
	else
		ui.actionBar.Position = UDim2.new(0, 0, 0, 90)
		ui.statusLabel.Position = UDim2.new(0, 0, 0, 124)
		ui.saversScroll.Position = UDim2.new(0, 0, 0, 144)
		ui.saversScroll.Size = UDim2.new(1, 0, 1, -144)
	end
end

ui.scrollLayout = Instance.new("UIListLayout")
ui.scrollLayout.Padding = UDim.new(0, 6)
safeSetParent(ui.scrollLayout, ui.saversScroll)

do
	local scrollPadding = Instance.new("UIPadding")
	scrollPadding.PaddingTop = UDim.new(0, 6)
	scrollPadding.PaddingBottom = UDim.new(0, 6)
	scrollPadding.PaddingLeft = UDim.new(0, 6)
	scrollPadding.PaddingRight = UDim.new(0, 6)
	safeSetParent(scrollPadding, ui.saversScroll)
end

ui.cheatStatusLabel = Instance.new("TextLabel")
ui.cheatStatusLabel.Size = UDim2.new(1, 0, 0, 20)
ui.cheatStatusLabel.Position = UDim2.new(0, 0, 0, 0)
ui.cheatStatusLabel.BackgroundTransparency = 1
ui.cheatStatusLabel.Text = ""
ui.cheatStatusLabel.TextColor3 = Color3.fromRGB(228, 192, 114)
ui.cheatStatusLabel.TextSize = 10
ui.cheatStatusLabel.Font = Enum.Font.GothamBold
ui.cheatStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
safeSetParent(ui.cheatStatusLabel, ui.cheatsPage)

ui.cheatsScroll = Instance.new("ScrollingFrame")
ui.cheatsScroll.Size = UDim2.new(1, 0, 1, -24)
ui.cheatsScroll.Position = UDim2.new(0, 0, 0, 24)
ui.cheatsScroll.BackgroundTransparency = 1
ui.cheatsScroll.BorderSizePixel = 0
ui.cheatsScroll.ScrollBarThickness = 4
ui.cheatsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
safeSetParent(ui.cheatsScroll, ui.cheatsPage)

ui.cheatsLayout = Instance.new("UIListLayout")
ui.cheatsLayout.Padding = UDim.new(0, 7)
safeSetParent(ui.cheatsLayout, ui.cheatsScroll)

ui.moveScroll = Instance.new("ScrollingFrame")
ui.moveScroll.Size = UDim2.new(1, 0, 1, 0)
ui.moveScroll.BackgroundTransparency = 1
ui.moveScroll.BorderSizePixel = 0
ui.moveScroll.ScrollBarThickness = 4
ui.moveScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
safeSetParent(ui.moveScroll, ui.movePage)

ui.moveLayout = Instance.new("UIListLayout")
ui.moveLayout.Padding = UDim.new(0, 7)
safeSetParent(ui.moveLayout, ui.moveScroll)

do
	local aiHeaderCard = Instance.new("Frame")
	aiHeaderCard.Size = UDim2.new(1, 0, 0, 46)
	aiHeaderCard.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
	aiHeaderCard.BorderSizePixel = 0
	safeSetParent(aiHeaderCard, ui.aiPage)
	addCorner(aiHeaderCard, 10)

	ui.aiTitleLabel = Instance.new("TextLabel")
	ui.aiTitleLabel.Size = UDim2.new(1, -16, 0, 20)
	ui.aiTitleLabel.Position = UDim2.new(0, 10, 0, 4)
	ui.aiTitleLabel.BackgroundTransparency = 1
	ui.aiTitleLabel.Text = ""
	ui.aiTitleLabel.TextColor3 = Color3.fromRGB(242, 246, 255)
	ui.aiTitleLabel.TextSize = 12
	ui.aiTitleLabel.Font = Enum.Font.GothamBold
	ui.aiTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	safeSetParent(ui.aiTitleLabel, aiHeaderCard)

	ui.aiHintLabel = Instance.new("TextLabel")
	ui.aiHintLabel.Size = UDim2.new(1, -16, 0, 18)
	ui.aiHintLabel.Position = UDim2.new(0, 10, 0, 24)
	ui.aiHintLabel.BackgroundTransparency = 1
	ui.aiHintLabel.Text = ""
	ui.aiHintLabel.TextColor3 = Color3.fromRGB(168, 182, 210)
	ui.aiHintLabel.TextSize = 10
	ui.aiHintLabel.Font = Enum.Font.Gotham
	ui.aiHintLabel.TextXAlignment = Enum.TextXAlignment.Left
	ui.aiHintLabel.TextTruncate = Enum.TextTruncate.AtEnd
	safeSetParent(ui.aiHintLabel, aiHeaderCard)

	local quickPromptsRow = Instance.new("Frame")
	quickPromptsRow.Name = "QuickPromptsRow"
	quickPromptsRow.Size = UDim2.new(1, 0, 0, 28)
	quickPromptsRow.Position = UDim2.new(0, 0, 0, 50)
	quickPromptsRow.BackgroundTransparency = 1
	safeSetParent(quickPromptsRow, ui.aiPage)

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
		addCorner(btn, 7)
		return btn
	end

	ui.qBtn1 = makeQuickAskBtn(0, 0.26)
	ui.qBtn2 = makeQuickAskBtn(0.26, 0.26)
	ui.qBtn3 = makeQuickAskBtn(0.52, 0.26)
	ui.qClearBtn = makeQuickAskBtn(0.78, 0.22)
	ui.qClearBtn.BackgroundColor3 = Color3.fromRGB(120, 48, 62)
end

ui.aiChatScroll = Instance.new("ScrollingFrame")
ui.aiChatScroll.Size = UDim2.new(1, 0, 1, -128)
ui.aiChatScroll.Position = UDim2.new(0, 0, 0, 82)
ui.aiChatScroll.BackgroundColor3 = Color3.fromRGB(22, 26, 35)
ui.aiChatScroll.BackgroundTransparency = 0.1
ui.aiChatScroll.BorderSizePixel = 0
ui.aiChatScroll.ScrollBarThickness = 4
ui.aiChatScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
safeSetParent(ui.aiChatScroll, ui.aiPage)
addCorner(ui.aiChatScroll, 10)

ui.aiChatLayout = Instance.new("UIListLayout")
ui.aiChatLayout.Padding = UDim.new(0, 6)
safeSetParent(ui.aiChatLayout, ui.aiChatScroll)

do
	local aiChatPadding = Instance.new("UIPadding")
	aiChatPadding.PaddingTop = UDim.new(0, 6)
	aiChatPadding.PaddingBottom = UDim.new(0, 6)
	aiChatPadding.PaddingLeft = UDim.new(0, 6)
	aiChatPadding.PaddingRight = UDim.new(0, 6)
	safeSetParent(aiChatPadding, ui.aiChatScroll)

	local aiInputBar = Instance.new("Frame")
	aiInputBar.Size = UDim2.new(1, 0, 0, 38)
	aiInputBar.Position = UDim2.new(0, 0, 1, -40)
	aiInputBar.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
	aiInputBar.BorderSizePixel = 0
	safeSetParent(aiInputBar, ui.aiPage)
	addCorner(aiInputBar, 9)

	ui.aiInputBox = Instance.new("TextBox")
	ui.aiInputBox.Size = UDim2.new(0.72, -8, 1, -6)
	ui.aiInputBox.Position = UDim2.new(0, 6, 0, 3)
	ui.aiInputBox.BackgroundColor3 = Color3.fromRGB(16, 19, 26)
	ui.aiInputBox.BorderSizePixel = 0
	ui.aiInputBox.Text = ""
	ui.aiInputBox.PlaceholderText = ""
	ui.aiInputBox.PlaceholderColor3 = Color3.fromRGB(125, 140, 170)
	ui.aiInputBox.TextColor3 = Color3.fromRGB(245, 248, 255)
	ui.aiInputBox.TextSize = 11
	ui.aiInputBox.Font = Enum.Font.Gotham
	ui.aiInputBox.TextXAlignment = Enum.TextXAlignment.Left
	ui.aiInputBox.ClearTextOnFocus = false
	safeSetParent(ui.aiInputBox, aiInputBar)
	addCorner(ui.aiInputBox, 7)

	ui.aiSendBtn = Instance.new("TextButton")
	ui.aiSendBtn.Size = UDim2.new(0.26, -4, 1, -6)
	ui.aiSendBtn.Position = UDim2.new(0.73, 0, 0, 3)
	ui.aiSendBtn.BackgroundColor3 = Color3.fromRGB(56, 108, 228)
	ui.aiSendBtn.BorderSizePixel = 0
	ui.aiSendBtn.Text = ""
	ui.aiSendBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	ui.aiSendBtn.TextSize = 10
	ui.aiSendBtn.Font = Enum.Font.GothamBold
	safeSetParent(ui.aiSendBtn, aiInputBar)
	addCorner(ui.aiSendBtn, 7)
end

ui.toolsScroll = Instance.new("ScrollingFrame")
ui.toolsScroll.Size = UDim2.new(1, 0, 1, 0)
ui.toolsScroll.BackgroundTransparency = 1
ui.toolsScroll.BorderSizePixel = 0
ui.toolsScroll.ScrollBarThickness = 4
ui.toolsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
safeSetParent(ui.toolsScroll, ui.toolsPage)

ui.toolsLayout = Instance.new("UIListLayout")
ui.toolsLayout.Padding = UDim.new(0, 8)
safeSetParent(ui.toolsLayout, ui.toolsScroll)

local function createToolActionCard(heightPx, withBtn)
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, -6, 0, heightPx)
	card.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
	card.BorderSizePixel = 0
	safeSetParent(card, ui.toolsScroll)
	addCorner(card, 10)
	addStroke(card, Color3.fromRGB(48, 57, 78), 1)

	local tLbl = Instance.new("TextLabel")
	tLbl.Size = withBtn and UDim2.new(0.67, -8, 0, 20) or UDim2.new(1, -18, 0, 20)
	tLbl.Position = UDim2.new(0, 10, 0, 6)
	tLbl.BackgroundTransparency = 1
	tLbl.Text = ""
	tLbl.TextColor3 = Color3.fromRGB(242, 246, 255)
	tLbl.TextSize = 11
	tLbl.Font = Enum.Font.GothamBold
	tLbl.TextXAlignment = Enum.TextXAlignment.Left
	safeSetParent(tLbl, card)

	local dLbl = Instance.new("TextLabel")
	dLbl.Size = withBtn and UDim2.new(0.67, -8, 0, 40) or UDim2.new(1, -18, 0, 22)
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

	local actBtn = nil
	if withBtn then
		actBtn = Instance.new("TextButton")
		actBtn.Size = UDim2.new(0.29, -4, 0, 34)
		actBtn.Position = UDim2.new(0.70, 0, 0.5, -17)
		actBtn.BackgroundColor3 = Color3.fromRGB(56, 108, 228)
		actBtn.BorderSizePixel = 0
		actBtn.Text = ""
		actBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		actBtn.TextSize = 9
		actBtn.Font = Enum.Font.GothamBold
		safeSetParent(actBtn, card)
		addCorner(actBtn, 8)
	end

	return tLbl, dLbl, actBtn
end

ui.toolsHeadTitle, ui.toolsHeadDesc = createToolActionCard(56, false)
ui.camFixTitle, ui.camFixDesc, ui.camFixBtn = createToolActionCard(74, true)
ui.safeDashToolTitle, ui.safeDashToolDesc, ui.safeDashToolBtn = createToolActionCard(74, true)
ui.diagReportTitle, ui.diagReportDesc, ui.diagReportBtn = createToolActionCard(74, true)

ui.infoScroll = Instance.new("ScrollingFrame")
ui.infoScroll.Size = UDim2.new(1, 0, 1, 0)
ui.infoScroll.BackgroundTransparency = 1
ui.infoScroll.BorderSizePixel = 0
ui.infoScroll.ScrollBarThickness = 4
ui.infoScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
safeSetParent(ui.infoScroll, ui.infoPage)

ui.infoLayout = Instance.new("UIListLayout")
ui.infoLayout.Padding = UDim.new(0, 8)
safeSetParent(ui.infoLayout, ui.infoScroll)

local function createInfoSectionCard(heightPx)
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, -6, 0, heightPx)
	card.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
	card.BorderSizePixel = 0
	safeSetParent(card, ui.infoScroll)
	addCorner(card, 10)
	addStroke(card, Color3.fromRGB(48, 57, 78), 1)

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

ui.infoTopTitle, ui.infoTopDesc = createInfoSectionCard(56)
ui.infoHotkeysTitle, ui.infoHotkeysBody = createInfoSectionCard(96)
ui.infoSafeTitle, ui.infoSafeBody = createInfoSectionCard(86)
ui.infoTipsTitle, ui.infoTipsBody = createInfoSectionCard(86)

ui.settingsScroll = Instance.new("ScrollingFrame")
ui.settingsScroll.Size = UDim2.new(1, 0, 1, 0)
ui.settingsScroll.BackgroundTransparency = 1
ui.settingsScroll.BorderSizePixel = 0
ui.settingsScroll.ScrollBarThickness = 4
ui.settingsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
safeSetParent(ui.settingsScroll, ui.settingsPage)

ui.settingsLayout = Instance.new("UIListLayout")
ui.settingsLayout.Padding = UDim.new(0, 8)
safeSetParent(ui.settingsLayout, ui.settingsScroll)

local function createToggleCard(parentFrame, heightPx)
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, -6, 0, heightPx or 74)
	card.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
	card.BorderSizePixel = 0
	safeSetParent(card, parentFrame)
	addCorner(card, 10)
	local stroke = addStroke(card, Color3.fromRGB(48, 57, 78), 1)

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
	addCorner(btn, 8)

	return {
		btn = btn,
		title = title,
		desc = desc,
		card = card,
		stroke = stroke
	}
end

local cards = {
	autoGui = createToggleCard(ui.cheatsScroll),
	autoPickup = createToggleCard(ui.cheatsScroll),
	autoSteal = createToggleCard(ui.cheatsScroll),
	eggEsp = createToggleCard(ui.cheatsScroll),
	antiAfk = createToggleCard(ui.cheatsScroll),
	aimbot = createToggleCard(ui.cheatsScroll),
	esp = createToggleCard(ui.cheatsScroll),
	antiKb = createToggleCard(ui.cheatsScroll),
	antiKill = createToggleCard(ui.cheatsScroll),
	antiBoss = createToggleCard(ui.cheatsScroll),
	fly = createToggleCard(ui.moveScroll),
	noclip = createToggleCard(ui.moveScroll),
	speedJump = createToggleCard(ui.moveScroll),
	dash = createToggleCard(ui.moveScroll),
	baseTp = createToggleCard(ui.moveScroll),
	reset = createToggleCard(ui.settingsScroll, 66)
}

do
	local speedBox = Instance.new("Frame")
	speedBox.Size = UDim2.new(1, -6, 0, 50)
	speedBox.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
	speedBox.BorderSizePixel = 0
	safeSetParent(speedBox, ui.moveScroll)
	addCorner(speedBox, 10)

	ui.flySpeedLabel = Instance.new("TextLabel")
	ui.flySpeedLabel.Size = UDim2.new(0.54, -8, 1, 0)
	ui.flySpeedLabel.Position = UDim2.new(0, 10, 0, 0)
	ui.flySpeedLabel.BackgroundTransparency = 1
	ui.flySpeedLabel.Text = ""
	ui.flySpeedLabel.TextColor3 = Color3.fromRGB(226, 236, 255)
	ui.flySpeedLabel.TextSize = 12
	ui.flySpeedLabel.Font = Enum.Font.GothamBold
	ui.flySpeedLabel.TextXAlignment = Enum.TextXAlignment.Left
	safeSetParent(ui.flySpeedLabel, speedBox)

	ui.speedDownBtn = Instance.new("TextButton")
	ui.speedDownBtn.Size = UDim2.new(0.2, -4, 0, 32)
	ui.speedDownBtn.Position = UDim2.new(0.56, 0, 0.5, -16)
	ui.speedDownBtn.BackgroundColor3 = Color3.fromRGB(48, 54, 70)
	ui.speedDownBtn.BorderSizePixel = 0
	ui.speedDownBtn.Text = "-6"
	ui.speedDownBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	ui.speedDownBtn.TextSize = 11
	ui.speedDownBtn.Font = Enum.Font.GothamBold
	safeSetParent(ui.speedDownBtn, speedBox)
	addCorner(ui.speedDownBtn, 7)

	ui.speedUpBtn = Instance.new("TextButton")
	ui.speedUpBtn.Size = UDim2.new(0.2, -4, 0, 32)
	ui.speedUpBtn.Position = UDim2.new(0.78, 0, 0.5, -16)
	ui.speedUpBtn.BackgroundColor3 = Color3.fromRGB(56, 108, 228)
	ui.speedUpBtn.BorderSizePixel = 0
	ui.speedUpBtn.Text = "+6"
	ui.speedUpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	ui.speedUpBtn.TextSize = 11
	ui.speedUpBtn.Font = Enum.Font.GothamBold
	safeSetParent(ui.speedUpBtn, speedBox)
	addCorner(ui.speedUpBtn, 7)

	local langCard = Instance.new("Frame")
	langCard.Size = UDim2.new(1, -6, 0, 84)
	langCard.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
	langCard.BorderSizePixel = 0
	safeSetParent(langCard, ui.settingsScroll)
	addCorner(langCard, 10)

	ui.langTitle = Instance.new("TextLabel")
	ui.langTitle.Size = UDim2.new(1, -20, 0, 20)
	ui.langTitle.Position = UDim2.new(0, 10, 0, 6)
	ui.langTitle.BackgroundTransparency = 1
	ui.langTitle.Text = ""
	ui.langTitle.TextColor3 = Color3.fromRGB(242, 246, 255)
	ui.langTitle.TextSize = 12
	ui.langTitle.Font = Enum.Font.GothamBold
	ui.langTitle.TextXAlignment = Enum.TextXAlignment.Left
	safeSetParent(ui.langTitle, langCard)

	ui.langDesc = Instance.new("TextLabel")
	ui.langDesc.Size = UDim2.new(1, -20, 0, 18)
	ui.langDesc.Position = UDim2.new(0, 10, 0, 26)
	ui.langDesc.BackgroundTransparency = 1
	ui.langDesc.Text = ""
	ui.langDesc.TextColor3 = Color3.fromRGB(168, 182, 210)
	ui.langDesc.TextSize = 10
	ui.langDesc.Font = Enum.Font.Gotham
	ui.langDesc.TextXAlignment = Enum.TextXAlignment.Left
	ui.langDesc.TextTruncate = Enum.TextTruncate.AtEnd
	safeSetParent(ui.langDesc, langCard)

	ui.ukLangBtn = Instance.new("TextButton")
	ui.ukLangBtn.Size = UDim2.new(0.47, -4, 0, 28)
	ui.ukLangBtn.Position = UDim2.new(0.02, 0, 0, 48)
	ui.ukLangBtn.BackgroundColor3 = Color3.fromRGB(56, 108, 228)
	ui.ukLangBtn.BorderSizePixel = 0
	ui.ukLangBtn.Text = "УКРАЇНСЬКА (UKR)"
	ui.ukLangBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	ui.ukLangBtn.TextSize = 10
	ui.ukLangBtn.Font = Enum.Font.GothamBold
	safeSetParent(ui.ukLangBtn, langCard)
	addCorner(ui.ukLangBtn, 7)

	ui.enLangBtn = Instance.new("TextButton")
	ui.enLangBtn.Size = UDim2.new(0.47, -4, 0, 28)
	ui.enLangBtn.Position = UDim2.new(0.51, 0, 0, 48)
	ui.enLangBtn.BackgroundColor3 = Color3.fromRGB(48, 54, 70)
	ui.enLangBtn.BorderSizePixel = 0
	ui.enLangBtn.Text = "ENGLISH (ENG)"
	ui.enLangBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	ui.enLangBtn.TextSize = 10
	ui.enLangBtn.Font = Enum.Font.GothamBold
	safeSetParent(ui.enLangBtn, langCard)
	addCorner(ui.enLangBtn, 7)

	local themeCard = Instance.new("Frame")
	themeCard.Size = UDim2.new(1, -6, 0, 116)
	themeCard.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
	themeCard.BorderSizePixel = 0
	safeSetParent(themeCard, ui.settingsScroll)
	addCorner(themeCard, 10)

	ui.themeTitle = Instance.new("TextLabel")
	ui.themeTitle.Size = UDim2.new(1, -20, 0, 20)
	ui.themeTitle.Position = UDim2.new(0, 10, 0, 6)
	ui.themeTitle.BackgroundTransparency = 1
	ui.themeTitle.Text = ""
	ui.themeTitle.TextColor3 = Color3.fromRGB(242, 246, 255)
	ui.themeTitle.TextSize = 12
	ui.themeTitle.Font = Enum.Font.GothamBold
	ui.themeTitle.TextXAlignment = Enum.TextXAlignment.Left
	safeSetParent(ui.themeTitle, themeCard)

	ui.themeDesc = Instance.new("TextLabel")
	ui.themeDesc.Size = UDim2.new(1, -20, 0, 18)
	ui.themeDesc.Position = UDim2.new(0, 10, 0, 26)
	ui.themeDesc.BackgroundTransparency = 1
	ui.themeDesc.Text = ""
	ui.themeDesc.TextColor3 = Color3.fromRGB(168, 182, 210)
	ui.themeDesc.TextSize = 10
	ui.themeDesc.Font = Enum.Font.Gotham
	ui.themeDesc.TextXAlignment = Enum.TextXAlignment.Left
	ui.themeDesc.TextTruncate = Enum.TextTruncate.AtEnd
	safeSetParent(ui.themeDesc, themeCard)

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
		addCorner(b, 7)
		return b
	end

	ui.blueThemeBtn = makeThemeSwatchBtn(0.02, 48, Color3.fromRGB(56, 108, 228))
	ui.redThemeBtn = makeThemeSwatchBtn(0.51, 48, Color3.fromRGB(185, 58, 82))
	ui.emeraldThemeBtn = makeThemeSwatchBtn(0.02, 81, Color3.fromRGB(40, 148, 102))
	ui.purpleThemeBtn = makeThemeSwatchBtn(0.51, 81, Color3.fromRGB(124, 72, 206))
end

ui.footerBar = Instance.new("Frame")
ui.footerBar.Size = UDim2.new(1, -20, 0, 22)
ui.footerBar.Position = UDim2.new(0, 10, 1, -26)
ui.footerBar.BackgroundTransparency = 1
safeSetParent(ui.footerBar, ui.mainFrame)

ui.footerLabel = Instance.new("TextLabel")
ui.footerLabel.Size = UDim2.new(1, 0, 1, 0)
ui.footerLabel.BackgroundTransparency = 1
ui.footerLabel.Text = ""
ui.footerLabel.TextColor3 = Color3.fromRGB(132, 148, 180)
ui.footerLabel.TextSize = 10
ui.footerLabel.Font = Enum.Font.GothamMedium
ui.footerLabel.TextXAlignment = Enum.TextXAlignment.Center
safeSetParent(ui.footerLabel, ui.footerBar)

task.wait()
ui.cheatsScroll.CanvasSize = UDim2.new(0, 0, 0, ui.cheatsLayout.AbsoluteContentSize.Y + 10)
ui.moveScroll.CanvasSize = UDim2.new(0, 0, 0, ui.moveLayout.AbsoluteContentSize.Y + 10)
ui.toolsScroll.CanvasSize = UDim2.new(0, 0, 0, ui.toolsLayout.AbsoluteContentSize.Y + 10)
ui.infoScroll.CanvasSize = UDim2.new(0, 0, 0, ui.infoLayout.AbsoluteContentSize.Y + 10)
ui.settingsScroll.CanvasSize = UDim2.new(0, 0, 0, ui.settingsLayout.AbsoluteContentSize.Y + 10)

local state = {
	autoShowGui = false,
	autoPickup = false,
	autoSteal = false,
	eggEsp = false,
	antiAfk = false,
	speedJump = false,
	noclip = false,
	aimbot = false,
	esp = false,
	fly = false,
	antiKb = false,
	antiKill = false,
	antiBoss = false,
	flySpeed = math.clamp(tonumber(savedConfig.flySpeed) or 36, 18, 60),
	walkSpeed = math.clamp(tonumber(savedConfig.walkSpeed) or 22, 16, 26),
	jumpPower = math.clamp(tonumber(savedConfig.jumpPower) or 56, 50, 62)
}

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
		autoPickup = state.autoPickup,
		autoSteal = state.autoSteal,
		eggEsp = state.eggEsp,
		antiAfk = state.antiAfk,
		speedJump = state.speedJump,
		noclip = state.noclip,
		aimbot = state.aimbot,
		esp = state.esp,
		fly = state.fly,
		antiKb = state.antiKb,
		antiKill = state.antiKill,
		antiBoss = state.antiBoss,
		flySpeed = state.flySpeed,
		walkSpeed = state.walkSpeed,
		jumpPower = state.jumpPower,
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
	if ui.gui and ui.gui.Parent then
		ui.reopenBtn.Visible = false
		ui.mainFrame.Visible = true
	end
end

local function setToggleVisual(cardObj, isEnabled)
	if not cardObj or not cardObj.btn then
		return
	end
	local targetColor = isEnabled and Color3.fromRGB(45, 152, 98) or Color3.fromRGB(52, 59, 75)
	TweenService:Create(
		cardObj.btn,
		TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ BackgroundColor3 = targetColor }
	):Play()
	cardObj.btn.Text = isEnabled and tr("on") or tr("off")

	if cardObj.card then
		TweenService:Create(
			cardObj.card,
			TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ BackgroundColor3 = isEnabled and Color3.fromRGB(27, 36, 44) or Color3.fromRGB(24, 28, 38) }
		):Play()
	end
	if cardObj.stroke then
		TweenService:Create(
			cardObj.stroke,
			TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Color = isEnabled and Color3.fromRGB(52, 186, 128) or Color3.fromRGB(48, 57, 78) }
		):Play()
	end
end

local foundTargetData = nil

local function refreshAllTextsAndTheme()
	local th = themes[currentThemeKey] or themes.blue
	TweenService:Create(ui.accentLine, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundColor3 = th.accent }):Play()
	TweenService:Create(ui.mainStroke, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Color = th.stroke }):Play()
	ui.reopenStroke.Color = th.accent
	ui.loadCardStroke.Color = th.accent
	ui.progressFill.BackgroundColor3 = th.accent
	ui.aiSendBtn.BackgroundColor3 = th.activeTab
	ui.playerFindBtn.BackgroundColor3 = th.activeTab
	ui.playerCardStroke.Color = th.accent

	ui.titleLabel.Text = tr("title")
	ui.reopenBtn.Text = tr("reopen")
	ui.loadHeaderLabel.Text = tr("loadingTitle")
	ui.saversTabBtn.Text = tr("tabSavers")
	ui.cheatsTabBtn.Text = tr("tabCheats")
	ui.moveTabBtn.Text = tr("tabMove")
	ui.aiTabBtn.Text = tr("tabAi")
	ui.toolsTabBtn.Text = tr("tabTools")
	ui.infoTabBtn.Text = tr("tabInfo")
	ui.settingsTabBtn.Text = tr("tabSettings")

	ui.playerLookupBox.PlaceholderText = tr("playerSearchPlaceholder")
	ui.playerFindBtn.Text = tr("playerFindBtn")
	if foundTargetData and foundTargetData.inCurrentServer then
		ui.playerJoinBtn.Text = tr("playerGoBtn")
	else
		ui.playerJoinBtn.Text = tr("playerJoinBtn")
	end

	ui.refreshBtn.Text = tr("refresh")
	ui.zeroNineBtn.Text = tr("zeroNine")
	ui.tpPlayerBtn.Text = tr("tpPlayer")
	ui.escapeBtn.Text = tr("escape")
	ui.cheatStatusLabel.Text = tr("cheatInfo")
	ui.footerLabel.Text = tr("footer")

	ui.aiTitleLabel.Text = tr("aiTitle")
	ui.aiHintLabel.Text = tr("aiHint")
	ui.aiInputBox.PlaceholderText = tr("aiPlaceholder")
	ui.aiSendBtn.Text = tr("aiSend")
	ui.qBtn1.Text = tr("q1Label")
	ui.qBtn2.Text = tr("q2Label")
	ui.qBtn3.Text = tr("q3Label")
	ui.qClearBtn.Text = tr("aiClear")

	ui.toolsHeadTitle.Text = tr("toolsHeaderTitle")
	ui.toolsHeadDesc.Text = tr("toolsHeaderDesc")
	ui.camFixTitle.Text = tr("camFixTitle")
	ui.camFixDesc.Text = tr("camFixDesc")
	ui.camFixBtn.Text = tr("camFixBtn")
	ui.camFixBtn.BackgroundColor3 = th.activeTab
	ui.safeDashToolTitle.Text = tr("safeDashToolTitle")
	ui.safeDashToolDesc.Text = tr("safeDashToolDesc")
	ui.safeDashToolBtn.Text = tr("safeDashToolBtn")
	ui.safeDashToolBtn.BackgroundColor3 = Color3.fromRGB(45, 145, 95)
	ui.diagReportTitle.Text = tr("diagReportTitle")
	ui.diagReportDesc.Text = tr("diagReportDesc")
	ui.diagReportBtn.Text = tr("diagReportBtn")
	ui.diagReportBtn.BackgroundColor3 = Color3.fromRGB(132, 76, 208)

	ui.infoTopTitle.Text = tr("infoHeaderTitle")
	ui.infoTopDesc.Text = tr("infoHeaderDesc")
	ui.infoHotkeysTitle.Text = tr("infoHotkeysTitle")
	ui.infoHotkeysBody.Text = tr("infoHotkeysBody")
	ui.infoSafeTitle.Text = tr("infoSafeModeTitle")
	ui.infoSafeBody.Text = tr("infoSafeModeBody")
	ui.infoTipsTitle.Text = tr("infoTipsTitle")
	ui.infoTipsBody.Text = tr("infoTipsBody")

	cards.autoGui.title.Text = tr("autoGuiTitle")
	cards.autoGui.desc.Text = tr("autoGuiDesc")
	cards.autoPickup.title.Text = tr("autoPickupTitle")
	cards.autoPickup.desc.Text = tr("autoPickupDesc")
	cards.autoSteal.title.Text = tr("autoStealTitle")
	cards.autoSteal.desc.Text = tr("autoStealDesc")
	cards.eggEsp.title.Text = tr("eggEspTitle")
	cards.eggEsp.desc.Text = tr("eggEspDesc")
	cards.antiAfk.title.Text = tr("antiAfkTitle")
	cards.antiAfk.desc.Text = tr("antiAfkDesc")
	cards.aimbot.title.Text = tr("aimbotTitle")
	cards.aimbot.desc.Text = tr("aimbotDesc")
	cards.esp.title.Text = tr("espTitle")
	cards.esp.desc.Text = tr("espDesc")
	cards.antiKb.title.Text = tr("antiKbTitle")
	cards.antiKb.desc.Text = tr("antiKbDesc")
	cards.antiKill.title.Text = tr("antiKillTitle")
	cards.antiKill.desc.Text = tr("antiKillDesc")
	cards.antiBoss.title.Text = tr("antiBossTitle")
	cards.antiBoss.desc.Text = tr("antiBossDesc")

	cards.fly.title.Text = tr("flyTitle")
	cards.fly.desc.Text = tr("flyDesc")
	cards.noclip.title.Text = tr("noclipTitle")
	cards.noclip.desc.Text = tr("noclipDesc")
	cards.speedJump.title.Text = tr("speedJumpTitle")
	cards.speedJump.desc.Text = tr("speedJumpDesc")
	ui.flySpeedLabel.Text = string.format(tr("flySpeedLabel"), state.flySpeed)

	cards.dash.title.Text = tr("dashBtnTitle")
	cards.dash.desc.Text = tr("dashBtnDesc")
	cards.dash.btn.Text = tr("dashBtnText")
	cards.dash.btn.BackgroundColor3 = th.activeTab

	cards.baseTp.title.Text = tr("baseTpTitle")
	cards.baseTp.desc.Text = tr("baseTpDesc")
	cards.baseTp.btn.Text = tr("baseTpText")
	cards.baseTp.btn.BackgroundColor3 = Color3.fromRGB(45, 145, 95)

	ui.langTitle.Text = tr("langCardTitle")
	ui.langDesc.Text = tr("langCardDesc")
	ui.themeTitle.Text = tr("themeCardTitle")
	ui.themeDesc.Text = tr("themeCardDesc")
	cards.reset.title.Text = tr("resetCardTitle")
	cards.reset.desc.Text = tr("resetCardDesc")
	cards.reset.btn.Text = tr("resetBtn")
	cards.reset.btn.BackgroundColor3 = Color3.fromRGB(178, 48, 64)

	ui.blueThemeBtn.Text = (currentLang == "en") and themes.blue.nameEn or themes.blue.nameUk
	ui.redThemeBtn.Text = (currentLang == "en") and themes.red.nameEn or themes.red.nameUk
	ui.emeraldThemeBtn.Text = (currentLang == "en") and themes.emerald.nameEn or themes.emerald.nameUk
	ui.purpleThemeBtn.Text = (currentLang == "en") and themes.purple.nameEn or themes.purple.nameUk

	ui.ukLangBtn.BackgroundColor3 = (currentLang == "uk") and th.activeTab or Color3.fromRGB(48, 54, 70)
	ui.enLangBtn.BackgroundColor3 = (currentLang == "en") and th.activeTab or Color3.fromRGB(48, 54, 70)

	setToggleVisual(cards.autoGui, state.autoShowGui)
	setToggleVisual(cards.autoPickup, state.autoPickup)
	setToggleVisual(cards.autoSteal, state.autoSteal)
	setToggleVisual(cards.eggEsp, state.eggEsp)
	setToggleVisual(cards.antiAfk, state.antiAfk)
	setToggleVisual(cards.aimbot, state.aimbot)
	setToggleVisual(cards.esp, state.esp)
	setToggleVisual(cards.antiKb, state.antiKb)
	setToggleVisual(cards.antiKill, state.antiKill)
	setToggleVisual(cards.antiBoss, state.antiBoss)
	setToggleVisual(cards.fly, state.fly)
	setToggleVisual(cards.noclip, state.noclip)
	setToggleVisual(cards.speedJump, state.speedJump)

	refreshTabsVisual(false)
end

local function getUniversalHttpFn()
	if type(_G) == "table" then
		for _, fnName in ipairs({ "request", "http_request", "syn_request" }) do
			if type(_G[fnName]) == "function" then
				return _G[fnName]
			end
		end
		if type(_G.syn) == "table" and type(_G.syn.request) == "function" then
			return _G.syn.request
		end
		if type(_G.http) == "table" and type(_G.http.request) == "function" then
			return _G.http.request
		end
		if type(_G.fluxus) == "table" and type(_G.fluxus.request) == "function" then
			return _G.fluxus.request
		end
	end
	return nil
end

local function performRawHttp(reqParams)
	local extReq = getUniversalHttpFn()
	if extReq then
		local okExt, resExt = pcall(function()
			return extReq(reqParams)
		end)
		if okExt and type(resExt) == "table" then
			local status = tonumber(resExt.StatusCode) or 200
			return {
				Success = (status >= 200 and status < 300),
				StatusCode = status,
				Body = resExt.Body or ""
			}
		end
	end

	local okSvc, resSvc = pcall(function()
		local reqFn = HttpService["RequestAsync"]
		if type(reqFn) == "function" then
			return reqFn(HttpService, reqParams)
		end
		return nil
	end)
	if okSvc and type(resSvc) == "table" then
		return resSvc
	end
	return nil
end

local function clearAiChat()
	for _, child in ipairs(ui.aiChatScroll:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
	ui.aiChatScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
end

local function appendAiMessage(senderLabel, bodyText, isUser)
	local bubble = Instance.new("Frame")
	bubble.Size = UDim2.new(1, 0, 0, 56)
	bubble.AutomaticSize = Enum.AutomaticSize.Y
	bubble.BackgroundColor3 = isUser and Color3.fromRGB(38, 52, 82) or Color3.fromRGB(29, 34, 46)
	bubble.BorderSizePixel = 0
	safeSetParent(bubble, ui.aiChatScroll)
	addCorner(bubble, 8)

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
	ui.aiChatScroll.CanvasSize = UDim2.new(0, 0, 0, ui.aiChatLayout.AbsoluteContentSize.Y + 14)
	ui.aiChatScroll.CanvasPosition = Vector2.new(0, math.max(0, ui.aiChatScroll.CanvasSize.Y.Offset - ui.aiChatScroll.AbsoluteWindowSize.Y))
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
	ui.aiInputBox.Text = ""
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

		local res = performRawHttp({
			Url = AI_ENDPOINT,
			Method = "POST",
			Headers = {
				["Content-Type"] = "application/json"
			},
			Body = HttpService:JSONEncode(payload)
		})

		if type(res) == "table" and res.Success and type(res.Body) == "string" then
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

ui.qBtn1.MouseButton1Click:Connect(function() animateButtonPress(ui.qBtn1); queryAiAssistant(tr("q1Prompt")) end)
ui.qBtn2.MouseButton1Click:Connect(function() animateButtonPress(ui.qBtn2); queryAiAssistant(tr("q2Prompt")) end)
ui.qBtn3.MouseButton1Click:Connect(function() animateButtonPress(ui.qBtn3); queryAiAssistant(tr("q3Prompt")) end)
ui.qClearBtn.MouseButton1Click:Connect(function()
	animateButtonPress(ui.qClearBtn)
	clearAiChat()
	appendAiMessage("AI", tr("aiWelcome"), false)
end)

ui.aiSendBtn.MouseButton1Click:Connect(function() animateButtonPress(ui.aiSendBtn); queryAiAssistant(ui.aiInputBox.Text) end)
ui.aiInputBox.FocusLost:Connect(function(enterPressed)
	if enterPressed then
		queryAiAssistant(ui.aiInputBox.Text)
	end
end)

local function playLoadingAnimation()
	ui.loadingOverlay.Visible = true
	ui.loadingOverlay.BackgroundTransparency = 0.02
	ui.progressFill.Size = UDim2.new(0, 0, 1, 0)
	ui.loadPercentLabel.Text = "0%"
	ui.loadSubLabel.Text = tr("loadStep1")

	TweenService:Create(ui.progressFill, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.new(0.45, 0, 1, 0)
	}):Play()
	for i = 1, 45 do
		ui.loadPercentLabel.Text = tostring(i) .. "%"
		task.wait(0.008)
	end

	ui.loadSubLabel.Text = tr("loadStep2")
	TweenService:Create(ui.progressFill, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.new(0.85, 0, 1, 0)
	}):Play()
	for i = 46, 85 do
		ui.loadPercentLabel.Text = tostring(i) .. "%"
		task.wait(0.008)
	end

	ui.loadSubLabel.Text = tr("loadStep3")
	TweenService:Create(ui.progressFill, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.new(1, 0, 1, 0)
	}):Play()
	for i = 86, 100 do
		ui.loadPercentLabel.Text = tostring(i) .. "%"
		task.wait(0.006)
	end

	TweenService:Create(ui.loadingOverlay, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundTransparency = 1
	}):Play()
	TweenService:Create(ui.loadCard, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundTransparency = 1
	}):Play()
	task.wait(0.27)
	ui.loadingOverlay.Visible = false
	ui.loadingOverlay:Destroy()
end

ui.speedDownBtn.MouseButton1Click:Connect(function()
	animateButtonPress(ui.speedDownBtn)
	state.flySpeed = math.max(18, state.flySpeed - 6)
	state.walkSpeed = math.max(16, state.walkSpeed - 2)
	ui.flySpeedLabel.Text = string.format(tr("flySpeedLabel"), state.flySpeed)
	syncStateToTeleport()
end)

ui.speedUpBtn.MouseButton1Click:Connect(function()
	animateButtonPress(ui.speedUpBtn)
	state.flySpeed = math.min(60, state.flySpeed + 6)
	state.walkSpeed = math.min(26, state.walkSpeed + 2)
	ui.flySpeedLabel.Text = string.format(tr("flySpeedLabel"), state.flySpeed)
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
	for _, kw in ipairs({ "boss", "бос", "enemy", "guard", "monster", "mutant", "thief", "steal", "охорон", "ворог", "монстр" }) do
		if string.find(lower, kw, 1, true) then
			return true
		end
	end
	return false
end

local function isEggRelatedName(nameStr)
	local lower = string.lower(nameStr or "")
	for _, kw in ipairs({ "egg", "яйц", "nest", "loot", "prize", "reward" }) do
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
	if not state.eggEsp then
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
	if state.antiBoss then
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

	if state.autoPickup or state.autoSteal then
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

	if state.eggEsp then
		refreshEggEsp()
	end
end

local function triggerNearbyPrompts(rootPos)
	local fireFn = _G and _G.fireproximityprompt
	if not rootPos or #cachedPrompts == 0 or type(fireFn) ~= "function" then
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
					fireFn(prompt)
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
	if not state.esp or plr == player or not char then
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
	if not state.esp then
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
			if state.esp then
				applyEspToCharacter(plr, char)
			end
		end)
	end
end

Players.PlayerAdded:Connect(function(plr)
	if plr ~= player then
		plr.CharacterAdded:Connect(function(char)
			task.wait(0.2)
			if state.esp then
				applyEspToCharacter(plr, char)
			end
		end)
	end
end)

Players.PlayerRemoving:Connect(function(plr)
	clearEspForPlayer(plr)
end)

player.Idled:Connect(function()
	if state.antiAfk then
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
	state.autoShowGui = false
	state.autoPickup = false
	state.autoSteal = false
	state.eggEsp = false
	state.antiAfk = false
	state.speedJump = false
	state.noclip = false
	state.aimbot = false
	state.esp = false
	state.fly = false
	state.antiKb = false
	state.antiKill = false
	state.antiBoss = false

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
	ui.statusLabel.Text = tr("allOffDone")
	ui.cheatStatusLabel.Text = tr("allOffDone")
end

cards.autoGui.btn.MouseButton1Click:Connect(function()
	animateButtonPress(cards.autoGui.btn)
	state.autoShowGui = not state.autoShowGui
	setToggleVisual(cards.autoGui, state.autoShowGui)
	if state.autoShowGui then
		showGuiNow()
	end
	syncStateToTeleport()
end)

cards.autoPickup.btn.MouseButton1Click:Connect(function()
	animateButtonPress(cards.autoPickup.btn)
	state.autoPickup = not state.autoPickup
	setToggleVisual(cards.autoPickup, state.autoPickup)
	refreshWorldCaches()
	syncStateToTeleport()
end)

cards.autoSteal.btn.MouseButton1Click:Connect(function()
	animateButtonPress(cards.autoSteal.btn)
	state.autoSteal = not state.autoSteal
	setToggleVisual(cards.autoSteal, state.autoSteal)
	refreshWorldCaches()
	syncStateToTeleport()
end)

cards.eggEsp.btn.MouseButton1Click:Connect(function()
	animateButtonPress(cards.eggEsp.btn)
	state.eggEsp = not state.eggEsp
	setToggleVisual(cards.eggEsp, state.eggEsp)
	if state.eggEsp then
		refreshEggEsp()
	else
		clearEggEsp()
	end
	syncStateToTeleport()
end)

cards.antiAfk.btn.MouseButton1Click:Connect(function()
	animateButtonPress(cards.antiAfk.btn)
	state.antiAfk = not state.antiAfk
	setToggleVisual(cards.antiAfk, state.antiAfk)
	syncStateToTeleport()
end)

cards.speedJump.btn.MouseButton1Click:Connect(function()
	animateButtonPress(cards.speedJump.btn)
	state.speedJump = not state.speedJump
	setToggleVisual(cards.speedJump, state.speedJump)
	if not state.speedJump then
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.WalkSpeed = 16
			hum.JumpPower = 50
		end
	end
	syncStateToTeleport()
end)

cards.noclip.btn.MouseButton1Click:Connect(function()
	animateButtonPress(cards.noclip.btn)
	state.noclip = not state.noclip
	setToggleVisual(cards.noclip, state.noclip)
	rebuildCharacterPartsCache(player.Character)
	if not state.noclip then
		for _, part in ipairs(cachedCharParts) do
			if part and part.Parent then
				part.CanCollide = true
			end
		end
	end
	syncStateToTeleport()
end)

cards.esp.btn.MouseButton1Click:Connect(function()
	animateButtonPress(cards.esp.btn)
	state.esp = not state.esp
	setToggleVisual(cards.esp, state.esp)
	refreshAllEsp()
	syncStateToTeleport()
end)

cards.aimbot.btn.MouseButton1Click:Connect(function()
	animateButtonPress(cards.aimbot.btn)
	state.aimbot = not state.aimbot
	setToggleVisual(cards.aimbot, state.aimbot)
	syncStateToTeleport()
end)

cards.fly.btn.MouseButton1Click:Connect(function()
	animateButtonPress(cards.fly.btn)
	state.fly = not state.fly
	setToggleVisual(cards.fly, state.fly)
	if state.fly then
		startFly()
	else
		stopFly()
	end
	syncStateToTeleport()
end)

cards.antiKb.btn.MouseButton1Click:Connect(function()
	animateButtonPress(cards.antiKb.btn)
	state.antiKb = not state.antiKb
	setToggleVisual(cards.antiKb, state.antiKb)
	syncStateToTeleport()
end)

cards.antiKill.btn.MouseButton1Click:Connect(function()
	animateButtonPress(cards.antiKill.btn)
	state.antiKill = not state.antiKill
	setToggleVisual(cards.antiKill, state.antiKill)
	syncStateToTeleport()
end)

cards.antiBoss.btn.MouseButton1Click:Connect(function()
	animateButtonPress(cards.antiBoss.btn)
	state.antiBoss = not state.antiBoss
	setToggleVisual(cards.antiBoss, state.antiBoss)
	refreshWorldCaches()
	syncStateToTeleport()
end)

cards.reset.btn.MouseButton1Click:Connect(function()
	animateButtonPress(cards.reset.btn)
	disableAllCheats()
end)

local rebuildSaversList = nil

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

ui.ukLangBtn.MouseButton1Click:Connect(function() animateButtonPress(ui.ukLangBtn); applyLanguage("uk") end)
ui.enLangBtn.MouseButton1Click:Connect(function() animateButtonPress(ui.enLangBtn); applyLanguage("en") end)
ui.blueThemeBtn.MouseButton1Click:Connect(function() animateButtonPress(ui.blueThemeBtn); applyTheme("blue") end)
ui.redThemeBtn.MouseButton1Click:Connect(function() animateButtonPress(ui.redThemeBtn); applyTheme("red") end)
ui.emeraldThemeBtn.MouseButton1Click:Connect(function() animateButtonPress(ui.emeraldThemeBtn); applyTheme("emerald") end)
ui.purpleThemeBtn.MouseButton1Click:Connect(function() animateButtonPress(ui.purpleThemeBtn); applyTheme("purple") end)

player.CharacterAdded:Connect(function(newChar)
	task.wait(0.3)
	cancelSmoothMove()
	rebuildCharacterPartsCache(newChar)
	if state.autoShowGui then
		showGuiNow()
	end
	if state.esp then
		refreshAllEsp()
	end
	if state.fly then
		startFly()
	end
	if state.antiBoss or state.autoPickup or state.autoSteal or state.eggEsp then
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
	ui.pingPlayersLabel.Text = string.format(tr("pingPlayers"), pingMs, count, maxPlr, tag)
	ui.serverInfoLabel.Text = "Place: " .. tostring(game.PlaceId) .. " | JobId: " .. (game.JobId ~= "" and game.JobId or "Studio")

	local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if state.esp and myRoot then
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

	if state.eggEsp and myRoot then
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

	local travelSpeed = math.max(state.flySpeed, 38)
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
		ui.statusLabel.Text = tr("charNotReady")
		return
	end
	local look = camera.CFrame.LookVector
	local flatLook = Vector3.new(look.X, 0, look.Z)
	if flatLook.Magnitude < 0.01 then
		flatLook = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
	end
	if flatLook.Magnitude > 0 then
		local dist = math.clamp(state.flySpeed * 0.35, 8, 18)
		local targetPos = root.Position + flatLook.Unit * dist
		smoothMoveToCFrame(CFrame.new(targetPos))
	end
end

cards.dash.btn.MouseButton1Click:Connect(function()
	animateButtonPress(cards.dash.btn)
	performDashForward()
end)

ui.camFixBtn.MouseButton1Click:Connect(function()
	animateButtonPress(ui.camFixBtn)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	camera.CameraType = Enum.CameraType.Custom
	if hum then
		camera.CameraSubject = hum
	end
	ui.statusLabel.Text = tr("camFixedStatus")
end)

ui.safeDashToolBtn.MouseButton1Click:Connect(function()
	animateButtonPress(ui.safeDashToolBtn)
	performDashForward()
end)

ui.diagReportBtn.MouseButton1Click:Connect(function()
	animateButtonPress(ui.diagReportBtn)
	local activeList = {}
	local checks = {
		{ name = "Fly", on = state.fly },
		{ name = "Noclip", on = state.noclip },
		{ name = "SpeedJump", on = state.speedJump },
		{ name = "ESP", on = state.esp },
		{ name = "EggESP", on = state.eggEsp },
		{ name = "Aimbot", on = state.aimbot },
		{ name = "AntiAFK", on = state.antiAfk },
		{ name = "AntiKB", on = state.antiKb },
		{ name = "SafeGuard", on = state.antiKill },
		{ name = "BossAvoid", on = state.antiBoss }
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
		state.flySpeed,
		activeStr
	)
	appendAiMessage("TOOLS", reportMsg, false)
	ui.statusLabel.Text = tr("diagSentStatus")
	selectTab("ai")
end)

local searchGeneration = 0

local function fetchPlayerAvatar(userId)
	local okThumb, contentUrl = pcall(function()
		return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
	end)
	if okThumb and type(contentUrl) == "string" and contentUrl ~= "" then
		return contentUrl
	end
	return "rbxthumb://type=AvatarHeadShot&id=" .. tostring(userId) .. "&w=150&h=150"
end

local function httpGetJson(urlStr)
	local res = performRawHttp({
		Url = urlStr,
		Method = "GET",
		Headers = {
			["Accept"] = "application/json"
		}
	})
	if type(res) == "table" and res.Success and type(res.Body) == "string" then
		local okDec, data = pcall(function()
			return HttpService:JSONDecode(res.Body)
		end)
		if okDec and type(data) == "table" then
			return data
		end
	end
	return nil
end

local function httpPostJson(urlStr, bodyTable)
	local res = performRawHttp({
		Url = urlStr,
		Method = "POST",
		Headers = {
			["Content-Type"] = "application/json",
			["Accept"] = "application/json"
		},
		Body = HttpService:JSONEncode(bodyTable)
	})
	if type(res) == "table" and res.Success and type(res.Body) == "string" then
		local okDec, data = pcall(function()
			return HttpService:JSONDecode(res.Body)
		end)
		if okDec and type(data) == "table" then
			return data
		end
	end
	return nil
end

local function locatePlayerServerInstance(targetUserId)
	local okNative, _, _, nativePlaceId, nativeJobId = pcall(function()
		return TeleportService:GetPlayerPlaceInstanceAsync(targetUserId)
	end)
	if okNative and type(nativeJobId) == "string" and nativeJobId ~= "" then
		local resolvedPlace = (type(nativePlaceId) == "number" and nativePlaceId > 0) and nativePlaceId or game.PlaceId
		return resolvedPlace, nativeJobId
	end

	local presenceResp = httpPostJson("https://presence.roblox.com/v1/presence/users", {
		userIds = { targetUserId }
	})
	local detectedPlaceId = game.PlaceId
	if presenceResp and type(presenceResp.userPresences) == "table" and presenceResp.userPresences[1] then
		local pr = presenceResp.userPresences[1]
		local pId = tonumber(pr.placeId) or tonumber(pr.rootPlaceId)
		if pId and pId > 0 then
			detectedPlaceId = pId
		end
		if type(pr.gameId) == "string" and pr.gameId ~= "" then
			return detectedPlaceId, pr.gameId
		end
	end

	local thumbResp = httpGetJson("https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds=" .. tostring(targetUserId) .. "&size=150x150&format=Png&isCircular=false")
	local targetImageUrl = nil
	if thumbResp and type(thumbResp.data) == "table" and thumbResp.data[1] and type(thumbResp.data[1].imageUrl) == "string" then
		targetImageUrl = thumbResp.data[1].imageUrl
	end

	local cursor = nil
	for _ = 1, 8 do
		local url = "https://games.roblox.com/v1/games/" .. tostring(detectedPlaceId) .. "/servers/Public?sortOrder=Asc&limit=100"
		if cursor and cursor ~= "" then
			url = url .. "&cursor=" .. HttpService:UrlEncode(cursor)
		end
		local serversResp = httpGetJson(url)
		if not serversResp or type(serversResp.data) ~= "table" then
			break
		end

		local batchRequests = {}
		local tokenToServerId = {}

		for _, srv in ipairs(serversResp.data) do
			if type(srv) == "table" and type(srv.id) == "string" and type(srv.playerTokens) == "table" then
				for _, pToken in ipairs(srv.playerTokens) do
					if type(pToken) == "string" and #batchRequests < 100 then
						local reqId = tostring(srv.id) .. ":" .. tostring(#batchRequests + 1)
						tokenToServerId[reqId] = srv.id
						table.insert(batchRequests, {
							requestId = reqId,
							token = pToken,
							type = "AvatarHeadShot",
							size = "150x150",
							format = "Png",
							isCircular = false
						})
					end
				end
			end
		end

		if targetImageUrl and #batchRequests > 0 then
			local batchResp = httpPostJson("https://thumbnails.roblox.com/v1/batch", batchRequests)
			if batchResp and type(batchResp.data) == "table" then
				for _, item in ipairs(batchResp.data) do
					if type(item) == "table" and item.imageUrl == targetImageUrl and type(item.requestId) == "string" then
						local matchedJobId = tokenToServerId[item.requestId]
						if matchedJobId then
							return detectedPlaceId, matchedJobId
						end
					end
				end
			end
		end

		cursor = serversResp.nextPageCursor
		if not cursor or cursor == "" then
			break
		end
	end

	return detectedPlaceId, nil
end

local function normalizeSearchQuery(rawQuery)
	local s = string.gsub(rawQuery or "", "^%s*(.-)%s*$", "%1")
	if string.sub(s, 1, 1) == "@" then
		s = string.sub(s, 2)
	end
	return s
end

local function resolveTargetPlayer(rawQuery)
	local cleaned = normalizeSearchQuery(rawQuery)
	if cleaned == "" then
		return nil
	end

	local cleanLower = string.lower(cleaned)
	for _, plr in ipairs(Players:GetPlayers()) do
		if string.lower(plr.Name) == cleanLower or string.lower(plr.DisplayName) == cleanLower or tostring(plr.UserId) == cleaned then
			return {
				userId = plr.UserId,
				username = plr.Name,
				displayName = plr.DisplayName,
				inCurrentServer = true,
				livePlayer = plr
			}
		end
	end

	local numericId = tonumber(cleaned)
	if numericId and numericId > 0 then
		local resolvedName = nil
		local okName, fetchedName = pcall(function()
			return Players:GetNameFromUserIdAsync(numericId)
		end)
		if okName and type(fetchedName) == "string" and fetchedName ~= "" then
			resolvedName = fetchedName
		else
			local userApi = httpGetJson("https://users.roblox.com/v1/users/" .. tostring(numericId))
			if userApi and type(userApi.name) == "string" then
				resolvedName = userApi.name
			end
		end
		if resolvedName then
			return {
				userId = numericId,
				username = resolvedName,
				displayName = resolvedName,
				inCurrentServer = false,
				livePlayer = nil
			}
		end
		return nil
	end

	local okId, userId = pcall(function()
		return Players:GetUserIdFromNameAsync(cleaned)
	end)
	if okId and type(userId) == "number" and userId > 0 then
		local resolvedName = cleaned
		pcall(function()
			resolvedName = Players:GetNameFromUserIdAsync(userId)
		end)
		return {
			userId = userId,
			username = resolvedName,
			displayName = resolvedName,
			inCurrentServer = false,
			livePlayer = nil
		}
	end

	local usersSearch = httpPostJson("https://users.roblox.com/v1/usernames/users", {
		usernames = { cleaned },
		excludeBannedUsers = false
	})
	if usersSearch and type(usersSearch.data) == "table" and usersSearch.data[1] and tonumber(usersSearch.data[1].id) then
		local apiRow = usersSearch.data[1]
		return {
			userId = tonumber(apiRow.id),
			username = tostring(apiRow.name or cleaned),
			displayName = tostring(apiRow.displayName or apiRow.name or cleaned),
			inCurrentServer = false,
			livePlayer = nil
		}
	end

	return nil
end

local function hidePlayerResultCard()
	foundTargetData = nil
	ui.playerResultCard.Visible = false
	syncSaversLayoutPositions()
end

local function searchAndShowPlayer(rawQuery)
	local trimmed = normalizeSearchQuery(rawQuery)
	if trimmed == "" then
		hidePlayerResultCard()
		return
	end

	searchGeneration += 1
	local currentGen = searchGeneration
	ui.statusLabel.Text = tr("playerSearching")

	task.spawn(function()
		local info = resolveTargetPlayer(trimmed)
		if currentGen ~= searchGeneration then
			return
		end

		if not info then
			hidePlayerResultCard()
			ui.statusLabel.Text = tr("playerNotFound")
			return
		end

		info.avatarUrl = fetchPlayerAvatar(info.userId)
		if currentGen ~= searchGeneration then
			return
		end
		foundTargetData = info

		ui.playerAvatarImg.Image = info.avatarUrl
		ui.playerNameLbl.Text = string.format(tr("playerInfoFormat"), info.displayName, info.username, info.userId)
		if info.inCurrentServer then
			ui.playerServerStatusLbl.Text = tr("playerInServer")
			ui.playerServerStatusLbl.TextColor3 = Color3.fromRGB(115, 232, 168)
			ui.playerJoinBtn.Text = tr("playerGoBtn")
			ui.playerJoinBtn.BackgroundColor3 = Color3.fromRGB(56, 108, 228)
		else
			ui.playerServerStatusLbl.Text = tr("playerReadyToJoin")
			ui.playerServerStatusLbl.TextColor3 = Color3.fromRGB(228, 192, 114)
			ui.playerJoinBtn.Text = tr("playerJoinBtn")
			ui.playerJoinBtn.BackgroundColor3 = Color3.fromRGB(45, 145, 95)
		end

		ui.playerResultCard.Visible = true
		syncSaversLayoutPositions()
		ui.statusLabel.Text = string.format(tr("playerInfoFormat"), info.displayName, info.username, info.userId)

		if not info.inCurrentServer then
			local placeIdFound, jobIdFound = locatePlayerServerInstance(info.userId)
			if currentGen ~= searchGeneration or not foundTargetData or foundTargetData.userId ~= info.userId then
				return
			end
			foundTargetData.detectedPlaceId = placeIdFound
			foundTargetData.detectedJobId = jobIdFound
			if jobIdFound and jobIdFound ~= "" then
				ui.playerServerStatusLbl.Text = tr("playerOtherServer")
				ui.playerServerStatusLbl.TextColor3 = Color3.fromRGB(115, 232, 168)
			end
		end
	end)
end

local function joinFoundPlayerServer()
	if not foundTargetData then
		return
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.UserId == foundTargetData.userId then
			foundTargetData.inCurrentServer = true
			foundTargetData.livePlayer = plr
			break
		end
	end

	if foundTargetData.inCurrentServer and foundTargetData.livePlayer then
		local liveChar = foundTargetData.livePlayer.Character
		local targetRoot = liveChar and liveChar:FindFirstChild("HumanoidRootPart")
		if targetRoot and smoothMoveToCFrame(targetRoot.CFrame) then
			ui.statusLabel.Text = string.format(tr("tpToPlayer"), foundTargetData.displayName)
			return
		end
	end

	local targetInfo = foundTargetData
	local payload = syncStateToTeleport()
	ui.statusLabel.Text = string.format(tr("playerScanningServers"), targetInfo.username)

	task.spawn(function()
		local targetPlaceId = targetInfo.detectedPlaceId
		local foundJobId = targetInfo.detectedJobId

		if not foundJobId or foundJobId == "" then
			targetPlaceId, foundJobId = locatePlayerServerInstance(targetInfo.userId)
		end

		local finalPlaceId = (type(targetPlaceId) == "number" and targetPlaceId > 0) and targetPlaceId or game.PlaceId

		if foundJobId and foundJobId ~= "" then
			ui.statusLabel.Text = tr("playerServerFound")
			local okInst, errInst = pcall(function()
				TeleportService:TeleportToPlaceInstance(finalPlaceId, foundJobId, player)
			end)
			if okInst then
				return
			end
			ui.statusLabel.Text = tostring(errInst)
		end

		if finalPlaceId ~= game.PlaceId then
			ui.statusLabel.Text = string.format(tr("joiningPlayerServer"), targetInfo.username)
			local options = Instance.new("TeleportOptions")
			options:SetTeleportData({
				EggStealCheatState = payload,
				TargetUserId = targetInfo.userId,
				TargetUsername = targetInfo.username
			})
			local okOtherPlace = pcall(function()
				TeleportService:TeleportAsync(finalPlaceId, { player }, options)
			end)
			if not okOtherPlace then
				pcall(function()
					TeleportService:Teleport(finalPlaceId, player)
				end)
			end
			return
		end

		ui.statusLabel.Text = tr("playerPrivateOrOffline")
	end)
end

ui.playerFindBtn.MouseButton1Click:Connect(function()
	animateButtonPress(ui.playerFindBtn)
	searchAndShowPlayer(ui.playerLookupBox.Text)
end)

ui.playerClearSearchBtn.MouseButton1Click:Connect(function()
	animateButtonPress(ui.playerClearSearchBtn)
	ui.playerLookupBox.Text = ""
	hidePlayerResultCard()
	ui.statusLabel.Text = tr("statusReady")
end)

local typingDebounceId = 0
ui.playerLookupBox:GetPropertyChangedSignal("Text"):Connect(function()
	typingDebounceId += 1
	local myId = typingDebounceId
	local val = normalizeSearchQuery(ui.playerLookupBox.Text)
	if val == "" then
		hidePlayerResultCard()
		return
	end
	task.delay(0.55, function()
		if myId == typingDebounceId then
			searchAndShowPlayer(val)
		end
	end)
end)

ui.playerLookupBox.FocusLost:Connect(function(enterPressed)
	if enterPressed then
		searchAndShowPlayer(ui.playerLookupBox.Text)
	end
end)

ui.playerJoinBtn.MouseButton1Click:Connect(function()
	animateButtonPress(ui.playerJoinBtn)
	joinFoundPlayerServer()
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

cards.baseTp.btn.MouseButton1Click:Connect(function()
	animateButtonPress(cards.baseTp.btn)
	local targetCf = findSaverObject(1)
	if smoothMoveToCFrame(targetCf) then
		ui.statusLabel.Text = string.format(tr("tpSaverDone"), "1")
	else
		ui.statusLabel.Text = tr("charNotReady")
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
	ui.statusLabel.Text = tr("hoppingServer")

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
			ui.statusLabel.Text = tostring(errFallback)
		end
	end
end

local function moveToEmptySaverOrServer(labelText)
	for _, saverId in ipairs(saverListIds) do
		local cf = findSaverObject(saverId)
		if cf and countOtherPlayersNear(cf, 35) == 0 then
			if smoothMoveToCFrame(cf) then
				ui.statusLabel.Text = labelText .. " -> " .. tostring(saverId)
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
	if not ui.gui.Parent then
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

	if state.antiBoss or state.autoPickup or state.autoSteal or state.eggEsp then
		cacheAccum += dt
		if cacheAccum >= 2.5 then
			cacheAccum = 0
			refreshWorldCaches()
		end
	end

	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")

	if state.noclip and #cachedCharParts > 0 then
		for _, part in ipairs(cachedCharParts) do
			if part and part.Parent and part.CanCollide then
				part.CanCollide = false
			end
		end
	end

	if state.speedJump and hum then
		if hum.WalkSpeed ~= state.walkSpeed then
			hum.WalkSpeed = state.walkSpeed
		end
		hum.UseJumpPower = true
		if hum.JumpPower ~= state.jumpPower then
			hum.JumpPower = state.jumpPower
		end
	end

	if (state.autoPickup or state.autoSteal) and root then
		promptAccum += dt
		if promptAccum >= 0.35 then
			promptAccum = 0
			triggerNearbyPrompts(root.Position)
		end
	end

	if state.antiKb and root then
		if not state.fly and root.AssemblyLinearVelocity.Magnitude > 65 then
			root.AssemblyLinearVelocity = root.AssemblyLinearVelocity * 0.65
		end
	end

	if state.antiKill and hum and guardCooldown <= 0 then
		if hum.MaxHealth > 0 and hum.Health > 0 and hum.Health < (hum.MaxHealth * 0.45) then
			guardCooldown = 4
			moveToEmptySaverOrServer(tr("escape"))
		end
	end

	if state.antiBoss and root and guardCooldown <= 0 and #cachedBossRoots > 0 then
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
	if not ui.gui.Parent then
		return
	end

	if state.aimbot then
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

	if state.fly then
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
				flyBv.Velocity = moveVec.Unit * state.flySpeed
			else
				flyBv.Velocity = Vector3.zero
			end
			flyBg.CFrame = camera.CFrame
		end
	end
end)

rebuildSaversList = function()
	for _, child in ipairs(ui.saversScroll:GetChildren()) do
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
		safeSetParent(row, ui.saversScroll)
		addCorner(row, 8)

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
		addCorner(goBtn, 7)

		goBtn.MouseButton1Click:Connect(function()
			animateButtonPress(goBtn)
			local targetCf = findSaverObject(saverId)
			if smoothMoveToCFrame(targetCf) then
				ui.statusLabel.Text = string.format(tr("tpSaverDone"), tostring(saverId))
			else
				ui.statusLabel.Text = tr("charNotReady")
			end
		end)
	end

	local hopRow = Instance.new("Frame")
	hopRow.Name = "ServerHopRow"
	hopRow.Size = UDim2.new(1, 0, 0, 46)
	hopRow.BackgroundColor3 = Color3.fromRGB(42, 35, 58)
	hopRow.BorderSizePixel = 0
	safeSetParent(hopRow, ui.saversScroll)
	addCorner(hopRow, 8)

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
	addCorner(hopBtn, 7)

	hopBtn.MouseButton1Click:Connect(function()
		animateButtonPress(hopBtn)
		hopToNewServer()
	end)

	task.wait()
	ui.saversScroll.CanvasSize = UDim2.new(0, 0, 0, ui.scrollLayout.AbsoluteContentSize.Y + 14)
	ui.statusLabel.Text = string.format(tr("saversLoaded"), realFoundCount)
end

ui.refreshBtn.MouseButton1Click:Connect(function()
	animateButtonPress(ui.refreshBtn)
	updateStats()
	rebuildSaversList()
end)

ui.zeroNineBtn.MouseButton1Click:Connect(function()
	animateButtonPress(ui.zeroNineBtn)
	moveToEmptySaverOrServer(tr("zeroNine"))
end)

ui.tpPlayerBtn.MouseButton1Click:Connect(function()
	animateButtonPress(ui.tpPlayerBtn)
	local targetPlr = nil
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player and plr.Character and getRootPart(plr.Character) then
			targetPlr = plr
			break
		end
	end
	if not targetPlr then
		ui.statusLabel.Text = tr("noOtherPlayers")
		return
	end
	local targetRoot = getRootPart(targetPlr.Character)
	if smoothMoveToCFrame(targetRoot.CFrame) then
		ui.statusLabel.Text = string.format(tr("tpToPlayer"), targetPlr.DisplayName)
	else
		ui.statusLabel.Text = tr("charNotReady")
	end
end)

ui.escapeBtn.MouseButton1Click:Connect(function()
	animateButtonPress(ui.escapeBtn)
	moveToEmptySaverOrServer(tr("escape"))
end)

local isMinimized = false
local fullSize = ui.mainFrame.Size
local minSize = UDim2.new(0, 382, 0, 44)

ui.minBtn.MouseButton1Click:Connect(function()
	animateButtonPress(ui.minBtn)
	isMinimized = not isMinimized
	if isMinimized then
		TweenService:Create(ui.mainFrame, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = minSize }):Play()
		ui.tabsBar.Visible = false
		ui.saversPage.Visible = false
		ui.cheatsPage.Visible = false
		ui.movePage.Visible = false
		ui.aiPage.Visible = false
		ui.toolsPage.Visible = false
		ui.infoPage.Visible = false
		ui.settingsPage.Visible = false
		ui.footerBar.Visible = false
		ui.minBtn.Text = "+"
	else
		TweenService:Create(ui.mainFrame, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = fullSize }):Play()
		ui.tabsBar.Visible = true
		ui.footerBar.Visible = true
		ui.minBtn.Text = "_"
		refreshTabsVisual(true)
	end
end)

ui.closeBtn.MouseButton1Click:Connect(function()
	animateButtonPress(ui.closeBtn)
	cancelSmoothMove()
	ui.mainFrame.Visible = false
	ui.reopenBtn.Visible = true
end)

ui.reopenBtn.MouseButton1Click:Connect(function()
	animateButtonPress(ui.reopenBtn)
	isMinimized = false
	ui.mainFrame.Size = fullSize
	ui.tabsBar.Visible = true
	ui.footerBar.Visible = true
	ui.minBtn.Text = "_"
	ui.mainFrame.Visible = true
	ui.reopenBtn.Visible = false
	refreshTabsVisual(true)
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end
	if input.KeyCode == Enum.KeyCode.E then
		if not ui.mainFrame.Visible then
			isMinimized = false
			ui.mainFrame.Size = fullSize
			ui.tabsBar.Visible = true
			ui.footerBar.Visible = true
			ui.minBtn.Text = "_"
			ui.mainFrame.Visible = true
			ui.reopenBtn.Visible = false
			refreshTabsVisual(true)
		else
			ui.mainFrame.Visible = false
			ui.reopenBtn.Visible = true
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

makeDraggable(ui.mainFrame, ui.topBar)
makeDraggable(ui.reopenBtn, ui.reopenBtn)

refreshAllTextsAndTheme()
syncSaversLayoutPositions()
clearAiChat()
appendAiMessage("AI", tr("aiWelcome"), false)
updateStats()
rebuildSaversList()
ui.statusLabel.Text = tr("statusReady")
ui.cheatStatusLabel.Text = tr("cheatInfo")
playLoadingAnimation()
