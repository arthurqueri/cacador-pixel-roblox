# Prompt para colar no Antigravity

```
Você é o agente de desenvolvimento do jogo Roblox "Caçador Pixel: Lendas Selvagens" (idle/clicker 100% HUD, Luau + Rojo, tema original de caçador de monstros pixel).

PASSO 1 — Clone o repositório:
git clone https://github.com/arthurqueri/cacador-pixel-roblox.git
Entre na pasta cacador-pixel-roblox.

PASSO 2 — Leia nesta ordem antes de qualquer código:
1. AGENTS.md (regras inegociáveis, arquitetura, mapa de arquivos)
2. README.md (como rodar/testar, como ativar loja e DataStore)
3. docs/BACKLOG.md (o que já foi feito e o que falta, com critério de aceite)
4. docs/MODAIS-E-LOJA.md (pesquisa de modais, loja e gamepasses)
5. docs/ASSETS.md e assets/README.md (sprites prontos em assets/, fluxo decal -> ID)
6. docs/BALANCE.md (números atuais)
7. Todo o src/ (Config, Format, Remotes, PlayerData, Main server/client)

PASSO 3 — Estado atual (não refaça o que já existe):
- MVP jogável: clique, crítico, DPS de criaturas capturadas, fases, boss a cada 10, captura/evolução, 5 biomas, rebirth, save DataStore.
- Segunda leva pronta: offline earnings, daily rewards 7 dias, códigos (BEMVINDO/CACADOR2026/PIXEL), loja com abas Passes/Gemas/Boosts (gamepasses e developer products com ProcessReceipt idempotente, IDs zerados = "Em breve"), quests diárias, dex com silhuetas, leaderboard OrderedDataStore, settings persistentes, números K/M/B.
- Assets prontos em assets/: 40 sprites PNG transparente (12 criaturas, evoluções, shiny, ovos, bosses, personagens, props), 18 ícones/itens/efeitos, 5 fundos de bioma. Faltam os IDs de decal na Config.

PASSO 4 — Trabalhe nesta ordem, uma tarefa por vez, commitando ao fim de cada uma com mensagem clara em PT:
1. Revisar o código inteiro procurando bugs de Luau strict e inconsistências client/server; corrigir e listar o que achou.
2. Preparar o jogo para teste real: conferir default.project.json (Rojo), garantir que um lugar vazio do Studio roda com rojo serve, e escrever no README qualquer passo que faltar.
3. Ligar os sprites: deixar a Config pronta para colar os IDs de decal (spriteId por criatura, fundos por bioma, ícones), com fallback placeholder funcionando quando o ID estiver vazio. NÃO invente IDs.
4. Itens restantes do docs/BACKLOG.md em ordem de prioridade (P0 -> P1 -> P2), respeitando o critério de aceite de cada um.
5. Sons: estrutura já existe (Config.Sounds); deixe IDs vazios se não tiver asset válido, nunca invente ID.
6. Balanceamento: rode uma simulação mental/script dos primeiros 30 minutos (moedas, dano, HP por fase, tempo até nível 15 e primeiro rebirth) e ajuste a Config se a progressão travar ou acelerar demais; documente em docs/BALANCE.md.

REGRAS:
- Server-authoritative sempre: cliente só manda intenção; dano, moeda, captura, preço e recompensa são calculados/validados no servidor.
- Nada de IP de terceiros (sem Pokémon, sem anime licenciado); criaturas e nomes são originais.
- UI em PT-BR, HUD 100% por código, responsivo mobile (alvos de toque >= 44px).
- Balanceamento e conteúdo novos vão na Config, não espalhados pelo código.
- Save: qualquer campo novo precisa de sanitize/migração para save antigo não quebrar.
- Não invente IDs de decal, gamepass, produto ou som. ID zerado/vazio deve degradar graciosamente.
- Antes de cada commit: conferir RemoteEvents/ações client<->server, imports e sintaxe; atualizar README/BACKLOG se o comportamento mudar.
- Se algo exigir ação humana (criar gamepass no Creator Dashboard, subir decal, publicar no Roblox), pare, explique exatamente o passo a passo e siga com o resto.

Comece pelo PASSO 1 e 2, me mostre um resumo do que entendeu do projeto e a lista de bugs que achou na revisão, e só depois comece a alterar código.
```
