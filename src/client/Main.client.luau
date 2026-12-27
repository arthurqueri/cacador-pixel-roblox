--!strict
-- Main.client.luau (StarterPlayerScripts)
-- HUD inteiro criado por código: nenhum mapa, nenhuma GUI montada na mão.
-- O cliente só exibe o estado que o servidor manda e avisa cliques/ações.
-- Modais: Criaturas, Biomas, Rebirth, Loja, Diária, Códigos, Quests, Dex,
-- Ranking, Configurações + boas-vindas (ganhos offline).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local MarketplaceService = game:GetService("MarketplaceService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Format = require(Shared:WaitForChild("Format"))
local Remotes = require(Shared:WaitForChild("Remotes")).get()

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Tema visual próprio: escuro com acento verde-lima; cabeçalho colorido por modal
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
	Danger = Color3.fromRGB(220, 38, 38),
	Badge = Color3.fromRGB(239, 68, 68),
}
local MODAL_COLORS = {
	Criaturas = Color3.fromRGB(101, 163, 13),
	Biomas = Color3.fromRGB(13, 148, 136),
	Rebirth = Color3.fromRGB(147, 51, 234),
	Loja = Color3.fromRGB(219, 39, 119),
	Ovos = Color3.fromRGB(168, 85, 247),
	Diária = Color3.fromRGB(101, 163, 13),
	Códigos = Color3.fromRGB(2, 132, 199),
	Quests = Color3.fromRGB(217, 119, 6),
	Dex = Color3.fromRGB(79, 70, 229),
	Ranking = Color3.fromRGB(202, 138, 4),
	Config = Color3.fromRGB(100, 116, 139),
}
local RARITY_COLORS = {
	comum = Color3.fromRGB(203, 213, 225),
	raro = Color3.fromRGB(96, 165, 250),
	epico = Color3.fromRGB(192, 132, 252),
	lendario = Color3.fromRGB(251, 191, 36),
}

local formatNumber = Format.number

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

local function ensureMinTouchTarget(guiObject: GuiObject, minWidth: number?, minHeight: number?)
	local constraint = Instance.new("UISizeConstraint")
	constraint.MinSize = Vector2.new(minWidth or 44, minHeight or 44)
	constraint.Parent = guiObject
	return constraint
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

-- Fundo do bioma (P0-2): vazio ("") mantém cor sólida atual sem erro
local biomeBg = Instance.new("ImageLabel")
biomeBg.Size = UDim2.fromScale(1, 1)
biomeBg.Position = UDim2.fromScale(0, 0)
biomeBg.BackgroundTransparency = 1
biomeBg.ScaleType = Enum.ScaleType.Crop
biomeBg.ImageTransparency = 0.55
biomeBg.Image = ""
biomeBg.Visible = false
biomeBg.ZIndex = 0
biomeBg.Parent = root

-- Helper para ícone opcional (P0-3): vazio ("") fica invisível e mantém texto atual
local function attachIcon(parent: GuiObject, iconId: string, sizePx: number, pos: UDim2): ImageLabel?
	if iconId == "" then
		return nil
	end
	local icon = Instance.new("ImageLabel")
	icon.Size = UDim2.fromOffset(sizePx, sizePx)
	icon.Position = pos
	icon.AnchorPoint = Vector2.new(0, 0.5)
	icon.BackgroundTransparency = 1
	icon.ScaleType = Enum.ScaleType.Fit
	icon.Image = iconId
	icon.ZIndex = parent.ZIndex + 1
	icon.Parent = parent
	return icon
end

makeLabel(root, UDim2.fromScale(0.5, 0.05), UDim2.fromScale(0.02, 0.01), Config.GameName, 20, COLORS.Accent)
local vipLabel = makeLabel(root, UDim2.fromScale(0.2, 0.05), UDim2.fromScale(0.78, 0.01), "", 18, COLORS.Coins)
vipLabel.TextXAlignment = Enum.TextXAlignment.Right

-- Barra superior: moedas / gemas / nível / XP
local topBar = makeFrame(root, UDim2.fromScale(0.96, 0.07), UDim2.fromScale(0.02, 0.065), COLORS.Panel)
local hasCoinIcon = attachIcon(topBar, Config.Icons.Coin, 24, UDim2.fromScale(0.015, 0.5)) ~= nil
local coinsLabel = makeLabel(topBar, UDim2.fromScale(0.22, 1), UDim2.new(if hasCoinIcon then 0.045 else 0.02, 0, 0, 0), "Moedas: 0", 18, COLORS.Coins)
local hasGemIcon = attachIcon(topBar, Config.Icons.Gem, 24, UDim2.fromScale(0.265, 0.5)) ~= nil
local gemsLabel = makeLabel(topBar, UDim2.fromScale(0.18, 1), UDim2.new(if hasGemIcon then 0.295 else 0.27, 0, 0, 0), "Gemas: 0", 18, COLORS.Gems)
local levelLabel = makeLabel(topBar, UDim2.fromScale(0.2, 1), UDim2.fromScale(0.48, 0), "Nível 1", 18)
local xpBarBg = makeFrame(topBar, UDim2.fromScale(0.28, 0.35), UDim2.fromScale(0.69, 0.32), COLORS.PanelLight)
local xpBar = makeFrame(xpBarBg, UDim2.fromScale(0, 1), UDim2.fromScale(0, 0), COLORS.Accent)
local xpLabel = makeLabel(xpBarBg, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), "XP 0/50", 12)
xpLabel.TextXAlignment = Enum.TextXAlignment.Center

-- Painel esquerdo: caçador
local hunterPanel = makeFrame(root, UDim2.fromScale(0.2, 0.34), UDim2.fromScale(0.02, 0.16), COLORS.Panel)
makeLabel(hunterPanel, UDim2.fromScale(0.9, 0.14), UDim2.fromScale(0.06, 0.02), "CAÇADOR", 16, COLORS.Accent)
local clickLabel = makeLabel(hunterPanel, UDim2.fromScale(0.9, 0.16), UDim2.fromScale(0.06, 0.18), "Dano/clique: 1", 15)
local dpsLabel = makeLabel(hunterPanel, UDim2.fromScale(0.9, 0.16), UDim2.fromScale(0.06, 0.36), "DPS das criaturas: 0", 15)
local critLabel = makeLabel(hunterPanel, UDim2.fromScale(0.9, 0.16), UDim2.fromScale(0.06, 0.54), "Crítico: 10%", 15)
local slotsLabel = makeLabel(hunterPanel, UDim2.fromScale(0.9, 0.16), UDim2.fromScale(0.06, 0.7), "Slots de DPS: 0/8", 15, COLORS.Muted)
local rebirthLabel = makeLabel(hunterPanel, UDim2.fromScale(0.9, 0.16), UDim2.fromScale(0.06, 0.86), "Rebirths: 0 (x1.0)", 15, COLORS.Muted)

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

-- Sons (placeholder: ID vazio = silencioso)
local currentSettings: any = { music = true, sfx = true, reduceMotion = false, quality = "alta" }
local function makeSound(id: string, looped: boolean): Sound?
	if id == "" then
		return nil
	end
	local sound = Instance.new("Sound")
	sound.SoundId = id
	sound.Looped = looped
	sound.Parent = gui
	return sound
end
local musicSound = makeSound(Config.Sounds.MusicId, true)
local clickSound = makeSound(Config.Sounds.ClickId, false)
local critSound = makeSound(Config.Sounds.CritId, false)
local captureSound = makeSound(Config.Sounds.CaptureId, false)
local levelUpSound = makeSound(Config.Sounds.LevelUpId, false)
local bossSound = makeSound(Config.Sounds.BossId, false)

local function playSfx(sound: Sound?)
	if sound and currentSettings.sfx then
		sound:Play()
	end
end

local attackButton = Instance.new("TextButton")
attackButton.Size = UDim2.fromScale(1, 0.82)
attackButton.Position = UDim2.fromScale(0, 0.14)
attackButton.BackgroundTransparency = 1
attackButton.Text = ""
attackButton.Parent = enemyCard
attackButton.Activated:Connect(function()
	playSfx(clickSound)
	Remotes.Attack:FireServer()
end)

-- Direita: upgrades + boost
local upgradePanel = makeFrame(root, UDim2.fromScale(0.24, 0.34), UDim2.fromScale(0.74, 0.16), COLORS.Panel)
makeLabel(upgradePanel, UDim2.fromScale(0.9, 0.16), UDim2.fromScale(0.06, 0.03), "UPGRADES", 16, COLORS.Accent)
local upgradeClickBtn = makeButton(upgradePanel, UDim2.fromScale(0.88, 0.3), UDim2.fromScale(0.06, 0.22), "Dano de clique", COLORS.AccentDark)
attachIcon(upgradeClickBtn, Config.Icons.Sword, 24, UDim2.new(0, 8, 0.5, 0))
local upgradeCritBtn = makeButton(upgradePanel, UDim2.fromScale(0.88, 0.3), UDim2.fromScale(0.06, 0.58), "Chance de crítico", COLORS.AccentDark)
attachIcon(upgradeCritBtn, Config.Icons.Crit, 24, UDim2.new(0, 8, 0.5, 0))
upgradeClickBtn.Activated:Connect(function()
	Remotes.Action:FireServer("upgradeClick")
end)
upgradeCritBtn.Activated:Connect(function()
	Remotes.Action:FireServer("upgradeCrit")
end)
local boostLabel = makeLabel(root, UDim2.fromScale(0.24, 0.05), UDim2.fromScale(0.74, 0.51), "", 15, COLORS.Boss)
boostLabel.TextXAlignment = Enum.TextXAlignment.Center

-- Mensagem de eventos
local messageLabel = makeLabel(root, UDim2.fromScale(0.6, 0.05), UDim2.fromScale(0.2, 0.7), "", 17, COLORS.Accent)
messageLabel.TextXAlignment = Enum.TextXAlignment.Center

-- Modais -----------------------------------------------------------------------
local panels: { [string]: Frame } = {}
local openTab: string? = nil
local rankingKind: string = "phase"
local offlineAckedCoins = 0
local lastState: any = nil

local rebuildRanking: (any) -> () -- definido abaixo

local function setOpenTab(name: string?)
	openTab = name
	for tabName, tabPanel in pairs(panels) do
		tabPanel.Visible = (tabName == openTab)
	end
	if name == "Ranking" then
		rankingKind = "phase"
		if lastState and rebuildRanking then
			rebuildRanking(lastState)
		end
		Remotes.Action:FireServer("requestLeaderboard", "phase")
	end
end

local function toggleTab(name: string)
	setOpenTab(if openTab == name then nil else name)
end

local function makeModal(name: string, title: string): Frame
	local panel = makeFrame(root, UDim2.fromScale(0.7, 0.62), UDim2.fromScale(0.15, 0.16), COLORS.Panel)
	panel.Visible = false
	panel.ZIndex = 5
	panels[name] = panel
	local header = makeFrame(panel, UDim2.fromScale(1, 0.12), UDim2.fromScale(0, 0), MODAL_COLORS[name] or COLORS.AccentDark)
	header.ZIndex = 6
	local titleLabel = makeLabel(header, UDim2.fromScale(0.85, 1), UDim2.fromScale(0.04, 0), title, 20)
	titleLabel.ZIndex = 7
	local closeBtn = makeButton(header, UDim2.fromScale(0.08, 0.8), UDim2.fromScale(0.9, 0.1), "X", COLORS.Danger)
	closeBtn.ZIndex = 7
	ensureMinTouchTarget(closeBtn, 44, 44)
	closeBtn.Activated:Connect(function()
		setOpenTab(nil)
	end)
	return panel
end

local function makeScrollList(panel: Frame, topScale: number?): ScrollingFrame
	local top = topScale or 0.15
	local list = Instance.new("ScrollingFrame")
	list.Size = UDim2.fromScale(0.92, 0.97 - top)
	list.Position = UDim2.fromScale(0.04, top)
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

local function clearRows(list: Instance)
	for _, child in ipairs(list:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
end

local function makeRow(list: Instance, height: number): Frame
	local row = makeFrame(list, UDim2.new(1, 0, 0, height), UDim2.fromScale(0, 0), COLORS.PanelLight)
	row.ZIndex = 6
	return row
end

local function rowLabel(row: Frame, size: UDim2, position: UDim2, text: string, textSize: number, color: Color3?): TextLabel
	local label = makeLabel(row, size, position, text, textSize, color)
	label.ZIndex = 7
	return label
end

local function rowButton(row: Frame, size: UDim2, position: UDim2, text: string, color: Color3?): TextButton
	local button = makeButton(row, size, position, text, color)
	button.ZIndex = 7
	return button
end

-- Abas inferiores (Criaturas / Biomas / Rebirth)
local tabBar = makeFrame(root, UDim2.fromScale(0.96, 0.08), UDim2.fromScale(0.02, 0.9), COLORS.Panel)
ensureMinTouchTarget(tabBar, 0, 52)
local tabNames = { "Criaturas", "Biomas", "Rebirth" }
for i, name in ipairs(tabNames) do
	local button = makeButton(tabBar, UDim2.fromScale(0.3, 0.8), UDim2.fromScale(0.02 + (i - 1) * 0.33, 0.1), name)
	ensureMinTouchTarget(button, 44, 44)
	button.Activated:Connect(function()
		toggleTab(name)
	end)
end

-- Botões laterais (Loja / Diária / Códigos / Quests / Dex / Ranking / Config)
local sideScroll = Instance.new("ScrollingFrame")
sideScroll.Size = UDim2.fromScale(0.2, 0.36)
sideScroll.Position = UDim2.fromScale(0.02, 0.52)
sideScroll.BackgroundTransparency = 1
sideScroll.BorderSizePixel = 0
sideScroll.ScrollBarThickness = 4
sideScroll.CanvasSize = UDim2.fromScale(0, 0)
sideScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
sideScroll.ClipsDescendants = true
sideScroll.Parent = root

local sideGrid = Instance.new("UIGridLayout")
sideGrid.CellSize = UDim2.new(0.47, 0, 0, 46)
sideGrid.CellPadding = UDim2.new(0.06, 0, 0, 6)
sideGrid.SortOrder = Enum.SortOrder.LayoutOrder
sideGrid.Parent = sideScroll

local sideNames = { "Loja", "Ovos", "Diária", "Códigos", "Quests", "Dex", "Ranking", "Config" }
local sideBadges: { [string]: TextLabel } = {}
for i, name in ipairs(sideNames) do
	local button = makeButton(sideScroll, UDim2.fromOffset(0, 46), UDim2.fromScale(0, 0), name, COLORS.PanelLight)
	button.LayoutOrder = i
	button.TextSize = 14
	ensureMinTouchTarget(button, 44, 44)
	button.Activated:Connect(function()
		toggleTab(name)
	end)
	local badge = makeLabel(button, UDim2.fromOffset(22, 22), UDim2.new(1, -24, 0, 2), "!", 14)
	badge.BackgroundColor3 = COLORS.Badge
	badge.BackgroundTransparency = 0
	badge.TextXAlignment = Enum.TextXAlignment.Center
	badge.TextYAlignment = Enum.TextYAlignment.Center
	badge.Visible = false
	badge.ZIndex = 8
	corner(badge, 11)
	sideBadges[name] = badge
end

-- Painéis ----------------------------------------------------------------------
local creatureList = makeScrollList(makeModal("Criaturas", "CRIATURAS CAPTURADAS"))
local biomeList = makeScrollList(makeModal("Biomas", "BIOMAS"))

local rebirthPanel = makeModal("Rebirth", "REBIRTH")
local rebirthInfo = makeLabel(rebirthPanel, UDim2.fromScale(0.9, 0.45), UDim2.fromScale(0.05, 0.18), "", 17)
rebirthInfo.TextWrapped = true
rebirthInfo.TextYAlignment = Enum.TextYAlignment.Top
rebirthInfo.ZIndex = 6
local rebirthBtn = makeButton(rebirthPanel, UDim2.fromScale(0.5, 0.16), UDim2.fromScale(0.25, 0.68), "RENASCER", COLORS.Boss)
rebirthBtn.ZIndex = 6
rebirthBtn.Activated:Connect(function()
	Remotes.Action:FireServer("rebirth")
end)

-- Loja (abas Passes / Gemas / Boosts)
local shopPanel = makeModal("Loja", "LOJA")
local shopTab: string = "Passes"
local shopList = makeScrollList(shopPanel, 0.26)
local shopTabButtons: { [string]: TextButton } = {}
local rebuildShop: (any) -> () -- definido abaixo (precisa do estado)
for i, name in ipairs({ "Passes", "Gemas", "Boosts" }) do
	local button = makeButton(shopPanel, UDim2.fromScale(0.29, 0.09), UDim2.fromScale(0.04 + (i - 1) * 0.315, 0.15), name)
	button.ZIndex = 6
	shopTabButtons[name] = button
	button.Activated:Connect(function()
		shopTab = name
		if lastState then
			rebuildShop(lastState)
		end
	end)
end

-- Ovos / Gacha com gemas (P1-5)
local ovosPanel = makeModal("Ovos", "OVOS (GACHA)")
local ovosResultLabel = makeLabel(ovosPanel, UDim2.fromScale(0.92, 0.1), UDim2.fromScale(0.04, 0.13),
	"Abra ovos com gemas! Chances calculadas direto da Config.", 14, COLORS.Coins)
ovosResultLabel.TextWrapped = true
ovosResultLabel.ZIndex = 6
local ovosList = makeScrollList(ovosPanel, 0.25)

-- Diária
local dailyPanel = makeModal("Diária", "RECOMPENSA DIÁRIA")
local dailyInfo = makeLabel(dailyPanel, UDim2.fromScale(0.92, 0.1), UDim2.fromScale(0.04, 0.14), "", 16, COLORS.Muted)
dailyInfo.ZIndex = 6
local dailyGrid = Instance.new("Frame")
dailyGrid.Size = UDim2.fromScale(0.92, 0.52)
dailyGrid.Position = UDim2.fromScale(0.04, 0.26)
dailyGrid.BackgroundTransparency = 1
dailyGrid.ZIndex = 6
dailyGrid.Parent = dailyPanel
local dailyLayout = Instance.new("UIGridLayout")
dailyLayout.CellSize = UDim2.fromScale(0.23, 0.46)
dailyLayout.CellPadding = UDim2.fromScale(0.02, 0.06)
dailyLayout.SortOrder = Enum.SortOrder.LayoutOrder
dailyLayout.Parent = dailyGrid
local dailyClaimBtn = makeButton(dailyPanel, UDim2.fromScale(0.5, 0.13), UDim2.fromScale(0.25, 0.83), "RESGATAR", COLORS.AccentDark)
dailyClaimBtn.ZIndex = 6
dailyClaimBtn.Activated:Connect(function()
	Remotes.Action:FireServer("claimDaily")
end)

-- Códigos
local codesPanel = makeModal("Códigos", "CÓDIGOS")
local codesInfo = makeLabel(codesPanel, UDim2.fromScale(0.92, 0.14), UDim2.fromScale(0.04, 0.16),
	"Digite um código promocional para resgatar recompensas.", 16, COLORS.Muted)
codesInfo.ZIndex = 6
codesInfo.TextWrapped = true
local codeBox = Instance.new("TextBox")
codeBox.Size = UDim2.fromScale(0.6, 0.14)
codeBox.Position = UDim2.fromScale(0.04, 0.36)
codeBox.BackgroundColor3 = COLORS.PanelLight
codeBox.BorderSizePixel = 0
codeBox.Font = Enum.Font.GothamBold
codeBox.PlaceholderText = "SEU CÓDIGO"
codeBox.Text = ""
codeBox.TextSize = 18
codeBox.TextColor3 = COLORS.Text
codeBox.ClearTextOnFocus = false
codeBox.ZIndex = 6
codeBox.Parent = codesPanel
corner(codeBox, 10)
local codeBtn = makeButton(codesPanel, UDim2.fromScale(0.3, 0.14), UDim2.fromScale(0.67, 0.36), "RESGATAR", COLORS.AccentDark)
codeBtn.ZIndex = 6
codeBtn.Activated:Connect(function()
	if codeBox.Text ~= "" then
		Remotes.Action:FireServer("redeemCode", codeBox.Text)
		codeBox.Text = ""
	end
end)

-- Quests / Dex / Ranking / Config
local questList = makeScrollList(makeModal("Quests", "QUESTS DIÁRIAS"))

local dexPanel = makeModal("Dex", "COLEÇÃO (DEX)")
local dexInfo = makeLabel(dexPanel, UDim2.fromScale(0.92, 0.09), UDim2.fromScale(0.04, 0.13), "", 16, COLORS.Muted)
dexInfo.ZIndex = 6
local dexList = Instance.new("ScrollingFrame")
dexList.Size = UDim2.fromScale(0.92, 0.74)
dexList.Position = UDim2.fromScale(0.04, 0.23)
dexList.BackgroundTransparency = 1
dexList.BorderSizePixel = 0
dexList.ScrollBarThickness = 6
dexList.CanvasSize = UDim2.fromScale(0, 0)
dexList.AutomaticCanvasSize = Enum.AutomaticSize.Y
dexList.ZIndex = 6
dexList.Parent = dexPanel
local dexLayout = Instance.new("UIGridLayout")
dexLayout.CellSize = UDim2.new(0.23, 0, 0, 110)
dexLayout.CellPadding = UDim2.new(0.02, 0, 0, 8)
dexLayout.SortOrder = Enum.SortOrder.LayoutOrder
dexLayout.Parent = dexList

local rankingPanel = makeModal("Ranking", "RANKING GLOBAL")
local rankingList = makeScrollList(rankingPanel, 0.26)
for i, entry in ipairs({ { kind = "phase", label = "Fase máxima" }, { kind = "rebirths", label = "Rebirths" } }) do
	local button = makeButton(rankingPanel, UDim2.fromScale(0.44, 0.09), UDim2.fromScale(0.04 + (i - 1) * 0.47, 0.15), entry.label)
	button.ZIndex = 6
	local kind = entry.kind
	button.Activated:Connect(function()
		rankingKind = kind
		if lastState and rebuildRanking then
			rebuildRanking(lastState)
		end
		Remotes.Action:FireServer("requestLeaderboard", kind)
	end)
end

local configPanel = makeModal("Config", "CONFIGURAÇÕES")
local configList = makeScrollList(configPanel)

-- Modal de boas-vindas (ganhos offline)
local offlinePanel = makeFrame(root, UDim2.fromScale(0.5, 0.42), UDim2.fromScale(0.25, 0.26), COLORS.Panel)
offlinePanel.Visible = false
offlinePanel.ZIndex = 20
local offlineHeader = makeFrame(offlinePanel, UDim2.fromScale(1, 0.18), UDim2.fromScale(0, 0), COLORS.AccentDark)
offlineHeader.ZIndex = 21
local offlineTitle = makeLabel(offlineHeader, UDim2.fromScale(0.92, 1), UDim2.fromScale(0.04, 0), "BEM-VINDO DE VOLTA!", 20)
offlineTitle.ZIndex = 22
local offlineInfo = makeLabel(offlinePanel, UDim2.fromScale(0.9, 0.45), UDim2.fromScale(0.05, 0.26), "", 17)
offlineInfo.TextWrapped = true
offlineInfo.TextYAlignment = Enum.TextYAlignment.Top
offlineInfo.ZIndex = 21
local offlineBtn = makeButton(offlinePanel, UDim2.fromScale(0.55, 0.2), UDim2.fromScale(0.225, 0.72), "COLETAR", COLORS.AccentDark)
offlineBtn.ZIndex = 21
offlineBtn.Activated:Connect(function()
	offlineAckedCoins = if lastState then lastState.offlineCoins else 0
	offlinePanel.Visible = false
	Remotes.Action:FireServer("ackOffline")
end)

-- Tutorial de primeiro minuto (P0-4): não bloqueia cliques na criatura
local TUTORIAL_STEPS = {
	"1/4 • Clique na criatura no centro para atacar e ganhar moedas e XP!",
	"2/4 • Derrote monstros para tentar capturá-los — eles causam DPS sozinhos.",
	"3/4 • Compre upgrades à direita e evolua suas criaturas na aba Criaturas.",
	"4/4 • Suba de nível para abrir novos biomas e faça Rebirth no nível 15!",
}
local tutorialStep = 1
local tutorialDismissed = false
local tutorialPanel = makeFrame(root, UDim2.fromScale(0.6, 0.11), UDim2.fromScale(0.2, 0.76), COLORS.Panel)
ensureMinTouchTarget(tutorialPanel, 280, 64)
tutorialPanel.Visible = false
tutorialPanel.ZIndex = 12
local tutorialText = makeLabel(tutorialPanel, UDim2.fromScale(0.64, 0.88), UDim2.fromScale(0.03, 0.06), TUTORIAL_STEPS[1], 14, COLORS.Coins)
tutorialText.TextWrapped = true
tutorialText.ZIndex = 13
local tutorialNextBtn = makeButton(tutorialPanel, UDim2.fromScale(0.16, 0.72), UDim2.fromScale(0.68, 0.14), "Próximo", COLORS.AccentDark)
ensureMinTouchTarget(tutorialNextBtn, 44, 44)
tutorialNextBtn.ZIndex = 13
local tutorialSkipBtn = makeButton(tutorialPanel, UDim2.fromScale(0.13, 0.72), UDim2.fromScale(0.85, 0.14), "Pular", COLORS.PanelLight)
ensureMinTouchTarget(tutorialSkipBtn, 44, 44)
tutorialSkipBtn.ZIndex = 13

local function finishTutorial()
	tutorialDismissed = true
	tutorialPanel.Visible = false
	Remotes.Action:FireServer("completeTutorial")
end

tutorialNextBtn.Activated:Connect(function()
	if tutorialStep < #TUTORIAL_STEPS then
		tutorialStep += 1
		tutorialText.Text = TUTORIAL_STEPS[tutorialStep]
		tutorialNextBtn.Text = if tutorialStep == #TUTORIAL_STEPS then "Entendi!" else "Próximo"
	else
		finishTutorial()
	end
end)
tutorialSkipBtn.Activated:Connect(finishTutorial)

-- Dano flutuante + shake -------------------------------------------------------
local rng = Random.new()
local function showFloatingDamage(amount: number, isCrit: boolean)
	if currentSettings.reduceMotion then
		return -- reduzir movimento: sem dano flutuante nem shake
	end
	local label = makeLabel(enemyCard, UDim2.fromScale(0.4, 0.1), UDim2.fromScale(0.3 + rng:NextNumber(-0.12, 0.12), 0.42), (if isCrit then "CRIT " else "") .. "-" .. formatNumber(amount), if isCrit then 30 else 22, if isCrit then COLORS.Boss else COLORS.Text)
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.ZIndex = 10
	if currentSettings.quality == "baixa" then
		-- qualidade baixa: some sem tween
		task.delay(0.4, function()
			label:Destroy()
		end)
	else
		local tween = TweenService:Create(label, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = label.Position - UDim2.fromScale(0, 0.18),
			TextTransparency = 1,
		})
		tween:Play()
		tween.Completed:Connect(function()
			label:Destroy()
		end)
	end
	if isCrit then
		enemyCard.Position = enemyCardHome + UDim2.fromOffset(rng:NextInteger(-8, 8), rng:NextInteger(-5, 5))
		TweenService:Create(enemyCard, TweenInfo.new(0.15), { Position = enemyCardHome }):Play()
	end
end

-- Reconstrução das listas ------------------------------------------------------
local function rebuildCreatures(state: any)
	clearRows(creatureList)
	local owned = 0
	local listToShow = {}
	for _, creature in ipairs(Config.Creatures) do
		table.insert(listToShow, creature)
	end
	if Config.Event and Config.Event.creature then
		table.insert(listToShow, Config.Event.creature)
	end
	for _, creature in ipairs(listToShow) do
		local level = state.creatures[creature.id]
		if level then
			owned += 1
			local row = makeRow(creatureList, 56)
			rowLabel(row, UDim2.fromScale(0.55, 0.55), UDim2.fromScale(0.03, 0.05),
				creature.name .. "  Nv." .. level, 17, RARITY_COLORS[creature.rarity])
			local dps = Config.creatureDps(creature.id, level) * (state.damageMult or state.rebirthMult)
			local biomeDef = Config.BiomeById[creature.biome]
			local originName = if biomeDef then biomeDef.name else "Evento"
			rowLabel(row, UDim2.fromScale(0.55, 0.4), UDim2.fromScale(0.03, 0.55),
				"DPS " .. formatNumber(dps) .. "  •  " .. originName, 13, COLORS.Muted)
			local cost = Config.upgradeCost("Evolve", level - 1)
			local evolveBtn = rowButton(row, UDim2.fromScale(0.34, 0.7), UDim2.fromScale(0.63, 0.15),
				"Evoluir (" .. formatNumber(cost) .. ")", COLORS.AccentDark)
			evolveBtn.Activated:Connect(function()
				Remotes.Action:FireServer("evolve", creature.id)
			end)
		end
	end
	if owned == 0 then
		local row = makeRow(creatureList, 56)
		rowLabel(row, UDim2.fromScale(0.94, 1), UDim2.fromScale(0.03, 0),
			"Nenhuma criatura ainda. Derrote monstros para capturar!", 15, COLORS.Muted)
	end
end

local function rebuildBiomes(state: any)
	clearRows(biomeList)
	for _, biome in ipairs(Config.Biomes) do
		local row = makeRow(biomeList, 56)
		local unlocked = state.level >= biome.unlockLevel
		local current = state.biomeId == biome.id
		rowLabel(row, UDim2.fromScale(0.58, 1), UDim2.fromScale(0.03, 0), biome.name, 17, biome.color)
		local text = if current then "ATUAL" elseif unlocked then "Viajar" else "Nível " .. biome.unlockLevel
		local button = rowButton(row, UDim2.fromScale(0.3, 0.7), UDim2.fromScale(0.67, 0.15), text,
			if current then COLORS.Panel else COLORS.AccentDark)
		if current then
			button.Active = false
			button.AutoButtonColor = false
		else
			button.Activated:Connect(function()
				Remotes.Action:FireServer("setBiome", biome.id)
			end)
		end
	end
end

rebuildShop = function(state: any)
	for name, button in pairs(shopTabButtons) do
		button.BackgroundColor3 = if name == shopTab then MODAL_COLORS.Loja else COLORS.PanelLight
	end
	clearRows(shopList)
	if shopTab == "Passes" then
		for _, pass in ipairs(Config.Gamepasses) do
			local row = makeRow(shopList, 64)
			rowLabel(row, UDim2.fromScale(0.6, 0.5), UDim2.fromScale(0.03, 0.05), pass.name, 17, COLORS.Coins)
			rowLabel(row, UDim2.fromScale(0.6, 0.42), UDim2.fromScale(0.03, 0.53), pass.desc, 13, COLORS.Muted)
			local owned = state.passes and state.passes[pass.id] == true
			local text = if owned then "ADQUIRIDO" elseif pass.gamePassId == 0 then "Em breve" else pass.priceRobux .. " Robux"
			local button = rowButton(row, UDim2.fromScale(0.32, 0.7), UDim2.fromScale(0.65, 0.15), text,
				if owned then COLORS.Panel else COLORS.AccentDark)
			if not owned and pass.gamePassId ~= 0 then
				local passId = pass.gamePassId
				button.Activated:Connect(function()
					MarketplaceService:PromptGamePassPurchase(player, passId)
				end)
			end
		end
	else
		local wantKind = if shopTab == "Gemas" then "gems" else "boost"
		for _, product in ipairs(Config.Products) do
			if product.kind == wantKind then
				local row = makeRow(shopList, 64)
				rowLabel(row, UDim2.fromScale(0.6, 0.5), UDim2.fromScale(0.03, 0.05), product.name, 17, COLORS.Gems)
				rowLabel(row, UDim2.fromScale(0.6, 0.42), UDim2.fromScale(0.03, 0.53), product.desc, 13, COLORS.Muted)
				local text = if product.productId == 0 then "Em breve" else product.priceRobux .. " Robux"
				local button = rowButton(row, UDim2.fromScale(0.32, 0.7), UDim2.fromScale(0.65, 0.15), text, COLORS.AccentDark)
				if product.productId ~= 0 then
					local productId = product.productId
					button.Activated:Connect(function()
						MarketplaceService:PromptProductPurchase(player, productId)
					end)
				end
			end
		end
	end
end

local function rebuildOvos(state: any)
	clearRows(ovosList)
	for _, egg in ipairs(Config.Eggs) do
		local row = makeRow(ovosList, 78)
		if egg.spriteId ~= "" then
			local icon = Instance.new("ImageLabel")
			icon.Size = UDim2.fromOffset(52, 52)
			icon.Position = UDim2.new(0, 10, 0.5, 0)
			icon.AnchorPoint = Vector2.new(0, 0.5)
			icon.BackgroundTransparency = 1
			icon.ScaleType = Enum.ScaleType.Fit
			icon.Image = egg.spriteId
			icon.ZIndex = 7
			icon.Parent = row
		else
			local swatch = makeFrame(row, UDim2.fromOffset(48, 48), UDim2.new(0, 10, 0.5, -24), egg.color)
			swatch.ZIndex = 7
			corner(swatch, 24)
		end
		rowLabel(row, UDim2.fromScale(0.5, 0.36), UDim2.new(0, 68, 0.08, 0), egg.name, 16, COLORS.Text)
		local chanceParts = {}
		for _, entry in ipairs(Config.eggChances(egg.biome)) do
			table.insert(chanceParts, entry.creature.name .. " " .. string.format("%.0f%%", entry.chance * 100))
		end
		local chancesLbl = rowLabel(row, UDim2.fromScale(0.52, 0.48), UDim2.new(0, 68, 0.46, 0),
			table.concat(chanceParts, " • "), 12, COLORS.Muted)
		chancesLbl.TextWrapped = true
		local canAfford = state.gems >= egg.gemCost
		local openBtn = rowButton(row, UDim2.fromScale(0.26, 0.64), UDim2.fromScale(0.71, 0.18),
			egg.gemCost .. " gemas", if canAfford then MODAL_COLORS.Ovos else COLORS.Panel)
		ensureMinTouchTarget(openBtn, 44, 44)
		if canAfford then
			local eggId = egg.id
			openBtn.Activated:Connect(function()
				Remotes.Action:FireServer("openEgg", eggId)
			end)
		end
	end
end

local function rebuildDaily(state: any)
	clearRows(dailyGrid)
	local daily = state.daily
	dailyInfo.Text = if daily.canClaim
		then "Resgate de hoje disponível! Sequência atual: " .. daily.streak .. " dia(s)."
		else "Já resgatado hoje. Volte amanhã! Sequência: " .. daily.streak .. " dia(s)."
	dailyClaimBtn.Text = if daily.canClaim then "RESGATAR DIA " .. daily.nextIndex else "RESGATADO HOJE"
	dailyClaimBtn.BackgroundColor3 = if daily.canClaim then COLORS.AccentDark else COLORS.Panel
	for i, reward in ipairs(Config.DailyRewards) do
		local card = makeFrame(dailyGrid, UDim2.fromScale(0.23, 0.46), UDim2.fromScale(0, 0), COLORS.PanelLight)
		card.LayoutOrder = i
		card.ZIndex = 6
		local status: string
		local color = COLORS.Muted
		if daily.claimedToday and i <= daily.nextIndex then
			status = "Resgatado"
			color = COLORS.Accent
		elseif daily.canClaim and i < daily.nextIndex then
			status = "Resgatado"
			color = COLORS.Accent
		elseif daily.canClaim and i == daily.nextIndex then
			status = "HOJE"
			color = COLORS.Coins
			card.BackgroundColor3 = COLORS.AccentDark
		else
			status = "Bloqueado"
		end
		local dayLabel = makeLabel(card, UDim2.fromScale(0.92, 0.28), UDim2.fromScale(0.04, 0.04), "Dia " .. i, 16, color)
		dayLabel.ZIndex = 7
		local rewardLabel = makeLabel(card, UDim2.fromScale(0.92, 0.44), UDim2.fromScale(0.04, 0.32),
			formatNumber(reward.coins) .. " moedas" .. (if reward.gems > 0 then "\n" .. reward.gems .. " gemas" else ""), 14)
		rewardLabel.ZIndex = 7
		rewardLabel.TextWrapped = true
		local statusLabel = makeLabel(card, UDim2.fromScale(0.92, 0.22), UDim2.fromScale(0.04, 0.76), status, 13, color)
		statusLabel.ZIndex = 7
	end
end

local function rebuildQuests(state: any)
	clearRows(questList)
	for _, quest in ipairs(state.quests) do
		local row = makeRow(questList, 68)
		rowLabel(row, UDim2.fromScale(0.6, 0.42), UDim2.fromScale(0.03, 0.05), quest.text, 16)
		local progress = math.min(quest.progress, quest.target)
		local barBg = makeFrame(row, UDim2.fromScale(0.6, 0.3), UDim2.fromScale(0.03, 0.55), COLORS.Panel)
		barBg.ZIndex = 7
		local bar = makeFrame(barBg, UDim2.fromScale(progress / math.max(1, quest.target), 1), UDim2.fromScale(0, 0), COLORS.Accent)
		bar.ZIndex = 8
		local progressLabel = makeLabel(barBg, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0),
			progress .. "/" .. quest.target, 12)
		progressLabel.TextXAlignment = Enum.TextXAlignment.Center
		progressLabel.ZIndex = 9
		local done = progress >= quest.target
		local text = if quest.claimed then "RESGATADO" elseif done then "RESGATAR (+" .. quest.rewardGems .. ")" else "+" .. quest.rewardGems .. " gemas"
		local button = rowButton(row, UDim2.fromScale(0.32, 0.7), UDim2.fromScale(0.65, 0.15), text,
			if quest.claimed then COLORS.Panel elseif done then COLORS.AccentDark else COLORS.PanelLight)
		if done and not quest.claimed then
			local questId = quest.id
			button.Activated:Connect(function()
				Remotes.Action:FireServer("claimQuest", questId)
			end)
		end
	end
end

local function rebuildDex(state: any)
	clearRows(dexList)
	local owned = 0
	for i, creature in ipairs(Config.Creatures) do
		local level = state.creatures[creature.id]
		if level then
			owned += 1
		end
		local card = makeFrame(dexList, UDim2.fromScale(0.23, 0), UDim2.fromScale(0, 0), COLORS.PanelLight)
		card.LayoutOrder = i
		card.ZIndex = 6
		if creature.spriteId ~= "" then
			local image = Instance.new("ImageLabel")
			image.Size = UDim2.fromScale(0.8, 0.55)
			image.Position = UDim2.fromScale(0.1, 0.04)
			image.BackgroundTransparency = 1
			image.ScaleType = Enum.ScaleType.Fit
			image.Image = creature.spriteId
			-- silhueta: sprite todo preto até capturar
			image.ImageColor3 = if level then Color3.new(1, 1, 1) else Color3.new(0, 0, 0)
			image.ZIndex = 7
			image.Parent = card
		else
			local block = makeFrame(card, UDim2.fromScale(0.8, 0.55), UDim2.fromScale(0.1, 0.04),
				if level then creature.color else Color3.fromRGB(20, 24, 22))
			block.ZIndex = 7
			local initial = makeLabel(block, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0),
				if level then string.sub(creature.name, 1, 1) else "?", 36,
				if level then COLORS.Background else COLORS.Muted)
			initial.TextXAlignment = Enum.TextXAlignment.Center
			initial.TextYAlignment = Enum.TextYAlignment.Center
			initial.ZIndex = 8
		end
		local nameLabel = makeLabel(card, UDim2.fromScale(0.92, 0.24), UDim2.fromScale(0.04, 0.62),
			if level then creature.name .. " Nv." .. level else "???", 14,
			if level then RARITY_COLORS[creature.rarity] else COLORS.Muted)
		nameLabel.ZIndex = 7
		nameLabel.TextXAlignment = Enum.TextXAlignment.Center
		local metaLabel = makeLabel(card, UDim2.fromScale(0.92, 0.16), UDim2.fromScale(0.04, 0.84),
			if level then creature.rarity else "não capturada", 12, COLORS.Muted)
		metaLabel.ZIndex = 7
		metaLabel.TextXAlignment = Enum.TextXAlignment.Center
	end
	dexInfo.Text = "Capturadas: " .. owned .. "/" .. #Config.Creatures
end

rebuildRanking = function(state: any)
	clearRows(rankingList)
	local board = state.leaderboard
	if not board or board.kind ~= rankingKind then
		local row = makeRow(rankingList, 56)
		rowLabel(row, UDim2.fromScale(0.94, 1), UDim2.fromScale(0.03, 0), "Carregando ranking...", 15, COLORS.Muted)
		return
	end
	if board.error then
		local row = makeRow(rankingList, 56)
		rowLabel(row, UDim2.fromScale(0.94, 1), UDim2.fromScale(0.03, 0), board.error, 15, COLORS.Muted)
		return
	end
	if #board.entries == 0 then
		local row = makeRow(rankingList, 56)
		rowLabel(row, UDim2.fromScale(0.94, 1), UDim2.fromScale(0.03, 0), "Ninguém no ranking ainda. Seja o primeiro!", 15, COLORS.Muted)
		return
	end
	for i, entry in ipairs(board.entries) do
		local row = makeRow(rankingList, 48)
		if entry.isSelf then
			row.BackgroundColor3 = COLORS.AccentDark
		end
		rowLabel(row, UDim2.fromScale(0.12, 1), UDim2.fromScale(0.03, 0), "#" .. i, 17, COLORS.Coins)
		rowLabel(row, UDim2.fromScale(0.55, 1), UDim2.fromScale(0.16, 0), entry.name, 16)
		rowLabel(row, UDim2.fromScale(0.25, 1), UDim2.fromScale(0.72, 0), formatNumber(entry.value), 16, COLORS.Accent)
	end
end

local function rebuildConfig(state: any)
	clearRows(configList)
	local settings = state.settings
	local rows = {
		{ key = "music", label = "Música", value = settings.music },
		{ key = "sfx", label = "Efeitos sonoros", value = settings.sfx },
		{ key = "reduceMotion", label = "Reduzir movimento", value = settings.reduceMotion },
	}
	for _, entry in ipairs(rows) do
		local row = makeRow(configList, 56)
		rowLabel(row, UDim2.fromScale(0.6, 1), UDim2.fromScale(0.03, 0), entry.label, 16)
		local button = rowButton(row, UDim2.fromScale(0.32, 0.7), UDim2.fromScale(0.65, 0.15),
			if entry.value then "LIGADO" else "DESLIGADO",
			if entry.value then COLORS.AccentDark else COLORS.Panel)
		local key = entry.key
		local newValue = not entry.value
		button.Activated:Connect(function()
			Remotes.Action:FireServer("setSetting", { key = key, value = newValue })
		end)
	end
	local row = makeRow(configList, 56)
	rowLabel(row, UDim2.fromScale(0.6, 1), UDim2.fromScale(0.03, 0), "Qualidade", 16)
	local qualityBtn = rowButton(row, UDim2.fromScale(0.32, 0.7), UDim2.fromScale(0.65, 0.15),
		string.upper(settings.quality), COLORS.PanelLight)
	local nextQuality = if settings.quality == "alta" then "baixa" else "alta"
	qualityBtn.Activated:Connect(function()
		Remotes.Action:FireServer("setSetting", { key = "quality", value = nextQuality })
	end)
end

-- Renderização do estado --------------------------------------------------------
local lastEventSeq = -1
local lastDamageSeq = -1
local lastEggSeq = 0
local lastLevel = -1
local lastOwnedCount = -1
local lastIsBoss = false
local lastMessage = ""
local lastListSignature = ""

local function render(state: any)
	lastState = state
	currentSettings = state.settings or currentSettings
	if musicSound then
		if currentSettings.music and not musicSound.IsPlaying then
			musicSound:Play()
		elseif not currentSettings.music and musicSound.IsPlaying then
			musicSound:Stop()
		end
	end

	coinsLabel.Text = "Moedas: " .. formatNumber(state.coins)
	gemsLabel.Text = "Gemas: " .. formatNumber(state.gems)
	levelLabel.Text = "Nível " .. state.level
	xpBar.Size = UDim2.fromScale(math.clamp(state.xp / math.max(1, state.xpNext), 0, 1), 1)
	xpLabel.Text = "XP " .. formatNumber(state.xp) .. "/" .. formatNumber(state.xpNext)
	vipLabel.Text = if state.passes and state.passes.vip then "★ VIP" else ""
	boostLabel.Text = if state.boostSecondsLeft > 0
		then "Boost 2x dano: " .. Format.duration(state.boostSecondsLeft)
		else ""

	clickLabel.Text = "Dano/clique: " .. formatNumber(state.clickDamage)
	dpsLabel.Text = "DPS das criaturas: " .. formatNumber(state.dps)
	critLabel.Text = "Crítico: " .. math.floor(state.critChance * 100) .. "% (x" .. Config.Balance.CritMultiplier .. ")"
	local ownedCount = 0
	for _ in pairs(state.creatures) do
		ownedCount += 1
	end
	slotsLabel.Text = "Slots de DPS: " .. math.min(ownedCount, state.slots) .. "/" .. state.slots
	rebirthLabel.Text = "Rebirths: " .. state.rebirths .. " (x" .. string.format("%.1f", state.rebirthMult) .. ")"

	upgradeClickBtn.Text = "Dano de clique Nv." .. state.clickLevel .. "\n" .. formatNumber(state.clickCost) .. " moedas"
	upgradeCritBtn.Text = "Crítico Nv." .. state.critLevel .. "\n" .. formatNumber(state.critCost) .. " moedas"

	local creature = Config.getCreature(state.enemyId)
	local biome = Config.BiomeById[state.biomeId]
	if biome and biome.backgroundId and biome.backgroundId ~= "" then
		biomeBg.Image = biome.backgroundId
		biomeBg.Visible = true
	else
		biomeBg.Visible = false
	end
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

	-- Badges de notificação
	sideBadges["Diária"].Visible = state.daily.canClaim
	local claimableQuests = 0
	for _, quest in ipairs(state.quests) do
		if not quest.claimed and quest.progress >= quest.target then
			claimableQuests += 1
		end
	end
	sideBadges.Quests.Visible = claimableQuests > 0
	sideBadges.Quests.Text = tostring(claimableQuests)

	-- Tutorial de primeiro minuto (servidor controla persistência via tutorialDone)
	if state.tutorialDone == false and not tutorialDismissed then
		tutorialPanel.Visible = true
	else
		tutorialPanel.Visible = false
	end

	-- Modal de ganhos offline (servidor já creditou; botão só confirma leitura)
	if state.offlineCoins > 0 and state.offlineCoins ~= offlineAckedCoins then
		offlineInfo.Text = "Suas criaturas caçaram enquanto você estava fora ("
			.. Format.duration(state.offlineSeconds) .. ").\n\n+"
			.. formatNumber(state.offlineCoins) .. " moedas já creditadas!"
		offlinePanel.Visible = true
	end

	if lastLevel ~= -1 and state.level > lastLevel then
		playSfx(levelUpSound)
	end
	lastLevel = state.level
	if lastOwnedCount ~= -1 and ownedCount > lastOwnedCount then
		playSfx(captureSound)
	end
	lastOwnedCount = ownedCount
	if state.isBoss and not lastIsBoss then
		playSfx(bossSound)
	end
	lastIsBoss = state.isBoss

	if state.message ~= lastMessage then
		lastMessage = state.message
		messageLabel.Text = state.message
	end
	if state.damageSeq ~= nil then
		if state.damageSeq ~= lastDamageSeq then
			if lastDamageSeq ~= -1 and state.lastDamage > 0 then
				if state.lastCrit then
					playSfx(critSound)
				end
				showFloatingDamage(state.lastDamage, state.lastCrit)
			end
			lastDamageSeq = state.damageSeq
		end
	elseif state.eventSeq ~= lastEventSeq then
		if lastEventSeq ~= -1 and state.lastDamage > 0 then
			if state.lastCrit then
				playSfx(critSound)
			end
			showFloatingDamage(state.lastDamage, state.lastCrit)
		end
	end
	lastEventSeq = state.eventSeq

	if state.eggResult and state.eggResult.seq ~= lastEggSeq then
		lastEggSeq = state.eggResult.seq
		local rolled = Config.CreatureById[state.eggResult.creatureId]
		if rolled then
			if state.eggResult.isDuplicate then
				ovosResultLabel.Text = "Você tirou " .. rolled.name .. " (" .. rolled.rarity .. ") — repetida: +" .. state.eggResult.gemsRefunded .. " gemas!"
			else
				ovosResultLabel.Text = "NOVO! Você conseguiu " .. rolled.name .. " (" .. rolled.rarity .. ")!"
			end
		end
	end

	-- Só reconstrói as listas quando algo relevante muda (não a cada tick,
	-- para não cancelar cliques nos botões dos modais).
	local signatureParts = {
		tostring(state.level), tostring(state.gems), state.biomeId, tostring(state.rebirthMult), tostring(state.damageMult),
		tostring(state.daily.canClaim), tostring(state.daily.streak), tostring(state.daily.nextIndex),
		shopTab, rankingKind,
		tostring(state.settings.music), tostring(state.settings.sfx),
		tostring(state.settings.reduceMotion), state.settings.quality,
	}
	for creatureId, level in pairs(state.creatures) do
		table.insert(signatureParts, creatureId .. ":" .. level)
	end
	for _, quest in ipairs(state.quests) do
		table.insert(signatureParts, quest.id .. ":" .. quest.progress .. ":" .. tostring(quest.claimed))
	end
	if state.passes then
		for passId, owned in pairs(state.passes) do
			table.insert(signatureParts, "pass:" .. passId .. ":" .. tostring(owned))
		end
	end
	if state.leaderboard then
		table.insert(signatureParts, "board:" .. tostring(state.leaderboard.kind)
			.. ":" .. tostring(#state.leaderboard.entries)
			.. ":" .. tostring(state.leaderboard.error))
		for _, entry in ipairs(state.leaderboard.entries) do
			table.insert(signatureParts, entry.name .. "=" .. tostring(entry.value))
		end
	end
	table.sort(signatureParts)
	local signature = table.concat(signatureParts, "|")
	if signature ~= lastListSignature then
		lastListSignature = signature
		rebuildCreatures(state)
		rebuildBiomes(state)
		rebuildShop(state)
		rebuildOvos(state)
		rebuildDaily(state)
		rebuildQuests(state)
		rebuildDex(state)
		rebuildRanking(state)
		rebuildConfig(state)
	end
end

Remotes.StateUpdate.OnClientEvent:Connect(render)
Remotes.Action:FireServer("requestState")
