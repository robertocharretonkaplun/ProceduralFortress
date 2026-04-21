-- PF-006: Sistema de recompensas diarias de 7 días

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Economy           = require(ReplicatedStorage.Shared.Economy)
local DailyConfig       = require(ReplicatedStorage.Shared.DailyConfig)
local PlayerDataManager = require(script.Parent.PlayerDataManager)

local eventsFolder = ReplicatedStorage:WaitForChild("Events")
local function getOrCreate(class, name)
	local obj = eventsFolder:FindFirstChild(name)
	if not obj then
		obj = Instance.new(class)
		obj.Name   = name
		obj.Parent = eventsFolder
	end
	return obj
end

local claimEvent    = getOrCreate("RemoteEvent",    "ClaimDaily")
local getDailyFunc  = getOrCreate("RemoteFunction", "GetDailyStatus")

-- ── Utilidades de fecha ───────────────────────────────────────────────────────

local function dateStr(timestamp)
	return os.date("!%Y-%m-%d", timestamp)  -- UTC, formato "2026-04-17"
end

local function todayStr()
	return dateStr(os.time())
end

-- ¿El jugador puede reclamar hoy?
local function canClaim(data)
	return dateStr(data.LastClaimTime or 0) ~= todayStr()
end

-- Qué día corresponde reclamar ahora (respeta racha o reinicia)
local function nextDay(data)
	if (data.LastClaimTime or 0) == 0 then return 1 end
	local yesterday = dateStr(os.time() - 86400)
	if dateStr(data.LastClaimTime) == yesterday then
		-- Racha activa: avanzar al siguiente día (o reiniciar tras día 7)
		return (data.DailyStreak % 7) + 1
	else
		-- Se perdió un día: reiniciar desde 1
		return 1
	end
end

-- ── RemoteFunction: estado actual del daily para el cliente ───────────────────
getDailyFunc.OnServerInvoke = function(player)
	local data = PlayerDataManager.WaitForData(player)
	if not data then return nil end
	return {
		CanClaim    = canClaim(data),
		DailyStreak = data.DailyStreak or 0,
		NextDay     = nextDay(data),
		Rewards     = DailyConfig.Rewards,
	}
end

-- ── Evento: el cliente quiere reclamar ────────────────────────────────────────
claimEvent.OnServerEvent:Connect(function(player)
	local data = PlayerDataManager.GetData(player)
	if not data then return end

	if not canClaim(data) then
		claimEvent:FireClient(player, { ok = false, msg = "Ya reclamaste hoy." })
		return
	end

	local day    = nextDay(data)
	local reward = DailyConfig.Rewards[day]
	if not reward then return end

	-- Otorgar recompensas
	if reward.Stars then
		PlayerDataManager.AddCurrency(player, Economy.Currencies.Stars, reward.Stars)
	end
	if reward.Gems then
		PlayerDataManager.AddCurrency(player, Economy.Currencies.Gems, reward.Gems)
	end

	-- Actualizar estado (modifica el cache directamente)
	data.LastClaimTime = os.time()
	data.DailyStreak   = day

	local fresh = PlayerDataManager.GetData(player)
	claimEvent:FireClient(player, {
		ok          = true,
		day         = day,
		reward      = reward,
		Stars       = fresh.Stars,
		Gems        = fresh.Gems,
		DailyStreak = day,
	})
end)
