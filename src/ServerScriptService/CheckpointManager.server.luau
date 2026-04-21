local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlayerDataManager = require(script.Parent.PlayerDataManager)

local checkpointsFolder = workspace:WaitForChild("Checkpoints")

local totalCheckpoints = 0
for _, child in ipairs(checkpointsFolder:GetChildren()) do
	if tonumber(child.Name) then
		totalCheckpoints += 1
	end
end

checkpointsFolder:SetAttribute("TotalCheckpoints", totalCheckpoints)
print("[SERVER] Total de checkpoints:", totalCheckpoints)

Players.PlayerAdded:Connect(function(player)
	local data = PlayerDataManager.WaitForData(player)

	player.CharacterAdded:Connect(function(character)
		task.wait(0.2)
		if data and data.Stage > 0 then
			local cp = checkpointsFolder:FindFirstChild(tostring(data.Stage))
			if cp then
				character:PivotTo(cp.CFrame + Vector3.new(0, 3, 0))
			end
		end
	end)
end)

for _, checkpoint in ipairs(checkpointsFolder:GetChildren()) do
	local cpNumber = tonumber(checkpoint.Name)
	if not cpNumber then continue end

	checkpoint.Touched:Connect(function(hit)
		local character = hit.Parent
		if not (character and character:FindFirstChild("Humanoid")) then return end

		local player = Players:GetPlayerFromCharacter(character)
		if not player then return end

		local data = PlayerDataManager.GetData(player)
		if not data then return end

		if data.Stage ~= (cpNumber - 1) then return end

		PlayerDataManager.SetStage(player, cpNumber)

		if cpNumber == 1 then
			player:SetAttribute("StartTime", workspace:GetServerTimeNow())
			player:SetAttribute("TimerRunning", true)

		elseif cpNumber == totalCheckpoints then
			if player:GetAttribute("TimerRunning") then
				player:SetAttribute("TimerRunning", false)
				local timeTaken = workspace:GetServerTimeNow() - player:GetAttribute("StartTime")
				local finalTime = math.floor(timeTaken * 100) / 100
				PlayerDataManager.SetBestTime(player, finalTime)
			end
		end
	end)
end
