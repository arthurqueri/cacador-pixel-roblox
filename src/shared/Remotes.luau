--!strict
-- Remotes.luau (Shared)
-- Definição única dos RemoteEvents. Servidor cria; cliente espera.
--
-- Attack      (cliente -> servidor)  sem argumentos: "cliquei para atacar"
-- Action      (cliente -> servidor)  (acao: string, arg: any?)
--             acoes: "upgradeClick" | "upgradeCrit" | "evolve" (arg=creatureId)
--                    | "setBiome" (arg=biomeId) | "rebirth" | "requestState"
--                    | "claimDaily" | "redeemCode" (arg=codigo)
--                    | "claimQuest" (arg=questId)
--                    | "requestLeaderboard" (arg="phase"|"rebirths")
--                    | "setSetting" (arg={key=string, value=boolean|string})
--                    | "ackOffline" | "completeTutorial" | "openEgg" (arg=eggId)
--             Loja Robux usa MarketplaceService direto no cliente (prompt);
--             posse/recibo são validados no servidor.
-- StateUpdate (servidor -> cliente)  snapshot completo do estado do jogador

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Remotes = {}
Remotes.FolderName = "MonsterHunterRemotes"
Remotes.Names = { "Attack", "Action", "StateUpdate" }

function Remotes.get(): { [string]: RemoteEvent }
	local folder: Folder?
	if RunService:IsServer() then
		folder = ReplicatedStorage:FindFirstChild(Remotes.FolderName) :: Folder?
		if not folder then
			local created = Instance.new("Folder")
			created.Name = Remotes.FolderName
			created.Parent = ReplicatedStorage
			folder = created
		end
		local result = {}
		for _, name in ipairs(Remotes.Names) do
			local remote = (folder :: Folder):FindFirstChild(name)
			if not remote then
				remote = Instance.new("RemoteEvent")
				remote.Name = name
				remote.Parent = folder :: Folder
			end
			result[name] = remote :: RemoteEvent
		end
		return result
	else
		folder = ReplicatedStorage:WaitForChild(Remotes.FolderName) :: Folder
		local result = {}
		for _, name in ipairs(Remotes.Names) do
			result[name] = (folder :: Folder):WaitForChild(name) :: RemoteEvent
		end
		return result
	end
end

return Remotes
