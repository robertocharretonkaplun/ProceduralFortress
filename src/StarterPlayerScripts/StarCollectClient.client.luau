local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local player = Players.LocalPlayer
local starEvent = ReplicatedStorage:WaitForChild("Events"):WaitForChild("StarEvent")

-- Configuración
local TAG_NAME = "Star" -- Asegúrate de que tu prefab en ServerStorage tenga este Tag o se lo pongas en el server

-- Función para ocultar la estrella LOCALMENTE
local function collectLocalStar(starPart)
	if starPart.Transparency == 1 then return end -- Ya la recolectamos

	-- 1. Efecto Visual Inmediato (Feedback instantáneo)
	-- Hacemos la estrella invisible e intocable SOLO para este jugador
	starPart.Transparency = 1
	starPart.CanCollide = false

	-- Si tiene particulas o efectos dentro, los apagamos
	for _, child in pairs(starPart:GetChildren()) do
		if child:IsA("ParticleEmitter") or child:IsA("PointLight") or child:IsA("Decal") then
			child.Enabled = false -- O Transparency = 1 según corresponda
		end
	end

	-- 2. Avisar al servidor para que nos sume el punto
	-- Enviamos el NOMBRE de la estrella (ej: "RefPos5")
	starEvent:FireServer(starPart.Name)

	-- NOTA: Tu otro script de UI (el del pop) detectará automáticamente
	-- el cambio en leaderstats.Stars, así que la animación de la UI funcionará sola.
end

-- Detectar colisiones
local function setupStarConnection(starPart)
	starPart.Touched:Connect(function(hit)
		local character = player.Character
		if hit.Parent == character then
			collectLocalStar(starPart)
		end
	end)
end

-- 1. Conectar las estrellas que ya existen al entrar
for _, star in pairs(CollectionService:GetTagged(TAG_NAME)) do
	setupStarConnection(star)
end

-- 2. Conectar nuevas estrellas si aparecen después
CollectionService:GetInstanceAddedSignal(TAG_NAME):Connect(setupStarConnection)