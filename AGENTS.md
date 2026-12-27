# AGENTS.md — Caçador Pixel: Lendas Selvagens

Contexto para agentes de código (Antigravity/Gemini, Muse, etc.). Leia este
arquivo inteiro antes de qualquer alteração. Docs complementares em `docs/`:
`ANTIGRAVITY.md` (workflow + prompts prontos), `BACKLOG.md` (roadmap com
critérios de aceite), `ASSETS.md` (manifest de sprites), `BALANCE.md`
(tabelas de balanceamento).

## O jogo

Roblox **100% HUD, sem mapa** (idle/clicker): o jogador clica na criatura
pixel no centro da tela para caçar, ganha moedas/XP, tem chance de capturar a
criatura derrotada (capturadas causam DPS automático), evolui a coleção,
viaja por 5 biomas, enfrenta boss a cada 10 fases (30s ou ele foge e o
jogador volta 1 fase) e faz rebirth no nível 15 (+50% de dano permanente por
rebirth, mantém as criaturas). Tema, nomes e criaturas são **originais**.

Loop: clicar → dano (crítico x5) + DPS passivo → criatura morre → moedas/XP/
captura → próxima fase (HP +18%/fase) → upgrades/evolução → biomas novos por
nível → rebirth.

## Arquitetura (não quebre)

**Servidor autoritativo.** O cliente só envia intenções; TODA a regra
(dano, crítico, recompensa, captura, custo, cooldown) é calculada e validada
no servidor, que devolve um snapshot completo do estado.

RemoteEvents (criados pelo servidor em `ReplicatedStorage/MonsterHunterRemotes`,
definidos só em `src/shared/Remotes.luau`):

| Remote | Direção | Payload |
|---|---|---|
| `Attack` | cliente → servidor | sem argumentos ("cliquei") |
| `Action` | cliente → servidor | `(acao: string, arg: any?)` — `upgradeClick`, `upgradeCrit`, `evolve` (arg=creatureId), `setBiome` (arg=biomeId), `rebirth`, `requestState` |
| `StateUpdate` | servidor → cliente | snapshot completo (ver `snapshot()` em Main.server.luau) |

Snapshot atual: `coins, gems, level, xp, xpNext, phase, biomeId, rebirths,
rebirthMult, clickDamage, clickLevel, clickCost, critChance, critLevel,
critCost, dps, creatures, enemyId, enemyHp, enemyMaxHp, isBoss,
bossSecondsLeft, eventSeq, lastDamage, lastCrit, message`.
`eventSeq` incrementa a cada mensagem/evento para o cliente animar dano
flutuante sem duplicar. Se adicionar campo ao snapshot, adicione nos dois
lados (servidor monta, cliente lê em `render(state)`).

## Mapa de arquivos

```
default.project.json          # projeto Rojo (name: monster-hunter-pixel)
src/
├── shared/                   # -> ReplicatedStorage.Shared
│   ├── Config.luau           # TODOS os dados: Balance, Upgrades, Biomes (5),
│   │                         #   Creatures (12), RarityWeight, helpers
│   │                         #   (xpForNextLevel, upgradeCost, creatureDps)
│   └── Remotes.luau          # definição única dos RemoteEvents
├── server/                   # -> ServerScriptService
│   ├── Main.server.luau      # sessões, combate, captura, boss, upgrades,
│   │                         #   biomas, rebirth, tick DPS 1s, snapshot
│   └── PlayerData.luau       # DataStore "MonsterHunterPixel_v1", sanitize,
│                             #   autosave 60s, BindToClose, fallback em memória
└── client/                   # -> StarterPlayer.StarterPlayerScripts
    └── Main.client.luau      # HUD inteiro por código (ScreenGui), render(state),
                              #   dano flutuante, abas Criaturas/Biomas/Rebirth
docs/                         # ANTIGRAVITY, BACKLOG, ASSETS, BALANCE
assets/                       # sprites/ backgrounds/ icons/ (fonte PNG; ver assets/README.md)
```

SaveData (PlayerData): `coins, gems, level, xp, clickLevel, critLevel, phase,
biomeId, rebirths, creatures: { [creatureId]: nivel }`.
**Campo novo no save = adicionar em `defaultData()`** — o `sanitize()` já
preenche campos faltantes em saves antigos automaticamente (compara tipo).
Nunca renomear campo existente sem migração: quebra o save dos jogadores.

## Regras inegociáveis

1. **Nunca confiar no cliente.** Nenhum valor (dano, moeda, custo, tempo)
   vindo de RemoteEvent é usado sem validação no servidor. Ação nova =
   validar tipo do `arg`, saldo, nível e estado no servidor antes de aplicar.
   Manter cooldown de clique (0,12s) e qualquer rate-limit de ação.
2. **Sem IP de terceiros.** Criaturas, nomes, arte e textos originais. Nada
   de Pokémon/anime/franquia existente, nem "inspirado em" com nome trocado.
3. **HUD 100% por código.** Não criar mapa, não depender de objetos no
   Workspace, não montar GUI manualmente no Studio. Tudo nasce em
   `Main.client.luau`. Responsivo: `Scale`/`AnchorPoint`, funciona em
   celular e PC.
4. **Placeholder de sprite nunca quebra.** `spriteId = ""` na Config = bloco
   colorido com a inicial. Qualquer arte nova entra só via `spriteId`
   (`rbxassetid://...`); o jogo tem que rodar sem nenhum decal.
5. **Balanceamento só na Config.** Nenhum número mágico de gameplay fora de
   `Config.luau` (HP, custo, chance, multiplicador). Ver `docs/BALANCE.md`.
6. **DataStore sempre com pcall + fallback.** Studio sem API access tem que
   continuar jogável em memória. Nunca apagar/renomear a chave
   `MonsterHunterPixel_v1` sem plano de migração.
7. **Mudança mínima.** Não refatorar o que não foi pedido; não renomear
   RemoteEvents/ações/campos do snapshot sem atualizar os dois lados e este
   arquivo.

## Convenções Luau

- `--!strict` no topo de todo arquivo; tipos exportados onde faz sentido
  (`export type SaveData`).
- Tabs para indentação (padrão do projeto), comentários e textos de UI em
  **português (Brasil)**; identificadores de código em inglês (`clickDamage`,
  `spawnEnemy`), ids de dados em minúsculas sem acento (`folhito`,
  `raizancestral`, `floresta`).
- `local` sempre; serviços via `game:GetService(...)` no topo; `WaitForChild`
  para o que o Rojo sincroniza (`Shared`, `Config`, `Remotes`, `PlayerData`).
- Helpers de UI do cliente: reusar `makeFrame/makeLabel/makeButton/corner/
  formatNumber` em vez de criar Instance na mão repetido.
- Números exibidos ao jogador passam por `formatNumber` (1.2K, 3.4M...).
- Aleatoriedade no servidor com `Random.new()` (já existe `rng` no Main).

## Como testar

- **Rojo (recomendado):** `rojo serve` na raiz + plugin do Rojo no Studio
  num lugar vazio → Connect → Play. Mudou arquivo → salva → sincroniza
  sozinho; aperte Stop/Play para recarregar script de servidor.
- **Manual:** tabela de onde colar cada script está no `README.md` (Opção B).
- **Save no Studio:** publicar 1x + Game Settings > Security > *Enable Studio
  Access to API Services*. Sem isso, fallback em memória (esperado, não é bug).
- **Teste mínimo após qualquer mudança:** Play → clicar ataca e HP desce →
  matar dá moedas/XP → upgrade desconta e aplica → aba Criaturas/Biomas/
  Rebirth abre → boss na fase 10 com timer → parar e dar Play de novo mantém
  progresso (se API ativa). Console (View > Output) sem erro vermelho.
- Não há testes automatizados nem CI; a verificação é manual no Studio.
  Se o agente não tem Studio, deve dizer isso e entregar checklist de teste.

## Checklist antes de commit

- [ ] Servidor valida tudo que o cliente pede (regra 1)?
- [ ] Nenhum número de balanceamento fora da Config?
- [ ] Campo novo de save entrou em `defaultData()`? Snapshot mudou nos 2 lados?
- [ ] Remote/ação nova documentada aqui e em `Remotes.luau`?
- [ ] Jogo roda com todos os `spriteId = ""`?
- [ ] Textos novos em PT-BR, sem IP de terceiros?
- [ ] Testado no Studio (ou checklist entregue, se sem Studio)?
- [ ] `docs/BACKLOG.md` atualizado (item marcado/movido)?
