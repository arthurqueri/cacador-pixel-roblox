--!strict
-- Main.client.luau (StarterPlayerScripts)
-- HUD inteiro criado por código: nenhum mapa, nenhuma GUI montada na mão.
-- O cliente só exibe o estado que o servidor manda e avisa cliques/ações.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Remotes = require(Shared:WaitForChild("Remotes")).get()

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Tema visual próprio: escuro com acento verde-lima
local COLORS = {
	Background = Color3.fromRGB(16, 20, 18),
	Panel = Color3.fromRGB(28, 34, 30),
	PanelLight = Color3.fromRGB(40, 48, 42),
	Accent = Color3.fromRGB(163, 230, 53),
	AccentDark = Color3.fromRGB(101, 163, 13),
	Text = Color3.fromRGB(240, 244, 238),
	Muted = Color3.fromRGB(160, 170, 160),
	Coins = Color3.fromRGB(250, 204, 21),
	Gems = Color3.fromRGB(56, 189, 248),
	Hp = Color3.fromRGB(74, 222, 128),
	HpLow = Color3.fromRGB(248, 113, 113),
	Boss = Color3.fromRGB(244, 114, 182),
}
local RARITY_COLORS = {
	comum = Color3.fromRGB(203, 213, 225),
	raro = Color3.fromRGB(96, 165, 250),
	epico = Color3.fromRGB(192, 132, 252),
	lendario = Color3.fromRGB(251, 191, 36),
}

-- Helpers de construção -------------------------------------------------------
local function corner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
	return c
end

local function makeFrame(parent: Instance, size: UDim2, position: UDim2, color: Color3): Frame
	local frame = Instance.new("Frame")
	frame.Size = size
	frame.Position = position
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	frame.Parent = parent
	corner(frame, 10)
	return frame
end

local function makeLabel(parent: Instance, size: UDim2, position: UDim2, text: string, textSize: number, color: Color3?): TextLabel
	local label = Instance.new("TextLabel")
	label.Size = size
	label.Position = position
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.Text = text
	label.TextSize = textSize
	label.TextColor3 = color or COLORS.Text
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = parent
	return label
end

local function makeButton(parent: Instance, size: UDim2, position: UDim2, text: string, color: Color3?): TextButton
	local button = Instance.new("TextButton")
	button.Size = size
	button.Position = position
	button.BackgroundColor3 = color or COLORS.PanelLight
	button.BorderSizePixel = 0
	button.Font = Enum.Font.GothamBold
	button.Text = text
	button.TextSize = 15
	button.TextColor3 = COLORS.Text
	button.AutoButtonColor = true
	button.Parent = parent
	corner(button, 10)
	return button
end

local function formatNumber(value: number): string
	value = math.floor(value)
	if value >= 1e9 then
		return string.format("%.2fB", value / 1e9)
	elseif value >= 1e6 then
		return string.format("%.2fM", value / 1e6)
	elseif value >= 1e3 then
		return string.format("%.1fK", value / 1e3)
	end
	return tostring(value)
end

-- Estrutura principal ----------------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "MonsterHunterHud"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local root = Instance.new("Frame")
root.Size = UDim2.fromScale(1, 1)
root.BackgroundColor3 = COLORS.Background
root.BorderSizePixel = 0
root.Parent = gui

local title = makeLabel(root, UDim2.fromScale(0.5, 0.05), UDim2.fromScale(0.02, 0.01), Config.GameName, 20, COLORS.Accent)

-- Barra superior: moedas / gemas / nível / XP
local topBar = makeFrame(root, UDim2.fromScale(0.96, 0.07), UDim2.fromScale(0.02, 0.065), COLORS.Panel)
local coinsLabel = makeLabel(topBar, UDim2.fromScale(0.24, 1), UDim2.fromScale(0.02, 0), "Moedas: 0", 18, COLORS.Coins)
local gemsLabel = makeLabel(topBar, UDim2.fromScale(0.2, 1), UDim2.fromScale(0.27, 0), "Gemas: 0", 18, COLORS.Gems)
local levelLabel = makeLabel(topBar, UDim2.fromScale(0.2, 1), UDim2.fromScale(0.48, 0), "Nível 1", 18)
local xpBarBg = makeFrame(topBar, UDim2.fromScale(0.28, 0.35), UDim2.fromScale(0.69, 0.32), COLORS.PanelLight)
local xpBar = makeFrame(xpBarBg, UDim2.fromScale(0, 1), UDim2.fromScale(0, 0), COLORS.Accent)
local xpLabel = makeLabel(xpBarBg, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), "XP 0/50", 12)
xpLabel.TextXAlignment = Enum.TextXAlignment.Center

-- Painel esquerdo: caçador
local hunterPanel = makeFrame(root, UDim2.fromScale(0.2, 0.34), UDim2.fromScale(0.02, 0.16), COLORS.Panel)
makeLabel(hunterPanel, UDim2.fromScale(0.9, 0.16), UDim2.fromScale(0.06, 0.03), "CAÇADOR", 16, COLORS.Accent)
local clickLabel = makeLabel(hunterPanel, UDim2.fromScale(0.9, 0.2), UDim2.fromScale(0.06, 0.22), "Dano/clique: 1", 15)
local dpsLabel = makeLabel(hunterPanel, UDim2.fromScale(0.9, 0.2), UDim2.fromScale(0.06, 0.42), "DPS das criaturas: 0", 15)
local critLabel = makeLabel(hunterPanel, UDim2.fromScale(0.9, 0.2), UDim2.fromScale(0.06, 0.62), "Crítico: 10%", 15)
local rebirthLabel = makeLabel(hunterPanel, UDim2.fromScale(0.9, 0.2), UDim2.fromScale(0.06, 0.82), "Rebirths: 0 (x1.0)", 15, COLORS.Muted)

-- Centro: inimigo
local enemyCard = makeFrame(root, UDim2.fromScale(0.4, 0.52), UDim2.fromScale(0.3, 0.16), COLORS.Panel)
local enemyCardHome = enemyCard.Position
local phaseLabel = makeLabel(enemyCard, UDim2.fromScale(0.92, 0.09), UDim2.fromScale(0.04, 0.02), "Fase 1", 17, COLORS.Muted)
local enemyName = makeLabel(enemyCard, UDim2.fromScale(0.92, 0.11), UDim2.fromScale(0.04, 0.1), "???", 26)
enemyName.TextXAlignment = Enum.TextXAlignment.Center
local enemyMeta = makeLabel(enemyCard, UDim2.fromScale(0.92, 0.08), UDim2.fromScale(0.04, 0.21), "", 14, COLORS.Muted)
enemyMeta.TextXAlignment = Enum.TextXAlignment.Center

local spriteHolder = makeFrame(enemyCard, UDim2.fromScale(0.62, 0.48), UDim2.fromScale(0.19, 0.3), COLORS.PanelLight)
local spriteImage = Instance.new("ImageLabel")
spriteImage.Size = UDim2.fromScale(1, 1)
spriteImage.BackgroundTransparency = 1
spriteImage.ScaleType = Enum.ScaleType.Fit
spriteImage.Image = ""
spriteImage.Parent = spriteHolder
local spriteInitial = makeLabel(spriteHolder, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), "?", 72, COLORS.Background)
spriteInitial.TextXAlignment = Enum.TextXAlignment.Center
spriteInitial.TextYAlignment = Enum.TextYAlignment.Center

local hpBarBg = makeFrame(enemyCard, UDim2.fromScale(0.92, 0.09), UDim2.fromScale(0.04, 0.81), COLORS.PanelLight)
local hpBar = makeFrame(hpBarBg, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), COLORS.Hp)
local hpLabel = makeLabel(hpBarBg, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), "HP", 15)
hpLabel.TextXAlignment = Enum.TextXAlignment.Center
local bossLabel = makeLabel(enemyCard, UDim2.fromScale(0.92, 0.08), UDim2.fromScale(0.04, 0.91), "", 15, COLORS.Boss)
bossLabel.TextXAlignment = Enum.TextXAlignment.Center

local attackButton = Instance.new("TextButton")
attackButton.Size = UDim2.fromScale(1, 0.82)
attackButton.Position = UDim2.fromScale(0, 0.14)
attackButton.BackgroundTransparency = 1
attackButton.Text = ""
attackButton.Parent = enemyCard
attackButton.Activated:Connect(function()
	Remotes.Attack:FireServer()
end)

-- Direita: upgrades
local upgradePanel = makeFrame(root, UDim2.fromScale(0.24, 0.34), UDim2.fromScale(0.74, 0.16), COLORS.Panel)
makeLabel(upgradePanel, UDim2.fromScale(0.9, 0.16), UDim2.fromScale(0.06, 0.03), "UPGRADES", 16, COLORS.Accent)
local upgradeClickBtn = makeButton(upgradePanel, UDim2.fromScale(0.88, 0.3), UDim2.fromScale(0.06, 0.22), "Dano de clique", COLORS.AccentDark)
local upgradeCritBtn = makeButton(upgradePanel, UDim2.fromScale(0.88, 0.3), UDim2.fromScale(0.06, 0.58), "Chance de crítico", COLORS.AccentDark)
upgradeClickBtn.Activated:Connect(function()
	Remotes.Action:FireServer("upgradeClick")
end)
upgradeCritBtn.Activated:Connect(function()
	Remotes.Action:FireServer("upgradeCrit")
end)

-- Mensagem de eventos
local messageLabel = makeLabel(root, UDim2.fromScale(0.6, 0.05), UDim2.fromScale(0.2, 0.7), "", 17, COLORS.Accent)
messageLabel.TextXAlignment = Enum.TextXAlignment.Center

-- Abas inferiores + painéis
local tabBar = makeFrame(root, UDim2.fromScale(0.96, 0.08), UDim2.fromScale(0.02, 0.9), COLORS.Panel)
local tabNames = { "Criaturas", "Biomas", "Rebirth" }
local tabButtons: { [string]: TextButton } = {}
local panels: { [string]: Frame } = {}
local openTab: string? = nil

for i, name in ipairs(tabNames) do
	local button = makeButton(tabBar, UDim2.fromScale(0.3, 0.8), UDim2.fromScale(0.02 + (i - 1) * 0.33, 0.1), name)
	tabButtons[name] = button
	local panel = makeFrame(root, UDim2.fromScale(0.7, 0.52), UDim2.fromScale(0.15, 0.16), COLORS.Panel)
	panel.Visible = false
	panel.ZIndex = 5
	panels[name] = panel
	makeLabel(panel, UDim2.fromScale(0.9, 0.1), UDim2.fromScale(0.04, 0.02), string.upper(name), 20, COLORS.Accent).ZIndex = 6
	button.Activated:Connect(function()
		if openTab == name then
			openTab = nil
		else
			openTab = name
		end
		for tabName, tabPanel in pairs(panels) do
			tabPanel.Visible = (tabName == openTab)
		end
	end)
end

local function makeScrollList(panel: Frame): ScrollingFrame
	local list = Instance.new("ScrollingFrame")
	list.Size = UDim2.fromScale(0.92, 0.84)
	list.Position = UDim2.fromScale(0.04, 0.13)
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.ScrollBarThickness = 6
	list.CanvasSize = UDim2.fromScale(0, 0)
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ZIndex = 6
	list.Parent = panel
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.Parent = list
	return list
end

local creatureList = makeScrollList(panels.Criaturas)
local biomeList = makeScrollList(panels.Biomas)

local rebirthInfo = makeLabel(panels.Rebirth, UDim2.fromScale(0.9, 0.4), UDim2.fromScale(0.05, 0.16), "", 17)
rebirthInfo.TextWrapped = true
rebirthInfo.TextYAlignment = Enum.TextYAlignment.Top
rebirthInfo.ZIndex = 6
local rebirthBtn = makeButton(panels.Rebirth, UDim2.fromScale(0.5, 0.16), UDim2.fromScale(0.25, 0.62), "RENASCER", COLORS.Boss)
rebirthBtn.ZIndex = 6
rebirthBtn.Activated:Connect(function()
	Remotes.Action:FireServer("rebirth")
end)

-- Dano flutuante + shake -------------------------------------------------------
local rng = Random.new()
local function showFloatingDamage(amount: number, isCrit: boolean)
	local label = makeLabel(enemyCard, UDim2.fromScale(0.4, 0.1), UDim2.fromScale(0.3 + rng:NextNumber(-0.12, 0.12), 0.42), (if isCrit then "CRIT " else "") .. "-" .. formatNumber(amount), if isCrit then 30 else 22, if isCrit then COLORS.Boss else COLORS.Text)
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.ZIndex = 10
	local tween = TweenService:Create(label, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = label.Position - UDim2.fromScale(0, 0.18),
		TextTransparency = 1,
	})
	tween:Play()
	tween.Completed:Connect(function()
		label:Destroy()
	end)
	if isCrit then
		enemyCard.Position = enemyCardHome + UDim2.fromOffset(rng:NextInteger(-8, 8), rng:NextInteger(-5, 5))
		TweenService:Create(enemyCard, TweenInfo.new(0.15), { Position = enemyCardHome }):Play()
	end
end

-- Renderização do estado --------------------------------------------------------
local lastEventSeq = -1
local lastMessage = ""
local lastListSignature = ""

local function rebuildCreatures(state: any)
	for _, child in ipairs(creatureList:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
	local owned = 0
	for _, creature in ipairs(Config.Creatures) do
		local level = state.creatures[creature.id]
		if level then
			owned += 1
			local row = makeFrame(creatureList, UDim2.fromScale(1, 0), UDim2.fromScale(0, 0), COLORS.PanelLight)
			row.Size = UDim2.new(1, 0, 0, 56)
			row.ZIndex = 6
			local nameLabel = makeLabel(row, UDim2.fromScale(0.55, 0.55), UDim2.fromScale(0.03, 0.05),
				creature.name .. "  Nv." .. level, 17, RARITY_COLORS[creature.rarity])
			nameLabel.ZIndex = 7
			local dps = Config.creatureDps(creature.id, level) * state.rebirthMult
			local info = makeLabel(row, UDim2.fromScale(0.55, 0.4), UDim2.fromScale(0.03, 0.55),
				"DPS " .. formatNumber(dps) .. "  •  " .. (Config.BiomeById[creature.biome].name), 13, COLORS.Muted)
			info.ZIndex = 7
			local cost = Config.upgradeCost("Evolve", level - 1)
			local evolveBtn = makeButton(row, UDim2.fromScale(0.34, 0.7), UDim2.fromScale(0.63, 0.15),
				"Evoluir (" .. formatNumber(cost) .. ")", COLORS.AccentDark)
			evolveBtn.ZIndex = 7
			evolveBtn.Activated:Connect(function()
				Remotes.Action:FireServer("evolve", creature.id)
			end)
		end
	end
	if owned == 0 then
		local row = makeFrame(creatureList, UDim2.new(1, 0, 0, 56), UDim2.fromScale(0, 0), COLORS.PanelLight)
		row.ZIndex = 6
		local label = makeLabel(row, UDim2.fromScale(0.94, 1), UDim2.fromScale(0.03, 0),
			"Nenhuma criatura ainda. Derrote monstros para capturar!", 15, COLORS.Muted)
		label.ZIndex = 7
	end
end

local function rebuildBiomes(state: any)
	for _, child in ipairs(biomeList:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
	for _, biome in ipairs(Config.Biomes) do
		local row = makeFrame(biomeList, UDim2.new(1, 0, 0, 56), UDim2.fromScale(0, 0), COLORS.PanelLight)
		row.ZIndex = 6
		local unlocked = state.level >= biome.unlockLevel
		local current = state.biomeId == biome.id
		local nameLabel = makeLabel(row, UDim2.fromScale(0.58, 1), UDim2.fromScale(0.03, 0), biome.name, 17, biome.color)
		nameLabel.ZIndex = 7
		local text = if current then "ATUAL" elseif unlocked then "Viajar" else "Nível " .. biome.unlockLevel
		local button = makeButton(row, UDim2.fromScale(0.3, 0.7), UDim2.fromScale(0.67, 0.15), text,
			if current then COLORS.Panel else COLORS.AccentDark)
		button.ZIndex = 7
		button.Activated:Connect(function()
			Remotes.Action:FireServer("setBiome", biome.id)
		end)
	end
end

local function render(state: any)
	coinsLabel.Text = "Moedas: " .. formatNumber(state.coins)
	gemsLabel.Text = "Gemas: " .. formatNumber(state.gems)
	levelLabel.Text = "Nível " .. state.level
	xpBar.Size = UDim2.fromScale(math.clamp(state.xp / math.max(1, state.xpNext), 0, 1), 1)
	xpLabel.Text = "XP " .. formatNumber(state.xp) .. "/" .. formatNumber(state.xpNext)

	clickLabel.Text = "Dano/clique: " .. formatNumber(state.clickDamage)
	dpsLabel.Text = "DPS das criaturas: " .. formatNumber(state.dps)
	critLabel.Text = "Crítico: " .. math.floor(state.critChance * 100) .. "% (x" .. Config.Balance.CritMultiplier .. ")"
	rebirthLabel.Text = "Rebirths: " .. state.rebirths .. " (x" .. string.format("%.1f", state.rebirthMult) .. ")"

	upgradeClickBtn.Text = "Dano de clique Nv." .. state.clickLevel .. "\n" .. formatNumber(state.clickCost) .. " moedas"
	upgradeCritBtn.Text = "Crítico Nv." .. state.critLevel .. "\n" .. formatNumber(state.critCost) .. " moedas"

	local creature = Config.CreatureById[state.enemyId]
	local biome = Config.BiomeById[state.biomeId]
	if creature then
		enemyName.Text = (if state.isBoss then "BOSS: " else "") .. creature.name
		enemyName.TextColor3 = if state.isBoss then COLORS.Boss else (RARITY_COLORS[creature.rarity] or COLORS.Text)
		enemyMeta.Text = creature.rarity .. "  •  " .. (if biome then biome.name else "")
		if creature.spriteId ~= "" then
			spriteImage.Image = creature.spriteId
			spriteImage.Visible = true
			spriteInitial.Visible = false
			spriteHolder.BackgroundColor3 = COLORS.PanelLight
		else
			-- Placeholder funcional até subir o decal
			spriteImage.Visible = false
			spriteInitial.Visible = true
			spriteInitial.Text = string.sub(creature.name, 1, 1)
			spriteHolder.BackgroundColor3 = creature.color
		end
	end
	phaseLabel.Text = "Fase " .. state.phase .. (if biome then "  •  " .. biome.name else "")
	local hpFraction = math.clamp(state.enemyHp / math.max(1, state.enemyMaxHp), 0, 1)
	hpBar.Size = UDim2.fromScale(hpFraction, 1)
	hpBar.BackgroundColor3 = if hpFraction < 0.3 then COLORS.HpLow else COLORS.Hp
	hpLabel.Text = formatNumber(state.enemyHp) .. " / " .. formatNumber(state.enemyMaxHp) .. " HP"
	bossLabel.Text = if state.isBoss then "Boss foge em " .. math.ceil(state.bossSecondsLeft) .. "s!" else ""

	rebirthInfo.Text = "Rebirth reseta moedas, nível, fase e upgrades, mas mantém suas criaturas capturadas.\n\n"
		.. "Cada rebirth dá +50% de dano permanente (clique e DPS).\n"
		.. "Requisito: nível " .. Config.Balance.RebirthRequiredLevel .. " (você está no " .. state.level .. ").\n"
		.. "Rebirths atuais: " .. state.rebirths .. " (multiplicador x" .. string.format("%.1f", state.rebirthMult) .. ")"

	if state.message ~= lastMessage then
		lastMessage = state.message
		messageLabel.Text = state.message
	end
	if state.eventSeq ~= lastEventSeq then
		if lastEventSeq ~= -1 and state.lastDamage > 0 then
			showFloatingDamage(state.lastDamage, state.lastCrit)
		end
		lastEventSeq = state.eventSeq
	end

	-- Só reconstrói as listas quando algo relevante muda (não a cada tick,
	-- para não cancelar cliques nos botões de evoluir/viajar).
	local signatureParts = { tostring(state.level), state.biomeId, tostring(state.rebirthMult) }
	for creatureId, level in pairs(state.creatures) do
		table.insert(signatureParts, creatureId .. ":" .. level)
	end
	table.sort(signatureParts)
	local signature = table.concat(signatureParts, "|")
	if signature ~= lastListSignature then
		lastListSignature = signature
		rebuildCreatures(state)
		rebuildBiomes(state)
	end
end

Remotes.StateUpdate.OnClientEvent:Connect(render)
Remotes.Action:FireServer("requestState")
