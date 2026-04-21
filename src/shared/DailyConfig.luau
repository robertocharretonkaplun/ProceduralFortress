-- PF-006 / PF-007: Configuración de recompensas diarias
-- Cambia esta tabla para ajustar las recompensas sin tocar la lógica central.
-- Índice = número de día (1-7).

return {
	Rewards = {
		{ Stars = 2  },
		{ Stars = 4  },
		{ Stars = 6  },
		{ Stars = 8  },
		{ Stars = 10 },
		{ Stars = 12 },
		{ Stars = 20, Gems = 2 },  -- Día 7: recompensa especial
	},
}
