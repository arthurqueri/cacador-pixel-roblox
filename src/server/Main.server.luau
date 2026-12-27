--!strict
-- Main.server.luau (ServerScriptService)
-- Toda a lógica do jogo roda no servidor (server-authoritative):
-- o cliente só avisa "cliquei" / "quero esta ação"; dano, recompensa,
-- captura, custos, daily, códigos, quests, loja e ranking são calculados
-- e validados aqui.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local MarketplaceService = game:GetService("MarketplaceService")
local DataStoreService = game:GetService("DataStoreService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Remotes = require(Shared:WaitForChild("Remotes")).get()
local PlayerData = require(ServerScriptService:WaitForChild("PlayerData"))

local B = Config.Balance
local rng = Random.new()

-- Códigos promocionais: tabela SÓ no servidor (nunca na Config compartilhada,
-- senão qualquer cliente lê os códigos). Recompensa creditada 1x por jogador.
local CODES: { [string]: { coins: number, gems: number } } = {
	BEMVINDO = { coins = 500, gems = 5 },
	CACADOR2026 = { coins = 2026, gems = 10 },
	PIXEL = { coins = 250, gems = 2 },
}

type Session = {
	data: PlayerData.SaveData,
	enemyId: string,
	enemyHp: number,
	enemyMaxHp: number,
	isBoss: boolean,
	bossEndsAt: number, -- os.clock() em que o boss foge (0 = sem boss)
	lastClickAt: number,
	lastCodeAt: number,
	eventSeq: number,
	damageSeq: number,
	lastDamage: number,
	lastCrit: boolean,
	message: string,
	passes: { [string]: boolean }, -- gamepassId interno -> possui (verificado no servidor)
	offlineCoins: number,
	offlineSeconds: number,
	leaderboard: any, -- { kind, entries = {{name, value}}, error? } ou nil
	lastLeaderboardAt: { [string]: number },
	lastLeaderboardWriteAt: number,
	eggSeq: number,
	lastEggResult: any, -- { seq, creatureId, isDuplicate, gemsRefunded } ou nil
}

local sessions: { [Player]: Session } = {}

local function todayNumber(): number
	return math.floor(os.time() / 86400) -- dia UTC, relógio do servidor
end

-- Derivados (com efeitos de gamepass/boost) -----------------------------------
local function rebirthMult(data: PlayerData.SaveData): number
	return 1 + B.RebirthBonusPerRebirth * data.rebirths
end

local function boostActive(data: PlayerData.SaveData): boolean
	return data.boostEndsAt > os.time()
end

local function damageMult(session: Session): number
	local mult = rebirthMult(session.data)
	if session.passes.dano2x then
		mult *= 2
	end
	if boostActive(session.data) then
		mult *= 2
	end
	return mult
end

local function coinMult(session: Session): number
	local mult = 1
	if session.passes.moedas2x then
		mult *= 2
	end
	if session.passes.vip then
		mult *= 1.5
	end
	return mult
end

local function creatureSlots(session: Session): number
	local slots = B.BaseCreatureSlots
	if session.passes.slots then
		slots += Config.GamepassById.slots.extraSlots or 0
	end
	return slots
end

local function clickDamage(session: Session): number
	local base = B.BaseClickDamage + Config.Upgrades.ClickDamage.DamagePerLevel * session.data.clickLevel
	return base * damageMult(session)
end

local function critChance(data: PlayerData.SaveData): number
	return math.min(0.9, B.BaseCritChance + Config.Upgrades.CritChance.ChancePerLevel * data.critLevel)
end

-- DPS passivo: só as N criaturas de maior DPS contam (slots).
local function totalDps(session: Session): number
	local values = {}
	for creatureId, level in pairs(session.data.creatures) do
		table.insert(values, Config.creatureDps(creatureId, level))
	end
	table.sort(values, function(a, b)
		return a > b
	end)
	local total = 0
	for i = 1, math.min(creatureSlots(session), #values) do
		total += values[i]
	end
	return total * damageMult(session)
end

-- Quests -----------------------------------------------------------------------
local function ensureQuestDay(session: Session)
	local today = todayNumber()
	if session.data.questDay ~= today then
		session.data.questDay = today
		session.data.questProgress = {}
		session.data.questClaimed = {}
	end
end

local function addQuestProgress(session: Session, kind: string, amount: number)
	ensureQuestDay(session)
	for _, quest in ipairs(Config.questsForDay(session.data.questDay)) do
		if quest.kind == kind and not session.data.questClaimed[quest.id] then
			local current = session.data.questProgress[quest.id] or 0
			session.data.questProgress[quest.id] = math.min(quest.target, current + amount)
		end
	end
end

local function questsSnapshot(session: Session)
	ensureQuestDay(session)
	local list = {}
	for _, quest in ipairs(Config.questsForDay(session.data.questDay)) do
		table.insert(list, {
			id = quest.id,
			text = quest.text,
			target = quest.target,
			progress = session.data.questProgress[quest.id] or 0,
			rewardGems = quest.rewardGems,
			claimed = session.data.questClaimed[quest.id] == true,
		})
	end
	return list
end

-- Daily ------------------------------------------------------------------------
local function dailySnapshot(session: Session)
	local data = session.data
	local today = todayNumber()
	local claimedToday = data.dailyLastClaimDay == today
	-- próximo dia do calendário a resgatar (1..7)
	local nextIndex: number
	if claimedToday then
		nextIndex = ((math.max(1, data.dailyStreak) - 1) % #Config.DailyRewards) + 1
	elseif data.dailyLastClaimDay == today - 1 then
		nextIndex = (data.dailyStreak % #Config.DailyRewards) + 1
	else
		nextIndex = 1 -- pulou um dia (ou nunca resgatou): streak recomeça
	end
	return {
		canClaim = not claimedToday,
		streak = data.dailyStreak,
		nextIndex = nextIndex,
		claimedToday = claimedToday,
	}
end

-- Inimigos -------------------------------------------------------------------
local function pickCreature(biomeId: string): any
	local list = Config.creaturesOfBiome(biomeId)
	if #list == 0 then
		list = Config.creaturesOfBiome("floresta")
	end
	local totalWeight = 0
	for _, creature in ipairs(list) do
		totalWeight += Config.RarityWeight[creature.rarity] or 10
	end
	local roll = rng:NextNumber(0, totalWeight)
	for _, creature in ipairs(list) do
		roll -= Config.RarityWeight[creature.rarity] or 10
		if roll <= 0 then
			return creature
		end
	end
	return list[#list]
end

local function spawnEnemy(session: Session)
	local data = session.data
	local biome = Config.BiomeById[data.biomeId] or Config.BiomeById.floresta
	local creature: any
	if Config.isEventActive(os.time()) and rng:NextNumber() < Config.Event.spawnChance then
		creature = Config.Event.creature
	else
		creature = pickCreature(biome.id)
	end
	local isBoss = (data.phase % B.BossEveryPhases) == 0
	local hp = creature.hpBase * biome.hpMult * (B.PhaseHpGrowth ^ (data.phase - 1))
	if isBoss then
		hp *= B.BossHpMultiplier
	end
	session.enemyId = creature.id
	session.enemyMaxHp = math.max(1, math.floor(hp))
	session.enemyHp = session.enemyMaxHp
	session.isBoss = isBoss
	session.bossEndsAt = if isBoss then os.clock() + B.BossTimeLimit else 0
end

-- Snapshot para o cliente ------------------------------------------------------
local function snapshot(session: Session)
	local data = session.data
	return {
		coins = math.floor(data.coins),
		gems = math.floor(data.gems),
		level = data.level,
		xp = math.floor(data.xp),
		xpNext = Config.xpForNextLevel(data.level),
		phase = data.phase,
		maxPhase = data.maxPhase,
		biomeId = data.biomeId,
		rebirths = data.rebirths,
		rebirthMult = rebirthMult(data),
		damageMult = damageMult(session),
		clickDamage = clickDamage(session),
		clickLevel = data.clickLevel,
		clickCost = Config.upgradeCost("ClickDamage", data.clickLevel),
		critChance = critChance(data),
		critLevel = data.critLevel,
		critCost = Config.upgradeCost("CritChance", data.critLevel),
		dps = totalDps(session),
		slots = creatureSlots(session),
		creatures = data.creatures,
		enemyId = session.enemyId,
		enemyHp = math.max(0, math.ceil(session.enemyHp)),
		enemyMaxHp = session.enemyMaxHp,
		isBoss = session.isBoss,
		bossSecondsLeft = if session.isBoss then math.max(0, session.bossEndsAt - os.clock()) else 0,
		eventSeq = session.eventSeq,
		damageSeq = session.damageSeq,
		lastDamage = session.lastDamage,
		lastCrit = session.lastCrit,
		message = session.message,
		-- sistemas novos
		passes = session.passes,
		boostSecondsLeft = math.max(0, data.boostEndsAt - os.time()),
		tutorialDone = data.tutorialDone,
		offlineCoins = session.offlineCoins,
		offlineSeconds = session.offlineSeconds,
		daily = dailySnapshot(session),
		quests = questsSnapshot(session),
		settings = data.settings,
		leaderboard = session.leaderboard,
		eggResult = session.lastEggResult,
	}
end

local function pushState(player: Player)
	local session = sessions[player]
	if session then
		Remotes.StateUpdate:FireClient(player, snapshot(session))
	end
end

local function setMessage(session: Session, text: string)
	session.message = text
	session.eventSeq += 1
end

-- Leaderboard (OrderedDataStore, tudo com pcall) -------------------------------
local phaseStore: OrderedDataStore? = nil
local rebirthStore: OrderedDataStore? = nil
do
	local okPhase, resultPhase = pcall(function()
		return DataStoreService:GetOrderedDataStore("MonsterHunterPixel_Phase_v1")
	end)
	if okPhase then
		phaseStore = resultPhase
	end
	local okRebirth, resultRebirth = pcall(function()
		return DataStoreService:GetOrderedDataStore("MonsterHunterPixel_Rebirths_v1")
	end)
	if okRebirth then
		rebirthStore = resultRebirth
	end
end

local function writeLeaderboard(player: Player, session: Session)
	session.lastLeaderboardWriteAt = os.clock()
	local key = tostring(player.UserId)
	if phaseStore then
		pcall(function()
			(phaseStore :: OrderedDataStore):SetAsync(key, session.data.maxPhase)
		end)
	end
	if rebirthStore then
		pcall(function()
			(rebirthStore :: OrderedDataStore):SetAsync(key, session.data.rebirths)
		end)
	end
end

local nameCache: { [number]: string } = {}
local function playerName(userId: number): string
	local cached = nameCache[userId]
	if cached then
		return cached
	end
	local ok, name = pcall(function()
		return Players:GetNameFromUserIdAsync(userId)
	end)
	local result = if ok and type(name) == "string" then name else ("Jogador " .. userId)
	nameCache[userId] = result
	return result
end

local function fetchLeaderboard(player: Player, session: Session, kind: string)
	local store = if kind == "rebirths" then rebirthStore else phaseStore
	if not store then
		session.leaderboard = { kind = kind, entries = {}, error = "Ranking indisponível no momento" }
		pushState(player)
		return
	end
	task.spawn(function()
		local ok, pages = pcall(function()
			return (store :: OrderedDataStore):GetSortedAsync(false, 10)
		end)
		if not ok or not pages then
			session.leaderboard = { kind = kind, entries = {}, error = "Ranking indisponível no momento" }
		else
			local entries = {}
			for _, entry in ipairs(pages:GetCurrentPage()) do
				local userId = tonumber(entry.key)
				table.insert(entries, {
					name = if userId then playerName(userId) else tostring(entry.key),
					value = entry.value,
					isSelf = userId == player.UserId,
				})
			end
			session.leaderboard = { kind = kind, entries = entries }
		end
		if sessions[player] == session then
			pushState(player)
		end
	end)
end

-- Gamepasses -------------------------------------------------------------------
local function updateVipTag(player: Player, session: Session)
	-- Tag VIP simples: atributo + leaderstats (visível na lista de jogadores)
	player:SetAttribute("IsVIP", session.passes.vip == true)
	local leaderstats = player:FindFirstChild("leaderstats")
	if leaderstats then
		local tag = leaderstats:FindFirstChild("Tag")
		if tag and tag:IsA("StringValue") then
			tag.Value = if session.passes.vip then "VIP" else ""
		end
	end
end

local function refreshPasses(player: Player, session: Session)
	for _, pass in ipairs(Config.Gamepasses) do
		if pass.gamePassId ~= 0 then
			local ok, owns = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, pass.gamePassId)
			end)
			session.passes[pass.id] = ok and owns == true
		else
			session.passes[pass.id] = false
		end
	end
	updateVipTag(player, session)
end

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player: Player, gamePassId: number, purchased: boolean)
	local session = sessions[player]
	if not session or not purchased then
		return
	end
	for _, pass in ipairs(Config.Gamepasses) do
		if pass.gamePassId == gamePassId then
			session.passes[pass.id] = true
			setMessage(session, pass.name .. " ativado! Obrigado pelo apoio.")
		end
	end
	-- Não reconsulta UserOwnsGamePassAsync aqui: o cache do Roblox pode
	-- devolver false logo após a compra e sobrescrever o pass ativo.
	updateVipTag(player, session)
	pushState(player)
end)

-- Developer products: ProcessReceipt idempotente -------------------------------
-- Credita, marca o PurchaseId no save e salva ANTES de confirmar. Se o
-- recibo for reprocessado, o PurchaseId marcado impede crédito duplicado.
MarketplaceService.ProcessReceipt = function(receipt: any): Enum.ProductPurchaseDecision
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	local session = if player then sessions[player] else nil
	if not player or not session then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local product = Config.ProductByProductId[receipt.ProductId]
	if not product then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local purchaseKey = tostring(receipt.PurchaseId)
	if session.data.processedPurchases[purchaseKey] then
		return Enum.ProductPurchaseDecision.PurchaseGranted -- já creditado antes
	end
	if product.kind == "gems" then
		session.data.gems += product.gems or 0
		setMessage(session, "+" .. (product.gems or 0) .. " gemas! Obrigado pelo apoio.")
	elseif product.kind == "boost" then
		local base = math.max(os.time(), session.data.boostEndsAt)
		session.data.boostEndsAt = base + (product.boostSeconds or 0)
		setMessage(session, "Boost 2x dano ativado!")
	end
	session.data.processedPurchases[purchaseKey] = true
	local saved = PlayerData.save(player, session.data)
	pushState(player)
	if PlayerData.hasStore() and not saved then
		-- Não confirma: o Roblox reprocessa depois e o PurchaseId em memória
		-- impede crédito duplicado nesta sessão.
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

-- Recompensas / captura --------------------------------------------------------
local function gainXp(session: Session, amount: number)
	local data = session.data
	data.xp += amount
	while data.xp >= Config.xpForNextLevel(data.level) do
		data.xp -= Config.xpForNextLevel(data.level)
		data.level += 1
		data.gems += 1
		setMessage(session, "Nível " .. data.level .. "! +1 gema")
	end
end

local function onEnemyDefeated(player: Player, session: Session)
	local data = session.data
	local creature = Config.getCreature(session.enemyId)
	local biome = Config.BiomeById[data.biomeId] or Config.BiomeById.floresta
	local rewardMult = biome.rewardMult * (B.PhaseRewardGrowth ^ (data.phase - 1))
	if session.isBoss then
		rewardMult *= B.BossRewardMultiplier
	end
	if creature and creature.biome == "evento" then
		rewardMult *= Config.Event.rewardMult
	end
	local coins = math.max(1, math.floor(creature.rewardCoins * rewardMult * coinMult(session)))
	data.coins += coins
	gainXp(session, math.max(1, math.floor(creature.rewardXp * rewardMult)))
	addQuestProgress(session, "defeat", 1)
	if session.isBoss then
		addQuestProgress(session, "boss", 1)
	end

	-- Captura: chance base; boss dobra; gamepass de sorte dobra (teto 95%).
	local chance = creature.captureChance * (if session.isBoss then 2 else 1)
	if session.passes.sorte then
		chance *= 2
	end
	chance = math.min(0.95, chance)
	if rng:NextNumber() < chance then
		addQuestProgress(session, "capture", 1)
		if data.creatures[creature.id] then
			data.gems += B.DuplicateCaptureGems
			setMessage(session, creature.name .. " já capturado: +" .. B.DuplicateCaptureGems .. " gemas")
		else
			data.creatures[creature.id] = 1
			setMessage(session, "Capturou " .. creature.name .. "! Ele agora ajuda no DPS.")
		end
	else
		setMessage(session, "+" .. coins .. " moedas")
	end

	data.phase += 1
	if data.phase > data.maxPhase then
		data.maxPhase = data.phase
	end
	spawnEnemy(session)
	pushState(player)
end

local function applyDamage(player: Player, session: Session, amount: number, isCrit: boolean)
	session.enemyHp -= amount
	session.lastDamage = math.floor(amount)
	session.lastCrit = isCrit
	session.damageSeq += 1
	session.eventSeq += 1
	if session.enemyHp <= 0 then
		onEnemyDefeated(player, session)
	else
		pushState(player)
	end
end

local function doAttack(player: Player, session: Session)
	local isCrit = rng:NextNumber() < critChance(session.data)
	local damage = clickDamage(session) * (if isCrit then B.CritMultiplier else 1)
	applyDamage(player, session, damage, isCrit)
end

-- Ações do cliente -------------------------------------------------------------
Remotes.Attack.OnServerEvent:Connect(function(player: Player)
	local session = sessions[player]
	if not session then
		return
	end
	local now = os.clock()
	if now - session.lastClickAt < B.ClickCooldown then
		return -- clique rápido demais: ignora (anti-exploit)
	end
	session.lastClickAt = now
	doAttack(player, session)
end)

Remotes.Action.OnServerEvent:Connect(function(player: Player, action: any, arg: any)
	local session = sessions[player]
	if not session or type(action) ~= "string" then
		return
	end
	local data = session.data

	if action == "requestState" then
		pushState(player)
	elseif action == "ackOffline" then
		session.offlineCoins = 0
		session.offlineSeconds = 0
		pushState(player)
	elseif action == "completeTutorial" then
		if not data.tutorialDone then
			data.tutorialDone = true
			PlayerData.save(player, data)
		end
		pushState(player)
	elseif action == "upgradeClick" then
		local cost = Config.upgradeCost("ClickDamage", data.clickLevel)
		if data.coins >= cost then
			data.coins -= cost
			data.clickLevel += 1
			addQuestProgress(session, "upgrade", 1)
			setMessage(session, "Dano de clique aumentado!")
		else
			setMessage(session, "Moedas insuficientes")
		end
		pushState(player)
	elseif action == "upgradeCrit" then
		local cost = Config.upgradeCost("CritChance", data.critLevel)
		if data.critLevel >= Config.Upgrades.CritChance.MaxLevel then
			setMessage(session, "Crítico já está no máximo")
		elseif data.coins >= cost then
			data.coins -= cost
			data.critLevel += 1
			addQuestProgress(session, "upgrade", 1)
			setMessage(session, "Chance de crítico aumentada!")
		else
			setMessage(session, "Moedas insuficientes")
		end
		pushState(player)
	elseif action == "evolve" and type(arg) == "string" then
		local level = data.creatures[arg]
		local creature = Config.getCreature(arg)
		if level and creature then
			local cost = Config.upgradeCost("Evolve", level - 1)
			if data.coins >= cost then
				data.coins -= cost
				data.creatures[arg] = level + 1
				addQuestProgress(session, "evolve", 1)
				setMessage(session, creature.name .. " evoluiu para o nível " .. (level + 1) .. "!")
			else
				setMessage(session, "Moedas insuficientes")
			end
		end
		pushState(player)
	elseif action == "setBiome" and type(arg) == "string" then
		local biome = Config.BiomeById[arg]
		if biome then
			if biome.id == data.biomeId then
				-- Já está neste bioma: não reseta a fase
			elseif data.level >= biome.unlockLevel then
				data.biomeId = biome.id
				data.phase = 1
				spawnEnemy(session)
				setMessage(session, "Você entrou em " .. biome.name)
			else
				setMessage(session, biome.name .. " desbloqueia no nível " .. biome.unlockLevel)
			end
		end
		pushState(player)
	elseif action == "rebirth" then
		if data.level >= B.RebirthRequiredLevel then
			data.rebirths += 1
			data.coins = 0
			data.level = 1
			data.xp = 0
			data.clickLevel = 0
			data.critLevel = 0
			data.phase = 1
			data.biomeId = "floresta"
			-- criaturas capturadas são mantidas
			spawnEnemy(session)
			setMessage(session, "Rebirth! Dano permanente x" .. string.format("%.1f", rebirthMult(data)))
			task.spawn(writeLeaderboard, player, session)
		else
			setMessage(session, "Rebirth requer nível " .. B.RebirthRequiredLevel)
		end
		pushState(player)
	elseif action == "claimDaily" then
		local daily = dailySnapshot(session)
		if daily.canClaim then
			local today = todayNumber()
			if data.dailyLastClaimDay == today - 1 then
				data.dailyStreak += 1
			else
				data.dailyStreak = 1
			end
			data.dailyLastClaimDay = today
			local reward = Config.DailyRewards[daily.nextIndex]
			data.coins += reward.coins
			data.gems += reward.gems
			setMessage(session, "Recompensa diária (dia " .. daily.nextIndex .. "): +"
				.. reward.coins .. " moedas"
				.. (if reward.gems > 0 then " e +" .. reward.gems .. " gemas" else ""))
			PlayerData.save(player, data)
		else
			setMessage(session, "Recompensa diária já resgatada hoje")
		end
		pushState(player)
	elseif action == "redeemCode" and type(arg) == "string" then
		local now = os.clock()
		if now - session.lastCodeAt < 1 then
			return -- rate-limit de tentativa de código
		end
		session.lastCodeAt = now
		local code = string.upper(string.gsub(arg, "^%s*(.-)%s*$", "%1"))
		if #code == 0 or #code > 32 then
			setMessage(session, "Código inválido")
		elseif data.redeemedCodes[code] then
			setMessage(session, "Você já resgatou esse código")
		elseif CODES[code] then
			local reward = CODES[code]
			data.redeemedCodes[code] = true
			data.coins += reward.coins
			data.gems += reward.gems
			setMessage(session, "Código resgatado: +" .. reward.coins .. " moedas e +" .. reward.gems .. " gemas!")
			PlayerData.save(player, data)
		else
			setMessage(session, "Código inválido")
		end
		pushState(player)
	elseif action == "claimQuest" and type(arg) == "string" then
		ensureQuestDay(session)
		local quest = Config.QuestById[arg]
		local isToday = false
		if quest then
			for _, todayQuest in ipairs(Config.questsForDay(data.questDay)) do
				if todayQuest.id == arg then
					isToday = true
				end
			end
		end
		if quest and isToday and not data.questClaimed[arg]
			and (data.questProgress[arg] or 0) >= quest.target then
			data.questClaimed[arg] = true
			data.gems += quest.rewardGems
			setMessage(session, "Quest completa: +" .. quest.rewardGems .. " gemas!")
			PlayerData.save(player, data)
		else
			setMessage(session, "Quest ainda não concluída")
		end
		pushState(player)
	elseif action == "openEgg" and type(arg) == "string" then
		local egg = Config.EggById[arg]
		if not egg then
			setMessage(session, "Ovo inválido")
		elseif data.gems < egg.gemCost then
			setMessage(session, "Gemas insuficientes")
		else
			data.gems -= egg.gemCost
			local creature = pickCreature(egg.biome)
			addQuestProgress(session, "capture", 1)
			local isDuplicate = data.creatures[creature.id] ~= nil
			local refunded = 0
			if isDuplicate then
				refunded = B.DuplicateCaptureGems
				data.gems += refunded
				setMessage(session, egg.name .. ": " .. creature.name .. " (repetida: +" .. refunded .. " gemas)")
			else
				data.creatures[creature.id] = 1
				setMessage(session, egg.name .. ": você obteve " .. creature.name .. "!")
			end
			session.eggSeq += 1
			session.lastEggResult = {
				seq = session.eggSeq,
				creatureId = creature.id,
				isDuplicate = isDuplicate,
				gemsRefunded = refunded,
			}
			PlayerData.save(player, data)
		end
		pushState(player)
	elseif action == "requestLeaderboard" and type(arg) == "string" then
		local kind = if arg == "rebirths" then "rebirths" else "phase"
		local now = os.clock()
		local last = session.lastLeaderboardAt[kind] or 0
		if now - last >= 5 then
			session.lastLeaderboardAt[kind] = now
			fetchLeaderboard(player, session, kind)
		elseif session.leaderboard and session.leaderboard.kind ~= kind then
			-- Fora do cooldown por aba, mas garante feedback se já estiver em cache
			pushState(player)
		end
	elseif action == "setSetting" and type(arg) == "table" then
		local key = arg.key
		local value = arg.value
		if (key == "music" or key == "sfx" or key == "reduceMotion") and type(value) == "boolean" then
			(data.settings :: any)[key] = value
		elseif key == "quality" and (value == "alta" or value == "baixa") then
			data.settings.quality = value
		end
		pushState(player)
	end
end)

-- Tick: DPS + auto-clique + timer de boss + virada de dia + ranking ------------
task.spawn(function()
	while true do
		task.wait(B.DpsTickSeconds)
		for player, session in pairs(sessions) do
			local questDayBefore = session.data.questDay
			ensureQuestDay(session)
			if session.isBoss and os.clock() > session.bossEndsAt then
				-- boss fugiu: volta uma fase e tenta de novo depois
				session.data.phase = math.max(1, session.data.phase - 1)
				setMessage(session, "O boss fugiu! Fortaleça-se e tente de novo.")
				spawnEnemy(session)
				pushState(player)
			else
				local acted = false
				local dps = totalDps(session)
				if dps > 0 then
					applyDamage(player, session, dps * B.DpsTickSeconds, false)
					acted = true
				end
				if session.passes.autoclique and sessions[player] == session then
					doAttack(player, session) -- 1 clique automático por tick
					acted = true
				end
				if not acted and (session.isBoss or boostActive(session.data)
					or questDayBefore ~= session.data.questDay) then
					pushState(player) -- mantém timers/daily/quests atualizados
				end
			end
			if os.clock() - session.lastLeaderboardWriteAt >= B.LeaderboardWriteSeconds then
				task.spawn(writeLeaderboard, player, session)
			end
		end
	end
end)

-- Ciclo de vida do jogador -----------------------------------------------------
local function onPlayerAdded(player: Player)
	local data = PlayerData.load(player)
	local session: Session = {
		data = data,
		enemyId = "folhito",
		enemyHp = 1,
		enemyMaxHp = 1,
		isBoss = false,
		bossEndsAt = 0,
		lastClickAt = 0,
		lastCodeAt = 0,
		eventSeq = 0,
		damageSeq = 0,
		lastDamage = 0,
		lastCrit = false,
		message = "Clique na criatura para atacar!",
		passes = {},
		offlineCoins = 0,
		offlineSeconds = 0,
		leaderboard = nil,
		lastLeaderboardAt = {},
		lastLeaderboardWriteAt = 0,
		eggSeq = 0,
		lastEggResult = nil,
	}
	sessions[player] = session

	-- leaderstats mínimo para a tag VIP
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	local tag = Instance.new("StringValue")
	tag.Name = "Tag"
	tag.Value = ""
	tag.Parent = leaderstats
	leaderstats.Parent = player

	refreshPasses(player, session)
	ensureQuestDay(session)

	-- Ganhos offline: relógio do servidor, teto 8h, 50% do DPS passivo.
	-- Primeiro login (lastSeen = 0) não gera ganho.
	if data.lastSeen > 0 then
		local away = os.time() - data.lastSeen
		local dps = totalDps(session)
		if away >= B.OfflineMinSeconds and dps > 0 then
			local capped = math.min(away, B.OfflineCapSeconds)
			local coins = math.floor(capped * dps * B.OfflineFactor * coinMult(session))
			if coins > 0 then
				data.coins += coins
				session.offlineCoins = coins
				session.offlineSeconds = capped
			end
		end
	end
	data.lastSeen = os.time()

	spawnEnemy(session)
	pushState(player)
	task.spawn(writeLeaderboard, player, session)
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(onPlayerAdded, player)
end

Players.PlayerRemoving:Connect(function(player: Player)
	local session = sessions[player]
	if session then
		writeLeaderboard(player, session)
		PlayerData.save(player, session.data)
		PlayerData.clearPlayer(player)
		sessions[player] = nil
	end
end)

PlayerData.startAutosave(function(player: Player)
	local session = sessions[player]
	return if session then session.data else nil
end, B.AutosaveSeconds)
