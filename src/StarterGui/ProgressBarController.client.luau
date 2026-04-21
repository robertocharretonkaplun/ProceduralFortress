local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local gui = script.Parent
local background = gui:WaitForChild("Background")
local bar = background:WaitForChild("Bar")
local stateLabel = background:WaitForChild("StateLabel")

local checkpointsFolder = Workspace:WaitForChild("Checkpoints")

-- Función para actualizar la UI
local function updateProgressBar(currentStage)
	-- ¡NUEVO! Leemos el total que el servidor verificó (si por alguna razón falla, usamos 2 como mínimo)
	local totalStages = checkpointsFolder:GetAttribute("TotalCheckpoints") or 2
	if totalStages == 0 then totalStages = 1 end -- Evitar dividir por cero

	local percentage = currentStage / totalStages
	percentage = math.clamp(percentage, 0, 1) -- Asegura que no pase del 100%

	-- Animación suave de la barra
	local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local tween = TweenService:Create(bar, tweenInfo, {Size = UDim2.new(percentage, 0, 1, 0)})
	tween:Play()

	-- Actualizar el texto
	if currentStage == 0 then
		stateLabel.Text = "Pisa el Checkpoint 1 para empezar"
	elseif currentStage >= totalStages then
		stateLabel.Text = "Nivel Completado!"
	else
		stateLabel.Text = "Progreso: " .. currentStage .. " / " .. totalStages
	end
end

-- Tarea en segundo plano para inicializar
task.spawn(function()
	local leaderstats = player:WaitForChild("leaderstats", 15)
	if not leaderstats then return end

	local stage = leaderstats:WaitForChild("Stage", 15)
	if not stage then return end

	-- Escuchar cambios en el valor
	stage.Changed:Connect(function(newValue)
		updateProgressBar(newValue)
	end)

	-- Llamada inicial
	updateProgressBar(stage.Value)
end)