local CollectionService      = game:GetService("CollectionService")
local ReplicatedStorage      = game:GetService("ReplicatedStorage")
local ServerStorage          = game:GetService("ServerStorage")

local PlayerDataManager = require(script.Parent.PlayerDataManager)
local Economy           = require(ReplicatedStorage.Shared.Economy)

local gemsFolder  = ServerStorage:WaitForChild("Gems")
local spawnVolume = workspace:WaitForChild("Levels")
                            :WaitForChild("MainZone")
                            :WaitForChild("SpawnVolume")

-- Crear GemEvent si no existe
local eventsFolder = ReplicatedStorage:WaitForChild("Events")
local gemEvent = eventsFolder:FindFirstChild("GemEvent")
if not gemEvent then
	gemEvent = Instance.new("RemoteEvent")
	gemEvent.Name   = "GemEvent"
	gemEvent.Parent = eventsFolder
end

local GEM_TAG        = "Gem"
local GEMS_PER_LEVEL = 5

-- Recopila las plantillas ordenadas: Level1, Level2, ...
local function getGemLevels()
	local levels = {}
	local i = 1
	while gemsFolder:FindFirstChild("Level" .. i) do
		levels[i] = gemsFolder:FindFirstChild("Level" .. i)
		i += 1
	end
	return levels
end

local function getPrimaryPart(gem)
	if gem:IsA("BasePart") then return gem end
	return gem.PrimaryPart or gem:FindFirstChildWhichIsA("BasePart")
end

local function spawnGem(template, position, levelNumber)
	local gem      = template:Clone()
	gem.Name       = template.Name .. "_" .. tostring(workspace:GetServerTimeNow() * 1000):gsub("%.", "") .. tostring(math.random(100, 999))

	if gem:IsA("Model") then
		gem:PivotTo(CFrame.new(position))
	else
		gem.CFrame   = CFrame.new(position)
		gem.Anchored = true
	end

	gem:SetAttribute("GemLevel", levelNumber)
	gem.Parent = workspace
	CollectionService:AddTag(gem, GEM_TAG)

	local part = getPrimaryPart(gem)
	if part then
		local prompt = Instance.new("ProximityPrompt")
		prompt.Style                  = Enum.ProximityPromptStyle.Custom
		prompt.MaxActivationDistance  = 8
		prompt.HoldDuration           = 0
		prompt.ActionText             = "Recoger"
		prompt.ObjectText             = template.Name
		prompt.Parent                 = part
	end

	return gem
end

-- Divide el volumen verticalmente: arriba = Level1, abajo = LevelN
-- Funciona correctamente aunque el part esté rotado, trabajando en espacio local.
local function spawnAll(levels)
	local numLevels = #levels
	if numLevels == 0 then
		warn("GemSpawner: no se encontraron niveles en ServerStorage.Gems")
		return
	end

	local cf      = spawnVolume.CFrame
	local size    = spawnVolume.Size
	local worldUp = Vector3.new(0, 1, 0)

	-- Detecta cuál eje local está más alineado con el eje Y del mundo
	local axisCandidates = {
		{ dir = Vector3.new(1, 0, 0), half = size.X / 2 },
		{ dir = Vector3.new(0, 1, 0), half = size.Y / 2 },
		{ dir = Vector3.new(0, 0, 1), half = size.Z / 2 },
	}

	local heightIdx = 1
	local bestDot   = -math.huge
	for i, c in ipairs(axisCandidates) do
		local worldDir = cf:VectorToWorldSpace(c.dir)
		local dot = worldDir:Dot(worldUp)
		if math.abs(dot) > math.abs(bestDot) then
			bestDot   = dot
			heightIdx = i
		end
	end

	-- Si el eje apunta hacia abajo en el mundo, invertirlo para que "arriba" = Level1
	local heightDir  = axisCandidates[heightIdx].dir * (bestDot >= 0 and 1 or -1)
	local heightHalf = axisCandidates[heightIdx].half

	-- Los otros dos ejes se usan para dispersión aleatoria
	local spreadAxes = {}
	for i, c in ipairs(axisCandidates) do
		if i ~= heightIdx then
			table.insert(spreadAxes, c)
		end
	end

	for levelIndex, template in ipairs(levels) do
		-- t=1 arriba, t=0 abajo (en espacio local)
		local sectionTopT = 1 - (levelIndex - 1) / numLevels
		local sectionBotT = 1 - levelIndex       / numLevels

		for _ = 1, GEMS_PER_LEVEL do
			local t = sectionBotT + math.random() * (sectionTopT - sectionBotT)

			-- Offset en espacio local: heightDir * [-half, +half]
			local localPos = heightDir * (heightHalf * (2 * t - 1))

			for _, sc in ipairs(spreadAxes) do
				localPos = localPos + sc.dir * (math.random() - 0.5) * 2 * sc.half
			end

			local worldPos = cf:PointToWorldSpace(localPos)
			spawnGem(template, worldPos, levelIndex)
		end
	end
end

-- Colección: el cliente avisa con el nombre del gem
gemEvent.OnServerEvent:Connect(function(player, gemName)
	local gem = workspace:FindFirstChild(gemName)
	if not gem or not CollectionService:HasTag(gem, GEM_TAG) then return end

	local level  = gem:GetAttribute("GemLevel") or 1
	gem:Destroy()
	PlayerDataManager.AddCurrency(player, Economy.Currencies.Gems, level)
end)

spawnAll(getGemLevels())
