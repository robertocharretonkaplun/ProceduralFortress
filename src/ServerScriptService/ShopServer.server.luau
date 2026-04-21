-- PF-004 / PF-005: Servidor de tienda y equipamiento
-- Crea los RemoteEvents necesarios y gestiona compras, equipamiento y re-aplicación
-- de estelas al respawnear. Requiere TrailManager y PlayerDataManager.

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Economy           = require(ReplicatedStorage.Shared.Economy)
local ItemCatalog       = require(ReplicatedStorage.Shared.ItemCatalog)
local PlayerDataManager = require(script.Parent.PlayerDataManager)
local TrailManager      = require(script.Parent.TrailManager)

-- ── Crear RemoteEvents en la carpeta Events ───────────────────────────────────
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

local purchaseEvent  = getOrCreate("RemoteEvent",    "PurchaseItem")
local equipEvent     = getOrCreate("RemoteEvent",    "EquipItem")
local unequipEvent   = getOrCreate("RemoteEvent",    "UnequipTrail")
local shopResponse   = getOrCreate("RemoteEvent",    "ShopResponse")
local getDataFunc    = getOrCreate("RemoteFunction", "GetShopData")

-- ── RemoteFunction: el cliente solicita catálogo + estado del jugador ─────────
getDataFunc.OnServerInvoke = function(player)
	local data = PlayerDataManager.WaitForData(player)
	if not data then return nil end
	return {
		Stars         = data.Stars,
		Gems          = data.Gems,
		UnlockedItems = data.UnlockedItems,
		EquippedTrail = data.EquippedTrail,
		Catalog       = ItemCatalog.GetByType("Trail"),
	}
end

-- ── Comprar ítem ──────────────────────────────────────────────────────────────
purchaseEvent.OnServerEvent:Connect(function(player, itemId)
	local item = ItemCatalog.GetById(itemId)
	if not item or not item.Enabled then
		shopResponse:FireClient(player, { ok = false, action = "purchase", msg = "Ítem no disponible." })
		return
	end

	if PlayerDataManager.HasItem(player, itemId) then
		shopResponse:FireClient(player, { ok = false, action = "purchase", msg = "Ya tienes este ítem." })
		return
	end

	local spent = PlayerDataManager.SpendCurrency(player, item.Currency, item.Cost)
	if not spent then
		shopResponse:FireClient(player, { ok = false, action = "purchase", msg = "Saldo insuficiente." })
		return
	end

	PlayerDataManager.UnlockItem(player, itemId)

	local data = PlayerDataManager.GetData(player)
	shopResponse:FireClient(player, {
		ok           = true,
		action       = "purchase",
		itemId       = itemId,
		Stars        = data.Stars,
		Gems         = data.Gems,
		UnlockedItems = data.UnlockedItems,
	})
end)

-- ── Equipar ítem ──────────────────────────────────────────────────────────────
equipEvent.OnServerEvent:Connect(function(player, itemId)
	if not PlayerDataManager.HasItem(player, itemId) then
		shopResponse:FireClient(player, { ok = false, action = "equip", msg = "No tienes este ítem." })
		return
	end

	local item = ItemCatalog.GetById(itemId)
	if not item then return end

	PlayerDataManager.SetEquippedTrail(player, itemId)
	TrailManager.Apply(player, item.TrailAsset)

	shopResponse:FireClient(player, {
		ok            = true,
		action        = "equip",
		itemId        = itemId,
		EquippedTrail = itemId,
	})
end)

-- ── Desequipar estela ────────────────────────────────────────────────────────
unequipEvent.OnServerEvent:Connect(function(player)
	PlayerDataManager.SetEquippedTrail(player, nil)
	TrailManager.Remove(player)

	shopResponse:FireClient(player, {
		ok            = true,
		action        = "unequip",
		EquippedTrail = nil,
	})
end)

-- ── Re-aplicar estela al respawnear ──────────────────────────────────────────
Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		local data = PlayerDataManager.WaitForData(player)
		if not (data and data.EquippedTrail) then return end

		local item = ItemCatalog.GetById(data.EquippedTrail)
		if not item then return end

		task.wait(0.3)  -- dar tiempo al personaje de cargar completamente
		TrailManager.ApplyToCharacter(character, item.TrailAsset)
	end)
end)
