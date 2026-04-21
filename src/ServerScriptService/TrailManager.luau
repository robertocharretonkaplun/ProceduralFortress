-- PF-005: Sistema de equipamiento de estelas
-- ModuleScript. Aplica/remueve los hijos de una plantilla de estela al HumanoidRootPart.
-- La plantilla padre (ej. "Dark Lightning Trail") es solo contenedor; se clonan sus hijos.

local ServerStorage = game:GetService("ServerStorage")
local trailsFolder  = ServerStorage:WaitForChild("Trails")

local ATTR = "PlayerTrail"  -- Atributo para identificar objetos de estela activos

local function removeTrail(character)
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	for _, obj in ipairs(root:GetChildren()) do
		if obj:GetAttribute(ATTR) then
			obj:Destroy()
		end
	end
end

-- Clona los hijos de la plantilla al HumanoidRootPart del personaje.
-- Repara las referencias Attachment0/Attachment1 del Trail tras la clonación.
local function applyTrail(character, trailAssetName)
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then return false end

	local template = trailsFolder:FindFirstChild(trailAssetName)
	if not template then
		warn("[TrailManager] No se encontró la plantilla:", trailAssetName)
		return false
	end

	removeTrail(character)

	-- Paso 1: clonar Attachments primero (el Trail los necesita por referencia)
	local attachMap = {}  -- nombre original → instancia clonada
	for _, child in ipairs(template:GetChildren()) do
		if child:IsA("Attachment") then
			local cloned = child:Clone()
			cloned:SetAttribute(ATTR, true)
			cloned.Parent = root
			attachMap[child.Name] = cloned
		end
	end

	-- Paso 2: clonar Trail y demás efectos, reparando referencias
	for _, child in ipairs(template:GetChildren()) do
		if child:IsA("Attachment") then continue end

		local cloned = child:Clone()
		cloned:SetAttribute(ATTR, true)

		if cloned:IsA("Trail") then
			-- Reparar Attachment0 / Attachment1 para que apunten a los clonados
			local a0 = cloned.Attachment0
			local a1 = cloned.Attachment1
			if a0 and attachMap[a0.Name] then cloned.Attachment0 = attachMap[a0.Name] end
			if a1 and attachMap[a1.Name] then cloned.Attachment1 = attachMap[a1.Name] end
		end

		cloned.Parent = root
	end

	return true
end

-- ── API pública ───────────────────────────────────────────────────────────────

local TrailManager = {}

function TrailManager.Apply(player, trailAssetName)
	local character = player.Character
	if character then
		applyTrail(character, trailAssetName)
	end
end

function TrailManager.ApplyToCharacter(character, trailAssetName)
	return applyTrail(character, trailAssetName)
end

function TrailManager.Remove(player)
	local character = player.Character
	if character then removeTrail(character) end
end

return TrailManager
