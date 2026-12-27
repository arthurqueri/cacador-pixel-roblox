--!strict
-- PlayerData.luau (ServerScriptService)
-- Carrega/salva o progresso no DataStore, com fallback seguro:
-- se o DataStore falhar (ex.: Studio sem "Enable Studio Access to API Services"),
-- o jogo roda com dados em memória e nada quebra.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))

local PlayerData = {}

local STORE_NAME = "MonsterHunterPixel_v1"
local store: DataStore? = nil
local loadFailed: { [Player]: boolean } = {}
do
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(STORE_NAME)
	end)
	if ok then
		store = result
	else
		warn("[MonsterHunter] DataStore indisponível, usando memória:", result)
	end
end

export type Settings = {
	music: boolean,
	sfx: boolean,
	reduceMotion: boolean,
	quality: string, -- "alta" | "baixa"
}

export type SaveData = {
	coins: number,
	gems: number,
	level: number,
	xp: number,
	clickLevel: number,
	critLevel: number,
	phase: number,
	maxPhase: number, -- maior fase já alcançada (ranking)
	biomeId: string,
	rebirths: number,
	creatures: { [string]: number }, -- creatureId -> nível
	lastSeen: number, -- os.time() do último save (ganhos offline); 0 = nunca
	dailyStreak: number, -- dias consecutivos de recompensa diária
	dailyLastClaimDay: number, -- número do dia UTC do último resgate; 0 = nunca
	redeemedCodes: { [string]: boolean },
	processedPurchases: { [string]: boolean }, -- PurchaseId -> já creditado
	questDay: number, -- dia UTC das quests atuais; 0 = sem quests
	questProgress: { [string]: number }, -- questId -> progresso
	questClaimed: { [string]: boolean },
	boostEndsAt: number, -- os.time() em que o boost 2x dano acaba; 0 = sem boost
	tutorialDone: boolean,
	settings: Settings,
}

function PlayerData.defaultData(): SaveData
	return {
		coins = 0,
		gems = 0,
		level = 1,
		xp = 0,
		clickLevel = 0,
		critLevel = 0,
		phase = 1,
		maxPhase = 1,
		biomeId = "floresta",
		rebirths = 0,
		creatures = {},
		lastSeen = 0,
		dailyStreak = 0,
		dailyLastClaimDay = 0,
		redeemedCodes = {},
		processedPurchases = {},
		questDay = 0,
		questProgress = {},
		questClaimed = {},
		boostEndsAt = 0,
		tutorialDone = false,
		settings = {
			music = true,
			sfx = true,
			reduceMotion = false,
			quality = "alta",
		},
	}
end

local function numberField(raw: any, fallback: number, minValue: number?): number
	if type(raw) ~= "number" or raw ~= raw then
		return fallback
	end
	local value = math.floor(raw)
	if minValue ~= nil then
		value = math.max(minValue, value)
	end
	return value
end

local function boolSet(raw: any): { [string]: boolean }
	local result: { [string]: boolean } = {}
	if type(raw) == "table" then
		for key, value in pairs(raw) do
			if type(key) == "string" and value == true then
				result[key] = true
			end
		end
	end
	return result
end

local function numberMap(raw: any): { [string]: number }
	local result: { [string]: number } = {}
	if type(raw) == "table" then
		for key, value in pairs(raw) do
			if type(key) == "string" and type(value) == "number" and value == value then
				result[key] = math.max(0, math.floor(value))
			end
		end
	end
	return result
end

-- Garante que dados antigos/parciais ganhem os campos novos (migração).
-- Campo novo no save = adicionar em defaultData() + validar aqui.
local function sanitize(raw: any): SaveData
	local data = PlayerData.defaultData()
	if type(raw) ~= "table" then
		return data
	end
	data.coins = numberField(raw.coins, 0, 0)
	data.gems = numberField(raw.gems, 0, 0)
	data.level = numberField(raw.level, 1, 1)
	data.xp = numberField(raw.xp, 0, 0)
	data.clickLevel = numberField(raw.clickLevel, 0, 0)
	data.critLevel = numberField(raw.critLevel, 0, 0)
	data.phase = numberField(raw.phase, 1, 1)
	data.maxPhase = math.max(data.phase, numberField(raw.maxPhase, data.phase, 1))
	if type(raw.biomeId) == "string" and Config.BiomeById[raw.biomeId] then
		data.biomeId = raw.biomeId
	end
	data.rebirths = numberField(raw.rebirths, 0, 0)
	data.lastSeen = numberField(raw.lastSeen, 0, 0)
	data.dailyStreak = numberField(raw.dailyStreak, 0, 0)
	data.dailyLastClaimDay = numberField(raw.dailyLastClaimDay, 0, 0)
	data.questDay = numberField(raw.questDay, 0, 0)
	data.boostEndsAt = numberField(raw.boostEndsAt, 0, 0)
	data.redeemedCodes = boolSet(raw.redeemedCodes)
	data.processedPurchases = boolSet(raw.processedPurchases)
	data.questClaimed = boolSet(raw.questClaimed)
	data.questProgress = numberMap(raw.questProgress)

	-- creatures precisa ser tabela string->número
	local creatures: { [string]: number } = {}
	if type(raw.creatures) == "table" then
		for id, level in pairs(raw.creatures) do
			if type(id) == "string" and type(level) == "number" and level == level then
				creatures[id] = math.max(1, math.floor(level))
			end
		end
	end
	data.creatures = creatures

	if type(raw.tutorialDone) == "boolean" then
		data.tutorialDone = raw.tutorialDone
	elseif data.level > 1 or data.phase > 1 or data.rebirths > 0 or next(data.creatures) ~= nil then
		-- Save antigo (anterior ao tutorial): não incomoda jogadores veteranos
		data.tutorialDone = true
	end

	if type(raw.settings) == "table" then
		local s = raw.settings
		if type(s.music) == "boolean" then
			data.settings.music = s.music
		end
		if type(s.sfx) == "boolean" then
			data.settings.sfx = s.sfx
		end
		if type(s.reduceMotion) == "boolean" then
			data.settings.reduceMotion = s.reduceMotion
		end
		if s.quality == "alta" or s.quality == "baixa" then
			data.settings.quality = s.quality
		end
	end
	return data
end

function PlayerData.load(player: Player): SaveData
	loadFailed[player] = nil
	if not store then
		return PlayerData.defaultData()
	end
	local key = "player_" .. player.UserId
	local ok, result = pcall(function()
		return (store :: DataStore):GetAsync(key)
	end)
	if not ok then
		loadFailed[player] = true
		warn("[MonsterHunter] Falha ao carregar dados de", player.Name, result, "— save automático bloqueado nesta sessão para evitar perda.")
		return PlayerData.defaultData()
	end
	return sanitize(result)
end

function PlayerData.save(player: Player, data: SaveData): boolean
	data.lastSeen = os.time()
	if not store or loadFailed[player] then
		return false
	end
	local key = "player_" .. player.UserId
	local ok, err = pcall(function()
		(store :: DataStore):SetAsync(key, data)
	end)
	if not ok then
		warn("[MonsterHunter] Falha ao salvar dados de", player.Name, err)
	end
	return ok
end

function PlayerData.clearPlayer(player: Player)
	loadFailed[player] = nil
end

function PlayerData.hasStore(): boolean
	return store ~= nil
end

-- Autosave periódico + salvar ao sair + BindToClose.
-- getData(player) deve devolver a tabela viva do jogador (ou nil).
function PlayerData.startAutosave(getData: (Player) -> SaveData?, intervalSeconds: number)
	task.spawn(function()
		while true do
			task.wait(intervalSeconds)
			for _, player in ipairs(Players:GetPlayers()) do
				local data = getData(player)
				if data then
					PlayerData.save(player, data)
				end
			end
		end
	end)

	game:BindToClose(function()
		for _, player in ipairs(Players:GetPlayers()) do
			local data = getData(player)
			if data then
				PlayerData.save(player, data)
			end
		end
	end)
end

return PlayerData
