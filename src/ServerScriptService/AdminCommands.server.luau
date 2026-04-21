-- Comandos de administrador por chat
-- Uso: /giveStars [username] [cantidad]
--      /giveGems  [username] [cantidad]
--
-- Solo los userIds en ADMINS pueden usar estos comandos.
-- El dueño del lugar se agrega automáticamente.

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Economy           = require(ReplicatedStorage.Shared.Economy)
local PlayerDataManager = require(script.Parent.PlayerDataManager)

-- ── Lista de admins (agrega tu userId aquí) ───────────────────────────────────
local ADMINS = {
	-- Ejemplo: 123456789,
}

local function isAdmin(player)
	if game.CreatorType == Enum.CreatorType.User and player.UserId == game.CreatorId then
		return true
	end
	for _, id in ipairs(ADMINS) do
		if player.UserId == id then return true end
	end
	return false
end

-- ── Buscar jugador por username (insensible a mayúsculas) ─────────────────────
local function findPlayer(username)
	local lower = username:lower()
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Name:lower() == lower or p.DisplayName:lower() == lower then
			return p
		end
	end
	return nil
end

-- ── Respuesta en chat al admin ────────────────────────────────────────────────
local function reply(player, msg)
	-- Usa el sistema de chat del servidor para enviar un mensaje privado al admin
	local ok = pcall(function()
		game:GetService("Chat"):Chat(player.Character and player.Character:FindFirstChild("Head"), msg, Enum.ChatColor.Green)
	end)
	if not ok then
		-- Fallback: imprime en consola
		print("[AdminCmd → " .. player.Name .. "] " .. msg)
	end
end

-- ── Parsear y ejecutar comando ────────────────────────────────────────────────
local function handleCommand(sender, raw)
	-- Solo procesa mensajes que empiecen con "/"
	if raw:sub(1, 1) ~= "/" then return end

	local parts = {}
	for word in raw:gmatch("%S+") do
		table.insert(parts, word)
	end

	local cmd = parts[1]:lower()

	-- /giveStars [username] [cantidad]
	if cmd == "/givestars" or cmd == "/gs" then
		if not isAdmin(sender) then return end

		local username = parts[2]
		local amount   = tonumber(parts[3])

		if not username then
			reply(sender, "Uso: /giveStars [username] [cantidad]")
			return
		end
		if not amount or amount <= 0 then
			reply(sender, "Cantidad inválida. Usa un número positivo.")
			return
		end

		local target = findPlayer(username)
		if not target then
			reply(sender, "Jugador '" .. username .. "' no encontrado en el servidor.")
			return
		end

		PlayerDataManager.AddCurrency(target, Economy.Currencies.Stars, amount)
		reply(sender, "✅ +" .. amount .. " Estrellas → " .. target.Name)
		print("[AdminCmd] " .. sender.Name .. " dio " .. amount .. " Estrellas a " .. target.Name)

	-- /giveGems [username] [cantidad]
	elseif cmd == "/givegems" or cmd == "/gg" then
		if not isAdmin(sender) then return end

		local username = parts[2]
		local amount   = tonumber(parts[3])

		if not username then
			reply(sender, "Uso: /giveGems [username] [cantidad]")
			return
		end
		if not amount or amount <= 0 then
			reply(sender, "Cantidad inválida. Usa un número positivo.")
			return
		end

		local target = findPlayer(username)
		if not target then
			reply(sender, "Jugador '" .. username .. "' no encontrado en el servidor.")
			return
		end

		PlayerDataManager.AddCurrency(target, Economy.Currencies.Gems, amount)
		reply(sender, "✅ +" .. amount .. " Gemas → " .. target.Name)
		print("[AdminCmd] " .. sender.Name .. " dio " .. amount .. " Gemas a " .. target.Name)
	end
end

-- ── Conectar el evento de chat a cada jugador ─────────────────────────────────
local function onPlayerAdded(player)
	player.Chatted:Connect(function(message)
		handleCommand(player, message)
	end)
end

for _, player in ipairs(Players:GetPlayers()) do
	onPlayerAdded(player)
end

Players.PlayerAdded:Connect(onPlayerAdded)
