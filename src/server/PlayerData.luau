--!strict
-- PlayerData.luau (ServerScriptService)
-- Carrega/salva o progresso no DataStore, com fallback seguro:
-- se o DataStore falhar (ex.: Studio sem "Enable Studio Access to API Services"),
-- o jogo roda com dados em memória e nada quebra.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

local PlayerData = {}

local STORE_NAME = "MonsterHunterPixel_v1"
local store: DataStore? = nil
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

export type SaveData = {
	coins: number,
	gems: number,
	level: number,
	xp: number,
	clickLevel: number,
	critLevel: number,
	phase: number,
	biomeId: string,
	rebirths: number,
	creatures: { [string]: number }, -- creatureId -> nível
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
		biomeId = "floresta",
		rebirths = 0,
		creatures = {},
	}
end

-- Garante que dados antigos/parciais ganhem os campos novos.
local function sanitize(raw: any): SaveData
	local data = PlayerData.defaultData()
	if type(raw) ~= "table" then
		return data
	end
	for key, value in pairs(data) do
		if type(raw[key]) == type(value) then
			(data :: any)[key] = raw[key]
		end
	end
	-- creatures precisa ser tabela string->número
	local creatures: { [string]: number } = {}
	if type(raw.creatures) == "table" then
		for id, level in pairs(raw.creatures) do
			if type(id) == "string" and type(level) == "number" then
				creatures[id] = math.max(1, math.floor(level))
			end
		end
	end
	data.creatures = creatures
	return data
end

function PlayerData.load(player: Player): SaveData
	if not store then
		return PlayerData.defaultData()
	end
	local key = "player_" .. player.UserId
	local ok, result = pcall(function()
		return (store :: DataStore):GetAsync(key)
	end)
	if not ok then
		warn("[MonsterHunter] Falha ao carregar dados de", player.Name, result)
		return PlayerData.defaultData()
	end
	return sanitize(result)
end

function PlayerData.save(player: Player, data: SaveData): boolean
	if not store then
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
