--!strict
-- Config.luau (Shared)
-- Todas as criaturas, biomas e números de balanceamento do jogo.
-- Criaturas e nomes 100% originais.
-- spriteId: cole aqui o ID do decal (ex.: "rbxassetid://123456789") depois de
-- subir a imagem no Roblox. Vazio ("") = placeholder colorido com a inicial.

local Config = {}

Config.GameName = "Caçador Pixel: Lendas Selvagens"

-- Balanceamento geral -------------------------------------------------------
Config.Balance = {
	BaseClickDamage = 1,
	BaseCritChance = 0.10, -- 10%
	CritMultiplier = 5,
	ClickCooldown = 0.12, -- segundos mínimos entre cliques aceitos (anti-exploit)
	DpsTickSeconds = 1,
	BossEveryPhases = 10,
	BossHpMultiplier = 8,
	BossRewardMultiplier = 6,
	BossTimeLimit = 30, -- segundos
	PhaseHpGrowth = 1.18, -- HP do inimigo cresce 18% por fase
	PhaseRewardGrowth = 1.15,
	AutosaveSeconds = 60,
	RebirthRequiredLevel = 15,
	RebirthBonusPerRebirth = 0.5, -- +50% de dano (clique e DPS) por rebirth
	DuplicateCaptureGems = 3, -- captura repetida vira gemas
}

-- Custos de upgrade: custo = Base * Growth ^ nívelAtual
Config.Upgrades = {
	ClickDamage = { BaseCost = 25, Growth = 1.55, DamagePerLevel = 1 },
	CritChance = { BaseCost = 150, Growth = 2.1, ChancePerLevel = 0.01, MaxLevel = 40 },
	Evolve = { BaseCost = 60, Growth = 1.7, DpsGrowthPerLevel = 0.35 }, -- +35% DPS por nível da criatura
}

-- Biomas --------------------------------------------------------------------
-- unlockLevel = nível do caçador necessário para entrar.
Config.Biomes = {
	{ id = "floresta", name = "Floresta Esmeralda", unlockLevel = 1, hpMult = 1, rewardMult = 1, color = Color3.fromRGB(46, 125, 50) },
	{ id = "deserto", name = "Dunas de Vidro", unlockLevel = 5, hpMult = 4, rewardMult = 4, color = Color3.fromRGB(201, 162, 39) },
	{ id = "gelo", name = "Tundra Silenciosa", unlockLevel = 10, hpMult = 14, rewardMult = 13, color = Color3.fromRGB(120, 190, 220) },
	{ id = "vulcao", name = "Coração de Cinzas", unlockLevel = 16, hpMult = 45, rewardMult = 42, color = Color3.fromRGB(183, 65, 14) },
	{ id = "abismo", name = "Abismo Violeta", unlockLevel = 24, hpMult = 140, rewardMult = 130, color = Color3.fromRGB(106, 27, 154) },
}

-- Criaturas -----------------------------------------------------------------
-- rarity: comum | raro | epico | lendario (afeta peso de aparição e captura)
-- captureChance: chance base ao derrotar (0 a 1). Boss tem chance dobrada.
-- dpsBase: dano por segundo que a criatura capturada causa no nível 1.
Config.Creatures = {
	-- Floresta Esmeralda
	{ id = "folhito", name = "Folhito", biome = "floresta", rarity = "comum", hpBase = 12, rewardCoins = 6, rewardXp = 4, dpsBase = 1, captureChance = 0.35, color = Color3.fromRGB(102, 187, 106), spriteId = "" },
	{ id = "cogumeloide", name = "Cogumeloide", biome = "floresta", rarity = "comum", hpBase = 20, rewardCoins = 9, rewardXp = 6, dpsBase = 2, captureChance = 0.30, color = Color3.fromRGB(239, 83, 80), spriteId = "" },
	{ id = "raizancestral", name = "Raiz Ancestral", biome = "floresta", rarity = "raro", hpBase = 55, rewardCoins = 28, rewardXp = 16, dpsBase = 6, captureChance = 0.18, color = Color3.fromRGB(62, 39, 35), spriteId = "" },
	-- Dunas de Vidro
	{ id = "escorpiolume", name = "Escorpiolume", biome = "deserto", rarity = "comum", hpBase = 30, rewardCoins = 16, rewardXp = 9, dpsBase = 4, captureChance = 0.32, color = Color3.fromRGB(255, 213, 79), spriteId = "" },
	{ id = "miragex", name = "Miragex", biome = "deserto", rarity = "raro", hpBase = 80, rewardCoins = 45, rewardXp = 24, dpsBase = 11, captureChance = 0.16, color = Color3.fromRGB(255, 171, 64), spriteId = "" },
	-- Tundra Silenciosa
	{ id = "flocovivo", name = "Floco Vivo", biome = "gelo", rarity = "comum", hpBase = 45, rewardCoins = 26, rewardXp = 14, dpsBase = 8, captureChance = 0.30, color = Color3.fromRGB(179, 229, 252), spriteId = "" },
	{ id = "lobogeleira", name = "Lobo Geleira", biome = "gelo", rarity = "raro", hpBase = 130, rewardCoins = 75, rewardXp = 40, dpsBase = 20, captureChance = 0.15, color = Color3.fromRGB(84, 140, 190), spriteId = "" },
	{ id = "aurorix", name = "Aurorix", biome = "gelo", rarity = "epico", hpBase = 320, rewardCoins = 200, rewardXp = 95, dpsBase = 48, captureChance = 0.08, color = Color3.fromRGB(0, 230, 180), spriteId = "" },
	-- Coração de Cinzas
	{ id = "brasinha", name = "Brasinha", biome = "vulcao", rarity = "comum", hpBase = 70, rewardCoins = 42, rewardXp = 22, dpsBase = 15, captureChance = 0.28, color = Color3.fromRGB(255, 112, 67), spriteId = "" },
	{ id = "magmatouro", name = "Magmatouro", biome = "vulcao", rarity = "epico", hpBase = 520, rewardCoins = 340, rewardXp = 150, dpsBase = 85, captureChance = 0.07, color = Color3.fromRGB(191, 54, 12), spriteId = "" },
	-- Abismo Violeta
	{ id = "sombriolho", name = "Sombriolho", biome = "abismo", rarity = "raro", hpBase = 240, rewardCoins = 150, rewardXp = 80, dpsBase = 42, captureChance = 0.13, color = Color3.fromRGB(149, 117, 205), spriteId = "" },
	{ id = "vazioeterno", name = "Vazio Eterno", biome = "abismo", rarity = "lendario", hpBase = 1500, rewardCoins = 1200, rewardXp = 500, dpsBase = 260, captureChance = 0.03, color = Color3.fromRGB(49, 27, 146), spriteId = "" },
}

-- Peso de aparição por raridade (maior = aparece mais)
Config.RarityWeight = { comum = 60, raro = 28, epico = 10, lendario = 2 }

-- Índices rápidos ------------------------------------------------------------
Config.CreatureById = {}
for _, creature in ipairs(Config.Creatures) do
	Config.CreatureById[creature.id] = creature
end

Config.BiomeById = {}
for _, biome in ipairs(Config.Biomes) do
	Config.BiomeById[biome.id] = biome
end

function Config.creaturesOfBiome(biomeId: string)
	local list = {}
	for _, creature in ipairs(Config.Creatures) do
		if creature.biome == biomeId then
			table.insert(list, creature)
		end
	end
	return list
end

function Config.xpForNextLevel(level: number): number
	return math.floor(50 * (level ^ 1.4))
end

function Config.upgradeCost(kind: string, currentLevel: number): number
	local def = Config.Upgrades[kind]
	return math.floor(def.BaseCost * (def.Growth ^ currentLevel))
end

function Config.creatureDps(creatureId: string, level: number): number
	local def = Config.CreatureById[creatureId]
	if not def then
		return 0
	end
	return def.dpsBase * (1 + Config.Upgrades.Evolve.DpsGrowthPerLevel * (level - 1))
end

return Config
