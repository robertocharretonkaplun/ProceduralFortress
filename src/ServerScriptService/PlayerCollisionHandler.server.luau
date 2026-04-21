local Players = game:GetService("Players")
local PhysicsService = game:GetService("PhysicsService")

-- Asegurarnos de que los grupos existen
pcall(function()
	PhysicsService:RegisterCollisionGroup("Shards")
	PhysicsService:RegisterCollisionGroup("Players")
	PhysicsService:CollisionGroupSetCollidable("Shards", "Players", false)
end)

-- Función para aplicar el grupo a las partes del personaje
local function onCharacterAdded(character)
	-- Esperamos un instante para asegurar que el cuerpo cargó completo
	task.wait(0.1) 

	for _, part in ipairs(character:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CollisionGroup = "Players"
		end
	end

	character.DescendantAdded:Connect(function(part)
		if part:IsA("BasePart") then
			part.CollisionGroup = "Players"
		end
	end)
end

local function onPlayerAdded(player)
	-- Si el jugador ya tiene a su personaje en el mapa (pasa mucho en Studio)
	if player.Character then
		onCharacterAdded(player.Character)
	end

	-- Cuando reaparezca después de morir
	player.CharacterAdded:Connect(onCharacterAdded)
end

-- ESTO ES LO QUE FALTABA: Aplicarlo a los jugadores que ya están en el servidor
for _, player in ipairs(Players:GetPlayers()) do
	onPlayerAdded(player)
end

Players.PlayerAdded:Connect(onPlayerAdded)