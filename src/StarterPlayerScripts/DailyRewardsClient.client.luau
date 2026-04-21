-- PF-006: UI de recompensas diarias (7 días)

local Players           = game:GetService("Players")
local TweenService      = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player    = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Eventos (cargados en background)
local claimEvent, getDailyFunc
local eventsReady = false
local dailyData   = nil   -- { CanClaim, DailyStreak, NextDay, Rewards }

-- ── Colores ───────────────────────────────────────────────────────────────────
local C = {
	PANEL   = Color3.fromRGB(22,  22,  38),
	HEADER  = Color3.fromRGB(18,  18,  32),
	CLAIMED = Color3.fromRGB(30,  80,  45),   -- verde oscuro
	TODAY   = Color3.fromRGB(60,  45,  10),   -- dorado oscuro
	LOCKED  = Color3.fromRGB(25,  25,  40),   -- gris oscuro
	GOLD    = Color3.fromRGB(255, 200,  50),
	GREEN   = Color3.fromRGB( 80, 210, 100),
	GEM     = Color3.fromRGB(100, 220, 200),
	WHITE   = Color3.new(1, 1, 1),
	GRAY    = Color3.fromRGB(120, 120, 145),
	BTN     = Color3.fromRGB(255, 185,  30),
	BTN_DIS = Color3.fromRGB( 60,  60,  80),
}

-- ── ScreenGui ─────────────────────────────────────────────────────────────────
local gui = Instance.new("ScreenGui")
gui.Name             = "DailyGui"
gui.ResetOnSpawn     = false
gui.ZIndexBehavior   = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder     = 11
gui.IgnoreGuiInset   = true
gui.Parent           = playerGui

-- ── Botón de acceso rápido ────────────────────────────────────────────────────
local dailyBtn = Instance.new("TextButton")
dailyBtn.Size             = UDim2.new(0, 130, 0, 44)
dailyBtn.Position         = UDim2.new(1, -145, 1, -112)   -- encima del botón de tienda
dailyBtn.BackgroundColor3 = Color3.fromRGB(80, 180, 100)
dailyBtn.Text             = "🎁  Diario"
dailyBtn.TextColor3       = Color3.new(1, 1, 1)
dailyBtn.Font             = Enum.Font.GothamBold
dailyBtn.TextSize         = 15
dailyBtn.AutoButtonColor  = false
dailyBtn.ZIndex           = 5
dailyBtn.Parent           = gui
local dc = Instance.new("UICorner"); dc.CornerRadius = UDim.new(0,10); dc.Parent = dailyBtn

-- Punto rojo de notificación (visible cuando hay recompensa disponible)
local notifDot = Instance.new("Frame")
notifDot.Size             = UDim2.new(0, 14, 0, 14)
notifDot.Position         = UDim2.new(1, -4, 0, -4)
notifDot.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
notifDot.ZIndex           = 6
notifDot.Visible          = false
notifDot.Parent           = dailyBtn
local nc = Instance.new("UICorner"); nc.CornerRadius = UDim.new(1,0); nc.Parent = notifDot

-- ── Overlay ───────────────────────────────────────────────────────────────────
local overlay = Instance.new("ImageButton")
overlay.Size                   = UDim2.new(1,0,1,0)
overlay.BackgroundColor3       = Color3.new(0,0,0)
overlay.BackgroundTransparency = 0.5
overlay.Image                  = ""
overlay.Visible                = false
overlay.ZIndex                 = 10
overlay.Parent                 = gui

-- ── Panel ─────────────────────────────────────────────────────────────────────
local panel = Instance.new("Frame")
panel.Size             = UDim2.new(0, 520, 0, 320)
panel.Position         = UDim2.new(0.5, -260, 0.5, -160)
panel.BackgroundColor3 = C.PANEL
panel.Visible          = false
panel.ZIndex           = 11
panel.Parent           = gui
local pc = Instance.new("UICorner"); pc.CornerRadius = UDim.new(0,14); pc.Parent = panel
local ps = Instance.new("UIStroke"); ps.Color = Color3.fromRGB(70,70,110); ps.Thickness = 1.5; ps.Parent = panel

-- Header
local header = Instance.new("Frame")
header.Size             = UDim2.new(1,0,0,52)
header.BackgroundColor3 = C.HEADER
header.BorderSizePixel  = 0
header.ZIndex           = 12
header.Parent           = panel
local hc = Instance.new("UICorner"); hc.CornerRadius = UDim.new(0,14); hc.Parent = header
local hp = Instance.new("Frame")   -- parche esquinas inferiores
hp.Size = UDim2.new(1,0,0,14); hp.Position = UDim2.new(0,0,1,-14)
hp.BackgroundColor3 = C.HEADER; hp.BorderSizePixel = 0; hp.ZIndex = 12; hp.Parent = header

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(1,-100,1,0); titleLbl.Position = UDim2.new(0,16,0,0)
titleLbl.BackgroundTransparency = 1; titleLbl.Text = "Recompensas Diarias"
titleLbl.TextColor3 = C.WHITE; titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 17; titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.ZIndex = 13; titleLbl.Parent = header

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0,32,0,32); closeBtn.Position = UDim2.new(1,-44,0.5,-16)
closeBtn.BackgroundColor3 = Color3.fromRGB(200,55,55); closeBtn.Text = "✕"
closeBtn.TextColor3 = C.WHITE; closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 15; closeBtn.AutoButtonColor = false
closeBtn.ZIndex = 13; closeBtn.Parent = header
local cc2 = Instance.new("UICorner"); cc2.CornerRadius = UDim.new(0,8); cc2.Parent = closeBtn

-- Área de tarjetas (7 días)
local cardsFrame = Instance.new("Frame")
cardsFrame.Size = UDim2.new(1,-20,0,175)
cardsFrame.Position = UDim2.new(0,10,0,60)
cardsFrame.BackgroundTransparency = 1
cardsFrame.ZIndex = 12
cardsFrame.Parent = panel

local cardList = Instance.new("UIListLayout")
cardList.FillDirection = Enum.FillDirection.Horizontal
cardList.HorizontalAlignment = Enum.HorizontalAlignment.Center
cardList.VerticalAlignment   = Enum.VerticalAlignment.Center
cardList.Padding = UDim.new(0,6)
cardList.Parent = cardsFrame

-- Botón de reclamar
local claimBtn = Instance.new("TextButton")
claimBtn.Size = UDim2.new(1,-20,0,44)
claimBtn.Position = UDim2.new(0,10,1,-54)
claimBtn.BackgroundColor3 = C.BTN
claimBtn.Text = "Reclamar recompensa"
claimBtn.TextColor3 = Color3.fromRGB(30,20,0)
claimBtn.Font = Enum.Font.GothamBold
claimBtn.TextSize = 15
claimBtn.AutoButtonColor = false
claimBtn.ZIndex = 12
claimBtn.Parent = panel
local clc = Instance.new("UICorner"); clc.CornerRadius = UDim.new(0,10); clc.Parent = claimBtn

-- ── Construir tarjetas ────────────────────────────────────────────────────────
local dayCards = {}

local function buildCards()
	-- Limpiar
	for _, c in ipairs(cardsFrame:GetChildren()) do
		if c:IsA("Frame") then c:Destroy() end
	end
	dayCards = {}

	for i = 1, 7 do
		local card = Instance.new("Frame")
		card.Size             = UDim2.new(0, 64, 0, 165)
		card.BackgroundColor3 = C.LOCKED
		card.ZIndex           = 12
		card.Parent           = cardsFrame
		local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0,10); cc.Parent = card
		local cs = Instance.new("UIStroke"); cs.Thickness = 1.5; cs.Parent = card

		-- Número de día
		local dayNum = Instance.new("TextLabel")
		dayNum.Size = UDim2.new(1,0,0,20); dayNum.Position = UDim2.new(0,0,0,8)
		dayNum.BackgroundTransparency = 1; dayNum.Text = "Día " .. i
		dayNum.TextColor3 = C.GRAY; dayNum.Font = Enum.Font.GothamSemibold
		dayNum.TextSize = 11; dayNum.ZIndex = 13; dayNum.Parent = card

		-- Icono de moneda
		local icon = Instance.new("TextLabel")
		icon.Size = UDim2.new(1,0,0,32); icon.Position = UDim2.new(0,0,0,32)
		icon.BackgroundTransparency = 1; icon.Text = "⭐"
		icon.TextSize = 26; icon.ZIndex = 13; icon.Parent = card

		-- Cantidad de estrellas
		local starsLbl = Instance.new("TextLabel")
		starsLbl.Size = UDim2.new(1,0,0,18); starsLbl.Position = UDim2.new(0,0,0,68)
		starsLbl.BackgroundTransparency = 1; starsLbl.Text = "--"
		starsLbl.TextColor3 = C.GOLD; starsLbl.Font = Enum.Font.GothamBold
		starsLbl.TextSize = 13; starsLbl.ZIndex = 13; starsLbl.Parent = card

		-- Gemas (solo visible si hay)
		local gemsLbl = Instance.new("TextLabel")
		gemsLbl.Size = UDim2.new(1,0,0,16); gemsLbl.Position = UDim2.new(0,0,0,88)
		gemsLbl.BackgroundTransparency = 1; gemsLbl.Text = ""
		gemsLbl.TextColor3 = C.GEM; gemsLbl.Font = Enum.Font.GothamBold
		gemsLbl.TextSize = 12; gemsLbl.Visible = false; gemsLbl.ZIndex = 13; gemsLbl.Parent = card

		-- Etiqueta de estado (✓ / HOY / 🔒)
		local statusLbl = Instance.new("TextLabel")
		statusLbl.Size = UDim2.new(1,0,0,24); statusLbl.Position = UDim2.new(0,0,1,-32)
		statusLbl.BackgroundTransparency = 1; statusLbl.Text = "🔒"
		statusLbl.TextSize = 16; statusLbl.ZIndex = 13; statusLbl.Parent = card

		dayCards[i] = {
			card      = card,
			stroke    = cs,
			dayNum    = dayNum,
			icon      = icon,
			starsLbl  = starsLbl,
			gemsLbl   = gemsLbl,
			statusLbl = statusLbl,
		}
	end
end

-- ── Refrescar estado visual de las tarjetas ───────────────────────────────────
local function refreshCards()
	if not dailyData then return end
	local streak   = dailyData.DailyStreak or 0
	local canClaim = dailyData.CanClaim
	local nextDay  = dailyData.NextDay or 1
	local rewards  = dailyData.Rewards or {}

	for i, parts in ipairs(dayCards) do
		local reward   = rewards[i] or {}
		local stars    = reward.Stars or 0
		local gems     = reward.Gems

		-- Texto de recompensas
		parts.starsLbl.Text = "⭐ " .. stars
		if gems then
			parts.gemsLbl.Text    = "💎 +" .. gems
			parts.gemsLbl.Visible = true
		else
			parts.gemsLbl.Visible = false
		end

		local isClaimed  = (i <= streak) and not (canClaim and i == nextDay)
		local isToday    = canClaim and (i == nextDay)
		local isClaimed2 = (not canClaim) and (i == streak)

		if isClaimed or isClaimed2 then
			-- Día ya reclamado
			parts.card.BackgroundColor3 = C.CLAIMED
			parts.stroke.Color          = C.GREEN
			parts.dayNum.TextColor3     = C.GREEN
			parts.statusLbl.Text        = "✓"
			parts.statusLbl.TextColor3  = C.GREEN
			parts.starsLbl.TextColor3   = C.WHITE

		elseif isToday then
			-- Día de hoy, disponible
			parts.card.BackgroundColor3 = C.TODAY
			parts.stroke.Color          = C.GOLD
			parts.stroke.Thickness      = 2
			parts.dayNum.TextColor3     = C.GOLD
			parts.statusLbl.Text        = "HOY"
			parts.statusLbl.TextColor3  = C.GOLD
			parts.statusLbl.TextSize    = 11
			parts.starsLbl.TextColor3   = C.GOLD

		else
			-- Día futuro o bloqueado
			parts.card.BackgroundColor3 = C.LOCKED
			parts.stroke.Color          = Color3.fromRGB(50,50,70)
			parts.stroke.Thickness      = 1.5
			parts.dayNum.TextColor3     = C.GRAY
			parts.statusLbl.Text        = "🔒"
			parts.statusLbl.TextSize    = 16
			parts.starsLbl.TextColor3   = C.GRAY
		end
	end

	-- Botón de reclamar
	if canClaim then
		local r = rewards[nextDay] or {}
		local txt = "Reclamar  ⭐ " .. (r.Stars or 0)
		if r.Gems then txt = txt .. "  +💎 " .. r.Gems end
		claimBtn.Text             = txt
		claimBtn.BackgroundColor3 = C.BTN
		claimBtn.Active           = true
		claimBtn.TextColor3       = Color3.fromRGB(30,20,0)
	else
		claimBtn.Text             = "✓  Ya reclamaste hoy"
		claimBtn.BackgroundColor3 = C.BTN_DIS
		claimBtn.Active           = false
		claimBtn.TextColor3       = C.GRAY
	end

	-- Punto rojo de notificación
	notifDot.Visible = canClaim
end

-- ── Abrir / Cerrar ────────────────────────────────────────────────────────────
local OPEN_TW  = TweenInfo.new(0.22, Enum.EasingStyle.Back,  Enum.EasingDirection.Out)
local CLOSE_TW = TweenInfo.new(0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
local isOpen   = false

local function closePanel()
	if not isOpen then return end
	isOpen = false
	local t = TweenService:Create(panel, CLOSE_TW, {
		Size     = UDim2.new(0,520,0,0),
		Position = UDim2.new(0.5,-260,0.5,0),
	})
	t:Play()
	t.Completed:Connect(function()
		panel.Visible   = false
		overlay.Visible = false
	end)
end

local function openPanel()
	if isOpen then return end
	if not eventsReady then return end
	isOpen = true

	-- Datos frescos del servidor
	local ok, data = pcall(function() return getDailyFunc:InvokeServer() end)
	if ok and data then dailyData = data end

	refreshCards()

	overlay.Visible = true
	panel.Visible   = true
	panel.Size      = UDim2.new(0,520,0,0)
	panel.Position  = UDim2.new(0.5,-260,0.5,0)
	TweenService:Create(panel, OPEN_TW, {
		Size     = UDim2.new(0,520,0,320),
		Position = UDim2.new(0.5,-260,0.5,-160),
	}):Play()
end

dailyBtn.MouseButton1Click:Connect(openPanel)
closeBtn.MouseButton1Click:Connect(closePanel)
overlay.MouseButton1Click:Connect(closePanel)

dailyBtn.MouseEnter:Connect(function()
	TweenService:Create(dailyBtn, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(100,210,120)}):Play()
end)
dailyBtn.MouseLeave:Connect(function()
	TweenService:Create(dailyBtn, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(80,180,100)}):Play()
end)

-- ── Reclamar ──────────────────────────────────────────────────────────────────
claimBtn.MouseButton1Click:Connect(function()
	if not (claimBtn.Active and eventsReady) then return end
	claimBtn.Active = false
	claimEvent:FireServer()
end)

-- ── Cargar eventos y auto-abrir si hay recompensa ─────────────────────────────
task.spawn(function()
	local ef = ReplicatedStorage:WaitForChild("Events", 30)
	if not ef then return end

	getDailyFunc = ef:WaitForChild("GetDailyStatus", 30)
	claimEvent   = ef:WaitForChild("ClaimDaily",     30)
	if not (getDailyFunc and claimEvent) then return end

	eventsReady = true
	buildCards()

	-- Obtener estado inicial
	local ok, data = pcall(function() return getDailyFunc:InvokeServer() end)
	if ok and data then
		dailyData = data
		refreshCards()

		-- Auto-abrir si hay recompensa disponible
		if data.CanClaim then
			task.wait(1.5)  -- pequeña pausa para dejar cargar la UI del juego
			openPanel()
		end
	end

	-- Respuesta del servidor al reclamar
	claimEvent.OnClientEvent:Connect(function(response)
		if not response.ok then return end

		dailyData.CanClaim    = false
		dailyData.DailyStreak = response.day
		dailyData.NextDay     = response.day
		refreshCards()

		-- Pequeña animación de éxito en el botón
		claimBtn.Text             = "🎉  +" .. (response.reward.Stars or 0) .. " Estrellas!"
		claimBtn.BackgroundColor3 = Color3.fromRGB(50,190,80)
		task.wait(2)
		claimBtn.Text             = "✓  Ya reclamaste hoy"
		claimBtn.BackgroundColor3 = C.BTN_DIS
	end)
end)
