local Players                = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage      = game:GetService("ReplicatedStorage")
local CollectionService      = game:GetService("CollectionService")

local player   = Players.LocalPlayer
local gemEvent = ReplicatedStorage:WaitForChild("Events"):WaitForChild("GemEvent")

local GEM_TAG  = "Gem"

-- Detecta si el prompt pertenece a un Gem
local function isGemPrompt(prompt)
	local part = prompt.Parent
	if not part then return false end
	if CollectionService:HasTag(part, GEM_TAG) then return true end
	local model = part.Parent
	return model ~= nil and CollectionService:HasTag(model, GEM_TAG)
end

-- Devuelve el objeto raíz del gem (Model o BasePart)
local function getGemRoot(prompt)
	local part = prompt.Parent
	if CollectionService:HasTag(part, GEM_TAG) then return part end
	return part.Parent
end

-- UI de prompt customizado
local function createPromptUI(prompt)
	local gui = Instance.new("ScreenGui")
	gui.Name           = "GemPromptUI"
	gui.ResetOnSpawn   = false
	gui.IgnoreGuiInset = true

	local frame = Instance.new("Frame")
	frame.Size                = UDim2.new(0, 240, 0, 64)
	frame.AnchorPoint         = Vector2.new(0.5, 1)
	frame.Position            = UDim2.new(0.5, 0, 0.85, 0)
	frame.BackgroundColor3    = Color3.fromRGB(15, 15, 25)
	frame.BackgroundTransparency = 0.15
	frame.BorderSizePixel     = 0
	frame.Parent              = gui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent       = frame

	local stroke = Instance.new("UIStroke")
	stroke.Color     = Color3.fromRGB(255, 210, 60)
	stroke.Thickness = 2
	stroke.Parent    = frame

	local gemName = Instance.new("TextLabel")
	gemName.Size                = UDim2.new(1, -12, 0.55, 0)
	gemName.Position            = UDim2.new(0, 6, 0, 4)
	gemName.BackgroundTransparency = 1
	gemName.TextColor3          = Color3.fromRGB(255, 220, 80)
	gemName.TextScaled          = true
	gemName.Font                = Enum.Font.GothamBold
	gemName.Text                = prompt.ObjectText
	gemName.Parent              = frame

	local hint = Instance.new("TextLabel")
	hint.Size                = UDim2.new(1, -12, 0.4, 0)
	hint.Position            = UDim2.new(0, 6, 0.58, 0)
	hint.BackgroundTransparency = 1
	hint.TextColor3          = Color3.fromRGB(190, 190, 190)
	hint.TextScaled          = true
	hint.Font                = Enum.Font.Gotham
	hint.Text                = "[E]  " .. prompt.ActionText
	hint.Parent              = frame

	gui.Parent = player.PlayerGui
	return gui
end

local activeUIs = {}

ProximityPromptService.PromptShown:Connect(function(prompt, _inputType)
	if not isGemPrompt(prompt) then return end
	if activeUIs[prompt] then return end
	activeUIs[prompt] = createPromptUI(prompt)
end)

ProximityPromptService.PromptHidden:Connect(function(prompt)
	if activeUIs[prompt] then
		activeUIs[prompt]:Destroy()
		activeUIs[prompt] = nil
	end
end)

ProximityPromptService.PromptTriggered:Connect(function(prompt, triggeringPlayer)
	if triggeringPlayer ~= player then return end
	if not isGemPrompt(prompt) then return end

	local gem = getGemRoot(prompt)
	if not gem then return end

	-- Feedback visual inmediato (lado cliente)
	local function hide(instance)
		if instance:IsA("BasePart") then
			instance.Transparency = 1
			instance.CanCollide   = false
		elseif instance:IsA("ParticleEmitter") or instance:IsA("PointLight") then
			instance.Enabled = false
		end
	end

	if gem:IsA("BasePart") then
		hide(gem)
	else
		for _, v in ipairs(gem:GetDescendants()) do
			hide(v)
		end
	end

	gemEvent:FireServer(gem.Name)

	if activeUIs[prompt] then
		activeUIs[prompt]:Destroy()
		activeUIs[prompt] = nil
	end
end)
