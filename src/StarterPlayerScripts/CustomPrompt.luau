local ProximityPromptService = game:GetService("ProximityPromptService")
local TweenService = game:GetService("TweenService")

-- Función para crear tu diseño personalizado (Más pequeño)
local function CreateCustomPrompt(prompt)

	-- 1. Creamos un BillboardGui (La "pantalla" flotante)
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "CustomPrompt"
	billboard.AlwaysOnTop = true
	billboard.Size = UDim2.fromOffset(100, 30) -- AQUI CAMBIAS EL TAMAÑO (Ancho, Alto)
	billboard.StudsOffset = Vector3.new(0, 2, 0) -- Altura sobre la parte

	-- 2. El fondo (Frame)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	frame.BackgroundTransparency = 0.5
	frame.Parent = billboard

	-- Borde redondeado
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, 6)
	uiCorner.Parent = frame

	-- 3. Texto de la Tecla (Ej: "E")
	local keyLabel = Instance.new("TextLabel")
	keyLabel.Text = prompt.KeyboardKeyCode.Name -- Toma la tecla configurada (E)
	keyLabel.Size = UDim2.fromScale(0.3, 1)
	keyLabel.Position = UDim2.fromScale(0, 0)
	keyLabel.BackgroundTransparency = 1
	keyLabel.TextColor3 = Color3.new(1, 1, 1)
	keyLabel.Font = Enum.Font.GothamBold
	keyLabel.TextSize = 14 -- Tamaño de letra
	keyLabel.Parent = frame

	-- 4. Texto de la Acción (Ej: "Vender")
	local actionLabel = Instance.new("TextLabel")
	actionLabel.Text = prompt.ActionText
	actionLabel.Size = UDim2.fromScale(0.7, 1)
	actionLabel.Position = UDim2.fromScale(0.3, 0)
	actionLabel.BackgroundTransparency = 1
	actionLabel.TextColor3 = Color3.new(1, 1, 1)
	actionLabel.Font = Enum.Font.GothamSemibold
	actionLabel.TextSize = 12 -- Tamaño de letra más pequeño
	actionLabel.TextXAlignment = Enum.TextXAlignment.Left
	actionLabel.Parent = frame

	-- 5. Barra de progreso (opcional, para hold duration)
	-- ... se puede agregar aquí si lo necesitas

	return billboard
end

-- EVENTO: Cuando aparece un prompt
ProximityPromptService.PromptShown:Connect(function(prompt, inputType)
	if prompt.Style == Enum.ProximityPromptStyle.Custom then

		-- Crear nuestro diseño
		local promptUI = CreateCustomPrompt(prompt)
		promptUI.Adornee = prompt.Parent -- Se pega a la parte del prompt
		promptUI.Parent = prompt.Parent  -- Se guarda dentro de la parte

		-- Animación simple de aparición (Pop up)
		promptUI.Size = UDim2.fromOffset(0, 0)
		TweenService:Create(promptUI, TweenInfo.new(0.2), {Size = UDim2.fromOffset(100, 30)}):Play()
	end
end)

-- EVENTO: Cuando el prompt desaparece (te alejas)
ProximityPromptService.PromptHidden:Connect(function(prompt)
	if prompt.Parent then -- Verificar que la parte aun existe
		local gui = prompt.Parent:FindFirstChild("CustomPrompt")
		if gui then
			gui:Destroy()
		end
	end
end)

-- EVENTO: Cuando cambia el texto (Ej: de "Vacío" a "Vender")
ProximityPromptService.PromptButtonHoldBegan:Connect(function(prompt)
	-- Aquí podrías animar el color si quieres
end)