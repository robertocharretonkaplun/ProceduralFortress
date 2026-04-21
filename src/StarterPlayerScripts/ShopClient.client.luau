-- PF-004: UI de tienda de cosméticos
local Players           = game:GetService("Players")
local TweenService      = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player    = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Los eventos se cargan en background para no bloquear la UI
local purchaseEvent, equipEvent, unequipEvent, shopResponse, getDataFunc
local eventsReady = false

-- ── Colores ───────────────────────────────────────────────────────────────────
local COLOR = {
	PANEL      = Color3.fromRGB(22,  22,  38),
	CARD       = Color3.fromRGB(30,  30,  50),
	CARD_HOVER = Color3.fromRGB(42,  42,  68),
	HEADER     = Color3.fromRGB(18,  18,  32),
	ACCENT     = Color3.fromRGB(255, 200,  50),
	GEM        = Color3.fromRGB(100, 220, 200),
	WHITE      = Color3.new(1, 1, 1),
	GRAY       = Color3.fromRGB(160, 160, 180),
	BTN_BUY    = Color3.fromRGB(255, 185,  30),
	BTN_EQUIP  = Color3.fromRGB( 60, 140, 255),
	BTN_GEM    = Color3.fromRGB( 80, 200, 180),
	BTN_ON     = Color3.fromRGB( 50, 190,  80),
	BTN_UNEQUIP = Color3.fromRGB(180, 60, 60),
	RARITY = {
		Common    = Color3.fromRGB(160, 160, 160),
		Rare      = Color3.fromRGB( 74, 144, 217),
		Epic      = Color3.fromRGB(155,  89, 182),
		Legendary = Color3.fromRGB(243, 156,  18),
	},
}

-- ── Estado ────────────────────────────────────────────────────────────────────
local shopOpen   = false
local shopData   = nil
local cardFrames = {}
local starsLabel, gemsLabel, scrollFrame, shopBtn

-- ── Helpers ───────────────────────────────────────────────────────────────────
local function corner(parent, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 8)
	c.Parent = parent
end

local function stroke(parent, color, size)
	local s = Instance.new("UIStroke")
	s.Color     = color or Color3.fromRGB(60, 60, 90)
	s.Thickness = size or 1
	s.Parent    = parent
end

-- ── Construir GUI ─────────────────────────────────────────────────────────────
local screenGui = Instance.new("ScreenGui")
screenGui.Name             = "ShopGui"
screenGui.ResetOnSpawn     = false
screenGui.ZIndexBehavior   = Enum.ZIndexBehavior.Sibling
screenGui.DisplayOrder     = 10
screenGui.IgnoreGuiInset   = true
screenGui.Parent           = playerGui

-- Botón de tienda ──────────────────────────────────────────────────────────────
shopBtn = Instance.new("TextButton")
shopBtn.Name             = "ShopBtn"
shopBtn.Size             = UDim2.new(0, 130, 0, 44)
shopBtn.Position         = UDim2.new(1, -145, 1, -58)
shopBtn.AnchorPoint      = Vector2.new(0, 0)
shopBtn.BackgroundColor3 = COLOR.ACCENT
shopBtn.Text             = "🏪  Tienda"
shopBtn.TextColor3       = Color3.fromRGB(30, 20, 0)
shopBtn.Font             = Enum.Font.GothamBold
shopBtn.TextSize         = 15
shopBtn.AutoButtonColor  = false
shopBtn.ZIndex           = 5
shopBtn.Parent           = screenGui
corner(shopBtn, 10)

-- Overlay ─────────────────────────────────────────────────────────────────────
local overlay = Instance.new("ImageButton")
overlay.Name                    = "Overlay"
overlay.Size                    = UDim2.new(1, 0, 1, 0)
overlay.BackgroundColor3        = Color3.new(0, 0, 0)
overlay.BackgroundTransparency  = 0.5
overlay.Image                   = ""
overlay.Visible                 = false
overlay.ZIndex                  = 10
overlay.Parent                  = screenGui

-- Panel principal ─────────────────────────────────────────────────────────────
local panel = Instance.new("Frame")
panel.Name             = "Panel"
panel.Size             = UDim2.new(0, 520, 0, 490)
panel.Position         = UDim2.new(0.5, -260, 0.5, -245)
panel.BackgroundColor3 = COLOR.PANEL
panel.Visible          = false
panel.ZIndex           = 11
panel.Parent           = screenGui
corner(panel, 14)
stroke(panel, Color3.fromRGB(70, 70, 110), 1.5)

-- Header ──────────────────────────────────────────────────────────────────────
local header = Instance.new("Frame")
header.Size             = UDim2.new(1, 0, 0, 56)
header.BackgroundColor3 = COLOR.HEADER
header.BorderSizePixel  = 0
header.ZIndex           = 12
header.Parent           = panel
corner(header, 14)
-- parche para esquinas inferiores rectas
local patch = Instance.new("Frame")
patch.Size             = UDim2.new(1, 0, 0, 14)
patch.Position         = UDim2.new(0, 0, 1, -14)
patch.BackgroundColor3 = COLOR.HEADER
patch.BorderSizePixel  = 0
patch.ZIndex           = 12
patch.Parent           = header

local titleLbl = Instance.new("TextLabel")
titleLbl.Size             = UDim2.new(0, 210, 1, 0)
titleLbl.Position         = UDim2.new(0, 16, 0, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Text             = "Tienda de Estelas"
titleLbl.TextColor3       = COLOR.WHITE
titleLbl.Font             = Enum.Font.GothamBold
titleLbl.TextSize         = 17
titleLbl.TextXAlignment   = Enum.TextXAlignment.Left
titleLbl.ZIndex           = 13
titleLbl.Parent           = header

-- Balances en header
local function makeCurrencyLabel(parent, xOffset, defaultText, color)
	local lbl = Instance.new("TextLabel")
	lbl.Size             = UDim2.new(0, 85, 0, 28)
	lbl.Position         = UDim2.new(0, xOffset, 0.5, -14)
	lbl.BackgroundTransparency = 1
	lbl.Text             = defaultText
	lbl.TextColor3       = color
	lbl.Font             = Enum.Font.GothamBold
	lbl.TextSize         = 15
	lbl.ZIndex           = 13
	lbl.Parent           = parent
	return lbl
end
starsLabel = makeCurrencyLabel(header, 230, "⭐ --", COLOR.ACCENT)
gemsLabel  = makeCurrencyLabel(header, 318, "💎 --", COLOR.GEM)

local closeBtn = Instance.new("TextButton")
closeBtn.Size             = UDim2.new(0, 32, 0, 32)
closeBtn.Position         = UDim2.new(1, -44, 0.5, -16)
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 55, 55)
closeBtn.Text             = "✕"
closeBtn.TextColor3       = Color3.new(1, 1, 1)
closeBtn.Font             = Enum.Font.GothamBold
closeBtn.TextSize         = 15
closeBtn.AutoButtonColor  = false
closeBtn.ZIndex           = 13
closeBtn.Parent           = header
corner(closeBtn, 8)

-- ScrollingFrame de contenido ─────────────────────────────────────────────────
scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Size             = UDim2.new(1, -20, 1, -72)
scrollFrame.Position         = UDim2.new(0, 10, 0, 64)
scrollFrame.BackgroundTransparency = 1
scrollFrame.ScrollBarThickness     = 4
scrollFrame.ScrollBarImageColor3   = Color3.fromRGB(80, 80, 120)
scrollFrame.CanvasSize             = UDim2.new(0, 0, 0, 0)
scrollFrame.AutomaticCanvasSize    = Enum.AutomaticSize.Y
scrollFrame.ZIndex                 = 12
scrollFrame.Parent                 = panel

local grid = Instance.new("UIGridLayout")
grid.CellSize    = UDim2.new(0, 230, 0, 195)
grid.CellPadding = UDim2.new(0, 10, 0, 10)
grid.SortOrder   = Enum.SortOrder.LayoutOrder
grid.Parent      = scrollFrame

local gridPad = Instance.new("UIPadding")
gridPad.PaddingTop    = UDim.new(0, 6)
gridPad.PaddingLeft   = UDim.new(0, 4)
gridPad.PaddingBottom = UDim.new(0, 6)
gridPad.Parent        = scrollFrame

-- ── Lógica de UI ──────────────────────────────────────────────────────────────
local function isOwned(id)
	if not shopData then return false end
	for _, v in ipairs(shopData.UnlockedItems or {}) do
		if v == id then return true end
	end
	return false
end

local function updateBalances()
	if not shopData then return end
	starsLabel.Text = "⭐ " .. (shopData.Stars or 0)
	gemsLabel.Text  = "💎 " .. (shopData.Gems  or 0)
end

local function refreshCard(itemId)
	local card = cardFrames[itemId]
	if not (card and shopData) then return end
	local ab = card:FindFirstChild("ActionBtn")
	if not ab then return end

	local item
	for _, c in ipairs(shopData.Catalog or {}) do
		if c.Id == itemId then item = c break end
	end
	if not item then return end

	local owned    = isOwned(itemId)
	local equipped = shopData.EquippedTrail == itemId

	if equipped then
		ab.Text             = "✕  Desequipar"
		ab.BackgroundColor3 = COLOR.BTN_UNEQUIP
		ab.Active           = true
	elseif owned then
		ab.Text             = "Equipar"
		ab.BackgroundColor3 = COLOR.BTN_EQUIP
		ab.Active           = true
	else
		local icon = item.Currency == "Gems" and "💎" or "⭐"
		ab.Text             = icon .. "  " .. item.Cost
		ab.BackgroundColor3 = item.Currency == "Gems" and COLOR.BTN_GEM or COLOR.BTN_BUY
		ab.Active           = true
	end
end

local function buildCard(item)
	local rColor = COLOR.RARITY[item.Rarity] or COLOR.RARITY.Common

	local card = Instance.new("Frame")
	card.Name             = item.Id
	card.BackgroundColor3 = COLOR.CARD
	card.ZIndex           = 12
	card.Parent           = scrollFrame
	corner(card, 10)
	stroke(card, Color3.fromRGB(50, 50, 80))

	-- barra de rareza
	local bar = Instance.new("Frame")
	bar.Size             = UDim2.new(1, 0, 0, 5)
	bar.BackgroundColor3 = rColor
	bar.BorderSizePixel  = 0
	bar.ZIndex           = 13
	bar.Parent           = card
	corner(bar, 3)

	local function txt(parent, text, size, color, xAlign, xOff, yOff, w, h)
		local l = Instance.new("TextLabel")
		l.Size             = UDim2.new(0, w or 200, 0, h or 22)
		l.Position         = UDim2.new(0, xOff or 8, 0, yOff or 8)
		l.BackgroundTransparency = 1
		l.Text             = text
		l.TextColor3       = color or COLOR.WHITE
		l.Font             = Enum.Font.GothamSemibold
		l.TextSize         = size or 13
		l.TextXAlignment   = xAlign or Enum.TextXAlignment.Left
		l.TextWrapped      = true
		l.ZIndex           = 13
		l.Parent           = parent
		return l
	end

	txt(card, item.Name, 14, COLOR.WHITE, nil, 8, 13, 210, 22)

	-- badge de rareza
	local badge = Instance.new("Frame")
	badge.Size             = UDim2.new(0, 70, 0, 20)
	badge.Position         = UDim2.new(0, 8, 0, 40)
	badge.BackgroundColor3 = rColor
	badge.ZIndex           = 13
	badge.Parent           = card
	corner(badge, 4)
	local badgeTxt = Instance.new("TextLabel")
	badgeTxt.Size  = UDim2.new(1, 0, 1, 0)
	badgeTxt.BackgroundTransparency = 1
	badgeTxt.Text  = item.Rarity
	badgeTxt.TextColor3 = Color3.new(1,1,1)
	badgeTxt.Font  = Enum.Font.GothamSemibold
	badgeTxt.TextSize = 11
	badgeTxt.ZIndex = 14
	badgeTxt.Parent = badge

	txt(card, item.Description, 11, COLOR.GRAY, nil, 8, 68, 210, 52)

	-- botón acción
	local ab = Instance.new("TextButton")
	ab.Name             = "ActionBtn"
	ab.Size             = UDim2.new(1, -18, 0, 34)
	ab.Position         = UDim2.new(0, 9, 1, -43)
	ab.TextColor3       = Color3.new(1,1,1)
	ab.Font             = Enum.Font.GothamBold
	ab.TextSize         = 13
	ab.AutoButtonColor  = false
	ab.ZIndex           = 13
	ab.Parent           = card
	corner(ab, 8)

	cardFrames[item.Id] = card
	refreshCard(item.Id)

	card.MouseEnter:Connect(function()
		TweenService:Create(card, TweenInfo.new(0.1), {BackgroundColor3 = COLOR.CARD_HOVER}):Play()
	end)
	card.MouseLeave:Connect(function()
		TweenService:Create(card, TweenInfo.new(0.1), {BackgroundColor3 = COLOR.CARD}):Play()
	end)

	ab.MouseButton1Click:Connect(function()
		if not (ab.Active and eventsReady and shopData) then return end
		if shopData.EquippedTrail == item.Id then
			unequipEvent:FireServer()
		elseif isOwned(item.Id) then
			equipEvent:FireServer(item.Id)
		else
			purchaseEvent:FireServer(item.Id)
		end
	end)
end

local function populateCatalog()
	for _, c in ipairs(scrollFrame:GetChildren()) do
		if c:IsA("Frame") then c:Destroy() end
	end
	cardFrames = {}
	if not (shopData and shopData.Catalog) then return end
	for _, item in ipairs(shopData.Catalog) do
		buildCard(item)
	end
end

-- ── Abrir / Cerrar ────────────────────────────────────────────────────────────
local OPEN_TW  = TweenInfo.new(0.22, Enum.EasingStyle.Back,  Enum.EasingDirection.Out)
local CLOSE_TW = TweenInfo.new(0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.In)

local function closeShop()
	if not shopOpen then return end
	shopOpen = false
	local t = TweenService:Create(panel, CLOSE_TW, {
		Size     = UDim2.new(0, 520, 0, 0),
		Position = UDim2.new(0.5, -260, 0.5, 0),
	})
	t:Play()
	t.Completed:Connect(function()
		panel.Visible   = false
		overlay.Visible = false
	end)
end

local function openShop()
	if shopOpen then return end
	if not eventsReady then
		shopBtn.Text = "⏳ cargando..."
		return
	end
	shopOpen = true

	local ok, data = pcall(function() return getDataFunc:InvokeServer() end)
	shopData = (ok and data) or (shopData or { Stars=0, Gems=0, UnlockedItems={}, Catalog={} })

	updateBalances()
	populateCatalog()

	overlay.Visible = true
	panel.Visible   = true
	panel.Size      = UDim2.new(0, 520, 0, 0)
	panel.Position  = UDim2.new(0.5, -260, 0.5, 0)
	TweenService:Create(panel, OPEN_TW, {
		Size     = UDim2.new(0, 520, 0, 490),
		Position = UDim2.new(0.5, -260, 0.5, -245),
	}):Play()
end

shopBtn.MouseButton1Click:Connect(openShop)
closeBtn.MouseButton1Click:Connect(closeShop)
overlay.MouseButton1Click:Connect(closeShop)

shopBtn.MouseEnter:Connect(function()
	TweenService:Create(shopBtn, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(255, 220, 80)}):Play()
end)
shopBtn.MouseLeave:Connect(function()
	TweenService:Create(shopBtn, TweenInfo.new(0.1), {BackgroundColor3 = COLOR.ACCENT}):Play()
end)

-- ── Cargar eventos en background (no bloquea la UI) ───────────────────────────
task.spawn(function()
	local ok, ef = pcall(function()
		return ReplicatedStorage:WaitForChild("Events", 30)
	end)
	if not (ok and ef) then
		warn("[ShopClient] No se encontró la carpeta Events en ReplicatedStorage")
		return
	end

	local function waitEv(name)
		return ef:WaitForChild(name, 30)
	end

	purchaseEvent = waitEv("PurchaseItem")
	equipEvent    = waitEv("EquipItem")
	unequipEvent  = waitEv("UnequipTrail")
	shopResponse  = waitEv("ShopResponse")
	getDataFunc   = waitEv("GetShopData")

	if not (purchaseEvent and equipEvent and unequipEvent and shopResponse and getDataFunc) then
		warn("[ShopClient] Faltan RemoteEvents de la tienda")
		return
	end

	eventsReady = true
	shopBtn.Text = "🏪  Tienda"

	shopResponse.OnClientEvent:Connect(function(response)
		if not response.ok then return end
		if response.Stars         ~= nil then shopData.Stars         = response.Stars         end
		if response.Gems          ~= nil then shopData.Gems          = response.Gems          end
		if response.UnlockedItems       then shopData.UnlockedItems  = response.UnlockedItems end
		if response.EquippedTrail ~= nil then shopData.EquippedTrail = response.EquippedTrail end

		updateBalances()
		if shopData.Catalog then
			for _, item in ipairs(shopData.Catalog) do refreshCard(item.Id) end
		end
	end)
end)
