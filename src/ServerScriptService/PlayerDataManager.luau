-- PF-002: Persistencia de recursos del jugador
-- ModuleScript requerido por GameManager y CheckpointManager.
-- Al ser requerido por primera vez, activa los listeners de Players.

local Players          = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Economy = require(ReplicatedStorage.Shared.Economy)
local C       = Economy.Currencies

local STORE_KEY = "PlayerData_v1"
local dataStore = DataStoreService:GetDataStore(STORE_KEY)

local DEFAULT_DATA = {
	Stars          = Economy.StartingBalance.Stars,
	Gems           = Economy.StartingBalance.Gems,
	Stage          = 0,
	BestTime       = 0,
	UnlockedItems  = {},
	EquippedTrail  = nil,
	LastClaimTime  = 0,   -- Unix timestamp de la última reclamación diaria
	DailyStreak    = 0,   -- Último día completado (1-7)
}

-- Cache en memoria: [UserId] = data
local cache = {}
-- Señal para saber si el dato ya cargó: [UserId] = true
local loaded = {}

local function deepCopy(t)
	local copy = {}
	for k, v in pairs(t) do
		copy[k] = type(v) == "table" and deepCopy(v) or v
	end
	return copy
end

local function load(userId)
	local ok, result = pcall(function()
		return dataStore:GetAsync("Player_" .. userId)
	end)
	if ok and result then
		-- Mezclar con defaults para soportar campos nuevos en futuras versiones
		local merged = deepCopy(DEFAULT_DATA)
		for k, v in pairs(result) do
			merged[k] = v
		end
		return merged
	end
	return deepCopy(DEFAULT_DATA)
end

local function save(player)
	local data = cache[player.UserId]
	if not data then return end
	pcall(function()
		dataStore:SetAsync("Player_" .. player.UserId, data)
	end)
end

local function createLeaderstats(player, data)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local stars = Instance.new("IntValue")
	stars.Name  = C.Stars
	stars.Value = data.Stars
	stars.Parent = leaderstats

	local gems = Instance.new("IntValue")
	gems.Name  = C.Gems
	gems.Value = data.Gems
	gems.Parent = leaderstats

	local stage = Instance.new("IntValue")
	stage.Name  = "Stage"
	stage.Value = data.Stage
	stage.Parent = leaderstats

	local bestTime = Instance.new("NumberValue")
	bestTime.Name  = "Time"
	bestTime.Value = data.BestTime
	bestTime.Parent = leaderstats
end

Players.PlayerAdded:Connect(function(player)
	local data = load(player.UserId)
	cache[player.UserId]  = data
	loaded[player.UserId] = true
	createLeaderstats(player, data)
end)

Players.PlayerRemoving:Connect(function(player)
	save(player)
	cache[player.UserId]  = nil
	loaded[player.UserId] = nil
end)

-- Guardar todos al cerrar el servidor
game:BindToClose(function()
	for _, player in ipairs(Players:GetPlayers()) do
		save(player)
	end
end)

-- ── API pública ───────────────────────────────────────────────────────────────

local PlayerDataManager = {}

-- Espera hasta que los datos del jugador estén cargados (máx timeout segundos)
function PlayerDataManager.WaitForData(player, timeout)
	timeout = timeout or 10
	local elapsed = 0
	while not loaded[player.UserId] and elapsed < timeout do
		task.wait(0.1)
		elapsed += 0.1
	end
	return cache[player.UserId]
end

function PlayerDataManager.GetData(player)
	return cache[player.UserId]
end

-- Añade cantidad a una moneda; retorna false si el jugador no existe
function PlayerDataManager.AddCurrency(player, currency, amount)
	local data = cache[player.UserId]
	if not data or not data[currency] then return false end

	local rules = Economy.Rules[currency]
	data[currency] = math.min(data[currency] + amount, rules and rules.MaxBalance or math.huge)

	local ls = player:FindFirstChild("leaderstats")
	if ls then
		local val = ls:FindFirstChild(currency)
		if val then val.Value = data[currency] end
	end
	return true
end

-- Gasta cantidad de una moneda; retorna false si no hay saldo suficiente
function PlayerDataManager.SpendCurrency(player, currency, amount)
	local data = cache[player.UserId]
	if not data or not data[currency] then return false end
	if data[currency] < amount then return false end

	data[currency] -= amount

	local ls = player:FindFirstChild("leaderstats")
	if ls then
		local val = ls:FindFirstChild(currency)
		if val then val.Value = data[currency] end
	end
	return true
end

function PlayerDataManager.SetStage(player, stage)
	local data = cache[player.UserId]
	if not data then return end
	data.Stage = stage

	local ls = player:FindFirstChild("leaderstats")
	if ls then
		local val = ls:FindFirstChild("Stage")
		if val then val.Value = stage end
	end
end

function PlayerDataManager.SetBestTime(player, time)
	local data = cache[player.UserId]
	if not data then return end
	data.BestTime = time

	local ls = player:FindFirstChild("leaderstats")
	if ls then
		local val = ls:FindFirstChild("Time")
		if val then val.Value = time end
	end
end

function PlayerDataManager.UnlockItem(player, itemId)
	local data = cache[player.UserId]
	if not data then return false end
	for _, id in ipairs(data.UnlockedItems) do
		if id == itemId then return false end -- ya desbloqueado
	end
	table.insert(data.UnlockedItems, itemId)
	return true
end

function PlayerDataManager.HasItem(player, itemId)
	local data = cache[player.UserId]
	if not data then return false end
	for _, id in ipairs(data.UnlockedItems) do
		if id == itemId then return true end
	end
	return false
end

function PlayerDataManager.SetEquippedTrail(player, itemId)
	local data = cache[player.UserId]
	if not data then return false end
	-- itemId = nil → desequipar
	if itemId ~= nil and not PlayerDataManager.HasItem(player, itemId) then return false end
	data.EquippedTrail = itemId
	return true
end

return PlayerDataManager
