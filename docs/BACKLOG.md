# Backlog — Caçador Pixel: Lendas Selvagens

Roadmap priorizado em tarefas pequenas. Regras de sempre: ver `AGENTS.md`
(servidor autoritativo, HUD por código, balanceamento na Config, sem IP de
terceiros). Marque `[x]` ao concluir e testar no Studio.

## P0 — deixar o MVP apresentável

- [ ] **P0-1 Sprites das 12 criaturas.** Gerar/subir decals conforme
  `docs/ASSETS.md`, colar IDs em `spriteId` na Config.
  *Aceite:* as 12 aparecem com arte no HUD; apagar um ID volta ao placeholder
  sem erro.
- [ ] **P0-2 Fundos de bioma no HUD.** `backgroundId` por bioma na Config
  (`""` = cor sólida atual), ImageLabel atrás da criatura trocando com o
  bioma. *Aceite:* trocar de bioma troca o fundo; sem ID, visual atual intacto.
- [ ] **P0-3 Ícones de moeda/gema/espada/crítico** no HUD (IDs na Config,
  fallback texto). *Aceite:* topo e botões mostram ícone; sem ID, texto atual.
- [x] **P0-4 Tutorial de primeiro minuto.** Sequência de dicas no HUD para
  jogador novo (clique → capture → evolua → bioma), flag `tutorialDone` no
  save (migração automática para saves antigos), botão "Pular".
  *Aceite:* conta nova vê; conta antiga não revê; pular funciona e persiste.
  *(Implementado; pendente teste no Studio.)*
- [ ] **P0-5 Teste de save real.** Publicar, ativar API no Studio, jogar,
  sair, voltar e conferir progresso; testar save antigo (apagar um campo na
  mão) sem quebrar. *Aceite:* progresso persiste; sanitize preenche faltante.

## P1 — retenção

- [x] **P1-1 Quests diárias.** 3 quests/dia sorteadas de um pool na Config
  (derrotar X, capturar Y, evoluir Z, derrotar boss), progresso contado no
  servidor, recompensa em gemas resgatável no HUD, reset por data UTC,
  campos no save via `defaultData()`. *Aceite:* progresso só sobe com ação
  real no servidor; resgate único; virada do dia reseta; relógio do cliente
  não influencia.
- [x] **P1-2 Ranking global.** OrderedDataStore (fase máxima e/ou rebirths),
  escrita com pcall + throttle (ex.: ao subir de fase/rebirth e no autosave),
  aba Ranking com top 10 + sua posição. *Aceite:* valor gravado vem só do
  servidor; falha do OrderedDataStore não quebra o jogo; lista atualiza sem
  travar o HUD.
- [x] **P1-3 Ganhos offline.** Ao logar, moedas = DPS total × segundos fora
  × fator (ex.: 50%, teto de 8h), calculado no servidor com timestamp salvo
  (`lastSeen`), popup "enquanto você estava fora". *Aceite:* relógio do
  cliente ignorado; teto respeitado; primeiro login não gera ganho.
- [x] **P1-4 Sons (estrutura).** Toggles música/SFX persistidos + IDs na Config (`""` = mudo); falta só colar IDs de áudio reais. Original: Clique/crítico/captura/level up/boss no cliente,
  IDs na Config (`""` = mudo), botão de mudo persistido. *Aceite:* sem
  nenhum ID o jogo roda silencioso sem erro; mudo persiste entre sessões.
- [x] **P1-5 Gacha de criaturas com gemas.** Ovo/cápsula por bioma custando
  gemas (`Config.Eggs`), sorteio de raridade no servidor com `Config.RarityWeight`,
  repetida vira gemas (reusar regra atual), modal **Ovos** com chances vindas da
  Config. *Aceite:* sorteio e desconto só no servidor; sem gemas, nada acontece;
  chances exibidas batem com a Config. *(Implementado; pendente teste no Studio.)*
- [x] **P1-6 Coleção/dex.** Aba mostrando as 12 criaturas (silhueta se não
  capturada), raridade, DPS atual e nível. *Aceite:* reflete o save real;
  não capturada não vaza sprite (placeholder/silhueta).

## P2 — monetização e eventos

- [x] **P2-1 Evento temporário.** Criatura de evento (`Config.Event`) por
  período (datas UTC na Config), aparição rara em qualquer bioma, recompensa
  especial (`rewardMult`). *Aceite:* fora do período ela nunca aparece; datas
  validadas no servidor (`os.time`), não no cliente. *(Estrutura pronta,
  `enabled = false` por padrão até definir datas.)*
- [x] **P2-2 Gamepass 2x moedas.** ID na Config (0 = off), posse verificada
  no servidor com cache, prompt de compra no HUD. *Aceite:* benefício só com
  posse confirmada no servidor; ID 0 esconde o botão.
- [x] **P2-3 Gamepass auto-click / +DPS.** Mesmo padrão do P2-2; auto-click
  roda no servidor respeitando o cooldown (não é clique do cliente).
  *Aceite:* fechar o jogo para o auto-click; sem gamepass, nenhum clique
  automático.
- [x] **P2-4 Developer products (pacote de gemas).** ProcessReceipt no
  servidor com idempotência (PurchaseId salvo), nunca creditar duas vezes.
  *Aceite:* reprocessar o mesmo recibo não duplica gemas; falha no meio não
  perde a compra.
- [ ] **P2-5 Novo bioma + criaturas** (pós-Abismo) e **P2-6 segunda camada
  de rebirth** (prestígio com bônus diferente). *Aceite:* curva coerente com
  `docs/BALANCE.md`; save antigo continua válido.

## Feito fora do backlog original (2026-12-27)

- [x] **Recompensa diária** 7 dias com streak/reset e badge.
- [x] **Códigos promocionais** (tabela só no servidor, 1x por jogador).
- [x] **Loja completa** (abas Passes/Gemas/Boosts): 6 gamepasses com efeitos
  reais (auto-clique, 2x moedas, 2x dano, sorte de captura, +slots, VIP) e
  developer products (gemas + boost 2x dano 15min), IDs 0 = "Em breve".
- [x] **Settings** (música/SFX/reduzir movimento/qualidade, persistido).
- [x] **Formatação K/M/B/T** compartilhada (`src/shared/Format.luau`).
- [x] **Slots de DPS** (base 8, +4 com gamepass; contam as de maior DPS).

## Ideias soltas (sem prioridade)

- Skins de HUD, conquistas/badges do Roblox, pet
  companheiro visual no HUD, modo boss rush, tradução EN do HUD.
