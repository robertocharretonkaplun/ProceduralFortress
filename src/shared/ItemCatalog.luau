-- PF-003: Catálogo de ítems orientado a datos
-- TrailAsset: nombre exacto del objeto en ServerStorage.Trails
-- Agregar nuevos ítems aquí sin tocar lógica de compra o visualización.

local Economy = require(script.Parent.Economy)
local C = Economy.Currencies

local catalog = {
	-- ── Estelas ─────────────────────────────────────────────────────────────
	{
		Id          = "trail_dark_lightning",
		Name        = "Dark Lightning",
		Type        = "Trail",
		TrailAsset  = "Dark Lightning Trail",  -- nombre en ServerStorage.Trails
		Rarity      = "Epic",
		Cost        = 100,
		Currency    = C.Stars,
		Enabled     = true,
		Description = "Una estela electrizante de relámpago oscuro.",
	},
	-- Plantillas para futuras estelas (Enabled = false hasta tener los assets)
	{
		Id          = "trail_fire",
		Name        = "Estela de Fuego",
		Type        = "Trail",
		TrailAsset  = "Fire Trail",
		Rarity      = "Rare",
		Cost        = 60,
		Currency    = C.Stars,
		Enabled     = true,
		Description = "Una estela ardiente para los más rápidos.",
	},
	{
		Id          = "trail_ice",
		Name        = "Estela de Hielo",
		Type        = "Trail",
		TrailAsset  = "Ice Trail",
		Rarity      = "Rare",
		Cost        = 60,
		Currency    = C.Stars,
		Enabled     = true,
		Description = "Una estela fría y elegante.",
	},
	{
		Id          = "trail_galaxy",
		Name        = "Estela Galáctica",
		Type        = "Trail",
		TrailAsset  = "Galaxy Trail",
		Rarity      = "Legendary",
		Cost        = 15,
		Currency    = C.Gems,
		Enabled     = true,
		Description = "Una estela de otro mundo.",
	},
}

local ItemCatalog = {}
ItemCatalog.All = catalog

function ItemCatalog.GetById(id)
	for _, item in ipairs(catalog) do
		if item.Id == id then return item end
	end
	return nil
end

function ItemCatalog.GetByType(itemType)
	local result = {}
	for _, item in ipairs(catalog) do
		if item.Type == itemType and item.Enabled then
			table.insert(result, item)
		end
	end
	return result
end

return ItemCatalog
