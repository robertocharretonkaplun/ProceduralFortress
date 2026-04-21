local ServerStorage     = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players           = game:GetService("Players")

local Economy           = require(ReplicatedStorage.Shared.Economy)
local PlayerDataManager = require(script.Parent.PlayerDataManager)

local starTemplate = ServerStorage:WaitForChild("Star")
local starEvent    = ReplicatedStorage:WaitForChild("Events"):WaitForChild("StarEvent")
local refFolder    = workspace:WaitForChild("Stars")

-- Registro por sesión de qué estrellas ya recogió cada jugador
local collected = {}

local function spawnStars()
	for _, ref in pairs(refFolder:GetChildren()) do
		if ref:IsA("BasePart") then
			local star  = starTemplate:Clone()
			star.Name   = ref.Name
			star.CFrame = ref.CFrame
			star.Parent = workspace
			star:AddTag("Star")
			ref:Destroy()
		end
	end
end

spawnStars()

Players.PlayerAdded:Connect(function(player)
	collected[player.UserId] = {}
end)

starEvent.OnServerEvent:Connect(function(player, starName)
	if not collected[player.UserId] then return end
	if collected[player.UserId][starName] then return end

	local starPart = workspace:FindFirstChild(starName)
	if starPart then
		collected[player.UserId][starName] = true
		PlayerDataManager.AddCurrency(player, Economy.Currencies.Stars, 1)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	collected[player.UserId] = nil
end)
