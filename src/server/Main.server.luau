--!strict
-- Main.server.luau (ServerScriptService)
-- Toda a lógica do jogo roda no servidor (server-authoritative):
-- o cliente só avisa "cliquei" / "quero esta ação"; dano, recompensa,
-- captura e custos são calculados e validados aqui.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Remotes = require(Shared:WaitForChild("Remotes")).get()
local PlayerData = require(ServerScriptService:WaitForChild("PlayerData"))

local B = Config.Balance
local rng = Random.new()

type Session = {
	data: PlayerData.SaveData,
	enemyId: string,
	enemyHp: number,
	enemyMaxHp: number,
	isBoss: boolean,
	bossEndsAt: number, -- os.clock() em que o boss foge (0 = sem boss)
	lastClickAt: number,
	eventSeq: number,
	lastDamage: number,
	lastCrit: boolean,
	message: string,
}

local sessions: { [Player]: Session } = {}

-- Derivados ------------------------------------------------------------------
local function rebirthMult(data: PlayerData.SaveData): number
	return 1 + B.RebirthBonusPerRebirth * data.rebirths
end

local function clickDamage(data: PlayerData.SaveData): number
	local base = B.BaseClickDamage + Config.Upgrades.ClickDamage.DamagePerLevel * data.clickLevel
	return base * rebirthMult(data)
end

local function critChance(data: PlayerData.SaveData): number
	return math.min(0.9, B.BaseCritChance + Config.Upgrades.CritChance.ChancePerLevel * data.critLevel)
end

local function totalDps(data: PlayerData.SaveData): number
	local total = 0
	for creatureId, level in pairs(data.creatures) do
		total += Config.creatureDps(creatureId, level)
	end
	return total * rebirthMult(data)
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
	local creature = pickCreature(biome.id)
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
		biomeId = data.biomeId,
		rebirths = data.rebirths,
		rebirthMult = rebirthMult(data),
		clickDamage = clickDamage(data),
		clickLevel = data.clickLevel,
		clickCost = Config.upgradeCost("ClickDamage", data.clickLevel),
		critChance = critChance(data),
		critLevel = data.critLevel,
		critCost = Config.upgradeCost("CritChance", data.critLevel),
		dps = totalDps(data),
		creatures = data.creatures,
		enemyId = session.enemyId,
		enemyHp = math.max(0, math.ceil(session.enemyHp)),
		enemyMaxHp = session.enemyMaxHp,
		isBoss = session.isBoss,
		bossSecondsLeft = if session.isBoss then math.max(0, session.bossEndsAt - os.clock()) else 0,
		eventSeq = session.eventSeq,
		lastDamage = session.lastDamage,
		lastCrit = session.lastCrit,
		message = session.message,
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
	local creature = Config.CreatureById[session.enemyId]
	local biome = Config.BiomeById[data.biomeId] or Config.BiomeById.floresta
	local rewardMult = biome.rewardMult * (B.PhaseRewardGrowth ^ (data.phase - 1))
	if session.isBoss then
		rewardMult *= B.BossRewardMultiplier
	end
	local coins = math.max(1, math.floor(creature.rewardCoins * rewardMult))
	data.coins += coins
	gainXp(session, math.max(1, math.floor(creature.rewardXp * rewardMult)))

	-- Captura: chance base da criatura; boss dobra. Repetida vira gemas.
	local chance = creature.captureChance * (if session.isBoss then 2 else 1)
	if rng:NextNumber() < chance then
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
	spawnEnemy(session)
	pushState(player)
end

local function applyDamage(player: Player, session: Session, amount: number, isCrit: boolean)
	session.enemyHp -= amount
	session.lastDamage = math.floor(amount)
	session.lastCrit = isCrit
	session.eventSeq += 1
	if session.enemyHp <= 0 then
		onEnemyDefeated(player, session)
	else
		pushState(player)
	end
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
	local isCrit = rng:NextNumber() < critChance(session.data)
	local damage = clickDamage(session.data) * (if isCrit then B.CritMultiplier else 1)
	applyDamage(player, session, damage, isCrit)
end)

Remotes.Action.OnServerEvent:Connect(function(player: Player, action: any, arg: any)
	local session = sessions[player]
	if not session or type(action) ~= "string" then
		return
	end
	local data = session.data

	if action == "requestState" then
		pushState(player)
	elseif action == "upgradeClick" then
		local cost = Config.upgradeCost("ClickDamage", data.clickLevel)
		if data.coins >= cost then
			data.coins -= cost
			data.clickLevel += 1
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
			setMessage(session, "Chance de crítico aumentada!")
		else
			setMessage(session, "Moedas insuficientes")
		end
		pushState(player)
	elseif action == "evolve" and type(arg) == "string" then
		local level = data.creatures[arg]
		local creature = Config.CreatureById[arg]
		if level and creature then
			local cost = Config.upgradeCost("Evolve", level - 1)
			if data.coins >= cost then
				data.coins -= cost
				data.creatures[arg] = level + 1
				setMessage(session, creature.name .. " evoluiu para o nível " .. (level + 1) .. "!")
			else
				setMessage(session, "Moedas insuficientes")
			end
		end
		pushState(player)
	elseif action == "setBiome" and type(arg) == "string" then
		local biome = Config.BiomeById[arg]
		if biome then
			if data.level >= biome.unlockLevel then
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
		else
			setMessage(session, "Rebirth requer nível " .. B.RebirthRequiredLevel)
		end
		pushState(player)
	end
end)

-- Tick de DPS + timer de boss --------------------------------------------------
task.spawn(function()
	while true do
		task.wait(B.DpsTickSeconds)
		for player, session in pairs(sessions) do
			if session.isBoss and os.clock() > session.bossEndsAt then
				-- boss fugiu: volta uma fase e tenta de novo depois
				session.data.phase = math.max(1, session.data.phase - 1)
				setMessage(session, "O boss fugiu! Fortaleça-se e tente de novo.")
				spawnEnemy(session)
				pushState(player)
			else
				local dps = totalDps(session.data)
				if dps > 0 then
					applyDamage(player, session, dps * B.DpsTickSeconds, false)
				elseif session.isBoss then
					pushState(player) -- mantém o timer do boss atualizado no HUD
				end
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
		eventSeq = 0,
		lastDamage = 0,
		lastCrit = false,
		message = "Clique na criatura para atacar!",
	}
	sessions[player] = session
	spawnEnemy(session)
	pushState(player)
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(onPlayerAdded, player)
end

Players.PlayerRemoving:Connect(function(player: Player)
	local session = sessions[player]
	if session then
		PlayerData.save(player, session.data)
		sessions[player] = nil
	end
end)

PlayerData.startAutosave(function(player: Player)
	local session = sessions[player]
	return if session then session.data else nil
end, B.AutosaveSeconds)
