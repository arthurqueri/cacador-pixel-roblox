# Modais, loja e gamepasses — pesquisa aplicada ao Caçador Pixel

Pesquisa feita em 2026-12-27 sobre jogos idle/simulator/pet do Roblox. Fontes no fim.

## Os 5 modais canônicos do gênero

Os simulators de maior receita convergem para cinco menus: **Shop, Codes, Rebirth, Settings e Daily Rewards**, cada um com cor de cabeçalho própria (loja magenta/vermelho, códigos ciano, rebirth roxo, configurações prata, recompensa diária verde-lima) e dimensões proporcionais fixas desenhadas em 1280×720 e escaladas. Kits de UI do gênero expandem para 11–15 menus: Shop, Daily Rewards, Season Pass, Rebirth, Index (coleção), Upgrades, Lucky Spin, Codes, Settings, Leaderboard, Eggs, Pets, Quests, Trade.

### Estrutura de cada modal (padrão observado)
- Janela central com cabeçalho colorido em gradiente, título grande com contorno, botão X vermelho no canto.
- Corpo escuro/claro com cards em grade rolável; cada card: ícone grande, nome, efeito em 1 linha, botão de preço.
- Abas no topo do corpo quando há categorias (ex.: loja com Featured / Passes / Cash).
- Botões 3D com brilho, tags NEW/HOT/SALE/VIP, badge de notificação (bolinha vermelha) nos botões do HUD quando há recompensa pronta.
- Popups de recompensa/erro/sucesso sobre o HUD, sem bloquear o jogo.

## HUD (padrão)
- Topo: barras de moeda (moedas + gemas) com ícone e botão "+" que abre a loja; badge de nível + barra de XP.
- Laterais: 4–6 botões redondos grandes (Loja, Criaturas, Rebirth, Diária, Códigos, Config) — alvos de toque ≥44px, mobile-first.
- Timers de boost ativos visíveis; rastreador de quest expansível; dock de navegação inferior em alguns.
- Números formatados com sufixos K/M/B/T/Qa... (3 dígitos significativos).

## Loja — o que vende
Separar **loja de upgrades (moeda do jogo)** da **loja Robux**. A Robux tem 2 prateleiras:
1. **Passes** (gamepasses, compra única permanente): cards em lista rolável, efeito em 1 linha, botão com preço em Robux.
2. **Cash/Produtos** (developer products, repetíveis): pacotes de moeda/gemas e boosters temporários (ex.: 1h/6h/12h/24h de renda).

Destaques que vendem: um item "melhor valor" destacado, starter pack limitado com timer, crate exclusiva, botão da loja onde o polegar descansa no celular, mostrar o efeito (não só o nome).

## Gamepasses clássicos e faixas de preço (Robux)
Observados em jogos reais e guias do gênero (2026):
| Pass | Faixa típica | Observação |
|---|---|---|
| Auto Click / Auto Tap | 49–149 | Compra de conforto mobile; dos mais vendidos |
| 2x Moedas | 199–399 | O pass que mais vende em idle; remove grind |
| 2x Dano/Poder | 199–349 | Par do 2x moedas |
| 2x Sorte (ovo/captura) | 249–349 | Para o segmento colecionador |
| +Slots de pet/criatura | 249–999 | Escala de poder para engajados |
| Fast Hatch / abrir vários | 149 | Conveniência |
| Rebirth rápido / 2x Rebirth | 249–349 | Vendido no momento da frustração |
| VIP (tag + 1.5x + extras) | 249–729 | Status + poder; tag no chat é marketing grátis |
| 2x XP / 2x Gemas | 349 | Secundários |

Regras: preços baixos vencem por volume; ter item de impulso (25–99) e âncora premium; Roblox fica com 30%. Passes com ID 0 ficam ocultos da loja (jogo jogável antes de monetizar).

## Developer products típicos
- Pacotes de gemas/moedas: entrada ~49–99, âncora "melhor valor" ~499, topo ~799+.
- Boosters temporários baratos (19–179) por duração.
- ProcessReceipt idempotente (salvar antes de confirmar; nunca cobrar 2x nem perder venda).

## Retenção (o que faz voltar)
1. **Offline earnings** — teto 8h, 50% da taxa, tela "Bem-vindo de volta" com valor e tempo fora. Relógio do servidor, nunca do cliente.
2. **Daily rewards** — calendário 7 dias, grade 3×2 + dia 7 em destaque (rainbow), estados claim/claimed/locked, streak.
3. **Codes** — caixa de resgate; códigos divulgados fora do jogo trazem jogador de volta.
4. **Quests diárias/semanais** — abas, barras de progresso, botão claim, baú bônus por completar todas.
5. **Leaderboard global** (OrderedDataStore) e **Index/dex** com silhuetas bloqueadas + recompensa por completar.
6. **Updates semanais** — algoritmo de descoberta premia jogo atualizado com sessão crescente.
7. Primeiros 30–60s legíveis e thumbnail/ícone fortes (CTR) matam ou salvam clone.

## Aplicação ao Caçador Pixel (proposta)
Modais a implementar nesta ordem:
1. **Loja** (abas: Passes / Gemas / Boosts) — passes: Auto-Clique 99, 2x Moedas 199, 2x Dano 199, Sorte de Captura 249, +Slots de Criatura 299, VIP Caçador 399 (tag + 1.5x moedas + cor no chat). Produtos: pacotes de gemas 49/199/499, boost 2x dano 15min.
2. **Daily Rewards** 7 dias (moedas → gemas → criatura rara no dia 7).
3. **Codes** (input + resgatar; tabela no servidor).
4. **Index/Dex** das criaturas com silhueta e raridade.
5. **Quests** diárias/semanais.
6. **Settings** (música/SFX, qualidade, reduzir movimento).
7. **Leaderboard** (fase máxima / rebirths).
8. **Offline earnings** + tela de boas-vindas (P0 de retenção).
9. Rebirth já existe — evoluir para modal roxo com barra de progresso, o que perde/ganha/precisa, botão skip pago opcional.

Convenções visuais: cabeçalho colorido por modal, cards com efeito em 1 linha, badge de notificação, números K/M/B, alvos ≥44px.

## Fontes
- https://github.com/AveniumProject/Check-UI-Clean-Roblox (5 modais canônicos, dimensões/cores)
- https://opsrealmstudios.itch.io/simulator-ui-kit (15 menus; estrutura eggs/pets/quests)
- https://polyspawn.de/guides/roblox-simulator-ui-guide (HUD, rebirth, loja)
- https://github.com/dlinacre/slime-factory-tycoon/blob/HEAD/STRATEGY.md (monetização idle, preços, retenção)
- https://forgeblox.app/guides/how-to-make-a-roblox-idle-game-with-ai (offline earnings, formato de números)
- https://runafarm.wiki/management/run-a-farm-gamepasses (abas PASSES/CASH, boosters por duração)
- https://climbtheleaderboards.wiki/guides/free-to-play/ (preços reais de passes 99–349)
- https://www.obbydesk.com/games/bubble-gum-simulator/passes (preços Bubble Gum Simulator)
- https://robloxgamepasspriceguide.pages.dev/ (faixas por gênero, taxa 30%)
