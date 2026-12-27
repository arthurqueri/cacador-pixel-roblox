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
	BossHpMultiplier = 6,
	BossRewardMultiplier = 6,
	BossTimeLimit = 30, -- segundos
	PhaseHpGrowth = 1.18, -- HP do inimigo cresce 18% por fase
	PhaseRewardGrowth = 1.15,
	AutosaveSeconds = 60,
	RebirthRequiredLevel = 15,
	RebirthBonusPerRebirth = 0.5, -- +50% de dano (clique e DPS) por rebirth
	DuplicateCaptureGems = 3, -- captura repetida vira gemas
	BaseCreatureSlots = 8, -- criaturas que contam para o DPS (as de maior DPS)
	OfflineCapSeconds = 8 * 3600, -- teto de ganhos offline: 8h
	OfflineFactor = 0.5, -- offline rende 50% do DPS passivo, em moedas
	OfflineMinSeconds = 60, -- abaixo disso nem mostra o modal de boas-vindas
	LeaderboardWriteSeconds = 120, -- throttle de escrita no OrderedDataStore
}

-- Custos de upgrade: custo = Base * Growth ^ nívelAtual
Config.Upgrades = {
	ClickDamage = { BaseCost = 25, Growth = 1.55, DamagePerLevel = 1 },
	CritChance = { BaseCost = 150, Growth = 2.1, ChancePerLevel = 0.01, MaxLevel = 40 },
	Evolve = { BaseCost = 60, Growth = 1.7, DpsGrowthPerLevel = 0.35 }, -- +35% DPS por nível da criatura
}

-- Biomas --------------------------------------------------------------------
-- unlockLevel = nível do caçador necessário para entrar.
-- backgroundId = ID do decal (assets/backgrounds/<id>.png); "" = cor sólida atual.
Config.Biomes = {
	{ id = "floresta", name = "Floresta Esmeralda", unlockLevel = 1, hpMult = 1, rewardMult = 1, color = Color3.fromRGB(46, 125, 50), backgroundId = "" }, -- floresta.png
	{ id = "deserto", name = "Dunas de Vidro", unlockLevel = 5, hpMult = 4, rewardMult = 4, color = Color3.fromRGB(201, 162, 39), backgroundId = "" }, -- deserto.png
	{ id = "gelo", name = "Tundra Silenciosa", unlockLevel = 10, hpMult = 14, rewardMult = 13, color = Color3.fromRGB(120, 190, 220), backgroundId = "" }, -- gelo.png
	{ id = "vulcao", name = "Coração de Cinzas", unlockLevel = 16, hpMult = 45, rewardMult = 42, color = Color3.fromRGB(183, 65, 14), backgroundId = "" }, -- vulcao.png
	{ id = "abismo", name = "Abismo Violeta", unlockLevel = 24, hpMult = 140, rewardMult = 130, color = Color3.fromRGB(106, 27, 154), backgroundId = "" }, -- abismo.png
}

-- Criaturas -----------------------------------------------------------------
-- rarity: comum | raro | epico | lendario (afeta peso de aparição e captura)
-- captureChance: chance base ao derrotar (0 a 1). Boss tem chance dobrada.
-- dpsBase: dano por segundo que a criatura capturada causa no nível 1.
-- spriteId: decal de assets/sprites/<arquivo>.png; "" = placeholder colorido.
Config.Creatures = {
	-- Floresta Esmeralda
	{ id = "folhito", name = "Folhito", biome = "floresta", rarity = "comum", hpBase = 12, rewardCoins = 6, rewardXp = 4, dpsBase = 1, captureChance = 0.35, color = Color3.fromRGB(102, 187, 106), spriteId = "" }, -- folhito.png
	{ id = "cogumeloide", name = "Cogumeloide", biome = "floresta", rarity = "comum", hpBase = 20, rewardCoins = 9, rewardXp = 6, dpsBase = 2, captureChance = 0.30, color = Color3.fromRGB(239, 83, 80), spriteId = "" }, -- cogumeloide.png
	{ id = "raizancestral", name = "Raiz Ancestral", biome = "floresta", rarity = "raro", hpBase = 55, rewardCoins = 28, rewardXp = 16, dpsBase = 6, captureChance = 0.18, color = Color3.fromRGB(62, 39, 35), spriteId = "" }, -- raiz-ancestral.png
	-- Dunas de Vidro
	{ id = "escorpiolume", name = "Escorpiolume", biome = "deserto", rarity = "comum", hpBase = 30, rewardCoins = 16, rewardXp = 9, dpsBase = 4, captureChance = 0.32, color = Color3.fromRGB(255, 213, 79), spriteId = "" }, -- escorpiolume.png
	{ id = "miragex", name = "Miragex", biome = "deserto", rarity = "raro", hpBase = 80, rewardCoins = 45, rewardXp = 24, dpsBase = 11, captureChance = 0.16, color = Color3.fromRGB(255, 171, 64), spriteId = "" }, -- miragex.png
	-- Tundra Silenciosa
	{ id = "flocovivo", name = "Floco Vivo", biome = "gelo", rarity = "comum", hpBase = 45, rewardCoins = 26, rewardXp = 14, dpsBase = 8, captureChance = 0.30, color = Color3.fromRGB(179, 229, 252), spriteId = "" }, -- floco-vivo.png
	{ id = "lobogeleira", name = "Lobo Geleira", biome = "gelo", rarity = "raro", hpBase = 130, rewardCoins = 75, rewardXp = 40, dpsBase = 20, captureChance = 0.15, color = Color3.fromRGB(84, 140, 190), spriteId = "" }, -- lobo-geleira.png
	{ id = "aurorix", name = "Aurorix", biome = "gelo", rarity = "epico", hpBase = 320, rewardCoins = 200, rewardXp = 95, dpsBase = 48, captureChance = 0.08, color = Color3.fromRGB(0, 230, 180), spriteId = "" }, -- aurorix.png
	-- Coração de Cinzas
	{ id = "brasinha", name = "Brasinha", biome = "vulcao", rarity = "comum", hpBase = 70, rewardCoins = 42, rewardXp = 22, dpsBase = 15, captureChance = 0.28, color = Color3.fromRGB(255, 112, 67), spriteId = "" }, -- brasinha.png
	{ id = "magmatouro", name = "Magmatouro", biome = "vulcao", rarity = "epico", hpBase = 520, rewardCoins = 340, rewardXp = 150, dpsBase = 85, captureChance = 0.07, color = Color3.fromRGB(191, 54, 12), spriteId = "" }, -- magmatouro.png
	-- Abismo Violeta
	{ id = "sombriolho", name = "Sombriolho", biome = "abismo", rarity = "raro", hpBase = 240, rewardCoins = 150, rewardXp = 80, dpsBase = 42, captureChance = 0.13, color = Color3.fromRGB(149, 117, 205), spriteId = "" }, -- sombriolho.png
	{ id = "vazioeterno", name = "Vazio Eterno", biome = "abismo", rarity = "lendario", hpBase = 1500, rewardCoins = 1200, rewardXp = 500, dpsBase = 260, captureChance = 0.03, color = Color3.fromRGB(49, 27, 146), spriteId = "" }, -- vazio-eterno.png
}

-- Peso de aparição por raridade (maior = aparece mais)
Config.RarityWeight = { comum = 60, raro = 28, epico = 10, lendario = 2 }

-- Ovos / Gacha com gemas (P1-5) -----------------------------------------------
-- spriteId: decal de assets/sprites/ovo-<bioma>.png; "" = placeholder colorido.
-- As chances exibidas e o sorteio no servidor usam Config.RarityWeight.
Config.Eggs = {
	{ id = "floresta", name = "Ovo da Floresta", biome = "floresta", gemCost = 5, color = Color3.fromRGB(76, 175, 80), spriteId = "" }, -- ovo-floresta.png
	{ id = "deserto", name = "Ovo do Deserto", biome = "deserto", gemCost = 10, color = Color3.fromRGB(235, 190, 50), spriteId = "" }, -- ovo-deserto.png
	{ id = "gelo", name = "Ovo de Gelo", biome = "gelo", gemCost = 18, color = Color3.fromRGB(120, 200, 235), spriteId = "" }, -- ovo-gelo.png
	{ id = "vulcao", name = "Ovo de Vulcão", biome = "vulcao", gemCost = 28, color = Color3.fromRGB(220, 90, 40), spriteId = "" },
	{ id = "abismo", name = "Ovo do Abismo", biome = "abismo", gemCost = 40, color = Color3.fromRGB(130, 60, 200), spriteId = "" }, -- ovo-abismo.png
}

-- Evento temporário (P2-1): fora do período (os.time no servidor) nunca aparece.
-- Para ativar, defina enabled = true e timestamps UTC (startUtc/endUtc).
Config.Event = {
	enabled = false,
	name = "Festival Celeste",
	startUtc = 0,
	endUtc = 0,
	spawnChance = 0.05, -- 5% de chance em qualquer bioma enquanto ativo
	rewardMult = 2,
	creature = {
		id = "baleiaceleste",
		name = "Baleia Celeste",
		biome = "evento",
		rarity = "lendario",
		hpBase = 200,
		rewardCoins = 180,
		rewardXp = 90,
		dpsBase = 55,
		captureChance = 0.12,
		color = Color3.fromRGB(99, 102, 241),
		spriteId = "", -- baleia-celeste.png
	},
}

-- Recompensa diária (calendário de 7 dias; dia 7 = recompensa grande) --------
Config.DailyRewards = {
	{ coins = 100, gems = 0 },
	{ coins = 250, gems = 1 },
	{ coins = 600, gems = 2 },
	{ coins = 1500, gems = 3 },
	{ coins = 4000, gems = 5 },
	{ coins = 10000, gems = 8 },
	{ coins = 30000, gems = 25 },
}

-- Quests diárias -------------------------------------------------------------
-- Pool sorteado deterministicamente por dia (3 por dia). kind é contado no
-- servidor: defeat | capture | evolve | boss | upgrade.
Config.QuestsPerDay = 3
Config.QuestPool = {
	{ id = "derrotar10", kind = "defeat", target = 10, rewardGems = 2, text = "Derrote 10 criaturas" },
	{ id = "derrotar30", kind = "defeat", target = 30, rewardGems = 5, text = "Derrote 30 criaturas" },
	{ id = "derrotar75", kind = "defeat", target = 75, rewardGems = 10, text = "Derrote 75 criaturas" },
	{ id = "capturar1", kind = "capture", target = 1, rewardGems = 3, text = "Capture 1 criatura" },
	{ id = "capturar3", kind = "capture", target = 3, rewardGems = 8, text = "Capture 3 criaturas" },
	{ id = "evoluir2", kind = "evolve", target = 2, rewardGems = 3, text = "Evolua criaturas 2 vezes" },
	{ id = "evoluir5", kind = "evolve", target = 5, rewardGems = 7, text = "Evolua criaturas 5 vezes" },
	{ id = "boss1", kind = "boss", target = 1, rewardGems = 6, text = "Derrote 1 boss" },
	{ id = "upgrade3", kind = "upgrade", target = 3, rewardGems = 3, text = "Compre 3 upgrades" },
	{ id = "upgrade8", kind = "upgrade", target = 8, rewardGems = 7, text = "Compre 8 upgrades" },
}

-- Loja: gamepasses (compra única) --------------------------------------------
-- gamePassId = 0 => ainda não criado no Creator Dashboard: a loja mostra
-- "Em breve" e nenhum efeito é aplicado. Preço é só exibição; o preço real
-- é o configurado no Dashboard.
Config.Gamepasses = {
	{ id = "autoclique", name = "Auto-Clique", desc = "Ataca sozinho 1x por segundo", priceRobux = 99, gamePassId = 0 },
	{ id = "moedas2x", name = "2x Moedas", desc = "Dobra as moedas de cada vitória", priceRobux = 199, gamePassId = 0 },
	{ id = "dano2x", name = "2x Dano", desc = "Dobra dano de clique e DPS", priceRobux = 199, gamePassId = 0 },
	{ id = "sorte", name = "Sorte de Captura", desc = "Dobra a chance de capturar", priceRobux = 249, gamePassId = 0 },
	{ id = "slots", name = "+4 Slots de Criatura", desc = "Mais 4 criaturas contam para o DPS", priceRobux = 299, gamePassId = 0, extraSlots = 4 },
	{ id = "vip", name = "VIP Caçador", desc = "Tag VIP + 1.5x moedas para sempre", priceRobux = 399, gamePassId = 0 },
}

-- Loja: developer products (repetíveis) --------------------------------------
-- productId = 0 => "Em breve". kind: gems (credita gemas) | boost (2x dano
-- temporário). ProcessReceipt idempotente no servidor.
Config.Products = {
	{ id = "gemas50", name = "50 Gemas", desc = "Pacote inicial de gemas", priceRobux = 49, productId = 0, kind = "gems", gems = 50 },
	{ id = "gemas250", name = "250 Gemas", desc = "Melhor valor", priceRobux = 199, productId = 0, kind = "gems", gems = 250 },
	{ id = "gemas750", name = "750 Gemas", desc = "Pacote do caçador lendário", priceRobux = 499, productId = 0, kind = "gems", gems = 750 },
	{ id = "boostdano", name = "2x Dano (15 min)", desc = "Dobra todo o dano por 15 minutos", priceRobux = 49, productId = 0, kind = "boost", boostSeconds = 15 * 60 },
}

-- Ícones de UI (assets/icons/*.png): cole "rbxassetid://..." depois do upload;
-- vazio ("") = fallback em texto puro (sem erro).
Config.Icons = {
	Coin = "", -- moeda.png
	Gem = "", -- gema.png
	Sword = "", -- espadas.png
	Crit = "", -- critico.png
	Rebirth = "", -- rebirth.png
	Upgrade = "", -- upgrade.png
	CaptureOrb = "", -- orbe-captura.png
	Treasure = "", -- bau-tesouro.png
}

-- Sons (placeholder): cole IDs de áudio para ativar; "" = silencioso --------
Config.Sounds = {
	MusicId = "",
	ClickId = "",
	CritId = "",
	CaptureId = "",
	LevelUpId = "",
	BossId = "",
}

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
	return math.floor(75 * (level ^ 1.65))
end

function Config.upgradeCost(kind: string, currentLevel: number): number
	local upgrades = Config.Upgrades :: { [string]: { BaseCost: number, Growth: number } }
	local def = upgrades[kind]
	if not def then
		return 0
	end
	return math.floor(def.BaseCost * (def.Growth ^ currentLevel))
end

function Config.getCreature(creatureId: string)
	local base = Config.CreatureById[creatureId]
	if base then
		return base
	end
	if Config.Event and Config.Event.creature and Config.Event.creature.id == creatureId then
		return Config.Event.creature
	end
	return nil
end

function Config.isEventActive(nowUtc: number): boolean
	local ev = Config.Event
	if not ev or not ev.enabled then
		return false
	end
	return nowUtc >= ev.startUtc and nowUtc < ev.endUtc
end

function Config.creatureDps(creatureId: string, level: number): number
	local def = Config.getCreature(creatureId)
	if not def then
		return 0
	end
	return def.dpsBase * (1 + Config.Upgrades.Evolve.DpsGrowthPerLevel * (level - 1))
end

Config.GamepassById = {}
for _, pass in ipairs(Config.Gamepasses) do
	Config.GamepassById[pass.id] = pass
end

Config.ProductById = {}
Config.ProductByProductId = {}
for _, product in ipairs(Config.Products) do
	Config.ProductById[product.id] = product
	if product.productId ~= 0 then
		Config.ProductByProductId[product.productId] = product
	end
end

Config.EggById = {}
for _, egg in ipairs(Config.Eggs) do
	Config.EggById[egg.id] = egg
end

-- Calcula a chance real (%) de cada criatura de um bioma usando RarityWeight.
-- Usado tanto no texto da loja de ovos quanto alinhado ao sorteio no servidor.
function Config.eggChances(biomeId: string)
	local list = Config.creaturesOfBiome(biomeId)
	local totalWeight = 0
	for _, creature in ipairs(list) do
		totalWeight += Config.RarityWeight[creature.rarity] or 10
	end
	local result = {}
	for _, creature in ipairs(list) do
		local w = Config.RarityWeight[creature.rarity] or 10
		table.insert(result, {
			creature = creature,
			chance = if totalWeight > 0 then (w / totalWeight) else 0,
		})
	end
	return result
end

Config.QuestById = {}
for _, quest in ipairs(Config.QuestPool) do
	Config.QuestById[quest.id] = quest
end

-- Quests do dia: seleção determinística a partir do número do dia (UTC),
-- igual para todos os jogadores e sem precisar salvar a lista.
function Config.questsForDay(dayNumber: number)
	local pool = Config.QuestPool
	local result = {}
	local start = dayNumber % #pool
	for i = 0, Config.QuestsPerDay - 1 do
		table.insert(result, pool[((start + i) % #pool) + 1])
	end
	return result
end

return Config
