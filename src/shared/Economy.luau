-- PF-001: Definición formal de economía del juego
-- Estrellas = moneda principal (se gana jugando y con recompensas diarias)
-- Gemas     = moneda premium (más difícil de obtener)

return {
	Currencies = {
		Stars = "Stars",
		Gems  = "Gems",
	},

	StartingBalance = {
		Stars = 0,
		Gems  = 0,
	},

	Rules = {
		Stars = {
			MaxBalance  = 999999,
			Description = "Moneda principal, ganada jugando y con recompensas diarias.",
		},
		Gems = {
			MaxBalance  = 99999,
			Description = "Moneda premium, de obtención más difícil.",
		},
	},
}
