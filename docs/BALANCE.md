# Balanceamento atual (extraído de `src/shared/Config.luau`)

Fonte da verdade é a Config — esta tabela é foto dela. Mudou número lá,
atualize aqui. Fórmulas:

- HP do inimigo = `hpBase × biome.hpMult × 1.18^(fase-1)` (boss: ×6)
- Recompensa = `rewardCoins/Xp × biome.rewardMult × 1.15^(fase-1)` (boss: ×6)
- Custo de upgrade = `BaseCost × Growth^nívelAtual`
- XP p/ próximo nível = `floor(75 × nível^1.65)`
- DPS da criatura = `dpsBase × (1 + 0.35×(nível-1))`, tudo × multiplicador
  de rebirth `1 + 0.5×rebirths` (clique e DPS)

## Geral (`Config.Balance`)

| Parâmetro | Valor | Observação |
|---|---|---|
| Dano base de clique | 1 | +1 por nível de upgrade |
| Crítico | 10% base, x5 | +1%/nível, máx. nível 40 (teto efetivo 50%; cap duro 90% no servidor) |
| Cooldown de clique | 0,12s | anti-exploit (≈8,3 cliques/s máx.) |
| Tick de DPS | 1s | snapshot reenviado a cada tick |
| Boss | a cada 10 fases, HP x6, recompensa x6, 30s | fugiu = volta 1 fase |
| Crescimento/fase | HP +18%, recompensa +15% | HP cresce mais rápido: parede natural |
| Rebirth | nível 15, +50%/rebirth | mantém criaturas; reseta moedas/nível/fase/upgrades |
| Captura repetida | +3 gemas | |
| Level up | +1 gema | |
| Autosave | 60s | |

## Upgrades (`Config.Upgrades`) — custo por nível atual

| Upgrade | Efeito | Custos (nível 0→10) |
|---|---|---|
| ClickDamage (base 25, x1.55) | +1 dano/clique | 25, 38, 60, 93, 144, 223, 346, 537, 832, 1290, 2001 |
| CritChance (base 150, x2.1) | +1% crítico | 150, 315, 661, 1389, 2917, 6126, 12864, 27016, 56734, 119142, 250198 |
| Evolve (base 60, x1.7) | +35% DPS da criatura | 60, 102, 173, 294, 501, 851, 1448, 2462, 4185, 7115, 12095 |

## Biomas (`Config.Biomes`)

| Bioma | Nível p/ entrar | hpMult | rewardMult |
|---|---|---|---|
| Floresta Esmeralda | 1 | 1 | 1 |
| Dunas de Vidro | 5 | 4 | 4 |
| Tundra Silenciosa | 10 | 14 | 13 |
| Coração de Cinzas | 16 | 45 | 42 |
| Abismo Violeta | 24 | 140 | 130 |

## Criaturas (`Config.Creatures`)

Pesos de aparição por raridade: comum 60, raro 28, épico 10, lendário 2.
Captura de boss = chance dobrada.

| Criatura | Bioma | Raridade | HP base | Moedas | XP | DPS base | Captura |
|---|---|---|---|---|---|---|---|
| Folhito | Floresta | comum | 12 | 6 | 4 | 1 | 35% |
| Cogumeloide | Floresta | comum | 20 | 9 | 6 | 2 | 30% |
| Raiz Ancestral | Floresta | raro | 55 | 28 | 16 | 6 | 18% |
| Escorpiolume | Deserto | comum | 30 | 16 | 9 | 4 | 32% |
| Miragex | Deserto | raro | 80 | 45 | 24 | 11 | 16% |
| Floco Vivo | Gelo | comum | 45 | 26 | 14 | 8 | 30% |
| Lobo Geleira | Gelo | raro | 130 | 75 | 40 | 20 | 15% |
| Aurorix | Gelo | épico | 320 | 200 | 95 | 48 | 8% |
| Brasinha | Vulcão | comum | 70 | 42 | 22 | 15 | 28% |
| Magmatouro | Vulcão | épico | 520 | 340 | 150 | 85 | 7% |
| Sombriolho | Abismo | raro | 240 | 150 | 80 | 42 | 13% |
| Vazio Eterno | Abismo | lendário | 1500 | 1200 | 500 | 260 | 3% |

Nota: `hpBase` é multiplicado pelo `hpMult` do bioma — ex.: Brasinha na
fase 1 do Vulcão tem 70×45 = 3150 HP. Os números "crus" entre biomas não são
comparáveis direto.

## XP e marcos

XP para sair do nível: 1→50, 5→475, 10→1255, 14→2011, 15→2215, 20→3314,
24→4278. Total acumulado: **nível 15 ≈ 12.748 XP** (rebirth libera),
**nível 24 ≈ 40.649 XP** (Abismo libera).

Multiplicador de fase (sobre hpBase×hpMult / recompensa): fase 5 = HP x1,94 /
rew x1,75; fase 10 = x4,44 / x3,52; fase 20 = x23,2 / x14,2; fase 30 =
x121,5 / x57,6; fase 50 = x3.328 / x942. Como HP cresce 18% e recompensa
15%, cada fase rende relativamente menos — o progresso vem de DPS de
coleção + evolução + rebirth, não de farmar fase alta infinitamente.

## Metas de progressão (alvo de design, validar jogando)

- **Primeira captura:** < 2 min (Folhito 35% ajuda).
- **Deserto (nível 5):** ~10-15 min de primeira sessão.
- **Primeiro boss (fase 10):** vencível na primeira sessão com alguns
  upgrades; se impossível sem farm longo, baixar `BossHpMultiplier` p/ 6.
- **Nível 15 / primeiro rebirth:** ~1,5-3h acumuladas. Rápido demais →
  subir expoente do XP (1.4→1.5) ou baixar rewardXp; lento demais → o
  contrário, ou subir `RebirthBonusPerRebirth`.
- **Abismo (nível 24):** meta de vários dias; Vazio Eterno é troféu (3%).

## Como ajustar sem quebrar

1. Mexa **só na Config**, um parâmetro por vez, e jogue 10 min.
2. Parede cedo demais = HP crescendo rápido: baixe `PhaseHpGrowth`
   (1.18→1.15) antes de mexer em criatura individual.
3. Moeda sobrando/faltando = `rewardCoins`/`rewardMult` vs. custo de
   upgrade: compare "minutos para o próximo upgrade" (meta: 1-3 min no
   começo, 5-10 min no meio).
4. Captura frustrante = suba `captureChance` dos comuns; coleção completa
   rápida demais = baixe épico/lendário.
5. Registre a mudança aqui (data, parâmetro, antes→depois, motivo).

## Simulação dos primeiros 30 minutos (2026-12-27)

Simulação em Python (`4 cliques/s`, comprando sempre o upgrade/evolução de
melhor dano/custo, trocando para o maior bioma liberado):

| Cenário | Nível 5 (Deserto) | Nível 10 (Tundra) | Nível 15 (Rebirth) | Em 30 min |
|---|---|---|---|---|
| **Antes** (`XP 50×lvl^1.4`, `Boss x8`) | ~1,8 min | ~15,3 min | ~20,6 min | Nível 24 (Abismo — fim de jogo!) |
| **Depois** (`XP 75×lvl^1.65`, `Boss x6`) | ~3,2 min | ~19,4 min | ~32,5 min | Nível 14 (Tundra f9, DPS ~208, click Nv.13) |

### Histórico de ajustes
- **2026-12-27** — `BossHpMultiplier`: `8 → 6` (reduz o travamento em boss de fase 10).
- **2026-12-27** — `xpForNextLevel`: `50×lvl^1.4 → 75×lvl^1.65` (evita alcançar o Abismo em 30 min e aproxima o 1º Rebirth de ~32,5 min em sessão ativa).

